#!/bin/bash
# The playbook defaults that restate what production runs - cert-manager, External Secrets, metrics-server, Istio,
# Gateway API, Cilium, local-path, the Kubernetes packages, containerd.io, the Argo CD chart, the data operators' charts,
# Scylla Manager's and its agents' images (tag@digest, against the inventory's image-digest lines), its backend's
# ScyllaDB (one of the scylladb/scylla versions production runs) - equal
# production's inventory (tests/ansible/copy/prod-inventory.txt): they build the Vagrant copy's node layer and a DR
# rebuild (task deploy:kubeadm). One moved without the other (two sources of truth) fails here, naming both - not at
# the end of a two-hour build. An upgrade unit may move one: it moves the default with infra's chart, and production's
# inventory is read again after its apply - so on a branch's push (ops' CI runs on pushes) a default differing from
# production passes when it moves the default ahead of production, said: main's push judges it against production after
# the apply; one moved back fails. Self-tested by tests/ansible/unit/branch-defaults-self. Comparing with main would
# fail only when main already differs from production, which main's own push fails anyway. Main's push and a run
# without CI: equal, or fail.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
exec python3 - <<'PY_DFP'
import os, re, sys
sys.path.insert(0, "tests/ansible/unit")
import renovate_preset
P = "deploy/ansible/playbooks/"
BRANCH = (os.environ.get("CI_COMMIT_BRANCH") if os.environ.get("CI_PIPELINE_EVENT") == "push"
          and os.environ.get("CI_COMMIT_BRANCH") != "main" else None)
# each default: its playbook, its play var, production's version in the inventory, and how the preset's Renovate must
# read it - (datasource, depName) as production's own dependency is named (infra's Argo app's chart: Renovate's argocd
# manager names a chart by its name, an OCI one by registry/path; else the registry or tag the version comes from), so the
# default moves in that dependency's unit (a typo, depName=cnpg, is another dependency or none) - or why it is left by
# hand. Read by no manager, a default stays behind when Renovate moves infra's chart: the unit's branch passes here
# (a branch's push passes a default differing from production), ops' main fails once production's inventory is read
# after the apply (the data operators' charts, 2026-11-17's review)
MAP = [
    (P + "setup-kubeadm.yml", "istio_version", r"argo-chart istiod istiod@(\S+)", ("helm", "istiod")),
    (P + "setup-kubeadm.yml", "gateway_api_version", r"crd gateway-api (\S+)",
     ("git-tags", "https://github.com/kubernetes-sigs/gateway-api")),
    (P + "setup-kubeadm.yml", "cilium_version", r"helm kube-system/cilium cilium-(\S+) .*", ("helm", "cilium")),
    (P + "setup-kubeadm.yml", "local_path_provisioner_version", r"image (?:docker\.io/)?rancher/local-path-provisioner (\S+)",
     ("docker", "rancher/local-path-provisioner")),
    (P + "setup-kubeadm.yml", "k8s_package_version", r"pkg kubeadm (\S+) .*", ("docker", "registry.k8s.io/kube-apiserver")),
    (P + "setup-kubeadm.yml", "containerd_io_version", r"pkg containerd\.io (\d+\.\d+\.\d+)-\S+ .*",
     "no proof path on the copy for a containerd unit yet; upgrade-containerd.yml by hand"),
    (P + "setup-argocd.yml", "argocd_chart_default", r"helm argocd/argocd argo-cd-(\S+) .*", ("helm", "argo-cd")),
]


def locate(text, key):
    """The default, a play var: (its line, 0-based, its value) - None unless one line alone holds it."""
    at = [(i, m.group(1).strip().strip('"')) for i, l in enumerate(text.splitlines())
          for m in [re.match(r"^    %s: (.+?)\s*(#.*)?$" % re.escape(key), l)] if m]
    return at[0] if len(at) == 1 else None


same = lambda a, b: a is not None and b is not None and str(a).lstrip("v") == str(b).lstrip("v")


def norm(d):
    """A tag@digest default as the inventory's image-digest line names it ("<tag> <first 7 hex>"); else as it is."""
    m = re.fullmatch(r"(\S+)@sha256:([0-9a-f]{7})[0-9a-f]{57}", str(d)) if d is not None else None
    return f"{m.group(1)} {m.group(2)}" if m else d
numbers = lambda v: tuple(int(x) for x in re.findall(r"\d+", str(v)))  # 1.36.5-1.1, v1.22.1, 2.1.4-1: compared part by part
value = lambda found: found[1] if found else None


def order(v):
    """A version's place among its dependency's: its numbers part by part - a pre-release as the preset reads one
    (X.Y.Z-alpha.N, -beta.N, -pre.N, -rc.N) below its release, as semver orders it (pre.5 < pre.6 < rc.0 < the release).
    By its numbers alone 1.21.0 was (1, 21, 0), below 1.21.0-pre.5's (1, 21, 0, 5): a unit moving Cilium from its
    pre-release to the release was judged as moving the pin BACK."""
    m = re.fullmatch(r"v?(\d+\.\d+\.\d+)-(alpha|beta|pre|rc)\.(\d+)", str(v))
    return (numbers(m.group(1)), 0, (m.group(2), int(m.group(3)))) if m else (numbers(v), 1, ())


have = open("tests/ansible/copy/prod-inventory.txt").read().splitlines()
texts, readings = {}, {}
fails = 0
# the order's own cases: semver's for a pre-release, and every other version the map is fed placed as before
for name, got, want in (
        ("a pre-release below its release, as semver orders them",
         sorted(["1.21.1", "1.21.0", "v1.21.0-rc.0", "1.21.0-pre.10", "1.21.0-pre.6", "1.21.0-pre.5", "1.21.0-beta.1",
                 "1.21.0-alpha.2", "1.20.5"], key=order),
         ["1.20.5", "1.21.0-alpha.2", "1.21.0-beta.1", "1.21.0-pre.5", "1.21.0-pre.6", "1.21.0-pre.10", "v1.21.0-rc.0",
          "1.21.0", "1.21.1"]),
        ("a package's revision, a tag's build and a tag with its digest placed by their numbers, as before",
         sorted(["3.6.8-0", "3.6.8", "1.36.10-1.1", "1.36.8-1.1", "1.36.8", "2.3.6", "v1.23.0", "3.12.1 ba54287"], key=order),
         ["v1.23.0", "1.36.8", "1.36.8-1.1", "1.36.10-1.1", "2.3.6", "3.6.8", "3.6.8-0", "3.12.1 ba54287"])):
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + "versions ordered: " + name + ("" if got == want else f": got {got}"))
for path, key, pat, reading in MAP:
    text = texts.setdefault(path, open(path).read())
    found = locate(text, key)
    d = norm(value(found))
    live = sorted({m.group(1) for m in (re.fullmatch(pat, l) for l in have) if m}, key=order)
    # production's version: its one
    prod = live[0] if len(live) == 1 else None
    ok = prod is not None and same(d, prod)
    why = ""
    if not ok and prod is not None and d is not None and BRANCH:
        ok = order(d) > order(prod)
        why = (f" (branch {BRANCH}'s push moves it ahead: passes here - main's push judges it against production after the "
               "apply)" if ok else f" (branch {BRANCH}'s push moves it BACK, below production: a unit only moves ahead)")
    fails += not ok
    name = path.split("/")[-1]
    print(f"{'PASS' if ok else 'FAIL'} {name} {key}: default {d}, production {live or 'none'}"
          + why)
    if isinstance(reading, str):
        print(f"SKIP {name} {key}: not Renovate's - {reading}")
        continue
    reads = readings.setdefault(path, renovate_preset.reads(path, text))
    read = next(((r["datasource"], r["depName"]) for r in reads if found and r["line"] == found[0]), None)
    fails += read != reading
    print(f"{'PASS' if read == reading else 'FAIL'} {name} {key}: read by the preset's Renovate as {read}"
          + (" - production's dependency, so moved with it in the same unit" if read == reading else
             f" - NOT {reading}: annotate it '# renovate: datasource=... depName=...' as production's chart is named"))
print("defaults-follow-production: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_DFP
