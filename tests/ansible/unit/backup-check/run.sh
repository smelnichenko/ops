#!/bin/bash
# tests/ansible/copy/backup-check.yml's judgments, each task as Ansible renders it from the playbook, the shell run
# against a kubectl stub:
#   - the backup started: the schedule's template, 1 h to live;
#   - the verdict: no volume backup at all (pods are left out), something backed up - an empty backup fails.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PY_BACKUP_CHECK'
import atexit, json, os, shutil, subprocess, sys, tempfile
sys.path.insert(0, "tests/ansible/unit")
from plays import load, tasks  # noqa: E402
from templar import as_loaded, render  # noqa: E402
fails = 0


def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))


F = "tests/ansible/copy/backup-check.yml"
play = load(F)[0]
ts = {t.get("name"): t for t in tasks(load(F))}
pv = play["vars"]
W = tempfile.mkdtemp()
atexit.register(shutil.rmtree, W, True)
os.makedirs(f"{W}/bin")
# kubectl: `get podvolumebackups` prints $PVBS; the backup's items $ITEMS
with open(f"{W}/bin/kubectl", "w") as f:
    f.write("""#!/bin/bash
case "$*" in
  *" get podvolumebackups.velero.io "*) cat "$PVBS" ;;
  *" get backups.velero.io "*itemsBackedUp*) cat "$ITEMS" ;;
  *) echo "kubectl stub: $*" >&2; exit 9 ;;
esac
""")
os.chmod(f"{W}/bin/kubectl", 0o755)


def run(name, files=None, **variables):
    """The task's shell and environment as Ansible renders them, run with the stub first on PATH: (rc, stdout, stderr)."""
    t = ts[name]
    variables = {**as_loaded(pv), **variables}
    variables["kubectl"] = render(pv["kubectl"], **variables)
    cmd = render(t["ansible.builtin.shell"]["cmd"], **variables)
    env = {k: str(render(v, **variables)) for k, v in (t.get("environment") or {}).items()}
    for k, text in (files or {}).items():
        open(f"{W}/{k}", "w").write(text)
        env[k] = f"{W}/{k}"
    r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True,
                       env={**os.environ, **env, "PATH": f"{W}/bin:" + os.environ["PATH"]})
    return r.returncode, r.stdout.strip(), r.stderr.strip()


def schedule(**template):
    return {"stdout": json.dumps({"spec": {"template": {"includedNamespaces": ["schnappy-production"], **template}}})}


PODS_OUT = schedule(excludedResources=["pods"], defaultVolumesToFsBackup=False)

# --- the backup started -------------------------------------------------------------------------------------------
start = ts["Start a backup from it"]["kubernetes.core.k8s"]["definition"]["spec"]
check("the backup: the schedule's template, 1 h to live",
      render(start, _schedule=PODS_OUT), {**json.loads(PODS_OUT["stdout"])["spec"]["template"], "ttl": "1h"})

# --- the verdict --------------------------------------------------------------------------------------------------
VERDICT = "No volume backed up - pods are left out - and something backed up"
CREATED = {"result": {"metadata": {"name": "upgrade-check-1"}}}


def pvb(name, volume, phase):
    return {"spec": {"pod": {"namespace": "schnappy-production", "name": name}, "volume": volume},
            "status": {"phase": phase}}


def verdict(pvbs, items="120"):
    rc, out, err = run(VERDICT, files={"PVBS": json.dumps({"items": pvbs}), "ITEMS": items}, _created=CREATED)
    return rc, out


check("no volume backup, items backed up: passed", verdict([])[0], 0)
rc, out = verdict([pvb("valkey-0", "data", "Completed")])
check("  a volume backup though pods are left out: failed, named", (rc, "schnappy-production/valkey-0:data" in out), (1, True))
check("  nothing backed up (no item): failed", verdict([], items="0")[0], 1)
print("backup-check: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_BACKUP_CHECK
