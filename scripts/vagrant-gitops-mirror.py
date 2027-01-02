#!/usr/bin/env python3
"""vagrant-gitops-mirror.py — build the Vagrant copy of production's GitOps repos and push it to the Vagrant Forgejo.

The Vagrant copy runs Argo CD against copies of infra and platform, so a change tested there is the same git change
production gets. This script takes a committed ref of each repo (`main`, or a change's branch; never the working
tree), adds ONE overlay commit on top, and force-pushes it as `main` (the branch every Argo app tracks)
to the Vagrant Forgejo (through the Pis' VIP) under the `schnappy` org:

  both repos
    - every production LAN address (192.168.11.x) rewritten to its Vagrant counterpart, and the push refused if any
      is left: the Vagrant cluster must not reach production's Vault, backup store or anything else.
  infra overlay
    - repo URLs https://git.pmon.dev/schnappy/<repo>.git -> the Vagrant Forgejo (application images still come from
      git.pmon.dev's registry);
    - the set (--set): production leaves out the development subset - infra's development Application, its folder
      (clusters/production/argocd/development) and the directories its environments are generated from; development
      leaves out nothing, the copy then holds all of ten. On the production set a change touching development is
      refused: it is proven on a development copy;
    - after every `$values/<dir>/<name>.yaml` value file, `$values/<dir>/<name>.vagrant.yaml` with
      ignoreMissingValueFiles: true; those files come from tests/ansible/copy/vagrant-overlay/infra/.
  platform overlay
    - left out: the *.pmon.dev wildcard's Certificate (schnappy-mesh). The Vagrant copy serves production's own
      certificate (tests/ansible/copy/production-state.yml), and a Certificate for that Secret makes cert-manager
      replace it at once ("Secret contains a private key that does not match the current CertificateRequest");
    - files from tests/ansible/copy/vagrant-overlay/platform/, if any.

A change is a branch of infra and/or platform (task test:copy:change); mirrored with --infra-ref/--platform-ref,
Argo in Vagrant syncs it exactly as Argo on ten would sync it once merged.

Usage: scripts/vagrant-gitops-mirror.py [--infra ../infra] [--platform ../platform] [--forgejo 192.168.56.50:3000]
                                        [--infra-ref main] [--platform-ref main] [--set production|development]
Env:   VAGRANT_FORGEJO_ADMIN_USER / VAGRANT_FORGEJO_ADMIN_PASSWORD (default: the Vagrant inventory's). Deliberately
       not FORGEJO_ADMIN_*: the Taskfile loads ops/.env, whose FORGEJO_ADMIN_* are PRODUCTION's credentials.
"""
import argparse
import base64
import fnmatch
import ipaddress
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

import yaml

OPS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORK = os.path.join(OPS, ".copy")
OVERLAY = os.path.join(OPS, "tests", "ansible", "copy", "vagrant-overlay")
PROD_GIT = "https://git.pmon.dev/schnappy/"

# infra's development subset: its Application and its folder
DEVELOPMENT_APP = "clusters/production/argocd/apps/development.yaml"
DEVELOPMENT_DIR = "clusters/production/argocd/development"
APPS_DIR = "clusters/production/argocd/apps"
SETS = ("production", "development")

YAML = (".yaml", ".yml")

# platform paths the Vagrant copy leaves out (see the docstring)
PLATFORM_DROP = [
    "helm/schnappy-mesh/templates/certificates.yaml",
]

# Production LAN -> Vagrant network. Every production address in BOTH repos (Vault, the Pi backup store, the gateway,
# NetworkPolicy ipBlocks, probes) is rewritten, so nothing the Vagrant cluster runs can reach production; push() then
# refuses a repo where any 192.168.11.x is left.
ADDRESS_MAP = [
    ("192.168.11.0/24", "192.168.56.0/24"),
    ("192.168.11.2", "192.168.56.10"),   # ten -> the kubeadm VM
    ("192.168.11.4", "192.168.56.20"),   # pi1
    ("192.168.11.5", "192.168.56.50"),   # the Pi VIP
    ("192.168.11.6", "192.168.56.21"),   # pi2
]
# anything else on the production LAN (prose like 192.168.11.{4,5,6}): the subnet, nothing more specific is known
PROD_LAN_PREFIX = ("192.168.11.", "192.168.56.")
PROD_LAN = re.compile(r"192\.168\.11\.")

VALUE_FILE = re.compile(r"^(?P<indent>\s*)- (?P<q>['\"]?)(?P<path>\$values/.+?)\.yaml(?P=q)\s*$")
HELM_KEY = re.compile(r"^(?P<indent>\s*)helm:\s*$")


# git's credential helper answering a get from its environment (git's credential protocol: no command line)
CRED_HELPER = ('!f() { test "$1" = get && printf \'username=%s\\npassword=%s\\n\' "$MIRROR_USER" "$MIRROR_PASSWORD"; }; f')


def push_config(forgejo):
    """git's -c options for a push to the copy's Forgejo: other helpers reset, this one for that URL alone, no redirect
    followed (one off the host would be asked for, and given, the credentials)."""
    return ["-c", "credential.helper=", "-c", f"credential.http://{forgejo}.helper=" + CRED_HELPER,
            "-c", "http.followRedirects=false"]


def run(*cmd, cwd=None):
    subprocess.run(cmd, cwd=cwd, check=True)


def api(base, user, password, method, path, body=None, ok=(200, 201)):
    req = urllib.request.Request(f"http://{base}/api/v1{path}", method=method,
                                 data=json.dumps(body).encode() if body is not None else None)
    # off any redirect: urllib keeps an ordinary header on one, to whatever host it names
    req.add_unredirected_header("Authorization", "Basic " + base64.b64encode(f"{user}:{password}".encode()).decode())
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status
    except urllib.error.HTTPError as e:
        if e.code in ok:
            return e.code
        raise


def add_vagrant_value_files(text):
    """After each `- $values/<p>.yaml` add `- $values/<p>.vagrant.yaml`; mark the source's helm block
    ignoreMissingValueFiles so an app without overlay values renders unchanged."""
    lines = text.split("\n")
    out = []
    helm_lines = []  # indices in `out` of helm: keys that need the flag
    last_helm = None
    for line in lines:
        m_helm = HELM_KEY.match(line)
        if m_helm:
            last_helm = len(out)
        out.append(line)
        m = VALUE_FILE.match(line)
        if m:
            q = m.group("q")
            out.append(f"{m.group('indent')}- {q}{m.group('path')}.vagrant.yaml{q}")
            if last_helm is not None and last_helm not in helm_lines:
                helm_lines.append(last_helm)
    for i in sorted(helm_lines, reverse=True):
        indent = HELM_KEY.match(out[i]).group("indent") + "  "
        block = out[i + 1:i + 20]
        if not any(l.strip() == "ignoreMissingValueFiles: true" for l in block):
            out.insert(i + 1, f"{indent}ignoreMissingValueFiles: true")
    return "\n".join(out)


def overlay_infra(repo, forgejo, drops):
    drop(repo, "infra", drops)
    point_apps_at_copy(repo, forgejo)


def masked(changed, drops, replaced):
    """The paths a change touches that the copy's overlay drops (a path or anything under it) or replaces with its own
    file: what the change does there never reaches the copy - mirrored, it would pass untested."""
    def hit(path):
        return path in replaced or any(path == d or path.startswith(d.rstrip("/") + "/") for d in drops)
    return sorted(c for c in changed if hit(c))


def leaves(doc, path=()):
    """A values document's leaves, by key path: a list or a scalar is one (Helm replaces a list whole)."""
    if isinstance(doc, dict) and doc:
        out = {}
        for k, v in doc.items():
            out.update(leaves(v, path + (str(k),)))
        return out
    return {path: doc}


