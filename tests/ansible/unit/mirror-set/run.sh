#!/bin/bash
# scripts/vagrant-gitops-mirror.py's sets: what a production copy leaves out of infra - the development Application, its
# folder, and the directories its environments are generated from (an environment ApplicationSet's, named for an object
# of the folder) - and what only the development subset renders; on a production copy a change there refused, a
# development copy named; on a development copy mirrored. Against an infra and a platform repository of its own, each
# with origin/main and a change's branch.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
exec "$PY" - "$PWD" <<'PY_MIRROR_SET'
import importlib.machinery, importlib.util, os, subprocess, sys, tempfile
import atexit, shutil  # each temp dir below removed at exit
ops = sys.argv[1]
L = importlib.machinery.SourceFileLoader("mirror", os.path.join(ops, "scripts", "vagrant-gitops-mirror.py"))
m = importlib.util.module_from_spec(importlib.util.spec_from_loader("mirror", L))
L.exec_module(m)
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))
W = tempfile.mkdtemp()
atexit.register(shutil.rmtree, W, True)
def repo(name, files, changes):
    """a repository with origin/main holding files, and a branch for each of changes adding its files on it"""
    d = os.path.join(W, name)
    g = lambda *a: subprocess.run(["git", "-C", d, "-c", "user.name=t", "-c", "user.email=t@t", *a], check=True,
                                  capture_output=True)
    os.makedirs(d)
    g("init", "-q", "-b", "main")
    def write(fs):
        for f, body in fs.items():
            os.makedirs(os.path.dirname(os.path.join(d, f)), exist_ok=True)
            open(os.path.join(d, f), "w").write(body)
    write(files)
    g("add", "-A"); g("commit", "-q", "-m", "main")
    g("update-ref", "refs/remotes/origin/main", "HEAD")
    for branch, fs in changes.items():
        g("checkout", "-q", "-b", branch, "main")
        write(fs)
        g("add", "-A"); g("commit", "-q", "-m", branch)
    g("checkout", "-q", "main")
    return d
APPS = "clusters/production/argocd/apps/"
DEV = "clusters/production/argocd/development/"
I = "https://git.pmon.dev/schnappy/infra.git"
P = "https://git.pmon.dev/schnappy/platform.git"
infra_files = {
    APPS + "development.yaml": f"""kind: Application
metadata: {{name: development}}
spec:
  source: {{repoURL: {I}, path: clusters/production/argocd/development, directory: {{recurse: true}}}}
""",
    # production's environments: the chart the previews render too, generated from schnappy-*-apps
    APPS + "schnappy-apps-envs.yaml": f"""kind: ApplicationSet
metadata: {{name: schnappy-apps-envs}}
spec:
  generators:
    - git:
        repoURL: {I}
        directories:
          - path: "clusters/production/schnappy-*-apps"
  template:
    spec:
      sources:
        - {{repoURL: {P}, path: helm/schnappy, helm: {{valueFiles: ["$values/clusters/production/{{{{.path.path}}}}/values.yaml"]}}}}
        - {{repoURL: {I}, ref: values}}
""",
    APPS + "schnappy-data.yaml": f"""kind: Application
metadata: {{name: schnappy-data}}
spec:
  source: {{repoURL: {I}, path: clusters/production/schnappy-production-data}}
""",
    DEV + "woodpecker.yaml": f"""kind: Application
metadata: {{name: woodpecker}}
spec:
  sources:
    - repoURL: ghcr.io/woodpecker-ci/helm
      helm: {{valueFiles: [$values/clusters/production/woodpecker/values.yaml]}}
    - {{repoURL: {I}, ref: values}}
    - {{repoURL: {I}, path: clusters/production/woodpecker/manifests}}
""",
    DEV + "schnappy-sonarqube.yaml": f"""kind: Application
metadata: {{name: schnappy-sonarqube}}
spec:
  sources:
    - repoURL: {P}
      path: helm/schnappy-sonarqube
      helm: {{valueFiles: [$values/clusters/production/schnappy-sonarqube/values.yaml]}}
    - {{repoURL: {I}, ref: values}}
""",
    DEV + "schnappy-pr-envs.yaml": f"""kind: ApplicationSet
metadata: {{name: schnappy-pr-envs}}
spec:
  template:
    spec:
      source: {{repoURL: {P}, path: helm/schnappy}}
""",
    DEV + "schnappy-test.yaml": f"""kind: Application
metadata: {{name: schnappy-test}}
spec:
  source: {{repoURL: {P}, path: helm/schnappy-test}}
""",
    DEV + "preview/project.yaml": "kind: AppProject\nmetadata: {name: pr-envs}\n---\nkind: CronJob\nmetadata: {name: sweeper}\n",
    "clusters/production/schnappy-production-apps/values.yaml": "a: 1\n",
    "clusters/production/schnappy-production-data/data.yaml": "a: 1\n",
    "clusters/production/schnappy-test-apps/values.yaml": "a: 1\n",
    # a generated environment only named like the test environment, and a directory named for it that no set generates
    "clusters/production/schnappy-testing-apps/values.yaml": "a: 1\n",
    "clusters/production/schnappy-test-notes/x.yaml": "a: 1\n",
    "clusters/production/woodpecker/manifests/postgres.yaml": "image: postgres@sha256:old\n",
}
infra = repo("infra", infra_files, {
    "woodpecker": {"clusters/production/woodpecker/manifests/postgres.yaml": "image: postgres@sha256:new\n"},
    "test-env": {"clusters/production/schnappy-test-apps/values.yaml": "a: 2\n"},
    "a-new-app": {DEV + "paca.yaml": "kind: Application\nmetadata: {name: paca}\n"},
    "production": {"clusters/production/schnappy-production-data/data.yaml": "a: 2\n",
                   "clusters/production/woodpecker-notes.md": "a sibling, not under the path\n"},
})
platform = repo("platform", {"helm/schnappy/values.yaml": "a: 1\n", "helm/schnappy-sonarqube/values.yaml": "b: 1\n",
                             "helm/schnappy-test/values.yaml": "c: 1\n"}, {
    "sonarqube": {"helm/schnappy-sonarqube/templates/setup.yaml": "image: curlimages/curl:8.23.0\n"},
    "shared": {"helm/schnappy/values.yaml": "a: 2\n"},
})
paths = m.development_paths(infra, "main")
check("the production set leaves out the development Application, its folder, the test environment's generated "
      "directory - not one only named like it, not one no set generates, not production's",
      paths, [APPS + "development.yaml", DEV.rstrip("/"), "clusters/production/schnappy-test-apps"])
only = m.development_only(infra, "main", paths)
check("what only the development subset renders: its paths, its apps' sources and $values files - not helm/schnappy "
      "(production's environments render it too), not a production app's path, not a chart from a registry",
      sorted(only), sorted({("infra", p) for p in paths} | {
          ("infra", "clusters/production/woodpecker/manifests"), ("infra", "clusters/production/woodpecker/values.yaml"),
          ("infra", "clusters/production/schnappy-sonarqube/values.yaml"), ("platform", "helm/schnappy-sonarqube"),
          ("platform", "helm/schnappy-test")}))
bare = repo("bare", {APPS + "velero.yaml": "kind: Application\nmetadata: {name: velero}\n"}, {})
try:
    m.development_paths(bare, "main")
    r = None
except SystemExit as e:
    r = str(e.code)
check("an infra with no development subset: stopped, said - never a production copy holding all of it",
      r is not None and "no development subset" in r, True)
# main(): the set's refusals before anything is pushed
class Stop(Exception):
    pass
def api(*a, **k):
    raise Stop()
m.api = api
m.WORK = os.path.join(W, "work")
def mirror(infra_ref, platform_ref, *extra):
    sys.argv = ["mirror", "--forgejo", "192.168.56.20:3000", "--infra", infra, "--platform", platform,
                "--infra-ref", infra_ref, "--platform-ref", platform_ref, *extra]
    from io import StringIO
    out, real = StringIO(), sys.stdout
    sys.stdout = out
    try:
        m.main()
        r = "pushed"
    except Stop:
        r = "mirrored"
    except SystemExit as e:
        r = str(e.code)
    finally:
        sys.stdout = real
    return r, out.getvalue()
for ref, path in (("woodpecker", "clusters/production/woodpecker/manifests/postgres.yaml"),
                  ("test-env", "clusters/production/schnappy-test-apps/values.yaml"),
                  ("a-new-app", DEV + "paca.yaml")):
    r, _ = mirror(ref, "main")
    check(f"a production copy: infra's {ref} change refused, its path named, a development copy named",
          (r.startswith("REFUSED"), path in r, "SET=development" in r), (True, True, True))
    check(f"  a development copy: the same change mirrored", mirror(ref, "main", "--set", "development")[0], "mirrored")
r, _ = mirror("main", "sonarqube")
check("a production copy: platform's SonarQube change refused, named",
      (r.startswith("REFUSED"), "helm/schnappy-sonarqube/templates/setup.yaml" in r), (True, True))
check("  a development copy: mirrored", mirror("main", "sonarqube", "--set", "development")[0], "mirrored")
r, out = mirror("production", "shared")
check("a production copy: a change to production's paths and the chart both subsets render mirrored, the set said "
      "with what it leaves out", (r, "the copy's set: production - left out: " + ", ".join(paths) in out), ("mirrored", True))
r, out = mirror("main", "main", "--set", "development")
check("a development copy of main: mirrored, said as all of ten", (r, "the copy's set: development - all of ten" in out),
      ("mirrored", True))
print("mirror-set: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_MIRROR_SET
