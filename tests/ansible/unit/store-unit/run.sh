#!/bin/bash
# store-unit.yml (plan 132's store unit in one run): the order (the pull requests read before any merges; the freeze, the
# baseline, the snapshot, the unit, the store's check, the unfreeze; the Taskfile's verify and removal after); a pull
# request green only on each ci/ context's latest status; and the playbook's own shell steps, as rendered, against a
# stub kubectl: no pod of a frozen app left (a terminating one counts), ScyllaDB's row counts (the system keyspaces
# left out, a count not read refused), ScyllaDB's check (its version, every node UN, one schema version, its cluster
# settled).
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml, jinja2, ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 exec "$PY" - <<'PY_STOREUNIT'
import os, subprocess, sys, tempfile, yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, condition  # noqa: E402
fails = 0
def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name)
    if got != want:
        print(f"    got:  {got!r}\n    want: {want!r}")
        fails += 1

plays = yaml.safe_load(open("deploy/ansible/playbooks/store-unit.yml"))
steps = []
for p in plays:
    if "ansible.builtin.import_playbook" in p:
        steps.append("import " + p["ansible.builtin.import_playbook"] + " " + p["vars"]["action"])
    for t in p.get("tasks", []):
        steps.append(t["name"])
idx = lambda s: next(i for i, n in enumerate(steps) if n.startswith(s))
order = ["Every pull request ready", "The freeze merged", "Argo runs the freeze", "Every writer at 0",
         "ScyllaDB's row counts", "import volumes-snapshot.yml take", "The unit merged", "Argo runs the unit",
         "ScyllaDB on the unit's version", "ScyllaDB's row counts as frozen", "The unfreeze merged", "Argo runs the unfreeze"]
check("the playbook's order: everything read, freeze, baseline, snapshot, unit, its check, unfreeze",
      [idx(s) for s in order] == sorted(idx(s) for s in order), True)
snap = [p for p in plays if "ansible.builtin.import_playbook" in p]
check("the snapshot taken unconditionally, under the unit's name (one import, nothing but its arguments)",
      [{k: v for k, v in p.items() if k != "name"} for p in snap],
      [{"ansible.builtin.import_playbook": "volumes-snapshot.yml", "vars": {"action": "take", "name": "pre-{{ unit }}"}}])
task = yaml.safe_load(open("Taskfile.yml"))["tasks"]["deploy:store-unit"]
cmds = [c if isinstance(c, str) else c["cmd"] for c in task["cmds"]]
check("the Taskfile: the playbook, then the verify's hour, then the snapshot removed",
      ["store-unit.yml" in cmds[0], "scripts/upgrade-verify.sh" in cmds[1] and "HOLD" not in cmds[1],
       "volumes-snapshot.yml -e action=remove -e name=pre-{{.UNIT}}" in cmds[2], len(cmds)], [True, True, True, 3])
check("  asked before it runs", "prompt" in task, True)
first = next(t for t in plays[0]["tasks"] if t["name"] == "The run's arguments")["ansible.builtin.assert"]["that"]
args = dict(unit="scylladb-2026.3", store="scylla", freeze_pr="infra#100", unfreeze_pr="infra#101", unit_prs="infra#49,platform#69")
ok = lambda **kw: condition([x for x in first if "date -u" not in x], **{**args, **kw})
check("the arguments: taken as given; a unit PR outside infra and platform, a freeze outside infra, another store refused",
      [ok(), ok(unit_prs="ops#3"), ok(freeze_pr="platform#1"), ok(store="postgres"), ok(unit_prs="infra#49,")],
      [True, False, False, False, False])
check("  never between 01:00 and 05:00 UTC (the stores' jobs, the load the thaw would start)",
      any("date -u +%H" in x and "[1, 2, 3, 4]" in x for x in first), True)

# a pull request's ci/ contexts: each one's LATEST status (Forgejo lists newest first), the rest ignored
pr = yaml.safe_load(open("deploy/ansible/playbooks/tasks/store-unit-pr.yml"))
ready = next(t for t in pr if t["name"].startswith("Open, mergeable and green"))
ci = lambda statuses: render(ready["vars"]["_ci"], _st={"json": [{"context": c, "status": s} for c, s in statuses]})
check("green: ci/'s latest success after an older failure; red: a failure after a success; another context ignored",
      [ci([("ci/woodpecker/push/ci", "success"), ("ci/woodpecker/push/ci", "failure")]),
       ci([("ci/woodpecker/push/ci", "failure"), ("ci/woodpecker/push/ci", "success")]),
       ci([("renovate/stability-days", "pending"), ("ci/woodpecker/push/ci", "success")])],
      [["success"], ["failure"], ["success"]])
merge = next(t for t in pr if t["name"].startswith("Merged at the head read"))["block"][0]["ansible.builtin.uri"]
check("merged at the head it read, as a merge commit", (merge["body"]["head_commit_id"], merge["body"]["Do"]),
      ("{{ _pr.json.head.sha }}", "merge"))

