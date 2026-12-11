#!/bin/bash
# tests/ansible/copy/data-check.yml's ScyllaDB and Kafka waits, their shell rendered from the play as Ansible renders it
# and run against a fake kubectl serving fixtures: every ScyllaCluster of the cluster judged (Manager's own backend one
# too), Degraded read, each pod holding each operator container at the operator's image; every KafkaTopic Ready at its
# generation (the data-operators review, 2026-11-29). The verdict as each task's until reads it.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
# the python beside ansible-playbook (jinja2 and yaml with it), as the other harnesses find it
AP=$(command -v ansible-playbook || echo deploy/ansible/venv/bin/ansible-playbook)
PY=$(dirname "$(readlink -f "$AP")")/python3
[ -x "$PY" ] || PY=python3
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir "$W/bin" "$W/fix"
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
case "$*" in
  "get scyllaclusters.scylla.scylladb.com -A -o json") cat "$FIX/sc.json" ;;
  # the members alone (a cleanup Job's pod carries scylla/cluster too): any other selector is unexpected
  "get pods -A -l scylla/cluster,scylla-operator.scylladb.com/pod-type=scylladb-node -o json") cat "$FIX/pods.json" ;;
  "-n schnappy-production get kafkatopics.kafka.strimzi.io -o json") cat "$FIX/topics.json" ;;
  *) echo "unexpected: $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$W/bin/kubectl"
W=$W "$PY" - <<'PYWAITS'
import copy, json, os, subprocess, sys
import jinja2, yaml
W = os.environ["W"]
OP = "scylladb/scylla-operator:1.23.0"
plays = yaml.safe_load(open("tests/ansible/copy/data-check.yml"))
def task(play_prefix, task_prefix):
    p = next(p for p in plays if p.get("name", "").startswith(play_prefix))
    return next(t for t in p["tasks"] if t.get("name", "").startswith(task_prefix))
VARS = {"kubectl_all": "kubectl", "kubectl": "kubectl -n schnappy-production", "_scylla_operator": {"stdout": OP}}
def run(t, fixtures):
    for name, data in fixtures.items():
        json.dump(data, open(os.path.join(W, "fix", name), "w"))
    script = jinja2.Template(t["ansible.builtin.shell"]).render(**VARS)
    r = subprocess.run(["bash", "-c", script], capture_output=True, text=True,
                       env=dict(os.environ, PATH=os.path.join(W, "bin") + ":" + os.environ["PATH"], FIX=os.path.join(W, "fix")))
    return r.returncode, r.stdout.strip().splitlines(), r.stderr.strip()
fails = 0
def check(name, got, want):
    global fails
    if got == want:
        print("PASS " + name)
    else:
        print("FAIL %s\n    got:  %r\n    want: %r" % (name, got, want))
        fails += 1
SC = task("ScyllaDB data", "The operator has finished, every ScyllaCluster")
def cluster(ns, name, version="2026.2.5", degraded="False", rack_version=None, obs=4):
    return {"metadata": {"namespace": ns, "name": name, "generation": 4}, "spec": {"version": version},
            "status": {"observedGeneration": obs,
                       "conditions": [{"type": "Available", "status": "True"}, {"type": "Progressing", "status": "False"},
                                      {"type": "Degraded", "status": degraded}],
                       "racks": {"r1": {"version": rack_version or version, "members": 1, "readyMembers": 1, "updatedMembers": 1}}}}
def pod(ns, name, drop=None, image=OP):
    init = [{"name": "sidecar-injection", "image": image}]
    cs = [{"name": "scylla", "image": "scylladb/scylla:2026.2.5"}, {"name": "scylladb-api-status-probe", "image": OP},
          {"name": "scylladb-ignition", "image": OP}, {"name": "scylla-manager-agent", "image": "scylladb/scylla-manager-agent:3.12.1"}]
    return {"metadata": {"namespace": ns, "name": name}, "spec": {"initContainers": [c for c in init if c["name"] != drop],
                                                                  "containers": [c for c in cs if c["name"] != drop]}}
