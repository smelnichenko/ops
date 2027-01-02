#!/bin/bash
# scripts/vagrant-gitops-mirror.py's two refusals that keep the copy off production: a --forgejo outside the Vagrant
# network refused before any API call; a production address the rewrite left (a gap in its map, simulated) stops the
# push; a ref holding a symlink refused before its tree is read or rewritten. Each with its control: a Vagrant Forgejo
# goes on to the API, a full map leaves the Vagrant address, plain files go on.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
exec python3 - "$PWD" <<'PY_MIRROR_REFUSALS'
import importlib.machinery, importlib.util, os, subprocess, sys, tempfile
import atexit, shutil  # each temp dir below removed at exit
ops = sys.argv[1]
L = importlib.machinery.SourceFileLoader("mirror", os.path.join(ops, "scripts", "vagrant-gitops-mirror.py"))
m = importlib.util.module_from_spec(importlib.util.spec_from_loader("mirror", L))
L.exec_module(m)
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
class Stop(Exception):
    pass
calls = []
def api(*a, **k):
    calls.append(a)
    raise Stop()
m.api = api
def main_with(forgejo):
    calls.clear()
    # the development set: no subset read from an infra beside this checkout (a test tree has none)
    sys.argv = ["mirror", "--forgejo", forgejo, "--set", "development"]
    try:
        m.main()
        return "returned"
    except SystemExit as e:
        return "REFUSED" if "REFUSED" in str(e.code) else f"exit {e.code}"
    except Stop:
        return "api"
check("a production Forgejo (pi1 on the LAN): refused, no API call", (main_with("192.168.11.4:3000"), len(calls)),
      ("REFUSED", 0))
check("a name, not an address: refused, no API call", (main_with("git.pmon.dev:443"), len(calls)), ("REFUSED", 0))
check("control: the Vagrant Forgejo goes on to the API", (main_with("192.168.56.20:3000"), len(calls)), ("api", 1))
# no --forgejo: the copy's VIP and Forgejo admin as its inventory names them (read, not restated in the script)
import yaml  # noqa: E402
inv = yaml.safe_load(open(os.path.join(ops, "deploy", "ansible", "inventory", "vagrant.yml")))["all"]["vars"]
seen = []
m.api = lambda host, user, password, *a, **k: seen.append((host, user, password)) or (_ for _ in ()).throw(Stop())
sys.argv = ["mirror", "--set", "development"]
try:
    m.main()
except Stop:
    pass
m.api = api
check("no --forgejo: the inventory's VIP and admin used", seen[:1],
      [(f"{inv['keepalived_vip']}:3000", inv["forgejo_admin_user"], inv["forgejo_admin_password"])])
def rewrite(gap):
    t = tempfile.mkdtemp()
    atexit.register(shutil.rmtree, t, True)
    g = lambda *a: subprocess.run(["git", "-C", t, *a], check=True, capture_output=True)
    g("init", "-q")
    open(os.path.join(t, "values.yaml"), "w").write("vault: https://192.168.11.9:8200\n")
    g("add", "values.yaml")
    saved = (m.ADDRESS_MAP, m.PROD_LAN_PREFIX)
    if gap:
        m.ADDRESS_MAP, m.PROD_LAN_PREFIX = [], ("192.168.11.", "192.168.11.")
    try:
        m.isolate_from_production(t)
        return "rewritten", open(os.path.join(t, "values.yaml")).read().strip()
    except SystemExit as e:
        return "stopped", "production addresses left" in str(e.code)
    finally:
        m.ADDRESS_MAP, m.PROD_LAN_PREFIX = saved
check("a production address the rewrite missed: stopped, said", rewrite(True), ("stopped", True))
check("control: the full map rewrites it", rewrite(False), ("rewritten", "vault: https://192.168.56.9:8200"))
def links(kind):
    t = tempfile.mkdtemp()
    atexit.register(shutil.rmtree, t, True)
    g = lambda *a: subprocess.run(["git", "-C", t, *a], check=True, capture_output=True)
    g("init", "-q")
    os.makedirs(os.path.join(t, "clusters"))
    open(os.path.join(t, "clusters", "values.yaml"), "w").write("a: 1\n")
    if kind == "symlink":
        os.symlink("/home/sm/.ssh/config", os.path.join(t, "clusters", "x.yaml"))
    g("add", "-A")
    try:
        m.refuse_links("infra", t)
        return "on"
    except SystemExit as e:
        return "REFUSED" if "REFUSED" in str(e.code) and "clusters/x.yaml" in str(e.code) else f"exit {e.code}"
check("a ref holding a symlink (under clusters/): refused before any rewrite - never written through as the operator",
      links("symlink"), "REFUSED")
check("control: plain files go on", links("plain"), "on")
print("mirror-refusals: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_MIRROR_REFUSALS
