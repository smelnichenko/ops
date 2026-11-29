#!/bin/bash
# setup-kubeadm.yml's pre-pull: the images a cold build pulls before Argo starts their workloads - Cilium's agent and
# operator, and each Istio image the node runs (istiod's pilot, the sidecars' and gateways' proxyv2, istio-cni's
# install-cni: a cold pull of it leaves the node without a CNI agent, and a new meshed pod fails istio-validation
# meanwhile - the istio-1.32 review, 2026-11-29), each at the version the play installs.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
got=$("$PY" - <<'PYPREPULL'
import yaml
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-kubeadm.yml"))
items = []
for p in play:
    for t in p.get("tasks") or []:
        if t.get("name", "").startswith("Pre-pull heavy provisioning images"):
            items = t["loop"]
want = ["quay.io/cilium/cilium:v{{ cilium_version }}", "quay.io/cilium/operator-generic:v{{ cilium_version }}",
        "docker.io/istio/pilot:{{ istio_version }}", "docker.io/istio/proxyv2:{{ istio_version }}",
        "docker.io/istio/install-cni:{{ istio_version }}"]
print("missing: " + ", ".join(w for w in want if w not in items) if not all(w in items for w in want) else "all there")
PYPREPULL
)
if [ "$got" = "all there" ]; then
  echo "PASS the pre-pull holds Cilium's agent and operator, and Istio's pilot, proxyv2 and install-cni at the play's versions"
  echo "kubeadm-prepull: ALL-PASS"
else
  echo "FAIL the pre-pull: $got"
  echo "kubeadm-prepull: 1 FAILED"
  exit 1
fi
