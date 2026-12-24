#!/bin/bash
# setup-gluster.yml's removal of two old copies of the backups from the Pis' own disks (read there 2026-12-24):
# /var/lib/gluster/backups-brick, the brick of the Gluster volume "backups" of 2026-04-10 (31,452 MB on pi1, 349 MB on
# pi2), and /mnt/backups/offsite, the directory that brick was seeded from (31,356 MB on pi1's root disk) - ten's daily
# rsync target since 2026-03-05, older than the volume and no leftover of it. A cleanup on the Pis is a playbook task,
# never a hand's (2026-10-14). The task's own shell as the playbook holds it, run by its own interpreter against a
# throwaway tree - every absolute path of its text moved under this harness's directory, nothing else changed:
# - both there (pi1): both gone, each named with its size in MB, changed; each alone (pi2 has the brick alone);
# - neither there (the copy's Pis, every later run): nothing removed, nothing said, no change;
# - what lies beside them untouched: the live volumes' bricks, a directory whose name starts as the brick's,
#   /mnt/backups/velero and git-mirror, and what a link inside the brick points at;
# - a filesystem mounted inside one is not entered and the task fails - made in a mount namespace of this harness's own
#   (unshare -Urm) where the host allows one; where it does not (a container), said, and rm's own option for it is
#   read from every call all the same;
# - the script names these two paths and nothing else (no pattern, no variable);
# - a preview removes nothing: no check_mode on the task, its block or its play (12 tasks of this playbook have one, to
#   run in a preview - a shell task with none is skipped there);
# - its tag selects its two tasks alone, as ansible-playbook itself lists them (--list-tasks: no host contacted).
# Fenced: the script's PATH holds this harness's own directory alone - rm there is the real one for paths under the
# throwaway tree and a refusal (recorded, exit 99) for any other; gluster, umount, mount, rmdir, find, mv, systemctl
# and sudo are recorded and refused; any other tool is not found. No refusal may be recorded.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
# ansible-playbook: PATH (the CI image), the repo venv, or the venv behind a pipx ansible-lint - and the Python beside it
AP=$(command -v ansible-playbook 2> /dev/null \
  || { [ -x deploy/ansible/venv/bin/ansible-playbook ] && echo deploy/ansible/venv/bin/ansible-playbook; } \
  || { L=$(command -v ansible-lint 2> /dev/null) && echo "$(dirname "$(readlink -f "$L")")/ansible-playbook"; })
[ -x "${AP:-}" ] || { echo "old-backups-leftovers: no ansible-playbook found (PATH, repo venv, pipx ansible-lint)"; exit 2; }
PY="$(dirname "$AP")/python3"; [ -x "$PY" ] || PY=python3
"$PY" -c 'import ansible, yaml' || { echo "old-backups-leftovers: no python3 with ansible and yaml"; exit 2; }
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir "$W/bin" "$W/cwd" "$W/probe"
# the system's own rm, by its path: the first rm on a caller's PATH may be a stand-in that starts "the next rm on PATH" -
# on the script's PATH that is the stub below, calling itself for good (a Claude session's rm guard did, 2026-12-24)
REAL_RM=/bin/rm
cat > "$W/bin/rm" <<'STUB'
#!/bin/bash
# the real rm for what lies under the harness's tree; any other path (a relative one, one with ..) recorded and refused
# before anything is removed
for a; do
  case "$a" in
    -*) ;;
    *..*) echo "rm $*" >> "$SB/forbidden.log"; exit 99 ;;
    "$SB"/root/?*) ;;
    *) echo "rm $*" >> "$SB/forbidden.log"; exit 99 ;;
  esac
done
echo "rm $*" >> "$SB/rm.log"
exec "$REAL_RM" "$@"
STUB
for tool in gluster umount mount rmdir find mv systemctl sudo; do
  printf '#!/bin/bash\necho "%s $*" >> "$SB/forbidden.log"\nexit 99\n' "$tool" > "$W/bin/$tool"
