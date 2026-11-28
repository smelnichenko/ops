# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
# the refusals, from the state they read: production's first run and a rerun, made again (part 1 was still the
# suite's longest harness)
reset()
rc, out = run()
check("refusals' setup: the first run passes", (rc, tail(out) if rc else ""), (0, ""))
time.sleep(1.1)
rc, out = run()
s2, v2 = fstate(), kv()
check("refusals' setup: the rerun passes", (rc, tail(out) if rc else ""), (0, ""))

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
# infra naming another org's repository on the host - an infra of its own (this case read part 1's derivation fixture
# before the parts ran apart)
d = os.path.join(W, "infra-other-org")
infra_fixture(d, {"o.yaml": [{"apiVersion": "argoproj.io/v1alpha1", "kind": "Application", "metadata": {"name": "o"},
                              "spec": {"source": {"repoURL": "https://git.pmon.dev/other/x.git"}}}]})
write_vars(d)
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

seed = yaml.safe_load(open(SEED))[0]
flat_tasks = []


def walk(ts):
    for t in ts or []:
        flat_tasks.append(t)
        for k in ("block", "rescue", "always"):
            walk(t.get(k))


walk(seed["tasks"])
pick = [t for t in flat_tasks if t.get("name") in ("Read argocd/forgejo-readonly (its token is setup-argocd-reader's)",
                                                   "Seed argocd/forgejo-readonly token")]
required = next(t for t in flat_tasks if "Validate required env-sourced" in (t.get("name") or ""))["loop"]
check("seed: its argocd/forgejo-readonly read and write found; .env's FORGEJO_READONLY_TOKEN no longer required",
      (len(pick), "FORGEJO_READONLY_TOKEN" in required), (2, False))
SEED_PLAY = os.path.join(W, "seed.yml")
yaml.safe_dump([{"name": "seed's argocd/forgejo-readonly", "hosts": "localhost", "connection": "local",
                 "gather_facts": False, "vars": {"vault_addr": f"http://127.0.0.1:{VP}", "vault_token_value": VAULT_TOKEN},
                 "tasks": pick}], open(SEED_PLAY, "w"), sort_keys=False)


def seed_run(kvs, env):
    vault("POST", "/_reset", kvs)
    r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY], capture_output=True, text=True, cwd=W, env=dict(ENV, **env))
    return r.returncode, kv()


BOTV = {"token": "reader-token-0000", "username": BOT, "retire_last_eight": "aaaaaaaa"}
rc, after = seed_run({PATH_V: {"data": dict(BOTV), "version": 4}}, ENVR)
check("seed: Vault's token, username and record kept over .env's old admin token, written with the version read",
      (rc, dv(after), [w["cas"] for w in after["writes"]]), (0, {"data": BOTV, "version": 5}, [4]))
rc, after = seed_run({}, {"FORGEJO_READONLY_TOKEN": "vagrant-not-a-token"})
check("seed: a first install takes the token from .env (the Vagrant copy's placeholder)",
      (rc, dv(after)["data"], [w["cas"] for w in after["writes"]]), (0, {"token": "vagrant-not-a-token"}, [0]))
vault("POST", "/_reset", {PATH_V: {"data": dict(BOTV), "version": 4}})
vault("POST", "/_fail", {"method": "GET", "path": "forgejo-readonly", "status": 503, "error": "Vault is sealed"})
r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY], capture_output=True, text=True, cwd=W, env=dict(ENV, **ENVR))
check("seed: a sealed Vault fails the seed - nothing written over the reader's token",
      (r.returncode != 0, kv()["writes"], dv(kv())["data"]), (True, [], BOTV))

# ── setup-argocd no longer mints on the admin ────────────────────────────────────────────────────────────────────
SA = yaml.safe_load(open(os.path.join(ROOT, "deploy/ansible/playbooks/setup-argocd.yml")))
sa_text = yaml.safe_dump(SA)
creds = [t for p in SA for t in (p.get("tasks") or []) if "forgejo-repo-creds" in yaml.safe_dump(t)]
check("setup-argocd: no token minted or listed on Forgejo, no admin credential in Argo CD's repo-creds (its url alone)",
      ("/tokens" in sa_text, [sorted((t.get("kubernetes.core.k8s") or {}).get("definition", {}).get("stringData", {}))
                              for t in creds]), (False, [["type", "url"]]))

# ── setup-argocd: the repo-creds credentials where missing (a rebuild - Argo CD installs External Secrets itself) ──
REPO_PLAY = os.path.join(W, "repo-creds.yml")
yaml.safe_dump([{"name": "setup-argocd's repo-creds tasks", "hosts": "target", "gather_facts": False,
                 "tasks": [{"name": "tasks/argocd-repo-creds.yml", "ansible.builtin.include_tasks":
                            os.path.join(ROOT, "deploy/ansible/playbooks/tasks/argocd-repo-creds.yml")}]}],
               open(REPO_PLAY, "w"), sort_keys=False)
# the reader as task deploy:argocd-reader makes it: its account, its teams, its token in Vault
reset()
rc0, out0 = run()
READER_TOKEN = (dv(kv())["data"] or {}).get("token", "none")
READER_STATE = copy.deepcopy(fstate()["state"])
READER_KV = {PATH_V: copy.deepcopy(dv(kv()))}


def repo_reset(creds=("", ""), kvs=None):
    forgejo("POST", "/_reset", copy.deepcopy(READER_STATE))
    vault("POST", "/_reset", copy.deepcopy(kvs or READER_KV))
    ten(creds={"forgejo-repo-creds": creds})
    open(os.path.join(W, "kubectl.log"), "w").close()


def infra_read_with_token():
    return [e["path"] for e in fstate()["log"] if e["auth"] == ["token", BOT] and e["path"].endswith("/repos/schnappy/infra")]


repo_reset()
rc, out = run(play=REPO_PLAY)
sec = json.load(open(K8S))["secrets"]["forgejo-repo-creds"]
check("setup-argocd on a rebuild (forgejo-repo-creds without credentials): argocd-reader and its token from Vault (read "
      "on the Pi holding the VIP), proven first (infra read with it from ten), patched in on kubectl's stdin; its url "
      "and type kept",
      (rc0, rc, sec["username"], sec["password"] == READER_TOKEN, sec["url"], sec["type"],
       "patch secret -n argocd" in kubectl_calls(), len(infra_read_with_token())),
      (0, 0, BOT, True, "https://git.pmon.dev", "git", True, 1))
open(os.path.join(W, "kubectl.log"), "w").close()
rc, out = run(play=REPO_PLAY)
check("setup-argocd again (credentials there): left alone - no patch", (rc, "patch secret -n argocd" in kubectl_calls(),
                                                                       json.load(open(K8S))["secrets"]["forgejo-repo-creds"] == sec),
      (0, False, True))
repo_reset(creds=("forgejo_admin", ""))
rc, out = run(play=REPO_PLAY)
sec = json.load(open(K8S))["secrets"]["forgejo-repo-creds"]
check("setup-argocd with a half-filled forgejo-repo-creds (a username, no password): argocd-reader's credentials patched in",
      (rc, sec["username"], sec["password"] == READER_TOKEN), (0, BOT, True))
repo_reset(kvs={PATH_V: {"data": {"token": READONLY}, "version": 1}})
rc, out = run(play=REPO_PLAY)
check("setup-argocd on a rebuild with no argocd-reader in Vault: refused, said - the Secret left as it is",
      (rc != 0, "run task deploy:argocd-reader first" in flat(out), "patch secret -n argocd" in kubectl_calls()),
      (True, True, False))
repo_reset(kvs={PATH_V: {"data": {"token": "f" * 40, "username": BOT}, "version": 1}})
rc, out = run(play=REPO_PLAY)
check("setup-argocd with Vault holding a token Forgejo does not know (deleted, a restored Vault): refused before the "
      "patch, said - the Secret left as it is",
      (rc != 0, "does not read schnappy/infra" in flat(out) and "run task deploy:argocd-reader" in flat(out),
       "patch secret -n argocd" in kubectl_calls()), (True, True, False))
repo_reset()
rc, out = run("-e", "reader_user=another-reader", play=REPO_PLAY)
check("setup-argocd with reader_user another account than Vault's: refused (the reader's name is reader_user's, not "
      "a literal) - no patch", (rc != 0, "patch secret -n argocd" in kubectl_calls()), (True, False))
# the VIP on pi2, Vault's root token on pi2 alone (pi1 has no file at that path): the patch works through pi2
vip_on("pi2")
os.makedirs(os.path.join(W, "pi2", "vault"), exist_ok=True)
open(os.path.join(W, "pi2", "vault", "root-token"), "w").write(VAULT_TOKEN + "\n")
write_vars(root_token="vault/root-token")
repo_reset()
rc, out = run(play=REPO_PLAY)
sec = json.load(open(K8S))["secrets"]["forgejo-repo-creds"]
check("setup-argocd with pi2 holding the VIP, Vault's root token on pi2 alone: read there - the patch made",
      (rc, tail(out) if rc else "", sec["username"], sec["password"] == READER_TOKEN), (0, "", BOT, True))
vip_on("pi1")
write_vars()
SA_TASKS = [t for p_ in SA for t in (p_.get("tasks") or [])]
inc = [i for i, t in enumerate(SA_TASKS) if str(t.get("ansible.builtin.include_tasks", "")).endswith("argocd-repo-creds.yml")]
url_only = [i for i, t in enumerate(SA_TASKS) if t.get("name") == "The repo-creds Secret Argo CD reads Forgejo with (its url)"]
check("setup-argocd runs the repo-creds tasks once, right after it writes the Secret's url, never in check mode",
      (len(inc), inc[0] - url_only[0] if inc and url_only else None,
       SA_TASKS[inc[0]].get("when") if inc else None), (1, 1, "not ansible_check_mode"))

# ── the Vagrant copy: the reader after the mirror, before setup-argocd, with the copy's committed list ─────────────
TF = yaml.safe_load(open(os.path.join(ROOT, "Taskfile.yml")))["tasks"]["test:copy:argo"]["cmds"]
tf = [c["cmd"] if isinstance(c, dict) and "cmd" in c else str(c) for c in TF]
at = lambda pat: next((i for i, c in enumerate(tf) if pat in c), -1)  # noqa: E731
mirror, reader, argocd = at("vagrant-gitops-mirror.py"), at("playbooks/setup-argocd-reader.yml"), at(
    "playbooks/setup-argocd.yml")
VAG = yaml.safe_load(open(os.path.join(ROOT, "tests/ansible/copy/vagrant-argocd-reader-repos.yml")))
check("the Vagrant copy's build (test:copy:argo): the reader on the copy's inventory after the mirror and before "
      "setup-argocd, judged by the copy's committed list (infra, platform - no PR-env generator there)",
      (0 <= mirror < reader < argocd, "-i inventory/vagrant.yml" in tf[reader] if reader >= 0 else None,
       "reader_repos_file=../../../tests/ansible/copy/vagrant-argocd-reader-repos.yml" in tf[reader]
       if reader >= 0 else None, VAG),
      (True, True, True, {"argocd_reader_code": ["infra", "platform"], "argocd_reader_pulls": []}))
# every build of a cluster from nothing runs setup-argocd only after the reader (its repo-creds credentials come from
# Vault's reader token) - the Vagrant ones after the mirror (the reader derives from infra's main there), as the copy's
TASKS = yaml.safe_load(open(os.path.join(ROOT, "Taskfile.yml")))["tasks"]
for name in ("test:multi-env", "test:ephemeral-env-clean"):
    tf = [c["cmd"] if isinstance(c, dict) and "cmd" in c else str(c) for c in TASKS[name]["cmds"]]
    mirror, reader, argocd = at("vagrant-gitops-mirror.py"), at("playbooks/setup-argocd-reader.yml"), at(
        "playbooks/setup-argocd.yml")
    check(f"{name}: the mirror, then the reader on the copy's inventory with the copy's committed list, then "
          "setup-argocd",
          (0 <= mirror < reader < argocd, "-i inventory/vagrant.yml" in tf[reader] if reader >= 0 else None,
           "reader_repos_file=../../../tests/ansible/copy/vagrant-argocd-reader-repos.yml" in tf[reader]
           if reader >= 0 else None), (True, True, True))
tf = [c["cmd"] if isinstance(c, dict) and "cmd" in c else str(c) for c in TASKS["deploy:full"]["cmds"]]
seed, reader, argocd = at("playbooks/seed-vault-secrets.yml"), at("playbooks/setup-argocd-reader.yml"), at(
    "playbooks/setup-argocd.yml")
check("deploy:full: Vault seeded, then the reader on production's inventory, then setup-argocd",
      (0 <= seed < reader < argocd, "-i inventory/production.yml" in tf[reader] if reader >= 0 else None),
      (True, True))

# ── nothing fenced run; no command but ten's reads and the derivation ─────────────────────────────────────────────
