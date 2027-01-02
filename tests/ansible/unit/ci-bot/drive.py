"""The ci-bot harness's cases (run.sh starts it): the REAL setup-ci-bot.yml run by ansible-playbook against a fake
Forgejo and a fake Vault (fakeforgejo.py, fakevault.py - the real community.hashi_vault modules talk to it), curl
& co fenced; then seed-vault-secrets.yml's own two
woodpecker-ci tasks against the same Vault.
argv: <ansible-playbook> <work dir>. Prints PASS/FAIL lines and "ci-bot: ALL-PASS" or "ci-bot: N FAILED".
"""
import atexit
import copy
import json
import os
import re
import secrets
import signal
import subprocess
import sys
import time
import urllib.request

import yaml

AP, W = sys.argv[1], sys.argv[2]
# the parts this process runs (part<N>.py - a harness each: ci-bot runs 1, ci-bot-2 runs 2, ...), all for none
PARTS = sys.argv[3].split(",") if len(sys.argv) > 3 else ["1", "2", "3", "4"]
NAME = sys.argv[4] if len(sys.argv) > 4 else "ci-bot"
ROOT = os.getcwd()
H = os.path.join(ROOT, "tests/ansible/unit/ci-bot")
PB = os.path.join(ROOT, "deploy/ansible/playbooks/setup-ci-bot.yml")
SEED = os.path.join(ROOT, "deploy/ansible/playbooks/seed-vault-secrets.yml")
BOT, ORG, VIP = "woodpecker-ci", "schnappy", "192.168.11.5"
# an admin password a shell would run (quotes, $( ), backticks, a colon): no shell ever sees it
ADMIN_PW = "adm'\"$(touch " + W + "/ran)`touch " + W + "/ran2`\\:pw"
VAULT_TOKEN = "hvs.TEST" + secrets.token_hex(12)
fails = 0
procs = []
# the fakes end with this, however it ends (timeout(1)'s TERM included)
atexit.register(lambda: [p.kill() for p in procs])
signal.signal(signal.SIGTERM, lambda *_: sys.exit(124))


def check(name, got, want):
    global fails
    ok = got == want
    fails += not ok
    print(("PASS " if ok else "FAIL ") + name + ("" if ok else f"\n    got  {got}\n    want {want}"))


def start(script, *args):
    portfile = os.path.join(W, os.path.basename(script) + ".port")
    p = subprocess.Popen([sys.executable, os.path.join(H, script), portfile, *args])
    procs.append(p)
    for _ in range(200):
        if os.path.exists(portfile) and open(portfile).read():
            return int(open(portfile).read())
        time.sleep(0.02)
    sys.exit(f"ci-bot: {script} did not start")


def http(port, method, path, body=None):
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", method=method,
                                 data=json.dumps(body).encode() if body is not None else None)
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.load(r)


open(os.path.join(W, "root-token"), "w").write(VAULT_TOKEN + "\n")
FP = start("fakeforgejo.py")
VP = start("fakevault.py", os.path.join(W, "root-token"))
forgejo = lambda m, p, b=None: http(FP, m, p, b)  # noqa: E731
vault = lambda m, p, b=None: http(VP, m, p, b)  # noqa: E731

# fenced: what would put a secret on a command line, or reach a real host - each call logged, exit 97
FENCE = os.path.join(W, "fence")
os.mkdir(FENCE)
for tool in ("curl", "wget", "forgejo", "gitea", "vault", "http", "ssh", "kubectl"):
    with open(os.path.join(FENCE, tool), "w") as f:
        f.write(f'#!/bin/sh\necho "{tool} $*" >> "{W}/fence.log"\nexit 97\n')
    os.chmod(os.path.join(FENCE, tool), 0o755)
# the Pi: `ip` saying it holds the VIP (tasks/pi-vip-holder.yml asks), through its own interpreter's PATH
PI = os.path.join(W, "pi")
os.mkdir(PI)
with open(os.path.join(PI, "ip"), "w") as f:
    f.write(f'#!/bin/sh\necho "2: eth0    inet {VIP}/24 scope global secondary eth0"\n')
os.chmod(os.path.join(PI, "ip"), 0o755)
PYW = os.path.join(W, "py-pi1")
with open(PYW, "w") as f:
    f.write(f'#!/bin/sh\nPATH="{PI}:{FENCE}:$PATH" exec "{os.path.dirname(AP)}/python3" "$@"\n')
os.chmod(PYW, 0o755)
if not os.access(os.path.join(os.path.dirname(AP), "python3"), os.X_OK):
    with open(PYW, "w") as f:
        f.write(f'#!/bin/sh\nPATH="{PI}:{FENCE}:$PATH" exec python3 "$@"\n')
# ten: kubectl answering the reads the playbook makes there from k8s.json (kubectl-stub.py), anything else refused
TEN = os.path.join(W, "ten")
os.mkdir(TEN)
K8S = os.path.join(W, "k8s.json")
with open(os.path.join(TEN, "kubectl"), "w") as f:
    f.write(f'#!/bin/sh\nexec "{sys.executable}" "{H}/kubectl-stub.py" "{K8S}" "{W}/kubectl.log" "$@"\n')
os.chmod(os.path.join(TEN, "kubectl"), 0o755)
PYT = os.path.join(W, "py-ten")
with open(PYT, "w") as f:
    f.write(f'#!/bin/sh\nPATH="{TEN}:{FENCE}:$PATH" exec "{sys.executable}" "$@"\n')
os.chmod(PYT, 0o755)
# pi2: up, but not holding the VIP (its `ip` answers nothing) - the play ends there for it
PI2 = os.path.join(W, "pi2")
os.mkdir(PI2)
with open(os.path.join(PI2, "ip"), "w") as f:
    f.write("#!/bin/sh\nexit 0\n")
os.chmod(os.path.join(PI2, "ip"), 0o755)
PYW2 = os.path.join(W, "py-pi2")
with open(PYW2, "w") as f:
    f.write(f'#!/bin/sh\nPATH="{PI2}:{FENCE}:$PATH" exec "{sys.executable}" "$@"\n')
os.chmod(PYW2, 0o755)
# production's inventory shape (inventory/production.yml): target an ungrouped host, the pis group two Pis
INV = os.path.join(W, "inv.yml")
LOCAL = {"ansible_connection": "local", "ansible_become": False}
yaml.safe_dump({"all": {"hosts": {"target": dict(LOCAL, ansible_python_interpreter=PYT),
                                  "pi1": dict(LOCAL, ansible_python_interpreter=PYW),
                                  "pi2": dict(LOCAL, ansible_python_interpreter=PYW2)},
                        "children": {"pis": {"hosts": {"pi1": None, "pi2": None}}}}}, open(INV, "w"))
assert yaml.safe_load(open(os.path.join(ROOT, "deploy/ansible/inventory/production.yml")))["all"]["hosts"].get(
    "target") is not None, "production's inventory no longer has target as a host - the harness's shape is stale"
# the play's settings on a file (a value on ansible-playbook's command line is on its argv)
VARS = os.path.join(W, "vars.yml")
yaml.safe_dump({"keepalived_vip": VIP, "forgejo_admin_user": "forgejo_admin", "forgejo_admin_password": ADMIN_PW,
                "forgejo_api": f"http://127.0.0.1:{FP}/api/v1", "vault_addr": f"http://127.0.0.1:{VP}",
                "vault_ca_cert": os.path.join(W, "no-ca.pem"), "vault_root_token_file": os.path.join(W, "root-token")},
               open(VARS, "w"))
COLL = ":".join([os.path.join(ROOT, "deploy/ansible/collections"), os.path.expanduser("~/.ansible/collections"),
                 "/usr/share/ansible/collections"])
ENV = {k: v for k, v in os.environ.items() if not k.startswith(("ANSIBLE_", "WOODPECKER_", "FORGEJO_"))}
ENV.update(PATH=FENCE + ":" + os.environ["PATH"], ANSIBLE_NOCOLOR="1", ANSIBLE_PIPELINING="1",
           ANSIBLE_COLLECTIONS_PATH=COLL, ANSIBLE_HOST_KEY_CHECKING="0", ANSIBLE_RETRY_FILES_ENABLED="0",
           ANSIBLE_LOCAL_TEMP=os.path.join(W, "ansible-local"), ANSIBLE_REMOTE_TEMP=os.path.join(W, "ansible-remote"))


def run(*args, env=None, play=PB):
    r = subprocess.run([AP, "-i", INV, play, "-e", "@" + VARS, *args], capture_output=True, text=True, cwd=W,
                       env=dict(ENV, **(env or {})))
    return r.returncode, r.stdout + r.stderr


def tail(out):
    return "\n".join(x for x in out.splitlines() if "REFUSED" in x or "fatal" in x or "msg" in x)[-600:]


WANT_SCOPE = ({"is_admin": False, "must_change_password": False, "prohibit_login": False, "active": True},
              {"ci": ("write", {"repo.code": "write", "repo.packages": "write"}, False, False, ["infra"], [BOT]),
               "ci-clone": ("read", {"repo.code": "read"}, False, False, ["admin", "chat", "chess", "masi"], [BOT])})
WANT_KINDS = [("infra", ["write:repository"]), ("registry", ["write:package"]), ("clone", ["read:repository"]),
              ("pull", ["read:package"])]
K = len(WANT_KINDS)  # tokens a run mints
# the bot's tokens Vault and the cluster hold when a case starts (a run long past), by their use
HELD = {kind: secrets.token_hex(20) for kind, _ in WANT_KINDS}
HELD_STAMP = "20261027T101500"


def fixture(bot=True):
    """Forgejo as production has it: the bot with its two teams and the four tokens Vault and the cluster hold.
    bot=False: a Forgejo with no bot yet (a first install)."""
    users = {
        "forgejo_admin": {"id": 1, "login": "forgejo_admin", "email": "admin@pmon.dev", "password": ADMIN_PW,
                          "is_admin": True, "prohibit_login": False, "active": True, "must_change_password": False},
        "sm": {"id": 2, "login": "sm", "email": "sm@x", "password": "sm-pw", "is_admin": False,
               "prohibit_login": False, "active": True, "must_change_password": False},
    }
    every = {u: "owner" for u in ("repo.code", "repo.packages", "repo.issues", "repo.pulls")}
    teams = {
        "1": {"id": 1, "name": "Owners", "description": "", "permission": "owner", "units_map": every,
              "includes_all_repositories": True, "can_create_org_repo": True, "members": ["sm"], "repos": []},
        "4": {"id": 4, "name": "schnappy-team", "description": "", "permission": "read",
              "units_map": {u: "read" for u in every}, "includes_all_repositories": True,
              "can_create_org_repo": False, "members": ["sm"], "repos": []},
    }
    tokens = {}
    if bot:
        users[BOT] = {"id": 3, "login": BOT, "email": "woodpecker-ci@pmon.dev", "password": secrets.token_hex(20),
                      "is_admin": False, "prohibit_login": False, "active": True, "must_change_password": False}
        for i, (name, (permission, units, _, _, repos, members)) in enumerate(WANT_SCOPE[1].items()):
            teams[str(5 + i)] = {"id": 5 + i, "name": name, "description": "", "permission": permission,
                                 "units_map": dict(units), "includes_all_repositories": False,
                                 "can_create_org_repo": False, "members": list(members), "repos": list(repos)}
        for i, (kind, scopes) in enumerate(WANT_KINDS):
            tokens[str(10 + i)] = {"id": 10 + i, "user": BOT, "name": f"ci-{kind}-{HELD_STAMP}", "sha1": HELD[kind],
                                   "token_last_eight": HELD[kind][-8:], "scopes": list(scopes)}
    repos = {r: {"private": True} for r in ("infra", "admin", "chat", "chess", "masi", "monitor", "platform", "site")}
    repos["handbook"] = {"private": False}
    return {"seq": 100, "org": ORG, "users": users, "teams": teams, "tokens": tokens, "repos": repos,
            "images": {"masi": ["9f8e7d6", "latest"]}}


VAULT_REST = {"sonar_token": "sonar-abc", "nexus_url": f"http://{VIP}:8081", "custom_extra": "keep-me"}
VAULT_FIXTURE = {"schnappy/woodpecker-ci": {"data": dict(VAULT_REST, infra_repo_token=HELD["infra"],
                                                         registry_token=HELD["registry"], clone_token=HELD["clone"],
                                                         pull_token=HELD["pull"], registry_user=BOT), "version": 3}}


PULL_NS = ["woodpecker", "schnappy-production", "schnappy-test", "schnappy-infra"]
# what External Secrets last wrote on ten: woodpecker-ci-secrets' three tokens, each namespace's pull secret
HELD_SECRET = {"infra_repo_token": HELD["infra"], "registry_token": HELD["registry"], "clone_token": HELD["clone"]}
HELD_PULL = {ns: HELD["pull"] for ns in PULL_NS}


def ten(down=False, ready=None, secret=HELD_SECRET, pull=HELD_PULL):
    """ten's view: every ExternalSecret's Ready (True unless given, as "<ns>/<name>"), woodpecker-ci-secrets' keys,
    each namespace's forgejo-registry password (Vault's tokens unless given); down - kubectl refused."""
    json.dump({"down": down,
               "ready": {"woodpecker/woodpecker-ci-secrets-es": "True",
                         **{f"{ns}/forgejo-registry-es": "True" for ns in PULL_NS}, **(ready or {})},
               "secret": secret, "pull": {ns: pull.get(ns, "") for ns in PULL_NS}}, open(K8S, "w"))


# what ten is asked (kubectl-stub.py's log: verb, kind, namespace - "*" every one): get alone
READ_ON_TEN = {"get externalsecret -n woodpecker", "get secret -n woodpecker", "get externalsecret -n *",
               "get secret -n *"}


def kubectl_calls():
    p = os.path.join(W, "kubectl.log")
    return open(p).read().splitlines() if os.path.exists(p) else []


def reset(state=None, kv=None):
    forgejo("POST", "/_reset", state or fixture())
    vault("POST", "/_reset", copy.deepcopy(VAULT_FIXTURE if kv is None else kv))
    ten()
    open(os.path.join(W, "kubectl.log"), "w").close()
    for f in ("ran", "ran2"):
        if os.path.exists(os.path.join(W, f)):
            os.remove(os.path.join(W, f))


def fstate():
    return forgejo("GET", "/_state")


def kv():
    return vault("GET", "/_state")


def bot_tokens(s):
    return sorted((t for t in s["state"]["tokens"].values() if t["user"] == BOT), key=lambda t: t["id"])


def scope_view(s):
    """The bot's account and teams as the run should leave them (its password aside)."""
    st = s["state"]
    u = st["users"].get(BOT, {})
    teams = {t["name"]: (t["permission"], t["units_map"], t["includes_all_repositories"], t["can_create_org_repo"],
                         sorted(t["repos"]), sorted(t["members"])) for t in st["teams"].values()
             if t["name"] in ("ci", "ci-clone")}
    return ({k: u.get(k) for k in ("is_admin", "must_change_password", "prohibit_login", "active")}, teams)


def bot_rights(st):
    """The repositories the bot pushes to and administers, from every team it is in (as Forgejo computes them)."""
    push, admin = set(), set()
    for r in st["repos"]:
        for t in st["teams"].values():
            if BOT in t["members"] and (t["includes_all_repositories"] or r in t["repos"]):
                m = "owner" if t["permission"] in ("owner", "admin") else t["units_map"].get("repo.code", "none")
                if m in ("write", "admin", "owner"):
                    push.add(r)
                if m in ("admin", "owner"):
                    admin.add(r)
    return sorted(push), sorted(admin)


def kinds(toks):
    return [(t["name"].split("-")[1], t["scopes"]) for t in toks]


def vault_expect(toks, rest=VAULT_REST):
    by = {t["name"].split("-")[1]: t["sha1"] for t in toks}
    return dict(rest, infra_repo_token=by.get("infra"), registry_token=by.get("registry"),
                clone_token=by.get("clone"), pull_token=by.get("pull"),
                registry_user=BOT)


def dv(state):
    """Vault's woodpecker-ci entry, its data and version."""
    e = state["kv"].get("schnappy/woodpecker-ci", {})
    return {"data": e.get("data"), "version": e.get("version")}


def stamp(hours_ago):
    return time.strftime("%Y%m%dT%H%M%S", time.gmtime(time.time() - hours_ago * 3600))


def mints(s):
    return [e["path"] for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")]


def flat(out):
    return " ".join(out.split())


for _part in PARTS + ["tail"]:
    _file = os.path.join(H, ("part" + _part if _part != "tail" else "tail") + ".py")
    exec(compile(open(_file).read(), _file, "exec"))
