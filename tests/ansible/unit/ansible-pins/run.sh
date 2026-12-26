#!/bin/bash
# The Ansible a run uses is the one its proof records, and production's phases run on the same: ansible-core and the
# ansible package pinned in requirements.txt. The collections are that package's own - nothing is installed from
# Ansible Galaxy (thrown out 2026-12-26: an outside service every fresh install hung on), no pin file names any, and
# ansible.cfg keeps a path of the project's own, empty, so the host's shared ~/.ansible/collections is never searched.
# scripts/ansible-versions.py reads the two (--check: as pinned); deploy:install reinstalls on any difference.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 W=$W "$PY" - <<'PY'
import json, os, re, subprocess, sys
import yaml
W = os.environ["W"]
fails = 0


def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))


# nothing from Ansible Galaxy: no install of it in the Taskfile, no pin file for it
taskfile = open("Taskfile.yml").read()
check("no ansible-galaxy install anywhere in the Taskfile", re.findall(r"ansible-galaxy\s+(?:collection|role)\s+install", taskfile), [])
check("no collections pin file", os.path.exists("deploy/ansible/requirements.yml"), False)
# the project's own collection path, nothing shared: ansible.cfg's, relative to it
cfg = open("deploy/ansible/ansible.cfg").read()
check("ansible.cfg: a collections path of the project's own (the host's shared one never searched)",
      re.findall(r"(?m)^collections_path\s*=\s*(\S+)$", cfg), ["collections"])
check("that path is not committed",
      subprocess.run(["git", "check-ignore", "-q", "deploy/ansible/collections"]).returncode, 0)
inst = yaml.safe_load(open("Taskfile.yml"))["tasks"]["deploy:install"]
check("deploy:install reinstalls when the versions differ from the pins",
      any("ansible-versions.py --check" in s for s in inst.get("status") or []), True)

# ansible-versions.py on a fixture: a venv's package versions
root = os.path.join(W, "ansible")
os.makedirs(os.path.join(root, "venv", "bin"))
py = os.path.join(root, "venv", "bin", "python3")
open(py, "w").write("#!/bin/sh\necho '2.20.3 13.4.0'\n")
os.chmod(py, 0o755)
open(os.path.join(root, "requirements.txt"), "w").write("ansible==13.4.0\nansible-core==2.20.3\n")
av = lambda *a: subprocess.run(["scripts/ansible-versions.py", "--root", root, *a], capture_output=True, text=True)
r = av()
check("the versions read", json.loads(r.stdout) if r.returncode == 0 else r.stderr,
      {"ansible-core": "2.20.3", "ansible": "13.4.0"})
check("--check: as pinned", av("--check").returncode, 0)
open(os.path.join(root, "requirements.txt"), "w").write("ansible==13.5.0\nansible-core==2.20.3\n")
r = av("--check")
check("--check: the ansible package at another version - failed, named", (r.returncode, "ansible: 13.4.0, pinned 13.5.0" in r.stderr),
      (1, True))
print("ansible-pins: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY
