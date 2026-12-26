#!/usr/bin/env python3
"""upgrade-wave.py - one wave from its branches to production, in ONE fixed order: `task upgrade:wave UNIT=<unit>`.

The owner, 2026-12-25: the order of a wave was the session's, by hand - production before the test environment, a
build per fix, waits nobody asked for. Here the order is the tool's and there is no place to put a pause:

  1. the test environment first: renovate/test-<unit> in infra and platform - approved on Renovate's dashboard where it
     still waits (then Renovate run once), its build green, merged at the head read, verified (upgrade-verify.sh);
  2. the local infra and platform mains brought to production's, the unit's branches holding it (wave-current.sh);
     one cut from an older main: its rebase ticked on the dashboard, Renovate run once, asked again - still behind stops;
     then the unit's own builds green, once - a build that errored before it ran because the forge did not answer
     the CI (Renovate's burst of pushes: 12 builds on 2026-12-25, 4 on 2026-12-26, the wave waiting 29 minutes on
     them) is restarted here through the CI's API; one that errored for another reason stops the wave, said - renovate/<unit> in infra, platform, ops (a repo it does not touch has none);
  3. production's plan read (copy-unit.sh --production): the proof's order, the proof's values - Kubernetes' own
     upgrade (deploy:kubeadm:upgrade) a line like any other since 2026-12-26 (the owner: no unit is set aside to be
     run by hand because it cannot be reverted);
  4. the proof: the copy ready, the unit on it (task test:copy:ready, task test:copy:unit);
  5. the heads the proof ran are still the heads (a push since: refused, nothing merged);
  6. production, the plan line by line: merge, verify, builds-ended (no build running or queued), each task;
  7. the unit's ops pull request merged (main's values production's; its merge commit [CI SKIP] - the record that
     follows is what CI judges), a last verify, production's inventory read.
Every step is timed and the table printed at the end - the durations of a wave are read from it, never guessed. The
first step that fails stops the wave there, said; nothing after it runs.
NOT here: the backups a unit's moved images call for, the record (docs/upgrades, the inventory's commit) - the round's
one branch carries those. A wave that stopped half-way is finished by hand from the step it names.

Usage: scripts/upgrade-wave.py <unit>            Env: RENOVATE_TOKEN (ops/.env - merges and ticks as the bot),
                                                      WOODPECKER_API_TOKEN (ops/.env - restarts an errored build)
Harness: tests/ansible/unit/upgrade-wave (WAVE_API, WAVE_RUN_<STEP> stand in for the forge and the commands).
"""
import json
import os
import re
import shlex
import subprocess
import sys
import time
import urllib.error
import urllib.request

OPS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
API = os.environ.get("WAVE_API", "https://git.pmon.dev/api/v1").rstrip("/")
OWNER = "schnappy"
TWINS = ("infra", "platform")
REPOS = ("infra", "platform", "ops")
POLL = float(os.environ.get("WAVE_POLL", "20"))
BUILD_WAIT = float(os.environ.get("WAVE_BUILD_WAIT", "7200"))
CI = os.environ.get("WAVE_CI", "https://ci.pmon.dev").rstrip("/")
PSQL = "kubectl -n woodpecker exec -i woodpecker-postgres-1 -c postgres -- psql -At -d woodpecker -c "
# the newest build of a commit, as the CI's own database has it: "<repo id>|<number>|<status>|<its errors>"
PIPELINE = (PSQL + "\"select r.id, p.number, p.status, coalesce(p.errors::text, '') from pipelines p join repos r on "
            "r.id = p.repo_id where r.full_name = 'schnappy/{repo}' and p.commit = '{sha}' order by p.id desc limit 1\"")
FORGE_SILENT = "could not load config from forge"
QUEUE = PSQL + "\"select count(*) from pipelines where status in ('running','pending')\""
# each command the wave runs, replaceable by the harness (WAVE_RUN_<NAME>)
RUN = {
    "RENOVATE": "scripts/upgrade-renovate.sh",
    "CURRENT": "scripts/wave-current.sh {unit}",
    "VERIFY": "scripts/upgrade-verify.sh",
    "PLAN": "scripts/copy-unit.sh {unit} --production",
    "READY": "task --yes test:copy:ready",
    "PROOF": "task --yes test:copy:unit UNIT={unit}",
    "QUEUE": QUEUE,
    "PIPELINE": PIPELINE,
    "INVENTORY": "task test:copy:inventory",
}
NUMBER = "number"
TIMES = []


class Stop(Exception):
    """the wave stops here, said"""


def say(msg):
    print(time.strftime("%H:%M:%S"), msg, flush=True)


def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method, data=None if body is None else json.dumps(body).encode())
    # the bot's token to the forge alone: a header a redirect would carry on to another host is never sent
    req.add_unredirected_header("Authorization", "token " + os.environ["RENOVATE_TOKEN"])
    req.add_header("Content-Type", "application/json")
    with urllib.request.urlopen(req, timeout=60) as r:
        raw = r.read()
    return json.loads(raw) if raw.strip() else None


def command(name, unit, **more):
    return os.environ.get("WAVE_RUN_" + name, RUN[name]).format(unit=unit, **more)


def execute(what, cmd, env=None, capture=False):
    """a command in the ops checkout, its time kept"""
    say(f"=== WAVE start: {what}")
    t0 = time.time()
    r = subprocess.run(shlex.split(cmd), cwd=OPS, env={**os.environ, **(env or {})}, text=True,
                       stdout=subprocess.PIPE if capture else None, check=False)
    TIMES.append((what, time.time() - t0))
    say(f"=== WAVE end rc={r.returncode}: {what}")
    return r


def run(what, cmd, env=None, capture=False):
    """a command whose failure stops the wave"""
    r = execute(what, cmd, env, capture)
    if r.returncode != 0:
        raise Stop(f"{what} failed (exit {r.returncode})" + (": " + r.stdout.strip()[-400:] if capture and r.stdout else ""))
    return r.stdout if capture else ""


def timed(what, fn, *args):
    say(f"=== WAVE start: {what}")
    t0 = time.time()
    try:
        return fn(*args)
    finally:
        TIMES.append((what, time.time() - t0))


def tag(repo, pr):
    """a pull request as it is said: <repo>#<number> (<its branch>)"""
    return f"{repo}#{pr[NUMBER]} ({pr['head']['ref']})"


def open_pr(repo, branch):
    """the open pull request from the branch, or None"""
    for pr in call("GET", f"/repos/{OWNER}/{repo}/pulls?state=open&limit=50") or []:
        if pr["head"]["ref"] == branch and pr["head"]["repo"]["full_name"] == f"{OWNER}/{repo}":
            return pr
    return None


def ci_state(repo, sha):
    """green, red, pending or none - each ci/ context's latest status alone (never Forgejo's combined state)"""
    seen, verdicts = set(), set()
    for status in call("GET", f"/repos/{OWNER}/{repo}/commits/{sha}/statuses?limit=50") or []:  # newest first
        context = status["context"]
        if context.startswith("ci/") and context not in seen:
            seen.add(context)
            verdicts.add(status["status"])
    if not verdicts:
        return "none"
    if verdicts & {"failure", "error"}:
        return "red"
    return "green" if verdicts == {"success"} else "pending"


def revive(repo, sha, name):
    """a build that errored before it ran: restarted when the forge did not answer the CI, else the wave stops"""
    out = subprocess.run(shlex.split(command("PIPELINE", "", repo=repo, sha=sha)), cwd=OPS, capture_output=True, text=True, check=False)
    fields = out.stdout.strip().split("|", 3)
    if out.returncode != 0 or len(fields) != 4 or fields[2] != "error":
        return
    repo_id, number, _, errors = fields
    if FORGE_SILENT not in errors:
        raise Stop(f"the build of {name} errored before it ran (build {number}): {errors[:300]}")
    token = os.environ.get("WOODPECKER_API_TOKEN", "")
    if not token:
        raise Stop(f"the build of {name} errored before it ran (build {number}: the forge did not answer the CI) and "
                   "WOODPECKER_API_TOKEN is empty (ops/.env) - restart it")
    req = urllib.request.Request(f"{CI}/api/repos/{repo_id}/pipelines/{number}", method="POST")
    # the CI's token to the CI alone: never carried on to another host by a redirect
    req.add_unredirected_header("Authorization", "Bearer " + token)
    with urllib.request.urlopen(req, timeout=60) as r:
        r.read()
    say(f"build {number} of {name} errored before it ran (the forge did not answer the CI) - restarted")


