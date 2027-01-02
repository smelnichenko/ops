# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# ── a failure after a mint, each from production's state: the new tokens deleted again, Vault unchanged ───────────
for label, fault in (
        ("the second token's mint fails", {"method": "POST", "path": "/users/woodpecker-ci/tokens$", "status": 500,
                                           "nth": 2}),
        ("Forgejo makes a token with more scope than asked (all)",
         {"method": "POST", "path": "/users/woodpecker-ci/tokens$", "scopes": ["all"], "nth": 3}),
        ("the registry refuses the push (the upload)",
         {"method": "POST", "path": "^/v2/.+/blobs/uploads/$", "status": 401}),
        ("the pull token can push (the registry starts its upload)",
         {"method": "POST", "path": "^/v2/.+/blobs/uploads/$", "status": 202, "nth": 2}),
        ("the pull token reads no manifest", {"method": "GET", "path": "^/v2/.+/manifests/", "status": 404}),
):
    reset()
    forgejo("POST", "/_fail", fault)
    rc, out = run()
    s5, v5 = fstate(), kv()
    check(f"failure: {label} - fails, said; this run's tokens deleted again (the bot's as before), Vault "
          + "unchanged",
          (rc != 0, "this run's new tokens deleted again" in flat(out), [t["sha1"] for t in bot_tokens(s5)], dv(v5)),
          (True, True, [HELD[kind] for kind, _ in WANT_KINDS], VAULT_FIXTURE["schnappy/woodpecker-ci"]))
