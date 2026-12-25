#!/usr/bin/env python3
"""Which unit harnesses a change touches - from the files each harness really opens, not from what its text mentions.

The suite is 187 harnesses and 145 CPU-minutes; every ops push ran all of it, 16 minutes alone and 30 beside another
build, whatever the push changed (the owner, 2026-12-25: it should be one minute). A harness depends on the repo files
it opens and on the directories it lists; a change that touches none of them cannot change its verdict.

  reads.py run <harness run.sh> <out.json>
      The harness run in a private copy of the working tree (tracked files and new ones not ignored; .git and ignored
      trees linked in), every open of a file or a directory in the copy recorded by inotify. Writes
      {"files": [...], "dirs": [...]} - repo paths, the harness's own directory left out - or {"all": "<why>"} when
      the record cannot be trusted (the kernel dropped events). Exits as the harness did.
  reads.py select <reads.json> <changed>
      <changed>: lines "<status>\\t<path>" as `git diff --name-status` prints them (a rename: both paths). Prints the
      harnesses to run, one a line - or ALL and why. A harness runs when the map does not know it, when the map could
      not record it, when a changed path is its own, is a file it opens, or is added to / removed from a directory it
      lists (any directory above the path: a listing is usually a walk).
  reads.py stale <reads.json> <harness> <out.json>
      Exit 1, the paths named, when the run opened something the map does not hold for the harness: the map is renewed
      (tests/ansible/unit/run.sh --record) in the same change. Opening less is no fault.

Where a path's open is NOT seen: a file only stat'ed (its existence or mode judged, never read), and anything outside
the working tree (the image's tools). A harness that judges existence alone lists the directory or names the file in
its own text - its own directory's changes always run it.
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
# a change to the runner or to this file runs everything: they decide what runs
RUNNER = {UNIT + "/run.sh", UNIT + "/reads.py"}
IN_OPEN, IN_ISDIR, IN_Q_OVERFLOW = 0x20, 0x40000000, 0x4000
IN_NONBLOCK, IN_CLOEXEC = 0o4000, 0o2000000


def tree_files(root):
    """the working tree's files as a checkout has them: tracked, and new ones not ignored"""
    out = subprocess.run(["git", "-c", "safe.directory=*", "-C", root, "ls-files", "-z", "--cached", "--others",
                          "--exclude-standard"], capture_output=True, check=True).stdout
    return [f for f in out.decode().split("\0") if f]


def ignored(root):
    """the ignored trees and files at their top (a virtualenv, installed collections): linked into the copy, not copied"""
    out = subprocess.run(["git", "-c", "safe.directory=*", "-C", root, "ls-files", "-z", "--others", "--ignored",
                          "--exclude-standard", "--directory"], capture_output=True, check=True).stdout
    return [f.rstrip("/") for f in out.decode().split("\0") if f]


def copy_tree(root, dest):
    for f in tree_files(root):
        src, dst = os.path.join(root, f), os.path.join(dest, f)
        if not os.path.lexists(src):
            continue  # tracked, deleted in the working tree
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if os.path.islink(src):
            os.symlink(os.readlink(src), dst)
        else:
            shutil.copy2(src, dst)
    for f in [".git"] + ignored(root):
        src, dst = os.path.join(root, f), os.path.join(dest, f)
        if os.path.lexists(src) and not os.path.lexists(dst) and os.path.isdir(os.path.dirname(dst)):
            os.symlink(src, dst)


class Watch:
    """every open under a directory tree (its links not followed), by inotify"""

    def __init__(self, top):
        self.libc = ctypes.CDLL("libc.so.6", use_errno=True)
        self.fd = self.libc.inotify_init1(IN_NONBLOCK | IN_CLOEXEC)
        if self.fd < 0:
            raise OSError(ctypes.get_errno(), "inotify_init1")
        self.top, self.wd, self.seen, self.lost, self.stop = top, {}, set(), False, threading.Event()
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

    def drain(self):
        while True:
            try:
                buf = os.read(self.fd, 1 << 16)
            except BlockingIOError:
                return
            at = 0
            while at < len(buf):
                wd, mask, _, length = ctypes.c_int.from_buffer_copy(buf, at).value, *[
                    ctypes.c_uint32.from_buffer_copy(buf, at + o).value for o in (4, 8, 12)]
                name = buf[at + 16:at + 16 + length].split(b"\0", 1)[0].decode(errors="surrogateescape")
                at += 16 + length
                if mask & IN_Q_OVERFLOW:
                    self.lost = True
                    continue
                d = self.wd.get(wd)
                if d is None:
                    continue
                path = os.path.normpath(os.path.join(d, name)) if name else d
                self.seen.add((path, bool(mask & IN_ISDIR)))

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

        def plain():  # as the runner starts a harness: no signal blocked, every one a harness's cases send at its default
            signal.pthread_sigmask(signal.SIG_SETMASK, [])
            for s in (signal.SIGPIPE, signal.SIGXFSZ, signal.SIGINT, signal.SIGHUP, signal.SIGQUIT, signal.SIGTERM):
                signal.signal(s, signal.SIG_DFL)
        rc = subprocess.run(["bash", os.path.join(dest, rel)], stdin=subprocess.DEVNULL, preexec_fn=plain).returncode
        seen, lost = watch.end()
    if lost:
        record = {"all": "inotify dropped events during the run"}
    else:
        mine = lambda p: p == own or p.startswith(own + "/") or p == ".git" or p.startswith(".git/")
        record = {"files": sorted(p for p, d in seen if not d and not mine(p)),
                  "dirs": sorted(p for p, d in seen if d and not mine(p))}
    with open(out, "w") as f:
        json.dump(record, f)
    return rc


def parse_changed(text):
    """[(added or removed, path)] from `git diff --name-status` lines"""
    out = []
    for line in text.splitlines():
        parts = line.split("\t")
        if len(parts) < 2 or not parts[0]:
            continue
        listing = parts[0][0] in "ADRC"
        out += [(listing, p) for p in parts[1:]]
    return out


def above(path):
    d = os.path.dirname(path)
    while True:
        yield d or "."
        if not d:
            return
        d = os.path.dirname(d)


def select(reads, changed, harnesses):
    """(None, why) for everything, or ([harness], None)"""
    for _, path in changed:
        if path in RUNNER:
            return None, f"{path} changed - it decides what runs"
    out = []
    for h in harnesses:
        own, rec = f"{UNIT}/{h}", reads.get(h)
        if not isinstance(rec, dict) or "all" in rec:
            out.append(h)
            continue
        files, dirs = set(rec.get("files", ())), set(rec.get("dirs", ()))
        if any(p == own or p.startswith(own + "/") or p in files or (listing and any(d in dirs for d in above(p)))
               for listing, p in changed):
            out.append(h)
    return out, None


def stale(reads, harness, record):
    rec = reads.get(harness)
    if not isinstance(rec, dict):
        return [f"{harness} is not in the map"]
    if "all" in rec or "all" in record:
        return []
    return ([f"file {p}" for p in record["files"] if p not in set(rec.get("files", ()))]
            + [f"directory {p}" for p in record["dirs"] if p not in set(rec.get("dirs", ()))])


def main(argv):
    if len(argv) == 4 and argv[1] == "run":
        return run(argv[2], argv[3])
    if len(argv) == 4 and argv[1] == "select":
        try:
            reads = json.load(open(argv[2]))
        except (OSError, ValueError) as e:
            print(f"ALL the map not read ({e})")
            return 0
        root = os.path.dirname(os.path.abspath(argv[2]))
        harnesses = sorted(d for d in os.listdir(root) if os.path.isfile(os.path.join(root, d, "run.sh")))
        chosen, why = select(reads, parse_changed(open(argv[3]).read()), harnesses)
        print("ALL " + why if chosen is None else "\n".join(chosen))
        return 0
    if len(argv) == 5 and argv[1] == "stale":
        more = stale(json.load(open(argv[2])), argv[3], json.load(open(argv[4])))
        for m in more:
            print(f"READS: {argv[3]} opened what the map does not hold for it: {m}")
        return 1 if more else 0
    print(__doc__.split("\n\n")[1], file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
