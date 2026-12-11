#!/bin/bash
# tasks/keycloak-realtime-audience.yml's convergence, each `when`, loop, body and the closing assert evaluated by Ansible's
# templar over the answers Keycloak gives (the copy run proves the API calls; it never sees a re-run's skips or a mapper
# that drifted): the mapper created only when absent, written only when a listed field differs, its own fields kept; the
# assert fails on every token Centrifugo would refuse. And the two ends agree: the audience the play puts in the tokens is
# on the browser's client alone.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
"$PY" -c 'import ansible, yaml' || { echo "keycloak-realtime-audience: no python3 with ansible and yaml"; exit 2; }
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYKRA'
import copy, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, condition, as_loaded
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n  got  {got!r}\n  want {want!r}"))
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-keycloak-clients.yml"))[0]
want = play["vars"]["realtime_audience"]
check("the play runs the tasks", [t["ansible.builtin.include_tasks"] for t in play["tasks"] if "keycloak-realtime-audience" in str(t)],
      ["tasks/keycloak-realtime-audience.yml"])
check("the audience is Centrifugo's, in the browser's client's access token (its values strings, as Keycloak keeps them)",
      (want["client"], want["mapper"]["protocolMapper"], want["mapper"]["config"]),
      ("app", "oidc-audience-mapper", {"included.custom.audience": "centrifugo", "access.token.claim": "true", "id.token.claim": "false"}))
T = {t["name"]: t for t in yaml.safe_load(open("deploy/ansible/playbooks/tasks/keycloak-realtime-audience.yml"))}
MINE = {"id": "m-1", "consentRequired": False, **copy.deepcopy(want["mapper"])}
MINE["config"]["introspection.token.claim"] = "true"  # Keycloak's own extra
OTHER = {"id": "m-2", "name": "another", "config": {}}
def V(mappers=(), **extra):
    return dict(realtime_audience=as_loaded(want), kc_token={"json": {"access_token": "t"}}, keycloak_url="https://k", realm="r",
                _rt_client={"status": 200, "json": [{"id": "c-app"}]}, _rt_mappers={"json": list(mappers)}, **extra)
t = T["Read the browser's client"]
for label, found, bad in (("one", [{"id": "c"}], False), ("none", [], True)):
    check(f"the client: {label} found -> {'fails' if bad else 'goes on'}",
          condition(t["failed_when"], _rt_client={"status": 200, "json": found}), bad)
t = T["Create the audience mapper"]
for label, mappers, w in (("no mapper", [], True), ("another's alone", [OTHER], True), ("there", [OTHER, MINE], False)):
    check(f"create: {label} -> {'POST' if w else 'nothing'}", condition(t["when"], **V(mappers)), w)
check("create: posts it as listed", render(t["ansible.builtin.uri"]["body"], **V()), want["mapper"])
t = T["The audience mapper as listed"]
check("write: this mapper alone, never another's", render(t["loop"], **V([OTHER, MINE])), [MINE])
check("write: as listed (Keycloak's own extra ignored) -> nothing", condition(t["when"], **V(item=MINE)), False)
for field, bad in (("included.custom.audience", "other"), ("access.token.claim", "false")):
    m = copy.deepcopy(MINE); m["config"][field] = bad
    body = render(t["ansible.builtin.uri"]["body"], **V(item=m))
    check(f"write: {field}={bad} -> PUT, set as listed, its id and Keycloak's extra kept",
          (condition(t["when"], **V(item=m)), body), (True, MINE))
check("write: to the mapper's own address", render(t["ansible.builtin.uri"]["url"], **V(item=MINE)),
      "https://k/admin/realms/r/clients/c-app/protocol-mappers/models/m-1")
a = T["A browser's login token names Centrifugo's audience"]["ansible.builtin.assert"]
def holds(**token):
    return condition(a["that"], **V(_rt_example={"json": {"azp": "app", **token}}))
for label, token, w in (("alone", {"aud": "centrifugo"}, True), ("among others", {"aud": ["account", "centrifugo"]}, True),
                        ("none, as every token until 2026-12", {}, False), ("another", {"aud": "account"}, False),
                        ("others", {"aud": ["account", "centrifugo-test"]}, False),
                        ("another client's token", {"aud": "centrifugo", "azp": "k6-smoke"}, False)):
    check(f"assert: {label} -> {'passes' if w else 'fails'}", holds(**token), w)
m = render(a["fail_msg"], **V(_rt_example={"json": {"azp": "app", "aud": ["account"]}}))
check("assert: fail_msg says what the token names and what is wanted", '["account"]' in m and "without centrifugo" in m, True)
print("keycloak-realtime-audience: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYKRA
