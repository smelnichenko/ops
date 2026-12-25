#!/usr/bin/env python3
"""Tests for one-branch-push.py, against real throwaway git repositories (a bare "remote" whose URL is rewritten to
git.pmon.dev/schnappy/ops by insteadOf, so the hook reads a schnappy remote and git still reaches the local one).

Run: python3 one-branch-push-test.py
"""
import importlib.util
import os
import pathlib
import subprocess
import sys
import tempfile

spec = importlib.util.spec_from_file_location("obp", pathlib.Path(__file__).with_name("one-branch-push.py"))
hook = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hook)
fails = 0


def check(name, got, want):
    global fails
    ok = (want is None and got is None) or (want is not None and got is not None and want in got)
    print(("PASS " if ok else "FAIL ") + name + ("" if ok else f"\n    got:  {got!r}\n    want: {want!r}"))
    fails += not ok


def git(repo, *args):
    subprocess.run(["git", "-C", repo, *args], check=True, capture_output=True, text=True)


with tempfile.TemporaryDirectory() as tmp:
    bare, work, other = (os.path.join(tmp, n) for n in ("ops.git", "ops", "elsewhere"))
    subprocess.run(["git", "init", "-q", "--bare", "-b", "main", bare], check=True)
    for d, url in ((work, "https://git.pmon.dev/schnappy/ops.git"), (other, "https://github.com/someone/thing.git")):
        subprocess.run(["git", "init", "-q", "-b", "main", d], check=True)
        git(d, "config", "user.email", "t@t"); git(d, "config", "user.name", "t")
        git(d, "config", f"url.{bare}.insteadOf", url)
        git(d, "remote", "add", "origin", url)
        pathlib.Path(d, "f").write_text("x\n"); git(d, "add", "-A"); git(d, "commit", "-qm", "base")
    git(work, "push", "-q", "origin", "main")
    queued = []
    hook.queue = lambda repo: queued
    v = lambda command, cwd=tmp: hook.verdict(command, cwd)

    check("a branch of a fix's own: refused, the one branch named", v(f"git -C {work} push -q -u origin fix/one-thing"), "no branch a round pushes")
    check("  the same through cd and a variable set in the command", v(f"S={tmp}; cd $S/ops && git push origin change/x"), "no branch a round pushes")
    check("  the current branch when none is named", (git(work, "checkout", "-q", "-b", "feat/y"), v(f"cd {work} && git push"))[1], "'feat/y' is no branch")
    check("  a refspec's destination judged, not its source", v(f"git -C {work} push origin batch/a:hotfix"), "'hotfix' is no branch")
    check("the round's one branch: let through", v(f"git -C {work} push -u origin batch/ops-1"), None)
    check("main and Renovate's unit: let through", v(f"git -C {work} push origin main renovate/wave-patches"), None)
    git(work, "checkout", "-q", "-b", "batch/ops-1"); git(work, "push", "-q", "origin", "batch/ops-1")
    check("the same batch branch again (a second round's commits): let through", v(f"git -C {work} push origin batch/ops-1"), None)
    check("a second batch branch while one is on the remote: refused, the one there named", v(f"git -C {work} push origin batch/ops-2"), "already has a batch branch (batch/ops-1)")
    queued[:] = ["1537 running change/x"]
    check("a build of the repository running or queued: refused, named", v(f"git -C {work} push origin batch/ops-1"), "1537 running change/x")
    queued[:] = []
    hook.queue = lambda repo: None
    check("Woodpecker's queue not read (the cluster down): not refused for it", v(f"git -C {work} push origin batch/ops-1"), None)
    hook.queue = lambda repo: queued
    check("a deletion, tags: let through", (v(f"git -C {work} push origin --delete fix/one-thing"), v(f"git -C {work} push origin :old"), v(f"git -C {work} push --tags"))[0], None)
    check("  (the colon form)", v(f"git -C {work} push origin :old"), None)
    check("another host's repository: none of this hook's", v(f"git -C {other} push origin feature/anything"), None)
    check("a directory this cannot read (an unset variable): refused - a push is never let past unread", v("cd $NOWHERE/ops && git push origin batch/x"), "cannot read")
    check("  a directory that is none", v(f"git -C {tmp}/none push origin batch/x"), "cannot read")
    check("no push in the command: nothing judged", v(f"git -C {work} status && echo push"), None)
    check("a push after other statements, on its own line", v(f"cd {work}\ngit add -A\ngit commit -qm x\ngit push origin wip"), "'wip' is no branch")

print("one-branch-push: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
