#!/bin/bash
# store-unit.yml (plan 132's store unit in one run), each production-merging mechanism evaluated, not pinned as text:
# - the order: every pull request read before any merges; the freeze, the baseline, the snapshot, the unit, the store's
#   check, the unfreeze; the Taskfile's verify and the snapshot's removal after
# - which steps merge: the read pass none, the freeze, the unit and the unfreeze each; a pull request merged only open,
#   mergeable and green on each ci/ context's latest status, at the head it read; the merge commit recorded, and the
#   revisions each verify waits for built from it
# - production only (the inventory); the arguments (each PR a different one) at any hour;
#   each wait's retries; nothing that can fail ignored; every cluster read on ten, as root, through its admin.conf
# - the playbook's own shell steps, as rendered, against a stub kubectl: every writer at 0 and none of its pods left
#   (a finished one aside); every writer back at its count and available after;
#   ScyllaDB's row counts (the system and audit keyspaces left out, a count not read refused); ScyllaDB's check on every
#   node (the unit's version, UN, one schema version, the cluster settled)
# NOT COVERED here (the copy rehearsal runs it end to end before its first production use): Forgejo's real answers (the
# mergeable window, a refused head_commit_id, the statuses page), Argo's and upgrade-verify.sh's own behaviour with the
# revisions given, kubectl/cqlsh/nodetool's real output beyond the samples here, volumes-snapshot.yml's take and remove
# (its own harness), go-task's prompt and STARTED.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml, jinja2, ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 exec "$PY" - <<'PY_STOREUNIT'
import atexit, os, shutil, subprocess, sys, tempfile, yaml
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
pr = yaml.safe_load(open("deploy/ansible/playbooks/tasks/store-unit-pr.yml"))
tasks = [(i, t) for i, p in enumerate(plays) for t in p.get("tasks", [])]
T = lambda prefix: next(t for _, t in tasks if t["name"].startswith(prefix))
steps = []
for p in plays:
    if "ansible.builtin.import_playbook" in p:
        steps.append("import " + p["ansible.builtin.import_playbook"] + " " + p["vars"]["action"])
    steps += [t["name"] for t in p.get("tasks", [])]
# a step by its full name, else by the start of it
pos = lambda s: [i for i, n in enumerate(steps) if n == s] or [i for i, n in enumerate(steps) if n.startswith(s)]
order = ["Every pull request ready", "Production well before the freeze", "No store backup running", "The freeze merged", "Argo runs the freeze",
         "Every writer at 0", "ScyllaDB's row counts, frozen", "import volumes-snapshot.yml take", "The unit merged",
         "Argo runs the unit", "ScyllaDB on the unit's version", "ScyllaDB's row counts again", "ScyllaDB's row counts as frozen",
         "The unfreeze merged", "Argo runs the unfreeze", "Every writer back at its count"]
found = [pos(s) for s in order]
check("the playbook's order: everything read, freeze, baseline, snapshot, unit, its check, unfreeze (each step once)",
      [len(f) for f in found] == [1] * len(order) and [f[0] for f in found] == sorted(f[0] for f in found), True)
snap = [p for p in plays if "ansible.builtin.import_playbook" in p]
check("the snapshot taken unconditionally, under the unit's name (one import, nothing but its arguments)",
      [{k: v for k, v in p.items() if k != "name"} for p in snap],
      [{"ansible.builtin.import_playbook": "volumes-snapshot.yml", "vars": {"action": "take", "name": "pre-{{ unit }}"}}])

# the arguments
first = T("The run's arguments")["ansible.builtin.assert"]["that"]
args = dict(unit="scylladb-2026.3", freeze_pr="infra#100", unfreeze_pr="infra#101", unit_prs="infra#49,platform#69",
            ansible_inventory_sources=["/src/deploy/ansible/inventory/production.yml"],
            # as production's inventory has it: target is a HOST among all, there is no group of that name (a stub that
            # gave the play a group "target" hid that the real inventory has none - the first real run stopped on it)
            groups={"all": ["target", "vault_pi", "pi1", "pi2", "karabas"], "ungrouped": ["target", "vault_pi", "karabas"],
                    "pis": ["pi1", "pi2"]})
plain = first
ok = lambda **kw: condition(plain, **{**args, **kw})
check("the arguments: taken as given; refused - the copy's inventory or two, an inventory with no host named target, a unit PR outside infra and platform, a"
      " freeze outside infra, an empty PR, one PR given twice (the freeze as the unfreeze, a unit PR twice)",
      [ok(), ok(ansible_inventory_sources=["/src/deploy/ansible/inventory/vagrant.yml"]),
       ok(ansible_inventory_sources=["/a/production.yml", "/a/vagrant.yml"]), ok(groups={"all": ["pi1", "pi2"], "pis": ["pi1", "pi2"]}),
       ok(unit_prs="ops#3"), ok(freeze_pr="platform#1"), ok(unit_prs="infra#49,"), ok(unfreeze_pr="infra#100"),
       ok(unit_prs="infra#49,infra#49")],
      [True, False, False, False, False, False, False, False, False])
check("  no hour refused: nothing in the arguments reads the clock (five hours were refused for jobs of minutes, 2026-12-25)",
      [x for x in first if "date" in x], [])

# which steps merge, and when a pull request may
inc = [(t["name"], t.get("vars", {}).get("pr_merge"), t.get("vars", {}).get("pr"), t.get("loop"))
       for _, t in tasks if t.get("ansible.builtin.include_tasks") == "tasks/store-unit-pr.yml"]
check("the read pass merges nothing (every PR, in order); the freeze, the unit's and the unfreeze each merged",
      [(n.split(" ")[1] if n.startswith("The ") else n[:5], m, p, l) for n, m, p, l in inc],
      [("Every", False, None, "{{ store_unit_prs }}"), ("freeze", True, "{{ freeze_pr }}", None),
       ("unit", True, None, "{{ unit_prs.split(',') }}"), ("unfreeze", True, "{{ unfreeze_pr }}", None)])
prs = render(T("The bot's token")["ansible.builtin.set_fact"]["store_unit_prs"], **args)
check("  the read pass reads the freeze, the unit's and the unfreeze", prs, ["infra#100", "infra#49", "platform#69", "infra#101"])
block = next(t for t in pr if t["name"].startswith("Merged at the head read"))
check("  merged only when asked (pr_merge true; false and the string \"false\" merge nothing)",
      [condition([block["when"]], pr_merge=v) for v in (True, False, "false")], [True, False, False])
ready = next(t for t in pr if t["name"].startswith("Open, mergeable and green"))
G = (("ci/woodpecker/push/ci", "success"),)
def is_ready(state="open", mergeable=True, statuses=G, base="main"):
    st = {"json": [{"context": c, "status": s} for c, s in statuses]}
    return condition(ready["ansible.builtin.assert"]["that"],
                     _pr={"json": {"state": state, "mergeable": mergeable, "base": {"ref": base}}},
                     _ci=render(ready["vars"]["_ci"], _st=st))
check("a pull request merged only open, against main, mergeable and green: refused red, pending, with no ci/ context,"
      " closed, unmergeable, against another branch",
      [is_ready(), is_ready(statuses=(("ci/woodpecker/push/ci", "failure"),)),
       is_ready(statuses=(("ci/woodpecker/push/ci", "pending"), ("ci/woodpecker/push/ci", "success"))),
       is_ready(statuses=(("renovate/stability-days", "success"),)), is_ready(state="closed"), is_ready(mergeable=False),
       is_ready(mergeable="false"), is_ready(base="freeze/x")],
      [True, False, False, False, False, False, False, False])
read = next(t for t in pr if t["name"].startswith("Read - open"))
check("  read again while Forgejo tests it (mergeable false after another merge), for a minute",
      (read["until"], read["retries"], read["delay"]), ("_pr.json.mergeable | bool", 10, 6))
ci = lambda statuses: render(ready["vars"]["_ci"], _st={"json": [{"context": c, "status": s} for c, s in statuses]})
check("  green: ci/'s latest success after an older failure; red: a failure after a success; another context ignored",
      [ci([("ci/woodpecker/push/ci", "success"), ("ci/woodpecker/push/ci", "failure")]),
       ci([("ci/woodpecker/push/ci", "failure"), ("ci/woodpecker/push/ci", "success")]),
       ci([("renovate/stability-days", "pending"), ("ci/woodpecker/push/ci", "success")])],
      [["success"], ["failure"], ["success"]])
merge, commit, record = block["block"]
body = merge["ansible.builtin.uri"].get("body", {})
uris = [t["ansible.builtin.uri"] for t in pr if "ansible.builtin.uri" in t] + [t["ansible.builtin.uri"] for t in block["block"] if "ansible.builtin.uri" in t]
check("  every Forgejo call as the bot, its token as the password (out of the log), no redirect followed",
      [(u.get("url_username"), u.get("url_password"), u.get("force_basic_auth"), u.get("follow_redirects"), "headers" in u) for u in uris],
      [("renovate-bot", "{{ store_unit_token }}", True, "none", False)] * 4)
check("  merged at the head it read, as a merge commit (a POST)",
      (body.get("head_commit_id"), body.get("Do"), merge["ansible.builtin.uri"].get("method")), ("{{ _pr.json.head.sha }}", "merge", "POST"))
fw = lambda merged, sha: condition([commit["failed_when"]], _merged={"json": {"merged": merged, "merge_commit_sha": sha}})
check("  the merge confirmed: not merged, or no merge commit - failed", [fw(True, "m1"), fw(False, "m1"), fw(True, None)], [False, True, True])
rec = render(record["ansible.builtin.set_fact"]["store_unit_merged"], pr="infra#98", store_unit_merged={"platform": "p1"},
             _merged={"json": {"merge_commit_sha": "m1"}}, _pr={"json": {"head": {"sha": "h1"}}})
check("  the merge commit recorded under its repo (not the head, the others kept)", rec, {"platform": "p1", "infra": "m1"})
merged = {"infra": "a1", "platform": "b2"}
env = lambda prefix: {k: render(v, store_unit_merged=merged) for k, v in T(prefix)["environment"].items()}
check("each verify waits for the merge commits, settles, holds nothing; one look before"
      " the freeze", [env("Production well before the freeze"), env("Argo runs the freeze"), env("Argo runs the unit"),
                     env("Argo runs the unfreeze")],
      [{"UPGRADE_VERIFY_SETTLE": "0", "UPGRADE_VERIFY_HOLD": "0"},
       {"UPGRADE_VERIFY_SETTLE": "30", "UPGRADE_VERIFY_HOLD": "0", "UPGRADE_VERIFY_REVISIONS": "infra=a1"},
       {"UPGRADE_VERIFY_SETTLE": "30", "UPGRADE_VERIFY_HOLD": "0", "UPGRADE_VERIFY_REVISIONS": "infra=a1 platform=b2"},
       {"UPGRADE_VERIFY_SETTLE": "30", "UPGRADE_VERIFY_HOLD": "0", "UPGRADE_VERIFY_REVISIONS": "infra=a1 platform=b2"}])

# the waits, and nothing that fails let through
w = lambda prefix: {k: T(prefix).get(k) for k in ("until", "retries", "delay", "when")}
check("the waits: every writer at 0 (5 min), ScyllaDB settled (10 min), the counts read again (3 tries), every writer"
      " back (5 min); none conditional",
      [w("Every writer at 0"), w("ScyllaDB on the unit's version"), w("ScyllaDB's row counts again"), w("Every writer back")],
      [{"until": "_frozen.rc == 0", "retries": 30, "delay": 10, "when": None},
       {"until": "_scylla.rc == 0", "retries": 30, "delay": 20, "when": None},
       {"until": "_after.rc == 0", "retries": 3, "delay": 10, "when": None},
       {"until": "_back.rc == 0", "retries": 30, "delay": 10, "when": None}])
shells = [t for _, t in tasks if "ansible.builtin.shell" in t]
check("every cluster read on ten, as root, through its admin.conf (never the workstation's kubeconfig)",
      [(t["name"][:22], t.get("delegate_to"), t.get("become"), "{{ store_unit_kubectl }}" in str(t["ansible.builtin.shell"])
        or t["ansible.builtin.shell"] == "{{ store_unit_scylla_counts }}") for t in shells],
      [(t["name"][:22], "{{ store_unit_ten }}", True, True) for t in shells])
check("  the kubectl used there, and the host they are delegated to: the inventory's target", (plays[0]["vars"]["store_unit_kubectl"], plays[0]["vars"]["store_unit_ten"]),
      ("kubectl --kubeconfig /etc/kubernetes/admin.conf --request-timeout=60s", "target"))
