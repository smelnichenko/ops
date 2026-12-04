#!/bin/bash
# setup-host-hardening.yml's tuned: installed (the apt cache fresh), its daemon enabled and started, balanced switched to
# only when another profile is active - or none, the read never failing the play - and verified: the active profile read
# as a whole line (balanced-battery is not balanced), laptop mode off, the flusher every 5 s, and on bare metal the NMI
# watchdog on (a VM may have none). The verify can fail the play: no ignore_errors, failed_when or when on it, run in
# bash. The verify's shell runs through its own executable against stub tuned-adm, sysctl and systemd-detect-virt.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml, jinja2' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 exec "$PY" - <<'PY_TUNED'
import collections, os, stat, subprocess, sys, tempfile, yaml, jinja2
fails = 0
def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name)
    if got != want:
        print(f"    got:  {got!r}\n    want: {want!r}")
        fails += 1
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-host-hardening.yml"))[0]
dup = sorted(n for n, c in collections.Counter(t.get("name") for t in play["tasks"]).items() if c > 1)
check("no task name twice (a twin would hide the other here)", dup, [])
tasks = {t["name"]: t for t in play["tasks"]}
names = list(tasks)
INSTALL, SERVICE, READ, SWITCH, VERIFY = ("Install tuned", "Enable and start tuned", "Read tuned's active profile",
                                          "Switch tuned to balanced", "Verify tuned's profile and the writeback it leaves to the kernel")
missing = [n for n in (INSTALL, SERVICE, READ, SWITCH, VERIFY) if n not in tasks]
check("the five tuned tasks present", missing, [])
if missing:
    print("tuned-profile: FAILED (tasks missing)")
    sys.exit(1)
install = tasks[INSTALL]
check("tuned installed from the distribution, the apt cache refreshed first",
      install.get("ansible.builtin.apt"), {"name": "tuned", "state": "present", "update_cache": True, "cache_valid_time": 3600})
check("  on every host (no when)", "when" in install, False)
check("its daemon enabled and started (it applies the profile, at every boot too)",
      tasks[SERVICE].get("ansible.builtin.systemd"), {"name": "tuned", "enabled": True, "state": "started"})
read = tasks[READ]
check("the read never fails the play and runs in --check (a read)",
      (read.get("failed_when"), read.get("check_mode"), read.get("changed_when")), (False, False, False))
switch = tasks[SWITCH]
check("the switch is to balanced, a change when it runs",
      (switch.get("ansible.builtin.command"), switch.get("changed_when")), ("tuned-adm profile balanced", True))
check("  conditional (a when)", "when" in switch, True)
env = jinja2.Environment(undefined=jinja2.StrictUndefined)  # as Ansible renders a when: an undefined name is an error
def when(reg):
    try:
        return env.from_string("{{ " + str(switch.get("when", "True")) + " }}").render(_tuned_active=reg) == "True"
    except jinja2.exceptions.UndefinedError as e:
        return "error: " + str(e)
check("  run when powersave, balanced-battery or no profile is active (or the read gave nothing), skipped on balanced",
      [when({"stdout_lines": ["Current active profile: powersave"]}),
       when({"stdout_lines": ["Current active profile: balanced-battery"]}),
       when({"stdout_lines": ["No current active profile."]}), when({}),
       when({"stdout_lines": ["Current active profile: balanced"]})], [True, True, True, True, False])
report = tasks.get("Report the pending tuned switch (--check)", {})
check("a --check preview names the pending switch (a debug only there, shown as a change)",
      (str(report.get("when", "")).startswith("ansible_check_mode and "), report.get("changed_when"), "ansible.builtin.debug" in report),
      (True, True, True))
check("  only when a switch is pending (the switch's own condition after it)",
      str(report.get("when", "")).split("ansible_check_mode and ", 1)[-1] == str(switch.get("when")), True)
check("installed, started, read, switched, verified - in that order",
      [names.index(n) for n in (INSTALL, SERVICE, READ, SWITCH, VERIFY)]
      == sorted(names.index(n) for n in (INSTALL, SERVICE, READ, SWITCH, VERIFY)), True)
verify = tasks[VERIFY]
check("the verify can fail the play (no ignore_errors, failed_when or when), in bash, no change",
      ([k for k in ("ignore_errors", "failed_when", "when") if k in verify], verify.get("args", {}).get("executable"),
       verify.get("changed_when")), ([], "/bin/bash", False))
script, shell = verify.get("ansible.builtin.shell", "exit 1"), verify.get("args", {}).get("executable", "/bin/sh")
def run(active, laptop, writeback, nmi=1, vm=False, active_rc=0):
    with tempfile.TemporaryDirectory() as d:
        for n, body in (
                ("tuned-adm", f'[ "$1" = active ] || exit 2\necho "{active}"\nexit {active_rc}\n'),
                ("sysctl", f'[ "$1" = -n ] || exit 2\ncase "$2" in vm.laptop_mode) echo {laptop};; vm.dirty_writeback_centisecs) echo {writeback};;'
                           f' kernel.nmi_watchdog) echo {nmi};; *) exit 2;; esac\n'),
                ("systemd-detect-virt", f'[ "$1" = -q ] || exit 2\nexit {0 if vm else 1}\n')):
            p = os.path.join(d, n)
            open(p, "w").write("#!/bin/sh\n" + body)
            os.chmod(p, os.stat(p).st_mode | stat.S_IEXEC)
        r = subprocess.run([shell, "-c", script], env={**os.environ, "PATH": d + ":" + os.environ["PATH"]},
                           capture_output=True, text=True)
        return r.returncode == 0
B = "Current active profile: balanced"
check("verify passes on bare metal: balanced, laptop mode 0, 500 cs, the NMI watchdog on", run(B, 0, 500), True)
check("  passes in a VM with no NMI watchdog", run(B, 0, 500, nmi=0, vm=True), True)
check("  fails on bare metal with the NMI watchdog still off", run(B, 0, 500, nmi=0), False)
check("  fails on powersave (laptop mode 5, 1500 cs, no NMI watchdog)", run("Current active profile: powersave", 5, 1500, nmi=0), False)
check("  fails on balanced with laptop mode still 5", run(B, 5, 500), False)
check("  fails on balanced with the 15 s writeback still set", run(B, 0, 1500), False)
check("  fails on balanced-battery (the whole line read)", run("Current active profile: balanced-battery", 0, 500), False)
check("  fails with no profile active", run("No current active profile.", 0, 500, active_rc=1), False)
print("tuned-profile: " + ("ALL-PASS" if fails == 0 else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_TUNED
