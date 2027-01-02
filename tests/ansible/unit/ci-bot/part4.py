# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# ── Vault: a sealed one refuses; a first install ─────────────────────────────────────────────────────────────────
reset()
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "error": "Vault is sealed"})
rc, out = run()
check("Vault sealed: fails before any token is minted (none asked for), nothing written",
      (rc != 0, mints(fstate()), kv()["writes"]), (True, [], []))
# a Forgejo with no bot yet, Vault's path missing, the cluster's Secrets holding none of its tokens
reset(fixture(bot=False), kv={})
ten(secret={}, pull={})
rc, out = run()
s6, v6 = fstate(), kv()
check("a first install: the bot made, no admin, its two teams made with their scope, each holding it alone; what it "
      "can do: push on infra alone, admin nowhere",
      (rc, tail(out) if rc else "", scope_view(s6), bot_rights(s6["state"])), (0, "", WANT_SCOPE, (["infra"], [])))
check("a first install: four tokens on the bot, each its scope alone, minted as the bot",
      (kinds(bot_tokens(s6)),
       sorted({str(e["auth"]) for e in s6["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")})),
      (WANT_KINDS, [str(["basic", BOT])]))
check("a first install (Vault's path missing): the four and the bot's name written create-only (cas 0)",
      (dv(v6)["data"], [w["cas"] for w in v6["writes"]], "Vault versions v0 -> v1" in flat(out)),
      (vault_expect(bot_tokens(s6), rest={}), [0], True))

# ── no preview ───────────────────────────────────────────────────────────────────────────────────────────────────
reset()
rc, out = run("--check")
check("--check: refused, nothing changed", (rc != 0, "no check mode" in out,
                                            [e["method"] for e in fstate()["log"] if e["method"] != "GET"],
                                            kv()["writes"]), (True, True, [], []))
check("  ... ten not read either", kubectl_calls(), [])

# ── seed-vault-secrets.yml's woodpecker-ci: Vault's CI bot properties kept, .env's never over them ───────────────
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
check("seed: its woodpecker-ci read and two writes found; none of the bot's tokens required from .env",
      (len(pick), [x for x in required if x.startswith("WOODPECKER_") and x.endswith("_TOKEN")]), (3, []))
SEED_PLAY = os.path.join(W, "seed.yml")
yaml.safe_dump([{"name": "seed-vault-secrets' woodpecker-ci tasks", "hosts": "localhost", "connection": "local",
                 "gather_facts": False,
                 "vars": {"vault_prefix": "schnappy", "vault_addr": f"http://127.0.0.1:{VP}",
                          "vault_token_value": VAULT_TOKEN,
                          "woodpecker_ci_addresses": seed["vars"]["woodpecker_ci_addresses"]},
                 "tasks": pick}], open(SEED_PLAY, "w"), sort_keys=False)
BOTV = {"infra_repo_token": "bot-infra-0000", "clone_token": "bot-clone-0000", "registry_user": BOT,
        "registry_token": "bot-registry-0000", "pull_token": "bot-pull-0000"}
SEED_ENV = {"SONARQUBE_TOKEN": "sonar-new", "NVD_API_KEY": "nvd", "PROMETHEUS_AUTH_TOKEN": "prom"}
SEED_OUT = {"sonar_token": "sonar-new", "sonar_host_url": "https://sonar.pmon.dev", "nexus_url": "https://nexus.pmon.dev",
            "nexus_npm_registry": "https://nexus.pmon.dev/repository/npm-public/", "nvd_api_key": "nvd",
            "prometheus_auth_token": "prom", "nexus_deploy_user": "ci-deploy"}
# the bot's five as a .env may name them
ENV_FIVE = {"WOODPECKER_INFRA_REPO_TOKEN": "env-infra-0000", "WOODPECKER_CLONE_TOKEN": "env-clone-0000",
            "WOODPECKER_REGISTRY_USER": "env-user", "WOODPECKER_REGISTRY_TOKEN": "env-registry-0000",
            "WOODPECKER_PULL_TOKEN": "env-pull-0000"}



def wci(state):
    """Vault's woodpecker-ci data in a fake Vault state, None where the path is missing."""
    return state["kv"].get("schnappy/woodpecker-ci", {}).get("data")

def seed_run(kvs, env, *args):
    vault("POST", "/_reset", kvs)
    r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY, *args], capture_output=True, text=True, cwd=W,
                       env=dict(ENV, **env))
    return r.returncode, kv(), r.stdout + r.stderr


rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV, custom_extra="keep-me", sonar_token="old"),
                                                      "version": 7}}, dict(SEED_ENV, **ENV_FIVE))
check("seed: Vault's CI bot five kept over .env's, and its sonar_token (SonarQube's setup Job writes it there "
      "alone) over .env's; .env's other properties written; one it does not know kept; written with the version read (cas 7)",
      (rc, wci(after), [w["cas"] for w in after["writes"]]),
      (0, dict(SEED_OUT, custom_extra="keep-me", sonar_token="old", **BOTV), [7]))
rc, after, out = seed_run({}, dict(SEED_ENV, **{k: "vagrant-" + k for k in ENV_FIVE}))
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
rc, after, out = seed_run({"schnappy/woodpecker-ci": {"data": dict(BOTV), "version": 2}}, SEED_ENV)
check("seed: Vault's five kept when .env has none of them", (rc, wci(after)),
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
                   env=dict(ENV, **SEED_ENV, **ENV_FIVE))
check("seed: a sealed Vault fails the seed at its read - nothing written over the bot's tokens",
      (r.returncode != 0, "Read the woodpecker-ci secret" in failed_at(r.stdout), kv()["writes"],
       kv()["kv"]["schnappy/woodpecker-ci"]["data"]), (True, True, [], BOTV))
vault("POST", "/_reset", {"schnappy/woodpecker-ci": {"data": dict(BOTV), "version": 2}})
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "bump": True})
r = subprocess.run([AP, "-i", "localhost,", SEED_PLAY], capture_output=True, text=True, cwd=W,
                   env=dict(ENV, **SEED_ENV, **ENV_FIVE))
check("seed: someone writes Vault between its read and its write - the version read refuses it, theirs kept",
      (r.returncode != 0, dv(kv())), (True, {"data": dict(BOTV, someone="else"), "version": 3}))
