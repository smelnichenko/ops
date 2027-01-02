# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
# ── Vault sealed; a first install; no preview ────────────────────────────────────────────────────────────────────
reset()
vault("POST", "/_fail", {"method": "GET", "path": "forgejo-readonly", "status": 503, "error": "Vault is sealed"})
rc, out = run()
check("Vault sealed: fails before a token is minted, nothing written", (rc != 0, mints(fstate()), kv()["writes"]),
      (True, [], []))
# a Forgejo with no reader yet, Vault's path missing, no Argo CD on ten yet (the reader comes before it)
reset(fixture(reader=False), kv={})
ten(argocd=False)
rc, out = run()
s, v = fstate(), kv()
toks = bot_tokens(s) or [MISSING]
check("a first install: the reader made, no admin, its two teams made with their scope, each holding it alone",
      (rc, tail(out) if rc else "", scope_view(s)), (0, "", WANT_SCOPE))
check("a first install: one token on the reader, read:repository alone, minted as the reader",
      ([t["scopes"] for t in toks],
       sorted({str(e["auth"]) for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")})),
      ([["read:repository"]], [str(["basic", BOT])]))
check("a first install: Vault's path written create-only (cas 0) - the token and the username; ten not read, said",
      ([w["cas"] for w in v["writes"]], dv(v)["data"], shows("reader tokens deleted none - ten not read", out)),
      ([0], {"token": toks[0]["sha1"], "username": BOT}, True))
reset()
rc, out = run("--check")
check("--check: refused, nothing changed", (rc != 0, "no check mode" in out,
                                            [e["method"] for e in fstate()["log"] if e["method"] != "GET"],
                                            kv()["writes"]), (True, True, [], []))
