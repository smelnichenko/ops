# argocd-reader's closing checks, run after each part: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
# (a secret on a command line: the static secrets-off-argv harness reads these playbooks; a /proc watcher here took a
# CPU of the suite's for the whole run - operator 2026-11-28: none that costs the build time)
fence = open(os.path.join(W, "fence.log")).read().splitlines() if os.path.exists(os.path.join(W, "fence.log")) else []
check("nothing fenced run; the admin password's $( ) and backticks never run",
      (fence, os.path.exists(os.path.join(W, "ran")) or os.path.exists(os.path.join(W, "ran2"))), ([], False))
# task: the kubectl verbs it may run (none: it runs no kubectl)
ALLOWED = {"The ExternalSecrets of argocd - their Ready": {"get"},
           "What argocd's Secrets hold - their last eight characters": {"get"},
           "Argo CD's credentials for the Forgejo host - their usernames": {"get"},
           "The Applications reading Forgejo - their comparison errors": {"get"},
           "The repositories Argo CD reads, from infra's main as fetched now": set(),
           "The last-applied annotation taken off forgejo-repo-creds": {"annotate"}}
cmds = []
for play in yaml.safe_load(open(PB)):
    stack = list(play.get("tasks") or [])
    while stack:
        x = stack.pop()
        stack += (x.get("block") or []) + (x.get("rescue") or [])
        for k, val in x.items():
            if "." in k and k.split(".")[-1] in ("shell", "command", "raw", "script", "expect"):
                text = " ".join(val["argv"]) if isinstance(val, dict) and "argv" in val else \
                    (val.get("cmd", "") if isinstance(val, dict) else str(val))
                text = re.sub(r"\{\{.*?\}\}", "X", text)
                verbs = [m[1] for m in re.findall(r"\bkubectl((?:\s+(?:--kubeconfig|-n)\s+\S+)*)\s+(\S+)", text)]
                ok = x.get("name") in ALLOWED and set(verbs) == ALLOWED[x.get("name")] and \
                    not re.search(r"(^|[\s|;(])(curl|wget|vault|forgejo|ssh)(\s|$)", text)
                cmds.append((play.get("hosts"), x.get("name"), ok))
check("no play runs a command of its own but ten's reads (kubectl get alone), the derivation and retire's annotation "
      "removal",
      ([c for c in cmds if not c[2]], sorted({c[1] for c in cmds}) == sorted(ALLOWED)), ([], True))

for p in procs:
    p.terminate()
print(NAME + ": " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)

