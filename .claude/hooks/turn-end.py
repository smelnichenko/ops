"""turn-end.py - Stop: three ways of ending a turn that the owner struck on 2026-12-25, refused before the turn ends.

  - A QUESTION about what is decided or reversible. The turn's last paragraph ends with a question mark and no line
    starts "Decision needed:" - do the step and report it. Only a one-way or destructive action not yet decided is
    asked, in a line starting "Decision needed:" that says why it cannot simply be done.
  - A WAIT ON THE CLOCK. "wait / hold / until / not before / only after <HH:MM>", "after <HH:MM>", "tomorrow": name
    the condition that is waited for (a build, a proof) or do the step now.
  - A DURATION WITH NO SOURCE. "about 30 minutes", "roughly 1.5 hours", "~20 min": the line says where it was measured
    (measured, the log, the CI's records) or says "not measured" - an estimate was reported as a fact (the "1.5 hour
    proof").
The turn goes on with the reason; after three refusals of the same turn it is let end (a line that cannot be reworded
must not trap the session), said.
"""
import json
import os
import re
import sys

STATE = os.path.expanduser(os.environ.get("TURN_END_STATE", "~/.claude/state/turn-end.json"))
CLOCK = re.compile(r"\b(?:wait(?:ing|s|ed)?|hold(?:ing|s)?|until|not before|only after)\b[^.\n|]{0,60}?\b(?:[01]?\d|2[0-3]):[0-5]\d\b"
                   r"|\bafter (?:[01]?\d|2[0-3]):[0-5]\d\b|\b(?:until|wait(?:ing)? for|not before) tomorrow\b", re.I)
UNIT = r"(?:s|secs?|seconds?|mins?|minutes?|h|hrs?|hours?|days?)\b"
GUESS = re.compile(r"(?:\b(?:about|around|roughly|approximately|some|maybe|probably|perhaps)\s+|~\s*)"
                   r"\d+(?:[.,]\d+)?(?:\s*(?:–|-|to)\s*\d+(?:[.,]\d+)?)?\s*" + UNIT, re.I)
SOURCED = re.compile(r"measured|not measured|\blogs?\b|records?|timestamp|counted|estimate|guess", re.I)


def last_text(data):
    if isinstance(data.get("last_assistant_message"), str):
        return data["last_assistant_message"]
    text = ""
    try:
        with open(data.get("transcript_path") or "", "rb") as f:
            f.seek(0, 2)
            f.seek(max(0, f.tell() - 600000))
            for line in f.read().decode(errors="replace").splitlines():
                try:
                    row = json.loads(line)
                except ValueError:
                    continue
                if row.get("type") != "assistant" or row.get("isSidechain"):
                    continue
                blocks = (row.get("message") or {}).get("content")
                got = "".join(b.get("text", "") for b in blocks if b.get("type") == "text") if isinstance(blocks, list) else ""
                if got.strip():
                    text = got
    except OSError:
        pass
    return text


def faults(text):
    out = []
    paragraphs = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip()]
    if paragraphs and re.sub(r"[\s*_`)\"'»]+$", "", paragraphs[-1]).endswith("?") \
            and not re.search(r"^\W*Decision needed:", text, re.M):
        out.append("the turn ends on a question. What the owner decided, and what can be undone, is done and reported, "
                   "not asked. If this is a one-way or destructive action nobody decided yet, say so in a line starting "
                   "'Decision needed:'")
    m = CLOCK.search(text)
    if m:
        out.append(f"a wait on the clock (\"{m.group(0)[:70]}\"): name the condition that is waited for, or do the step now")
    for line in text.splitlines():
        m = GUESS.search(line)
        if m and not SOURCED.search(line):
            out.append(f"a duration with no source (\"{m.group(0)}\"): say on that line where it was measured, or write "
                       f"'not measured'")
            break
    return out


def main():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        sys.exit(0)
    text = last_text(data)
    why = faults(text) if text else []
    try:
        state = json.load(open(STATE))
    except (OSError, ValueError):
        state = {}
    key = str(data.get("session_id"))
    if not why:
        if state.pop(key, None) is not None:
            json.dump(state, open(STATE, "w"))
        sys.exit(0)
    count = state.get(key, 0) + 1
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    if count > 3:
        state.pop(key, None)
        json.dump(state, open(STATE, "w"))
        print(json.dumps({"systemMessage": "turn-end: let through after three refusals - " + "; ".join(why)}))
        sys.exit(0)
    state[key] = count
    json.dump(state, open(STATE, "w"))
    print(json.dumps({"decision": "block", "reason": "REFUSED by turn-end (rewrite the last message, then go on): " + "; ".join(why)}))
    sys.exit(0)


if __name__ == "__main__":
    main()
