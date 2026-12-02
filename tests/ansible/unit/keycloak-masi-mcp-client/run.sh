#!/bin/bash
# tasks/keycloak-masi-mcp-client.yml's convergence, each `when`, body, loop and the closing assert evaluated by Ansible's
# templar over the answers Keycloak gives (the copy run proves the API calls; it never sees a re-run's skips, a client
# that drifted, or a role that crept into the scope): create only when absent; PUT only when a listed field differs;
# the scope gains JOBS (the role looked up here), loses every other role; offline_access is optional, never default; the
# realm limits offline sessions (so the client's own caps count); the assert fails on every state the tasks leave undone
# - an example token with another role, a client role or another audience among them - and its fail_msg renders to text.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
"$PY" -c 'import ansible, yaml' || { echo "keycloak-masi-mcp-client: no python3 with ansible and yaml"; exit 2; }
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYKMC'
import copy, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, condition, as_loaded
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n  got  {got!r}\n  want {want!r}"))
play = next(p for p in yaml.safe_load(open("deploy/ansible/playbooks/setup-keycloak-clients.yml")) if "masi_mcp_client" in p.get("vars", {}))
want = play["vars"]["masi_mcp_client"]
T = {t["name"]: t for t in yaml.safe_load(open("deploy/ansible/playbooks/tasks/keycloak-masi-mcp-client.yml"))}
def task(prefix):
    (t,) = [t for n, t in T.items() if n.startswith(prefix)]
    return t
ROLES = [{"id": f"r-{n}", "name": n} for n in ("JOBS", "CHAT", "ADMIN")]
# the client as Keycloak holds it once converged: the listed fields, and Keycloak's own extras (an id, mappers, attributes)
ASIS = {"id": "uuid-1", "clientId": "masi-mcp", "protocolMappers": [{"name": "m"}], "attributes": {**want["attributes"], "other": "x"},
        **{k: v for k, v in want.items() if k != "attributes"}}
OFF = {"id": "s-off", "name": "offline_access"}
REALM_SCOPES = [{"id": "s-r", "name": "roles"}, OFF]
def V(client=ASIS, scope=(), optional=(), default=(), limited=True, **extra):
    return dict(masi_mcp_client=as_loaded(want), kc_token={"json": {"access_token": "t"}}, _mcp_jobs_role={"json": ROLES[0]},
                keycloak_url="https://k", realm="r", _mcp_found={"json": [client] if client else []},
                _mcp_client={"json": [client]}, _mcp_scope={"json": list(scope)},
                _mcp_kinds={"results": [{"item": "optional-client-scopes", "json": list(optional)},
                                        {"item": "default-client-scopes", "json": list(default)}]},
                _mcp_realm_scopes={"json": REALM_SCOPES}, _mcp_realm={"json": {"offlineSessionMaxLifespanEnabled": limited}}, **extra)
def when(t, **v):
    return condition(t["when"], **v)

# create: only when the lookup found nothing
t = task("Create the masi-mcp")
check("create: absent -> POST", when(t, **V(client=None)), True)
check("create: present -> no POST", when(t, **V()), False)
check("create: posts the listed client as listed", render(t["ansible.builtin.uri"]["body"], **V(client=None)), want)

# PUT: only when a listed field differs
t = task("The masi-mcp client as designed")
check("PUT: every listed field holds (Keycloak's own extras ignored) -> no write", when(t, **V()), False)
for field, bad in (("publicClient", False), ("standardFlowEnabled", False), ("implicitFlowEnabled", True), ("directAccessGrantsEnabled", True),
                   ("serviceAccountsEnabled", True), ("fullScopeAllowed", True), ("enabled", False),
                   ("redirectUris", ["http://localhost:33418/callback", "http://evil/"]), ("redirectUris", [])):
    c = {**ASIS, field: bad}
    check(f"PUT: {field}={bad} drifted -> write", when(t, **V(client=c)), True)
c = copy.deepcopy(ASIS); c["attributes"]["pkce.code.challenge.method"] = ""
check("PUT: PKCE method dropped -> write", when(t, **V(client=c)), True)
c = copy.deepcopy(ASIS); del c["attributes"]["pkce.code.challenge.method"]
check("PUT: PKCE attribute absent -> write", when(t, **V(client=c)), True)
c = copy.deepcopy(ASIS); del c["attributes"]["oauth2.device.authorization.grant.enabled"]
check("PUT: a client created before the device grant was pinned -> written once", when(t, **V(client=c)), True)
body = render(t["ansible.builtin.uri"]["body"], **V(client={**ASIS, "publicClient": False}))
check("PUT: the body is Keycloak's client with the listed fields set, its other attributes and mappers kept",
      (body["publicClient"], body["protocolMappers"], body["attributes"]["other"], body["id"]), (True, [{"name": "m"}], "x", "uuid-1"))

# scope: gains JOBS
t = task("Its realm-role scope gains")
for label, scope, w in (("empty", [], True), ("only another role", [ROLES[1]], True), ("JOBS", [ROLES[0]], False), ("JOBS and another", [ROLES[0], ROLES[1]], False)):
    check(f"scope add: {label} -> {'POST' if w else 'no POST'}", when(t, **V(scope=scope)), w)
check("scope add: the body is the JOBS role looked up, alone", render(t["ansible.builtin.uri"]["body"], **V()), [ROLES[0]])
# scope: loses the rest
t = task("Its realm-role scope loses")
for label, scope, w in (("empty", [], False), ("JOBS alone", [ROLES[0]], False), ("JOBS and CHAT", [ROLES[0], ROLES[1]], True), ("CHAT alone", [ROLES[1]], True)):
    check(f"scope remove: {label} -> {'DELETE' if w else 'no DELETE'}", when(t, **V(scope=scope)), w)
check("scope remove: the body is every role but JOBS", render(t["ansible.builtin.uri"]["body"], **V(scope=ROLES)), ROLES[1:])
# offline_access: optional, never default
SCOPES = [{"id": "s-a", "name": "address"}, OFF, {"id": "s-p", "name": "phone"}]
t = task("Its default scopes lose offline_access")
check("offline_access default: the loop is offline_access alone", render(t["loop"], **V(default=[REALM_SCOPES[0], OFF])), [OFF])
check("offline_access default: not there -> no loop item", render(t["loop"], **V(default=[REALM_SCOPES[0]], optional=[OFF])), [])
t = task("Its optional scopes gain offline_access")
check("offline_access optional: absent -> added", when(t, **V(optional=SCOPES[::2])), True)
check("offline_access optional: there -> nothing", when(t, **V(optional=SCOPES)), False)
check("offline_access optional: the realm's offline_access scope is the one added",
      render(t["ansible.builtin.uri"]["url"], **V()).endswith("/optional-client-scopes/s-off"), True)
t = task("The realm limits an offline session")
check("realm: offline sessions not limited -> limited", when(t, **V(limited=False)), True)
check("realm: limited already -> nothing", when(t, **V()), False)
check("realm: the write sets the limit alone (no other realm field)", t["ansible.builtin.uri"]["body"],
      {"offlineSessionMaxLifespanEnabled": True})

# the closing assert, over what Keycloak holds afterwards
a = task("The masi-mcp client is as designed")
TOKEN = {"azp": "masi-mcp", "realm_access": {"roles": ["JOBS"]}, "scope": "openid email profile"}
OFFLINE = {**TOKEN, "realm_access": {"roles": ["JOBS", "offline_access"]}, "scope": "openid offline_access email profile"}
KINDS = ["scope-mappings/realm", "optional-client-scopes", "default-client-scopes"]
def state(client=ASIS, scope=(ROLES[0],), optional=(OFF,), default=(), token=TOKEN, offline=OFFLINE, kinds=KINDS, limited=True,
          asked=("openid", "openid offline_access")):
    lists = dict(zip(KINDS, (list(scope), list(optional), list(default))))
    return dict(masi_mcp_client=as_loaded(want), _mcp_now={"json": client}, _mcp_realm_now={"json": {"offlineSessionMaxLifespanEnabled": limited}},
                _mcp_example={"results": [{"item": asked[0], "json": token}, {"item": asked[1], "json": offline}]},
                _mcp_scopes_now={"results": [{"item": k, "json": lists[k]} for k in kinds]})
