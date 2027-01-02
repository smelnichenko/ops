# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
r = subprocess.run([sys.executable, REPOS, INFRA, "git.pmon.dev", ORG], capture_output=True, text=True)
check("argocd-repos: the cloned repositories (an Application's source and sources; an ApplicationSet's template), the PR "
      "generator's (its matrix list resolving '{{ .repo }}'); a chart repository left out",
      (r.returncode, json.loads(r.stdout)["code"] if r.returncode == 0 else r.stderr,
       json.loads(r.stdout)["pulls"] if r.returncode == 0 else None), (0, ["infra", "platform"], ["chat", "monitor"]))
for label, extra, said in (
        ("a repoURL on the host but another org's", {"o.yaml": [{"apiVersion": "argoproj.io/v1alpha1",
                                                                  "kind": "Application", "metadata": {"name": "o"},
                                                                  "spec": {"source": {"repoURL":
                                                                           "https://git.pmon.dev/other/x.git"}}}]},
         "not a repository of schnappy"),
        ("a pull-request generator whose templated repo nothing resolves",
         {"u.yaml": [{"apiVersion": "argoproj.io/v1alpha1", "kind": "ApplicationSet", "metadata": {"name": "u"},
                      "spec": {"generators": [{"pullRequest": {"gitea": {"owner": ORG, "repo": "{{ .nope }}",
                                                                         "api": "https://git.pmon.dev"}}}],
                               "template": {"spec": {}}}}]}, "not resolved"),
        ("a manifest file it cannot parse (never skipped)", {"broken.yaml": "a: {{ not yaml\n"}, "not parsed"),
        ("a repository of the org on the Pis' VIP (http://192.168.11.5:3000)",
         {"vip.yaml": [{"apiVersion": "argoproj.io/v1alpha1", "kind": "Application", "metadata": {"name": "v"},
                        "spec": {"source": {"repoURL": "http://192.168.11.5:3000/schnappy/infra.git"}}}]},
         "a repository of schnappy on 192.168.11.5:3000, not git.pmon.dev")):
    d = os.path.join(W, "infra-" + label[:6].replace(" ", "_"))
    infra_fixture(d, extra)
    r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
    check(f"argocd-repos: {label} - refused, said", (r.returncode != 0, said in r.stderr), (True, True))


def appset(name, generators, template_src=None):
    return {"apiVersion": "argoproj.io/v1alpha1", "kind": "ApplicationSet", "metadata": {"name": name},
            "spec": {"generators": generators, "template": {"spec": {"source": template_src or {"repoURL": "{{ .url }}"}}}}}


# a git generator clones its repoURL (the repo-server reads its directories/files): code, at the top or in a matrix/merge
for label, extra, want in (
        ("a git generator's repoURL (top level)",
         {"g.yaml": [appset("g", [{"git": {"repoURL": "https://git.pmon.dev/schnappy/admin.git", "revision": "main",
                                           "directories": [{"path": "x/*"}]}}])]}, "admin"),
        ("a git generator's repoURL inside a matrix",
         {"g.yaml": [appset("g", [{"matrix": {"generators": [
             {"git": {"repoURL": "https://git.pmon.dev/schnappy/chess.git", "revision": "main",
                      "files": [{"path": "a.json"}]}},
             {"list": {"elements": [{"x": "1"}]}}]}}])]}, "chess"),
        ("a git generator's repoURL inside a merge",
         {"g.yaml": [appset("g", [{"merge": {"mergeKeys": ["x"], "generators": [
             {"list": {"elements": [{"x": "1"}]}},
             {"git": {"repoURL": "https://git.pmon.dev/schnappy/site", "revision": "main",
                      "directories": [{"path": "*"}]}}]}}])]}, "site")):
    d = os.path.join(W, "infra-git-" + want)
    infra_fixture(d, extra)
    r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
    check(f"argocd-repos: {label} is a cloned repository (code)",
          (r.returncode, want in json.loads(r.stdout)["code"] if r.returncode == 0 else r.stderr), (0, True))
# a repoURL on the host that is a template: which repository it names is not derivable - refused, the file named
for label, extra in (
        ("a git generator's templated repoURL", {"t.yaml": [appset("t", [{"git": {
            "repoURL": "https://git.pmon.dev/schnappy/{{ .repo }}.git", "revision": "main"}}])]}),
        ("an ApplicationSet template's repoURL templated on the host",
         {"t.yaml": [appset("t", [{"list": {"elements": [{"repo": "x"}]}}],
                            {"repoURL": "https://git.pmon.dev/schnappy/{{ .repo }}.git"})]})):
    d = os.path.join(W, "infra-tpl-" + str(len(label)))
    infra_fixture(d, extra)
    r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
    check(f"argocd-repos: {label} - refused, the file named, no traceback",
          (r.returncode != 0, "clusters/production/argocd/apps/t.yaml" in r.stderr and "templated" in r.stderr,
           "Traceback" in r.stderr), (True, True, False))
