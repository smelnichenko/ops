#!/bin/bash
# scripts/mesh-enforced.py (the copy check tests/ansible/copy/mesh-enforced.yml) against a kubectl stub that plays the
# cluster: each throwaway pod's manifest read from its apply (account, sidecar, URL, image, security context), its phase
# and its answer by the case its name carries - a mesh enforcing (plain refused 000, outsider 403, allowed 200, internal
# 403), or one that lets a case through or refuses the named one; the busybox image found on a running pod's init
# container; a pod that never finishes; every pod removed, whatever came of it. And the playbook's LAN-only probes judged.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "    got:  $2"; echo "    want: $3"; fails=$((fails + 1)); fi
}
mkdir "$W/bin"
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
# ANSWER_<case>: the status a case's pod gets (default: an enforcing mesh); HANG: a case whose pod never finishes;
# NO_BUSYBOX: no running pod has one; APPLY_FAIL: a case whose pod is refused
case_of() { sed -E 's/^mesh-check-([a-z]+)-[0-9]+$/\1/' <<< "$1"; }
case "$*" in
  "get pods -A -o json")
    [ -n "${NO_BUSYBOX:-}" ] && { echo '{"items": [{"spec": {"containers": [{"image": "nginx:1.27-alpine"}]}}]}'; exit 0; }
    echo '{"items": [{"spec": {"containers": [{"image": "grafana/mimir:3.2.5"}], "initContainers": [{"image": "busybox:1.37"}]}}]}' ;;
  "apply -f -")
    m=$(cat); echo "$m" >> "$W/applied"
    n=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["metadata"]["name"])' "$m")
    [ "$(case_of "$n")" = "${APPLY_FAIL:-none}" ] && { echo "Error from server (Forbidden): serviceaccount not found" >&2; exit 1; }
    echo "pod/$n created" ;;
  "get pod "*" -o jsonpath={.status.phase}")
    [ "$(case_of "$3")" = "${HANG:-none}" ] && { printf Running; exit 0; }
    printf Succeeded ;;
  "logs "*" -c probe")
    c=$(case_of "$2"); v=ANSWER_$c
    case "$c" in plain) d=000 ;; outsider|internal) d=403 ;; *) d=200 ;; esac
    [ "${LOGS_EMPTY:-}" = "$c" ] && { echo "wget: bad address"; exit 0; }
    echo "code=${!v:-$d}" ;;
  "delete pod "*" --wait=false") echo "$3" >> "$W/deleted" ;;
  *) echo "unexpected: $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$W/bin/kubectl"
run() {  # run <env...>: the script's rc, its output in $W/out
  rm -f "$W/applied" "$W/deleted"
  env "$@" W="$W" KUBECTL="$W/bin/kubectl" POLL=0 python3 scripts/mesh-enforced.py > "$W/out" 2>&1
  echo "rc=$?"
}
made() {  # each pod applied: its case, account, sidecar annotation, URL, image
  python3 -c 'import json,sys
for line in open(sys.argv[1]):
    m = json.loads(line); c = m["spec"]["containers"][0]
    print(m["metadata"]["name"].split("-")[2], m["spec"]["serviceAccountName"], m["metadata"]["annotations"]["sidecar.istio.io/inject"], c["command"][-1], c["image"])' "$W/applied"
}
check "an enforcing mesh: passes, said" "$(run X=1) $(grep -c 'the mesh refuses what its policies forbid' "$W/out")" "rc=0 1"
check "  four pods, each its account, sidecar and URL - the plain one without a sidecar, all on the cluster's busybox" \
  "$(made | tr '\n' ';')" \
  "plain default false http://schnappy-production-chat:8080/api/actuator/health/readiness busybox:1.37;outsider schnappy-production-monitor true http://schnappy-production-chat:8080/api/actuator/health/readiness busybox:1.37;allowed schnappy-production-hyperfoil true http://schnappy-production-chat:8080/api/actuator/health/readiness busybox:1.37;internal schnappy-production-hyperfoil true http://schnappy-production-chat:8080/api/internal/mesh-check busybox:1.37;"
check "  each in schnappy-production, never root (non-root, no escalation, no capability, RuntimeDefault), never restarted" \
  "$(python3 -c 'import json,sys
ok = []
for line in open(sys.argv[1]):
    m = json.loads(line); s = m["spec"]["containers"][0]["securityContext"]
    ok.append(m["metadata"]["namespace"] == "schnappy-production" and m["spec"]["restartPolicy"] == "Never" and s["runAsNonRoot"] is True
              and s["allowPrivilegeEscalation"] is False and s["capabilities"]["drop"] == ["ALL"] and s["seccompProfile"]["type"] == "RuntimeDefault")
print(ok)' "$W/applied")" "[True, True, True, True]"
check "  every pod removed" "$(sort "$W/deleted" | sed -E 's/-[0-9]+$//' | tr '\n' ' ')" "mesh-check-allowed mesh-check-internal mesh-check-outsider mesh-check-plain "
for c in "plain:200:STRICT mTLS gone (plain text served)" "outsider:200:an account chat's ALLOW does not name served" \
         "internal:200:/api/internal/* served to hyperfoil's account" "allowed:403:the named account refused (the mesh refusing all)"; do
  IFS=: read -r name code why <<< "$c"
  check "$why: fails (3), naming $name" "$(run "ANSWER_$name=$code") $(grep -c "LET THROUGH OR REFUSED WRONGLY: $name" "$W/out")" "rc=3 1"
done
check "a mesh enforcing nothing (every answer 200): fails, naming the three it let through" \
  "$(run ANSWER_plain=200 ANSWER_outsider=200 ANSWER_internal=200) $(grep -c 'WRONGLY: plain, outsider, internal$' "$W/out")" "rc=3 1"
check "no running pod with a busybox image: not read (1), no pod made" "$(run NO_BUSYBOX=1) $([ -e "$W/applied" ] && echo made || echo none)" "rc=1 none"
check "a pod never finishing: not read (1), named - and removed" \
  "$(run HANG=allowed POD_WAIT=0.5) $(grep -c 'allowed: its pod not finished' "$W/out") $(grep -c 'mesh-check-allowed' "$W/deleted")" "rc=1 1 1"
check "a pod refused (its account missing): not read (1), named" "$(run APPLY_FAIL=outsider) $(grep -c 'outsider: its pod not made' "$W/out")" "rc=1 1"
check "a pod's answer not read (no status line): not read (1), named - never taken for a refusal" \
  "$(run LOGS_EMPTY=plain) $(grep -c 'plain: its answer not read' "$W/out")" "rc=1 1"
# the playbook's LAN-only probes judged as Ansible judges them: each spelling of masi's MCP path the cluster's Probe lists
# must read 1 - the plain one always listed, the doubled slash required exactly when listed
PY=deploy/ansible/venv/bin/python3; [ -x "$PY" ] || PY=python3
check "the LAN-only probes: every spelling watched at 1 and no other; the plain path must be watched" "$("$PY" - <<'PY_PROBES'
import json, sys, yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import condition, render
tasks = [t for p in yaml.safe_load(open("tests/ansible/copy/mesh-enforced.yml")) for t in p.get("tasks", [])]
watched = next(t for t in tasks if t.get("register") == "_lan_probe")
probes = next(t for t in tasks if t.get("register") == "_mcp_probes")
PLAIN, DOUBLE, OTHER = "https://pmon.dev/api/masi/mcp", "https://pmon.dev/api/masi//mcp", "https://alerts.pmon.dev/-/ready"


def lan(*urls):
    return {"rc": 0, "stdout": json.dumps({"spec": {"targets": {"staticConfig": {"static": list(urls)}}}})}


def refused(*urls):
    return condition(watched["failed_when"], _lan_probe=lan(*urls))


def passes(urls, **answers):
    got = [{"metric": {"instance": {"plain": PLAIN, "double": DOUBLE}[k]}, "value": [1, v]} for k, v in answers.items()]
    _watched = render(probes["vars"]["_watched"], _lan_probe=lan(*urls))
    return condition(probes["until"], _watched=_watched, _mcp_probes={"rc": 0, "stdout": json.dumps({"data": {"result": got}})})


both, one = [OTHER, PLAIN, DOUBLE], [OTHER, PLAIN]
print([refused(*both), refused(*one), refused(OTHER, DOUBLE), refused(OTHER)],
      [passes(both, plain="1", double="1"), passes(both, plain="1", double="0"), passes(both, plain="1"), passes(both, plain="0", double="0")],
      [passes(one, plain="1"), passes(one, plain="0"), passes(one)])
PY_PROBES
)" "[False, False, True, True] [True, False, False, False] [True, False, False]"
echo "mesh-enforced: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
