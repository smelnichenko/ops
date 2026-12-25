"""one-review.py - one review a wave, not one at every step.

The owner, 2026-12-25: review rounds "at every sneeze" are useless - ONE review per Renovate run and wave, over the
whole wave's diff. A note did not hold it; the harness runs this.

  PreToolUse (Agent, Skill): a review - an agent whose type or brief is a review's, the full-review / code-review /
      security-review skills - is refused when one was already started in the last 12 hours, unless the owner has asked
      for a review since. The agents of ONE review start together: within 20 minutes of its first they pass.
  UserPromptSubmit: the owner's own message asking for a review ("review", "ревью") grants the next one.
State: ~/.claude/state/one-review.json {"last": <the last review's start>, "granted": <the owner's last ask>}.
"""
import json
import os
import re
import sys
import time

STATE = os.path.expanduser(os.environ.get("ONE_REVIEW_STATE", "~/.claude/state/one-review.json"))
SKILLS = {"full-review", "code-review", "security-review"}
ASKED = re.compile(r"review|ревью|ревю|ревизи", re.I)
REVIEW = re.compile(r"\breview(?:s|er|ers|ing)?\b", re.I)
BATCH, APART = 20 * 60, 12 * 3600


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


def judge(state, now):
    """(allowed, the state after)"""
    last, granted = state.get("last", 0), state.get("granted", 0)
    if now - last <= BATCH:
        return True, state
    if granted > last or now - last >= APART:
        return True, {**state, "last": now}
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
    ok, after = judge(state, now)
    if ok:
        save(after)
        sys.exit(0)
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse", "permissionDecision": "deny",
        "permissionDecisionReason": "REFUSED by one-review: a review was already run at "
        + time.strftime("%H:%M on %d %b", time.localtime(state["last"]))
        + ". One review a wave (the owner, 2026-12-25): no review at every step. The proof is the build and the copy; "
          "another review runs when the owner asks for one."}}))
    sys.exit(0)


if __name__ == "__main__":
    main()
