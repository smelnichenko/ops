# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
# Part 1 alone was still the suite's longest harness (~30 playbook runs, 930 s of the unit step's 945 in CI): its
# failures after the mint run here, from the state they read - production's first run and a rerun, made again.
reset()
rc, out = run()
check("failures' setup: the first run passes", (rc, tail(out) if rc else ""), (0, ""))
time.sleep(1.1)
rc, out = run()
s2, v2 = fstate(), kv()
toks2 = bot_tokens(s2) or [MISSING]
check("failures' setup: the rerun passes, the reader holding two tokens", (rc, tail(out) if rc else "", len(toks2)),
      (0, "", 2))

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
