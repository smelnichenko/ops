#!/bin/bash
# setup-kubeadm's no-downgrade.yml refuses a Cilium run that skips a minor or crosses a major (Cilium's upgrade guide:
# one minor at a time, from the latest patch of the minor before) - the task as the file holds it, its vars and its
# assert rendered by Ansible's templar against the Helm release list's answer: a patch and the next minor pass, two
# minors and a major are refused, no release yet (a first install) and the same version pass; it applies only where
# Cilium's tasks run (all, or --tags cilium) and a cluster exists. A pre-release (the owner's single exception,
# 2026-12-25: 1.21.0-pre.5) through both of the file's Cilium tasks, the no-downgrade one rendered for its loop's
# release: the chart's version read whole (cilium-1.21.0-pre.5, never "pre.5"), ordered as semver orders it (a
# pre-release below its release) and counted as its minor - and External Secrets' chart, its name holding a hyphen, as
# before.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYCHECK'
import sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import condition, render  # noqa: E402
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
tasks = yaml.safe_load(open("deploy/ansible/playbooks/tasks/no-downgrade.yml"))
t = next((x for x in tasks if x.get("name", "").startswith("No skipped minor")), None)
check("the one-minor task present", t is not None, True)
if t is None:
    sys.exit(1)
def verdict(running, want):
    helm = '[{"name":"cilium","chart":"cilium-%s"}]' % running if running else '[]'
    v = {"_no_downgrade_helm": {"stdout": helm}, "cilium_version": want}
    for k, e in t["vars"].items():  # in order: each may use the one before
        v[k] = render(e, **v)
    return condition(t["ansible.builtin.assert"]["that"], **v)
for running, want, ok in (("1.20.2", "1.20.4", True), ("1.20.4", "1.21.0", True), ("1.20.2", "1.22.0", False),
                          ("1.20.2", "2.0.0", False), ("1.9.6", "1.10.0", True), ("1.9.6", "1.11.0", False),
                          ("", "1.20.4", True), ("1.20.4", "1.20.4", True)):
    check(f"Cilium {running or '(none)'} -> {want}: {'passes' if ok else 'refused'}", verdict(running, want), ok)
nd = next((x for x in tasks if x.get("name", "").startswith("No downgrade - Cilium")), None)
check("the no-downgrade task of the Helm releases present", nd is not None, True)
if nd is None:
    sys.exit(1)
def no_downgrade(release, running, want):
    """The no-downgrade task's verdict for one release of its loop: the chart `running`, this run installing `want`."""
    v = {"_no_downgrade_helm": {"stdout": '[{"name":"%s","chart":"%s-%s"}]' % (release, release, running)},
         "cilium_version": want, "external_secrets_chart_version": want, "external_secrets_by_helm": True,
         "ansible_run_tags": ["all"]}
    v["item"] = {k: render(e, **v) for k, e in next(i for i in nd["loop"] if i["release"] == release).items()}
    for k, e in nd["vars"].items():
        v[k] = render(e, **v)
    try:
        return condition(nd["ansible.builtin.assert"]["that"], **v)
    except Exception as e:  # the comparison itself failing fails the task: neither verdict, and said
        return f"error: {e}"
def allowed(running, want):
    """A run is allowed when neither task refuses it - a task that errors is neither allowed nor refused."""
    got = (no_downgrade("cilium", running, want), verdict(running, want))
    return all(got) if all(isinstance(g, bool) for g in got) else got
# semver's order: each step ahead allowed (to the pre-release, between pre-releases, to the release candidate, to the
# release, to its patch), each step back a downgrade
ORDER = ["1.20.5", "1.21.0-pre.5", "1.21.0-pre.6", "1.21.0-rc.0", "1.21.0", "1.21.1"]
for older, newer in zip(ORDER, ORDER[1:]):
    check(f"Cilium {older} -> {newer}: allowed; back: refused (a downgrade)",
          (allowed(older, newer), no_downgrade("cilium", newer, older)), (True, False))
for running, want, ok, why in (("1.21.0-pre.5", "1.21.0-pre.5", True, "a re-run"),
                               ("1.21.0-pre.5", "1.21.0-rc.0", True, "past a pre-release"),
                               ("1.21.0-pre.5", "1.21.0", True, "the release after its pre-release"),
                               ("1.21.0-pre.5", "1.21.1", True, "a patch after the pre-release"),
                               ("1.21.0-pre.5", "1.20.6", False, "a downgrade"),
                               ("1.20.5", "1.22.0-pre.0", False, "two minors")):
    check(f"Cilium {running} -> {want} ({why}): {'allowed' if ok else 'refused'}", allowed(running, want), ok)
check("Cilium 1.21.0-pre.5 -> 1.20.6 refused by the no-downgrade task, 1.20.5 -> 1.22.0-pre.0 by the one-minor task",
      (no_downgrade("cilium", "1.21.0-pre.5", "1.20.6"), verdict("1.20.5", "1.22.0-pre.0")), (False, False))
check("External Secrets (a hyphen in the chart's name) 2.15.0 -> 2.15.0 and -> 2.16.0: allowed; -> 2.14.1: refused",
      [no_downgrade("external-secrets", "2.15.0", w) for w in ("2.15.0", "2.16.0", "2.14.1")], [True, True, False])
w = t["when"]
check("only where Cilium's tasks run and a cluster exists",
      [condition(w, _no_downgrade_cluster={"stat": {"exists": e}}, ansible_run_tags=tags) for e, tags in
       ((True, ["all"]), (True, ["cilium"]), (True, ["local-path"]), (False, ["all"]))], [True, True, False, False])
print("cilium-one-minor: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYCHECK
