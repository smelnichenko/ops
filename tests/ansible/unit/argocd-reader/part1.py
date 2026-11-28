# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3), so the suite runs the three side by side - one was ~70 playbook runs in a row, the
# unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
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

# ── first run, from production's state today ─────────────────────────────────────────────────────────────────────
reset()
rc, out = run()
s, v = fstate(), kv()
toks = bot_tokens(s) or [MISSING]
check("first run: passes", (rc, tail(out) if rc else ""), (0, ""))
check("first run: the reader no admin; argocd-read code READ on infra and platform (what Applications clone), "
      "argocd-pulls code and pull requests READ on chat and monitor (the PR generator's) - derived from infra's manifests, "
      "nothing else, each holding the reader alone", scope_view(s), WANT_SCOPE)
check("first run: one token on the reader, read:repository alone, named argocd-reader-<UTC time>, minted as the reader",
      ([(t["scopes"], bool(re.match(r"^argocd-reader-\d{8}T\d{6}$", t["name"]))) for t in toks],
       sorted({str(e["auth"]) for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")})),
      ([(["read:repository"], True)], [str(["basic", BOT])]))
check("first run: proven - infra's and platform's branches read, chat's and monitor's pull requests listed and each "
      "one read by its number (the stale-PR sweeper's call), with the token",
      sorted("/".join(e["path"].split("/")[5:]) for e in s["log"] if e["auth"] and e["auth"][0] == "token"
             and re.search(r"/(branches|pulls|pulls/\d+)$", e["path"])),
      ["chat/pulls", "chat/pulls/6", "infra/branches", "monitor/pulls", "monitor/pulls/5", "platform/branches"])
check("first run: derived from infra's main as fetched (its commit said), equal to the committed list; the scratch "
      "copy gone", (f"infra {INFRA_COMMIT}" in flat(out),
                    [x for x in os.listdir(os.path.join(ROOT, ".copy")) if x.startswith("argocd-repos.")]
                    if os.path.isdir(os.path.join(ROOT, ".copy")) else []), (True, []))
check("first run: Vault argocd/forgejo-readonly holds the token and username (its other property kept), what ten "
      "held recorded for retire "
      "(retire_last_eight: the readonly token's, both repo-creds passwords'), one write with the version read (cas 2), "
      "the run says v2 -> v3",
      (dv(v), [w["cas"] for w in v["writes"]], "argocd/forgejo-readonly v2 -> v3" in flat(out)),
      ({"data": {"token": toks[0]["sha1"] if toks else None, "username": BOT, "kept": "keep-me",
                 "retire_last_eight": ",".join(sorted([le(READONLY), le(ADMIN_ARGO)]))},
        "version": 3}, [2], True))
check("first run: the admin's tokens untouched; ten read alone (get), kagent's copy of the token too - "
      "forgejo-repo-creds's last-applied annotation kept (until retire it is the rollback's copy of the admin's "
      "credentials)",
      (admin_names(s), sorted(set(kubectl_calls())), json.load(open(K8S))["annotations"]["forgejo-repo-creds"]),
      (ADMIN_ALL, ["get applications -n argocd", "get externalsecret -n argocd", "get secret -n argocd",
                   "get secret -n kagent"], ["kubectl.kubernetes.io/last-applied-configuration"]))
check("first run: Argo CD's credentials for the Forgejo host on ten said, by username - the admin's not yet the reader's",
      "Argo CD's Forgejo credentials on ten: forgejo-repo-creds forgejo_admin (not the reader - retire refuses" in flat(out),
      True)
first_ids = {t["name"]: t["id"] for t in s["state"]["teams"].values()}

time.sleep(1.1)
rc, out = run()
s2, v2 = fstate(), kv()
toks2 = bot_tokens(s2) or [MISSING]
check("rerun: the account and teams as they were (same teams); the run-1 token kept (Vault held it), a new one in "
      "Vault; retire_last_eight kept",
      (rc, scope_view(s2), {t["name"]: t["id"] for t in s2["state"]["teams"].values()}, [t["id"] for t in toks2],
       (dv(v2)["data"] or {}).get("token") == toks2[-1]["sha1"], (dv(v2)["data"] or {}).get("retire_last_eight")),
      (0, WANT_SCOPE, first_ids, [toks[0]["id"], toks2[-1]["id"]], True, (dv(v)["data"] or {}).get("retire_last_eight")))

# hours later: run 1's token (over 3 h, not in Vault) deleted - unless ten holds it; ten unread or not Ready: none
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
for label, k8s, want_left, words in (
        ("ten not holding it (one under 3 h kept)", {}, [toks2[-1]["id"], young["id"]],
         "reader tokens deleted: " + st["tokens"][str(toks[0]["id"])]["name"]),
        ("ten's forgejo-repo-creds still holding it", {"creds": {"forgejo-repo-creds": (BOT, toks[0]["sha1"])}},
         [toks[0]["id"], toks2[-1]["id"], young["id"]], "reader tokens deleted: none"),
        ("ten not read", {"down": True}, [toks[0]["id"], toks2[-1]["id"], young["id"]],
         "reader tokens deleted none - ten not read"),
        ("forgejo-repo-creds-es not Ready", {"ready": {"forgejo-repo-creds-es": "False"}},
         [toks[0]["id"], toks2[-1]["id"], young["id"]], "reader tokens deleted none - argocd not synced (not Ready)")):
    reset(copy.deepcopy(st), {PATH_V: dv(v2)})
    ten(**k8s)
    rc, out = run()
    check(f"a run over 3 h later, {label}: the run passes; {len(want_left)} older token(s) left, said",
          (rc, [t["id"] for t in bot_tokens(fstate())][:len(want_left)], shows(words, out)), (0, want_left, True))

# Vault's token alone keeps a token: another property ending as an old token's (a note, a copy) keeps nothing
reset(copy.deepcopy(st), {PATH_V: {"data": dict(dv(v2)["data"], note="was " + toks[0]["sha1"]),
                                   "version": dv(v2)["version"]}})
rc, out = run()
left = [t["id"] for t in bot_tokens(fstate())]
check("a run over 3 h later, Vault holding the old token in another property than token: deleted all the same (Vault's "
      "token kept)", (rc, toks[0]["id"] in left, toks2[-1]["id"] in left), (0, False, True))

st2 = copy.deepcopy(s2["state"])
st2["users"][BOT]["is_admin"] = True
reset(st2, {PATH_V: dv(v2)})
rc, out = run()
check("drift: a reader made admin by hand is made a user again, the run passes", (rc, scope_view(fstate())),
      (0, WANT_SCOPE))

# ── refused, nothing minted, Vault not written ───────────────────────────────────────────────────────────────────
for label, edit, said in (
        ("a team of that name with someone else in it (sm in argocd-read)",
         lambda st: next(t for t in st["teams"].values() if t["name"] == "argocd-read")["members"].append("sm"),
         "REFUSED: team schnappy/argocd-read holds sm"),
        ("the reader put in Owners by hand (push and admin everywhere)",
         lambda st: st["teams"]["1"]["members"].append(BOT), "REFUSED: argocd-reader pushes to"),
        ("the reader put in a team writing infra's code (push, no admin)",
         lambda st: st["teams"].update({"7": {"id": 7, "name": "writers", "description": "", "permission": "write",
                                              "units_map": {"repo.code": "write"}, "includes_all_repositories": False,
                                              "can_create_org_repo": False, "members": [BOT], "repos": ["infra"]}}),
         "REFUSED: argocd-reader pushes to schnappy/infra, administers nothing"),
        ("the reader switched off (inactive)", lambda st: st["users"][BOT].update(active=False),
         "REFUSED: argocd-reader is switched off"),
        ("Forgejo answering the reader administers infra, pushing nothing (the admin clause alone)",
         lambda st: forgejo("POST", "/_fail", {"method": "GET", "path": "/repos/schnappy/infra$",
                                               "permissions": {"admin": True, "push": False}}),
         "REFUSED: argocd-reader pushes to nothing, administers schnappy/infra"),
        ("the reader made admin, Forgejo not making it a user again", None, "REFUSED: argocd-reader is argocd-reader, admin True")):
    st2 = copy.deepcopy(s2["state"])
    if edit and "administers infra" not in label:
        edit(st2)
    elif not edit:
        st2["users"][BOT]["is_admin"] = True
    reset(st2, {PATH_V: dv(v2)})
    if edit and "administers infra" in label:
        edit(st2)  # a fault, posted after the reset
    if not edit:
        forgejo("POST", "/_fail", {"method": "PATCH", "path": "/admin/users/argocd-reader$", "ignore": ["admin"]})
    rc, out = run()
    check(f"refused: {label} - said; no token minted, Vault not written",
          (rc != 0, said in flat(out), mints(fstate()), kv()["writes"]), (True, True, [], []))
write_vars(os.path.join(W, "infra-a_repo"))
reset(copy.deepcopy(s2["state"]), {PATH_V: dv(v2)})
rc, out = run()
check("refused: infra names a repository of another org on the host - the derivation fails the run, nothing minted",
      (rc != 0, "not a repository of schnappy" in flat(out), mints(fstate())), (True, True, []))
write_vars()
committed(pulls=("chat",))
reset(copy.deepcopy(s2["state"]), {PATH_V: dv(v2)})
rc, out = run()
check("refused: infra's main derives a repository the committed list lacks (monitor) - said, the commit named, "
      "nothing minted",
      (rc != 0, f"REFUSED: infra main {INFRA_COMMIT} has Argo CD read" in flat(out), mints(fstate())), (True, True, []))
for label, code in (("lacks a repository Applications clone (platform)", ("infra",)),
                    ("names one no Application clones (admin)", ("admin", "infra", "platform"))):
    committed(code=code)
    reset(copy.deepcopy(s2["state"]), {PATH_V: dv(v2)})
    rc, out = run()
    check(f"refused: the committed list {label} - said, nothing minted, Vault not written",
          (rc != 0, f"REFUSED: infra main {INFRA_COMMIT} has Argo CD read" in flat(out), mints(fstate()),
           kv()["writes"]), (True, True, [], []))
committed()
# a working tree edit (uncommitted: another org's repoURL) is no part of main - never read
open(os.path.join(INFRA, "clusters", "production", "argocd", "apps", "wip.yaml"), "w").write(
    "apiVersion: argoproj.io/v1alpha1\nkind: Application\nmetadata: {name: w}\n"
    "spec: {source: {repoURL: 'https://git.pmon.dev/other/x.git'}}\n")
reset(copy.deepcopy(s2["state"]), {PATH_V: dv(v2)})
rc, out = run()
os.remove(os.path.join(INFRA, "clusters", "production", "argocd", "apps", "wip.yaml"))
check("a working-tree edit of infra (uncommitted) is never read - main is: the run passes", (rc, tail(out) if rc else ""),
      (0, ""))

# ── a failure after the mint ─────────────────────────────────────────────────────────────────────────────────────
V2 = dv(v2)
for label, fault, gone, said in (
        ("Forgejo makes the token with more scope than asked", ("forgejo", {"method": "POST",
                                                                            "path": "/users/argocd-reader/tokens$",
                                                                            "scopes": ["all"]}),
         True, "this run's new token deleted again"),
        ("a PR repository's pull requests not listed", ("forgejo", {"method": "GET", "path": "/pulls$", "status": 403}),
         True, "this run's new token deleted again"),
        ("a pull request not read by its number", ("forgejo", {"method": "GET", "path": "/pulls/[0-9]+$",
                                                               "status": 403, "nth": 1}),
         True, "this run's new token deleted again"),
        ("the Vault write refused (someone wrote between the read and the write)",
         ("vault", {"method": "GET", "path": "forgejo-readonly", "bump": True}), False, "the Vault write itself failed"),
        ("the read-back failing, Vault then holding the token", ("vault", {"method": "GET", "path": "forgejo-readonly",
                                                                          "status": 503, "nth": 2}),
         False, "Vault holds this run's token"),
        ("the read-back and the rescue's Vault read both failing (the write landed)",
         ("vault", {"method": "GET", "path": "forgejo-readonly", "status": 503, "nth": 2},
          {"method": "GET", "path": "forgejo-readonly", "status": 503, "nth": 3}),
         False, "whether it holds this run's token is not known: not deleted"),
        ("the mint refused (422: Forgejo made none)", ("forgejo", {"method": "POST", "path": "/users/argocd-reader/tokens$",
                                                                   "status": 422}),
         True, "the mint failed (HTTP 422) - no token made; Vault's argocd/forgejo-readonly unchanged"),
        ("the mint failing with no answer Forgejo made none by (500)",
         ("forgejo", {"method": "POST", "path": "/users/argocd-reader/tokens$", "status": 500}),
         True, "the mint failed (HTTP 500) - whether Forgejo made a token is not known")):
    reset(copy.deepcopy(s2["state"]), {PATH_V: dict(V2)})
    for f in fault[1:]:
        (vault if fault[0] == "vault" else forgejo)("POST", "/_fail", f)
    rc, out = run()
    n = len(bot_tokens(fstate()))
    check(f"failure: {label} - fails, said; this run's token {'deleted again (or none made)' if gone else 'kept'}; "
          "never 'deleted again' for a mint that failed",
          (rc != 0, said in flat(out), n, "the mint failed" in said and "new token deleted again" in flat(out)),
          (True, True, len(toks2) + (0 if gone else 1), False))

# ── Vault sealed, missing; no preview ────────────────────────────────────────────────────────────────────────────
