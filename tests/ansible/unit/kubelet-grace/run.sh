#!/bin/bash
# The kubelet's shutdown grace compared by value, not text (and its image GC thresholds, set in its file and the
# kubelet-config ConfigMap, a number compared as one): kubeadm writes 180s back as 3m0s (the full run's step 13
# failed on it, 2026-10-06). upgrade-kubeadm's two checks (the ConfigMap before, the kubelet's file after) and
# node-config's ConfigMap patch, each run as the playbook holds it, on both spellings and on 0s - the two checks judged
# by their own failed_when, evaluated by Ansible's templar over the registered result.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
"$PY" -c 'import ansible, yaml' || { echo "kubelet-grace: no python3 with ansible and yaml (PATH, repo venv)"; exit 2; }
"$PY" - <<'PY'
import json, subprocess, sys
import atexit, shutil  # each temp dir below removed at exit
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, condition
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))
pb = yaml.safe_load(open("deploy/ansible/playbooks/upgrade-kubeadm.yml"))
tasks = {t.get("name"): t for t in pb[0]["tasks"]}
def failed(task, result):
    """The task's failed_when over its registered result, as Ansible evaluates a conditional."""
    return condition(task["failed_when"], **{task["register"]: result})
import os, tempfile
work = tempfile.mkdtemp()
atexit.register(shutil.rmtree, work, True)
kubelet_file = os.path.join(work, "config.yaml")
stub = os.path.join(work, "kubectl")  # answers `get configmap kubelet-config -o jsonpath=...` with the test's text
with open(stub, "w") as f:  # ...and exits with STUB_RC: a kubectl that printed, then failed
    f.write("#!/bin/sh\ncat %s\nexit ${STUB_RC:-0}\n" % kubelet_file)
os.chmod(stub, 0o755)
for name in ("The kubelet-config ConfigMap keeps the shutdown grace (180s / 30s)",
             "The kubelet runs with the shutdown grace after the upgrade (180s / 30s)"):
    # the whole command as the playbook holds it, its inputs replaced: the ConfigMap by the stub, the file by ours
    cmd = render(tasks[name]["ansible.builtin.shell"], kubectl=stub).replace(
        "/var/lib/kubelet/config.yaml", kubelet_file)
    for text, ok in (("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n", True),
                     ("shutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n", True),
                     ("shutdownGracePeriod: 0s\nshutdownGracePeriodCriticalPods: 0s\n", False),
                     ("", False)):
        with open(kubelet_file, "w") as f:
            f.write("a: 1\n" + text)
        r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
        result = {"rc": r.returncode, "stdout_lines": r.stdout.splitlines()}
        check(f"{name[:40]}: {(text.split() or ["none"])[1 if text else 0]}", not failed(tasks[name], result), ok)
# the ConfigMap read: the right text, but kubectl failed - not a proof (the file check's rc adds nothing: any failure
# there leaves no complete output to compare)
name = "The kubelet-config ConfigMap keeps the shutdown grace (180s / 30s)"
with open(kubelet_file, "w") as f:
    f.write("shutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n")
r = subprocess.run(["bash", "-c", render(tasks[name]["ansible.builtin.shell"], kubectl=stub)],
                   capture_output=True, text=True, env=dict(os.environ, STUB_RC="1"))
check("The kubelet-config ConfigMap read failed", not failed(tasks[name], {"rc": r.returncode,
                                                                           "stdout_lines": r.stdout.splitlines()}), False)
t = yaml.safe_load(open("deploy/ansible/playbooks/tasks/node-config.yml"))
gc = next(x for x in t if "ansible.builtin.set_fact" in x)["ansible.builtin.set_fact"]["_kubelet_image_gc"]
check("node-config: image GC high 70 / low 60 (below the 80% disk alert, low under high)",
      (gc["imageGCHighThresholdPercent"], gc["imageGCLowThresholdPercent"]), (70, 60))
# the whole command as the playbook holds it, run with a kubectl stub answering the ConfigMap as the test's JSON
sc = next(x for x in t if "_kubelet_seccomp" in (x.get("ansible.builtin.set_fact") or {}))["ansible.builtin.set_fact"]["_kubelet_seccomp"]
# a string: a YAML true reached the script as Python's True, written "True" - kubeadm writes "true" back, and every later
# run would patch the ConfigMap again and flip the file (the review of plan 135)
check("node-config: the seccomp default on, as the string kubeadm writes", sc, {"seccompDefault": "true"})
cmd = render(next(x for x in t if "ConfigMap" in x.get("name", ""))["ansible.builtin.shell"], _kubelet_image_gc=gc,
             _kubelet_seccomp=sc)
cm_json = os.path.join(work, "cm.json")
with open(os.path.join(work, "kubectl"), "w") as f:
    f.write("#!/bin/sh\ncat %s\n" % cm_json)
def patch(kubelet):
    with open(cm_json, "w") as f:
        json.dump({"data": {"kubelet": kubelet}}, f)
    r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True, env=dict(os.environ, PATH=work + ":" + os.environ["PATH"]))
    assert r.returncode == 0, r.stderr
    return json.loads(r.stdout)["data"]["kubelet"] if r.stdout.strip() else None
GC = "imageGCHighThresholdPercent: 70\nimageGCLowThresholdPercent: 60\n"
SC = "seccompDefault: true\n"
check("node-config: 3m0s is the value, the image GC and seccomp default set - no patch",
      patch("a: 1\nshutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC), None)
check("node-config: 0s patched to 180s / 30s",
      patch("a: 1\nshutdownGracePeriod: 0s\nshutdownGracePeriodCriticalPods: 0s\n" + GC + SC),
      "a: 1\nshutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
check("node-config: missing added", patch("a: 1\n"), "a: 1\nshutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
check("node-config: seccomp default false patched to true, in place",
      patch("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\nseccompDefault: false\n" + GC),
      "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + SC + GC)
# a number is no duration: read as one (secs) 85 and 70 are both 0 - the kubelet's defaults would pass as set
check("node-config: image GC at the kubelet's defaults (85 / 80) patched",
      patch("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\nimageGCHighThresholdPercent: 85\nimageGCLowThresholdPercent: 80\n" + SC),
      "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
# the file: each threshold set or added by its own key (lineinfile), the others kept - ten's file holds imageMinimumGCAge
li = next(x for x in t if "ansible.builtin.lineinfile" in x)
def to_file(text):
    lines = text.splitlines()
    for key, value in gc.items():
        rx = render(li["ansible.builtin.lineinfile"]["regexp"], item={"key": key, "value": value})
        line = render(li["ansible.builtin.lineinfile"]["line"], item={"key": key, "value": value})
        hits = [i for i, x in enumerate(lines) if re.search(rx, x)]
        if hits:
            lines[hits[-1]] = line
        else:
            lines.append(line)
    return "\n".join(lines) + "\n"
import re
check("node-config: the file - thresholds added beside imageMinimumGCAge, a default replaced",
      [to_file("imageMinimumGCAge: 0s\n"), to_file("imageGCHighThresholdPercent: 85\n")],
      ["imageMinimumGCAge: 0s\n" + GC, GC])
# the seccomp default's own line in the file: set or added, as the kubelet reads it
sl = [x for x in t if "ansible.builtin.lineinfile" in x][1]["ansible.builtin.lineinfile"]
def seccomp_file(text):
    rx, line = render(sl["regexp"], _kubelet_seccomp=sc), render(sl["line"], _kubelet_seccomp=sc)
    lines = text.splitlines()
    hits = [i for i, x in enumerate(lines) if re.search(rx, x)]
    if hits:
        lines[hits[-1]] = line
    else:
        lines.append(line)
    return "\n".join(lines) + "\n"
check("node-config: the file - seccomp default added, a false replaced",
      [seccomp_file("a: 1\n"), seccomp_file("seccompDefault: false\n")], ["a: 1\n" + SC, SC])
restart = next(x for x in t if "ansible.builtin.systemd_service" in x)
restarts = lambda **changed: condition(restart["when"], **{k: {"changed": v} for k, v in changed.items()})
check("node-config: the kubelet restarted for a changed threshold or seccomp default, not for nothing",
      [restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_image_gc_file=True, _kubelet_seccomp_file=False),
       restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_image_gc_file=False, _kubelet_seccomp_file=True),
       restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_image_gc_file=False, _kubelet_seccomp_file=False)],
      [True, True, False])
# the patch applied only when there is one: an empty one (the ConfigMap right already) went to `kubectl patch -p ''`
apply = next(x for x in t if x.get("name", "").startswith("Keep the shutdown grace, image GC and seccomp default across kubeadm upgrades"))
applies = lambda out: condition(apply["when"], _kubelet_config_patch={"stdout": out})
check("node-config: the ConfigMap right already - nothing applied", applies(""), False)
check("node-config: a patch - applied", applies('{"data": {"kubelet": "x"}}'), True)
print("kubelet-grace: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY
