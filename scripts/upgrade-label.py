#!/usr/bin/env python3
"""upgrade-label.py - the upgrade cycle's hands on a Renovate unit's pull requests (renovate/<unit> in infra, platform
and ops), as the renovate-bot:

  UNIT LABEL          the label on each of the unit's pull requests (made in the repo where missing)
  UNIT --heads        each pull request's head and its base branch's commit, "<repo> <number> <head> <base>" a line -
                      what the runner proves
  UNIT --green [SECONDS]
                      each head's CI status, "<repo>#<number> <state>" a line; exit 0 every one success, 4 one red
                      (failure, error: the unit breaks its own checks), 5 one with no CI status at all at the wait's
                      end (no pipeline started for it), 1 else - a running one waited for up to SECONDS (default 0) (a
                      red or running CI is hours of proof for a merge that is refused)
  UNIT --update       each pull request whose base moved past it: main merged into its branch (Forgejo's update, as the
                      bot) - a unit Renovate no longer rebases (stop-updating) brought onto main for its proof
  UNIT --merge --expect FILE
                      each merged - infra, platform, then ops - only when every one's head is green (its CI's status
                      success), mergeable and still the commit FILE (--heads' lines) says was proven, its base branch
                      not moved since (a merge onto a newer main is a tree nobody proved) but by CD's app promotions
                      alone (scripts/cd-promotions.json: its author, its files, none the unit touches - infra's main
                      moves many times a day by those) - the same pull requests - each merged at that commit (Forgejo
                      refuses a head that moved): one not, and none is merged. A merge whose answer is lost is read
                      again until it shows (a refusal Forgejo answered: once); not known, or one failing after another
                      went in: PARTIAL, exit 3 - what went in said (half a unit may apply)
  UNIT --riders       the pull requests riding with the unit, "<repo> <number> <head>" a line: open, labelled
                      rides-next-unit, onto main, from a branch of the repository itself, the operator's, their head's CI
                      green, in a repository where the unit has a part - the operator's changes that need a copy run,
                      proven with this unit (scripts/upgrade-riders.sh folds them in); each left for a later unit said
                      on stderr, with why
  UNIT --close-riders FILE
                      after the unit's merge, each rider in FILE (--riders' lines) whose head is in main now commented,
                      closed and its branch deleted; one whose head is not (pushed to since): left open, said, exit 1
  --pause TEXT        the cycle paused: ops' dashboard issue labelled upgrades-paused (the pick's kill switch; the
                      issue made, under Renovate's own title, where none is open), TEXT its comment - a one-way
                      failure's durable mark (the runner's own record is a local file)
Only the bot's own pull requests, from a branch of the repository itself, are a unit's: another account's, or one from a
fork, named renovate/<unit> all the same, is never labelled, commented on or merged.

Env: UPGRADE_FORGEJO_URL (default https://git.pmon.dev/api/v1), UPGRADE_FORGEJO_TOKEN (the bot's PAT),
     UPGRADE_MERGE_READS (12) and UPGRADE_MERGE_WAIT (10 s): a lost merge answer read again that often, that far apart.
Exit 0 done, 1 refused or Forgejo's answer not read (nothing merged), 3 a merge partly done or not known, 4 red CI.
"""
import http.client
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = os.environ.get("UPGRADE_FORGEJO_URL", "https://git.pmon.dev/api/v1").rstrip("/")
TOKEN = os.environ.get("UPGRADE_FORGEJO_TOKEN", "")
REPOS = ("schnappy/infra", "schnappy/platform", "schnappy/ops")
BOT = "renovate-bot"
# the operator's pull request that needs a copy run rides the next unit's proof instead of one of its own (2026-11-29)
RIDER_LABEL = "rides-next-unit"
# whose pull requests may ride: the operator's account alone - a label any collaborator can add must not carry their code
# to production with only the agent's review in the way (the riders review, 2026-11-29)
RIDER_AUTHORS = ("sm",)
DASHBOARD = "Upgrade cycle - Renovate's dashboard"
# renovate/upgrade-cycle.json's dependencyDashboardTitle: the issue made under it is the one Renovate keeps
DASHBOARD_TITLE = "Upgrade cycle - Renovate's dashboard (label upgrades-paused: the cycle stops)"
CD_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cd-promotions.json")


SHA = r"[0-9a-f]{40}"  # a whole commit
GREEN = "success"  # Forgejo's combined state, a ci/ context green


class Refused(Exception):
    """Forgejo's no - definite when Forgejo itself answered it (an HTTP status), else its answer was not had."""

    def __init__(self, msg, definite=False):
        super().__init__(msg)
        self.definite = definite


class Partial(Exception):
    """Some of a unit's pull requests merged, then one did not."""


# a read (GET) sent again after its answer was not had - a dropped connection, a timeout, a 5xx - these many seconds apart:
# one connection reset by Forgejo stopped a run's hour of waiting for CI (2026-11-28, run 4) with nothing proven. A
# write is never sent twice (a merge may have gone through: merge() reads the outcome instead)
READ_RETRY_DELAYS = [float(x) for x in os.environ.get("UPGRADE_API_RETRY_DELAYS", "5 15 45").split()]


def call(method, path, body=None):
    delays = READ_RETRY_DELAYS if method == "GET" else []
    for attempt, delay in enumerate(delays + [None]):
        try:
            return call_once(method, path, body)
        except Refused as e:
            if e.definite or delay is None:
                raise
            print(f"{method} {path}: no answer ({e}) - read again in {delay:g} s ({attempt + 1} of {len(delays)})", file=sys.stderr)
            time.sleep(delay)