check("  no play local by keyword (a delegated task would run here)", [p.get("connection") for p in plays if "hosts" in p], [None, None])
def loose(t):
    out = []
    for k in ("ignore_errors", "failed_when"):
        if k in t and (t[k] is True or t[k] is False or str(t[k]).strip() in ("true", "false", "False", "True")):
            out.append(k)
    return out + [x for b in t.get("block", []) for x in loose(b)]
check("nothing that fails ignored (no ignore_errors, no failed_when true/false) in the playbook or its PR tasks",
      [n for n in [t["name"] for _, t in tasks if loose(t)] + [t["name"] for t in pr if loose(t)]], [])
after = T("ScyllaDB's row counts as frozen")["ansible.builtin.assert"]["that"]
base = T("ScyllaDB's row counts, frozen")["failed_when"]
check("the counts after the unit the frozen baseline's; an empty or failed baseline refused",
      [condition([after], _after={"stdout_lines": a}, _baseline={"stdout_lines": ["x 1"]}) for a in (["x 1"], ["x 2"], [])]
      + [condition([base], _baseline={"rc": rc, "stdout_lines": l}) for rc, l in ((0, ["x 1"]), (0, []), (1, ["x 1"]))],
      [True, False, False, False, True, True])

# the Taskfile: the playbook with every argument it asserts, then the verify, then the removal
task = yaml.safe_load(open("Taskfile.yml"))["tasks"]["deploy:store-unit"]
cmds = [c if isinstance(c, str) else c["cmd"] for c in task["cmds"]]
check("the Taskfile: the playbook with its four arguments, then the verify (no hold asked for),"
      " then the snapshot removed; asked first; nothing optional",
      [len(cmds), "playbooks/store-unit.yml" in cmds[0],
       [a for a in ("unit", "freeze_pr", "unfreeze_pr", "unit_prs") if f" -e {a}={{{{.{a.upper()}}}}}" not in cmds[0]],
       "scripts/upgrade-verify.sh" in cmds[1] and "HOLD" not in cmds[1] and "UPGRADE_VERIFY_JOBS_FROM={{.STARTED}}" in cmds[1],
       task["vars"]["STARTED"]["sh"].startswith("date -u "),
       cmds[2].endswith("playbooks/volumes-snapshot.yml -e action=remove -e name=pre-{{.UNIT}} {{.CLI_ARGS}}"),
       "prompt" in task, task["requires"]["vars"]],
      [3, True, [], True, True, True, True, ["UNIT", "FREEZE_PR", "UNFREEZE_PR", "UNIT_PRS"]])

