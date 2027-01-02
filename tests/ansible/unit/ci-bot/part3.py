# A part of ci-bot's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (ci-bot, -2, -3, -4), so the suite runs the four side by side - in one, its ~45 playbook runs in a row were
# the unit step's critical path (930 s of its 961 in CI, pipeline 1260). Each part resets the fakes it reads.
# the Vault write and its read-back failing, each from production's state
V3 = VAULT_FIXTURE["schnappy/woodpecker-ci"]["data"]

# ── the Vault write itself failing (its answer may come late - the write may still land): none deleted ──────────
WRITE_FAILED = "the Vault write itself failed"
for label, faults, want_vault in (
        ("someone writes Vault between the read and the write (the version read refuses this write)",
         [{"method": "GET", "path": "woodpecker-ci", "bump": True}], lambda new: {"data": dict(V3, someone="else"),
                                                                                  "version": 4}),
        ("the write applied, its answer lost", [{"method": "POST", "path": "woodpecker-ci", "lose": True}],
         lambda new: {"data": vault_expect(new, rest=VAULT_REST), "version": 4}),
        ("the write refused (500)", [{"method": "POST", "path": "woodpecker-ci", "status": 500}],
         lambda new: {"data": V3, "version": 3})):
    reset()
    for f in faults:
        vault("POST", "/_fail", f)
    rc, out = run()
    s11, v11 = fstate(), kv()
    new = bot_tokens(s11)[K:]
    check(f"the Vault write failing - {label}: fails, saying so; none of this run's tokens deleted (left for a later "
          "run past the 3 h)",
          (rc != 0, WRITE_FAILED in flat(out), kinds(new), dv(v11)), (True, True, WANT_KINDS, want_vault(new)))

# ── the write answered done but not applied: the read-back refuses; Vault read again, holding none - deleted again
reset()
vault("POST", "/_fail", {"method": "POST", "path": "woodpecker-ci", "drop": True})
rc, out = run()
check("the Vault write answered done but not applied: the read-back refuses; this run's tokens deleted again, Vault "
      "unchanged",
      (rc != 0, "REFUSED at 'Vault holds this run's tokens'" in flat(out)
       and "this run's new tokens deleted again" in flat(out), [t["sha1"] for t in bot_tokens(fstate())], dv(kv())),
      (True, True, [HELD[kind] for kind, _ in WANT_KINDS], {"data": V3, "version": 3}))

# ── a failure after the write (its read-back): Vault read again - holding this run's tokens, or unread: none deleted
reset()
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 2, "error": "Vault is sealed"})
rc, out = run()
s11, v11 = fstate(), kv()
new = bot_tokens(s11)[K:]
check("the read-back after the write failing, Vault then read again holding this run's tokens: fails, saying so - "
      "none deleted (CI may already get them)",
      (rc != 0, "Vault holds this run's tokens" in flat(out), kinds(new), dv(v11)),
      (True, True, WANT_KINDS, {"data": vault_expect(new, rest=VAULT_REST), "version": 4}))
reset()
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 2, "error": "Vault is sealed"})
vault("POST", "/_fail", {"method": "GET", "path": "woodpecker-ci", "status": 503, "nth": 3, "error": "Vault is sealed"})
rc, out = run()
check("the read-back failing and Vault unreadable after it: fails, saying so - none deleted (whether Vault holds "
      "them is not known)",
      (rc != 0, "Vault not read after the write" in flat(out), len(bot_tokens(fstate()))),
      (True, True, 2 * K))