# a key present but null (YAML's `key:` with nothing after it) reads as absent - never an AttributeError
d = os.path.join(W, "infra-nulls")
infra_fixture(d, {"n.yaml": "apiVersion: argoproj.io/v1alpha1\nkind: ApplicationSet\nmetadata: {name: n}\nspec:\n"
                            "  generators:\n  - list:\n      elements:\n  - matrix:\n      generators:\n"
                            "  - list:\n  - git:\n      repoURL:\n  template:\n    spec:\n      source:\n"
                            "      sources:\n---\napiVersion:\nkind: Application\n---\n"
                            "apiVersion: argoproj.io/v1alpha1\nkind: Application\nmetadata: {name: a}\nspec:\n"
                            "  source:\n    repoURL:\n"})
r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
check("argocd-repos: keys present but null (elements, generators, a git generator's repoURL, source, sources, "
      "apiVersion, an Application's repoURL) read as absent - no traceback, the rest derived",
      (r.returncode, "Traceback" in r.stderr, json.loads(r.stdout)["code"] if r.returncode == 0 else r.stderr),
      (0, False, ["infra", "platform"]))
d = os.path.join(W, "infra-nullapi")
infra_fixture(d, {"n.yaml": [appset("p", [{"pullRequest": {"gitea": {"owner": ORG, "repo": "chat", "api": None}}}])]})
r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
check("argocd-repos: a pull-request generator whose api is null - refused as not on the host, no traceback",
      (r.returncode != 0, "a pullRequest generator on None" in r.stderr, "Traceback" in r.stderr), (True, True, False))
# the api and owner each judged whole: the host's own (http or https, a trailing slash) - another host, a host that
# only starts with it, a newline after it, another owner - refused
for i, (api, owner, ok) in enumerate((("https://git.pmon.dev", ORG, True), ("http://git.pmon.dev", ORG, True),
                                      ("https://git.pmon.dev/", ORG, True), ("https://evil.example", ORG, False),
                                      ("https://git.pmon.dev.evil", ORG, False), ("https://git.pmon.dev\n", ORG, False),
                                      ("git.pmon.dev", ORG, False), ("https://gitxpmon.dev", ORG, False),
                                      ("https://git.pmon.dev", "someone-else", False))):
    d = os.path.join(W, f"infra-api{i}")
    infra_fixture(d, {"n.yaml": [appset("p", [{"pullRequest": {"gitea": {"owner": owner, "repo": "chat", "api": api}}}])]})
    r = subprocess.run([sys.executable, REPOS, d, "git.pmon.dev", ORG], capture_output=True, text=True)
    check(f"argocd-repos: a pull-request generator on {api!r} / {owner}: " + ("its pulls read" if ok else "refused"),
          (r.returncode == 0, "chat" in (json.loads(r.stdout)["pulls"] if r.returncode == 0 else [])), (ok, ok))

# ── a run, from production's state ───────────────────────────────────────────────────────────────────────────────
reset()
teams_before = {t["name"]: t["id"] for t in fixture()["teams"].values()}
rc, out = run()
s, v = fstate(), kv()
held, new = (bot_tokens(s) + [MISSING, MISSING])[:2]
check("a run: passes", (rc, tail(out) if rc else ""), (0, ""))
check("a run: the reader no admin; argocd-read code READ on infra and platform (what Applications clone), "
      "argocd-pulls code and pull requests READ on chat and monitor (the PR generator's) - derived from infra's manifests, "
      "nothing else, each holding the reader alone; the same teams, none made again",
      (scope_view(s), {t["name"]: t["id"] for t in s["state"]["teams"].values()}), (WANT_SCOPE, teams_before))