# the shell steps, rendered, against a stub kubectl (its answers in STUB_* variables; per pod: STUB_<WHAT>_<pod>)
stub = tempfile.mkdtemp()
atexit.register(shutil.rmtree, stub, True)
open(os.path.join(stub, "kubectl"), "w").write(r'''#!/bin/bash
# the flags before -n (--kubeconfig <file>, --request-timeout=...) left out: $1 -n, $2 the namespace, $3 the verb
while [ $# -gt 0 ] && [ "$1" != -n ]; do shift; done
pv() { local v="STUB_$1_${2//-/_}"; local d="STUB_$1"; printf '%s\n' "${!v:-${!d}}"; }
case "$*" in
  *"get deploy "*"availableReplicas"*) v=STUB_R_${5##*-}; a=STUB_A_${5##*-}; printf '%s %s' "${!v:-1}" "${!a-${!v:-1}}" ;;
  *"get deploy "*) v=STUB_R_${5##*-}; printf '%s' "${!v:-0}" ;;
  *"get pods -l scylla/cluster"*'items[*]'*) printf '%s' "${STUB_SCYLLA_PODS-c-0}" ;;
  *"get pods -l scylla/cluster"*'items[0]'*) set -- ${STUB_SCYLLA_PODS-c-0}; printf '%s' "${1:-}" ;;
  *"get pods"*) printf '%s' "$STUB_PODS" ;;
  *"get jobs"*) v=STUB_JOBS_${2//-/_}; printf '%s' "${!v:-}" ;;
  *"sctool tasks -c schnappy-production/schnappy-production-scylla"*) [ -z "${STUB_SCTOOL_FAILS:-}" ] || exit 1; printf '%s\n' "$STUB_TASKS" ;;
  *"get scyllacluster"*"spec.version"*) printf '%s' "$STUB_WANT" ;;
  *"get scyllacluster"*'type=="Available"'*) printf '%s' "${STUB_AVAILABLE:-True}" ;;
  *"get scyllacluster"*'type=="Degraded"'*) printf '%s' "${STUB_DEGRADED:-False}" ;;
  *"get scyllacluster"*'type=="Progressing"'*) printf '%s' "${STUB_PROGRESSING:-False}" ;;
  *"scylla --version"*) pv VERSION "$4" ;;
  *"nodetool status"*) pv STATUS "$4" ;;
  *"nodetool describecluster"*) pv DESCRIBE "$4" ;;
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
V = dict(vars0, store_unit_ten="ten")
gone = render(T("Every writer at 0")["ansible.builtin.shell"], **V)
back = render(T("Every writer back")["ansible.builtin.shell"], **V)
check("the writers frozen are the five that write to a store", vars0["store_unit_writers"], ["monitor", "admin", "chat", "chess", "masi"])
P = lambda *pods: "".join(f"{rs} {p} {ph}\n" for rs, p, ph in pods)
check("frozen: every writer at 0, none of its pods left - passed; one still at 1 (the freeze half applied) - waited for;"
      " a writer's pod running or terminating - waited for; a finished one (Failed, Succeeded), another app's (masi's"
      " browser, the site) - passed",
      [sh(gone, STUB_PODS=P(("schnappy-production-site-946d944d8", "site-1", "Running")))[0],
       sh(gone, STUB_R_chat="1", STUB_PODS="")[0],
       sh(gone, STUB_PODS=P(("schnappy-production-masi-6c9f7d8b5", "masi-x", "Running")))[0],
       sh(gone, STUB_PODS=P(("schnappy-production-chat-6c9f7d8b5", "chat-x", "Failed"),
                            ("schnappy-production-admin-1a2b3c4d5", "admin-x", "Succeeded")))[0],
       sh(gone, STUB_PODS=P(("schnappy-production-masi-browser-645665bb4", "b-1", "Running"), ("schnappy-production-site-1", "s", "Running")))[0]],
      [0, 1, 1, 0, 0])
check("back: every writer at its count and all available - passed; one still at 0 (the wrong unfreeze), one not all"
      " available - waited for", [sh(back)[0], sh(back, STUB_R_chat="0")[0], sh(back, STUB_R_masi="2", STUB_A_masi="1")[0],
                                 sh(back, STUB_R_masi="2", STUB_A_masi="")[0]], [0, 1, 1, 1])
# no store backup running: a backup's end waited for, never the clock (five hours were refused for jobs of minutes)
bk = render(T("No store backup running")["ansible.builtin.shell"], **V)
ROW = lambda task, status: f"| {task:<40} | a=b | 0 3 * * * |  | UTC | 12 | 0 | 25 Dec 26 03:00:25 UTC |  | {status:<7} | 26 Dec 26 03:00:00 UTC |\n"
TASKS = lambda **st: ("+---+\n| Task | Labels | Schedule | Window | Timezone | Success | Error | Last Success | Last Error | Status | Next |\n+---+\n"
                      + "".join(ROW(n, st.get(n.split("/")[0], "DONE")) for n in ("backup/schnappy-production-daily-backup", "healthcheck/cql",
                                                                                  "repair/schnappy-production-weekly-repair")) + "+---+")
JOB = lambda ns, name, owner, active: f"{ns}/{name} {owner} {active}\n"
check("no store backup running: nothing running - passed, said; a backup CronJob's run active in either namespace - waited"
      " for, named; a finished run of it, another CronJob's run (the hyperfoil load), a Job of no CronJob - passed",
      [sh(bk, STUB_TASKS=TASKS()),
       sh(bk, STUB_TASKS=TASKS(), STUB_JOBS_schnappy_production=JOB("schnappy-production", "schnappy-production-kafka-backup-29012310", "CronJob/schnappy-production-kafka-backup", "1")),
       sh(bk, STUB_TASKS=TASKS(), STUB_JOBS_schnappy_infra=JOB("schnappy-infra", "schnappy-clickhouse-backup-29012295", "CronJob/schnappy-clickhouse-backup", "1"))[0],
       sh(bk, STUB_TASKS=TASKS(), STUB_JOBS_schnappy_production=JOB("schnappy-production", "schnappy-production-kafka-backup-29012310", "CronJob/schnappy-production-kafka-backup", "")
          + JOB("schnappy-production", "schnappy-production-hyperfoil-load-29012340", "CronJob/schnappy-production-hyperfoil-load", "1")
          + JOB("schnappy-production", "k6-smoke", "/", "1"))[0]],
      [(0, "no store backup running\n"), (1, "still running: job schnappy-production/schnappy-production-kafka-backup-29012310\n"), 1, 0])
check("  Scylla Manager's backup or repair of the cluster running or stopping - waited for, named; its health checks"
      " running - passed; its tasks not read (the call fails, no table) - not passed",
      [sh(bk, STUB_TASKS=TASKS(backup="RUNNING")), sh(bk, STUB_TASKS=TASKS(repair="STOPPING"))[0], sh(bk, STUB_TASKS=TASKS(healthcheck="RUNNING"))[0],
       sh(bk, STUB_TASKS="", STUB_SCTOOL_FAILS="1")[0] != 0, sh(bk, STUB_TASKS="Error: not found")[0]],
      [(1, "still running: \nScylla Manager backup/schnappy-production-daily-backup RUNNING\n"), 1, 0, True, 1])
check("  it is waited for by its end: read again every 10 s, 30 minutes at most; the namespaces the backup CronJobs run in",
      ({k: T("No store backup running").get(k) for k in ("until", "retries", "delay")}, vars0["store_unit_backup_ns"]),
      ({"until": "_backups.rc == 0", "retries": 180, "delay": 10}, ["schnappy-production", "schnappy-infra"]))
counts = render(vars0["store_unit_scylla_counts"], **V)
TB = (" keyspace_name | table_name\n---------------+------------\n system | local\n system_schema | tables\n system_auth | roles\n"
      " system_traces | events\n system_distributed | cdc\n audit | audit_log\n chat | messages\n chat | reactions\n\n(8 rows)")
check("the row counts: each user table's, every system_* and the audit keyspace left out, read past cqlsh's warning",
      sh(counts, STUB_TABLES=TB), (0, "chat.messages 5\nchat.reactions 0\n"))
check("  a count not read, or no ScyllaDB pod: refused",
      [sh(counts, STUB_TABLES=TB, STUB_NOCOUNT="1")[0] != 0, sh(counts, STUB_TABLES=TB, STUB_SCYLLA_PODS="")[0] != 0], [True, True])
scylla = render(T("ScyllaDB on the unit's version")["ansible.builtin.shell"], **V)
good = dict(STUB_WANT="2026.3.6", STUB_VERSION="2026.3.6-0.20261201.abc", STUB_SCYLLA_PODS="c-0 c-1",
            STUB_STATUS="Datacenter: datacenter1\nUN 10.0.0.1 900 KB 256 ? id rack1",
            STUB_DESCRIBE="Cluster Information:\n\tSchema versions:\n\t\t7bd3-x: [10.0.0.1]\n")
run = lambda **kw: sh(scylla, **{**good, **kw})[0]
check("ScyllaDB checked on every node: passed as set; refused no pod listed, the old version, a version that only"
      " starts alike, no version set, a second node on the old one, a node DN, two schema versions, the cluster Degraded"
      " or Progressing",
      [run(), run(STUB_SCYLLA_PODS=""), run(STUB_VERSION="2026.2.11-0.20261110.13f"), run(STUB_WANT="2026.3", STUB_VERSION="2026.30.1-0.x"),
       run(STUB_WANT=""), run(STUB_VERSION_c_1="2026.2.11-0.20261110.13f"),
       run(STUB_STATUS_c_1="UN 10.0.0.1 x\nDN 10.0.0.2 y"),
       run(STUB_DESCRIBE="\tSchema versions:\n\t\ta: [10.0.0.1]\n\t\tb: [10.0.0.2]\n"), run(STUB_DEGRADED="True"),
       run(STUB_PROGRESSING="True")],
      [0, 1, 1, 1, 1, 1, 1, 1, 1, 1])
print("store-unit: " + ("ALL-PASS" if fails == 0 else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_STOREUNIT
