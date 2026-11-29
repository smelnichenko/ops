#!/bin/bash
# scripts/upgrade-riders.sh - the riders (pull requests labelled rides-next-unit) folded into a unit's branches - with real
# git against throwaway bare repositories standing in for Forgejo (its pull request heads as refs/pull/<n>/head), the
# label script stubbed: a rider merged into renovate/<unit> with main in one push (the runner's merge commits, the rider's
# commits kept), the unit labelled stop-updating BEFORE anything is pushed (refused: nothing pushed); run again, a rider
# already in counted, nothing pushed; left for a later unit and said: one that conflicts (another rider beside it still
# folded), one whose head moved since it was read, a repo whose unit branch moved from its head, a repo whose main
# conflicts, a repo the unit has no head in; none: the riders file removed, nothing labelled.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
REAL=$PWD
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
python3 - "$REAL" "$W" <<'PYRIDERS'
import os, shutil, subprocess, sys
REAL, W = sys.argv[1], sys.argv[2]
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
ENV = {**os.environ, "GIT_AUTHOR_NAME": "Sergei", "GIT_AUTHOR_EMAIL": "s@example.org", "GIT_COMMITTER_NAME": "Sergei",
       "GIT_COMMITTER_EMAIL": "s@example.org", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_NOSYSTEM": "1"}
def git(*a, cwd=None):
    return subprocess.run(["git", *a], cwd=cwd, env=ENV, capture_output=True, text=True, check=True).stdout.strip()
OPS, ST, FORGE = os.path.join(W, "ops"), os.path.join(W, "st"), os.path.join(W, "forge")
os.makedirs(os.path.join(OPS, "scripts")); os.makedirs(ST)
shutil.copy(os.path.join(REAL, "scripts/upgrade-riders.sh"), os.path.join(OPS, "scripts"))
label = os.path.join(OPS, "scripts/upgrade-label.py")
open(label, "w").write(f'''#!/bin/bash
ST={ST}
echo "$*" >> "$ST/calls"
case "$2" in
  --riders) cat "$ST/riders" 2>/dev/null; exit "$(cat "$ST/riders.rc" 2>/dev/null || echo 0)" ;;
  stop-updating) exit "$(cat "$ST/label.rc" 2>/dev/null || echo 0)" ;;
esac
exit 9
''')
os.chmod(label, 0o755)

def repo(name, unit_line="unit: 1\n", main_extra=None, riders=()):
    """a bare repo schnappy/<name>: main (values.yaml), renovate/u (the unit's change to it), main moved past it
    (main_extra: (file, text)), each rider (n, file, text) a branch off main pushed as refs/pull/<n>/head"""
    bare = os.path.join(FORGE, "schnappy", name + ".git")
    if os.path.exists(bare):
        shutil.rmtree(bare)
    git("init", "-q", "--bare", "-b", "main", bare)
    wd = os.path.join(W, "wd-" + name)
    shutil.rmtree(wd, ignore_errors=True)
    git("init", "-q", "-b", "main", wd)
    open(os.path.join(wd, "values.yaml"), "w").write("unit: 0\nother: 0\n")
    git("add", "-A", cwd=wd); git("commit", "-qm", "base", cwd=wd)
    base = git("rev-parse", "HEAD", cwd=wd)
    git("checkout", "-qb", "renovate/u", cwd=wd)
    open(os.path.join(wd, "values.yaml"), "w").write(unit_line + "other: 0\n")
    git("commit", "-qam", "renovate: unit", cwd=wd)
    tip = git("rev-parse", "HEAD", cwd=wd)
    git("checkout", "-q", "main", cwd=wd)
    if main_extra:
        open(os.path.join(wd, main_extra[0]), "w").write(main_extra[1])
        git("add", "-A", cwd=wd); git("commit", "-qm", "main moved", cwd=wd)
    heads = {}
    for n, f, text in riders:
        git("checkout", "-qb", f"rider{n}", base, cwd=wd)
        open(os.path.join(wd, f), "w").write(text)
        git("add", "-A", cwd=wd); git("commit", "-qm", f"rider {n}", cwd=wd)
        heads[n] = git("rev-parse", "HEAD", cwd=wd)
        git("checkout", "-q", "main", cwd=wd)
    git("push", "-q", bare, "main", "renovate/u", *[f"rider{n}:refs/pull/{n}/head" for n, _, _ in riders], cwd=wd)
    return bare, tip, heads

def run(heads_lines, riders_lines, label_rc=0, keep_out=False, riders_rc=0):
    """keep_out: the riders file an earlier run wrote kept (it names that run's riders)"""
    for f in ("calls", "label.rc", "riders.rc") + (() if keep_out else ("out",)):
        if os.path.exists(os.path.join(ST, f)):
            os.remove(os.path.join(ST, f))
    open(os.path.join(ST, "riders"), "w").write("".join(l + "\n" for l in riders_lines))
    if label_rc:
        open(os.path.join(ST, "label.rc"), "w").write(str(label_rc))
    if riders_rc:
        open(os.path.join(ST, "riders.rc"), "w").write(str(riders_rc))
    open(os.path.join(ST, "heads"), "w").write("".join(l + "\n" for l in heads_lines))
    out = os.path.join(ST, "out")
    r = subprocess.run(["bash", os.path.join(OPS, "scripts/upgrade-riders.sh"), "u", os.path.join(ST, "heads"), out],
                       env={**ENV, "UPGRADE_FORGEJO_GIT": "file://" + FORGE, "TMPDIR": W}, capture_output=True, text=True, timeout=60)
    calls = open(os.path.join(ST, "calls")).read().split("\n")[:-1] if os.path.exists(os.path.join(ST, "calls")) else []
    folded = open(out).read() if os.path.exists(out) else None
    return r.returncode, r.stdout, calls, folded

def tip_of(bare, ref="renovate/u"):
    return git("--git-dir", bare, "rev-parse", ref)

# 1. a rider, main moved: one push - the rider merged in by the runner, then main; labelled first
bare, tip, rh = repo("infra", main_extra=("main.txt", "main\n"), riders=[(7, "rider.txt", "rider\n")])
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"])
new = tip_of(bare)
merge_main = git("--git-dir", bare, "log", "-1", "--format=%P|%an <%ae>|%s", new).split("|")
rider_merge = merge_main[0].split()[0]
check("a rider: pushed (10), labelled stop-updating, the riders file names it",
      (rc, calls, folded), (10, ["u --riders", "u stop-updating"], f"schnappy/infra 7 {rh[7]}\n"))
check("  the push: main merged last, by the runner, onto the rider's merge commit",
      (merge_main[1:], merge_main[0].split()[1] == tip_of(bare, "main")), (["Upgrade Runner <upgrade-runner@pmon.dev>", "Merge main into renovate/u (its riders with it)"], True))
check("  the rider's merge commit: the unit's head first, the rider's head second, by the runner",
      git("--git-dir", bare, "log", "-1", "--format=%P|%an|%s", rider_merge),
      f"{tip} {rh[7]}|Upgrade Runner|rides-next-unit: schnappy/infra#7 merged into renovate/u, proven with it")
check("  its tree: the unit's change, the rider's file, main's file",
      sorted(git("--git-dir", bare, "ls-tree", "--name-only", new).split()) + [git("--git-dir", bare, "show", f"{new}:values.yaml").split()[1]],
      ["main.txt", "rider.txt", "values.yaml", "1"])
check("  the rider's own commit kept, its author its own", git("--git-dir", bare, "log", "-1", "--format=%an %s", rh[7]), "Sergei rider 7")

# 2. run again on the new head: already in - nothing pushed, nothing labelled, still named
rc, out, calls, folded = run([f"schnappy/infra 4 {new} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"])
check("again: the rider already in - nothing pushed (0), not labelled, the riders file still names it",
      (rc, calls, folded, tip_of(bare), "already in" in out), (0, ["u --riders"], f"schnappy/infra 7 {rh[7]}\n", new, True))

# 2b. withdrawn after its fold (unlabelled, closed - no longer listed): its commits stay on the branch, so it stays named
rc, out, calls, folded = run([f"schnappy/infra 4 {new} {'e' * 40}"], [], keep_out=True)
check("a rider withdrawn after its fold: still named (its head on the branch), nothing pushed or labelled",
      (rc, calls, folded, "still on renovate/u" in out), (0, ["u --riders"], f"schnappy/infra 7 {rh[7]}\n", True))
# 2c. the listing not read: the run stops (a rider on the branch would go unnamed), the riders file as it was
rc, out, calls, folded = run([f"schnappy/infra 4 {new} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"], keep_out=True, riders_rc=1)
check("the listing not read: a failure (1), nothing pushed, the riders file kept",
      (rc, tip_of(bare), folded, "the run stops" in out), (1, new, f"schnappy/infra 7 {rh[7]}\n", True))

# 3. none: nothing labelled, the riders file removed
rc, out, calls, folded = run([f"schnappy/infra 4 {new} {'e' * 40}"], [])
check("no rider: nothing (0), not labelled, no riders file", (rc, calls, folded, tip_of(bare)), (0, ["u --riders"], None, new))

# 4. one conflicting beside a good one: the good one folded, the other left and said
bare, tip, rh = repo("infra", riders=[(7, "rider.txt", "rider\n"), (8, "values.yaml", "unit: 9\nother: 0\n")])
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}", f"schnappy/infra 8 {rh[8]}"])
check("a conflicting rider beside a good one: the good one folded (10), the other left for a later unit, said",
      (rc, folded, "RIDER LEFT schnappy/infra#8: it conflicts" in out, git("--git-dir", bare, "log", "-1", "--format=%P", tip_of(bare))),
      (10, f"schnappy/infra 7 {rh[7]}\n", True, f"{tip} {rh[7]}"))

# 5. its head moved since it was read: left, nothing pushed
bare, tip, rh = repo("infra", riders=[(7, "rider.txt", "rider\n")])
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/infra 7 {'f' * 40}"])
check("a rider whose head moved since it was read: left, said, nothing pushed or labelled",
      (rc, folded, "its head moved" in out, tip_of(bare), calls), (0, None, True, tip, ["u --riders"]))

# 5b. an earlier run's rider whose head is not on the branch (never pushed there): not named
open(os.path.join(ST, "out"), "w").write(f"schnappy/infra 9 {'d' * 40}\n")
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [], keep_out=True)
check("an earlier run's rider not on the branch: no longer named, the riders file removed", (rc, folded), (0, None))

# 6. the unit's branch moved from its head (the heads file's): the repo left
rc, out, calls, folded = run([f"schnappy/infra 4 {'c' * 40} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"])
check("the unit's branch moved from its head: its riders left, said, nothing pushed",
      (rc, folded, "moved from its head" in out, tip_of(bare)), (0, None, True, tip))

# 7. the label refused: nothing pushed, a failure
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"], label_rc=1)
check("stop-updating refused: a failure (1), nothing pushed", (rc, tip_of(bare), "nothing pushed" in out), (1, tip, True))

# 8. main conflicting with the unit and its riders: left, nothing pushed
bare, tip, rh = repo("infra", main_extra=("values.yaml", "unit: 5\nother: 0\n"), riders=[(7, "rider.txt", "rider\n")])
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/infra 7 {rh[7]}"])
check("main conflicting with the unit and its riders: left, said, nothing pushed or labelled",
      (rc, folded, "main conflicts" in out, tip_of(bare), calls), (0, None, True, tip, ["u --riders"]))

# 9. a rider in a repo the unit has no head in: left, said; a line that is none ignored
bare, tip, rh = repo("infra")
ob, otip, orh = repo("ops", riders=[(3, "ops.txt", "ops\n")])
rc, out, calls, folded = run([f"schnappy/infra 4 {tip} {'e' * 40}"], [f"schnappy/ops 3 {orh[3]}", "RIDER LEFT junk"])
check("a rider in a repo the unit has no head in: left, said, nothing pushed",
      (rc, folded, "RIDER LEFT schnappy/ops: renovate/u has no head there" in out, tip_of(ob)), (0, None, True, otip))
print("upgrade-riders: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYRIDERS
