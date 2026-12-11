# A part of argocd-reader's cases: run by drive.py (exec'd in its globals - its fakes, fixtures and helpers), one part a
# harness (argocd-reader, -2, -3, -4), so the suite runs the four side by side - one was ~70 playbook runs in a row,
# the unit step's whole critical path (~15 min of its 15 in CI, 2026-11-28). Each part resets the fakes it reads.
# ── Vault sealed, missing; no preview ────────────────────────────────────────────────────────────────────────────
reset()
vault("POST", "/_fail", {"method": "GET", "path": "forgejo-readonly", "status": 503, "error": "Vault is sealed"})
rc, out = run()
check("Vault sealed: fails before a token is minted, nothing written", (rc != 0, mints(fstate()), kv()["writes"]),
      (True, [], []))
reset(kv={})
rc, out = run()
check("Vault path missing (a first install): written create-only (cas 0)",
      (rc, [w["cas"] for w in kv()["writes"]], dv(kv())["data"]["username"] if dv(kv())["data"] else None),
      (0, [0], BOT))
reset()
rc, out = run("--check")
check("--check: refused, nothing changed", (rc != 0, "no check mode" in out, BOT in fstate()["state"]["users"],
                                            kv()["writes"]), (True, True, False, []))

# ── retiring the admin's Argo CD tokens ──────────────────────────────────────────────────────────────────────────
SYNCED_ES = {"forgejo-repo-creds-es": "True"}


def synced(token):
    return {"ready": SYNCED_ES, "readonly": token, "kagent": token,
            "creds": {"forgejo-repo-creds": (BOT, token)}}


def annotation():
    return json.load(open(K8S))["annotations"]["forgejo-repo-creds"]


reset()
rc, out = run("--tags", "retire")
check("retire before the reader is in Vault (.env empty): refused, said, nothing deleted",
      (rc != 0, "run task deploy:argocd-reader first" in flat(out), admin_names(fstate())), (True, True, ADMIN_ALL))
rc, out = run()
st, vv = fstate(), kv()
reader_token = (dv(vv)["data"] or {}).get("token", "none")
for label, k8s, said in (
        ("ten still on the admin (the repo-creds not switched)", {"ready": SYNCED_ES},
         "does not hand Argo CD the reader with Vault's token"),
        ("infra's repo-creds ExternalSecret missing", dict(synced(reader_token), ready={}),
         "not all Ready (not: forgejo-repo-creds-es)"),
        ("an Application reading Forgejo in a comparison error",
         dict(synced(reader_token), apps=APPS + [app("site", "https://git.pmon.dev/schnappy/platform.git",
                                                     ["ComparisonError"])]),
         "REFUSED: Applications reading git.pmon.dev in a comparison error: site"),
        ("kagent still holding the admin's readonly token (kagent/kagent-skills-git)", dict(synced(reader_token),
                                                                                           kagent=READONLY),
         "REFUSED: a token of the admin's Vault or ten still holds (readonly)"),
        ("another argocd repository Secret for the Forgejo host on the admin",
         dict(synced(reader_token), repos={"repo-infra": ("forgejo_admin", "y" * 40,
                                                          "https://git.pmon.dev/schnappy/infra.git")}),
         "REFUSED: Argo CD's credentials for git.pmon.dev are not all argocd-reader's: repo-infra forgejo_admin")):
    ten(**k8s)
    rc, out = run("--tags", "retire", env=ENVR)
    check(f"retire with {label}: refused, said, nothing deleted, the last-applied annotation kept",
          (rc != 0, said in flat(out), admin_names(fstate()), annotation()),
          (True, True, ADMIN_ALL, ["kubectl.kubernetes.io/last-applied-configuration"]))
ten(**synced(reader_token))
rc, out = run("--tags", "retire", "--limit", "pis", env=ENVR)
check("retire with ten left out (--limit pis): refused, nothing deleted",
      (rc != 0, "REFUSED: the cluster not read on ten" in flat(out), admin_names(fstate())), (True, True, ADMIN_ALL))
e = copy.deepcopy(vv["kv"][PATH_V])
e["data"]["token"] = READONLY
reset(copy.deepcopy(st["state"]), {PATH_V: e})
ten(**synced(READONLY))
rc, out = run("--tags", "retire", env=ENVR)
check("retire while Vault still hands Argo CD the token .env names: refused, said, nothing deleted",
      (rc != 0, "still holds the token .env names" in flat(out), admin_names(fstate())), (True, True, ADMIN_ALL))
