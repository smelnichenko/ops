#!/bin/bash
# tests/ansible/unit/reads.py, scripts/ci-changed.sh and the runner's UNIT_CHANGED / UNIT_RECORD - a build runs the
# harnesses its change touches, by what each really opens:
#   - which harnesses a change selects: a file a harness opens, its own directory, a path added to or removed from a
#     directory it lists (a new directory: the nearest one above it the map knows), a harness the map does not know or
#     could not record; the runner or reads.py changed, or the change's files not known: all of them. Another harness's
#     directory is no input by the suite directory's listing (every import from the suite lists it);
#   - a run that opens what the map does not hold for it: said, the map to renew; opening less: no fault;
#   - the tracer itself, on a throwaway repository: the files a harness reads and the directories it lists recorded,
#     its own directory and compiled Python left out (the source's open is what counts), the harness's exit passed on;
#   - the runner end to end there: the map recorded (UNIT_RECORD), then only the harness a change touches run, none for
#     a change that touches none, every one for "ALL", and a harness that came to open more fails until the map is
#     renewed;
#   - the change's files (ci-changed.sh): a branch against the newest merge into main it holds, main against its last
#     green build - and ALL where neither is known.
# NOT COVERED: Woodpecker's own variables as it sets them, a kernel without inotify.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
OPS=$PWD
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
g() { git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -c commit.gpgsign=false "$@"; }
# a throwaway repository: two data files, a module, two harnesses, the real runner and reads.py
R=$W/repo
mkdir -p "$R/data" "$R/lib" "$R/tests/ansible/unit/t1" "$R/tests/ansible/unit/t2" "$R/scripts" "$R/docs"
echo a > "$R/data/a.txt"; echo b > "$R/data/b.txt"; echo 'X = 1' > "$R/lib/h.py"; echo d > "$R/docs/d.md"
printf '__pycache__/\n' > "$R/.gitignore"
cp "$OPS/tests/ansible/unit/run.sh" "$OPS/tests/ansible/unit/reads.py" "$R/tests/ansible/unit/"
cp "$OPS/scripts/ci-changed.sh" "$OPS/scripts/ci-lint.sh" "$R/scripts/"
cat > "$R/tests/ansible/unit/t1/run.sh" <<'H'
#!/bin/bash
cd "$(dirname "$0")/../../../.." || exit 1
cat data/a.txt > /dev/null && ls data > /dev/null && python3 -c 'import sys; sys.path.insert(0, "lib"); import h' && cat tests/ansible/unit/t1/own.txt > /dev/null
echo "t1: ALL-PASS"
[ ! -e "$(dirname "$0")/fail" ]
H
cat > "$R/tests/ansible/unit/t2/run.sh" <<'H'
#!/bin/bash
cd "$(dirname "$0")/../../../.." || exit 1
cat data/b.txt > /dev/null
[ ! -e tests/ansible/unit/t2/more ] || cat data/a.txt > /dev/null
echo "t2: ALL-PASS"
H
echo own > "$R/tests/ansible/unit/t1/own.txt"
# main: a base commit, then the forge's merge of a pull request (a real merge commit, its message the forge's); the work
# is a branch from it; lib/__pycache__ holds h's compiled copy (ignored)
(cd "$R" && g init -q && g add -A && g commit -qm base && g checkout -q -b b && echo x > docs/x.md && g add -A && g commit -qm side \
  && g checkout -q main && g merge -q --no-ff -m "Merge pull request 'x' (#1) from b into main" b && g checkout -q -b work \
  && python3 -c 'import sys; sys.path.insert(0, "lib"); import h') || exit 1
export W R OPS
PYTHONDONTWRITEBYTECODE=1 python3 - <<'PYCHECK'
import importlib.util, json, os, subprocess, sys
W, R, OPS = os.environ["W"], os.environ["R"], os.environ["OPS"]
spec = importlib.util.spec_from_file_location("reads", os.path.join(OPS, "tests/ansible/unit/reads.py"))
reads = importlib.util.module_from_spec(spec)
spec.loader.exec_module(reads)
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))
U = "tests/ansible/unit"
MAP = {"a": {"files": ["scripts/x.sh", U + "/templar.py"], "dirs": [".", U]},
       "b": {"files": ["deploy/ansible/playbooks/p.yml"], "dirs": ["deploy/ansible/playbooks"]},
       "c": {"all": "inotify dropped events during the run"}}
HARNESSES = ["a", "b", "c", "d"]
def sel(text):
    changed, why = reads.parse_changed(text)
    return ("ALL", why) if changed is None else reads.select(MAP, changed, HARNESSES)
ALWAYS = ["c", "d"]  # one the map could not record, one it does not know
check("a file a harness opens changed: that harness (and those the map cannot speak for)", sel("M\tscripts/x.sh")[0], ["a"] + ALWAYS)
check("  a file no harness opens: none but those", sel("M\tdeploy/ansible/playbooks/q.yml")[0], ALWAYS)
check("  a file ADDED to a directory a harness lists: that harness", sel("A\tdeploy/ansible/playbooks/new.yml")[0], ["b"] + ALWAYS)
check("  removed from it the same", sel("D\tdeploy/ansible/playbooks/gone.yml")[0], ["b"] + ALWAYS)
check("  added in a NEW directory: the nearest directory above it the map knows is the one whose listing shows it",
      sel("A\tdeploy/ansible/playbooks/tasks/new/t.yml")[0], ["b"] + ALWAYS)
check("  a modification inside a listed directory, of a file not opened: not that harness", sel("M\tdeploy/ansible/playbooks/other.yml")[0], ALWAYS)
check("  a harness's own directory: itself", sel("M\t" + U + "/b/run.sh")[0], ["b"] + ALWAYS)
check("  a NEW harness's directory: no input of one that lists the suite's directory (every import from it does)",
      sel("A\t" + U + "/e/run.sh")[0], ALWAYS)
check("  a helper added beside the harnesses: the ones listing the suite's directory", sel("A\t" + U + "/helper.py")[0], ["a"] + ALWAYS)
check("  a shared helper opened: its users", sel("M\t" + U + "/templar.py")[0], ["a"] + ALWAYS)
check("  a rename: both its paths", sel("R100\tscripts/x.sh\tscripts/y.sh")[0], ["a"] + ALWAYS)
check("  several files: the union, in the suite's order", sel("M\tscripts/x.sh\nA\tdeploy/ansible/playbooks/n.yml")[0], ["a", "b"] + ALWAYS)
check("the runner or reads.py changed: everything, said why",
      [sel("M\t" + U + "/run.sh"), sel("M\t" + U + "/reads.py")[0]],
      [(None, U + "/run.sh changed - it decides what runs"), None])
check("the change's files not known (ALL <why>): everything, the why kept", sel("ALL no commit of main found"), ("ALL", "no commit of main found"))
check("a run that opens more than the map holds: each named; less, or a harness the map could not record: no fault; one the map does not know: said",
      [reads.stale(MAP, "b", {"files": ["deploy/ansible/playbooks/p.yml", "scripts/z.sh"], "dirs": ["deploy/ansible/playbooks", "scripts"]}),
       reads.stale(MAP, "a", {"files": ["scripts/x.sh"], "dirs": []}), reads.stale(MAP, "c", {"files": ["x"], "dirs": []}),
       reads.stale(MAP, "d", {"files": [], "dirs": []})],
      [["file scripts/z.sh", "directory scripts"], [], [], ["d is not in the map"]])

# the tracer, on the throwaway repository (its ignored lib/__pycache__ holds h's compiled copy)
def sh(cmd, **env):
    r = subprocess.run(cmd, shell=True, cwd=R, capture_output=True, text=True, env={**os.environ, "UNIT_JOBS": "2", **env})
    return r.returncode, r.stdout + r.stderr
rc, out = sh(f"python3 {U}/reads.py run {U}/t1/run.sh {W}/t1.json")
rec = json.load(open(os.path.join(W, "t1.json")))
check("the tracer: the files a harness reads and the directories it lists - its own directory left out, the module's SOURCE "
      "recorded though a compiled copy of it lies in the checkout, the harness's exit passed on",
      (rc, rec["files"], [d for d in rec["dirs"] if d in ("data", "lib")], [p for p in rec["files"] + rec["dirs"] if p.startswith(U + "/t1")]),
      (0, ["data/a.txt", "lib/h.py"], ["data", "lib"], []))
open(os.path.join(R, U, "t1", "fail"), "w").close()
check("  a harness that fails: its exit code the tracer's", sh(f"python3 {U}/reads.py run {U}/t1/run.sh {W}/t1.json")[0], 1)
os.remove(os.path.join(R, U, "t1", "fail"))

# the runner end to end: the map recorded, then a change's harnesses alone
rc, out = sh(f"UNIT_RECORD={U}/reads.json bash {U}/run.sh")
themap = json.load(open(os.path.join(R, U, "reads.json")))
check("UNIT_RECORD: every harness run, the map written - a harness a line",
      (rc, sorted(themap), themap["t2"]["files"], "the map written" in out, open(os.path.join(R, U, "reads.json")).read().count("\n")),
      (0, ["t1", "t2"], ["data/b.txt"], True, 4))
def changed(text):
    open(os.path.join(W, "changed"), "w").write(text)
    rc, out = sh(f"UNIT_CHANGED={W}/changed bash {U}/run.sh")
    return rc, [l for l in out.splitlines() if l.startswith(("unit suite:", "== ", "READS:"))]
check("UNIT_CHANGED: a change to a file one harness opens - that one alone runs",
      changed("M\tdata/b.txt\n"), (0, ["unit suite: 1 of 2 harnesses - those this change touches", "== t2"]))
check("  a change no harness opens (a document): none runs, green", changed("M\tdocs/d.md\n"),
      (0, ["unit suite: 0 of 2 harnesses - those this change touches"]))
check("  the change's files not known: every harness", changed("ALL the commit before this push not known\n"),
      (0, ["unit suite: every harness (2) - the commit before this push not known", "== t1", "== t2"]))
open(os.path.join(R, U, "t2", "more"), "w").close()
rc, lines = changed("A\t" + U + "/t2/more\n")
check("  a harness that came to open a file the map does not hold for it: its run fails, the file named, the map to renew",
      (rc, lines[:3], any("renew the map" in l for l in lines)),
      (1, ["unit suite: 1 of 2 harnesses - those this change touches", "== t2",
           "READS: t2 opened what the map does not hold for it: file data/a.txt"], True))
before = json.load(open(os.path.join(R, U, "reads.json")))
rc, out = sh(f"UNIT_CHANGED={W}/changed UNIT_RECORD={U}/reads.json bash {U}/run.sh")
after = json.load(open(os.path.join(R, U, "reads.json")))
check("  the map renewed for the change's harnesses alone (UNIT_RECORD beside UNIT_CHANGED): that harness run and its entry "
      "renewed, the other's kept as it was",
      (rc, [l for l in out.splitlines() if l.startswith("== ")], after["t2"]["files"], after["t1"] == before["t1"]),
      (0, ["== t2"], ["data/a.txt", "data/b.txt"], True))
check("  green again, and a change to that file now runs both harnesses",
      (changed("A\t" + U + "/t2/more\n")[0], changed("M\tdata/a.txt\n")[1]), (0, ["unit suite: 2 of 2 harnesses - those this change touches", "== t1", "== t2"]))

# the change's files
g = "git -c user.name=t -c user.email=t@t -c commit.gpgsign=false"
sh(f"{g} add -A && {g} commit -qm 'the map and a file' && echo c > data/c.txt && {g} add -A && {g} commit -qm more")
env = {"CI_COMMIT_BRANCH": "", "CI_PREV_PIPELINE_STATUS": "", "CI_PREV_PIPELINE_EVENT": "", "CI_PREV_COMMIT_SHA": ""}
rc, out = sh("bash scripts/ci-changed.sh", **env)
check("ci-changed, a branch: every file since the newest merge into main it holds, with git's status letters",
      (rc, "A\tdata/c.txt" in out.splitlines(), "A\t" + U + "/reads.json" in out.splitlines(), "A\tdata/a.txt" in out), (0, True, True, False))
prev = subprocess.run("git rev-parse HEAD~1", shell=True, cwd=R, capture_output=True, text=True).stdout.strip()
main = dict(env, CI_COMMIT_BRANCH="main", CI_PREV_PIPELINE_EVENT="push", CI_PREV_COMMIT_SHA=prev)
check("  main: the commits since its last build when that one was green; red, killed or not an ancestor: ALL",
      [sh("bash scripts/ci-changed.sh", **dict(main, CI_PREV_PIPELINE_STATUS="success"))[1].strip(),
       sh("bash scripts/ci-changed.sh", **dict(main, CI_PREV_PIPELINE_STATUS="failure"))[1][:4],
       sh("bash scripts/ci-changed.sh", **dict(main, CI_PREV_PIPELINE_STATUS="success", CI_PREV_COMMIT_SHA="0" * 40))[1][:4]],
      ["A\tdata/c.txt", "ALL ", "ALL "])
# the lint: every playbook when the change touches Ansible's tree or the lint's config, or its files are not known
lint = lambda **e: sh("CI_LINT='echo LINTED' bash scripts/ci-lint.sh", **dict(env, **e))
check("ci-lint: a change that touches no playbook - nothing linted, green", lint(), (0, "no playbook touched by this change - nothing to lint\n"))
sh(f"mkdir -p deploy/ansible/playbooks && echo '- hosts: all' > deploy/ansible/playbooks/p.yml && {g} add -A && {g} commit -qm play")
check("  a playbook touched: the lint run; its failure the step's",
      (lint(), sh("CI_LINT=false bash scripts/ci-lint.sh", **env)[0]), ((0, "LINTED\n"), 1))
sh(f"{g} checkout -q -b side && echo s > docs/s.md && {g} add -A && {g} commit -qm side && {g} checkout -q work && "
   f"{g} merge -q --no-ff -m \"Merge pull request 'ops half' (#2) from side into main [CI SKIP]\" side && echo e > data/e.txt && {g} add -A && {g} commit -qm after")
check("  a merge into main made with [CI SKIP] in its title is a commit of main too: the files since it alone",
      sh("bash scripts/ci-changed.sh", **env)[1].strip(), "A\tdata/e.txt")
sh(f"{g} checkout -q --orphan lone && {g} commit -qm 'no main in it'")
check("  the change's files not known: the lint run", lint(), (0, "LINTED\n"))
check("  a branch with no merge into main in its history: ALL", sh("bash scripts/ci-changed.sh", **env)[1][:4], "ALL ")
print("reads: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYCHECK
