#!/usr/bin/env python3
"""Which unit harnesses a change touches - from the files each harness really opens, not from what its text mentions.

The suite is 189 harnesses and about 145 CPU-minutes; every ops push ran all of it, 16 minutes alone and 30 beside
another build, whatever the push changed (the owner, 2026-12-25: it should be one minute). A harness depends on the
repo files it opens and on the directories it lists: a change that touches none of them cannot change its verdict.
Picking by what a harness's text mentions was measured first and is useless (140 of 187 picked for a one-line change).

  reads.py run <harness run.sh> <out.json>
      The harness run in a private copy of the working tree (tracked files and new ones not ignored; .git and the
      ignored trees linked in, compiled Python left out), every open of a file or a directory in the copy recorded by
      inotify. Writes {"files": [...], "dirs": [...]} - repo paths, the harness's own directory left out - or
      {"all": "<why>"} when the record cannot be trusted (the kernel dropped events). Exits as the harness did.
  reads.py select <reads.json> <changed>
      <changed>: lines "<status>\\t<path>" as `git diff --name-status` prints them (a rename: both paths), or the one
      line "ALL <why>". Prints the harnesses to run, one a line - or "ALL <why>". A harness runs when the map does not
      know it, when the map could not record it, when a changed path is its own, is a file it opens, or is added to /
      removed from a directory it lists - the path's own directory or, where that is new to the map, the nearest one
      above it the map knows (a walk finds the new directory there). A path inside another harness's directory counts
      only as a file opened: the suite's directory is listed by every Python import from it. A change to the runner
      or to this file runs everything - they decide what runs.
  reads.py stale <reads.json> <harness> <out.json>
      Exit 1, the paths named, when the run opened something the map does not hold for the harness: the map is renewed
      in the same change (UNIT_RECORD=tests/ansible/unit/reads.json bash tests/ansible/unit/run.sh, in the build's
      image). Opening less is no fault.
  reads.py join <directory of <harness>.json> <reads.json>
      The records of a run written into the map - its entries renewed, the others kept, a harness whose directory is
      gone dropped - a harness a line, sorted.

What is NOT seen: a file only stat'ed (its existence or mode judged, never read) and anything outside the working
tree (the image's tools). A harness that judges existence alone lists the directory, and that listing is recorded.
"""
import ctypes
import json
import os
import select as _select
import shutil
import signal
import subprocess
import sys
import tempfile
import threading

UNIT = "tests/ansible/unit"
RUNNER = (UNIT + "/run.sh", UNIT + "/reads.py")
FILES, DIRS, ALL = "files", "dirs", "all"
IN_OPEN, IN_ISDIR, IN_Q_OVERFLOW = 0x20, 0x40000000, 0x4000
IN_NONBLOCK, IN_CLOEXEC = 0o4000, 0o2000000


def git_paths(root, *args):
    out = subprocess.run(["git", "-c", "safe.directory=*", "-C", root, *args, "-z"], capture_output=True, check=True).stdout
    return [f for f in out.decode().split("\0") if f]


def copy_tree(root, dest):
    """the working tree as a checkout has it - tracked files and new ones not ignored - copied; .git and the ignored
    trees (a virtualenv, installed collections) linked in. No compiled Python: with a module's cache at hand Python
    only stats its source, and the open of the source is what records the harness's use of it."""
    for f in git_paths(root, "ls-files", "--cached", "--others", "--exclude-standard"):
        src, dst = os.path.join(root, f), os.path.join(dest, f)
        if not os.path.lexists(src):
            continue  # tracked, deleted in the working tree
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if os.path.islink(src):
            os.symlink(os.readlink(src), dst)
        else:
            shutil.copy2(src, dst)
    linked = [".git"] + [f.rstrip("/") for f in git_paths(root, "ls-files", "--others", "--ignored", "--exclude-standard", "--directory")]
    for f in linked:
        src, dst = os.path.join(root, f), os.path.join(dest, f)
        compiled = os.path.basename(f) == "__pycache__" or f.endswith(".pyc")
        if not compiled and os.path.lexists(src) and not os.path.lexists(dst) and os.path.isdir(os.path.dirname(dst)):
            os.symlink(src, dst)


