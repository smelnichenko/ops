"""The argocd-reader harness's cases (run.sh starts it): the REAL setup-argocd-reader.yml run by ansible-playbook against
the ci-bot harness's fake Forgejo and fake Vault (the real community.hashi_vault modules talk to it), ten's kubectl a
stub reading a state file, an infra checkout of fixtures the repositories are derived from, every process's command
line watched for secrets, curl & co fenced; then scripts/argocd-repos.py alone, and seed-vault-secrets.yml's own
argocd/forgejo-readonly tasks.
argv: <ansible-playbook> <work dir> [<parts, e.g. 1 or 1,2>] [<harness name>]. Prints PASS/FAIL lines and "<name>: ALL-PASS" or "<name>: N FAILED".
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
# the part this process runs (part<N>.py - a harness each: argocd-reader runs 1, argocd-reader-2 runs 2, ...), all for none
PARTS, NAME = (sys.argv[3].split(",") if len(sys.argv) > 3 else ["1", "2", "3", "4"]), (sys.argv[4] if len(sys.argv) > 4 else "argocd-reader")
ROOT = os.getcwd()
H = os.path.join(ROOT, "tests/ansible/unit/argocd-reader")
FAKES = os.path.join(ROOT, "tests/ansible/unit/ci-bot")
PB = os.path.join(ROOT, "deploy/ansible/playbooks/setup-argocd-reader.yml")
SEED = os.path.join(ROOT, "deploy/ansible/playbooks/seed-vault-secrets.yml")
REPOS = os.path.join(ROOT, "scripts/argocd-repos.py")
BOT, ORG, VIP, PATH_V = "argocd-reader", "schnappy", "192.168.11.5", "argocd/forgejo-readonly"
ADMIN_PW = "adm'\"$(touch " + W + "/ran)`touch " + W + "/ran2`\\:pw"
VAULT_TOKEN = "hvs.TEST" + secrets.token_hex(12)
READONLY, ADMIN_ARGO, PUSH = (secrets.token_hex(20) for _ in range(3))
fails = 0
procs = []
atexit.register(lambda: [p.kill() for p in procs])
signal.signal(signal.SIGTERM, lambda *_: sys.exit(124))


def check(name, got, want):
    global fails
    ok = got == want
    fails += not ok
    print(("PASS " if ok else "FAIL ") + name + ("" if ok else f"\n    got  {got}\n    want {want}"))


def start(script, *args):
    portfile = os.path.join(W, os.path.basename(script) + ".port")
    p = subprocess.Popen([sys.executable, script, portfile, *args])
    procs.append(p)
    for _ in range(200):
        if os.path.exists(portfile) and open(portfile).read():
            return int(open(portfile).read())
        time.sleep(0.02)
    sys.exit(f"argocd-reader: {script} did not start")


def http(port, method, path, body=None):
    req = urllib.request.Request(f"http://127.0.0.1:{port}{path}", method=method,
                                 data=json.dumps(body).encode() if body is not None else None)
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.load(r)


open(os.path.join(W, "root-token"), "w").write(VAULT_TOKEN + "\n")
FP = start(os.path.join(FAKES, "fakeforgejo.py"))
VP = start(os.path.join(FAKES, "fakevault.py"), os.path.join(W, "root-token"))
forgejo = lambda m, p, b=None: http(FP, m, p, b)  # noqa: E731
vault = lambda m, p, b=None: http(VP, m, p, b)  # noqa: E731

FENCE = os.path.join(W, "fence")
os.mkdir(FENCE)
for tool in ("curl", "wget", "forgejo", "gitea", "vault", "http", "ssh", "kubectl", "argocd"):
    with open(os.path.join(FENCE, tool), "w") as f:
        f.write(f'#!/bin/sh\necho "{tool} $*" >> "{W}/fence.log"\nexit 97\n')
    os.chmod(os.path.join(FENCE, tool), 0o755)


def wrapper(name, path_dir, cwd=None):
    """A host's interpreter: its own tools first on PATH; a Pi's run in its own directory (a relative path a module
    opens is that Pi's alone - each Pi's own files, as on two machines)."""
    p = os.path.join(W, "py-" + name)
    with open(p, "w") as f:
        f.write("#!/bin/sh\n" + (f'cd "{cwd}" || exit 1\n' if cwd else "")
                + f'PATH="{path_dir}:{FENCE}:$PATH" exec "{sys.executable}" "$@"\n')
    os.chmod(p, 0o755)
    return p


def vip_on(holder):
    """The Pi holding the VIP: its `ip` answers the address, the other's nothing."""
    for name in ("pi1", "pi2"):
        line = f'echo "2: eth0    inet {VIP}/24 scope global secondary eth0"' if name == holder else "exit 0"
        with open(os.path.join(W, name, "ip"), "w") as f:
            f.write(f"#!/bin/sh\n{line}\n")
        os.chmod(os.path.join(W, name, "ip"), 0o755)


# pi1 holds the VIP, pi2 does not (its `ip` answers nothing); ten's kubectl is the stub
for name in ("pi1", "pi2"):
    os.mkdir(os.path.join(W, name))
vip_on("pi1")
TEN = os.path.join(W, "ten")
os.mkdir(TEN)
K8S = os.path.join(W, "k8s.json")
with open(os.path.join(TEN, "kubectl"), "w") as f:
    f.write(f'#!/bin/sh\nexec "{sys.executable}" "{H}/kubectl-stub.py" "{K8S}" "{W}/kubectl.log" "$@"\n')
os.chmod(os.path.join(TEN, "kubectl"), 0o755)
# production's inventory shape: target an ungrouped host, the pis group two Pis
INV = os.path.join(W, "inv.yml")
LOCAL = {"ansible_connection": "local", "ansible_become": False}
yaml.safe_dump({"all": {"hosts": {"target": dict(LOCAL, ansible_python_interpreter=wrapper("ten", TEN)),
                                  "pi1": dict(LOCAL, ansible_python_interpreter=wrapper("pi1", os.path.join(W, "pi1"),
                                                                                  os.path.join(W, "pi1"))),
                                  "pi2": dict(LOCAL, ansible_python_interpreter=wrapper("pi2", os.path.join(W, "pi2"),
                                                                                  os.path.join(W, "pi2")))},
                        "children": {"pis": {"hosts": {"pi1": None, "pi2": None}}}}}, open(INV, "w"))

# an infra checkout: what Argo CD reads - two Applications on the host (infra, platform), one on a chart repository,
# an ApplicationSet whose matrix lists two repositories for its pull-request generator, a file that is no manifest
INFRA = os.path.join(W, "infra")


def infra_fixture(root, extra=None):
    apps = os.path.join(root, "clusters", "production", "argocd", "apps")
    os.makedirs(apps, exist_ok=True)
    app = lambda n, url: {"apiVersion": "argoproj.io/v1alpha1", "kind": "Application", "metadata": {"name": n},  # noqa
                          "spec": {"source": {"repoURL": url, "path": "."}}}
    docs = {"infra.yaml": [app("root", "https://git.pmon.dev/schnappy/infra.git")],
            "multi.yaml": [{"apiVersion": "argoproj.io/v1alpha1", "kind": "Application", "metadata": {"name": "m"},
                            "spec": {"sources": [{"repoURL": "https://git.pmon.dev/schnappy/platform.git"},
                                                 {"repoURL": "https://charts.jetstack.io", "chart": "x"}]}}],
            "prs.yaml": [{"apiVersion": "argoproj.io/v1alpha1", "kind": "ApplicationSet", "metadata": {"name": "prs"},
                          "spec": {"generators": [{"matrix": {"generators": [
                              {"list": {"elements": [{"repo": "monitor"}, {"repo": "chat"}]}},
                              {"pullRequest": {"gitea": {"owner": ORG, "repo": "{{ .repo }}",
                                                         "api": "https://git.pmon.dev"}}}]}}],
                                   "template": {"spec": {"source": {
                                       "repoURL": "https://git.pmon.dev/schnappy/platform.git"}}}}}]}
    docs.update(extra or {})
    for n, d in docs.items():
        if isinstance(d, str):
            open(os.path.join(apps, n), "w").write(d)
        else:
            yaml.safe_dump_all(d, open(os.path.join(apps, n), "w"))
    # a git repository on main: what the playbook fetches (never a working tree)
    git = lambda *a: subprocess.run(["git", "-C", root, *a], check=True, capture_output=True)  # noqa: E731
    if not os.path.isdir(os.path.join(root, ".git")):
        git("init", "-q", "-b", "main")
    git("add", "-A")
    git("-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "fixture")
    return subprocess.run(["git", "-C", root, "rev-parse", "--short", "HEAD"], capture_output=True,
                          text=True).stdout.strip()


INFRA_COMMIT = infra_fixture(INFRA)
VARS = os.path.join(W, "vars.yml")
COMMITTED = os.path.join(W, "argocd-reader-repos.yml")


def committed(code=("infra", "platform"), pulls=("chat", "monitor")):
    yaml.safe_dump({"argocd_reader_code": list(code), "argocd_reader_pulls": list(pulls)}, open(COMMITTED, "w"))


committed()


def write_vars(infra=INFRA, root_token=os.path.join(W, "root-token")):
    yaml.safe_dump({"keepalived_vip": VIP, "forgejo_admin_user": "forgejo_admin", "forgejo_admin_password": ADMIN_PW,
                    "forgejo_api": f"http://127.0.0.1:{FP}/api/v1", "vault_addr": f"http://127.0.0.1:{VP}",
                    "vault_ca_cert": os.path.join(W, "no-ca.pem"),
                    "vault_root_token_file": os.path.join(W, "root-token"), "reader_infra_remote": infra,
                    "reader_forgejo_host": "git.pmon.dev", "reader_repos_file": COMMITTED,
                    # setup-argocd's repo-creds tasks, run alone (C1)
                    "argocd_namespace": "argocd", "argocd_kubeconfig": "/no/kubeconfig",
                    "argocd_vault_addr": f"http://127.0.0.1:{VP}", "argocd_vault_ca_cert": os.path.join(W, "no-ca.pem"),
                    "argocd_vault_root_token_file": root_token, "argocd_forgejo_api": f"http://127.0.0.1:{FP}/api/v1"},
                   open(VARS, "w"))


write_vars()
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


def flat(out):
    return " ".join(out.split())


def shows(text, out):
    """text in the run's output - or as ansible-core 2.22 shows it: every value vault_kv2_write's no_log data held (the
    reader's name among them) masked wherever it appears, a token's name argocd-reader-<stamp> as $REDACTED$-<stamp>"""
    return text in flat(out) or text.replace(BOT, "$REDACTED$") in flat(out)


def tail(out):
    return "\n".join(x for x in out.splitlines() if "REFUSED" in x or "fatal" in x or "msg" in x)[-600:]


def tok(i, user, name, sha1, scopes):
    return str(i), {"id": i, "user": user, "name": name, "sha1": sha1, "token_last_eight": sha1[-8:], "scopes": scopes}


def fixture():
    users = {
        "forgejo_admin": {"id": 1, "login": "forgejo_admin", "email": "admin@pmon.dev", "password": ADMIN_PW,
                          "is_admin": True, "prohibit_login": False, "active": True, "must_change_password": False},
        "sm": {"id": 2, "login": "sm", "email": "sm@x", "password": "sm-pw", "is_admin": False,
               "prohibit_login": False, "active": True, "must_change_password": False},
    }
    every = {u: "owner" for u in ("repo.code", "repo.packages", "repo.issues", "repo.pulls")}
    teams = {"1": {"id": 1, "name": "Owners", "description": "", "permission": "owner", "units_map": every,
                   "includes_all_repositories": True, "can_create_org_repo": True, "members": ["sm"], "repos": []}}
    tokens = dict([tok(10, "forgejo_admin", "argocd-20260405T154834", ADMIN_ARGO, ["read:repository"]),
                   tok(11, "forgejo_admin", "readonly", READONLY, ["read:repository"]),
                   tok(13, "forgejo_admin", "woodpecker-push", PUSH, ["write:repository"])])
    repos = {r: {"private": True} for r in ("infra", "platform", "monitor", "chat", "admin", "masi")}
    repos["handbook"] = {"private": False}
    return {"seq": 100, "org": ORG, "users": users, "teams": teams, "tokens": tokens, "repos": repos,
            "prs": {"monitor": [{"number": 5, "state": "closed", "closed_at": "2026-10-01T10:00:00+03:00"}],
                    "chat": [{"number": 6, "state": "open", "closed_at": None}]}}


VAULT_FIXTURE = {PATH_V: {"data": {"token": READONLY, "kept": "keep-me"}, "version": 2}}


def app(name, url, errors=()):
    return {"metadata": {"name": name}, "spec": {"source": {"repoURL": url}},
            "status": {"conditions": [{"type": e, "message": "x"} for e in errors]}}


APPS = [app("root", "https://git.pmon.dev/schnappy/infra.git"), app("cm", "https://charts.jetstack.io",
                                                                     ["ComparisonError"])]


def ten(down=False, ready=None, readonly=READONLY, creds=None, apps=None, annotated=True, kagent=READONLY,
        repos=None, annotate_fault=None):
    """ten's view: argocd's ExternalSecrets (forgejo-readonly-token Ready; the repo-creds one only when given), the
    readonly token, forgejo-repo-creds's username and password (the admin's, before the switch) and its last-applied
    annotation, kagent's copy of the readonly token (kagent/kagent-skills-git; None: kagent's namespace gone), other
    repository credentials (repos: name -> (username, password, url)), the Applications (a chart's in error - not on
    Forgejo)."""
    creds = creds or {"forgejo-repo-creds": ("forgejo_admin", ADMIN_ARGO)}
    secrets_ = {"forgejo-readonly-token": {"token": readonly}}
    secrets_.update({n: {"username": u, "password": p, "url": "https://git.pmon.dev", "type": "git"}
                     for n, (u, p) in creds.items()})
    secrets_.update({n: {"username": u, "password": p, "url": url, "type": "git"}
                     for n, (u, p, url) in (repos or {}).items()})
    labels = dict({n: "repo-creds" for n in creds}, **{n: "repository" for n in repos or {}})
    json.dump({"down": down, "ready": dict({"forgejo-readonly-token": "True", "vault-cleanup-token": "True"},
                                           **(ready or {})), "secrets": secrets_, "labels": labels,
               "other": {"kagent": {"kagent-skills-git": {"token": kagent}}} if kagent is not None else {},
               "annotations": {"forgejo-repo-creds": ["kubectl.kubernetes.io/last-applied-configuration"]
                               if annotated else []},
               "annotate_fault": annotate_fault,
               "apps": APPS if apps is None else apps}, open(K8S, "w"))


def kubectl_calls():
    p = os.path.join(W, "kubectl.log")
    return open(p).read().splitlines() if os.path.exists(p) else []


def reset(state=None, kv=None):
    forgejo("POST", "/_reset", state or fixture())
    vault("POST", "/_reset", copy.deepcopy(VAULT_FIXTURE if kv is None else kv))
    ten()
    open(os.path.join(W, "kubectl.log"), "w").close()


def fstate():
    return forgejo("GET", "/_state")


def kv():
    return vault("GET", "/_state")


def dv(state):
    e = state["kv"].get(PATH_V, {})
    return {"data": e.get("data"), "version": e.get("version")}


def bot_tokens(s):
    return sorted((t for t in s["state"]["tokens"].values() if t["user"] == BOT), key=lambda t: t["id"])


def admin_names(s):
    return sorted(t["name"] for t in s["state"]["tokens"].values() if t["user"] == "forgejo_admin")


def scope_view(s):
    st = s["state"]
    u = st["users"].get(BOT, {})
    teams = {t["name"]: (t["permission"], t["units_map"], t["includes_all_repositories"], t["can_create_org_repo"],
                         sorted(t["repos"]), sorted(t["members"])) for t in st["teams"].values()
             if t["name"].startswith("argocd")}
    return ({k: u.get(k) for k in ("is_admin", "must_change_password", "prohibit_login", "active")}, teams)


def mints(s):
    return [e["path"] for e in s["log"] if e["method"] == "POST" and e["path"].endswith("/tokens")]


def stamp(hours_ago):
    return time.strftime("%Y%m%dT%H%M%S", time.gmtime(time.time() - hours_ago * 3600))


WANT_SCOPE = ({"is_admin": False, "must_change_password": False, "prohibit_login": False, "active": True},
              {"argocd-read": ("read", {"repo.code": "read"}, False, False, ["infra", "platform"], [BOT]),
               "argocd-pulls": ("read", {"repo.code": "read", "repo.pulls": "read"}, False, False, ["chat", "monitor"],
                                [BOT])})
ADMIN_ALL = ["argocd-20260405T154834", "readonly", "woodpecker-push"]
le = lambda x: x[-8:]  # noqa: E731
# a run that minted none reaches the checks as a failure, never as an IndexError
MISSING = {"id": -1, "sha1": "none", "name": "none", "scopes": [], "token_last_eight": "none"}

# ── the repositories, derived ───────────────────────────────────────────────────────────────────────────────────
ENVR = {"FORGEJO_READONLY_TOKEN": READONLY}

for _part in PARTS + ["tail"]:
    _file = os.path.join(H, ("part" + _part if _part != "tail" else "tail") + ".py")
    exec(compile(open(_file).read(), _file, "exec"))