def masked_keys(before, after, overlay):
    """The key paths a change moves (added, removed, changed) that the overlay's values set too - one over or under the
    other: the copy runs the overlay's value there, never the change's."""
    b, a = leaves(before or {}), leaves(after or {})
    moved = {k for k in b.keys() | a.keys() if b.get(k, object()) != a.get(k, object())}
    mine = set(leaves(overlay or {}))
    return sorted(".".join(k) for k in moved
                  if any(k[:len(o)] == o or o[:len(k)] == k for o in mine))


def at(src, rev, path):
    """A file's YAML at a revision, None where it is not there."""
    r = subprocess.run(["git", "-C", src, "show", f"{rev}:{path}"], capture_output=True, text=True)
    return yaml.safe_load(r.stdout) if r.returncode == 0 else None


def refuse_masked(name, src, ref, drops, development=(), base="origin/main"):
    """A change's ref (not main): refused when it touches what the overlay drops or replaces - a path (a rename read as
    the old path gone and the new one added), or a key of a values file the overlay's <name>.vagrant.yaml sets too -
    or, on a production copy, what only the development subset holds (development: those paths). Judged against
    production's main (origin's): a local main behind it reads production's own commits as the change's."""
    if ref == "main":
        return
    changed = subprocess.run(["git", "-C", src, "diff", "--no-renames", "--name-only", f"{base}...{ref}"],
                             capture_output=True, text=True, check=True).stdout.split()
    theirs = masked(changed, development, set())
    if theirs:
        sys.exit(f"REFUSED: {name} {ref} changes the development subset, which a production copy leaves out - prove it "
                 "on a development copy (SET=development):\n  " + "\n  ".join(theirs))
    over = os.path.join(OVERLAY, name)
    # every overlay file is written over the repo's at its path, there or not
    replaced = {os.path.relpath(os.path.join(r, f), over) for r, _, fs in os.walk(over) for f in fs}
    hits = masked(changed, drops, replaced)
    for c in changed:
        sibling = os.path.join(over, re.sub(r"\.ya?ml$", ".vagrant.yaml", c))
        if c.endswith(YAML) and os.path.isfile(sibling):
            merge = subprocess.run(["git", "-C", src, "merge-base", base, ref], capture_output=True, text=True,
                                   check=True).stdout.strip()
            hits += [f"{c}: {k}" for k in masked_keys(at(src, merge, c), at(src, ref, c),
                                                       yaml.safe_load(open(sibling)))]
    if hits:
        sys.exit(f"REFUSED: {name} {ref} changes what the copy's overlay drops or replaces - it would pass untested:\n  "
                 + "\n  ".join(hits))


def app_sources(spec):
    """An Argo app's (or an ApplicationSet template's) spec: its sources, one or many."""
    return spec.get("sources") or ([spec["source"]] if spec.get("source") else [])


def source_paths(source):
    """(repo, path) one Argo source renders: its path in infra or platform, and its $values files (infra's)."""
    url = (source.get("repoURL") or "").rstrip("/").removesuffix(".git")
    repo = next((n for n in ("infra", "platform") if url.endswith("/" + n)), None)
    out = {(repo, source["path"].rstrip("/"))} if repo and source.get("path") else set()
    return out | {("infra", v[len("$values/"):]) for v in (source.get("helm") or {}).get("valueFiles") or []
                  if v.startswith("$values/")}


def docs(src, ref, f):
    """A file's YAML documents at ref (none where it is not there)."""
    r = subprocess.run(["git", "-C", src, "show", f"{ref}:{f}"], capture_output=True, text=True)
    return [d for d in yaml.safe_load_all(r.stdout) if isinstance(d, dict)] if r.returncode == 0 else []


def tree(src, ref, path, entries=False):
    """The files under path at ref - or, entries, its own entries (files and directories)."""
    cmd = ["ls-tree", "--name-only", ref, "--", path + "/"] if entries else ["ls-tree", "-r", "--name-only", ref, "--", path]
    return subprocess.run(["git", "-C", src] + cmd, capture_output=True, text=True, check=True).stdout.split()


def rendered(src, ref, files):
    """(repo, path) the Argo apps and sets in files render at ref: each source's (source_paths)."""
    out = set()
    for f in files:
        for spec in ((d.get("spec") or {}) for d in docs(src, ref, f)):
            for source in app_sources(spec) + app_sources((spec.get("template") or {}).get("spec") or {}):
                out |= source_paths(source)
    return out


def app_sets(src, ref):
    """The ApplicationSets in apps/ at ref."""
    return [d for f in tree(src, ref, APPS_DIR) if f.endswith(YAML) for d in docs(src, ref, f)
            if d.get("kind") == "ApplicationSet"]


def directory_globs(appset):
    """The paths an ApplicationSet's git directories generators take (not the excluded ones)."""
    return [e["path"] for g in (appset.get("spec") or {}).get("generators") or []
            for e in (g.get("git") or {}).get("directories") or [] if not e.get("exclude")]


def generated_dirs(src, ref):
    """The directories the ApplicationSets in apps/ generate an Application from (their git directories generators)."""
    dirs = tree(src, ref, "clusters/production", entries=True)
    globs = [g for s in app_sets(src, ref) for g in directory_globs(s)]
    return {p for p in dirs for g in globs if fnmatch.fnmatchcase(p, g)}


def development_paths(src, ref):
    """infra's development subset at ref: its Application, its folder, and the generated directories of its
    environments (clusters/production/<name>-*, <name> an object of the folder: schnappy-test's -apps, -data, -mesh)."""
    files = [f for f in tree(src, ref, DEVELOPMENT_DIR) if f.endswith(YAML)]
    if DEVELOPMENT_APP not in tree(src, ref, APPS_DIR) or not files:
        sys.exit(f"infra {ref}: no development subset ({DEVELOPMENT_APP}, {DEVELOPMENT_DIR}/) - nothing to leave out")
    names = {(d.get("metadata") or {}).get("name") for f in files for d in docs(src, ref, f)} - {None}
    envs = [p for p in generated_dirs(src, ref) if any(os.path.basename(p).startswith(n + "-") for n in names)]
    return [DEVELOPMENT_APP, DEVELOPMENT_DIR] + sorted(envs)


def development_names(src, ref):
    """The development subset's Argo objects at ref, by name: the development Application, the objects of its folder,
    and the Applications its environments' directories generate (named for the directory)."""
    paths = development_paths(src, ref)
    names = {(d.get("metadata") or {}).get("name") for f in tree(src, ref, DEVELOPMENT_DIR) if f.endswith(YAML)
             for d in docs(src, ref, f)} | {(d.get("metadata") or {}).get("name") for d in docs(src, ref, DEVELOPMENT_APP)}
    return sorted((names - {None}) | {os.path.basename(p) for p in paths if p not in (DEVELOPMENT_APP, DEVELOPMENT_DIR)})


def development_only(src, ref, paths):
    """(repo, path) only the development subset renders at ref - no production app renders it - with its paths."""
    files = [f for f in tree(src, ref, "clusters/production/argocd") if f.endswith(YAML)]
    dev = [f for f in files if any(f == p or f.startswith(p + "/") for p in paths)]
    return {("infra", p) for p in paths} | (rendered(src, ref, dev) - rendered(src, ref, [f for f in files if f not in dev]))


def point_apps_at_copy(repo, forgejo):
    """Every Argo app's repo URL the copy's Forgejo, its value files followed by the Vagrant ones."""
    apps = os.path.join(repo, "clusters/production/argocd")
    changed = 0
    for root, _, files in os.walk(apps):
        for f in files:
            if not f.endswith(YAML):
                continue
            p = os.path.join(root, f)
            text = open(p).read()
            new = text.replace(PROD_GIT, f"http://{forgejo}/schnappy/")
            new = add_vagrant_value_files(new)
            if new != text:
                open(p, "w").write(new)
                changed += 1
    if changed == 0:
        sys.exit("infra overlay: no Argo app was rewritten - the repo layout changed")


def drop(repo, name, rels):
    """Remove the paths the Vagrant copy leaves out; abort if one no longer exists (a stale list drops nothing)."""
    for rel in rels:
        p = os.path.join(repo, rel)
        if os.path.isdir(p):
            shutil.rmtree(p)
        elif os.path.exists(p):
            os.remove(p)
        else:
            sys.exit(f"{name} overlay: {rel} does not exist in {name} main - the drop list is stale")


def refuse_links(name, repo):
    """A symlink or a submodule in a ref: refused before anything reads or rewrites the tree - this script runs as the
    operator, and a link committed under clusters/ would have it rewrite whatever file the link names."""
    staged = subprocess.run(["git", "-C", repo, "ls-files", "-s"], capture_output=True, text=True, check=True).stdout
    links = [line.split("\t", 1)[1] for line in staged.splitlines() if line.startswith(("120000 ", "160000 "))]
    if links:
        sys.exit(f"REFUSED: {name} holds a symlink or submodule ({', '.join(links[:5])}) - the copy rewrites its tree "
                 "as the operator; never through a link")


def isolate_from_production(repo):
    """Rewrite every production LAN address to its Vagrant counterpart; abort if one is left."""
    files = subprocess.run(["git", "-C", repo, "ls-files"], capture_output=True, text=True, check=True).stdout.split()
    for rel in files:
        rewrite_addresses(os.path.join(repo, rel))
    left = addresses_left(repo, files)
    if left:
        sys.exit("production addresses left after the rewrite (not pushed):\n" + "\n".join(left[:20]))


def rewrite_addresses(p):
    if os.path.islink(p):
        return  # refuse_links refused a tracked one; never written through
    try:
        text = open(p, encoding="utf-8").read()
    except (UnicodeDecodeError, IsADirectoryError, FileNotFoundError):
        return  # binary, or dropped by the overlay
    new = text
    for prod, vagrant in ADDRESS_MAP:
        new = re.sub(re.escape(prod) + r"(?![0-9])", vagrant, new)
    new = new.replace(*PROD_LAN_PREFIX)
    if new != text:
        open(p, "w", encoding="utf-8").write(new)


def addresses_left(repo, files):
    """Every line still holding a production address (those read before a file turns out binary included)."""
    left = []
    for rel in files:
        p = os.path.join(repo, rel)
        try:
            for i, line in enumerate(open(p, encoding="utf-8"), 1):
                if PROD_LAN.search(line):
                    left.append(f"{rel}:{i}: {line.strip()[:120]}")
        except (UnicodeDecodeError, IsADirectoryError, FileNotFoundError):
            continue
    return left


def copy_overlay(name, repo):
    src = os.path.join(OVERLAY, name)
    if os.path.isdir(src):
        shutil.copytree(src, repo, dirs_exist_ok=True)


def copy_vars():
    """The Vagrant copy's inventory vars (deploy/ansible/inventory/vagrant.yml): its VIP and Forgejo admin - read, not
    restated here."""
    return yaml.safe_load(open(os.path.join(OPS, "deploy", "ansible", "inventory", "vagrant.yml")))["all"]["vars"]


def main():
    copy = copy_vars()
    ap = argparse.ArgumentParser()
    ap.add_argument("--infra", default=os.path.join(OPS, "..", "infra"))
    ap.add_argument("--platform", default=os.path.join(OPS, "..", "platform"))
    # the Pis' VIP: pi1 down, pi2 serves it
    ap.add_argument("--forgejo", default=f"{copy['keepalived_vip']}:3000")
    ap.add_argument("--infra-ref", default="main", help="infra branch to mirror (a change's)")
    ap.add_argument("--platform-ref", default="main", help="platform branch to mirror (a change's)")
    ap.add_argument("--set", choices=SETS, default="production",
                    help="production: the development subset left out; development: all of ten")
    ap.add_argument("--development-names", action="store_true",
                    help="print the development subset's Argo object names at --infra-ref (production's inventory "
                         "leaves them out), nothing mirrored")
    a = ap.parse_args()
    if a.development_names:
        print(" ".join(development_names(os.path.abspath(a.infra), a.infra_ref)))
        return
    # the mirror pushes and rewrites repos: only ever into the Vagrant Forgejo (192.168.56.0/24), never production's
    host = a.forgejo.rsplit(":", 1)[0]
    try:
        vagrant = ipaddress.ip_address(host) in ipaddress.ip_network("192.168.56.0/24")
    except ValueError:
        vagrant = False
    if not vagrant:
        sys.exit(f"REFUSED: --forgejo {a.forgejo} is not a Vagrant address (192.168.56.0/24)")
    user = os.environ.get("VAGRANT_FORGEJO_ADMIN_USER", copy["forgejo_admin_user"])
    password = os.environ.get("VAGRANT_FORGEJO_ADMIN_PASSWORD", copy["forgejo_admin_password"])

    infra_drop, only = [], set()
    if a.set == "production":
        infra_drop = development_paths(os.path.abspath(a.infra), a.infra_ref)
        only = development_only(os.path.abspath(a.infra), a.infra_ref, infra_drop)
    # both refs judged before anything is pushed: a refused platform change would leave infra's already mirrored
    refuse_masked("infra", os.path.abspath(a.infra), a.infra_ref, [],
                  development=[p for r, p in only if r == "infra"])
    refuse_masked("platform", os.path.abspath(a.platform), a.platform_ref, PLATFORM_DROP,
                  development=[p for r, p in only if r == "platform"])
    print(f"the copy's set: {a.set}" + (f" - left out: {', '.join(infra_drop)}" if infra_drop else " - all of ten"))
    api(a.forgejo, user, password, "POST", "/orgs", {"username": "schnappy", "visibility": "public"}, ok=(201, 422))
    os.makedirs(WORK, exist_ok=True)
    work = tempfile.mkdtemp(prefix="gitops-mirror-", dir=WORK)
    pushed = {}
    try:
        for name, src, ref in (("infra", a.infra, a.infra_ref), ("platform", a.platform, a.platform_ref)):
            api(a.forgejo, user, password, "POST", "/orgs/schnappy/repos",
                {"name": name, "default_branch": "main", "private": False}, ok=(201, 409))
            repo = os.path.join(work, name)
            run("git", "clone", "-q", "--branch", ref, "--single-branch", os.path.abspath(src), repo)
            head = subprocess.run(["git", "-C", repo, "rev-parse", "--short", "HEAD"],
                                  capture_output=True, text=True, check=True).stdout.strip()
            refuse_links(name, repo)
            if name == "infra":
                overlay_infra(repo, a.forgejo, infra_drop)
            else:
                drop(repo, "platform", PLATFORM_DROP)
            copy_overlay(name, repo)
            isolate_from_production(repo)
            run("git", "-C", repo, "add", "-A")
            run("git", "-C", repo, "-c", "user.name=vagrant-mirror", "-c", "user.email=mirror@vagrant.test",
                "commit", "-q", "--allow-empty", "-m", f"vagrant overlay on {name} {ref} {head}")
            # the credentials from git's credential helper, read from its environment - in the URL they would be on
            # git's and git-remote-http's command lines (any local user reads those)
            subprocess.run(["git", "-C", repo] + push_config(a.forgejo) + [
                            "push", "-q", "--force", f"http://{a.forgejo}/schnappy/{name}.git", "HEAD:main"],
                           check=True, env=dict(os.environ, MIRROR_USER=user, MIRROR_PASSWORD=password))
            pushed[f"http://{a.forgejo}/schnappy/{name}.git"] = subprocess.run(
                ["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
            print(f"{name}: {ref} {head} + vagrant overlay pushed as main to http://{a.forgejo}/schnappy/{name}.git")
    finally:
        shutil.rmtree(work, ignore_errors=True)
    # the commits Argo must sync to before the copy counts as settled (tests/ansible/copy/argo-settled.yml)
    with open(os.path.join(WORK, "mirror-revisions.json"), "w") as f:
        json.dump(pushed, f, indent=2)


if __name__ == "__main__":
    main()