def green(repo, pr):
    """the pull request's head, once its build is green - waited for by its end; red stops the wave"""
    sha, name = pr["head"]["sha"], tag(repo, pr)
    end = time.time() + BUILD_WAIT
    while True:
        state = ci_state(repo, sha)
        if state == "green":
            return sha
        if state == "none":
            revive(repo, sha, name)
        if state == "red":
            raise Stop(f"the build of {name} is red at {sha[:10]} - fixed on its branch, then the wave again")
        if time.time() > end:
            raise Stop(f"the build of {name} did not end ({state} at {sha[:10]})")
        time.sleep(POLL)


def merge(repo, pr, sha, skip_ci=False):
    """merged at the head read (a push since is refused by the forge); its merge commit. skip_ci: the merge commit's
    title carries [CI SKIP] - the ops half of a unit, merged before production's inventory is recorded on main: its
    build would hold the playbooks' defaults to the inventory of before (main red twice on 2026-12-25), and the record
    that follows is the commit CI judges"""
    name, path = tag(repo, pr), f"/repos/{OWNER}/{repo}/pulls/{pr[NUMBER]}"
    body = {"Do": "merge", "head_commit_id": sha, "delete_branch_after_merge": True}
    if skip_ci:
        body["MergeTitleField"] = f"Merge pull request '{pr['title']}' (#{pr[NUMBER]}) from {pr['head']['ref']} into main [CI SKIP]"
    try:
        call("POST", path + "/merge", body)
    except urllib.error.HTTPError as e:
        raise Stop(f"the merge of {name} was refused (HTTP {e.code})") from e
    got = call("GET", path)
    if not got.get("merged") or not got.get("merge_commit_sha"):
        raise Stop(f"{name} is not merged after its merge call")
    say(f"merged {name} -> {got['merge_commit_sha'][:10]}")
    return got["merge_commit_sha"]


def verify(unit, merged, what):
    revisions = " ".join(f"{r}={s}" for r, s in merged.items() if r in TWINS)
    run(what, command("VERIFY", unit), env={"UPGRADE_VERIFY_REVISIONS": revisions} if revisions else None)


def tick(box, what):
    """a dashboard's box ticked in each repository that still shows it unticked; True when any was ticked"""
    ticked = False
    for repo in TWINS:
        for issue in call("GET", f"/repos/{OWNER}/{repo}/issues?state=open&type=issues&q=Dependency%20Dashboard&limit=10") or []:
            body = issue.get("body") or ""
            if box in body:
                call("PATCH", f"/repos/{OWNER}/{repo}/issues/{issue[NUMBER]}", {"body": body.replace(box, box.replace("[ ]", "[x]"))})
                say(f"{what} on {repo}#{issue[NUMBER]}")
                ticked = True
    return ticked


def current(unit):
    """the local mains at production's, the unit's branches holding it - a branch behind rebased by Renovate, once"""
    what = "the mains at production's, the unit's branches holding it"
    behind = 3
    rc = execute(what, command("CURRENT", unit)).returncode
    if rc == behind:
        if not tick(f"- [ ] <!-- rebase-branch=renovate/{unit} -->", f"the rebase of renovate/{unit} ticked"):
            raise Stop(f"renovate/{unit} is behind production's main and no dashboard offers its rebase")
        run("Renovate rebases the unit", command("RENOVATE", unit))
        rc = execute(what, command("CURRENT", unit)).returncode
        if rc == behind:
            raise Stop(f"renovate/{unit} is still behind production's main after Renovate's run")
    if rc != 0:
        raise Stop(f"{what} failed (exit {rc})")


def test_first(unit):
    if tick(f"- [ ] <!-- approve-branch=renovate/test-{unit} -->", f"approved renovate/test-{unit}"):
        run("Renovate opens the approved test units", command("RENOVATE", unit))
    merged = {}
    for repo in TWINS:
        pr = open_pr(repo, f"renovate/test-{unit}")
        if pr:
            sha = timed(f"the test unit's build green: {tag(repo, pr)}", green, repo, pr)
            merged[repo] = merge(repo, pr, sha)
    if merged:
        verify(unit, merged, "the test environment verified")
    else:
        say(f"no test unit of {unit} open or waiting: nothing for the test environment in this wave")


def builds_ended(unit):
    end = time.time() + BUILD_WAIT
    while True:
        out = subprocess.run(shlex.split(command("QUEUE", unit)), cwd=OPS, capture_output=True, text=True, check=False)
        if out.returncode == 0 and out.stdout.strip() == "0":
            return
        if time.time() > end:
            raise Stop(f"builds still running or queued ({out.stdout.strip() or out.stderr.strip()[-200:]})")
        time.sleep(POLL)


def check_line(line, prs):
    """why one plan line cannot be run, or None"""
    if line.startswith("REFUSED"):
        return line
    if line.startswith("merge "):
        parts = line.split()
        known = len(parts) == 3 and parts[1] in prs and prs[parts[1]]["head"]["ref"] == parts[2]
        return None if known else f"the plan merges what no open pull request holds: {line}"
    if line in ("verify", "builds-ended") or re.fullmatch(r"task --yes deploy:[a-z:-]+ -- \S.*", line):
        return None
    return f"a plan line this does not know: {line}"


def check_plan(plan, prs):
    """the whole plan judged before the proof: nothing is found unknown half-way through production"""
    if not plan:
        raise Stop("production's plan is empty")
    for line in plan:
        why = check_line(line, prs)
        if why:
            raise Stop(why)


def production(unit, plan, prs, heads):
    merged = {}
    for line in plan:
        if line.startswith("merge "):
            repo = line.split()[1]
            merged[repo] = merge(repo, prs[repo], heads[repo])
        elif line == "verify":
            verify(unit, merged, "Argo applies the merges (verify)")
        elif line == "builds-ended":
            timed("no build running or queued", builds_ended, unit)
        else:
            run(line.split(" -- ")[0].removeprefix("task --yes "), line)
    return merged


def wave(unit):
    test_first(unit)
    current(unit)
    prs = {}
    for repo in REPOS:
        pr = open_pr(repo, f"renovate/{unit}")
        if pr:
            prs[repo] = pr
    if not prs:
        raise Stop(f"no open pull request from renovate/{unit} in {', '.join(REPOS)}")
    heads = {repo: timed(f"the unit's build green: {tag(repo, pr)}", green, repo, pr) for repo, pr in prs.items()}
    plan = [x for x in run("production's plan read", command("PLAN", unit), capture=True).splitlines() if x.strip()]
    check_plan(plan, prs)
    for line in plan:
        say("  plan: " + line)
    run("the copy ready", command("READY", unit))
    run("the unit proven on the copy", command("PROOF", unit))
    for repo, pr in prs.items():
        now = open_pr(repo, pr["head"]["ref"])
        if not now or now["head"]["sha"] != heads[repo]:
            raise Stop(f"{tag(repo, pr)} moved since its proof ({heads[repo][:10]} proven) - nothing merged")
    merged = production(unit, plan, prs, heads)
    if "ops" in prs and "ops" not in merged:
        merged["ops"] = merge("ops", prs["ops"], heads["ops"], skip_ci=True)
    verify(unit, merged, "production verified after the wave")
    run("production's inventory read", command("INVENTORY", unit))


def table():
    say("=== WAVE times (measured here):")
    for what, seconds in TIMES:
        say(f"  {int(seconds) // 60:3d} min {int(seconds) % 60:02d} s  {what}")


def main(argv):
    if len(argv) != 2 or not re.fullmatch(r"[a-z0-9][a-z0-9.-]*", argv[1]) or argv[1].startswith("test-"):
        print("usage: scripts/upgrade-wave.py <unit>   (renovate/<unit>; its test twin is run first by this)", file=sys.stderr)
        return 2
    if not os.environ.get("RENOVATE_TOKEN"):
        print("REFUSED: RENOVATE_TOKEN is empty (ops/.env) - nothing requested", file=sys.stderr)
        return 2
    try:
        wave(argv[1])
    except Stop as e:
        table()
        say(f"=== WAVE {argv[1]} STOPPED: {e}")
        return 1
    except (OSError, KeyError, ValueError) as e:  # OSError: urllib's own errors are of it
        table()
        say(f"=== WAVE {argv[1]} STOPPED: the forge not read ({type(e).__name__}: {e})")
        return 1
    table()
    say(f"=== WAVE {argv[1]} IN PRODUCTION")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
