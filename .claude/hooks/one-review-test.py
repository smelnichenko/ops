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
U = [("infra#137", "renovate/wave-patches"), ("ops#213", "renovate/wave-patches"), ("infra#90", "renovate/scylladb-2026.4")]
WAVE, ALL = ["infra#137", "ops#213"], ["infra#137", "infra#90", "ops#213"]
check("no review yet, units open, the brief naming none: allowed - its start kept, every open unit covered",
      hook.judge({}, T, U), (True, {"last": T, "covered": ALL}))
check("  the brief naming a wave's branch: that wave's units covered, another wave's not",
      hook.judge({}, T, U, "review renovate/wave-patches in infra and ops"), (True, {"last": T, "covered": WAVE}))
S1 = {"last": T, "covered": WAVE}
check("the same review's other agents, minutes later, the same wave: allowed, nothing changed",
      hook.judge(S1, T + 600, U, "the platform half of renovate/wave-patches"), (True, S1))
check("another review an hour later of the same wave, another wave still uncovered: allowed for that one's sake - "
      "and what it names is what it covers", hook.judge(S1, T + 3600, U, "renovate/scylladb-2026.4"),
      (True, {"last": T + 3600, "covered": ALL}))
S2 = {"last": T, "covered": ALL}
check("every open unit covered: refused", hook.judge(S2, T + 3600, U, "renovate/wave-patches again"), (False, S2))
check("  the wave merged, nothing open: refused", hook.judge(S2, T + 3600, []), (False, S2))
check("  the next wave's units opened the same day: allowed - its ONE review",
      hook.judge(S2, T + 3600, U + [("infra#139", "renovate/wave-patches")], "infra#139")[1]["covered"], sorted(ALL + ["infra#139"]))
check("  the owner asked for one since: allowed", hook.judge({**S2, "granted": T + 1800}, T + 3600, U)[0], True)
check("  an ask from before the last review: spent", hook.judge({**S2, "granted": T - 5}, T + 3600, U)[0], False)
with tempfile.TemporaryDirectory() as tmp:
    env = {**os.environ, "ONE_REVIEW_STATE": os.path.join(tmp, "s.json"), "ONE_REVIEW_UNITS": "infra#137=renovate/wave-patches"}
    run = lambda payload: subprocess.run([sys.executable, str(H)], input=json.dumps(payload), capture_output=True, text=True, env=env).stdout
    agent = {"hook_event_name": "PreToolUse", "tool_name": "Agent", "tool_input": {"subagent_type": "test-quality-reviewer", "prompt": "audit"}}
    first, again = run(agent), run(agent)
    json.dump({"last": __import__("time").time() - 3600, "covered": ["infra#137"]}, open(env["ONE_REVIEW_STATE"], "w"))
    refused = run(agent)
    run({"hook_event_name": "UserPromptSubmit", "prompt": "сделай ревью волны"})
    granted = run(agent)
    check("through the hook itself: the first and its companion pass, one an hour later is refused with its reason, the owner's "
          "ask in their own message lets the next through",
          (first, again, "REFUSED by one-review" in refused and '"deny"' in refused, granted), ("", "", True, ""))
    run({"hook_event_name": "UserPromptSubmit", "prompt": "дальше"})
    json.dump({"last": __import__("time").time() - 3600, "granted": __import__("time").time() - 7200, "covered": ["infra#137"]}, open(env["ONE_REVIEW_STATE"], "w"))
    run({"hook_event_name": "UserPromptSubmit", "prompt": "дальше"})
    check("  a message that asks for none grants none", "REFUSED" in run(agent), True)
    env["ONE_REVIEW_UNITS"] = "infra#137=renovate/wave-patches infra#139=renovate/wave-patches"
    check("  a new unit open: the wave's review passes", run(agent), "")
    env["ONE_REVIEW_UNITS"] = "!"
    json.dump({"last": 1, "covered": []}, open(env["ONE_REVIEW_STATE"], "w"))
    check("  the forge not read: refused, said", "could not be read from the forge" in run(agent), True)
print("one-review: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