done
chmod +x "$W/bin"/*
# what the script reads with: the host's own
for tool in du cut; do ln -s "$(command -v "$tool")" "$W/bin/$tool"; done
# a filesystem mounted at $1 with a file in it, then the task's script as every case runs it; what it left in the mount
# read while the mount stands (it goes with the namespace)
cat > "$W/in-namespace.sh" <<'NS'
#!/bin/bash
set -u
mount -t tmpfs none "$1" || exit 90
mkdir "$1/sub" || exit 90
echo kept > "$1/sub/file" || exit 90
env -i PATH="$TASK_PATH" SB="$SB" REAL_RM="$REAL_RM" LC_ALL=C "$TASK_SHELL" -c "$TASK_SCRIPT" > "$SB/ns.out" 2> "$SB/ns.err"
echo $? > "$SB/ns.rc"
cat "$1/sub/file" > "$SB/ns.kept" 2> /dev/null
exit 0
NS
if unshare -Urm bash -c 'mount -t tmpfs none "$1"' probe "$W/probe" 2> /dev/null; then NAMESPACE=yes; else NAMESPACE=no; fi
# the hosts its plays name, for the listing alone
printf 'all:\n  hosts:\n    pi1:\n    pi2:\n    target:\n  children:\n    pis:\n      hosts:\n        pi1:\n        pi2:\n' \
  > "$W/inventory.yml"
W=$W AP=$AP REAL_RM=$REAL_RM NAMESPACE=$NAMESPACE PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYOBL'
import hashlib, os, re, shutil, subprocess, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import condition, render  # noqa: E402

W = os.environ["W"]
ROOT = os.path.join(W, "root")
BOOK = "deploy/ansible/playbooks/setup-gluster.yml"
BRICK, OFFSITE = "/var/lib/gluster/backups-brick", "/mnt/backups/offsite"
TAG = "old-backups-leftovers"
MIB = 1 << 20
fails = 0


def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))


def flat(items):
    for t in items or []:
        yield t
        for k in ("block", "rescue", "always"):
            yield from flat(t.get(k))


def above(items, target):
    """The blocks a task lies in, the outermost first - None where it is not under these tasks."""
    for t in items or []:
        if t is target:
            return []
        for k in ("block", "rescue", "always"):
            inner = above(t.get(k), target)
            if inner is not None:
                return [t] + inner
    return None


def selected(tag):
    """What --tags <tag> runs, as ansible-playbook itself lists it (--list-tasks parses the playbook and contacts no
    host): (its exit, [(task, its tags)]) - its own words on a failure."""
    r = subprocess.run([os.environ["AP"], "-i", os.path.join(W, "inventory.yml"), "--list-tasks", "--tags", tag, BOOK],
                       capture_output=True, text=True, timeout=300, env=dict(os.environ, ANSIBLE_NOCOLOR="1"))
    if r.returncode:
        print("    " + "\n    ".join(r.stderr.strip().splitlines()[-5:]))
    return r.returncode, re.findall(r"^ {6}(.*)\tTAGS: \[(.*)\]$", r.stdout, re.M)


def write(path, data):
    os.makedirs(os.path.dirname(ROOT + path), exist_ok=True)
    with open(ROOT + path, "wb") as f:
        f.write(data)


def tree(brick=True, offsite=True):
    """A Pi's disk under ROOT: the live volumes' bricks and mount points, and - as asked - the old volume's brick (its
    files held twice, as Gluster holds them: a hard link under .glusterfs; a directory's entry there a link) and the
    directory it was seeded from, ten's old rsync target."""
    shutil.rmtree(ROOT, ignore_errors=True)
    for keep in ("/var/lib/gluster/backup-minio-brick/velero/backups/daily/velero-backup.json",
                 "/var/lib/gluster/backup-minio-brick/.glusterfs/00/00/root", "/var/lib/gluster/backups-brick-2/kept",
                 "/var/lib/gluster/backup-git-mirror-brick/schnappy/ops.git/HEAD",
                 "/mnt/backups/velero/kept", "/mnt/backups/git-mirror/schnappy/ops.git/HEAD"):
        write(keep, keep.encode())
    if brick:
        write(BRICK + "/offsite/velero/kopia/p0001", os.urandom(MIB + 300_000))
        os.makedirs(ROOT + BRICK + "/.glusterfs/ab/cd")
        os.link(ROOT + BRICK + "/offsite/velero/kopia/p0001", ROOT + BRICK + "/.glusterfs/ab/cd/abcd-0001")
        os.symlink("../../../../backup-minio-brick/velero", ROOT + BRICK + "/.glusterfs/ab/cd/abcd-0002")
        write(BRICK + "/git-mirror/schnappy/ops.git/HEAD", b"ref: refs/heads/main\n")
    if offsite:
        write(OFFSITE + "/velero/kopia/q0001", os.urandom(2 * MIB + 300_000))
        write(OFFSITE + "/.minio.sys/format.json", b"{}")
        write(OFFSITE + "/vault-snapshots/vault-2026-03-04.snap", os.urandom(5000))


def entries(top):
    """Every path under top, itself too - links named, never followed."""
    yield top
    for d, dirs, files in os.walk(top):
        for n in dirs + files:
            yield os.path.join(d, n)


def megabytes(path):
    """A tree's size counted apart from du: each inode's blocks once (a hard link no second time), in MiB, rounded up."""
    blocks = {(s.st_dev, s.st_ino): s.st_blocks for s in map(os.lstat, entries(ROOT + path))}
    return -(-sum(blocks.values()) * 512 // MIB)


def holds(without=()):
    """What the tree holds: each path's kind and content - but what lies under the paths named."""
    out = {}
    for p in entries(ROOT):
        rel = p[len(ROOT):]
        if any(rel == w or rel.startswith(w + "/") for w in without):
            continue
        if os.path.islink(p):
            out[rel] = "-> " + os.readlink(p)
        elif os.path.isdir(p):
            out[rel] = "dir"
        else:
            with open(p, "rb") as f:
                out[rel] = hashlib.sha256(f.read()).hexdigest()
    return out


def log(name):
    path = os.path.join(W, name)
    return open(path).read().splitlines() if os.path.exists(path) else []


def run(script):
    """The script as Ansible's shell module starts it (<executable> -c <text>): (rc, stdout lines, stderr, rm's calls)."""
    if os.path.exists(os.path.join(W, "rm.log")):
        os.remove(os.path.join(W, "rm.log"))
    r = subprocess.run([SHELL, "-c", script], capture_output=True, text=True, cwd=os.path.join(W, "cwd"), timeout=120,
                       env=TASK_ENV)
    return r.returncode, r.stdout.splitlines(), r.stderr, log("rm.log")


def case(name, brick, offsite):
    """One run on a tree with the leftovers asked for: all of what the task did and said against all of what it should."""
    tree(brick, offsite)
    there = [p for p, on in ((BRICK, brick), (OFFSITE, offsite)) if on]
    sizes = {p: megabytes(p) for p in there}
    rest = holds(without=there)
    rc, out, err, calls = run(moved)
    got = {"rc": rc, "said": out, "changed": changed(rc, out), "left": holds() == rest, "rm": calls, "stderr": err}
    want = {"rc": 0, "said": [f"removed {ROOT}{p} ({sizes[p]} MB)" for p in there], "changed": bool(there), "left": True,
            "rm": [f"rm -rf --one-file-system {ROOT}{p}" for p in there], "stderr": ""}
    check(name, got, want)
    return sizes


def changed(rc, out):
    return condition(task["changed_when"], **{task["register"]: {"rc": rc, "stdout": "\n".join(out), "stdout_lines": out}})


plays = yaml.safe_load(open(BOOK))
play = next(p for p in plays if p.get("name") == "Remove old backups volume")
found = [t for t in flat(play["tasks"]) if any(p in str(t.get("ansible.builtin.shell", "")) for p in (BRICK, OFFSITE))]
check("the play that removes the old volume's mounts, on both Pis as root, removes these two copies: one shell task",
      (play.get("hosts"), play.get("become"), len(found)), ("pi1,pi2", True, 1))
if len(found) != 1:
    print(f"old-backups-leftovers: {fails} FAILED")
    sys.exit(1)
task = found[0]
script = task["ansible.builtin.shell"]
SHELL = (task.get("args") or {}).get("executable")
check("its shell: bash, as its pipefail needs", SHELL, "/bin/bash")
# an absolute path: a slash that starts a word
START = r"(?<![\w.$}/-])/(?=[A-Za-z])"
check("the script names these two paths and nothing else - no other path, none longer or with a pattern, no variable",
      (sorted(re.findall(START + r"[^\s;\"')]*", script)), "{{" in script or "{%" in script),
      (sorted([BRICK, OFFSITE]), False))
blocks = above(play["tasks"], task)
names = [t.get("name") for t in flat(blocks[:1] or [task]) if "block" not in t]
check(f"--tags {TAG} runs its two tasks and no other of the playbook, as ansible-playbook lists them (no other task "
      "holds the tag, none is tagged always)", (selected(TAG), len(names)), ((0, [(n, TAG) for n in names]), 2))
# a shell task is skipped in a preview unless it says check_mode: false (12 tasks of this playbook do, their reads)
check("a preview (--check) removes nothing: no check_mode on the task, on a block above it or on its play",
      [x.get("name") for x in (play, *blocks, task) if "check_mode" in x], [])
say = next((t for t in flat(blocks[:1] or [task]) if "ansible.builtin.debug" in t), {})
reg = task["register"]
SAID = ["removed a (1 MB)"]
check("what was removed is said in the run itself: its lines printed when it removed anything - not when nothing was "
      "there, not in a preview (the removal skipped: no output to read)",
      (render(say.get("ansible.builtin.debug", {}).get("msg", ""), **{reg: {"stdout_lines": SAID}}),
       [condition(say.get("when", True), **{reg: r}) for r in
        ({"changed": True, "stdout": SAID[0], "stdout_lines": SAID}, {"changed": False, "stdout": "", "stdout_lines": []},
         {"changed": False, "skipped": True})]),
      (SAID, [True, False, False]))

# every absolute path of the script under the tree: what a changed script names beside its two paths lands there too
moved = re.sub(START, ROOT + "/", script)
fence = os.environ.get("FENCE")
TASK_ENV = {"PATH": (fence + ":" if fence else "") + os.path.join(W, "bin"), "SB": W, "REAL_RM": os.environ["REAL_RM"],
            "LC_ALL": "C"}
sizes = case("both there (pi1): both gone, each said with its size, changed - by rm on its own filesystem; all beside "
             "them as it was (the other bricks, the name that starts as the brick's, velero, git-mirror, a link's target)",
             True, True)
# 1.3 MiB in the brick, linked twice, 2.3 MiB in the other: counted once the brick is the smaller, twice it is not
check("  their sizes told apart (the brick's file counted once, not again for its hard link)",
      sizes[BRICK] < sizes[OFFSITE], True)
rest = holds()
rc, out, err, calls = run(moved)
check("run again (every later run): nothing removed, nothing said, no change",
      (rc, out, changed(rc, out), holds() == rest, calls), (0, [], False, True, []))
case("the brick alone (pi2): gone and said, changed", True, False)
case("/mnt/backups/offsite alone: gone and said, changed", False, True)
case("neither there (the copy's Pis): nothing removed, nothing said, no change", False, False)

# a filesystem mounted inside /mnt/backups/offsite (at its velero): its content stays, the task fails naming it; what
# was on the directory's own filesystem is gone, and so is the brick, removed and said before it
if os.environ["NAMESPACE"] == "yes":
    tree()
    shutil.rmtree(ROOT + OFFSITE + "/velero")
    os.mkdir(ROOT + OFFSITE + "/velero")
    for f in ("ns.out", "ns.err", "ns.rc", "ns.kept"):
        if os.path.exists(os.path.join(W, f)):
            os.remove(os.path.join(W, f))
    ns = subprocess.run(["unshare", "-Urm", "bash", os.path.join(W, "in-namespace.sh"), ROOT + OFFSITE + "/velero"],
                        capture_output=True, text=True, timeout=120, cwd=os.path.join(W, "cwd"),
                        env=dict(os.environ, SB=W, TASK_PATH=TASK_ENV["PATH"], TASK_SHELL=SHELL, TASK_SCRIPT=moved))
    out = log("ns.out")
    check("a filesystem mounted inside one of them: not entered - its file kept, the task failed naming the mount point; "
          "the directory's own content gone, the brick removed and said before it, the directory itself not said removed",
          (ns.returncode, log("ns.kept"), log("ns.rc") not in ([], ["0"]), ROOT + OFFSITE + "/velero" in " ".join(log("ns.err")),
           sorted(os.listdir(ROOT + OFFSITE)), os.path.exists(ROOT + BRICK), [line.split(" (")[0] for line in out]),
          (0, ["kept"], True, True, ["velero"], False, [f"removed {ROOT}{BRICK}"]))
else:
    print("SKIP a filesystem mounted inside one of them - no mount namespace of its own allowed here (unshare -Urm, a "
          "tmpfs): not tested on this host; rm's --one-file-system read from every call above")
check("nothing reached outside the tree: no rm of another path, no gluster, umount, mount, rmdir, find, mv, systemctl, sudo",
      log("forbidden.log"), [])
print("old-backups-leftovers: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYOBL
