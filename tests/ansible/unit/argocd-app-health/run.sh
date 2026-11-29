#!/bin/bash
# setup-argocd.yml's health check for a child Application (the root app-of-apps' sync waves wait on it), run with lua
# against Applications shaped as Argo writes them: Progressing while the child's status was compared to another spec (a
# targetRevision the root just moved - a single source, or a multi-source app whose comparedTo carries an empty source
# beside its sources), while its sync runs, or while it is OutOfSync with automated sync to come; then its own health
# (the istio-1.32 review, 2026-11-29: istio-base moved to 1.32 still read Healthy, and istiod's wave went on). Production's
# 31 Applications read as their own health with it (2026-11-29).
set -u
cd "$(dirname "$0")/../../../.." || exit 1
command -v lua > /dev/null || { echo "argocd-app-health: SKIPPED here: no lua - the CI image has it"; exit 0; }
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
W=$W python3 - <<'PYAPPHEALTH'
import copy, json, os, subprocess, sys
import yaml
W = os.environ["W"]
def find(x, key):
    if isinstance(x, dict):
        for k, v in x.items():
            if k == key:
                return v
            r = find(v, key)
            if r is not None:
                return r
    if isinstance(x, list):
        for v in x:
            r = find(v, key)
            if r is not None:
                return r
    return None
body = find(yaml.safe_load(open("deploy/ansible/playbooks/setup-argocd.yml")), "resource.customizations.health.argoproj.io_Application")
if not body:
    print("FAIL the Application health check not found in setup-argocd.yml")
    print("argocd-app-health: 1 FAILED")
    sys.exit(1)
def lua(v):
    if v is None:
        return "nil"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, list):
        return "{" + ", ".join(lua(x) for x in v) + "}"
    return "{" + ", ".join("[%s] = %s" % (json.dumps(k), lua(x)) for k, x in v.items()) + "}"
def health(obj):
    path = os.path.join(W, "t.lua")
    open(path, "w").write("obj = " + lua(obj) + "\nlocal function f()\n" + body + "\nend\nlocal r = f()\nprint(r.status)\n")
    r = subprocess.run(["lua", path], capture_output=True, text=True)
    return r.stdout.strip() or "ERROR " + r.stderr.strip()
def app(sources, compared, sync="Synced", phase="Succeeded", health_="Healthy", automated=True):
    spec = {"sources": sources} if isinstance(sources, list) else {"source": sources}
    if automated:
        spec["syncPolicy"] = {"automated": {"selfHeal": True}}
    status = {"sync": {"status": sync, "comparedTo": compared}, "health": {"status": health_},
              "operationState": {"phase": phase}}
    return {"spec": spec, "status": status}
MULTI = [{"chart": "istiod", "targetRevision": "1.31.4"}, {"ref": "values", "targetRevision": "main"}]
MULTI_CMP = {"source": {"repoURL": ""}, "sources": copy.deepcopy(MULTI)}  # as Argo writes it: an empty source beside
SINGLE = {"chart": "base", "targetRevision": "1.31.4"}
moved = copy.deepcopy(MULTI)
moved[0]["targetRevision"] = "1.32.0"
no_status = app(MULTI, MULTI_CMP)
no_status.pop("status")
no_health = app(MULTI, MULTI_CMP)
no_health["status"].pop("health")
# the root app-of-apps is one of its own resources: syncing, it is OutOfSync with its operation running
root_syncing = app({"path": "clusters/production/argocd/apps", "targetRevision": "main"},
                   {"source": {"path": "clusters/production/argocd/apps", "targetRevision": "main"}}, sync="OutOfSync", phase="Running")
root_syncing["metadata"] = {"name": "root"}
root_degraded = copy.deepcopy(root_syncing)
root_degraded["status"]["health"] = {"status": "Degraded"}
other_syncing = copy.deepcopy(root_syncing)
other_syncing["metadata"] = {"name": "istiod"}
cases = [
    ("a multi-source app synced and healthy (comparedTo with an empty source beside its sources): Healthy", app(MULTI, MULTI_CMP), "Healthy"),
    ("a single-source app synced and healthy: Healthy", app(SINGLE, {"source": dict(SINGLE)}), "Healthy"),
    ("its spec moved (1.31.4 -> 1.32.0), its status compared to the old one: Progressing", app(moved, MULTI_CMP), "Progressing"),
    ("a single-source app moved, not compared yet: Progressing", app(dict(SINGLE, targetRevision="1.32.0"), {"source": dict(SINGLE)}), "Progressing"),
    ("its sync running: Progressing", app(MULTI, MULTI_CMP, phase="Running"), "Progressing"),
    ("its sync terminating: Progressing", app(MULTI, MULTI_CMP, phase="Terminating"), "Progressing"),
    ("compared, OutOfSync, automated sync to come: Progressing", app(MULTI, MULTI_CMP, sync="OutOfSync"), "Progressing"),
    ("compared, OutOfSync, no automated sync (never syncs itself): its health", app(MULTI, MULTI_CMP, sync="OutOfSync", automated=False), "Healthy"),
    ("synced, its own health Degraded: Degraded", app(MULTI, MULTI_CMP, health_="Degraded"), "Degraded"),
    ("synced, its last sync Failed: its health judges", app(MULTI, MULTI_CMP, phase="Failed"), "Healthy"),
    ("no status yet: Progressing", no_status, "Progressing"),
    ("no health yet: Progressing", no_health, "Progressing"),
    ("the root app itself, its own sync running and out of sync: its own health - never waits for itself", root_syncing, "Healthy"),
    ("  the root app, Degraded: Degraded", root_degraded, "Degraded"),
    ("  another app in the root's state (its sync running): Progressing", other_syncing, "Progressing"),
]
fails = 0
for name, obj, want in cases:
    got = health(obj)
    if got == want:
        print("PASS " + name)
    else:
        print("FAIL %s: got %s, want %s" % (name, got, want))
        fails += 1
print("argocd-app-health: " + ("ALL-PASS" if not fails else "%d FAILED" % fails))
sys.exit(1 if fails else 0)
PYAPPHEALTH
