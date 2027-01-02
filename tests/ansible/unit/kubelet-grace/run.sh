#!/bin/bash
# The kubelet's shutdown grace compared by value, not text (and its image GC thresholds, set in its file and the
# kubelet-config ConfigMap, a number compared as one; and its seccomp default): kubeadm writes 180s back as 3m0s (the
# full run's step 13 failed on it, 2026-10-06). upgrade-kubeadm's two checks (the ConfigMap before, the kubelet's file
# after: every setting node-config keeps) and node-config's ConfigMap patch, each run as the playbook holds it, on both
# spellings, on 0s and on a setting missing or wrong - the two checks judged by their own failed_when, evaluated by
# Ansible's templar over the registered result.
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
kept = pb[0]["vars"]["kubelet_settings_kept"]
def failed(task, result):
    """The task's failed_when over its registered result, as Ansible evaluates a conditional."""
    return condition(task["failed_when"], **{task["register"]: result, "kubelet_settings_kept": kept})
import os, tempfile
work = tempfile.mkdtemp()
atexit.register(shutil.rmtree, work, True)
kubelet_file = os.path.join(work, "config.yaml")
stub = os.path.join(work, "kubectl")  # answers `get configmap kubelet-config -o jsonpath=...` with the test's text
with open(stub, "w") as f:  # ...and exits with STUB_RC: a kubectl that printed, then failed
    f.write("#!/bin/sh\ncat %s\nexit ${STUB_RC:-0}\n" % kubelet_file)
