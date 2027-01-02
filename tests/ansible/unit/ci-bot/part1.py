# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# ── setup-ci-bot.yml: a run, from production's state ─────────────────────────────────────────────────────────────
reset()
first_ids = {t["name"]: t["id"] for t in fixture()["teams"].values()}
rc, out = run()
s, v = fstate(), kv()
held, toks = bot_tokens(s)[:K], bot_tokens(s)[K:]
check("a run: passes", (rc, tail(out) if rc else ""), (0, ""))
check("a run: the bot is no admin (no must-change, may log in) - its teams' scope exactly: ci code+packages write "
      "on infra alone, ci-clone code read on admin chat chess masi, no repository made, each holding the bot alone; the "
      "same teams, none made again",
      (scope_view(s), {t["name"]: t["id"] for t in s["state"]["teams"].values()}), (WANT_SCOPE, first_ids))
check("a run: four new tokens on the bot, each its scope alone (infra write:repository, registry write:package, "
      "clone read:repository, pull read:package), named ci-<use>-<UTC time>; the four Vault and the cluster held kept",
      ([t["sha1"] for t in held], kinds(toks),
       all(re.match(r"^ci-(infra|registry|clone|pull)-\d{8}T\d{6}$", t["name"]) for t in toks)),
      ([HELD[kind] for kind, _ in WANT_KINDS], WANT_KINDS, True))
check("a run: minted as the bot (basic auth), never as the admin",
      sorted({str(e["auth"]) for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")}),
      [str(["basic", BOT])])
check("a run: Vault holds the new tokens and the bot's name, every other property kept as it was, one write with the "
      "version read (cas 3); the run says the versions (v3 -> v4) - v3 is what a rollback goes back to",
      (dv(v), [w["cas"] for w in v["writes"]], "Vault versions v3 -> v4" in flat(out)),
      ({"data": vault_expect(toks), "version": 4}, [3], True))
check("a run: the registry token proven on the registry itself - a bearer from /v2/token, an upload to "
      "schnappy/masi started and cancelled, none left open",
      ([(e["method"], re.sub(r"[0-9a-f]{16}$", "<uuid>", e["path"])) for e in s["log"] if e["path"].startswith("/v2/")],
       s["state"].get("uploads")),
      ([("GET", "/v2/token"), ("POST", "/v2/schnappy/masi/blobs/uploads/"),
        ("DELETE", "/v2/schnappy/masi/blobs/uploads/<uuid>"),
        ("GET", "/v2/token"), ("POST", "/v2/schnappy/masi/blobs/uploads/"), ("GET", "/v2/schnappy/masi/tags/list"),
        ("GET", "/v2/schnappy/masi/manifests/9f8e7d6")], []))
check("a run: the pull token proven pull-only - a bearer from /v2/token, its push (an upload) refused, a manifest of "
      "schnappy/masi read",
      [(e["method"], e["path"].split("/")[-1] or e["path"].split("/")[-2], str(e["auth"])) for e in s["log"]
       if e["path"].startswith("/v2/") and e["auth"] and e["auth"][0] == "token"][-4:],
      [("GET", "token", str(["token", BOT])), ("POST", "uploads", str(["token", BOT])),
       ("GET", "list", str(["token", BOT])), ("GET", "9f8e7d6", str(["token", BOT]))])
check("a run: what the bot can do, as Forgejo computes it from its teams: push on infra alone, admin nowhere",
      bot_rights(s["state"]), (["infra"], []))

# ── reruns: the same account and teams; new tokens; none deleted that the cluster may still hold ─────────────────
time.sleep(1.1)  # a new second: the next run's token names
rc, out = run()
s2, v2 = fstate(), kv()
toks2 = bot_tokens(s2)
check("rerun: passes, the account and the teams as they were (same teams, not made again)",
      (rc, scope_view(s2), {t["name"]: t["id"] for t in s2["state"]["teams"].values()}), (0, WANT_SCOPE, first_ids))
check("rerun: the tokens the cluster holds and the first run's (Vault held them) kept, four new ones, Vault on the new "
      "ones, every other property still kept",
      ([t["id"] for t in toks2[:2 * K]], kinds(toks2[2 * K:]), dv(v2)["data"]),
      ([t["id"] for t in held + toks], WANT_KINDS, vault_expect(toks2[2 * K:])))
time.sleep(1.1)
rc, out = run()
s3, v3 = fstate(), kv()
toks3 = bot_tokens(s3)
check("a third run within 3 h: the first run's tokens kept too - Vault no longer holds them, but External Secrets may "
      "not have synced since (the cluster's Secret may still hand them to CI); account and teams unchanged",
      (rc, [t["id"] for t in toks3[:3 * K]], kinds(toks3[3 * K:]), len(toks3), scope_view(s3),
       dv(v3)["data"] == vault_expect(toks3[3 * K:])),
      (0, [t["id"] for t in toks2], WANT_KINDS, 4 * K, WANT_SCOPE, True))
# hours later, the cluster on Vault's tokens: every earlier token over 3 h old and not in Vault - deleted; the third
# run's over 3 h old but in Vault - kept;
# one 2 h 30 min old, not in Vault - kept (30 min short of the limit: a slow run - CI on 4 busy CPUs - must not age it past
# 3 h before the playbook reads its clock; 2 h 59 min failed ops main 2026-10-27, pipeline 887)
st = copy.deepcopy(s3["state"])
for t in st["tokens"].values():
    if t["user"] == BOT:
        t["name"] = re.sub(r"\d{8}T\d{6}$", stamp(4), t["name"])
st["seq"] += 1
young = {"id": st["seq"], "user": BOT, "name": "ci-infra-" + stamp(2.5), "sha1": secrets.token_hex(20),
         "scopes": ["write:repository"]}
young["token_last_eight"] = young["sha1"][-8:]
st["tokens"][str(young["id"])] = young
last = {t["name"].split("-")[1]: t["sha1"] for t in toks3[3 * K:]}
reset(st, {"schnappy/woodpecker-ci": dv(v3)})
ten(secret={k + "_token": last.get(n, "") for k, n in (("infra_repo", "infra"), ("registry", "registry"),
                                                        ("clone", "clone"))},
    pull={ns: last.get("pull", "") for ns in PULL_NS})
rc, out = run()
s10 = fstate()
aged = {t["id"]: t["name"] for t in st["tokens"].values() if t["user"] == BOT}
check("a run over 3 h later: the tokens over 3 h old neither Vault nor the cluster holds deleted (every earlier one); "
      "those Vault held kept however old (the third run's), one under 3 h old kept; four new; the deleted ones named in "
      "the run's summary",
      (rc, sorted(t["id"] for t in bot_tokens(s10))[:K + 1], len(bot_tokens(s10)),
       all(aged[i] in flat(out) for i in [t["id"] for t in toks3[:3 * K]]) and "bot tokens deleted:" in flat(out)),
      (0, sorted([t["id"] for t in toks3[3 * K:]] + [young["id"]]), 2 * K + 1, True))
check("  ... ten read for it, read only: the ExternalSecrets' Ready, woodpecker-ci-secrets and every namespace's "
      "pull secret (get alone)",
      sorted(set(kubectl_calls())), sorted(READ_ON_TEN))
# held still (External Secrets not synced since): the first run's infra token in woodpecker-ci-secrets, the second
# run's registry token in woodpecker's forgejo-registry, the first run's pull token in schnappy-production's
# (padded: a broken playbook that minted fewer reaches the check below as a failure, not as an IndexError)
pad = toks3 + [{"id": -1, "sha1": "none", "name": "none"}] * (4 * K)
held_infra, held_reg, held_pull = pad[K], pad[2 * K + 1], pad[K + 3]
reset(copy.deepcopy(st), {"schnappy/woodpecker-ci": dv(v3)})
ten(secret={"infra_repo_token": held_infra["sha1"]},
    pull={"woodpecker": held_reg["sha1"], "schnappy-production": held_pull["sha1"]})
rc, out = run()
check("a run over 3 h later with the cluster still holding three old tokens (the first run's infra token in "
      "woodpecker-ci-secrets, the second run's registry token in woodpecker's forgejo-registry, the first run's pull "
      "token in schnappy-production's): those three kept, the others deleted",
      (rc, sorted(t["id"] for t in bot_tokens(fstate()))[:K + 4], len(bot_tokens(fstate()))),
      (0, sorted([held_infra["id"], held_reg["id"], held_pull["id"], young["id"]] + [t["id"] for t in toks3[3 * K:]]),
       2 * K + 4))
for label, k8s, said in (
        ("ten not read (kubectl refused)", {"down": True}, "ten not read"),
        ("an ExternalSecret not Ready (woodpecker's forgejo-registry-es)",
         {"ready": {"woodpecker/forgejo-registry-es": "False"}}, "woodpecker/forgejo-registry-es"),
        ("an ExternalSecret not Ready (schnappy-production's forgejo-registry-es)",
         {"ready": {"schnappy-production/forgejo-registry-es": "False"}}, "schnappy-production/forgejo-registry-es")):
    reset(copy.deepcopy(st), {"schnappy/woodpecker-ci": dv(v3)})
    ten(**k8s)
    rc, out = run()
    check(f"a run over 3 h later with {label}: no bot token deleted, said - the run passes",
          (rc, len(bot_tokens(fstate())), "deleted none" in flat(out) and said in flat(out)),
          (0, len(toks3) + 1 + K, True))
V3 = dv(v3)["data"]
VAULT6 = {"schnappy/woodpecker-ci": {"data": V3, "version": 6}}

# ── drift fixed or refused ──────────────────────────────────────────────────────────────────────────────────────
st = copy.deepcopy(s3["state"])
st["users"][BOT]["is_admin"] = True
st["users"][BOT]["must_change_password"] = True
ci = next(t for t in st["teams"].values() if t["name"] == "ci")
ci["repos"].append("platform")
ci["includes_all_repositories"] = True
ci["can_create_org_repo"] = True
ci["units_map"]["repo.pulls"] = "write"
reset(st, VAULT6)
rc, out = run()
check("drift: a bot made admin by hand is made a user again; a team given another repository, every repository, "
      "repository creation or another unit is put back to its own scope", (rc, scope_view(fstate())), (0, WANT_SCOPE))

for label, edit, said in (
        ("a team of that name with someone else in it (sm in ci)",
         lambda st: next(t for t in st["teams"].values() if t["name"] == "ci")["members"].append("sm"),
         "REFUSED: team schnappy/ci holds sm"),
        ("the bot put in Owners by hand (push and admin everywhere)",
         lambda st: st["teams"]["1"]["members"].append(BOT), "REFUSED: woodpecker-ci pushes to"),
        ("a branch protection on infra (CD's push to main would be refused)",
         lambda st: st["repos"]["infra"].update(protections=[{"branch_name": "main"}]),
         "REFUSED: schnappy/infra has branch protections"),
        ("the bot switched off (inactive) - a kill switch a run must not undo",
         lambda st: st["users"][BOT].update(active=False), "REFUSED: woodpecker-ci is switched off"),
        ("the bot's login prohibited - a kill switch a run must not undo",
         lambda st: st["users"][BOT].update(prohibit_login=True), "REFUSED: woodpecker-ci is switched off")):
    st = copy.deepcopy(s3["state"])
    edit(st)
    reset(st, VAULT6)
    rc, out = run()
    s4, v4 = fstate(), kv()
    check(f"refused: {label} - said; no token minted, Vault not written, ten not read",
          (rc != 0, said in flat(out), mints(s4), v4["writes"], kubectl_calls()), (True, True, [], [], []))
check("  ... and the switched-off bot left as it was (no edit of it)",
      ([e["method"] for e in s4["log"] if e["path"].endswith("/admin/users/" + BOT) and e["method"] != "GET"],
       s4["state"]["users"][BOT]["prohibit_login"]), ([], True))
st = copy.deepcopy(s3["state"])
st["users"][BOT]["active"] = False
reset(st, VAULT6)
rc, out = run("-e", "ci_bot_reactivate=true")
check("the switched-off bot with ci_bot_reactivate=true: switched on again, the run passes",
      (rc, scope_view(fstate())), (0, WANT_SCOPE))

# ── Forgejo not applying a team's units (an edit answered 200, the units left as they were): refused on reading back ──
st = copy.deepcopy(s3["state"])
next(t for t in st["teams"].values() if t["name"] == "ci")["units_map"]["repo.pulls"] = "write"
reset(st, copy.deepcopy(VAULT6))
forgejo("POST", "/_fail", {"method": "PATCH", "path": "^/api/v1/teams/[0-9]+$", "ignore": ["units_map"]})
rc, out = run()
s9 = fstate()
check("a team whose units Forgejo leaves wider than asked: refused on reading it back, said - no token minted, Vault "
      "not written",
      (rc != 0, "REFUSED: team schnappy/ci reads back" in flat(out), mints(s9), kv()["writes"]), (True, True, [], []))

# ── Forgejo leaving the bot an admin (its edit not applied): refused before a team or a token is touched ──────────
st = copy.deepcopy(s3["state"])
st["users"][BOT]["is_admin"] = True
reset(st, copy.deepcopy(VAULT6))
forgejo("POST", "/_fail", {"method": "PATCH", "path": "/admin/users/woodpecker-ci$", "ignore": ["admin"]})
rc, out = run()
s8 = fstate()
check("an admin bot Forgejo will not make a user: refused, said - no team changed, no token minted, Vault not written",
      (rc != 0, "REFUSED: woodpecker-ci is woodpecker-ci, admin True" in flat(out),
       [e["method"] + " " + e["path"] for e in s8["log"] if e["method"] != "GET" and "/admin/users" not in e["path"]],
       kv()["writes"]), (True, True, [], []))
