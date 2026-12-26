#!/usr/bin/env python3
"""ansible-versions.py - the Ansible a run uses: ansible-core and the ansible package in the project's venv
(deploy/ansible/venv), printed as JSON. The collections are the ansible package's own (nothing is installed from
Ansible Galaxy): their versions are that package's.

  --check   each as requirements.txt pins it: the differences named, exit 1 (deploy:install's status: it installs
            again on any)
  --root    another deploy/ansible (a test's fixture)
"""
import json
import os
import re
import subprocess
import sys

OPS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMES = ("ansible-core", "ansible")


def versions(root):
    out = subprocess.run([os.path.join(root, "venv", "bin", "python3"), "-c",
                          "import importlib.metadata as m; print(m.version('ansible-core'), m.version('ansible'))"],
                         capture_output=True, text=True)
    core, package = out.stdout.split() if out.returncode == 0 and len(out.stdout.split()) == 2 else (None, None)
    return {"ansible-core": core, "ansible": package}


def pinned(root):
    pins = dict(re.findall(r"(?m)^([a-z-]+)==(\S+)$", open(os.path.join(root, "requirements.txt")).read()))
    return {name: pins.get(name) for name in NAMES}


def main():
    args = sys.argv[1:]
    root = os.path.join(OPS, "deploy", "ansible")
    if "--root" in args:
        root = args[args.index("--root") + 1]
        del args[args.index("--root"):args.index("--root") + 2]
    if args not in ([], ["--check"]):
        sys.exit(__doc__)
    have = versions(root)
    if not args:
        print(json.dumps(have))
        return
    want = pinned(root)
    diff = [f"{k}: {have[k]}, pinned {want[k]}" for k in NAMES if have[k] != want[k]]
    if diff:
        sys.exit("the Ansible installed is not the pinned one: " + "; ".join(diff))


if __name__ == "__main__":
    main()