check("a run: one new token on the reader, read:repository alone, named argocd-reader-<UTC time>, minted as the reader; "
      "the one Vault and ten held kept",
      ([t["id"] for t in bot_tokens(s)][:1], [(t["scopes"], bool(re.match(r"^argocd-reader-\d{8}T\d{6}$", t["name"])))
                                              for t in bot_tokens(s)[1:]],
       sorted({str(e["auth"]) for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")})),
      ([10], [(["read:repository"], True)], [str(["basic", BOT])]))
check("a run: proven - infra's and platform's branches read, chat's and monitor's pull requests listed and each "
      "one read by its number (the stale-PR sweeper's call), with the token",
      sorted("/".join(e["path"].split("/")[5:]) for e in s["log"] if e["auth"] and e["auth"][0] == "token"
             and re.search(r"/(branches|pulls|pulls/\d+)$", e["path"])),
      ["chat/pulls", "chat/pulls/6", "infra/branches", "monitor/pulls", "monitor/pulls/5", "platform/branches"])
check("a run: derived from infra's main as fetched (its commit said), equal to the committed list; the scratch "
      "copy gone", (f"infra {INFRA_COMMIT}" in flat(out),
                    [x for x in os.listdir(os.path.join(ROOT, ".copy")) if x.startswith("argocd-repos.")]
                    if os.path.isdir(os.path.join(ROOT, ".copy")) else []), (True, []))
check("a run: Vault argocd/forgejo-readonly holds the new token and the username (its other property kept), one write "
      "with the version read (cas 2), the run says v2 -> v3",
      (dv(v), [w["cas"] for w in v["writes"]], "argocd/forgejo-readonly v2 -> v3" in flat(out)),
      ({"data": {"token": new["sha1"], "username": BOT, "kept": "keep-me"}, "version": 3}, [2], True))
check("a run: ten read alone (get)", sorted(set(kubectl_calls())),
      ["get externalsecret -n argocd", "get secret -n argocd"])
check("a run: Argo CD's credentials for the Forgejo host on ten said, by username",
      shows("Argo CD's Forgejo credentials on ten: forgejo-repo-creds argocd-reader", out), True)

time.sleep(1.1)
rc, out = run()
s2, v2 = fstate(), kv()
toks2 = bot_tokens(s2) or [MISSING]
check("rerun: the account and teams as they were (same teams); the token ten holds and the first run's (Vault held "
      "it) kept, a new one in Vault",
      (rc, scope_view(s2), {t["name"]: t["id"] for t in s2["state"]["teams"].values()}, [t["id"] for t in toks2[:-1]],
       (dv(v2)["data"] or {}).get("token") == toks2[-1]["sha1"]),
      (0, WANT_SCOPE, teams_before, [held["id"], new["id"]], True))

# hours later: the tokens over 3 h old that Vault does not hold deleted - unless ten holds them; ten unread or not
# Ready: none
st = copy.deepcopy(s2["state"])
for t in st["tokens"].values():
    if t["user"] == BOT:
        t["name"] = re.sub(r"\d{8}T\d{6}$", stamp(4), t["name"])
st["seq"] += 1
# 2 h 30 min old: the cases after it run for minutes under a loaded suite - 2.98 h aged past 3 h mid-way (as ci-bot's)
young = {"id": st["seq"], "user": BOT, "name": "argocd-reader-" + stamp(2.5), "sha1": secrets.token_hex(20),
         "scopes": ["read:repository"]}
young["token_last_eight"] = young["sha1"][-8:]
st["tokens"][str(young["id"])] = young
every = [held["id"], new["id"], toks2[-1]["id"], young["id"]]
aged = lambda i: st["tokens"].get(str(i), MISSING)["name"]  # noqa: E731
for label, k8s, want_left, words in (
        ("ten on Vault's token (one under 3 h kept)",
         {"readonly": toks2[-1]["sha1"], "creds": {"forgejo-repo-creds": (BOT, toks2[-1]["sha1"])}},
         [toks2[-1]["id"], young["id"]],
         "reader tokens deleted: " + ", ".join(aged(i) for i in (held["id"], new["id"]))),
        ("ten still holding an older one (External Secrets not synced since)", {},
         [held["id"], toks2[-1]["id"], young["id"]], "reader tokens deleted: " + aged(new["id"])),
        ("ten not read", {"down": True}, every, "reader tokens deleted none - ten not read"),
        ("forgejo-repo-creds-es not Ready", {"ready": {"forgejo-repo-creds-es": "False"}}, every,
         "reader tokens deleted none - argocd not synced (not Ready)")):
    reset(copy.deepcopy(st), {PATH_V: dv(v2)})
    ten(**k8s)
    rc, out = run()
    check(f"a run over 3 h later, {label}: the run passes; {len(want_left)} older token(s) left, said",
          (rc, [t["id"] for t in bot_tokens(fstate())][:len(want_left)], shows(words, out)), (0, want_left, True))

# Vault's token alone keeps a token: another property ending as an old token's (a note, a copy) keeps nothing
reset(copy.deepcopy(st), {PATH_V: {"data": dict(dv(v2)["data"], note="was " + new["sha1"]),
                                   "version": dv(v2)["version"]}})
rc, out = run()
left = [t["id"] for t in bot_tokens(fstate())]
check("a run over 3 h later, Vault holding the old token in another property than token: deleted all the same (Vault's "
      "token kept)", (rc, new["id"] in left, toks2[-1]["id"] in left), (0, False, True))

st2 = copy.deepcopy(s2["state"])
st2["users"][BOT]["is_admin"] = True
reset(st2, {PATH_V: dv(v2)})
rc, out = run()
check("drift: a reader made admin by hand is made a user again, the run passes", (rc, scope_view(fstate())),
      (0, WANT_SCOPE))
