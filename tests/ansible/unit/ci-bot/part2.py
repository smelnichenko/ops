# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# its failures after a mint, from the state they read: production's first run and two more, made again
s3, v3 = three_runs()
toks3 = bot_tokens(s3)
check("setup: the bot holds the three runs' tokens", len(toks3), 3 * K)
V3 = dv(v3)["data"]
VAULT6 = {"schnappy/woodpecker-ci": {"data": V3, "version": 6}}

# ── a failure after a mint: the new tokens deleted again, Vault unchanged (or as another writer left it) ───────────
for label, fault, want_vault in (
        ("the second token's mint fails", ("forgejo", {"method": "POST", "path": "/users/woodpecker-ci/tokens$",
                                                        "status": 500, "nth": 2}), {"data": V3, "version": 6}),
        ("Forgejo makes a token with more scope than asked (all)",
         ("forgejo", {"method": "POST", "path": "/users/woodpecker-ci/tokens$", "scopes": ["all"], "nth": 3}),
         {"data": V3, "version": 6}),
        ("the registry refuses the push (the upload)",
         ("forgejo", {"method": "POST", "path": "^/v2/.+/blobs/uploads/$", "status": 401}),
         {"data": V3, "version": 6}),
        ("the pull token can push (the registry starts its upload)",
         ("forgejo", {"method": "POST", "path": "^/v2/.+/blobs/uploads/$", "status": 202, "nth": 2}),
         {"data": V3, "version": 6}),
        ("the pull token reads no manifest",
         ("forgejo", {"method": "GET", "path": "^/v2/.+/manifests/", "status": 404}), {"data": V3, "version": 6}),
):
    reset(copy.deepcopy(s3["state"]), copy.deepcopy(VAULT6))
    (vault if fault[0] == "vault" else forgejo)("POST", "/_fail", fault[1])
    rc, out = run()
    s5, v5 = fstate(), kv()
    check(f"failure: {label} - fails, said; this run's tokens deleted again (the bot's as before), Vault "
          + "unchanged",
          (rc != 0, "this run's new tokens deleted again" in flat(out), [t["id"] for t in bot_tokens(s5)], dv(v5)),
          (True, True, [t["id"] for t in toks3], want_vault))