def holds(**kw):
    return condition(a["ansible.builtin.assert"]["that"], **state(**kw))
check("assert: the designed state passes", holds(), True)
check("assert: a fresh client (Keycloak's defaults - no scope, offline_access optional) fails", holds(scope=(), optional=(OFF,)), False)
check("assert: JOBS not added (empty scope) fails", holds(scope=()), False)
check("assert: another role left in the scope fails", holds(scope=(ROLES[0], ROLES[1])), False)
check("assert: JOBS replaced by another role fails", holds(scope=(ROLES[1],)), False)
check("assert: offline_access not optional fails (Claude Code asks for it: no sign-in)", holds(optional=()), False)
check("assert: offline sessions not limited by the realm fails (the client's caps would not count)", holds(limited=False), False)
check("assert: the offline example token with offline_access and JOBS passes; with another role fails",
      (holds(), holds(offline={**OFFLINE, "realm_access": {"roles": ["JOBS", "offline_access", "CHAT"]}})), (True, False))
check("assert: the example tokens asked for other scopes fails", holds(asked=("openid", "openid")), False)
check("assert: offline_access a default scope fails", holds(default=(OFF,)), False)
check("assert: another optional scope is no offence", holds(optional=(SCOPES[0], OFF)), True)
for field, bad in (("publicClient", False), ("directAccessGrantsEnabled", True), ("fullScopeAllowed", True), ("redirectUris", ["http://x/"])):
    check(f"assert: {field} drifted fails", holds(client={**ASIS, field: bad}), False)
check("assert: PKCE method missing fails", holds(client={**ASIS, "attributes": {}}), False)
check("assert: the device grant switched on fails",
      holds(client={**ASIS, "attributes": {**ASIS["attributes"], "oauth2.device.authorization.grant.enabled": "true"}}), False)
check("assert: the scope lists read in another order fails (results[0] must be the realm-role scope)", holds(kinds=KINDS[::-1]), False)
for label, token in (("another realm role", {**TOKEN, "realm_access": {"roles": ["JOBS", "CHAT"]}}),
                     ("no JOBS", {**TOKEN, "realm_access": {"roles": []}}),
                     ("a client role", {**TOKEN, "resource_access": {"account": {"roles": ["view-profile"]}}}),
                     ("Centrifugo's audience", {**TOKEN, "aud": "centrifugo"}),
                     ("the account audience among others", {**TOKEN, "aud": ["masi", "account"]}),
                     ("another client's token", {**TOKEN, "azp": "app"})):
    check(f"assert: the example token with {label} fails", holds(token=token), False)
    check(f"assert: the offline example token with {label} fails",
          holds(offline={**token, "realm_access": {"roles": token["realm_access"]["roles"] + ["offline_access"]}}), False)
check("assert: the example token with an audience of its own is no offence", holds(token={**TOKEN, "aud": "masi"}), True)
# fail_msg: text, on the passing state and the failing one (ansible renders it either way)
for label, kw in (("designed", {}), ("failing", dict(scope=(ROLES[0], ROLES[1]), client={**ASIS, "publicClient": False}))):
    m = render(a["ansible.builtin.assert"]["fail_msg"], **state(**kw))
    check(f"assert: fail_msg renders to text ({label})", isinstance(m, str) and "masi-mcp is not as designed" in m, True)
m = render(a["ansible.builtin.assert"]["fail_msg"], **state(scope=(ROLES[0], ROLES[1]), client={**ASIS, "publicClient": False}))
check("assert: fail_msg names the drifted field and the roles in the scope", ('"publicClient": false' in m, '"JOBS"' in m and '"CHAT"' in m), (True, True))
print("keycloak-masi-mcp-client: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYKMC
