# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# ── Vault: a sealed one refuses, a missing path is a first install ───────────────────────────────────────────────
reset()
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "error": "Vault is sealed"})
rc, out = run()
check("Vault sealed: fails before any token is minted (none asked for), nothing written",
      (rc != 0, mints(fstate()), kv()["writes"]), (True, [], []))
reset(kv={})
rc, out = run()
s6, v6 = fstate(), kv()
check("Vault path missing (a first install): the four written create-only (cas 0)",
      (rc, dv(v6)["data"], [w["cas"] for w in v6["writes"]], "Vault versions v0 -> v1" in flat(out)),
      (0, vault_expect(bot_tokens(s6), rest={}), [0], True))

# ── no preview ───────────────────────────────────────────────────────────────────────────────────────────────────
reset()
rc, out = run("--check")
check("--check: refused, nothing changed", (rc != 0, "no check mode" in out, BOT in fstate()["state"]["users"],
                                            kv()["writes"]), (True, True, False, []))
check("  ... ten not read either", kubectl_calls(), [])

# ── retiring the admin's CI tokens ──────────────────────────────────────────────────────────────────────────────
RETIRE_ENV = {"WOODPECKER_INFRA_REPO_TOKEN": ADMIN_INFRA, "WOODPECKER_CLONE_TOKEN": " " + ADMIN_CLONE + " "}
ALL_ADMIN = ["argocd-readonly", "woodpecker-clone", "woodpecker-infra"]
admin_names = lambda s: sorted(t["name"] for t in s["state"]["tokens"].values() if t["user"] == "forgejo_admin")  # noqa


def cluster(ready="True", synced=True):
    """ten's view for retire: woodpecker-ci-secrets-es's Ready, the Secret as External Secrets last wrote it (Vault's
    now, or the admin's - not synced since)."""
    data = dv(kv())["data"] or {}
    secret = ({k: data.get(k, "") for k in ("infra_repo_token", "registry_token", "clone_token")} if synced
              else {"infra_repo_token": ADMIN_INFRA, "clone_token": ADMIN_CLONE})
    ten(ready={"woodpecker/woodpecker-ci-secrets-es": ready}, secret=secret)


reset()
cluster()
rc, out = run("--tags", "retire", env=RETIRE_ENV)
check("retire before the bot's tokens are in Vault: refused, nothing deleted - ten not read after the refusal "
      "(two Pis: pi2 ending its play is no failure)",
      (rc != 0, "REFUSED" in out, admin_names(fstate()), kubectl_calls()), (True, True, ALL_ADMIN, []))
rc, out = run()
st, vv = fstate(), kv()
for label, ready, synced, said in (
        ("the ExternalSecret not Ready", "False", True, "REFUSED: ExternalSecret woodpecker/woodpecker-ci-secrets-es"),
        ("the cluster's Secret not synced since (still the admin's tokens)", "True", False,
         "REFUSED: the cluster's woodpecker-ci-secrets does not hand CI what Vault holds")):
    cluster(ready, synced)
    rc, out = run("--tags", "retire", env=RETIRE_ENV)
    check(f"retire with {label}: refused, said, nothing deleted",
          (rc != 0, said in flat(out), admin_names(fstate())), (True, True, ALL_ADMIN))
cluster()
open(os.path.join(W, "kubectl.log"), "w").close()
rc, out = run("--tags", "retire", env=RETIRE_ENV)
s7 = fstate()
check("retire after setup, the cluster synced: the admin's two CI tokens deleted, its others kept; the bot's tokens, "
      "the account and Vault untouched",
      (rc, admin_names(s7), [t["id"] for t in bot_tokens(s7)], kv() == vv, scope_view(s7)),
      (0, ["argocd-readonly"], [t["id"] for t in bot_tokens(st)], True, WANT_SCOPE))
check("retire read the cluster read-only: the ExternalSecrets and the Secrets, get alone",
      sorted(set(open(os.path.join(W, "kubectl.log")).read().splitlines())), sorted(READ_ON_TEN))
rc, out = run("--tags", "retire", env=RETIRE_ENV)
check("retire again: nothing left to delete - passes", (rc, admin_names(fstate())), (0, ["argocd-readonly"]))
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": vv["kv"]["schnappy/woodpecker-ci"]})
cluster()
rc, out = run("--tags", "retire", env={"WOODPECKER_INFRA_REPO_TOKEN": ADMIN_INFRA})
check("retire with .env naming the infra token alone: the clone token found in Vault's history (v3) - both deleted",
      (rc, admin_names(fstate())), (0, ["argocd-readonly"]))
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": vv["kv"]["schnappy/woodpecker-ci"]})
cluster()
rc, out = run("--tags", "retire")
check("retire with nothing in .env: both found in Vault's history - deleted", (rc, admin_names(fstate())),
      (0, ["argocd-readonly"]))
e = copy.deepcopy(vv["kv"]["schnappy/woodpecker-ci"])
e["data"]["clone_token"] = ADMIN_CLONE
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": e})
cluster()
open(os.path.join(W, "kubectl.log"), "w").close()
rc, out = run("--tags", "retire", env=RETIRE_ENV)
check("retire while Vault still hands CI one of the admin's tokens .env names: refused at once (Vault's read - ten not "
      "even read), said, nothing deleted",
      (rc != 0, "still holds a token of the admin .env names" in flat(out), admin_names(fstate()),
       open(os.path.join(W, "kubectl.log")).read()), (True, True, ALL_ADMIN, ""))
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": e})
cluster()
rc, out = run("--tags", "retire", env={"WOODPECKER_INFRA_REPO_TOKEN": ADMIN_INFRA})
check("retire while Vault hands CI an admin token .env does not name (found in the history): refused, nothing deleted",
      (rc != 0, "still holds a token of the admin (woodpecker-clone)" in flat(out), admin_names(fstate())),
      (True, True, ALL_ADMIN))
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": vv["kv"]["schnappy/woodpecker-ci"]})
cluster()
rc, out = run("--tags", "retire", "--limit", "pis", env=RETIRE_ENV)
check("retire with ten left out (--limit pis - the cluster not read): refused, nothing deleted",
      (rc != 0, "REFUSED: the cluster not read on ten" in flat(out), admin_names(fstate())), (True, True, ALL_ADMIN))
reset(kv={"schnappy/woodpecker-ci": {"data": dict(VAULT_REST), "version": 1}})
cluster()
rc, out = run("--tags", "retire", env=RETIRE_ENV)
check("retire while Vault holds none of the bot's (setup-ci-bot never ran): refused, said, nothing deleted",
      (rc != 0, "run task deploy:ci-bot first" in flat(out), len(admin_names(fstate()))), (True, True, 3))
reset(copy.deepcopy(st["state"]), {"schnappy/woodpecker-ci": {"data": dv(vv)["data"], "version": 1}})
cluster()
rc, out = run("--tags", "retire")
check("retire with nothing in .env nor in Vault's history: refused, nothing deleted",
      (rc != 0, "nothing to retire" in out, admin_names(fstate())), (True, True, ALL_ADMIN))

# ── seed-vault-secrets.yml's woodpecker-ci: Vault's CI bot properties kept, .env's old tokens never over them ────
seed = yaml.safe_load(open(SEED))[0]
flat = []


def walk(ts):
    for t in ts or []:
        flat.append(t)
        for k in ("block", "rescue", "always"):
            walk(t.get(k))


walk(seed["tasks"])
pick = [t for t in flat if t.get("name") in ("Read the woodpecker-ci secret (its CI bot properties are setup-ci-bot's)",
                                             "Seed woodpecker-ci secrets",
                                             "Write the pipelines' addresses alone, every token kept")]
required = next(t for t in flat if "Validate required env-sourced" in (t.get("name") or ""))["loop"]
check("seed: its woodpecker-ci read and two writes found; .env's admin tokens no longer required",
      (len(pick), [x for x in ("WOODPECKER_INFRA_REPO_TOKEN", "WOODPECKER_CLONE_TOKEN") if x in required]), (3, []))
SEED_PLAY = os.path.join(W, "seed.yml")
yaml.safe_dump([{"name": "seed-vault-secrets' woodpecker-ci tasks", "hosts": "localhost", "connection": "local",
                 "gather_facts": False,
                 "vars": {"vault_prefix": "schnappy", "vault_addr": f"http://127.0.0.1:{VP}",
                          "vault_token_value": VAULT_TOKEN,
                          "woodpecker_ci_addresses": seed["vars"]["woodpecker_ci_addresses"]},
                 "tasks": pick}], open(SEED_PLAY, "w"), sort_keys=False)
BOTV = {"infra_repo_token": "bot-infra-0000", "clone_token": "bot-clone-0000", "registry_user": BOT,
        "registry_token": "bot-registry-0000", "pull_token": "bot-pull-0000"}
# no Renovate token in this secret (2026-11-16: monitor's and masi's Renovate runs by hand) - the upgrade cycle's
# (RENOVATE_TOKEN: write on infra, platform and ops; every pipeline can mount this secret) is set here, and never read
SEED_ENV = {"SONARQUBE_TOKEN": "sonar-new", "NVD_API_KEY": "nvd", "PROMETHEUS_AUTH_TOKEN": "prom",
            "RENOVATE_TOKEN": "the-cycles-bot-NEVER", "RENOVATE_GITHUB_TOKEN": "gh-NEVER"}
SEED_OUT = {"sonar_token": "sonar-new", "sonar_host_url": "https://sonar.pmon.dev", "nexus_url": "https://nexus.pmon.dev",
            "nexus_npm_registry": "https://nexus.pmon.dev/repository/npm-public/", "nvd_api_key": "nvd",
            "prometheus_auth_token": "prom", "nexus_deploy_user": "ci-deploy"}
OLD_ENV = {"WOODPECKER_INFRA_REPO_TOKEN": ADMIN_INFRA, "WOODPECKER_CLONE_TOKEN": ADMIN_CLONE,
           "WOODPECKER_REGISTRY_USER": "forgejo_admin", "WOODPECKER_REGISTRY_TOKEN": ADMIN_PW,
           "WOODPECKER_PULL_TOKEN": "an-old-pull-token"}



def wci(state):
    """Vault's woodpecker-ci data in a fake Vault state, None where the path is missing."""
    return state["kv"].get("schnappy/woodpecker-ci", {}).get("data")

def seed_run(kvs, env, *args):
    vault("POST", "/_reset", kvs)
    r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY, *args], capture_output=True, text=True, cwd=W,
                       env=dict(ENV, **env))
    return r.returncode, kv(), r.stdout + r.stderr


rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV, custom_extra="keep-me", sonar_token="old"),
                                                      "version": 7}}, dict(SEED_ENV, **OLD_ENV))
check("seed: Vault's CI bot four kept over .env's old admin values, and its sonar_token (SonarQube's setup Job writes it there "
      "alone) over .env's; .env's other properties written; one it does not know kept; written with the version read (cas 7)",
      (rc, wci(after), [w["cas"] for w in after["writes"]]),
      (0, dict(SEED_OUT, custom_extra="keep-me", sonar_token="old", **BOTV), [7]))
rc, after, out = seed_run({}, dict(SEED_ENV, **{k: "vagrant-" + k for k in OLD_ENV}))
check("seed: a first install (the path missing) takes the CI bot's five from .env where set (the Vagrant copy's "
      "placeholders)",
      (rc, wci(after), [w["cas"] for w in after["writes"]]),
      (0, dict(SEED_OUT, infra_repo_token="vagrant-WOODPECKER_INFRA_REPO_TOKEN",
               clone_token="vagrant-WOODPECKER_CLONE_TOKEN", registry_user="vagrant-WOODPECKER_REGISTRY_USER",
               pull_token="vagrant-WOODPECKER_PULL_TOKEN",
               registry_token="vagrant-WOODPECKER_REGISTRY_TOKEN"), [0]))
rc, after, out = seed_run({}, SEED_ENV)
check("seed: a first install without them in .env leaves them missing (for setup-ci-bot) - never an empty value",
      (rc, wci(after)), (0, SEED_OUT))
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV, renovate_token="the-old-bot-token",
                                                                    renovate_github_token="gh-old"), "version": 4}}, SEED_ENV)
check("seed: a Renovate token a former seed left in Vault dropped (kept over, it stayed readable to every pipeline); "
      "the cycle's own token and GitHub's never written",
      (rc, sorted(k for k in (wci(after) or {}) if k.startswith("renovate")),
       any(x in json.dumps(wci(after) or {}) for x in ("the-cycles-bot-NEVER", "gh-NEVER", "the-old-bot-token"))),
      (0, [], False))
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV), "version": 2}}, SEED_ENV)
check("seed: Vault's four kept when .env has none of them", (rc, wci(after)),
      (0, dict(SEED_OUT, **BOTV)))
# CI's Nexus deploy password: Nexus takes .env's on every setup-nexus run, so Vault follows .env, never the reverse
rc, after, out = seed_run({}, dict(SEED_ENV, NEXUS_CI_DEPLOY_PASSWORD="  deploy-pw-first-0123 "))
check("seed: a first install takes the Nexus deploy password from .env (trimmed), the account's name with it",
      (rc, wci(after)), (0, dict(SEED_OUT, nexus_deploy_password="deploy-pw-first-0123")))
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV, nexus_deploy_password="deploy-pw-old-0123"),
                                                      "version": 5}},
                          dict(SEED_ENV, NEXUS_CI_DEPLOY_PASSWORD="deploy-pw-new-0123"))
check("seed: a changed Nexus deploy password in .env written over Vault's older one (Nexus took .env's)",
      (rc, wci(after), [w["cas"] for w in after["writes"]]),
      (0, dict(SEED_OUT, nexus_deploy_password="deploy-pw-new-0123", **BOTV), [5]))
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV, nexus_deploy_password="deploy-pw-kept-0123"),
                                                      "version": 5}}, dict(SEED_ENV, NEXUS_CI_DEPLOY_PASSWORD="  "))
check("seed: no Nexus deploy password in .env keeps Vault's - never an empty value",
      (rc, wci(after)), (0, dict(SEED_OUT, nexus_deploy_password="deploy-pw-kept-0123", **BOTV)))
# --tags ci-addresses, .env empty: the live tokens are Vault's (SonarQube's setup Job writes its own there alone)
LIVE = dict(BOTV, sonar_token="live-sonar", nvd_api_key="live-nvd", prometheus_auth_token="live-prom",
            custom_extra="keep-me")
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(LIVE, sonar_host_url="https://sonar.pmon.dev",
                                                                   nexus_url=f"http://{VIP}:8081"), "version": 9}},
                          {}, "--tags", "ci-addresses")
check("seed --tags ci-addresses: the addresses written, every token as Vault held it though .env has none; one write, "
      "with the version read (cas 9)",
      (rc, wci(after), [w["cas"] for w in after["writes"]]),
      (0, dict(LIVE, **seed["vars"]["woodpecker_ci_addresses"]), [9]))
rc, after, out = seed_run({}, SEED_ENV, "--tags", "ci-addresses")
check("seed --tags ci-addresses on a first install (no secret yet): fails, nothing written",
      (rc != 0, after["writes"], wci(after)), (True, [], None))


def failed_at(out):
    """The task the run failed at: the last TASK header before its first fatal line."""
    lines = out.splitlines()
    first = next((i for i, x in enumerate(lines) if x.startswith(("fatal:", "failed:"))), len(lines))
    return next((x for x in reversed(lines[:first]) if x.startswith("TASK [")), "")


vault("POST", "/_reset", {"schnappy/woodpecker-ci": {"data": dict(BOTV), "version": 2}})
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "error": "Vault is sealed"})
r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY], capture_output=True, text=True, cwd=W,
                   env=dict(ENV, **SEED_ENV, **OLD_ENV))
check("seed: a sealed Vault fails the seed at its read - nothing written over the bot's tokens",
      (r.returncode != 0, "Read the woodpecker-ci secret" in failed_at(r.stdout), kv()["writes"],
       kv()["kv"]["schnappy/woodpecker-ci"]["data"]), (True, True, [], BOTV))
vault("POST", "/_reset", {"schnappy/woodpecker-ci": {"data": dict(BOTV), "version": 2}})
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "bump": True})
r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY], capture_output=True, text=True, cwd=W,
                   env=dict(ENV, **SEED_ENV, **OLD_ENV))
check("seed: someone writes Vault between its read and its write - the version read refuses it, theirs kept",
      (r.returncode != 0, dv(kv())), (True, {"data": dict(BOTV, someone="else"), "version": 3}))

# ── a new environment's pull secret: the CI bot's pull-only token, never the admin ─────────────────────────────────
CE = os.path.join(ROOT, "deploy/ansible/playbooks/create-environment.yml")
blocks = [t["ansible.builtin.blockinfile"]["block"] for t in yaml.safe_load(open(CE))[0]["tasks"]
          if t.get("name") == "Add forgejo-registry secret"]
es = yaml.safe_load(blocks[0].replace("{{ env_ns }}", "schnappy-pr-1").replace("{{ '{{' }}", "{{")
                    .replace("{{ '}}' }}", "}}")) if len(blocks) == 1 else {}
check("create-environment: a new environment's forgejo-registry-es takes woodpecker-ci's registry_user and pull_token "
      "(read:package), nothing of the admin's",
      (len(blocks), [(d["secretKey"], d["remoteRef"]["key"], d["remoteRef"]["property"]) for d in es["spec"]["data"]]
       if es else None, "admin" in (blocks[0] if blocks else "admin")),
      (1, [("registry_user", "secret/data/schnappy/woodpecker-ci", "registry_user"),
           ("registry_token", "secret/data/schnappy/woodpecker-ci", "pull_token")], False))
