#!/bin/bash
# setup-host-hardening.yml's tuned: balanced, switched only when another profile is active, and verified - the active
# profile read as a whole line (balanced-battery is not balanced) and the writeback it leaves to the kernel, laptop
# mode off and the flusher every 5 s, as powersave's 5 and 15 s would fail. The verify's shell runs against stub
# tuned-adm and sysctl commands.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml, jinja2' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 exec "$PY" - <<'PY_TUNED'
import os, stat, subprocess, sys, tempfile, yaml, jinja2
fails = 0
def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name)
    if got != want:
        print(f"    got:  {got!r}\n    want: {want!r}")
        fails += 1
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-host-hardening.yml"))[0]
tasks = {t["name"]: t for t in play["tasks"]}
names = list(tasks)
check("tuned installed from the distribution", tasks["Install tuned"]["ansible.builtin.apt"], {"name": "tuned", "state": "present"})
switch = tasks["Switch tuned to balanced"]
check("the switch is to balanced", switch["ansible.builtin.command"], "tuned-adm profile balanced")
env = jinja2.Environment()
cond = switch.get("when", "true")  # no when: the switch runs on every play
when = lambda lines: env.from_string("{{ " + cond + " }}").render(_tuned_active={"stdout_lines": lines}) in ("True", "true")
check("  run when powersave (or any other) is active, skipped when balanced is",
      [when(["Current active profile: powersave"]), when(["Current active profile: balanced-battery"]),
       when(["Current active profile: balanced"])], [True, True, False])
check("  read before, verified after, in that order",
      names.index("Read tuned's active profile") < names.index("Switch tuned to balanced")
      < names.index("Verify tuned's profile and the writeback it leaves to the kernel"), True)
script = tasks["Verify tuned's profile and the writeback it leaves to the kernel"]["ansible.builtin.shell"]
def verify(active, laptop, writeback):
    with tempfile.TemporaryDirectory() as d:
        for n, body in (("tuned-adm", f'[ "$1" = active ] && echo "Current active profile: {active}"\n'),
                        ("sysctl", f'case "$2" in vm.laptop_mode) echo {laptop};; vm.dirty_writeback_centisecs) echo {writeback};; esac\n')):
            p = os.path.join(d, n)
            open(p, "w").write("#!/bin/sh\n" + body)
            os.chmod(p, os.stat(p).st_mode | stat.S_IEXEC)
        r = subprocess.run(["/bin/bash", "-c", script], env={**os.environ, "PATH": d + ":" + os.environ["PATH"]},
                           capture_output=True, text=True)
        return r.returncode == 0
check("verify passes on balanced with the kernel's writeback (laptop mode 0, 500 cs)", verify("balanced", 0, 500), True)
check("  fails on powersave (laptop mode 5, 1500 cs)", verify("powersave", 5, 1500), False)
check("  fails on balanced with laptop mode still 5", verify("balanced", 5, 500), False)
check("  fails on balanced with the 15 s writeback still set", verify("balanced", 0, 1500), False)
check("  fails on balanced-battery (the whole line read)", verify("balanced-battery", 0, 500), False)
print("tuned-profile: " + ("ALL-PASS" if fails == 0 else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_TUNED
