#!/usr/bin/env python3
"""Tests for one-review.py. Run: python3 one-review-test.py"""
import importlib.util
import json
import os
import pathlib
import subprocess
import sys
import tempfile

H = pathlib.Path(__file__).with_name("one-review.py")
spec = importlib.util.spec_from_file_location("orv", H)
hook = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hook)
fails = 0


def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))
    fails += got != want


check("what a review is: a reviewer agent, an agent briefed to review, the review skills; a builder, a search, another skill not",
      [hook.is_review("Agent", {"subagent_type": "code-architecture-reviewer", "prompt": "x"}),
       hook.is_review("Agent", {"subagent_type": "general-purpose", "description": "Review the wave", "prompt": "read"}),
       hook.is_review("Skill", {"skill": "full-review"}), hook.is_review("Skill", {"skill": "code-review"}),
       hook.is_review("Agent", {"subagent_type": "general-purpose", "description": "build 1.37 tooling", "prompt": "write the task"}),
       hook.is_review("Agent", {"subagent_type": "Explore", "prompt": "find the previews"}), hook.is_review("Skill", {"skill": "update-config"}),
       hook.is_review("Bash", {"command": "review"})], [True, True, True, True, False, False, False, False])
T = 1_000_000
check("no review yet: allowed, its start kept", hook.judge({}, T), (True, {"last": T}))
check("the same review's other agents, minutes later: allowed, the start unchanged", hook.judge({"last": T}, T + 600), (True, {"last": T}))
check("another review an hour later: refused", hook.judge({"last": T}, T + 3600), (False, {"last": T}))
check("  the owner asked for one since: allowed", hook.judge({"last": T, "granted": T + 1800}, T + 3600), (True, {"last": T + 3600, "granted": T + 1800}))
check("  an ask from before the last review: spent", hook.judge({"last": T, "granted": T - 5}, T + 3600)[0], False)
check("the next wave (12 hours on): allowed", hook.judge({"last": T}, T + 12 * 3600)[0], True)
with tempfile.TemporaryDirectory() as tmp:
    env = {**os.environ, "ONE_REVIEW_STATE": os.path.join(tmp, "s.json")}
    run = lambda payload: subprocess.run([sys.executable, str(H)], input=json.dumps(payload), capture_output=True, text=True, env=env).stdout
    agent = {"hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_input": {"subagent_type": "test-quality-reviewer", "prompt": "audit"}}
    first, again = run(agent), run(agent)
    json.dump({"last": __import__("time").time() - 3600}, open(env["ONE_REVIEW_STATE"], "w"))
    refused = run(agent)
    run({"hook_event_name": "UserPromptSubmit", "prompt": "сделай ревью волны"})
    granted = run(agent)
    check("through the hook itself: the first and its companion pass, one an hour later is refused with its reason, the owner's "
          "ask in their own message lets the next through",
          (first, again, "REFUSED by one-review" in refused and '"deny"' in refused, granted), ("", "", True, ""))
    run({"hook_event_name": "UserPromptSubmit", "prompt": "дальше"})
    json.dump({"last": __import__("time").time() - 3600, "granted": __import__("time").time() - 7200}, open(env["ONE_REVIEW_STATE"], "w"))
    run({"hook_event_name": "UserPromptSubmit", "prompt": "дальше"})
    check("  a message that asks for none grants none", "REFUSED" in run(agent), True)
print("one-review: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
