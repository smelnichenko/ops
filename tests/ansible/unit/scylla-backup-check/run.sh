#!/bin/bash
# Scylla Manager still backs up and repairs on the Vagrant copy, and after a change that moves it, ScyllaDB, the
# operator or the agents (test:copy:check): deploy/ansible/playbooks/scylla-backup-check.yml requires the operator's own
# registrations and tasks reconciled at their generation (none Progressing or Degraded, each with its Manager id),
# refuses a backup or repair task whose last run failed and a registered production cluster without a backup task;
# starts the operator's backup and repair tasks by their ids (the test environment's cluster has no backup task:
# skipped); wants each backup DONE with a snapshot this run took - its tag no older than the node's clock at the start
# (right after the start `sctool progress` may still show the last run, DONE) - and each repair DONE in a run of its own (its successes grown, its errors not)
# (the data-operators review, 2026-11-29: the first task sctool listed was started, maybe one from before the change,
# and no repair ran). A preview reads only. The playbook on localhost, kubectl and date stubs playing the cluster and
# Scylla Manager; then its wiring.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
AP=$(command -v ansible-playbook || echo deploy/ansible/venv/bin/ansible-playbook)
PY=$(dirname "$(readlink -f "$AP")")/python3
[ -x "$PY" ] || PY=python3
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "    got:  $2"; echo "    want: $3"; fails=$((fails + 1)); fi
}
PROD=a8548f9c-d7ca-4860-ae70-62c9a01f9a31 TEST=b1111111-d7ca-4860-ae70-62c9a01f9a31
BACKUP=3dec700b-2bce-44ed-a395-72cba698da55 REPAIR=7163a0da-a98f-431c-b8c3-9f00abbcc509 OLDB=0ld0ba0c-0000-0000-0000-000000000000
mkdir "$W/bin"
cat > "$W/bin/date" <<'STUB'
#!/bin/bash
echo 20261009150000
STUB
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
echo "kubectl $*" >> "$W/calls"
a=" $* "
row() { printf '| %s | | %s | | | %s | %s | | | %s | |\n' "$1" "$2" "${4:-1}" "${5:-0}" "$3"; }
# the repair task's successes and errors: before its start NEVER_REPAIRED's 0 0 or 5 0; after it, a success more - or an
# error more (REPAIR_PROGRESS=ERROR), or none (SAME_RUN: its runs never moved)
repair_counts() {
  local s=5 e=0; [ -z "${NEVER_REPAIRED:-}" ] || s=0
  if grep -q "repair/" "$W/started" 2>/dev/null && [ -z "${SAME_RUN:-}" ]; then
    if [ "${REPAIR_PROGRESS:-DONE}" = ERROR ]; then e=$((e + 1)); else s=$((s + 1)); fi
    [ -z "${REPAIR_BOTH:-}" ] || e=$((e + 1))   # a success and an error both since the start
  fi
  echo "$s $e"
}
case "$a" in
  # the operator's registrations and tasks (OPERATOR: the case's fixture, written by the harness)
  *" get -A -o json scylladbmanagerclusterregistrations.scylla.scylladb.com,scylladbmanagertasks.scylla.scylladb.com "*)
    cat "$W/operator.json" ;;
  *" sctool cluster list "*)
    echo "| ID | Name | Labels | Port | Credentials |"
    echo "| $PROD | schnappy-production/schnappy-production-scylla | x | default | |"
    echo "| $TEST | schnappy-test/schnappy-test-scylla | x | default | |" ;;
  *" sctool tasks -c $PROD "*)
    # by name, as sctool lists the operator's tasks; by id with --show-ids
    b=backup/schnappy-production-daily-backup r=repair/schnappy-production-weekly-repair o=backup/an-older-backup
    case "$a" in *" --show-ids "*) b=backup/$BACKUP r=repair/$REPAIR o=backup/$OLDB ;; esac
    echo "| Task | Labels | Schedule | Window | Timezone | Success | Error | Last Success | Last Error | Status | Next |"
    row "$o" "0 2 * * *" DONE   # one from before the change, listed first: never the one started
    row "$b" "0 3 * * *" "${BACKUP_STATUS:-DONE}"
    row healthcheck/cql "* * * * *" ERROR
    read -r rs re <<< "$(repair_counts)"
    row "$r" "0 4 * * 0" "${REPAIR_STATUS:-DONE}" "$rs" "$re" ;;
  *" sctool tasks -c $TEST "*)
    echo "| Task | Labels | Schedule | Window | Timezone | Success | Error | Last Success | Last Error | Status | Next |"
    row healthcheck/cql "* * * * *" DONE ;;
  *" sctool start "*)  # START_REFUSED=n: its first n starts refused (a scheduled run of it in progress)
    n=$(( $(cat "$W/refused" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$W/refused"
    [ "$n" -gt "${START_REFUSED:-0}" ] || { echo "Error: task is already running" >&2; exit 1; }
    echo "${*: -1}" >> "$W/started" ;;
  *" sctool progress "*"backup/"*)
    printf 'Run:\t\tx\nStatus:\t\t%s\nSnapshot Tag:\t%s\n' "${PROGRESS:-DONE}" "${TAG:-sm_20261009150012UTC}" ;;
  *) echo "unexpected: $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$W/bin/date" "$W/bin/kubectl"
[ -f deploy/ansible/playbooks/scylla-backup-check.yml ] && W=$W "$PY" - <<'PY'
import os, yaml
W = os.environ["W"]
play = yaml.safe_load(open("deploy/ansible/playbooks/scylla-backup-check.yml"))
for p in play:
    p.pop("become", None)
    p["hosts"] = "target"
    for t in p["tasks"]:  # the stub answers at once: a few tries, no wait between them
        if "retries" in t and "start_delay" not in str(t["delay"]):  # the start's own tries are judged: kept
            t["retries"], t["delay"] = 2, 0
yaml.safe_dump(play, open(os.path.join(W, "play.yml"), "w"), sort_keys=False)
open(os.path.join(W, "hosts.yml"), "w").write(
    "all:\n  hosts:\n    target: {ansible_connection: local, ansible_python_interpreter: '{{ ansible_playbook_python }}'}\n")
PY
operator() {  # operator [<variation>...]: the operator's objects - production's registration, backup and repair tasks
  # and the test environment's registration (no task); a variation changes one of them
  W=$W PROD=$PROD TEST=$TEST BACKUP=$BACKUP REPAIR=$REPAIR "$PY" - "$@" <<'PYOP'
import json, os, sys
E = os.environ
quiet = [{"type": t, "status": "False"} for t in ("ManagerControllerDegraded", "ManagerControllerProgressing", "Progressing", "Degraded")]
def obj(kind, ns, name, cluster, status):
    return {"kind": kind, "metadata": {"namespace": ns, "name": name, "generation": 2},
            "spec": {"scyllaDBClusterRef": {"kind": "ScyllaDBDatacenter", "name": cluster}},
            "status": dict({"observedGeneration": 2, "conditions": quiet}, **status)}
items = [obj("ScyllaDBManagerClusterRegistration", "schnappy-production", "reg-prod", "schnappy-production-scylla", {"clusterID": E["PROD"]}),
         obj("ScyllaDBManagerClusterRegistration", "schnappy-test", "reg-test", "schnappy-test-scylla", {"clusterID": E["TEST"]}),
         obj("ScyllaDBManagerTask", "schnappy-production", "daily-backup", "schnappy-production-scylla", {"taskID": E["BACKUP"]}),
         obj("ScyllaDBManagerTask", "schnappy-production", "weekly-repair", "schnappy-production-scylla", {"taskID": E["REPAIR"]})]
items[2]["spec"]["type"], items[3]["spec"]["type"] = "Backup", "Repair"
for v in sys.argv[1:]:
    if v == "backup-progressing":
        items[2]["status"]["conditions"] = [dict(c, status="True") if c["type"] == "Progressing" else c for c in quiet]
    elif v == "repair-old-generation":
        items[3]["status"]["observedGeneration"] = 1
    elif v == "registration-degraded":
        items[0]["status"]["conditions"] = [dict(c, status="True") if c["type"] == "ManagerControllerDegraded" else c for c in quiet]
    elif v == "no-task-id":
        items[2]["status"].pop("taskID")
    elif v == "no-backup-task":
        items.pop(2)
    elif v == "no-cluster-id":
        items[0]["status"].pop("clusterID")
json.dump({"items": items}, open(os.path.join(E["W"], "operator.json"), "w"))
PYOP
}
run() {  # run <env...>: rc and the tasks started
  : > "$W/calls"; rm -f "$W/started" "$W/refused"
  [ -f "$W/play.yml" ] || { echo "no playbook"; return; }
  env "$@" PATH="$W/bin:$PATH" W="$W" PROD=$PROD TEST=$TEST BACKUP=$BACKUP REPAIR=$REPAIR OLDB=$OLDB ANSIBLE_NOCOLOR=1 \
    "$AP" -i "$W/hosts.yml" "$W/play.yml" -e kubeconfig=/x -e start_delay=0 ${CHECK:+--check} > "$W/out" 2>&1
  echo "rc=$? started=$(cut -c1-15 "$W/started" 2>/dev/null | paste -sd,)"
}
operator
check "healthy: the operator's backup and repair tasks started by their ids (never the older one listed first); each DONE" \
  "$(run)" "rc=0 started=backup/3dec700b,repair/7163a0da"
check "  each started on its registered cluster" "$(grep -c -- "sctool start -c $PROD backup/$BACKUP" "$W/calls") $(grep -c -- "sctool start -c $PROD repair/$REPAIR" "$W/calls")" "1 1"
check "  the test cluster said skipped (no backup task)" "$(grep -c 'SKIPPED schnappy-test/schnappy-test-scylla' "$W/out")" 1
check "a preview: read only, nothing started" "$(CHECK=1 run)" "rc=0 started="
# a scheduled run in progress refuses a start (production's daily backup ~30 s, units at any hour): started again
check "a start refused twice (a scheduled run in progress): started on its next try, each DONE" \
  "$(run START_REFUSED=2)" "rc=0 started=backup/3dec700b,repair/7163a0da"
check "  refused six times: started on its sixth retry" "$(run START_REFUSED=6)" "rc=0 started=backup/3dec700b,repair/7163a0da"
check "  refused once more: the backup never started and the run failed - it does not try for ever (the repair, asked next, starts)" \
  "$(run START_REFUSED=7)" "rc=2 started=repair/7163a0da"
# each refused with its own reason said (an exit code alone also "passes" a playbook that fails every run)
for v in "backup-progressing|a backup task still Progressing (the operator syncing it)|ScyllaDBManagerTask schnappy-production/daily-backup: not reconciled" \
         "repair-old-generation|a repair task not reconciled at its generation|ScyllaDBManagerTask schnappy-production/weekly-repair: not reconciled" \
         "registration-degraded|the registration ManagerControllerDegraded|ScyllaDBManagerClusterRegistration schnappy-production/reg-prod: not reconciled" \
         "no-task-id|a task with no Manager id|ScyllaDBManagerTask schnappy-production/daily-backup: no task id" \
         "no-backup-task|a registered production cluster with no backup task|schnappy-production/schnappy-production-scylla has no backup task" \
         "no-cluster-id|a registration with no cluster id|ScyllaDBManagerClusterRegistration schnappy-production/reg-prod: no cluster id"; do
  IFS='|' read -r variation why reason <<< "$v"
  operator "$variation"
  check "$why: refused, said, nothing started" "$(run) $(grep -c -- "$reason" "$W/out")" "rc=2 started= 1"
done
operator
check "a repair task whose last run failed: refused, said, nothing started" \
  "$(run REPAIR_STATUS=ERROR) $(grep -c -- "the last run of repair/schnappy-production-weekly-repair failed" "$W/out")" "rc=2 started= 1"
check "the backup task's last run aborted: refused" "$(run BACKUP_STATUS=ABORTED)" "rc=2 started="
check "the backup ends in ERROR: failed" "$(run PROGRESS=ERROR | cut -c1-4)" "rc=2"
check "DONE with the last run's snapshot (older than the start): failed" "$(run TAG=sm_20261008030049UTC | cut -c1-4)" "rc=2"
check "the repair ends in ERROR: failed" "$(run REPAIR_PROGRESS=ERROR | cut -c1-4)" "rc=2"
check "the repair's runs never moved (no new success): failed" "$(run SAME_RUN=1 | cut -c1-4)" "rc=2"
check "a repair success and a repair error both since the start: failed (an error in the window)" "$(run REPAIR_BOTH=1 | cut -c1-4)" "rc=2"
check "a repair task that never ran before (0 successes): its first run DONE passes" "$(run NEVER_REPAIRED=1)" "rc=0 started=backup/3dec700b,repair/7163a0da"
check "the healthchecks' errors are not the backup's" "$(run | cut -c1-4)" "rc=0"
# every check of the copy runs it on the copy (a change's too)
check "test:copy:check runs it on the copy" "$("$PY" -c '
import yaml
T = yaml.safe_load(open("Taskfile.yml"))["tasks"]
lanes = T["_copy:check:lanes"]["deps"]  # test:copy:check runs them side by side (its `task: _copy:check:lanes`)
assert any(isinstance(x, dict) and x.get("task") == "_copy:check:lanes" for x in T["test:copy:check"]["cmds"])
c = [str(x.get("cmd", x) if isinstance(x, dict) else x) for n in ["test:copy:check"] + lanes for x in T[n]["cmds"]]
print(sum("playbooks/scylla-backup-check.yml" in x and "inventory/vagrant.yml" in x for x in c))')" "1"
echo "scylla-backup-check: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