os.chmod(stub, 0o755)
GRACE = "shutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n"
GC = "imageGCHighThresholdPercent: 70\nimageGCLowThresholdPercent: 60\nmaxPods: 200\n"
GC_OFF = "imageGCHighThresholdPercent: 85\nimageGCLowThresholdPercent: 80\nmaxPods: 200\n"
SC = "seccompDefault: true\n"
PRE = "The kubelet-config ConfigMap keeps the kubelet's settings (shutdown grace, image GC, pod limit, seccomp default)"
POST = "The kubelet's file keeps its settings after the upgrade (shutdown grace, image GC, pod limit, seccomp default)"
for name in (PRE, POST):
    # the whole command as the playbook holds it, its inputs replaced: the ConfigMap by the stub, the file by ours
    cmd = render(tasks[name]["ansible.builtin.shell"], kubectl=stub).replace(
        "/var/lib/kubelet/config.yaml", kubelet_file)
    for label, text, ok in (("3m0s", "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC, True),
                            ("180s", GRACE + GC + SC, True),
                            ("0s", "shutdownGracePeriod: 0s\nshutdownGracePeriodCriticalPods: 0s\n" + GC + SC, False),
                            ("seccomp default missing", GRACE + GC, False),
                            ("seccomp default false", GRACE + GC + "seccompDefault: false\n", False),
                            ("image GC at the kubelet's defaults",
                             GRACE + GC_OFF + SC, False),
                            ("the pod limit at the kubelet's default", GRACE + GC.replace("200", "110") + SC, False),
                            ("the pod limit missing", GRACE + GC.replace("maxPods: 200\n", "") + SC, False),
                            ("none", "", False)):
        with open(kubelet_file, "w") as f:
            f.write("a: 1\n" + text)
        r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
        result = {"rc": r.returncode, "stdout_lines": r.stdout.splitlines()}
        check(f"upgrade-kubeadm, {'the ConfigMap before' if name == PRE else 'the file after'}: {label}",
              not failed(tasks[name], result), ok)
# the ConfigMap read: the right text, but kubectl failed - not a proof (the file check's rc adds nothing: any failure
# there leaves no complete output to compare)
name = PRE
with open(kubelet_file, "w") as f:
    f.write(GRACE + GC + SC)
r = subprocess.run(["bash", "-c", render(tasks[name]["ansible.builtin.shell"], kubectl=stub)],
                   capture_output=True, text=True, env=dict(os.environ, STUB_RC="1"))
check("The kubelet-config ConfigMap read failed", not failed(tasks[name], {"rc": r.returncode,
                                                                           "stdout_lines": r.stdout.splitlines()}), False)
t = yaml.safe_load(open("deploy/ansible/playbooks/tasks/node-config.yml"))
gc = next(x for x in t if "ansible.builtin.set_fact" in x)["ansible.builtin.set_fact"]["_kubelet_limits"]
check("node-config: image GC high 70 / low 60 (below the 80% disk alert, low under high)",
      (gc["imageGCHighThresholdPercent"], gc["imageGCLowThresholdPercent"]), (70, 60))
# the node's pod addresses: a /24 (254), Cilium's router and health endpoint among them - a limit past what is left takes
# pods that get no address
check("node-config: the pod limit over the kubelet's 110, under the node's /24 with room to spare", 110 < gc["maxPods"] <= 240, True)
# the whole command as the playbook holds it, run with a kubectl stub answering the ConfigMap as the test's JSON
sc = next(x for x in t if "_kubelet_seccomp" in (x.get("ansible.builtin.set_fact") or {}))["ansible.builtin.set_fact"]["_kubelet_seccomp"]
# a string: a YAML true reached the patch as Python's True and was compared as "True" - never the true kubeadm writes
# back, so every run would patch the ConfigMap again
check("node-config: the seccomp default on, a string (the patch compares text)", sc, {"seccompDefault": "true"})
# upgrade-kubeadm's checks want what node-config keeps - the grace its replace tasks write, the image GC, the seccomp default
grace = [x["ansible.builtin.replace"]["replace"] for x in t if "ansible.builtin.replace" in x]
check("upgrade-kubeadm checks every setting node-config keeps, at its value",
      kept, sorted(grace + [f"{k}: {v}" for k, v in {**gc, **sc}.items()]))
read = next(x for x in t if "ConfigMap" in x.get("name", ""))
check("node-config: the ConfigMap read runs in check mode too (the preview shows the patch)", read.get("check_mode"), False)
cmd = render(read["ansible.builtin.shell"], _kubelet_limits=gc, _kubelet_seccomp=sc)
cm_json = os.path.join(work, "cm.json")
with open(os.path.join(work, "kubectl"), "w") as f:
    f.write("#!/bin/sh\ncat %s\n" % cm_json)
def patch(kubelet):
    with open(cm_json, "w") as f:
        json.dump({"data": {"kubelet": kubelet}}, f)
    r = subprocess.run(["bash", "-c", cmd], capture_output=True, text=True, env=dict(os.environ, PATH=work + ":" + os.environ["PATH"]))
    assert r.returncode == 0, r.stderr
    return json.loads(r.stdout)["data"]["kubelet"] if r.stdout.strip() else None
check("node-config: 3m0s is the value, the image GC and seccomp default set - no patch",
      patch("a: 1\nshutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC), None)
check("node-config: 0s patched to 180s / 30s",
      patch("a: 1\nshutdownGracePeriod: 0s\nshutdownGracePeriodCriticalPods: 0s\n" + GC + SC),
      "a: 1\nshutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
check("node-config: missing added", patch("a: 1\n"), "a: 1\nshutdownGracePeriod: 180s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
check("node-config: the ConfigMap patched once - the next run patches nothing", patch(patch("a: 1\nseccompDefault: false\n")), None)
check("node-config: seccomp default false patched to true, in place",
      patch("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\nseccompDefault: false\n" + GC),
      "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + SC + GC)
# a number is no duration: read as one (secs) 85 and 70 are both 0 - the kubelet's defaults would pass as set
check("node-config: image GC at the kubelet's defaults (85 / 80) patched",
      patch("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC_OFF + SC),
      "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
check("node-config: the pod limit kubeadm's ConfigMap holds (110) patched, in place",
      patch("shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC.replace("200", "110") + SC),
      "shutdownGracePeriod: 3m0s\nshutdownGracePeriodCriticalPods: 30s\n" + GC + SC)
# the file: each threshold set or added by its own key (lineinfile), the others kept - ten's file holds imageMinimumGCAge
li = next(x for x in t if x.get("register") == "_kubelet_limits_file")
import json, os, re, subprocess, tempfile
def lineinfile(text, regexp, line):
    """ansible.builtin.lineinfile itself - the module run as a script on a copy of the text: (the file after, changed)"""
    with tempfile.TemporaryDirectory() as d:
        path, args = os.path.join(d, "config.yaml"), os.path.join(d, "args.json")
        open(path, "w").write(text)
        json.dump({"ANSIBLE_MODULE_ARGS": {"path": path, "regexp": regexp, "line": line}}, open(args, "w"))
        out = json.loads(subprocess.run([sys.executable, "-m", "ansible.modules.lineinfile", args],
                                        capture_output=True, text=True).stdout)
        if out.get("failed"):
            print("kubelet-grace: lineinfile failed: " + str(out.get("msg"))); sys.exit(1)
        return open(path).read(), out["changed"]
def to_file(text):
    changed = False
    for key, value in gc.items():
        text, c = lineinfile(text, render(li["ansible.builtin.lineinfile"]["regexp"], item={"key": key, "value": value}),
                             render(li["ansible.builtin.lineinfile"]["line"], item={"key": key, "value": value}))
        changed = changed or c
    return text, changed
GC_CASES = ["imageMinimumGCAge: 0s\n", "imageGCHighThresholdPercent: 85\n", "a: 1\n" + GC]
check("node-config: the file - thresholds added beside imageMinimumGCAge, a default replaced, set ones left as they are",
      [to_file(x)[0] for x in GC_CASES], ["imageMinimumGCAge: 0s\n" + GC, GC, "a: 1\n" + GC])
check("node-config: the thresholds' second run changes nothing (no restart)", [to_file(to_file(x)[0])[1] for x in GC_CASES],
      [False, False, False])
# the seccomp default's own line in the file: set or added, as the kubelet reads it
# found by the register the restart reads, in the kubelet's own file, written (never removed)
registers = {x.get("register") for x in t}
restart = next(x for x in t if "ansible.builtin.systemd_service" in x)
read_by_restart = re.findall(r"(\w+) is changed", restart["when"])
check("node-config: the restart reads the seccomp file task's register, and only registers the tasks write",
      ("_kubelet_seccomp_file" in read_by_restart, sorted(set(read_by_restart) - registers)), (True, []))
sl = next((x for x in t if x.get("register") == "_kubelet_seccomp_file"), {}).get("ansible.builtin.lineinfile", {})
check("node-config: the seccomp line in the kubelet's file, present", (sl.get("path"), sl.get("state", "present")),
      ("/var/lib/kubelet/config.yaml", "present"))
if not sl:
    print("kubelet-grace: no task registers _kubelet_seccomp_file"); sys.exit(1)
def seccomp_file(text):
    return lineinfile(text, render(sl["regexp"], _kubelet_seccomp=sc), render(sl["line"], _kubelet_seccomp=sc))
SC_CASES = ["a: 1\n", "seccompDefault: false\n", "a: 1\n" + SC]
check("node-config: the file - seccomp default added, a false replaced, a true left as it is (no restart)",
      [seccomp_file(x) for x in SC_CASES], [("a: 1\n" + SC, True), (SC, True), ("a: 1\n" + SC, False)])
check("node-config: the seccomp line's second run changes nothing", [seccomp_file(seccomp_file(x)[0])[1] for x in SC_CASES],
      [False, False, False])
restarts = lambda **changed: condition(restart["when"], **{k: {"changed": v} for k, v in changed.items()})
check("node-config: the kubelet restarted for a changed threshold or seccomp default, not for nothing",
      [restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_limits_file=True, _kubelet_seccomp_file=False),
       restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_limits_file=False, _kubelet_seccomp_file=True),
       restarts(_kubelet_grace=False, _kubelet_grace_critical=False, _kubelet_limits_file=False, _kubelet_seccomp_file=False)],
      [True, True, False])
# the patch applied only when there is one: an empty one (the ConfigMap right already) went to `kubectl patch -p ''`
apply = next(x for x in t if x.get("name", "").startswith("Keep the shutdown grace, image GC, pod limit and seccomp default across kubeadm upgrades"))
applies = lambda out: condition(apply["when"], _kubelet_config_patch={"stdout": out})
check("node-config: the ConfigMap right already - nothing applied", applies(""), False)
check("node-config: a patch - applied", applies('{"data": {"kubelet": "x"}}'), True)
# the kubelet's live settings read back: the read (its configz, bounded, retried until it answers), then the compare -
# its script run as the playbook holds it, on configz as the kubelet answers it
read = next((x for x in t if x.get("register") == "_kubelet_configz"), None)
cmp_ = next((x for x in t if x.get("name") == "The kubelet runs the settings its file holds"), None)
check("node-config: the kubelet's live settings read and compared (both tasks there)",
      (read is not None, cmp_ is not None), (True, True))
if read is None or cmp_ is None:
    print("kubelet-grace: 1+ FAILED")
    sys.exit(1)
names = [x.get("name") for x in t]
check("node-config: read back last - after the restart, the ConfigMap's patch and every other task",
      (names.index(read["name"]) > max(names.index(restart["name"]), names.index(apply["name"])),
       names.index(read["name"]), names.index(cmp_["name"])), (True, len(t) - 2, len(t) - 1))
# logind's merge read where the kubelet has written its drop-in: after the restart, waiting for it (a new node has none
# before)
logind = next((x for x in t if x.get("register") == "_kubelet_logind"), None)
check("node-config: logind's merge read after the kubelet's restart, waiting for an InhibitDelayMaxSec line",
      (logind is not None and names.index(logind["name"]) > names.index(restart["name"]),
       "InhibitDelayMaxSec" in str((logind or {}).get("until")), (logind or {}).get("retries", 0) * (logind or {}).get("delay", 0) >= 30),
      (True, True, True))
check("node-config: neither in a preview (the live value there is the one about to change)",
      [condition(x.get("when", "True"), ansible_check_mode=True) for x in (read, cmp_)], [False, False])
check("node-config: the read retried while a restarted kubelet comes back - a minute at least, until it answers",
      (read.get("until"), read.get("retries", 0) * read.get("delay", 0) >= 60, read.get("failed_when")),
      ("_kubelet_configz.rc == 0", True, "_kubelet_configz.rc != 0"))
sh = read.get("ansible.builtin.shell", "")
check("node-config: the kubelet's own configz, through the API server as admin, each attempt bounded",
      ["proxy/configz" in sh, "--kubeconfig /etc/kubernetes/admin.conf" in sh, "--request-timeout=" in sh],
      [True, True, True])
check("node-config: reading and comparing change nothing", [read.get("changed_when"), cmp_.get("changed_when")],
      [False, False])
check("node-config: the compare reads what the read registered", (cmp_.get("args") or {}).get("stdin"),
      "{{ _kubelet_configz.stdout }}")
compare_cmd = render(cmp_["ansible.builtin.shell"], _kubelet_limits=gc, _kubelet_seccomp=sc)
wanted = re.search(r"'(\{[^']*\})'\s*$", compare_cmd)
grace_kept = dict(x.split(": ", 1) for x in grace)
check("node-config: the compare wants every setting node-config keeps, at its value",
      json.loads(wanted.group(1)) if wanted else None, {**grace_kept, **gc, **sc})
def compare(conf):
    r = subprocess.run(["bash", "-c", compare_cmd], input=conf if isinstance(conf, str) else json.dumps(conf),
                       capture_output=True, text=True)
    return r.returncode, r.stderr
ok = {"seccompDefault": True, "imageGCHighThresholdPercent": 70, "imageGCLowThresholdPercent": 60, "maxPods": 200,
      "shutdownGracePeriod": "3m0s", "shutdownGracePeriodCriticalPods": "30s"}
for label, conf, should_fail, named in (
        ("the settings held (180s answered as 3m0s)", {"kubeletconfig": ok}, False, None),
        ("seccomp off", {"kubeletconfig": {**ok, "seccompDefault": False}}, True, "seccompDefault"),
        ("seccomp unset", {"kubeletconfig": {k: v for k, v in ok.items() if k != "seccompDefault"}}, True, "seccompDefault"),
        ("a threshold off", {"kubeletconfig": {**ok, "imageGCHighThresholdPercent": 85}}, True, "imageGCHighThresholdPercent"),
        ("the pod limit still the default", {"kubeletconfig": {**ok, "maxPods": 110}}, True, "maxPods"),
        ("the grace at 0s (a run cut short before the restart)", {"kubeletconfig": {**ok, "shutdownGracePeriod": "0s"}},
         True, "shutdownGracePeriod"),
        ("no configz (an error page)", "<html>502</html>", True, "no configz")):
    rc, err = compare(conf)
    check(f"node-config: the compare - {label}: {'fails, naming it' if should_fail else 'passes'}",
          (rc != 0, named is None or named in err, not should_fail or "configz" in label or "kubelet_restart=true" in err),
          (should_fail, True, True))
check("node-config: the way out the compare names - kubelet_restart=true restarts a kubelet whose file is unchanged",
      [condition(restart["when"], _kubelet_grace={"changed": False}, _kubelet_grace_critical={"changed": False},
                 _kubelet_limits_file={"changed": False}, _kubelet_seccomp_file={"changed": False}, kubelet_restart=v)
       for v in (True, "true", False)], [True, True, False])
print("kubelet-grace: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY
