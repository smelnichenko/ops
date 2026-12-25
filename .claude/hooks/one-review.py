"""one-review.py - one review a wave, not one at every step.

The owner, 2026-12-25: review rounds "at every sneeze" are useless - ONE review per Renovate run and wave, over the
whole wave's diff. A note did not hold it; the harness runs this.

  PreToolUse (Agent, Skill): a review - an agent whose type or brief is a review's, the full-review / code-review /
      security-review skills - passes when a Renovate unit is open (renovate/<unit> in infra, platform or ops) that no
      review has covered yet: that is the wave's ONE review. It covers the units its brief names (by branch,
      renovate/<unit>, or by "<repo>#<number>") - every open unit when it names none. With no uncovered unit it is refused, unless the owner has asked for a review since the last one. The agents of ONE
      review start together: within 20 minutes of its first they pass. (Until 2026-12-25 17:58 the rule was "none
      within 12 hours" - it would have refused the day's second wave its review.)
  UserPromptSubmit: the owner's own message asking for a review ("review", "ревью") grants the next one.
State: ~/.claude/state/one-review.json {"last": <the last review's start>, "granted": <the owner's last ask>,
       "covered": ["<repo>#<number>", ...]}. The forge not read: refused, said - a review is never urgent.
"""
import base64
import json
import os
import re
import subprocess
import sys
import time
import urllib.request

STATE = os.path.expanduser(os.environ.get("ONE_REVIEW_STATE", "~/.claude/state/one-review.json"))
SKILLS = {"full-review", "code-review", "security-review"}
ASKED = re.compile(r"review|ревью|ревю|ревизи", re.I)
REVIEW = re.compile(r"\breview(?:s|er|ers|ing)?\b", re.I)
BATCH = 20 * 60
REPOS = ("infra", "platform", "ops")


def load():
    try:
        return json.load(open(STATE))
    except (OSError, ValueError):
        return {}


def save(state):
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE + ".tmp", "w") as f:
        json.dump(state, f)
    os.replace(STATE + ".tmp", STATE)


def is_review(tool, args):
    if tool == "Skill":
        return (args.get("skill") or "").split(":")[-1] in SKILLS
    if tool == "Agent":
        return "review" in (args.get("subagent_type") or "").lower() or bool(
            REVIEW.search((args.get("description") or "") + " " + (args.get("prompt") or "")[:1500]))
    return False


def open_units():
    """the Renovate units open now, "<repo>#<number>" each (the forge as the git user; nothing printed)"""
    if "ONE_REVIEW_UNITS" in os.environ:  # the test's stand-in for the forge ("!": not read)
        if os.environ["ONE_REVIEW_UNITS"] == "!":
            raise OSError("stand-in: no answer")
        return [tuple(u.split("=")) for u in os.environ["ONE_REVIEW_UNITS"].split()]
    cred = subprocess.run(["git", "credential", "fill"], input="protocol=https\nhost=git.pmon.dev\n\n", capture_output=True,
                          text=True, timeout=10, env={**os.environ, "GIT_TERMINAL_PROMPT": "0"}).stdout
    got = dict(line.split("=", 1) for line in cred.splitlines() if "=" in line)
    out = []
    for repo in REPOS:
        req = urllib.request.Request(f"https://git.pmon.dev/api/v1/repos/schnappy/{repo}/pulls?state=open&limit=50")
        # to the forge alone: a header a redirect would carry on to another host is never sent
        req.add_unredirected_header("Authorization", "Basic " + base64.b64encode(f"{got['username']}:{got['password']}".encode()).decode())
        with urllib.request.urlopen(req, timeout=15) as r:
            out += [(f"{repo}#{pr['number']}", pr["head"]["ref"]) for pr in json.load(r) if pr["head"]["ref"].startswith("renovate/")]
    return out


def judge(state, now, units, brief=""):
    """(allowed, the state after) - units: the Renovate units open now, (<repo>#<number>, its branch) each; brief: the
    review's own words, for the units it names"""
    last, granted, covered = state.get("last", 0), state.get("granted", 0), set(state.get("covered", ()))
    ids = {u for u, _ in units}
    named = {u for u, branch in units if u in brief or branch in brief} or ids
    if now - last <= BATCH:
        return True, {**state, "covered": sorted(covered | named)} if named - covered and brief else state
    if granted > last or ids - covered:
        return True, {**state, "last": now, "covered": sorted(covered | named)}
    return False, state


def main():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        sys.exit(0)
    state, now = load(), time.time()
    if data.get("hook_event_name") == "UserPromptSubmit":
        if ASKED.search(data.get("prompt") or ""):
            save({**state, "granted": now})
        sys.exit(0)
    if not is_review(data.get("tool_name"), data.get("tool_input") or {}):
        sys.exit(0)
    try:
        args = data.get("tool_input") or {}
        brief = " ".join(str(args.get(k) or "") for k in ("description", "prompt", "args", "skill"))
        ok, after = judge(state, now, open_units(), brief)
    except Exception as e:  # the forge not read: no review
        ok, after, state = False, state, {**state, "unread": f"{type(e).__name__}: {e}"}
    if ok:
        save(after)
        sys.exit(0)
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "REFUSED by one-review: " + (
            "the open units could not be read from the forge (" + state["unread"] + ")" if "unread" in state else
            "every open Renovate unit is covered by the review of "
            + time.strftime("%H:%M on %d %b", time.localtime(state.get("last", 0))))
        + ". One review a wave (the owner, 2026-12-25): no review at every step. The proof is the build and the copy; "
          "another review runs for a wave's new units, or when the owner asks for one."}}))
    sys.exit(0)


if __name__ == "__main__":
    main()
