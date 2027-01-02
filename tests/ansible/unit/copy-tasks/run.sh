#!/bin/bash
# The Vagrant copy's tasks (Taskfile.yml test:copy:*) as go-task holds them: each one's commands in order, with the
# flags that make it mean something - a change's settle on the pushed commits (expect_mirror) with the apps the build
# recorded or recorded anew (APPS_CHANGED), the copy's deciding settle values (COPY_SETTLE); an ops playbook behind the
# Vagrant guard in the same run, both isolations put back after it; the copy's refs recorded where it changes; the
# inventory after a change judged as a change's. And scripts/copy-refs.sh, what test:copy:check run on its own reads:
# the refs, and whether the copy carries a change.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PY_COPY_TASKS'
import atexit, os, re, shutil, subprocess, sys, tempfile
import yaml
fails = 0


def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))


T = yaml.safe_load(open("Taskfile.yml"))["tasks"]


def cmds(name):
    out = []
    for c in T[name].get("cmds") or []:
        if isinstance(c, dict) and "task" in c:
            out.append(("task", c["task"], c.get("vars") or {}))
        else:
            out.append(("cmd", " ".join(str(c.get("cmd", c) if isinstance(c, dict) else c).split()), {}))
    return out


def index(seq, pattern):
    """The first command matching the regex, by position (-1: none)."""
    return next((i for i, (_, c, _) in enumerate(seq) if re.search(pattern, c)), -1)


def ordered(seq, *patterns):
    at = [index(seq, p) for p in patterns]
    return all(i >= 0 for i in at) and at == sorted(at) and len(set(at)) == len(at)


SETTLE = r"copy/argo-settled\.yml"
# every check after a step - or, CHECK=no, none there: a unit of several steps runs them once, after its last
CHECKS = r"^\{\{if eq \.CHECK \"no\"\}\}_copy:checks-at-the-end\{\{else\}\}test:copy:check\{\{end\}\}$"
argo, change, check_, playbook = cmds("test:copy:argo"), cmds("test:copy:change"), cmds("test:copy:check"), \
    cmds("test:copy:playbook")
# test:copy:argo: its refs (main unless given) checked first, mirrored as the production set, the set and the refs
# recorded, the build's settle
REFS = r"\{\{\.INFRA_REF\}\} \{\{\.PLATFORM_REF\}\}"
check("test:copy:argo: its refs checked, mirrored as the production set, the set recorded, the refs recorded, the build's "
      "settle (apps recorded), the inventory judged against production's, then kept as the baseline a change is judged "
      "from; its refs main unless given",
      (ordered(argo, r"copy-main-current\.sh \.\./infra:\{\{\.INFRA_REF\}\} \.\./platform:\{\{\.PLATFORM_REF\}\}$",
               r"--set production --infra-ref \{\{\.INFRA_REF\}\} --platform-ref \{\{\.PLATFORM_REF\}\}$",
               r"^echo production > \.copy/copy-set$", r"copy-refs\.sh set " + REFS + "$", SETTLE,
               r"^scripts/inventory-diff\.sh tests/ansible/copy/prod-inventory\.txt "
               r"\.copy/vagrant-inventory\.txt", r"^cp \.copy/vagrant-inventory\.txt \.copy/vagrant-inventory-build\.txt$"),
       argo[index(argo, SETTLE)][1].endswith(
           "-e expect_mirror=true -e record_apps=true -e restart_stage=build-$(date +%Y%m%d%H%M%S) {{.COPY_SETTLE}}"),
       [T["test:copy:argo"]["vars"][v] for v in ("INFRA_REF", "PLATFORM_REF")]),
      (True, True, ['{{.INFRA_REF | default "main"}}', '{{.PLATFORM_REF | default "main"}}']))
build = cmds("test:copy:build")
check("test:copy:build: the set refused unless production or development, its refs checked, then the record of what "
      "the copy ran cleared, then production read; the development subset on it last, for SET=development alone",
      (ordered(build, r"^case \"\{\{\.SET\}\}\" in production\|development\)",
               r"^scripts/copy-main-current\.sh \.\./infra:\{\{\.INFRA_REF\}\} \.\./platform:\{\{\.PLATFORM_REF\}\}$",
               r"^scripts/copy-refs\.sh reset$", r"^test:copy:inventory$", r"^test:copy:argo$",
               r"^scripts/copy-snapshot\.sh proven$",
               r'^\[ "\{\{\.SET\}\}" = production \] \|\| task test:copy:development INFRA_REF=\{\{\.INFRA_REF\}\} '
               r"PLATFORM_REF=\{\{\.PLATFORM_REF\}\}$"),
       T["test:copy:build"]["vars"]["SET"]), (True, '{{.SET | default "production"}}'))
# test:copy:change
s = change[index(change, SETTLE)][1]
check("test:copy:change: the refs checked against origin/main, recorded, the mirror, the leftovers a moved chart "
      "dropped deleted (Argo on its new version first), the settle, the "
      "inventory as the change left it (before any check), then every check",
      ordered(change, r"copy-main-current\.sh \.\./infra:\{\{\.INFRA_REF\}\} \.\./platform:\{\{\.PLATFORM_REF\}\}$",
              r"copy-refs\.sh set '\{\{\.INFRA_REF\}\}' '\{\{\.PLATFORM_REF\}\}'",
              r"--infra-ref \{\{\.INFRA_REF\}\} --platform-ref \{\{\.PLATFORM_REF\}\}",
              r"^scripts/upgrade-leftovers\.py --on copy --base main --head \{\{\.INFRA_REF\}\}$", SETTLE, r"^scripts/vagrant-inventory\.sh && cp \.copy/vagrant-inventory\.txt \.copy/vagrant-inventory-after-change\.txt$",
              CHECKS), True)
check("  its settle: on the pushed commits, the apps by APPS_CHANGED, its own stage, the deciding values",
      [f in s for f in ("-e expect_mirror=true",
                        '{{if eq .APPS_CHANGED "true"}}-e record_apps=true{{else}}-e expect_apps=true{{end}}',
                        "-e restart_stage=change-$(date +%Y%m%d%H%M%S)", "{{.COPY_SETTLE}}")], [True] * 4)
check("  every check after it, as a change's, on its refs and its pools",
      change[-1][2], {"INFRA_REF": "{{.INFRA_REF}}", "PLATFORM_REF": "{{.PLATFORM_REF}}", "CHANGE": "yes",
                      "SCRAPE_POOLS_GONE": "{{.SCRAPE_POOLS_GONE}}"})
# test:copy:playbook
p = playbook[index(playbook, SETTLE)][1]
check("test:copy:playbook: the refs marked first, the guard and the playbook in ONE run (production's environment left "
      "out), the Pis' and the cluster's isolation put back, the settle, the inventory as it left the copy, every check",
      ordered(playbook, r"copy-refs\.sh playbook '\{\{\.PLAYBOOK\}\}'$",
              r"^env -i HOME=\"\$HOME\" PATH=\"\$PATH\" bash -c 'cd deploy/ansible && .*vagrant-only-play\.yml "
              r"playbooks/\{\{\.PLAYBOOK\}\} \{\{\.ARGS\}\}'$", r"tests/ansible/isolate-pis\.yml$",
              r"copy/isolate-cluster\.yml$", SETTLE,
              r"^scripts/vagrant-inventory\.sh && cp \.copy/vagrant-inventory\.txt \.copy/vagrant-inventory-after-change\.txt$", CHECKS), True)
check("  its settle: the recorded apps, its own stage, the deciding values; the check after it a change's",
      ([f in p for f in ("-e expect_apps=true", "-e restart_stage=playbook-$(date +%Y%m%d%H%M%S)",
                         "-e restarts_expected={{.RESTARTS_EXPECTED}}", "{{.COPY_SETTLE}}")],
       playbook[-1][2].get("CHANGE"), T["test:copy:playbook"].get("requires", {}).get("vars")),
      ([True] * 4, "yes", ["PLAYBOOK"]))
check("  the checks after a step: on unless CHECK=no (the default yes, in both tasks); what runs in their place is internal and "
      "runs no check",
      ([T[n]["vars"].get("CHECK") for n in ("test:copy:change", "test:copy:playbook")],
       T["_copy:checks-at-the-end"].get("internal"),
       [c for _, c, _ in cmds("_copy:checks-at-the-end") if "check" in c and not c.startswith("echo ")]),
      (['{{.CHECK | default "yes"}}'] * 2, True, []))
# test:copy:check
c0 = check_[index(check_, SETTLE)][1]
check("test:copy:check: the lock, then settled (pushed commits, recorded apps, its own stage), the parallel checks with the "
      "pools, the inventory last",
      ([f in c0 for f in ("-e expect_mirror=true", "-e expect_apps=true", "-e restart_stage=check-$(date +%Y%m%d%H%M%S)")],
       ordered(check_, r"^scripts/copy-lock\.sh$", SETTLE, r"^COPY_SCRAPE_POOLS_GONE='\{\{\.SCRAPE_POOLS_GONE\}\}' scripts/copy-checks\.sh "
                               r"'\{\{\.INFRA_REF\}\}' '\{\{\.PLATFORM_REF\}\}'$", r"vagrant-inventory\.sh$",
               r"copy-change-inventory\.sh \"\$\(scripts/copy-set-inventory\.sh\)\" \.copy/vagrant-inventory-build\.txt "
               r"\\? \.copy/vagrant-inventory-after-change\.txt \.copy/vagrant-inventory\.txt \{\{\.ALLOWED_MISSING\}\}")),
      ([True] * 3, True))
# the serial checks, each exactly its playbook on the copy - none in check mode, none tolerated, in this order
PB = "cd deploy/ansible && venv/bin/ansible-playbook -i inventory/vagrant.yml "
# production's playbooks among them as test:copy:playbook runs one: the Vagrant guard first, without ops/.env
GUARDED = ("env -i HOME=\"$HOME\" PATH=\"$PATH\" bash -c 'cd deploy/ansible && venv/bin/ansible-playbook -i "
           "inventory/vagrant.yml ../../tests/ansible/vagrant-only-play.yml playbooks/%s'")
plays_of = lambda task: [c for _, c, _ in cmds(task) if (c.startswith(PB) or c.startswith(GUARDED.split("%s")[0])) and "argo-settled" not in c]
COPY = PB + "../../tests/ansible/copy/"
check("  one after another first, what must not run beside anything: a kill for memory named by the OOM watch, the certificates, the offsite mirror's check (it moves "
      "the Pis' VIP), the planted states and production's runs on them - each its playbook exactly, in order",
      plays_of("test:copy:check"),
      [COPY + "oom-report-check.yml", COPY + "cert-check.yml", COPY + "offsite-mirror-check.yml", COPY + "forgejo-plant.yml"]
      + [GUARDED % f for f in ("setup-pi-services.yml --tags forgejo-config", "forgejo-doctor.yml --check",
                               "forgejo-doctor.yml -e forgejo_orphans_expected=1", "setup-velero.yml")])
check("  then its lanes side by side (a task's deps run together), after the serial part and before the inventory",
      (T["_copy:check:lanes"].get("deps"), T["_copy:check:lanes"].get("internal"), T["_copy:check:lanes"].get("cmds"),
       ordered(check_, r"setup-velero\.yml'$", r"^_copy:check:lanes$", r"vagrant-inventory\.sh$")),
      (["_copy:check:data", "_copy:check:light", "_copy:check:pis"], True, None, True))
LOCK = "scripts/copy-lock.sh"
check("  the data lane: the cluster's backups and each restore, one at a time (the node's memory as in a row)",
      ([c for _, c, _ in cmds("_copy:check:data")], T["_copy:check:data"].get("internal")),
      ([LOCK] + [COPY + f for f in ("barman-check.yml", "restore-check.yml", "backup-check.yml",
                                    "backup-check.yml -e schedule=velero-full-weekly")]
       + [PB + "playbooks/scylla-backup-check.yml", COPY + "scylla-restore-check.yml", COPY + "clickhouse-restore-check.yml"], True))
light = [c for _, c, _ in cmds("_copy:check:light")]
check("  the light lane: the etcd snapshot, the mesh's two checks, the sweeper's",
      (light[0], "scripts/etcd-backup-now.sh" in light[1], light[2:], T["_copy:check:light"].get("internal")),
      (LOCK, True, [COPY + "mesh-policy-audit.yml", COPY + "mesh-enforced.yml", COPY + "sweeper-check.yml"], True))
check("  the Pis' lane: a refused database login, then what the planted states and production's runs left",
      ([c for _, c, _ in cmds("_copy:check:pis")], T["_copy:check:pis"].get("internal")),
      ([LOCK, "tests/ansible/copy/db-login-refused.sh", COPY + "forgejo-check.yml"], True))
# the offsite git mirror installed on the copy as production's deploy:velero does it, before the checks read it
velero = [c for _, c, _ in argo if c == PB + "playbooks/setup-velero.yml"]
check("test:copy:argo: production's setup-velero.yml once", len(velero), 1)
v = T["test:copy:check"]["vars"]
check("  run on its own: the refs and the change from copy-refs.sh, a caller's given ones first",
      (v["COPY_INFRA_REF"], v["COPY_PLATFORM_REF"], v["COPY_CHANGE"], v["INFRA_REF"], v["PLATFORM_REF"], v["CHANGE"]),
      ({"sh": "scripts/copy-refs.sh infra"}, {"sh": "scripts/copy-refs.sh platform"}, {"sh": "scripts/copy-refs.sh change"},
       "{{.INFRA_REF | default .COPY_INFRA_REF}}", "{{.PLATFORM_REF | default .COPY_PLATFORM_REF}}",
       "{{.CHANGE | default .COPY_CHANGE}}"))
last = check_[-1][1]
check("  the inventory: a change's judged by copy-change-inventory.sh, else production's for the copy's set exactly",
      bool(re.search(r'if \[ "\{\{\.CHANGE\}\}" = yes \]; then scripts/copy-change-inventory\.sh .* else '
                     r'scripts/inventory-diff\.sh "\$\(scripts/copy-set-inventory\.sh\)" \.copy/vagrant-inventory\.txt', last)),
      True)

# scripts/copy-refs.sh
W = tempfile.mkdtemp()
atexit.register(shutil.rmtree, W, True)
f = os.path.join(W, ".copy", "copy-refs")
env = {**os.environ, "COPY_REFS_FILE": f}


def refs(*a):
    r = subprocess.run(["scripts/copy-refs.sh", *a], capture_output=True, text=True, env=env)
    return r.stdout.strip() if r.returncode == 0 else f"rc={r.returncode}"


def state():
    return tuple(refs(x) for x in ("infra", "platform", "change"))


G = os.path.join(W, "git")
for r in ("infra", "platform"):
    d = os.path.join(G, r)
    subprocess.run(["git", "init", "-q", "-b", "main", d], check=True)
    for b in ("main", "fix/a", "fix/b"):
        subprocess.run(["git", "-C", d, "checkout", "-q", "-B", b], check=True)
        subprocess.run(["git", "-C", d, "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty",
                        "-m", b], check=True)
env.update(COPY_INFRA_DIR=os.path.join(G, "infra"), COPY_PLATFORM_DIR=os.path.join(G, "platform"))
sha = lambda r, b: subprocess.run(["git", "-C", os.path.join(G, r), "rev-parse", b], capture_output=True, text=True).stdout.strip()
check("copy-refs: no file - main's, no change", state(), ("main", "main", "no"))
refs("set", "main", "main")
check("  a build (main main): main's commits, no change", state(), (sha("infra", "main"), sha("platform", "main"), "no"))
refs("set", "fix/a", "main")
check("  a change of infra: its commit, a change", state(), (sha("infra", "fix/a"), sha("platform", "main"), "yes"))
was = sha("infra", "fix/a")
subprocess.run(["git", "-C", os.path.join(G, "infra"), "checkout", "-q", "fix/a"], check=True)
subprocess.run(["git", "-C", os.path.join(G, "infra"), "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q",
                "--allow-empty", "-m", "moved"], check=True)
check("  the branch moved since: the commit the copy runs, not its new tip",
      (refs("infra") == was, sha("infra", "fix/a") != was), (True, True))
check("  a ref not there: refused, the record unchanged", (refs("set", "nosuch", "main"), refs("change")), ("rc=1", "yes"))
refs("set", "main", "fix/b")
check("  a change of platform: its commit, a change", state(), (sha("infra", "main"), sha("platform", "fix/b"), "yes"))
refs("playbook", "upgrade-kubeadm.yml")
check("  a playbook on top: the commits kept, a change", (state()[1:], open(f).read().split()[2:]),
      ((sha("platform", "fix/b"), "yes"), ["playbook:upgrade-kubeadm.yml"]))
refs("set", "main", "main")
check("  main mirrored after a playbook: still a change (the playbook stays applied)", refs("change"), "yes")
refs("reset")
check("  a build from nothing (reset): main's, no change", state(), ("main", "main", "no"))
refs("playbook", "x.yml")
check("  a playbook on a copy with no record: main's refs, a change", state(), ("main", "main", "yes"))
for text, want in (("", ("main", "main")), ("fix/a@abc", ("abc", "main"))):
    open(f, "w").write(text + "\n")
    check(f"  a record {text!r}: what is missing read as main", state()[:2], want)
check("  usage refused (exit 2), the record unchanged", (refs("set", "a"), refs("playbook"), refs("bogus"), refs(),
      open(f).read().strip()), ("rc=2", "rc=2", "rc=2", "rc=2", "fix/a@abc"))
# the survival seed: ClickHouse's compatibility and users from scripts/clickhouse-expected.sh (platform main), as the
# verify gets them - the seed command itself run against stubs: the values passed, `-` an empty setting, a failed
# lookup stops it before the playbook
SEED = next(c["cmd"] for c in T["test:copy:argo"]["cmds"] if isinstance(c, dict) and "survival-check.yml -e mode=seed" in str(c.get("cmd")))
# rendered with the task's refs as a build from main has them
SEED = SEED.replace("{{.INFRA_REF}}", "main").replace("{{.PLATFORM_REF}}", "main")
SW = tempfile.mkdtemp()
atexit.register(shutil.rmtree, SW, True)
os.makedirs(f"{SW}/scripts"); os.makedirs(f"{SW}/deploy/ansible/venv/bin")
with open(f"{SW}/deploy/ansible/venv/bin/ansible-playbook", "w") as f:
    f.write('#!/bin/bash\necho "PLAYBOOK $*"\n')
os.chmod(f"{SW}/deploy/ansible/venv/bin/ansible-playbook", 0o755)


def seed_run(expected):
    with open(f"{SW}/scripts/clickhouse-expected.sh", "w") as f:
        f.write(f'#!/bin/bash\n[ "$1 $2" = "main main" ] || exit 9\n{expected}\n')
    os.chmod(f"{SW}/scripts/clickhouse-expected.sh", 0o755)
    r = subprocess.run(["bash", "-c", SEED], cwd=SW, capture_output=True, text=True)
    return r.returncode, r.stdout.strip()


check("the survival seed: compatibility and users from clickhouse-expected.sh main main (platform's and infra's); `-` none; a failed lookup stops it",
      (seed_run('echo "25.8 schnappy"'), seed_run('echo "- default,grafana"'), seed_run("exit 1")[0] != 0,
       seed_run("exit 1")[1]),
      ((0, "PLAYBOOK -i inventory/vagrant.yml ../../tests/ansible/copy/survival-check.yml -e mode=seed "
           "-e clickhouse_compat=25.8 -e clickhouse_users=schnappy"),
       (0, "PLAYBOOK -i inventory/vagrant.yml ../../tests/ansible/copy/survival-check.yml -e mode=seed "
           "-e clickhouse_compat= -e clickhouse_users=default,grafana"), True, ""))
# the host guard watches while a task works on the VMs (the radar station shares the workstation): right after the lock
check("the copy tasks on running VMs (argo, change, playbook, check): the host guard's watcher right after the lock",
      [[c for _, c, _ in cmds(n)][:2] for n in ("test:copy:argo", "test:copy:change", "test:copy:playbook", "test:copy:check")],
      [["scripts/copy-lock.sh", "scripts/copy-host-guard.sh watch"]] * 4)
# every task that boots, stops, destroys or plays on the copy's VMs (vagrant up/halt/destroy/reload/provision/ssh, the
# Vagrant inventory, the copy's scripts) takes the copy's lock first: the copy persists between runs (its base
# snapshotted, halted after a run) - a task beside a run halts it, or a revert halts the task (a nested task shares its
# caller's lock)
uses = sorted(n for n, v in T.items() if isinstance(v, dict) and re.search(
    r"\bvagrant (up|halt|destroy|reload|provision|ssh|resume)\b|inventory/vagrant\.yml|vagrant-[a-z-]+\.(sh|py)|copy-snapshot\.sh (save|revert|drop)",
    "\n".join(c for _, c, _ in cmds(n))))
# the lock's path as the task's directory reads it - and the file there
lock_at = lambda n: os.path.relpath("scripts/copy-lock.sh", T[n].get("dir") or ".")
check("every task on the copy's VMs takes the lock first (%d of them), by its path from the task's directory" % len(uses),
      [n for n in uses if not cmds(n) or cmds(n)[0][1] != lock_at(n)], [])
check("  each one's lock there, a file", [n for n in uses if not os.path.isfile(os.path.join(T[n].get("dir") or ".", lock_at(n)))], [])
# every copy task whole - each command, in order, and its vars - against expected.json beside this file: a seed dropped,
# an env -i lost (production's .env into the copy), a default moved, an argument left off passes every check above that
# reads one line. A Taskfile change to these tasks changes expected.json in the same commit (its diff is the review)
import json as _json
expected = _json.load(open("tests/ansible/unit/copy-tasks/expected.json"))
whole = lambda n: [(" ".join(str(c.get("cmd", c) if isinstance(c, dict) else c).split()) if not (isinstance(c, dict) and "task" in c)
                    else {"task": c["task"], "vars": c.get("vars") or {}}) for c in T[n].get("cmds") or []]
for n in sorted(k for k in expected if k != "COPY_SETTLE"):
    check(f"{n}: every command in order, and its vars, as expected.json", (whole(n), T[n].get("vars") or {}),
          (expected[n]["cmds"], expected[n]["vars"]))
check("COPY_SETTLE: the deciding settle's values, as expected.json",
      yaml.safe_load(open("Taskfile.yml"))["vars"]["COPY_SETTLE"], expected["COPY_SETTLE"])
print("copy-tasks: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_COPY_TASKS