APP, MGR = cluster("schnappy-production", "schnappy-production-scylla", "2026.1.16"), cluster("scylla-manager", "scylla-manager")
PODS = [pod("schnappy-production", "app-0"), pod("scylla-manager", "mgr-0")]
def sc_ok(lines):
    return len(lines) == 2 and lines[0].startswith("True ") and lines[1].startswith("True ")
rc, out, err = run(SC, {"sc.json": {"items": [APP, MGR]}, "pods.json": {"items": PODS}})
check("both clusters done (the app's and Manager's), every member pod's operator containers at the operator: passes, their versions said", (rc, out, sc_ok(out)), (0, ["True 2026.1.16,2026.2.5", "True -"], True))
for why, items, named in (("Manager's cluster Degraded", [APP, cluster("scylla-manager", "scylla-manager", degraded="True")], "scylla-manager/scylla-manager"),
                          ("Manager's cluster a rack behind its version", [APP, cluster("scylla-manager", "scylla-manager", rack_version="2026.2.4")], "scylla-manager/scylla-manager"),
                          ("the app's cluster not observed at its generation", [cluster("schnappy-production", "schnappy-production-scylla", obs=3), MGR], "schnappy-production/schnappy-production-scylla")):
    rc, out, err = run(SC, {"sc.json": {"items": items}, "pods.json": {"items": PODS}})
    check("%s: waits, named" % why, (out[:1], sc_ok(out)), (["False " + named], False))
rc, out, err = run(SC, {"sc.json": {"items": []}, "pods.json": {"items": PODS}})
check("no ScyllaCluster read: waits", (out[:1], sc_ok(out)), (["False 0"], False))
rc, out, err = run(SC, {"sc.json": {"items": [APP, MGR]}, "pods.json": {"items": [PODS[0], pod("scylla-manager", "mgr-0", drop="scylladb-ignition")]}})
check("a pod without an operator container (none found was a pass): waits, named", (out[1:], sc_ok(out)), (["False scylla-manager/mgr-0:scylladb-ignition=None"], False))
rc, out, err = run(SC, {"sc.json": {"items": [APP, MGR]}, "pods.json": {"items": [pod("schnappy-production", "app-0", image="scylladb/scylla-operator:1.22.1"), PODS[1]]}})
check("a pod's sidecar-injection at the old operator: waits, named", (out[1:], sc_ok(out)), (["False schnappy-production/app-0:sidecar-injection=scylladb/scylla-operator:1.22.1"], False))
KT = task("Kafka data", "Every KafkaTopic Ready, reconciled at its generation")
def topic(name, ready="True", obs=1):
    return {"metadata": {"name": name, "generation": 1}, "status": {"observedGeneration": obs, "conditions": [{"type": "Ready", "status": ready}]}}
T3 = [topic("events.notifications"), topic("events.users"), topic("chat.messages")]
rc, out, err = run(KT, {"topics.json": {"items": T3}})
check("every KafkaTopic Ready at its generation: OK", (rc, out), (0, ["OK 3"]))
rc, out, err = run(KT, {"topics.json": {"items": T3[:2] + [topic("chat.messages", obs=0)]}})
check("a topic reconciled at an older generation: not ready, named", out, ["NOT READY chat.messages"])
rc, out, err = run(KT, {"topics.json": {"items": [topic("events.users", ready="False")] + T3[:1]}})
check("a topic not Ready: not ready, named", out, ["NOT READY events.users"])
rc, out, err = run(KT, {"topics.json": {"items": []}})
check("no topic read: not ready", out, ["NOT READY (none listed)"])
print("copy-data-waits: " + ("ALL-PASS" if not fails else "%d FAILED" % fails))
sys.exit(1 if fails else 0)
PYWAITS
