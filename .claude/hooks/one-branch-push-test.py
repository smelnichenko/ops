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

# the build's lint first: a push of ops that changes deploy/ansible needs a pass remembered for exactly that tree
with tempfile.TemporaryDirectory() as tmp:
    bare, work, linted = os.path.join(tmp, "ops.git"), os.path.join(tmp, "ops"), os.path.join(tmp, "linted")
    subprocess.run(["git", "init", "-q", "--bare", "-b", "main", bare], check=True)
    subprocess.run(["git", "init", "-q", "-b", "main", work], check=True)
    git(work, "config", "user.email", "t@t"); git(work, "config", "user.name", "t")
    git(work, "config", f"url.{bare}.insteadOf", "https://git.pmon.dev/schnappy/ops.git")
    git(work, "remote", "add", "origin", "https://git.pmon.dev/schnappy/ops.git")
    os.makedirs(os.path.join(work, "deploy/ansible/playbooks")); os.makedirs(linted)
    pathlib.Path(work, "deploy/ansible/playbooks/a.yml").write_text("- hosts: all\n"); pathlib.Path(work, "README").write_text("x\n")
    git(work, "add", "-A"); git(work, "commit", "-qm", "base"); git(work, "push", "-q", "-u", "origin", "main")
    hook.queue, hook.LINTED = (lambda repo: []), linted
    v = lambda command: hook.verdict(command, tmp)
    git(work, "checkout", "-q", "-b", "batch/r1"); pathlib.Path(work, "README").write_text("y\n"); git(work, "commit", "-qam", "docs")
    check("ops, a push that leaves deploy/ansible as main has it: no lint asked", v(f"git -C {work} push origin batch/r1"), None)
    pathlib.Path(work, "deploy/ansible/playbooks/a.yml").write_text("- hosts: all\n  gather_facts: false\n"); git(work, "commit", "-qam", "play")
    check("  deploy/ansible changed, no pass remembered: refused, the command named", v(f"git -C {work} push origin batch/r1"), "~/.claude/bin/ops-lint")
    tree = subprocess.run(["git", "-C", work, "rev-parse", "HEAD:deploy/ansible"], capture_output=True, text=True, check=True).stdout.strip()
    pathlib.Path(linted, tree).write_text("")
    check("  a pass remembered for exactly that tree: let through", v(f"git -C {work} push origin batch/r1"), None)
    pathlib.Path(work, "deploy/ansible/playbooks/a.yml").write_text("- hosts: none\n"); git(work, "commit", "-qam", "play 2")
    check("  the tree changed again since the pass: refused again", v(f"git -C {work} push origin batch/r1"), "has not passed here")

# test before production: a production unit's merge refused while its test twin is open or unapproved
OPEN = {"infra": [], "platform": []}
DASH = {"infra": "", "platform": ""}
HEADS = {("infra", 137): "renovate/wave-patches", ("infra", 138): "renovate/test-wave-patches", ("ops", 53): "renovate/kubernetes-1.37",
         ("ops", 221): "change/x", ("infra", 90): "renovate/scylladb-2026.4", ("platform", 91): "renovate/scylladb-2026.4"}


def fake_api(path):
    m = hook.re.match(r"repos/schnappy/([^/]+)/pulls/(\d+)$", path)
    if m:
        return {"head": {"ref": HEADS[(m.group(1), int(m.group(2)))]}}
    m = hook.re.match(r"repos/schnappy/([^/]+)/pulls\?", path)
    if m:
        return [{"number": n, "head": {"ref": ref}} for n, ref in OPEN[m.group(1)]]
    m = hook.re.match(r"repos/schnappy/([^/]+)/issues\?", path)
    return [{"number": 56, "body": DASH[m.group(1)]}]


hook.api = fake_api
judge = lambda command: next((w for w in (hook.test_first(r, n) for r, n in hook.merges(command)) if w), None)
check("a production unit with no test twin anywhere: merged", judge("bash $S/merge-pr.sh infra 137"), None)
OPEN["platform"] = [(153, "renovate/test-wave-patches")]
check("its test twin open in another repository: refused, the twin named", judge("bash $S/infra-merge.sh 137"), "platform#153 (renovate/test-wave-patches)")
check("  the forge's merge call itself", judge("bash $S/api.sh POST repos/schnappy/infra/pulls/137/merge $S/m.json"), "Test first")
check("  the test twin itself: merged", judge("bash $S/merge-pr.sh infra 138"), None)
check("  another unit (no twin of its own), a change of ours: merged", (judge("bash $S/ops-merge.sh 53"), judge("bash $S/ops-merge.sh 221"))[0], None)
OPEN["platform"] = []
DASH["infra"] = "- [ ] <!-- approve-branch=renovate/test-wave-patches -->chore(deps): update wave patches"
check("its test twin unapproved on a dashboard: refused, the dashboard named", judge("bash $S/merge-pr.sh infra 137"), "unapproved on schnappy/infra's dashboard (#56)")
DASH["infra"] = "- [x] <!-- approve-branch=renovate/test-wave-patches -->chore(deps): update wave patches"
check("  ticked and merged since: merged", judge("bash $S/merge-pr.sh infra 137"), None)
OPEN["infra"] = [(91, "renovate/test-scylladb-2026.4")]
check("the store unit's pull requests judged the same (UNIT_PRS)",
      judge("task --yes deploy:store-unit UNIT=scylladb-2026.4 FREEZE_PR=infra#140 UNFREEZE_PR=infra#141 UNIT_PRS=infra#90,platform#91"), "infra#91 (renovate/test-scylladb-2026.4)")
check("  a pull request named in prose, no merge: nothing judged", (None if hook.merges("echo see infra#90") == [] else "judged"), None)
# no wait on the clock
check("a long sleep: refused", str(hook.waits("cd x && sleep 600; date")), "600")
check("  in minutes", str(hook.waits("sleep 5m")), "300")
check("  a short one, a wait-until, the word in a name: let through", (hook.waits("sleep 20; ls"), hook.waits("wait-until x 7000 true"), hook.waits("bash no-sleep.sh 900"))[0], None)
check("  (wait-until)", hook.waits("~/.claude/bin/wait-until 'built' 7000 'grep -q x f'"), None)

print("one-branch-push: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
