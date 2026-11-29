# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# the Vault write and its read-back failing, from the state they read: production's first run and two more, made again
s3, v3 = three_runs()
toks3 = bot_tokens(s3)
check("setup: the bot holds the three runs' tokens", len(toks3), 3 * K)
V3 = dv(v3)["data"]
VAULT6 = {"schnappy/woodpecker-ci": {"data": V3, "version": 6}}

# ── the Vault write itself failing (its answer may come late - the write may still land): none deleted ──────────
WRITE_FAILED = "the Vault write itself failed"
for label, faults, want_vault in (
        ("someone writes Vault between the read and the write (the version read refuses this write)",
         [{"method": "GET", "path": "woodpecker-ci", "bump": True}], lambda new: {"data": dict(V3, someone="else"),
                                                                                  "version": 7}),
        ("the write applied, its answer lost", [{"method": "POST", "path": "woodpecker-ci", "lose": True}],
         lambda new: {"data": vault_expect(new, rest=VAULT_REST), "version": 7}),
        ("the write refused (500)", [{"method": "POST", "path": "woodpecker-ci", "status": 500}],
         lambda new: {"data": V3, "version": 6})):
    reset(copy.deepcopy(s3["state"]), copy.deepcopy(VAULT6))
    for f in faults:
        vault("POST", "/_fail", f)
    rc, out = run()
    s11, v11 = fstate(), kv()
    new = bot_tokens(s11)[len(toks3):]
    check(f"the Vault write failing - {label}: fails, saying so; none of this run's tokens deleted (left for a later "
          "run past the 3 h)",
          (rc != 0, WRITE_FAILED in flat(out), kinds(new), dv(v11)), (True, True, WANT_KINDS, want_vault(new)))

# ── the write answered done but not applied: the read-back refuses; Vault read again, holding none - deleted again
reset(copy.deepcopy(s3["state"]), copy.deepcopy(VAULT6))
vault("POST", "/_fail", {"method": "POST", "path": "woodpecker-ci", "drop": True})
rc, out = run()
check("the Vault write answered done but not applied: the read-back refuses; this run's tokens deleted again, Vault "
      "unchanged",
      (rc != 0, "REFUSED at 'Vault holds this run's tokens'" in flat(out)
       and "this run's new tokens deleted again" in flat(out), [t["id"] for t in bot_tokens(fstate())], dv(kv())),
      (True, True, [t["id"] for t in toks3], {"data": V3, "version": 6}))

# ── a failure after the write (its read-back): Vault read again - holding this run's tokens, or unread: none deleted
reset(copy.deepcopy(s3["state"]), copy.deepcopy(VAULT6))
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 2, "error": "Vault is sealed"})
rc, out = run()
s11, v11 = fstate(), kv()
new = bot_tokens(s11)[len(toks3):]
check("the read-back after the write failing, Vault then read again holding this run's tokens: fails, saying so - "
      "none deleted (CI may already get them)",
      (rc != 0, "Vault holds this run's tokens" in flat(out), kinds(new), dv(v11)),
      (True, True, WANT_KINDS, {"data": vault_expect(new, rest=VAULT_REST), "version": 7}))
reset(copy.deepcopy(s3["state"]), copy.deepcopy(VAULT6))
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 2, "error": "Vault is sealed"})
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 3, "error": "Vault is sealed"})
rc, out = run()
check("the read-back failing and Vault unreadable after it: fails, saying so - none deleted (whether Vault holds "
      "them is not known)",
      (rc != 0, "Vault not read after the write" in flat(out), len(bot_tokens(fstate()))),
      (True, True, len(toks3) + K))