st3 = copy.deepcopy(st["state"])
st3["tokens"]["99"] = {"id": 99, "user": "forgejo_admin", "name": "argocd-20260101T000000", "sha1": "x" * 32 +
                       le(reader_token), "token_last_eight": le(reader_token), "scopes": ["read:repository"]}
reset(st3, {PATH_V: vv["kv"][PATH_V]})
ten(**synced(reader_token))
rc, out = run("--tags", "retire", env=ENVR)
check("retire whose target is one Vault and ten still hold (a token of the admin's with the same last eight): "
      "refused, nothing deleted",
      (rc != 0, "REFUSED: a token of the admin's Vault or ten still holds" in flat(out), len(admin_names(fstate()))),
      (True, True, 4))
reset(copy.deepcopy(st["state"]), {PATH_V: vv["kv"][PATH_V]})
# kagent off (its namespace gone: holds nothing), a repository Secret for another host on someone else's account
ten(**dict(synced(reader_token), kagent=None,
           repos={"gh": ("someone", "z" * 40, "https://github.com/schnappy/infra.git")}))
open(os.path.join(W, "kubectl.log"), "w").close()
rc, out = run("--tags", "retire")
s7 = fstate()
check("retire, ten synced (.env empty; kagent off, a repository Secret for another host): the admin's Argo CD tokens "
      "deleted - the repo-creds' (recorded in Vault), the readonly one (Vault's history), argocd-* (setup-argocd's) - "
      "its others kept; the reader's tokens and Vault untouched; ten read, its one write the last-applied annotation "
      "taken off forgejo-repo-creds (it held the admin's credentials), said",
      (rc, admin_names(s7), [t["id"] for t in bot_tokens(s7)], kv()["writes"], sorted(set(kubectl_calls())),
       annotation(), "last-applied annotation off forgejo-repo-creds" in flat(out)),
      (0, ["woodpecker-push"], [t["id"] for t in bot_tokens(st)], [],
       ["annotate secret -n argocd", "get applications -n argocd", "get externalsecret -n argocd",
        "get secret -n argocd", "get secret -n kagent"], [], True))
rc, out = run("--tags", "retire")
check("retire again: nothing left - passes", (rc, admin_names(fstate())), (0, ["woodpecker-push"]))
ten(**dict(synced(reader_token), annotate_fault="notfound"))
rc, out = run("--tags", "retire")
check("retire with forgejo-repo-creds gone by the annotation's turn (NotFound): passes, said which",
      (rc, "forgejo-repo-creds not found (NotFound) - no annotation to take off" in flat(out)), (0, True))
ten(**dict(synced(reader_token), annotate_fault="forbidden"))
rc, out = run("--tags", "retire")
check("retire whose annotation removal kubectl refuses otherwise (Forbidden): fails, said - never reported taken off",
      (rc != 0, "last-applied annotation NOT taken off forgejo-repo-creds" in flat(out), "(Forbidden)" in out,
       "last-applied annotation off forgejo-repo-creds" in flat(out)), (True, True, True, False))
hist = {"data": {"token": reader_token, "username": BOT, "retire_last_eight": le(ADMIN_ARGO)},
        "version": 5, "history": {"4": {"token": READONLY}}}
hist["history"]["5"] = hist["data"]
reset(copy.deepcopy(st["state"]), {PATH_V: hist})
ten(**synced(reader_token))
rc, out = run("--tags", "retire")
check("retire with .env empty and the readonly token in Vault's history alone (not recorded): found there - deleted",
      (rc, admin_names(fstate())), (0, ["woodpecker-push"]))
st4 = copy.deepcopy(st["state"])
st4["tokens"] = {k: t for k, t in st4["tokens"].items() if not t["name"].startswith("argocd-2")}
reset(st4, {PATH_V: {"data": {"token": reader_token, "username": BOT}, "version": 1}})
ten(**synced(reader_token))
rc, out = run("--tags", "retire")
check("retire with nothing named anywhere (.env empty, no history, nothing recorded, no argocd* token): refused",
      (rc != 0, "nothing to retire" in out, admin_names(fstate())), (True, True, ["readonly", "woodpecker-push"]))

# ── seed-vault-secrets.yml's argocd/forgejo-readonly: Vault's kept, .env only for a first install ────────────────
