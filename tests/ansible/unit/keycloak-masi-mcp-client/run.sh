#!/bin/bash
# tasks/keycloak-masi-mcp-client.yml's convergence, each `when`, body, loop and the closing assert evaluated by Ansible's
# templar over the answers Keycloak gives (the copy run proves the API calls; it never sees a re-run's skips, a client
# that drifted, or a role that crept into the scope): create only when absent; PUT only when a listed field differs;
# the scope gains JOBS (the role looked up here), loses every other role; offline_access is optional, never default; the
# realm is never written; the assert fails on every state the tasks leave undone (the realm's offline idle below the client's)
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
def V(client=ASIS, scope=(), optional=(), default=(), **extra):
    return dict(masi_mcp_client=as_loaded(want), kc_token={"json": {"access_token": "t"}}, _mcp_jobs_role={"json": ROLES[0]},
                keycloak_url="https://k", realm="r", _mcp_found={"json": [client] if client else []},
                _mcp_client={"json": [client]}, _mcp_scope={"json": list(scope)},
                _mcp_kinds={"results": [{"item": "optional-client-scopes", "json": list(optional)},
                                        {"item": "default-client-scopes", "json": list(default)}]},
                _mcp_realm_scopes={"json": REALM_SCOPES}, **extra)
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
check("offline_access default: deleted from the default scopes (read by name, not position)",
      render(t["ansible.builtin.uri"]["url"], **V(), item=OFF).endswith("/default-client-scopes/s-off"), True)
t = task("The realm holds an offline_access client scope")
realm_has = lambda scopes: condition(t["ansible.builtin.assert"]["that"], _mcp_realm_scopes={"json": scopes})
check("realm scope: offline_access there passes, absent fails (a clear message, not a template crash)",
      (realm_has(REALM_SCOPES), realm_has(REALM_SCOPES[:1])), (True, False))
t = task("Its optional scopes gain offline_access")
check("offline_access optional: absent -> added", when(t, **V(optional=SCOPES[::2])), True)
check("offline_access optional: there -> nothing", when(t, **V(optional=SCOPES)), False)
check("offline_access optional: the realm's offline_access scope is the one added",
      render(t["ansible.builtin.uri"]["url"], **V()).endswith("/optional-client-scopes/s-off"), True)
# the realm is read, never written: every write goes to the client (a realm PUT rewrites fields it was not given)
writes = [n for n, t in T.items() if t.get("ansible.builtin.uri", {}).get("method", "GET") != "GET" and "/admin/" in t["ansible.builtin.uri"]["url"]]
check("realm: the admin API written six ways, each to the masi-mcp client or the client list, none to the realm",
      (len(writes), [n for n in writes if "/clients" not in T[n]["ansible.builtin.uri"]["url"]]), (6, []))

# the closing assert, over what Keycloak holds afterwards
a = task("The masi-mcp client is as designed")
TOKEN = {"azp": "masi-mcp", "realm_access": {"roles": ["JOBS"]}, "scope": "openid email profile"}
OFFLINE = {**TOKEN, "realm_access": {"roles": ["JOBS", "offline_access"]}, "scope": "openid offline_access email profile"}
KINDS = ["scope-mappings/realm", "optional-client-scopes", "default-client-scopes"]
OFF_MAP = {"realmMappings": [{"id": "r-off", "name": "offline_access"}]}
def state(client=ASIS, scope=(ROLES[0],), optional=(OFF,), default=(), token=TOKEN, offline=OFFLINE, kinds=KINDS,
          asked=("openid", "openid offline_access"), realm_idle=2592000, off_map=OFF_MAP):
    lists = dict(zip(KINDS, (list(scope), list(optional), list(default))))
    return dict(masi_mcp_client=as_loaded(want), _mcp_now={"json": client}, _mcp_offline_mappings={"json": off_map},
                _mcp_realm_now={"json": {"offlineSessionIdleTimeout": realm_idle}},
                _mcp_example={"results": [{"item": asked[0], "json": token}, {"item": asked[1], "json": offline}]},
                _mcp_scopes_now={"results": [{"item": k, "json": lists[k]} for k in kinds]})
def holds(**kw):
    return condition(a["ansible.builtin.assert"]["that"], **state(**kw))
check("assert: the designed state passes", holds(), True)
# offline_access's role scope: the role offline_access alone (Keycloak's own); anything more reaches every offline token
check("assert: offline_access's role scope with another realm role fails",
      holds(off_map={"realmMappings": [{"name": "offline_access"}, {"name": "ADMIN"}]}), False)
check("assert: offline_access's role scope with a client role fails",
      holds(off_map={**OFF_MAP, "clientMappings": {"admin-service": {"mappings": [{"name": "x"}]}}}), False)
check("assert: offline_access's role scope empty fails (Keycloak's own mapping gone)", holds(off_map={}), False)
r = task("Read the offline_access client scope's role scope")
check("the offline_access scope's role scope read by that scope's id",
      render(r["ansible.builtin.uri"]["url"], keycloak_url="https://k", realm="r", _mcp_realm_scopes={"json": REALM_SCOPES}),
      "https://k/admin/realms/r/client-scopes/s-off/scope-mappings")
check("assert: the realm's offline idle shorter than the client's (3 days) fails", holds(realm_idle=3 * 86400), False)
check("assert: the realm's offline idle equal to the client's (7 days) passes", holds(realm_idle=7 * 86400), True)
check("assert: JOBS not added (empty scope) fails", holds(scope=()), False)
check("assert: another role left in the scope fails", holds(scope=(ROLES[0], ROLES[1])), False)
check("assert: JOBS replaced by another role fails", holds(scope=(ROLES[1],)), False)
check("assert: offline_access not optional fails (Claude Code asks for it: no sign-in)", holds(optional=()), False)
check("assert: the offline example token - JOBS and offline_access, or JOBS alone (a user without it) passes; another role,"
      " or offline_access without JOBS, fails",
      (holds(), holds(offline={**OFFLINE, "realm_access": {"roles": ["JOBS"]}}),
       holds(offline={**OFFLINE, "realm_access": {"roles": ["JOBS", "offline_access", "CHAT"]}}),
       holds(offline={**OFFLINE, "realm_access": {"roles": ["offline_access"]}})), (True, True, False, False))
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
