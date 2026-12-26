#!/usr/bin/env bash
# The upgrade cycle's proof of one Renovate unit on the built Vagrant copy: the unit's branch, renovate/<unit>, fetched
# from origin in infra, platform and ops; infra's and platform's mirrored onto the copy with every check (task
# test:copy:change), then each ops part the unit moves run as production would run it (task test:copy:playbook): the
# ops checkout's playbook (main's), the unit's new values from its own branch handed to it (-e, a vars file beside) -
# the ops checkout stays as it is; a unit moving istiod's chart, every sidecar brought to it after (restart-mesh-workloads.yml).
# A changed ops value with no known proof is refused: the unit is not proven, never
# waved through; so is a value that is no version or hash (the values reach Ansible on this workstation, where the
# operator's ssh, kube and Vault are in reach: a Jinja expression in one, or a connection setting, would run here).
#
# Usage: scripts/copy-unit.sh <unit> [--plan]     --plan: what it would run, one task a line; runs nothing
# Env:   COPY_UNIT_SRC (the directory holding infra, platform and ops - default this repo's parent; the harness's own)
#        COPY_UNIT_PINS (the build-hash check's command - default scripts/renovate-checksums.py; the harness's stub)
#        COPY_UNIT_FOLLOW (the proof's record for the copy's follow - default scripts/copy-follow.sh; the harness's stub)
set -euo pipefail
export LC_ALL=C.UTF-8  # its proof steps run Ansible, which refuses any locale encoding but UTF-8 (LC_ALL=C: 'Detected None')
unit=${1:-}
mode=${2:-run}
[[ $unit =~ ^[a-z0-9][a-z0-9.-]*$ ]] || { echo "REFUSED: copy-unit.sh <unit> [--plan] - a unit's name (renovate/<it>), not '$unit'"; exit 2; }
[[ $mode == run || $mode == --plan || $mode == --production ]] \
  || { echo "REFUSED: copy-unit.sh <unit> [--plan | --production] - not '$mode'"; exit 2; }
ops=$(cd "$(dirname "$0")/.." && pwd)
src=${COPY_UNIT_SRC:-$(dirname "$ops")}
ops_repo=$src/ops
branch=renovate/$unit
py=$ops/deploy/ansible/venv/bin/python3
[ -x "$py" ] || py=python3

# the unit's branch in each repo, fetched (a repo the unit does not touch has none: main stands for it)
ref_of() {
  local repo=$1
  if git -C "$repo" ls-remote --exit-code --heads origin "$branch" > /dev/null 2>&1; then
    git -C "$repo" fetch -q origin "+refs/heads/$branch:refs/heads/$branch"
    echo "$branch"
  else
    echo main
  fi
}
infra_ref=$(ref_of "$src/infra")
platform_ref=$(ref_of "$src/platform")
ops_ref=$(ref_of "$ops_repo")
if [ "$infra_ref" = main ] && [ "$platform_ref" = main ] && [ "$ops_ref" = main ]; then
  echo "REFUSED: no branch $branch in infra, platform or ops - no such unit"
  exit 1
fi

# what vouches for the build hashes - the vendors' keys, the script that checks them, the one command Renovate may run -
# is the operator's: a unit's branch that changes it is refused, never proven
if [ "$ops_ref" != main ]; then
  trust=$(git -C "$ops_repo" diff --name-only "main...$branch" -- renovate/keys scripts/renovate-checksums.py \
    renovate/allowed-commands.json)
  if [ -n "$trust" ]; then
    echo "REFUSED: $branch changes what vouches for the build hashes ($(echo $trust)) - the operator's, never a unit's"
    exit 1
  fi
fi

# Istio's sidecars. A unit moving istiod's chart (infra's istiod app) is proven with every meshed pod's proxy on the
# chart's version: production's restart-mesh-workloads.yml on the copy after Argo applied the chart (the data tier one
# workload at a time, then the rest, until every sidecar runs that version), and task deploy:mesh:restart in production
# (the runner's apply). Proven without it - istiod 1.32 against the 1.31 proxies alone - production's pods, the data
# stores among them, would take the unproven proxy whenever each rescheduled, and the old proxy left in production's
# inventory would block every later copy build (the istio-1.32 review's CRITICAL, 2026-11-20). Ops restates the version
# (defaults-follow-production): an ops istio_version that is not the chart's, or one moving without it, is refused.
istio_to=""
if [ "$infra_ref" != main ]; then
  istio_to=$(INFRA="$src/infra" BRANCH="$branch" "$py" - <<'PY'
import os, re, subprocess, sys
import yaml
APP = "clusters/production/argocd/apps/istiod.yaml"
INFRA, BRANCH = os.environ["INFRA"], os.environ["BRANCH"]
def chart(ref):
    r = subprocess.run(["git", "-C", INFRA, "show", f"{ref}:{APP}"], capture_output=True, text=True)
    if r.returncode != 0:
        return None
    spec = (yaml.safe_load(r.stdout) or {}).get("spec") or {}
    revs = [str(s.get("targetRevision")) for s in spec.get("sources") or [spec.get("source") or {}]
            if s.get("chart") == "istiod"]
    if len(revs) != 1:
        print(f"REFUSED: {APP} at {ref} holds {len(revs)} istiod charts, not one")
        sys.exit(1)
    return revs[0]
# what the unit changes, as copy-unit.sh reads every change (main...branch): its merge base against its tip - a branch cut
# before main moved Istio still reads the old version at its tip, a move it never made (a downgrade planned)
if not subprocess.run(["git", "-C", INFRA, "diff", "--name-only", f"main...{BRANCH}", "--", APP], capture_output=True,
                      text=True, check=True).stdout.split():
    sys.exit(0)
base = subprocess.run(["git", "-C", INFRA, "merge-base", "main", BRANCH], capture_output=True, text=True,
                      check=True).stdout.strip()
old, new = chart(base), chart(BRANCH)
if new != old:
    if new is None or not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", new, re.ASCII):
        print(f"REFUSED: istiod's chart on the branch is no X.Y.Z version ({new!r})")
        sys.exit(1)
    print(new)
PY
  ) || { echo "$istio_to"; exit 1; }
fi
if [ -n "$istio_to" ]; then
  for f in deploy/ansible/playbooks/setup-istio.yml deploy/ansible/playbooks/setup-kubeadm.yml; do
    v=$({ git -C "$ops_repo" show "$ops_ref:$f" 2> /dev/null || true; } | "$py" -c 'import sys, yaml
d = yaml.safe_load(sys.stdin) or []
print(((d[0].get("vars") or {}) if isinstance(d, list) and d and isinstance(d[0], dict) else {}).get("istio_version", ""))')
    if [ -n "$v" ] && [ "$v" != "$istio_to" ]; then
      echo "REFUSED: $branch moves istiod's chart to $istio_to, ops' istio_version in $f is $v (defaults-follow-production: its copy build and pre-pulled images would be another Istio)"
      exit 1
    fi
  done
fi

# every other value ops restates from a production Argo chart (FOLLOW below) equals that chart's targetRevision at the
# unit's refs - infra's app at its ref, ops' value at its ref: an infra unit moving a chart without ops' restatement (or
# the other way round) builds the copy on one version and runs production on another (the wave-patches review,
# 2026-11-27: only istio_version was held so)
if [ "$infra_ref" != main ] || [ "$ops_ref" != main ]; then
  follow_bad=$(INFRA="$src/infra" INFRA_REF="$infra_ref" OPS="$ops_repo" OPS_REF="$ops_ref" "$py" - <<'PY'
import os, subprocess, yaml
INFRA, INFRA_REF, OPS, OPS_REF = (os.environ[k] for k in ("INFRA", "INFRA_REF", "OPS", "OPS_REF"))
APPS, KUBEADM = "clusters/production/argocd/apps", "deploy/ansible/playbooks/setup-kubeadm.yml"
CHARTS = {"cert_manager_version": "cert-manager", "external_secrets_chart_version": "external-secrets",
          "metrics_server_chart_version": "metrics-server", "cnpg_chart_version": "cloudnative-pg",
          "plugin_barman_cloud_chart_version": "plugin-barman-cloud",
          "strimzi_chart_version": "strimzi-kafka-operator", "scylla_operator_chart_version": "scylla-operator",
          "scylla_manager_chart_version": "scylla-manager"}
def show(repo, ref, path):
    r = subprocess.run(["git", "-C", repo, "show", f"{ref}:{path}"], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""
names = subprocess.run(["git", "-C", INFRA, "ls-tree", "--name-only", f"{INFRA_REF}:{APPS}"], capture_output=True, text=True).stdout.split()
revs = {}
for n in names:
    for doc in yaml.safe_load_all(show(INFRA, INFRA_REF, f"{APPS}/{n}")):
        spec = (doc or {}).get("spec") or {} if isinstance(doc, dict) else {}
        for src in spec.get("sources") or [spec.get("source") or {}]:
            if src.get("chart"):
                revs.setdefault(src["chart"], set()).add(str(src.get("targetRevision")))
d = yaml.safe_load(show(OPS, OPS_REF, KUBEADM)) or []
ops_vars = (d[0].get("vars") or {}) if isinstance(d, list) and d and isinstance(d[0], dict) else {}
for var, chart in sorted(CHARTS.items()):
    if var not in ops_vars:
        continue
    got = sorted(revs.get(chart, ()))
    if got != [str(ops_vars[var])]:
        print(f"{var} {ops_vars[var]} ({KUBEADM} at {OPS_REF}), production's Argo chart {chart} {got or 'not found'} (infra at {INFRA_REF})")
# Scylla Manager's backend ScyllaDB: infra pins it by hand in production's scylla-manager values, ops restates it - the
# inventory cannot tell it from the app's ScyllaDB (no namespace), so here it is held to infra's value itself
MANAGER = "clusters/production/scylla-manager/values.yaml"
pinned = (((yaml.safe_load(show(INFRA, INFRA_REF, MANAGER)) or {}).get("scylla") or {}).get("scyllaImage") or {}).get("tag")
if "scylla_manager_scylla_tag" in ops_vars and str(pinned) != str(ops_vars["scylla_manager_scylla_tag"]):
    print(f"scylla_manager_scylla_tag {ops_vars['scylla_manager_scylla_tag']} ({KUBEADM} at {OPS_REF}), production's {MANAGER} "
          f"scylla.scyllaImage.tag {pinned} (infra at {INFRA_REF})")
PY
  ) || { echo "REFUSED: ops' restated Argo chart versions not read"; exit 1; }
  if [ -n "$follow_bad" ]; then
    echo "REFUSED: ops restates production's Argo charts and Scylla Manager's values (defaults-follow-production) and they disagree at the unit's refs - they move together:"
    printf '  %s\n' "$follow_bad"
    exit 1
  fi
fi

steps=()
if [ "$infra_ref" != main ] || [ "$platform_ref" != main ]; then
  steps+=("test:copy:change INFRA_REF=$infra_ref PLATFORM_REF=$platform_ref")
fi

# the ops part: each value the unit's branch changes, mapped to the playbook production runs for it
if [ "$ops_ref" != main ]; then
  # the unit's vars files, read from its branch, where test:copy:playbook reads them (-e @<file>)
  mkdir -p "$ops_repo/.copy"
  out=$(mktemp -d "$ops_repo/.copy/unit-$unit.XXXXXX")
  ops_steps=$(OPS="$ops_repo" BRANCH="$branch" OUT="$out" ISTIO_TO="$istio_to" INFRA="$src/infra" INFRA_REF="$infra_ref" "$py" - <<'PY'
import os, subprocess, sys
import yaml
OPS, BRANCH, OUT = os.environ["OPS"], os.environ["BRANCH"], os.environ["OUT"]
def show(ref, path):
    r = subprocess.run(["git", "-C", OPS, "show", f"{ref}:{path}"], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None
changed = subprocess.run(["git", "-C", OPS, "diff", "--name-only", f"main...{BRANCH}"], capture_output=True, text=True,
                         check=True).stdout.split()
BASE = subprocess.run(["git", "-C", OPS, "merge-base", "main", BRANCH], capture_output=True, text=True,
                      check=True).stdout.strip()
def istio_moves(path):
    """the unit moves ops' istio_version in path: its merge base against its tip (a branch cut before main moved it
    reads the old one, a move it never made)"""
    return play_vars(show(BASE, path) or "").get("istio_version") != play_vars(show(BRANCH, path) or "").get("istio_version")
# the values ops restates from production's Argo charts and Scylla Manager's values (defaults-follow-production): they
# move with the infra unit
FOLLOW = {"cert_manager_version", "external_secrets_chart_version", "metrics_server_chart_version", "istio_version",
          "argocd_chart_version", "cnpg_chart_version", "plugin_barman_cloud_chart_version", "strimzi_chart_version",
          "scylla_operator_chart_version", "scylla_manager_chart_version", "scylla_manager_scylla_tag"}
# what setup-kubeadm.yml installs itself (no Argo app holds it), by its tag: the Gateway API's CRDs (the bundle's hash
# moves with the version) and the local-path provisioner - proven by that tag of the playbook with the branch's values
# (they were in FOLLOW, as if Argo moved them: the Gateway API unit got no step, run by hand in batch-1, 2026-11-29)
KUBEADM_TAGS = {"gateway-api": ("gateway_api_version", "gateway_api_sha256"),
                "local-path": ("local_path_provisioner_version",)}
KUBEADM_TAGGED = {k for keys in KUBEADM_TAGS.values() for k in keys}
# the packages kubeadm's upgrade brings along with Kubernetes (upgrade-kubeadm.yml's minor_packages): no step of their own
KUBEADM_PACKAGES = {"k8s_version", "k8s_cni_version", "k8s_cri_tools_version"}
def play_vars(text):
    doc = yaml.safe_load(text) or []
    return (doc[0].get("vars") or {}) if isinstance(doc, list) and doc and isinstance(doc[0], dict) else {}
def without_vars(text):
    """the playbook as parsed, its first play's vars left out - what else it changes is a task"""
    doc = yaml.safe_load(text or "") or []
    if isinstance(doc, list) and doc and isinstance(doc[0], dict):
        doc[0] = {k: v for k, v in doc[0].items() if k != "vars"}
    return doc
steps, refused, smokes = [], [], []
import re
VERSION = re.compile(r"[0-9][0-9A-Za-z.+~-]*", re.ASCII)  # a value that reaches a command line: a version, nothing else
def version(v):
    v = str(v)
    if not VERSION.fullmatch(v):
        raise SystemExit(f"REFUSED: the unit's value {v!r} is no version")
    return v
# what a vars file handed to Ansible may change: versions and hashes, under plain keys - never a template (Ansible renders
# a value where it is used: "{{ lookup('pipe', ...) }}" runs on this workstation) nor a connection setting (ansible_*:
# an ssh ProxyCommand runs here too)
PIN = re.compile(r"v?[0-9][0-9A-Za-z.+~-]*|[0-9a-f]{64}", re.ASCII)
KEY = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*", re.ASCII)
def pin(v):
    """a value handed on the command line that is a version or a hash (v1.7.0, v0.0.38, 64 hex digits), else refused"""
    v = str(v)
    if not PIN.fullmatch(v):
        raise SystemExit(f"REFUSED: the unit's value {v!r} is no version or hash")
    return v
def pins(old, new, where):
    bad = []
    def walk(o, n, path):
        if o == n:
            return
        if isinstance(n, dict):
            o = o if isinstance(o, dict) else {}
            for k, v in n.items():
                if not KEY.fullmatch(str(k)) or (not path and str(k).startswith("ansible_")):
                    bad.append(f"{where} {path}{str(k)[:60]!r} (no plain key)")
                else:
                    walk(o.get(k), v, f"{path}{k}.")
        elif isinstance(n, list):
            o = o if isinstance(o, list) else []
            for i, v in enumerate(n):
                walk(o[i] if i < len(o) else None, v, f"{path}{i}.")
        elif n is not None and not isinstance(n, bool) and not PIN.fullmatch(str(n)):
            bad.append(f"{where} {path.rstrip('.')} {str(n)[:60]!r} (no version or hash)")
    walk(old, new, "")
    return bad
def load(text, where):
    try:
        return yaml.safe_load(text or "") or {}
    except yaml.YAMLError as e:  # a tag safe_load does not know (!vault, !unsafe) among them
        raise SystemExit(f"REFUSED: {where} on the branch not read as plain YAML ({str(e).splitlines()[0]})")
def vars_file(values, name):
    """the branch's moved values, written where test:copy:playbook reads them (-e @<file>)"""
    dest = os.path.join(OUT, name)
    with open(dest, "w") as f:
        yaml.safe_dump(values, f, default_flow_style=False)
    return dest
VARS_FILES = {  # a vars file -> its playbook and the arguments production's task passes (the Vagrant ones beside)
    "deploy/ansible/vars/patroni.yml": ("upgrade-patroni.yml", ""),
    "deploy/ansible/vars/vault.yml": ("upgrade-vault.yml", "-e @vars/vault-vagrant.yml"),
    "deploy/ansible/vars/forgejo.yml": ("upgrade-forgejo.yml", ""),
    "deploy/ansible/vars/keycloak.yml": ("upgrade-keycloak.yml", ""),
}
# Consul before Vault: Consul is Vault's storage (and Patroni's DCS)
ORDER = {"upgrade-kubeadm.yml": 0, "setup-kubeadm.yml": 1, "setup-argocd.yml": 2, "upgrade-patroni.yml": 3,
         "upgrade-consul.yml": 4, "upgrade-vault.yml": 5, "upgrade-forgejo.yml": 6, "setup-host-hardening.yml": 7,
         "setup-caddy.yml": 8, "upgrade-keycloak.yml": 9}
# node_exporter and smartctl_exporter on ten: each one's version and the hash that moves with it - production's
# setup-host-hardening.yml on the copy, which checks each download against its hash and each binary's version
NODE_EXPORTER = {"node_exporter_version", "node_exporter_sha256"}
SMARTCTL_EXPORTER = {"smartctl_exporter_version", "smartctl_exporter_sha256"}
HOST_EXPORTERS = NODE_EXPORTER | SMARTCTL_EXPORTER
# the Pis' restore check: the Postgres image it restores production's backups in - production's own, moved with it (its
# data cluster's cnpg.imageName at the unit's infra head), proven by the copy's own restore check run in it on the Pis
# (test:pi-restore-check: the copy's real base backups and WAL restored), installed on production's Pis after the merge
PI_RESTORE = {"pi_restore_check_pg_images"}
PROD_PG = "clusters/production/schnappy-production-data/values.yaml"
def production_pg():
    """production's Postgres image at the unit's infra head (main when it has no infra part), None where not read"""
    r = subprocess.run(["git", "-C", os.environ["INFRA"], "show", f"{os.environ['INFRA_REF']}:{PROD_PG}"], capture_output=True, text=True)
    return ((yaml.safe_load(r.stdout) or {}).get("cnpg") or {}).get("imageName") if r.returncode == 0 else None
# Argo CD itself (no Argo app holds it): its chart default and the image pinned on a chart - setup-argocd.yml on the copy
# with the copy's Vault values (as test:copy:build installs it), its pods restarting
ARGOCD = {"argocd_chart_default", "argocd_image_pins"}
# Caddy on the Pis: its version - production's setup-caddy.yml on the copy's Pis, which installs the version pinned
# (and its Verify play checks that version running)
CADDY = {"caddy_version"}
# Consul's three servers: its version and the zips' hashes that move with it - production's upgrade-consul.yml on the
# copy (setup-consul.yml installs only where Consul is not: a running one moves through the upgrade's rolling order)
CONSUL = {"consul_version", "consul_checksums"}
for path in changed:
    if path == "scripts/upgrade-renovate.sh":
        # Renovate's own image (the copy runs no Renovate): the new image smoke-run here - it starts, its config
        # validator reads both presets and a lookup with it reads the three repos (task test:copy:renovate-image) - one
        # renovate/renovate:x.y.z@sha256 pin, else
        # refused (the wave-patches review, 2026-11-23: it rode a wave unproven)
        image = re.findall(r"(?m)^image=(\S+)$", show(BRANCH, path) or "")
        if len(image) == 1 and re.fullmatch(r"renovate/renovate:\d+\.\d+\.\d+(-full)?@sha256:[0-9a-f]{64}", image[0]):
            smokes.append(f"test:copy:renovate-image IMAGE={image[0]}")
        else:
            refused.append(f"{path} (its image not one renovate/renovate:x.y.z@sha256 pin)")
        continue
    if not path.startswith("deploy/ansible/"):
        # no proof here: refused, never skipped - the Renovate image rode a wave unproven that way (its review,
        # 2026-11-23); anything else Renovate moves outside deploy/ansible needs a proof of its own first
        refused.append(f"{path} (outside deploy/ansible: no proof on the copy)")
        continue
    if path == "deploy/ansible/playbooks/setup-kubeadm.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")  # main's tasks are what the copy runs: a changed task is unproven
        # every value it changes is handed to Ansible somewhere (a FOLLOW value by no-downgrade's loop, run on each
        # tag): a version or a hash, whether or not this proof runs it
        refused += pins(old, new, path)
        for k in sorted(set(old) | set(new)):
            if old.get(k) == new.get(k):
                continue
            if k == "k8s_package_version":
                # the pinned package revision too: the repository's newest may be another (a -1.2 proven, -1.1 pinned)
                steps.append(("upgrade-kubeadm.yml", f"-e k8s_upgrade_to={version(new[k]).split('-')[0]} -e k8s_upgrade_package={version(new[k])}", True))
            elif k == "cilium_version":
                steps.append(("setup-kubeadm.yml", f"--tags cilium -e cilium_version={version(new[k])}", False))
            elif k == "istio_version" and not os.environ["ISTIO_TO"] and istio_moves(path):
                refused.append(f"{path} istio_version (istiod's chart does not move with it)")
            elif k in FOLLOW or k in KUBEADM_PACKAGES or k in KUBEADM_TAGGED:
                continue  # production's Argo charts, the packages kubeadm's upgrade brings along, or a tag's below
            else:
                refused.append(f"{path} {k}")
        for tag, keys in KUBEADM_TAGS.items():
            if any(old.get(k) != new.get(k) for k in keys):
                steps.append(("setup-kubeadm.yml", f"--tags {tag} " + " ".join(f"-e {k}={pin(new.get(k))}" for k in keys), False))
    elif path == "deploy/ansible/playbooks/setup-argocd.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")  # main's tasks are what the copy runs: a changed task is unproven
        elif not moved or set(moved) - ARGOCD:
            refused.append(f"{path} {' '.join(sorted(set(moved) - ARGOCD)) or '(its tasks)'}")
        else:
            version(new["argocd_chart_default"])
            moved_values = {k: new[k] for k in moved if k in new}
            refused += pins({k: old.get(k) for k in moved}, moved_values, path)
            dest = vars_file(moved_values, "setup-argocd-vars.yml")
            steps.append(("setup-argocd.yml", f"-e @{dest} -e @vars/vault-vagrant.yml", True))
    elif path == "deploy/ansible/playbooks/setup-host-hardening.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")
        elif not moved or set(moved) - HOST_EXPORTERS:
            refused.append(f"{path} {' '.join(sorted(set(moved) - HOST_EXPORTERS)) or '(its tasks)'}")
        else:
            for k in sorted(set(moved) & {"node_exporter_version", "smartctl_exporter_version"}):
                version(new[k])
            moved_values = {k: new[k] for k in moved if k in new}
            refused += pins({k: old.get(k) for k in moved}, moved_values, path)
            steps.append(("setup-host-hardening.yml", f"-e @{vars_file(moved_values, 'setup-host-hardening-vars.yml')}", False))
    elif path == "deploy/ansible/playbooks/setup-pi-restore-check.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        prod, images = production_pg(), new.get("pi_restore_check_pg_images") or {}
        major = prod.split(":", 1)[1].split(".")[0] if prod and ":" in prod else None
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")
        elif not moved or set(moved) - PI_RESTORE:
            refused.append(f"{path} {' '.join(sorted(set(moved) - PI_RESTORE)) or '(its tasks)'}")
        elif major is None or images.get(major) != prod:
            refused.append(f"{path} pi_restore_check_pg_images (its {major} not the image production runs: {prod})")
        else:
            smokes.append("test:pi-restore-check -- -e @"
                          + vars_file({"pi_restore_check_pg_images": images}, "setup-pi-restore-check-vars.yml"))
    elif path == "deploy/ansible/playbooks/setup-consul.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")
        elif not moved or set(moved) - CONSUL:
            refused.append(f"{path} {' '.join(sorted(set(moved) - CONSUL)) or '(its tasks)'}")
        else:
            version(new["consul_version"])
            moved_values = {k: new[k] for k in CONSUL if k in new}
            refused += pins({k: old.get(k) for k in moved}, {k: new[k] for k in moved if k in new}, path)
            steps.append(("upgrade-consul.yml", f"-e @{vars_file(moved_values, 'upgrade-consul-vars.yml')}", False))
    elif path == "deploy/ansible/playbooks/setup-caddy.yml":
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")
        elif not moved or set(moved) - CADDY:
            refused.append(f"{path} {' '.join(sorted(set(moved) - CADDY)) or '(its tasks)'}")
        else:
            version(new["caddy_version"])
            moved_values = {k: new[k] for k in moved if k in new}
            refused += pins({k: old.get(k) for k in moved}, moved_values, path)
            steps.append(("setup-caddy.yml", f"-e @{vars_file(moved_values, 'setup-caddy-vars.yml')}", False))
    elif path == "deploy/ansible/playbooks/setup-istio.yml":
        # Istio's version restated from production's istiod chart (defaults-follow-production): it moves with the infra
        # unit, proven by Argo on the copy - no step of its own; anything else in it is unproven
        old, new = play_vars(show("main", path) or ""), play_vars(show(BRANCH, path) or "")
        moved = sorted(k for k in set(old) | set(new) if old.get(k) != new.get(k))
        if without_vars(show("main", path)) != without_vars(show(BRANCH, path)):
            refused.append(f"{path} (its tasks)")
        elif set(moved) - FOLLOW:
            refused.append(f"{path} {' '.join(sorted(set(moved) - FOLLOW))}")
        elif "istio_version" in moved and not os.environ["ISTIO_TO"] and istio_moves(path):
            refused.append(f"{path} istio_version (istiod's chart does not move with it)")
        else:
            refused += pins(old, new, path)
    elif path in VARS_FILES:
        text = show(BRANCH, path)
        if text is None:
            refused.append(f"{path} (gone on the branch)")
            continue
        refused += pins(load(show("main", path), path), load(text, path), path)
        dest = os.path.join(OUT, os.path.basename(path))
        open(dest, "w").write(text)
        playbook, extra = VARS_FILES[path]
        steps.append((playbook, f"-e @{dest} {extra}".strip(), False))
    else:
        refused.append(path)
if refused:
    print("REFUSED: the unit changes ops values with no known proof: " + ", ".join(refused))
    sys.exit(1)
for playbook, args, restarts in sorted(steps, key=lambda s: ORDER[s[0]]):
    print(f"test:copy:playbook PLAYBOOK={playbook} ARGS='{args}'" + (" RESTARTS_EXPECTED=true" if restarts else ""))
for line in smokes:
    print(line)
PY
) || { echo "$ops_steps"; exit 1; }
  while IFS= read -r line; do [ -n "$line" ] && steps+=("$line"); done <<< "$ops_steps"
fi
# the sidecars brought to istiod's new version: after Argo applied the chart (test:copy:change) and any ops part
[ -z "$istio_to" ] || steps+=("test:copy:playbook PLAYBOOK=restart-mesh-workloads.yml ARGS='-e istio_version=$istio_to'")

# the smokes last, after every step that changes the copy: the copy's whole check runs once, after the last of those, and
# a smoke may read what the check makes - the Pis' restore check restores the copy's base backup and etcd snapshot, and
# run before them it found neither (wave-patches, 2026-12-25: "no base backup in postgres-backups")
ordered=()
for s in "${steps[@]}"; do case $s in "test:copy:change "* | "test:copy:playbook "*) ordered+=("$s") ;; esac; done
for s in "${steps[@]}"; do case $s in "test:copy:change "* | "test:copy:playbook "*) ;; *) ordered+=("$s") ;; esac; done
steps=("${ordered[@]}")

if [ "${#steps[@]}" -eq 0 ]; then
  echo "REFUSED: $branch changes nothing a proof runs - nothing to prove"
  exit 1
fi
# --production: production's twin of each proof step, in the proof's order, with the values the proof hands over (the
# same vars files) - what scripts/upgrade-wave.sh runs after the proof, so the order is the proof's and nobody's memory:
#   merge <repo> <branch>   the unit's pull request in infra or platform (Argo applies it)
#   verify                  scripts/upgrade-verify.sh on the merges so far
#   builds-ended            no build running or queued (the sidecars' restart takes the build pods with it)
#   task --yes <production's task> -- <the proof's arguments, the copy's own Vault values left out>
# A step with no production twin known here refuses the whole plan: nothing is guessed.
production_of() {
  local s=$1 playbook args task
  case $s in
    "test:copy:change "*)
      if [[ $s =~ INFRA_REF=([^ ]+) ]] && [ "${BASH_REMATCH[1]}" != main ]; then echo "merge infra ${BASH_REMATCH[1]}"; fi
      if [[ $s =~ PLATFORM_REF=([^ ]+) ]] && [ "${BASH_REMATCH[1]}" != main ]; then echo "merge platform ${BASH_REMATCH[1]}"; fi
      echo verify ;;
    "test:copy:playbook "*)
      [[ $s =~ ^test:copy:playbook\ PLAYBOOK=([a-z-]+\.yml)\ ARGS=\'(.*)\'(\ RESTARTS_EXPECTED=true)?$ ]] || return 1
      playbook=${BASH_REMATCH[1]} args=${BASH_REMATCH[2]}
      args=${args// -e @vars\/vault-vagrant.yml/}
      case $playbook in
        setup-kubeadm.yml) task=deploy:kubeadm ;;
        upgrade-kubeadm.yml) task=deploy:kubeadm:upgrade ;;
        setup-argocd.yml) task=deploy:argocd ;;
        upgrade-patroni.yml) task=deploy:patroni:upgrade ;;
        upgrade-consul.yml) task=deploy:consul:upgrade ;;
        upgrade-vault.yml) task=deploy:vault:upgrade ;;
        upgrade-forgejo.yml) task=deploy:forgejo:upgrade ;;
        upgrade-keycloak.yml) task=deploy:keycloak:upgrade ;;
        setup-host-hardening.yml) task=deploy:host-hardening ;;
        setup-caddy.yml) task=deploy:caddy ;;
        restart-mesh-workloads.yml) echo builds-ended; task=deploy:mesh:restart ;;
        *) return 1 ;;
      esac
      echo "task --yes $task -- $args" ;;
    "test:pi-restore-check -- "*) echo "task --yes deploy:pi-restore-check -- ${s#test:pi-restore-check -- }" ;;
    "test:copy:renovate-image "*) ;;  # Renovate's own image: the next Renovate run uses it, nothing is applied
    *) return 1 ;;
  esac
}
if [ "$mode" = --production ]; then
  for s in "${steps[@]}"; do
    production_of "$s" || { echo "REFUSED: no production twin known for the proof step: $s"; exit 1; }
  done
  exit 0
fi
for s in "${steps[@]}"; do echo "$s"; done
[ "$mode" = run ] || exit 0
# the branch's build hashes, each what its vendor signs, checked against main's keys before anything is proven (a
# Renovate post-upgrade task that failed left the old pins: refused here, by name)
if [ "$ops_ref" != main ]; then
  echo "=== UNIT $unit: its build hashes"
  ${COPY_UNIT_PINS:-python3 -I $ops/scripts/renovate-checksums.py} --check --changed --base main --ref "$branch" \
    --root "$ops_repo" --keys "$ops/renovate/keys" || { echo "REFUSED: $branch's build hashes - not proven"; exit 1; }
fi
# what the unit moves (COPY_UNIT_MOVES, the cycle's) judged once, by the check after the last step that changes the copy
# - an earlier step's check would ask for a later playbook's moves (an infra change before setup-kubeadm's Cilium); an
# image smoke runs no check
moves=${COPY_UNIT_MOVES:-} judge=-1
# a proof begun: the copy is no longer the one a unit was proven on (scripts/copy-follow.sh - the copy follows production
# only from a proof that passed whole)
follow=${COPY_UNIT_FOLLOW:-$ops/scripts/copy-follow.sh}
"$follow" unproven
for i in "${!steps[@]}"; do case ${steps[$i]} in "test:copy:change "* | "test:copy:playbook "*) judge=$i ;; esac; done
for i in "${!steps[@]}"; do
  s=${steps[$i]}
  echo "=== UNIT $unit: task $s"
  if [ "$i" = "$judge" ]; then export COPY_UNIT_MOVES="$moves"; else unset COPY_UNIT_MOVES; fi
  # the copy's whole check once, after the last step that changes the copy: the steps before it run none (CHECK=no).
  # Each step still waits for Argo and every pod itself; a smoke never ran a check
  case $s in "test:copy:change "* | "test:copy:playbook "*) [ "$i" = "$judge" ] || s="$s CHECK=no" ;; esac
  eval "task $s"
done
"$follow" proven "$unit"
echo "=== UNIT $unit PROVEN"