def call_once(method, path, body=None):
    req = urllib.request.Request(f"{API}{path}", method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Content-Type": "application/json"})
    req.add_unredirected_header("Authorization", f"token {TOKEN}")  # not kept across a redirect
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            raw = r.read()
            return json.loads(raw) if raw.strip() else None
    except urllib.error.HTTPError as e:
        # a 4xx is Forgejo's own no; a 5xx is a gateway or Forgejo failing - the request may have gone through
        raise Refused(f"{method} {path}: {e.code} {e.read()[:200]!r}", definite=400 <= e.code < 500) from None
    except (OSError, ValueError, http.client.HTTPException) as e:  # URLError is an OSError; a cut body HTTPException
        raise Refused(f"{method} {path}: {e}") from None


def every(path):
    """Every page of a list endpoint (one page of 50 hid an older pull request: half a unit seen, half merged)."""
    out, page = [], 1
    sep = "&" if "?" in path else "?"
    while True:
        data = call("GET", f"{path}{sep}limit=50&page={page}") or []
        out += data
        if len(data) < 50:
            return out
        page += 1


def ours(repo, pr):
    """The bot's own pull request, from a branch of the repository itself."""
    head_repo = ((pr.get("head") or {}).get("repo") or {}).get("full_name")
    return (pr.get("user") or {}).get("login") == BOT and head_repo == repo


def prs(unit):
    found = []
    for repo in REPOS:
        for pr in every(f"/repos/{repo}/pulls?state=open"):
            if (pr.get("head") or {}).get("ref") == f"renovate/{unit}" and ours(repo, pr):
                found.append((repo, pr))
    if not found:
        raise Refused(f"no open pull request for renovate/{unit}")
    return found


def label(unit, name):
    for repo, pr in prs(unit):
        have = {lb["name"]: lb["id"] for lb in every(f"/repos/{repo}/labels")}
        if name not in have:
            have[name] = call("POST", f"/repos/{repo}/labels", {"name": name, "color": "#d93f0b"})["id"]
        call("POST", f"/repos/{repo}/issues/{pr['number']}/labels", {"labels": [have[name]]})
        print(f"LABELLED {repo}#{pr['number']} {name}")


def base_of(repo, pr):
    """The commit the pull request's base branch is at now."""
    ref = (pr.get("base") or {}).get("ref") or "main"
    return ((call("GET", f"/repos/{repo}/branches/{ref}") or {}).get("commit") or {}).get("id") or ""


def heads(unit):
    for repo, pr in prs(unit):
        print(f"{repo} {pr['number']} {pr['head']['sha']} {base_of(repo, pr)}")


def state(repo, sha):
    """A head's CI state - Forgejo's combined state, only when a CI reported (a "ci/" context: Woodpecker's
    ci/woodpecker/pr/ci); else None, no CI. Another status alone is no CI: Renovate's renovate/stability-days, success,
    made three platform units' heads "success" whose pipelines had errored loading their config - Forgejo slow under
    Renovate's burst of pull requests (2026-11-19, never run, read as green)."""
    st = call("GET", f"/repos/{repo}/commits/{sha}/status") or {}
    if not any(str(s.get("context") or "").startswith("ci/") for s in st.get("statuses") or []):
        return None
    return st.get("state")


def ci_now(repo, sha):
    """A commit's CI now: (Forgejo's combined state, its ci/ statuses' descriptions) - (None, "") when no CI reported."""
    st = call("GET", f"/repos/{repo}/commits/{sha}/status") or {}
    ci = [s for s in st.get("statuses") or [] if str(s.get("context") or "").startswith("ci/")]
    return (st.get("state"), " ".join(str(s.get("description") or "") for s in ci).strip()) if ci else (None, "")


def merge_commit(repo, number):
    """A merged pull request's own merge commit - None while it is not merged (or Forgejo names none)."""
    pr = call("GET", f"/repos/{repo}/pulls/{number}") or {}
    sha = str(pr.get("merge_commit_sha") or "")
    return sha if pr.get("merged") and re.fullmatch(SHA, sha) else None


def superseded_by(repo, sha, desc):
    """Main's head when this commit's pipeline was canceled for a later push to main - else None (red as it is)."""
    if "canceled" not in desc.lower():
        return None
    head = str(base_of(repo, {}))  # main's head (base_of: a pull request's base, main when it names none)
    return head if re.fullmatch(SHA, head) and head != sha else None


def ci_look(repo, sha):
    """One look at main's CI for a commit: (verdict, sha, line) - verdict 0 green and 1 red, the line to say; None not
    yet, the line what was read (None: no CI); a pipeline canceled for a later push gives main's head to look at next."""
    st, desc = ci_now(repo, sha)
    if st == GREEN:
        return 0, sha, f"GREEN {repo} {sha}"
    if st not in ("failure", "error"):
        return None, sha, st
    head = superseded_by(repo, sha, desc)
    if head is None:
        return 1, sha, f"RED {repo} {sha}: {st}" + (f" ({desc})" if desc else "")
    print(f"CANCELED {repo} {sha}: superseded by a later push - main's {head} followed", flush=True)
    return None, head, None


def main_ci(repo, ref, minutes):
    """Main's CI after a merge that restarted CI itself (upgrade-cycle.sh), waited for minutes at most: green 0; red 1; not
    finished, no CI at all, or never read, 3 - said. The commit given, or a merged pull request's own merge commit (#N, read
    from the pull request - main's head may be a CD commit since). Its pipeline canceled - superseded by a later push to main
    (Woodpecker cancels the older one) - main's head followed: that pipeline runs the merge too. A read that fails (a 502, a
    timeout) is waited through, never a red (the review of 2026-11-27: one blip paged a false red)."""
    end = time.monotonic() + minutes * 60
    sha = None if ref.startswith("#") else ref
    seen, failed = None, ""
    while True:
        try:
            sha = sha or merge_commit(repo, ref[1:])
            if sha is None:
                print(f"NOT MERGED {repo}{ref}: no merge commit")
                return 3
            verdict, sha, seen = ci_look(repo, sha)
            failed = ""
            if verdict is not None:
                print(seen)
                return verdict
        except Refused as e:
            failed = f" - the last read failed: {e}"
        if time.monotonic() >= end:
            print(f"NOT FINISHED {repo} {sha or ref}: {seen or 'no CI reported'}{failed}")
            return 3
        time.sleep(float(os.environ.get("UPGRADE_GREEN_POLL", "60")))


class Red(Exception):
    """A head's CI finished red: the unit breaks its own checks."""


class NoCI(Exception):
    """A head with no CI status at all at the wait's end: no pipeline was started for it (a webhook lost)."""


def waiting(states, said):
    """Still waiting: the heads' states said when they changed since the last said - the console's progress through an
    hour's wait (operator 2026-11-22: a silent hour reads as a hang), flushed (the runner's log is a file, never a
    terminal). What is said now returned."""
    if states != said:
        print(f"{time.strftime('%H:%M:%S')} waiting for CI: {', '.join(f'{n} {st}' for n, st in states)}", flush=True)
    return states


def green(unit, wait=0):
    """Every head's CI success - a running one waited for (up to wait seconds), a red one at once."""
    deadline = time.monotonic() + wait
    said = None
    while True:
        states = [(f"{repo}#{pr['number']}", state(repo, pr["head"]["sha"]) or "none") for repo, pr in prs(unit)]
        red = [n for n, st in states if st in ("failure", "error")]
        if red:
            print("\n".join(f"{n} {st}" for n, st in states))
            raise Red(f"red: {', '.join(red)}")
        if all(st == GREEN for _, st in states):
            print("\n".join(f"{n} {st}" for n, st in states))
            return
        if time.monotonic() >= deadline:
            print("\n".join(f"{n} {st}" for n, st in states))
            none = [n for n, st in states if st == "none"]
            if none:  # no CI ever reported on it: Forgejo's state "" (no statuses), or another status alone
                raise NoCI(f"no CI on: {', '.join(none)}")
            raise Refused(f"not green yet: {', '.join(n for n, st in states if st != 'success')}")
        said = waiting(states, said)
        time.sleep(float(os.environ.get("UPGRADE_GREEN_POLL", "60")))


def update(unit):
    """Each pull request whose base moved past it brought up to date - main merged into its branch, by Forgejo, as the
    bot (a unit Renovate no longer rebases: stop-updating, the agent's fix on it). What it changes stays (its diff)."""
    for repo, pr in prs(unit):
        ref = (pr.get("base") or {}).get("ref") or "main"
        behind = (call("GET", f"/repos/{repo}/compare/{pr['head']['sha']}...{ref}") or {}).get("total_commits")
        if behind:
            call("POST", f"/repos/{repo}/pulls/{pr['number']}/update?style=merge")
            print(f"UPDATED {repo}#{pr['number']} ({behind} commit(s) of {ref} merged in)")


def rider_left(unit, repo, pr, parts):
    """Why a labelled pull request does not ride the unit - "" when it does."""
    head = (pr.get("head") or {}).get("sha") or ""
    if repo not in parts:
        return f"renovate/{unit} has no part in {repo}"
    if ((pr.get("base") or {}).get("ref") or "main") != "main":
        return "not onto main"
    if ((pr.get("head") or {}).get("repo") or {}).get("full_name") != repo:
        return "from a fork"
    author = (pr.get("user") or {}).get("login")
    if author not in RIDER_AUTHORS:
        return f"not the operator's (by {author})"
    if not re.fullmatch(SHA, head):
        return "its head not read"
    ci = state(repo, head)
    return "" if ci == GREEN else f"its CI {ci or 'none'}"


def riders(unit):
    """The pull requests riding with the unit - see --riders. A rider whose repository the unit has no part in waits:
    the unit's merge is what carries it in."""
    parts = {repo for repo, _ in prs(unit)}
    for repo in REPOS:
        for pr in every(f"/repos/{repo}/pulls?state=open"):
            if RIDER_LABEL not in {lb.get("name") for lb in pr.get("labels") or []}:
                continue
            why = rider_left(unit, repo, pr, parts)
            if why:
                print(f"RIDER LEFT {repo}#{pr['number']}: {why} - it rides a later unit", file=sys.stderr)
            else:
                print(f"{repo} {pr['number']} {pr['head']['sha']}")


def close_rider(unit, repo, number):
    """One rider closed once its head is in main - False: left open (pushed to after its proof: what went in is proven,
    the rest is not - it rides again)."""
    pr = call("GET", f"/repos/{repo}/pulls/{number}") or {}
    if pr.get("state") != "open":
        print(f"RIDER {repo}#{number} already {pr.get('state')}")
        return True
    head = (pr.get("head") or {}).get("sha") or ""
    if not re.fullmatch(SHA, head) or (call("GET", f"/repos/{repo}/compare/main...{head}") or {}).get("total_commits") != 0:
        return False
    call("POST", f"/repos/{repo}/issues/{number}/comments",
         {"body": f"Merged into main with renovate/{unit}: proven with it on the copy, applied and verified."})
    call("PATCH", f"/repos/{repo}/pulls/{number}", {"state": "closed"})
    print(f"RIDER CLOSED {repo}#{number}")
    ref = (pr.get("head") or {}).get("ref") or ""
    if ref and ref != "main":
        try:
            call("DELETE", f"/repos/{repo}/branches/{urllib.parse.quote(ref, safe='')}")
        except Refused as e:  # closed and in main: a branch left behind is untidy, not wrong
            print(f"RIDER {repo}#{number}: its branch {ref} not deleted ({e})")
    return True


def close_riders(unit, path):
    """Each rider in path closed once its head is in main - see --close-riders."""
    lines = [line.split() for line in open(path, encoding="utf-8") if line.strip()]
    bad = [" ".join(f) for f in lines if len(f) < 2 or f[0] not in REPOS or not f[1].isdigit()]
    if bad:
        raise Refused(f"not a rider line: {bad[0]!r}")
    left = [f"{f[0]}#{f[1]}" for f in lines if not close_rider(unit, f[0], f[1])]
    if left:
        raise Refused(f"riders whose head is not in main after the merge, left open: {', '.join(left)}")


def cd_promotions(repo):
    """CD's author and the files its promotions touch in this repo (scripts/cd-promotions.json) - none: no CD here."""
    try:
        with open(CD_FILE, encoding="utf-8") as f:
            cd = json.load(f)
    except (OSError, ValueError):
        return None, set()
    return cd.get("author"), set((cd.get("paths") or {}).get(repo.split("/")[1], []))


def is_promotion(commit, author, paths):
    files = {f.get("filename") for f in commit.get("files") or []}
    return ((commit.get("commit") or {}).get("author") or {}).get("email") == author and bool(files) and not files - paths


def cd_only(repo, proven_base, base):
    """The base branch moved since the proof by CD's app promotions alone (each commit its author's, its files CD's):
    the merged tree is the proven one plus app image tags production gets anyway - a unit that changes another line of
    CD's file merges beside them (Forgejo's mergeable, already required, says whether the two meet)."""
    author, paths = cd_promotions(repo)
    if not paths or (call("GET", f"/repos/{repo}/compare/{base}...{proven_base}") or {}).get("total_commits") != 0:
        return False  # no CD here, or the proven base no longer on the branch
    moved = call("GET", f"/repos/{repo}/compare/{proven_base}...{base}") or {}
    commits = moved.get("commits") or []
    if not commits or len(commits) != moved.get("total_commits"):
        return False  # a list cut short is no proof of what is in it
    return all(is_promotion(c, author, paths) for c in commits)


def went_in(repo, number, definite, head="", base_ref="main"):
    """A merge whose POST failed: merged after all (True: the pull request says so, or its head is on the base branch
    already - a failure after the merge commit), not (False: Forgejo answered no, a 4xx, and both say so), or not
    known (None: its answer lost, or a 5xx, and it not merged after waiting, or not read)."""
    reads = 1 if definite else max(1, int(os.environ.get("UPGRADE_MERGE_READS", "12")))
    for i in range(reads):
        if i:
            time.sleep(float(os.environ.get("UPGRADE_MERGE_WAIT", "10")))
        try:
            if merged_now(repo, number, head if not definite else "", base_ref):
                return True
        except Refused:
            continue
        if definite:
            return False
    return None


def merged_now(repo, number, head, base_ref):
    """The pull request merged - its flag, or (head given: after a 5xx or no answer) its head on the base already."""
    if (call("GET", f"/repos/{repo}/pulls/{number}") or {}).get("merged"):
        return True
    return bool(head) and (call("GET", f"/repos/{repo}/compare/{base_ref}...{head}") or {}).get("total_commits") == 0


def read_expected(path):
    """--heads' lines: {repo: (number, sha)} - a line that is not one refused."""
    expected = {}
    try:
        lines = open(path).read().split("\n")
    except OSError as e:
        raise Refused(f"the proven heads not read ({path}: {e})") from None
    for line in filter(None, (x.strip() for x in lines)):
        parts = line.split()
        if (len(parts) != 4 or parts[0] not in REPOS or not parts[1].isdigit()
                or not all(re.fullmatch(SHA, x) for x in parts[2:])):
            raise Refused(f"the proven heads' line {line!r} is none")
        expected[parts[0]] = (int(parts[1]), parts[2], parts[3])
    if not expected:
        raise Refused(f"no proven head in {path}")
    return expected


def ready(repo, pr, proven):
    """The pull request as it was proven: its head the proven commit, green, mergeable, its base the proven one (or
    moved by CD's promotions alone) - refused else, nothing merged."""
    _, head, proven_base = proven
    sha = pr["head"]["sha"]
    if sha != head:
        raise Refused(f"{repo}#{pr['number']} moved since its proof ({head[:12]} proven, {sha[:12]} now) - nothing merged")
    st = state(repo, sha)
    if st != GREEN:
        raise Refused(f"{repo}#{pr['number']} not green (its CI: {st or 'none'}) - nothing merged")
    if pr.get("mergeable") is False:
        raise Refused(f"{repo}#{pr['number']} not mergeable - nothing merged")
    base = base_of(repo, pr)
    if base == proven_base:
        return
    if not cd_only(repo, proven_base, base):
        raise Refused(f"{repo}'s {(pr.get('base') or {}).get('ref') or 'main'} moved since the proof "
                      f"({proven_base[:12]} proven, {base[:12]} now) - nothing merged")
    print(f"BASE {repo}: moved since the proof by CD's app promotions alone ({proven_base[:12]} -> {base[:12]})")


# ops' merge commit runs no CI of its own: its tree is the pull request's head, green already, and defaults-follow-
# production fails ops' main until the record (upgrade-cycle.sh step 8) reads production's inventory after the apply -
# a red main and WoodpeckerBuildFailed for every unit's verify hour (2026-11-18). The record's commit
# (scripts/upgrade-record.sh: not skipped), the merge and production's inventory together, is the one ops' CI judges.
# infra's and platform's main pipelines deploy: never skipped.
OPS_MERGE_MESSAGE = ("[CI SKIP] ops' CI judges the record that follows (production's inventory read after the apply, "
                     "scripts/upgrade-cycle.sh step 8): before it, defaults-follow-production fails main by design")


def merge_one(repo, pr, head, merged):
    """One pull request merged at its proven head - its answer lost (a timeout, a 5xx, Forgejo restarting) is no proof
    it did not merge: read again. Merged: True; refused with nothing in before it: Refused; else Partial."""
    body = {"Do": "merge", "delete_branch_after_merge": True, "head_commit_id": head}
    if repo.endswith("/ops"):
        body["MergeMessageField"] = OPS_MERGE_MESSAGE
    try:
        call("POST", f"/repos/{repo}/pulls/{pr['number']}/merge", body)
    except Refused as e:
        went = went_in(repo, pr["number"], e.definite, head, (pr.get("base") or {}).get("ref") or "main")
        if went:
            print(f"MERGED {repo}#{pr['number']} (its answer lost: {e})")
            return
        if merged or went is None:
            raise Partial(f"merged {', '.join(merged) or 'nothing known'}; {repo}#{pr['number']} not"
                          f"{' known' if went is None else ''}: {e}") from None
        raise
    print(f"MERGED {repo}#{pr['number']}")


def merge(unit, expected):
    found = prs(unit)
    if {repo: pr["number"] for repo, pr in found} != {repo: n for repo, (n, _, _) in expected.items()}:
        raise Refused(f"the unit's pull requests are not the ones proven ({sorted(r for r, _ in found)} against "
                      f"{sorted(expected)}) - nothing merged")
    for repo, pr in found:  # every one as proven first: a unit goes in whole or not at all
        ready(repo, pr, expected[repo])
    merged = []
    try:
        for repo, pr in sorted(found, key=lambda x: REPOS.index(x[0])):
            merge_one(repo, pr, expected[repo][1], merged)
            merged.append(f"{repo}#{pr['number']}")
    except (Partial, Refused):
        raise
    except Exception as e:  # anything else once a merge was asked for: what went in is not known - never "nothing"
        raise Partial(f"merged {', '.join(merged) or 'nothing known'}; then {e!r}") from None


def pause(text):
    have = {lb["name"]: lb["id"] for lb in every("/repos/schnappy/ops/labels")}
    if "upgrades-paused" not in have:
        have["upgrades-paused"] = call("POST", "/repos/schnappy/ops/labels",
                                       {"name": "upgrades-paused", "color": "#b60205"})["id"]
    for issue in every("/repos/schnappy/ops/issues?state=open&type=issues"):
        # the dashboard upgrade-units.py reads: Renovate's title exactly, the bot's issue - a label on another is unread
        if issue.get("title") == DASHBOARD_TITLE and (issue.get("user") or {}).get("login") == BOT:
            number = issue["number"]
            call("POST", f"/repos/schnappy/ops/issues/{number}/labels", {"labels": [have["upgrades-paused"]]})
            break
    else:  # none open (closed, renamed): made under Renovate's title - the kill switch never missing when it is pulled
        number = call("POST", "/repos/schnappy/ops/issues",
                      {"title": DASHBOARD_TITLE, "body": text, "labels": [have["upgrades-paused"]]})["number"]
        print(f"MADE schnappy/ops#{number} (no dashboard issue was open)")
    call("POST", f"/repos/schnappy/ops/issues/{number}/comments", {"body": text})
    print(f"PAUSED schnappy/ops#{number}")


USAGE = ("usage: upgrade-label.py UNIT LABEL | UNIT --heads | UNIT --green [SECONDS] | "
         "UNIT --update | UNIT --merge --expect FILE | UNIT --riders | UNIT --close-riders FILE | --pause TEXT | --main-ci REPO SHA MINUTES | --main-ci REPO#PR MINUTES")


def unit_action(unit, args):
    """What the arguments ask of the unit, as a call - None: a usage it lacks."""
    if args == ["--heads"]:
        return lambda: heads(unit)
    if args[:1] == ["--green"] and len(args) <= 2 and all(x.isdigit() for x in args[1:]):
        return lambda: green(unit, int(args[1]) if len(args) == 2 else 0)
    if args == ["--update"]:
        return lambda: update(unit)
    if args == ["--riders"]:
        return lambda: riders(unit)
    if len(args) == 2 and args[0] == "--close-riders":
        return lambda: close_riders(unit, args[1])
    if len(args) == 3 and args[:2] == ["--merge", "--expect"]:
        return lambda: merge(unit, read_expected(args[2]))
    if len(args) == 1 and re.fullmatch(r"[a-z0-9][a-z0-9-]*", args[0]):
        return lambda: label(unit, args[0])
    return None


def main(argv):
    # a main commit's CI (the runner's read after a merge that restarted CI's own database)
    if len(argv) == 4 and argv[0] == "--main-ci" and re.fullmatch(r"schnappy/[a-z0-9-]+", argv[1]) \
            and re.fullmatch(SHA, argv[2]) and argv[3].isdigit():
        return main_ci(argv[1], argv[2], int(argv[3]))
    if len(argv) == 3 and argv[0] == "--main-ci" and re.fullmatch(r"schnappy/[a-z0-9-]+#\d+", argv[1], re.ASCII) and argv[2].isdigit():
        repo, number = argv[1].split("#")
        return main_ci(repo, "#" + number, int(argv[2]))
    if len(argv) == 2 and argv[0] == "--pause" and argv[1]:
        try:
            pause(argv[1])
        except Refused as e:
            print(f"REFUSED: {e}")
            return 1
        return 0
    if len(argv) < 2 or not re.fullmatch(r"[a-z0-9][a-z0-9.-]*", argv[0]):
        print(USAGE)
        return 2
    action = unit_action(argv[0], argv[1:])
    if action is None:
        print(USAGE)
        return 2
    try:
        action()
    except Partial as e:
        print(f"PARTIAL: {e}")
        return 3
    except Red as e:
        print(f"RED: {e}")
        return 4
    except NoCI as e:
        print(f"NO CI: {e}")
        return 5
    except Refused as e:
        print(f"REFUSED: {e}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