class Watch:
    """every open under a directory tree (its links not followed), by inotify"""

    def __init__(self, top):
        self.libc = ctypes.CDLL("libc.so.6", use_errno=True)
        self.fd = self.libc.inotify_init1(IN_NONBLOCK | IN_CLOEXEC)
        if self.fd < 0:
            raise OSError(ctypes.get_errno(), "inotify_init1")
        self.wd, self.seen, self.lost, self.stop = {}, set(), False, threading.Event()
        for d, subdirs, _ in os.walk(top):
            subdirs[:] = [s for s in subdirs if not os.path.islink(os.path.join(d, s))]
            wd = self.libc.inotify_add_watch(self.fd, os.fsencode(d), IN_OPEN)
            if wd < 0:
                raise OSError(ctypes.get_errno(), f"inotify_add_watch {d}")
            self.wd[wd] = os.path.relpath(d, top)
        # the walk above opened every directory itself: those opens are none of the harness's
        self.drain()
        self.seen.clear()
        self.thread = threading.Thread(target=self.loop, daemon=True)
        self.thread.start()

    def event(self, buf, at):
        """one event at buf[at:]: kept in seen; the offset of the next"""
        wd = ctypes.c_int.from_buffer_copy(buf, at).value
        mask, length = (ctypes.c_uint32.from_buffer_copy(buf, at + o).value for o in (4, 12))
        name = buf[at + 16:at + 16 + length].split(b"\0", 1)[0].decode(errors="surrogateescape")
        if mask & IN_Q_OVERFLOW:
            self.lost = True
        elif wd in self.wd:
            d = self.wd[wd]
            self.seen.add((os.path.normpath(os.path.join(d, name)) if name else d, bool(mask & IN_ISDIR)))
        return at + 16 + length

    def drain(self):
        while True:
            try:
                buf = os.read(self.fd, 1 << 16)
            except BlockingIOError:
                return
            at = 0
            while at < len(buf):
                at = self.event(buf, at)

    def loop(self):
        while not self.stop.is_set():
            _select.select([self.fd], [], [], 0.2)
            self.drain()

    def end(self):
        self.stop.set()
        self.thread.join()
        self.drain()
        os.close(self.fd)
        return self.seen, self.lost


def plain_signals():
    """as the runner starts a harness: no signal blocked, every one a harness's cases send at its default"""
    signal.pthread_sigmask(signal.SIG_SETMASK, [])
    for s in (signal.SIGPIPE, signal.SIGXFSZ, signal.SIGINT, signal.SIGHUP, signal.SIGQUIT, signal.SIGTERM):
        signal.signal(s, signal.SIG_DFL)


def run(run_sh, out):
    run_sh = os.path.abspath(run_sh)
    root = subprocess.run(["git", "-c", "safe.directory=*", "-C", os.path.dirname(run_sh), "rev-parse", "--show-toplevel"],
                          capture_output=True, text=True, check=True).stdout.strip()
    rel = os.path.relpath(run_sh, root)
    own = os.path.dirname(rel)
    with tempfile.TemporaryDirectory(prefix="reads-") as tmp:
        dest = os.path.join(tmp, "tree")
        os.makedirs(dest)
        copy_tree(root, dest)
        watch = Watch(dest)
        # the copy shares the checkout's .git: no command of a harness takes its index lock for a refresh
        rc = subprocess.run(["bash", os.path.join(dest, rel)], stdin=subprocess.DEVNULL, preexec_fn=plain_signals, check=False,
                            env={**os.environ, "GIT_OPTIONAL_LOCKS": "0"}).returncode
        seen, lost = watch.end()
    if lost:
        record = {ALL: "inotify dropped events during the run"}
    else:
        kept = [(p, d) for p, d in seen if p != own and not p.startswith(own + "/") and p != ".git" and not p.startswith(".git/")]
        record = {FILES: sorted(p for p, d in kept if not d), DIRS: sorted(p for p, d in kept if d)}
    with open(out, "w") as f:
        json.dump(record, f)
    return rc


def parse_changed(text):
    """[(added or removed, path)] from `git diff --name-status` lines; None for "ALL <why>" (the why kept)"""
    if text.startswith("ALL"):
        return None, text.strip()[3:].strip() or "the change's files are not known"
    out = []
    for line in text.splitlines():
        parts = line.split("\t")
        if len(parts) >= 2 and parts[0]:
            out += [(parts[0][0] in "ADRC", p) for p in parts[1:]]
    return out, None


def listed_in(path, known):
    """the directory whose listing shows the path added or removed: its own, or the nearest above it the map knows"""
    d = os.path.dirname(path) or "."
    while d != "." and d not in known:
        d = os.path.dirname(d) or "."
    return d


def touched(rec, own, changed, where):
    """does the change touch the harness of this record"""
    files, dirs = set(rec.get(FILES, ())), set(rec.get(DIRS, ()))
    for listing, path in changed:
        if path == own or path.startswith(own + "/") or path in files:
            return True
        # a path inside ANOTHER harness's directory is no input by a listing: the suite's directory is listed by every
        # import from it, and the directories above it by whatever walks the tree
        inside_another = path.startswith(UNIT + "/") and path.count("/") > UNIT.count("/") + 1
        if listing and not inside_another and where[path] in dirs:
            return True
    return False


def known_dirs(reads):
    """every directory the map speaks of: one a harness lists, or one that holds a file a harness opens"""
    recorded = [rec for rec in reads.values() if isinstance(rec, dict)]
    known = {d for rec in recorded for d in rec.get(DIRS, ())}
    return known | {os.path.dirname(f) or "." for rec in recorded for f in rec.get(FILES, ())}


def select(reads, changed, harnesses):
    """(None, why) for everything, or ([harness], None)"""
    for _, path in changed:
        if path in RUNNER:
            return None, f"{path} changed - it decides what runs"
    known = known_dirs(reads)
    where = {p: listed_in(p, known) for listing, p in changed if listing}
    out = []
    for h in harnesses:
        rec = reads.get(h)
        if not isinstance(rec, dict) or ALL in rec or touched(rec, f"{UNIT}/{h}", changed, where):
            out.append(h)
    return out, None


def stale(reads, harness, record):
    rec = reads.get(harness)
    if not isinstance(rec, dict):
        return [f"{harness} is not in the map"]
    if ALL in rec or ALL in record:
        return []
    return ([f"file {p}" for p in record[FILES] if p not in set(rec.get(FILES, ()))]
            + [f"directory {p}" for p in record[DIRS] if p not in set(rec.get(DIRS, ()))])


def join(records, out):
    """the records of a run written into the map: its entries renewed, the others kept (a harness whose directory is
    gone dropped), a harness a line, sorted"""
    try:
        themap = json.load(open(out))
    except (OSError, ValueError):
        themap = {}
    for f in os.listdir(records):
        if f.endswith(".json"):
            themap[f[:-5]] = json.load(open(os.path.join(records, f)))
    suite = os.path.dirname(os.path.abspath(out))
    lines = [json.dumps(n) + ": " + json.dumps(themap[n], sort_keys=True) for n in sorted(themap)
             if os.path.isfile(os.path.join(suite, n, "run.sh"))]
    with open(out, "w") as f:
        f.write("{\n" + ",\n".join(lines) + "\n}\n")
    return 0


def cli_select(map_path, changed_path):
    changed, why = parse_changed(open(changed_path).read())
    try:
        reads = json.load(open(map_path))
    except (OSError, ValueError) as e:
        changed, why = None, f"the map not read ({e})"
    if changed is not None:
        root = os.path.dirname(os.path.abspath(map_path))
        harnesses = sorted(d for d in os.listdir(root) if os.path.isfile(os.path.join(root, d, "run.sh")))
        chosen, why = select(reads, changed, harnesses)
        if chosen is not None:
            print("\n".join(chosen))
            return 0
    print("ALL " + why)
    return 0


def cli_stale(map_path, harness, record_path):
    more = stale(json.load(open(map_path)), harness, json.load(open(record_path)))
    for m in more:
        print(f"READS: {harness} opened what the map does not hold for it: {m}")
    if more:
        print(f"READS: renew the map in this change - UNIT_RECORD={UNIT}/reads.json bash {UNIT}/run.sh (in the build's image)")
    return 1 if more else 0


def main(argv):
    commands = {("run", 4): run, ("select", 4): cli_select, ("stale", 5): cli_stale, ("join", 4): join}
    fn = commands.get((argv[1] if len(argv) > 1 else "", len(argv)))
    if fn is None:
        print(__doc__.split("\n\n")[2], file=sys.stderr)
        return 2
    return fn(*argv[2:])


if __name__ == "__main__":
    sys.exit(main(sys.argv))
