"""one-branch-push.py - PreToolUse (Bash): Claude's `git push` to a schnappy repository goes through only as the round's
ONE branch, and only when no build of that repository is running or queued.

The owner, 2026-12-25, after 28 ops builds on 14 branches in a day (477 build-minutes; the rule "one push per repo per
round" had been a note since 2026-11-21 and was broken anyway): one branch a batch, one build. A note did not hold; this
does - the harness runs it, there is no marker that lets a push past it. The owner's own pushes (the `!` prefix, a
terminal) do not come through here.

Refused, each with its reason:
  - a branch that is not main, renovate/<unit> (Renovate's own) or batch/<name> (the round's one branch of ours);
  - batch/<name> while the repository's remote holds ANOTHER batch/ branch (one batch at a time: merge it first);
  - any push while a build of that repository is running or queued in Woodpecker (two at once each take twice as long,
    and a new head kills the one running);
  - a push whose repository or branch cannot be read from the command (write it plainly:
    git -C <absolute directory> push <remote> <branch>).
  - a push to schnappy/ops of a tree with no local pass remembered for exactly it (~/.claude/bin/ops-precheck: the
    build's lint and its whole unit suite in the build's image) - one branch is one BUILD only when the tree pushed
    was seen green first (2026-12-25: two rounds built twice, on a line the lint refuses and a header a harness
    refuses); a tree equal to main's needs none;
Let through: a deletion (--delete, :branch), tags, a remote that is not git.pmon.dev/schnappy/*, and any push when
Woodpecker's queue cannot be read (the cluster down: said, not refused).

Two more of the same day's lapses, held here too:
  - TEST BEFORE PRODUCTION. The merge of a production unit (a pull request from renovate/<unit>) is refused while its
    test twin renovate/test-<unit> is open in infra or platform, or waits unticked on Renovate's dashboard there
    (the preset: "merged before its production twin" - ScyllaDB 2026.3 went production first, 2026-12-25). Seen in a
    command as the forge's merge call (repos/schnappy/<repo>/pulls/<n>/merge), a merge helper (<repo>-merge.sh <n>,
    merge-pr.sh <repo> <n>) or the store unit's UNIT_PRS. A merge whose pull request cannot be read is refused.
  - NO WAIT ON THE CLOCK. `sleep` of two minutes or more is refused: what is waited for is a condition (a build, a
    proof, a pod) - ~/.claude/bin/wait-until "<what>" <seconds at most> <the condition's command>.
"""
import json
import os
import re
import base64
import shlex
import subprocess
import sys
import urllib.request

REMOTE = re.compile(r"git\.pmon\.dev[:/]+schnappy/([A-Za-z0-9._-]+?)(?:\.git)?/?$")
ALLOWED = re.compile(r"^(main|renovate/.+|batch/.+)$")
ASSIGN = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)=([^\s;&|`$()]*)$")
MERGES = (re.compile(r"repos/schnappy/([A-Za-z0-9._-]+)/pulls/(\d+)/merge\b"),
          re.compile(r"\b(ops|infra|platform|site|masi)-merge\.sh\s+(\d+)\b"),
          re.compile(r"\bmerge-pr\.sh\s+([A-Za-z0-9._-]+)\s+(\d+)\b"),
          re.compile(r"\b(infra|platform|ops)#(\d+)\b"))
SLEEP = re.compile(r"(?:^|[\s;&|(])sleep\s+(\d+(?:\.\d+)?)([smhd]?)(?=$|[\s;&|)])")
TWINS = ("infra", "platform")
CHECKED = os.path.expanduser(os.environ.get("ONE_BRANCH_CHECK_STATE", "~/.claude/state/ops-precheck"))
QUEUE = ("select p.number || ' ' || p.status || ' ' || p.branch from pipelines p join repos r on r.id = p.repo_id "
         "where r.full_name = 'schnappy/%s' and p.status in ('running', 'pending') order by p.number")


def deny(reason):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
                                             "permissionDecisionReason": reason}}))
    sys.exit(0)


def git(directory, *args, timeout=15):
    r = subprocess.run(["git", "-C", directory, *args], capture_output=True, text=True, timeout=timeout,
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})
    return r.returncode, r.stdout.strip()


def statements(command):
    """the command's simple statements in order, each a list of words with $NAME of an earlier plain NAME=value put in"""
    env = {}
    for raw in re.split(r"&&|\|\||[;\n|]", command):
        try:
            words = shlex.split(raw, comments=True)
        except ValueError:
            words = raw.split()
        words = [re.sub(r"\$\{?([A-Za-z_][A-Za-z0-9_]*)\}?", lambda m: env.get(m.group(1), m.group(0)), w) for w in words]
        while words and ASSIGN.match(words[0]):
            name, value = ASSIGN.match(words[0]).groups()
            env[name] = value
            words = words[1:]
        if words:
            yield words


def pushes(command, cwd):
    """each `git push` of the command: (directory or None when it cannot be read, the words after push)"""
    here = cwd
    for words in statements(command):
        if words[0] == "cd" and len(words) > 1:
            here = os.path.normpath(os.path.join(here or "/", os.path.expanduser(words[1]))) if "$" not in words[1] else None
            continue
        if "git" not in words:
            continue
        words = words[words.index("git") + 1:]
        directory = here
        while words and words[0] in ("-C", "-c"):
            if words[0] == "-C" and len(words) > 1:
                directory = None if "$" in words[1] or directory is None and not os.path.isabs(words[1]) \
                    else os.path.normpath(os.path.join(directory or "/", os.path.expanduser(words[1])))
            words = words[2:]
        if words and words[0] == "push":
            yield directory, words[1:]


def branches(directory, args):
    """the remote and the branches a push names; None for the branches: not readable"""
    if any(a in ("--delete", "-d", "--tags", "--mirror", "--all") for a in args):
        return None, [] if "--delete" in args or "-d" in args or "--tags" in args else None
    plain, skip = [], False
    for a in args:
        if skip:
            skip = False
        elif a in ("-o", "--push-option", "--repo", "--receive-pack", "--exec"):
            skip = True
        elif not a.startswith("-"):
            plain.append(a)
    remote, refs = (plain[0] if plain else "origin"), plain[1:]
    if not refs:
        refs = ["HEAD"]
    out = []
    for ref in refs:
        ref = ref.lstrip("+")
        src, _, dst = ref.partition(":")
        if ":" in ref and not src:
            continue  # a deletion
        name = dst or src
        if name == "HEAD" or name == "@":
            rc, name = git(directory, "symbolic-ref", "--short", "HEAD")
            if rc != 0 or not name:
                return remote, None
        if name.startswith("refs/tags/"):
            continue
        if "$" in name or "*" in name:
            return remote, None
        out.append(name.removeprefix("refs/heads/"))
    return remote, out


def unchecked(directory, remote, name):
    """why this push of ops waits for its precheck, or None: the tree pushed (the branch's own ref, else what is
    checked out) differs from main's and no pass is remembered for it"""
    rc, tree = git(directory, "rev-parse", "-q", "--verify", f"refs/heads/{name}^{{tree}}")
    if rc != 0:
        rc, tree = git(directory, "rev-parse", "-q", "--verify", "HEAD^{tree}")
    if rc != 0 or not tree:
        return "schnappy/ops: the tree this push carries could not be read - nothing pushed"
    rc, base = git(directory, "rev-parse", "-q", "--verify", f"refs/remotes/{remote}/main^{{tree}}")
    if rc == 0 and base == tree or os.path.exists(os.path.join(CHECKED, tree)):
        return None
    return (f"schnappy/ops: the tree this push carries has not been seen green here. Run ~/.claude/bin/ops-precheck "
            f"{directory} (the build's lint and its whole unit suite in the build's image), then push")


def queue(repo):
    """the repository's builds running or queued, a line each; None: not read"""
    try:
        r = subprocess.run(["kubectl", "--request-timeout=8s", "-n", "woodpecker", "exec", "-i", "woodpecker-postgres-1", "-c",
                            "postgres", "--", "psql", "-At", "-d", "woodpecker", "-c", QUEUE % repo],
                           capture_output=True, text=True, timeout=15)
    except (OSError, subprocess.SubprocessError):
        return None
    return r.stdout.split("\n")[:-1] if r.returncode == 0 else None


def api(path):
    """the forge's answer to a GET, as the git user (its stored credential; nothing printed)"""
    cred = subprocess.run(["git", "credential", "fill"], input="protocol=https\nhost=git.pmon.dev\n\n", capture_output=True,
                          text=True, timeout=10, env={**os.environ, "GIT_TERMINAL_PROMPT": "0"}).stdout
    got = dict(line.split("=", 1) for line in cred.splitlines() if "=" in line)
    req = urllib.request.Request("https://git.pmon.dev/api/v1/" + path)
    # to the forge alone: a header a redirect would carry on to another host is never sent
    req.add_unredirected_header("Authorization", "Basic " + base64.b64encode(f"{got['username']}:{got['password']}".encode()).decode())
    with urllib.request.urlopen(req, timeout=15) as r:
        return json.load(r)


def merges(command):
    """the pull requests a command merges: {(repo, number)} - the store unit's only where it names its UNIT_PRS"""
    out = set()
    for i, pattern in enumerate(MERGES):
        if i == 3 and "UNIT_PRS=" not in command and "unit_prs=" not in command:
            continue
        out |= {(m.group(1), int(m.group(2))) for m in pattern.finditer(command)}
    return sorted(out)


def test_first(repo, number):
    """why this pull request's merge waits for a test twin, or None"""
    head = api(f"repos/schnappy/{repo}/pulls/{number}")["head"]["ref"]
    m = re.match(r"^renovate/(?!test-)(.+)$", head)
    if not m:
        return None
    twin = "renovate/test-" + m.group(1)
    for other in TWINS:
        for pr in api(f"repos/schnappy/{other}/pulls?state=open&limit=50"):
            if pr["head"]["ref"] == twin:
                return (f"schnappy/{repo}#{number} ({head}) is a production unit and its test twin is still open: "
                        f"schnappy/{other}#{pr['number']} ({twin}). Test first: merge and verify that one")
        for issue in api(f"repos/schnappy/{other}/issues?state=open&type=issues&q=Dependency%20Dashboard&limit=10"):
            if f"- [ ] <!-- approve-branch={twin} -->" in (issue.get("body") or ""):
                return (f"schnappy/{repo}#{number} ({head}) is a production unit and its test twin {twin} waits "
                        f"unapproved on schnappy/{other}'s dashboard (#{issue['number']}). Test first: tick it, run "
                        f"Renovate, merge and verify it")
    return None


def waits(command):
    """a sleep of two minutes or more in the command: its seconds, or None"""
    for m in SLEEP.finditer(command):
        seconds = float(m.group(1)) * {"": 1, "s": 1, "m": 60, "h": 3600, "d": 86400}[m.group(2)]
        if seconds >= 120:
            return int(seconds)
    return None


def verdict(command, cwd):
    """why the command's push is refused, or None"""
    for directory, args in pushes(command, cwd):
        plain = "write it plainly: git -C <absolute directory> push <remote> <branch>"
        if not directory or not os.path.isdir(directory):
            return f"a git push whose directory this cannot read ({directory or 'a variable'}) - {plain}"
        remote, names = branches(directory, args)
        if names == []:
            continue
        # the URL as configured (get-url gives it after any insteadOf rewrite)
        rc, url = git(directory, "config", "--get", f"remote.{remote or 'origin'}.url")
        if rc != 0:
            rc, url = (0, remote) if remote and "://" in remote or remote and "@" in remote else (rc, "")
        m = REMOTE.search(url or "")
        if not m:
            if "pmon.dev" in (url or "") or not url:
                return f"a git push whose remote this cannot read ({remote}) - {plain}"
            continue
        repo = m.group(1)
        if names is None:
            return f"a git push to schnappy/{repo} whose branch this cannot read - {plain}"
        for name in names:
            if not ALLOWED.match(name):
                return (f"schnappy/{repo}: '{name}' is no branch a round pushes. One branch a round, one build (the owner, "
                        f"2026-12-25): commit onto batch/<name> locally and push that once, when the round is complete")
            if name.startswith("batch/"):
                rc, heads = git(directory, "ls-remote", "--heads", remote or "origin", "refs/heads/batch/*", timeout=20)
                if rc != 0:
                    return f"schnappy/{repo}: its batch branches not read from the remote - nothing pushed"
                others = sorted({h.split("refs/heads/", 1)[1] for h in heads.splitlines() if "refs/heads/" in h} - {name})
                if others:
                    return (f"schnappy/{repo} already has a batch branch ({', '.join(others)}): one batch at a time - put "
                            f"the commits on it, or merge it first")
        if repo == "ops":
            for name in names:
                why = unchecked(directory, remote or "origin", name)
                if why:
                    return why
        builds = queue(repo)
        if builds:
            return (f"schnappy/{repo} has a build running or queued ({'; '.join(builds)}): a push now halves both or kills "
                    f"it. Push when it has ended")
    return None


def main():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        sys.exit(0)
    command = (data.get("tool_input") or {}).get("command") or ""
    if data.get("tool_name") != "Bash":
        sys.exit(0)
    why = None
    seconds = waits(command)
    if seconds:
        why = (f"a sleep of {seconds} s is a wait on the clock. Wait for the condition instead: "
               f'~/.claude/bin/wait-until "<what>" <seconds at most> <the command that is true when it is so>')
    try:
        for repo, number in ([] if why else merges(command)):
            why = test_first(repo, number)
            if why:
                break
    except Exception as e:  # a merge never passes unread
        why = f"the pull request this command merges could not be read ({type(e).__name__}: {e}) - nothing merged"
    if not why and re.search(r"\bgit\b[^\n]*\bpush\b", command):
        try:
            why = verdict(command, data.get("cwd") or os.getcwd())
        except Exception as e:  # a push never passes on this hook's own failure
            why = f"one-branch-push.py failed on a git push ({type(e).__name__}: {e}) - nothing pushed"
    if why:
        deny("REFUSED by one-branch-push: " + why)
    sys.exit(0)


if __name__ == "__main__":
    main()