# the shell steps, rendered, against a stub kubectl (its answers in STUB_* variables)
stub = tempfile.mkdtemp()
open(os.path.join(stub, "kubectl"), "w").write(r'''#!/bin/bash
case "$*" in
  *"get deploy "*) v=STUB_R_${5##*-}; printf '%s' "${!v:-0}" ;;
  *"get pods -l scylla/cluster"*) printf '%s' "${STUB_SCYLLA_PODS:-c-0}" ;;
  *"get pods"*) printf '%s' "$STUB_PODS" ;;
  *"get scyllacluster"*"spec.version"*) printf '%s' "$STUB_WANT" ;;
  *"get scyllacluster"*'type=="Available"'*) printf '%s' "${STUB_AVAILABLE:-True}" ;;
  *"get scyllacluster"*'type=="Degraded"'*) printf '%s' "${STUB_DEGRADED:-False}" ;;
  *"get scyllacluster"*'type=="Progressing"'*) printf '%s' "${STUB_PROGRESSING:-False}" ;;
  *"scylla --version"*) printf '%s\n' "$STUB_VERSION" ;;
  *"nodetool status"*) printf '%s\n' "$STUB_STATUS" ;;
  *"nodetool describecluster"*) printf '%s\n' "$STUB_DESCRIBE" ;;
  *"system_schema.tables"*) printf '%s\n' "$STUB_TABLES" ;;
  *"count(*) FROM chat.messages"*) [ -n "${STUB_NOCOUNT:-}" ] || printf '\n count\n-------\n     5\n\n(1 rows)\n' ;;
  *"count(*) FROM"*) printf '\nWarnings :\nAggregation query used without partition key\n\n count\n-------\n     0\n\n(1 rows)\n' ;;
  *) echo "stub kubectl: unexpected: $*" >&2; exit 3 ;;
esac
''')
os.chmod(os.path.join(stub, "kubectl"), 0o755)
def sh(script, **env):
    e = dict(os.environ, PATH=stub + ":" + os.environ["PATH"], **env)
    r = subprocess.run(["bash", "-c", script], env=e, capture_output=True, text=True)
    return r.returncode, r.stdout
vars0 = plays[0]["vars"]
gone = render(next(t for t in plays[0]["tasks"] if t["name"].startswith("Every writer at 0"))["ansible.builtin.shell"],
              store_unit_ns=vars0["store_unit_ns"], store_unit_writers=vars0["store_unit_writers"])
check("the writers frozen are the five that write to a store", vars0["store_unit_writers"], ["monitor", "admin", "chat", "chess", "masi"])
P = lambda *pods: "".join(f"{rs} {p}\n" for rs, p in pods)
check("frozen: every writer at 0, none of its pods left - passed; one still at 1 (the freeze half applied) - waited for;"
      " a terminating writer's pod - waited for; another app's pod (masi's browser, the site) - passed",
      [sh(gone, STUB_PODS=P(("schnappy-production-site-946d944d8", "site-1")))[0],
       sh(gone, STUB_R_chat="1", STUB_PODS="")[0],
       sh(gone, STUB_PODS=P(("schnappy-production-masi-6c9f7d8b5", "masi-x")))[0],
       sh(gone, STUB_PODS=P(("schnappy-production-masi-browser-645665bb4", "b-1"), ("schnappy-production-site-1", "s")))[0]],
      [0, 1, 1, 0])
sv = plays[1]["vars"]
counts = render(sv["store_unit_scylla_counts"], **sv)
T = " keyspace_name | table_name\n---------------+------------\n system | local\n audit | audit_log\n chat | messages\n chat | reactions\n\n(4 rows)"
check("the row counts: each user table's, the system and audit keyspaces left out, read past cqlsh's warning",
      sh(counts, STUB_TABLES=T), (0, "chat.messages 5\nchat.reactions 0\n"))
check("  a count not read: refused", sh(counts, STUB_TABLES=T, STUB_NOCOUNT="1")[0] != 0, True)
scylla = render(next(t for t in plays[3]["tasks"] if t["name"].startswith("ScyllaDB on the unit's version"))["ansible.builtin.shell"], **sv)
good = dict(STUB_WANT="2026.3.6", STUB_VERSION="2026.3.6-0.20261201.abc",
            STUB_STATUS="Datacenter: datacenter1\nUN 10.0.0.1 900 KB 256 ? id rack1",
            STUB_DESCRIBE="Cluster Information:\n\tSchema versions:\n\t\t7bd3-x: [10.0.0.1]\n")
run = lambda **kw: sh(scylla, **{**good, **kw})[0]
check("ScyllaDB checked: passed as set; the old version, a node DN, two schema versions, the cluster Degraded or still"
      " Progressing - refused",
      [run(), run(STUB_VERSION="2026.2.11-0.20261110.13f"), run(STUB_STATUS="UN 10.0.0.1 x\nDN 10.0.0.2 y"),
       run(STUB_DESCRIBE="\tSchema versions:\n\t\ta: [10.0.0.1]\n\t\tb: [10.0.0.2]\n"), run(STUB_DEGRADED="True"),
       run(STUB_PROGRESSING="True")],
      [0, 1, 1, 1, 1, 1])
after = next(t for t in plays[3]["tasks"] if t["name"] == "ScyllaDB's row counts as frozen")
check("the counts after the unit compared with the frozen baseline", after["failed_when"],
      "_after.rc != 0 or _after.stdout_lines != _baseline.stdout_lines")
print("store-unit: " + ("ALL-PASS" if fails == 0 else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_STOREUNIT
