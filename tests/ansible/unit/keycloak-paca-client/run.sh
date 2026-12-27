#!/bin/bash
# tasks/keycloak-paca-client.yml's convergence, each `when`, body and the closing assert evaluated by Ansible's templar over
# the answers Keycloak gives: the client created only when absent, written only when a listed field differs, its own
# fields kept; the secret the environment's when set and the client's own otherwise, and never in a failure message; the
# assert fails on a client that drifted or whose tokens would carry a role.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
"$PY" -c 'import ansible, yaml' || { echo "keycloak-paca-client: no python3 with ansible and yaml"; exit 2; }
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYKPC'
import copy, os, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, condition, as_loaded
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n  got  {got!r}\n  want {want!r}"))
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-keycloak-clients.yml"))[0]
want = play["vars"]["paca_client"]
check("the play runs the tasks", [t["ansible.builtin.include_tasks"] for t in play["tasks"] if "keycloak-paca-client" in str(t)],
      ["tasks/keycloak-paca-client.yml"])
check("the client: confidential, the code flow alone, Paca's one callback, no roles, no secret written in git",
      (want["publicClient"], want["standardFlowEnabled"], want["implicitFlowEnabled"], want["directAccessGrantsEnabled"],
       want["serviceAccountsEnabled"], want["fullScopeAllowed"], want["redirectUris"], "secret" in want),
      (False, True, False, False, False, False, ["https://paca.pmon.dev/api/v1/auth/sso/keycloak/callback"], False))
T = {t["name"]: t for t in yaml.safe_load(open("deploy/ansible/playbooks/tasks/keycloak-paca-client.yml"))}
t = T["Paca's client as wanted, its secret from the environment when set"]
expr = t["ansible.builtin.set_fact"]["_paca_want"]
os.environ.pop("PACA_KEYCLOAK_CLIENT_SECRET", None)
check("wanted: no secret in the environment -> the client as listed, its secret left alone",
      render(expr, paca_client=as_loaded(want)), want)
os.environ["PACA_KEYCLOAK_CLIENT_SECRET"] = "s3cret"
check("wanted: a secret in the environment -> the client as listed with it",
      render(expr, paca_client=as_loaded(want)), {**want, "secret": "s3cret"})
WANT = {**copy.deepcopy(want), "secret": "s3cret"}
MINE = {"id": "c-1", "protocol": "openid-connect", **copy.deepcopy(WANT)}
MINE["attributes"]["client.secret.creation.time"] = "1"  # Keycloak's own extra
def V(**extra):
    return dict(paca_client=as_loaded(want), _paca_want=as_loaded(WANT), kc_token={"json": {"access_token": "t"}},
                keycloak_url="https://k", realm="r", **extra)
t = T["Create Paca's client"]
for label, found, w in (("absent", [], True), ("there", [MINE], False)):
    check(f"create: {label} -> {'POST' if w else 'nothing'}", condition(t["when"], **V(_paca_found={"json": found})), w)
check("create: posts it as wanted", render(t["ansible.builtin.uri"]["body"], **V()), WANT)
t = T["Paca's client as designed"]
check("write: as wanted (Keycloak's own extra ignored) -> nothing", condition(t["when"], **V(_paca_client={"json": [MINE]})), False)
for field, bad in (("redirectUris", ["https://paca.pmon.dev/*"]), ("directAccessGrantsEnabled", True), ("secret", "old"),
                   ("fullScopeAllowed", True)):
    m = copy.deepcopy(MINE); m[field] = bad
    v = V(_paca_client={"json": [m]})
    check(f"write: {field} drifted -> PUT, set as wanted, its id and Keycloak's extra kept",
          (condition(t["when"], **v), render(t["ansible.builtin.uri"]["body"], **v)), (True, MINE))
check("write: to the client's own address", render(t["ansible.builtin.uri"]["url"], **V(_paca_client={"json": [MINE]})),
      "https://k/admin/realms/r/clients/c-1")
a = T["Paca's client is as designed - confidential, its one callback, no roles in its tokens"]["ansible.builtin.assert"]
def holds(client, roles=()):
    return condition(a["that"], **V(_paca_now={"results": [{"json": client}, {"json": list(roles)}]}))
drift = copy.deepcopy(MINE); drift["publicClient"] = True
for label, client, roles, w in (("as designed", MINE, (), True), ("turned public", drift, (), False),
                                ("a role in its scope", MINE, ({"name": "JOBS"},), False)):
    check(f"assert: {label} -> {'passes' if w else 'fails'}", holds(client, roles), w)
msg = render(a["fail_msg"], **V(_paca_now={"results": [{"json": drift}, {"json": [{"name": "JOBS"}]}]}))
check("assert: fail_msg names what drifted, never the secret", ('"publicClient": true' in msg, '["JOBS"]' in msg, "s3cret" in msg),
      (True, True, False))
print("keycloak-paca-client: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYKPC
