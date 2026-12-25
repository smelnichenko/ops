#!/usr/bin/env python3
"""Tests for turn-end.py. Run: python3 turn-end-test.py"""
import importlib.util
import json
import os
import pathlib
import subprocess
import sys
import tempfile

H = pathlib.Path(__file__).with_name("turn-end.py")
spec = importlib.util.spec_from_file_location("te", H)
hook = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hook)
fails = 0


def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))
    fails += got != want


kinds = lambda text: ["question" if "question" in f else "clock" if "clock" in f else "duration" for f in hook.faults(text)]
check("a turn ending on a question: refused", kinds("Both are ready.\n\nDo you want me to install both?"), ["question"])
check("  in bold, with a closing quote", kinds("Done.\n\n**Shall I merge it?**"), ["question"])
check("  a one-way step named as a decision: let end", kinds("Kubernetes 1.37 is one-way.\n\nDecision needed: etcd 3.7 cannot go back.\n\nGo ahead with 1.37.4?"), [])
check("  the owner's own question quoted at the top, a statement at the end: let end",
      kinds('**Corrected:** "Where else are there pauses?"\n\nThere are three. All are removed.'), [])
check("a wait on the clock: refused", kinds("The wave waits until 14:30 for the chart's age.\n\nThen it goes on."), ["clock"])
check("  'after 16:37', 'not before', 'tomorrow'",
      [kinds("Production follows after 16:37."), kinds("Not before 07:00 UTC, then the store unit."), kinds("I am waiting for tomorrow.")],
      [["clock"], ["clock"], ["clock"]])
check("  times of what happened or runs: let end",
      kinds("Merged at 13:35. The proof has been running since 13:36. The copy was ready at 13:33; the build started 12:28."), [])
check("  a condition waited for: let end", kinds("The proof starts when the copy is up and ops 221 has merged."), [])
check("a duration with no source: refused", kinds("The proof takes about 1.5 hours."), ["duration"])
check("  'roughly 30 minutes', '~20 min', 'probably 5 min'", [kinds("Roughly 30 minutes each."), kinds("The checks: ~20 min."), kinds("It is probably 5 min.")],
      [["duration"]] * 3)
check("  its source on the line, or said not measured: let end",
      [kinds("An ops build takes about 16 minutes alone (measured: the CI's records, 14 days)."), kinds("The four playbooks: not measured; about 10 minutes is my guess."),
       kinds("From the log: about 23 minutes for one step and the checks.")], [[], [], []])
check("  a plain number, a count, a version: let end", kinds("16 minutes alone, 30 beside another. 28 builds on 14 branches. Keycloak 26.8.4."), [])
with tempfile.TemporaryDirectory() as tmp:
    env = {**os.environ, "TURN_END_STATE": os.path.join(tmp, "s.json")}
    tr = os.path.join(tmp, "t.jsonl")
    def run(text, **more):
        with open(tr, "w") as f:
            f.write(json.dumps({"type": "user", "message": {"role": "user", "content": "go"}}) + "\n")
            f.write(json.dumps({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "thinking", "thinking": "Do you want?"}]}}) + "\n")
            f.write(json.dumps({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "text", "text": text}]}}) + "\n")
            f.write(json.dumps({"type": "assistant", "message": {"role": "assistant", "content": [{"type": "tool_use", "name": "Bash", "input": {}}]}}) + "\n")
        return subprocess.run([sys.executable, str(H)], input=json.dumps({"session_id": "s1", "transcript_path": tr, **more}),
                              capture_output=True, text=True, env=env).stdout
    bad = "All set.\n\nDo you want me to go on?"
    outs = [run(bad) for _ in range(4)]
    check("through the hook: the transcript's last text judged (never its thinking), refused three times with the reason, then let end and said",
          (['"decision": "block"' in o for o in outs], "question" in outs[0], "let through after three" in outs[3]), ([True, True, True, False], True, True))
    check("  a clean ending: nothing said", run("Merged at 13:35. The proof is running."), "")
    check("  the message handed in by the harness itself is the one judged", '"block"' in run("fine.", last_assistant_message="Shall I?"), True)
print("turn-end: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
