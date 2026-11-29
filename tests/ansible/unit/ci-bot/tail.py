# ci-bot's closing checks, run after each part by drive.py (exec'd in its globals)
# ── nothing fenced run ────────────────────────────────────────────────────────────────────────────────────────────
# (a secret on a command line: the static secrets-off-argv harness reads these playbooks; a /proc watcher here took a
# CPU of the suite's for the whole run - operator 2026-11-28: none that costs the build time)
fence = open(os.path.join(W, "fence.log")).read().splitlines() if os.path.exists(os.path.join(W, "fence.log")) else []
check("no curl/forgejo/vault/ssh/kubectl run; the password's $( ) and backticks never run",
      (fence, os.path.exists(os.path.join(W, "ran")) or os.path.exists(os.path.join(W, "ran2"))), ([], False))
pl = yaml.safe_load(open(PB))
CMD = ("shell", "command", "raw", "script", "expect")
# the reads on ten, by task: what each runs is kubectl, every kubectl a get
READS_ON_TEN = {"An ExternalSecret's Ready", "Every pull secret's ExternalSecret's Ready",
                "The cluster's tokens - their last eight characters"}
cmds = []
for play in pl:
    stack = list(play.get("tasks") or []) + list(play.get("pre_tasks") or []) + list(play.get("post_tasks") or [])
    while stack:
        x = stack.pop()
        stack += (x.get("block") or []) + (x.get("rescue") or []) + (x.get("always") or [])
        for k, v in x.items():
            if "." in k and k.split(".")[-1] in CMD:
                text = " ".join(v["argv"]) if isinstance(v, dict) and "argv" in v else \
                    (v.get("cmd", "") if isinstance(v, dict) else str(v))
                text = re.sub(r"\{\{.*?\}\}", "X", text)  # a template one word
                verbs = [m[1] for m in re.findall(r"\bkubectl((?:\s+(?:--kubeconfig|-n)\s+\S+)*)\s+(\S+)", text)]
                cmds.append((play.get("hosts"), x.get("name"), x.get("name") in READS_ON_TEN and
                             play.get("hosts") == "target" and bool(verbs) and set(verbs) == {"get"}
                             and not re.search(r"(^|[\s|;(])(curl|wget|vault|forgejo|ssh)(\s|$)", text)))
cfg = open(os.path.join(ROOT, "deploy/ansible/ansible.cfg")).read()
check("no play runs a command of its own (Forgejo and Vault in-process, uri and hashi_vault) but ten's reads - "
      "kubectl get alone; production's modules get their arguments on stdin (pipelining = True)",
      ([c for c in cmds if not c[2]], sorted({c[1] for c in cmds}) == sorted(READS_ON_TEN),
       "\npipelining = True\n" in cfg), ([], True, True))

for p in procs:
    p.terminate()
print(NAME + ": " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
