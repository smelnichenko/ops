#!/bin/bash
# scripts/copy-unit.sh - the upgrade cycle's proof of a Renovate unit on the copy - against throwaway repos (an origin
# and a clone each for infra, platform and ops; the unit's branches pushed to origin): its plan (--plan) for an infra
# and platform unit (test:copy:change on the branches, main where a repo has none), an ops Kubernetes bump
# (upgrade-kubeadm with the version, restarts expected), a Cilium bump (setup-kubeadm --tags cilium), a Gateway API or
# local-path bump (setup-kubeadm --tags gateway-api with the bundle's hash, --tags local-path), the Pis' vars
# files (their upgrade playbooks, the branch's file passed, Vault's Vagrant vars beside), several at once in
# production's order; a value production's Argo charts carry (cert_manager_version) no playbook; Scylla Manager's
# backend ScyllaDB tag held to infra's scylla-manager values; refused: a changed
# value with no known proof, a value that is no version, no branch anywhere, a branch that changes nothing a proof
# runs, a name that is no unit's. Argo CD's and node_exporter's new values handed to main's playbook (else main's version
# is proven); a value handed to Ansible that is no version or hash (a template, a connection setting, a YAML tag) and a
# changed task in setup-kubeadm refused. A unit moving istiod's chart: every sidecar brought to the chart's version after
# it (restart-mesh-workloads.yml); refused: ops' istio_version not the chart's, or moving without it, or a chart version
# that is no X.Y.Z.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
OPS=$PWD
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
g() { git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -c advice.detachedHead=false "$@"; }
for r in infra platform ops; do
  g init -q --bare "$W/origin/$r.git"
  g clone -q "$W/origin/$r.git" "$W/src/$r" 2> /dev/null
done
mkdir -p "$W/src/ops/deploy/ansible/playbooks" "$W/src/ops/deploy/ansible/vars" "$W/src/infra/clusters/production/argocd/apps" \
  "$W/src/platform/helm"
cat > "$W/src/ops/deploy/ansible/playbooks/setup-kubeadm.yml" <<'Y'
- name: kubeadm
  hosts: target
  vars:
    k8s_version: "1.36"
    k8s_package_version: "1.36.6-1.1"
    cilium_version: "1.20.4"
    cert_manager_version: "v1.21.3"
    cnpg_chart_version: "0.29.1"
    plugin_barman_cloud_chart_version: "0.9.0"
    istio_version: "1.31.1"
    some_other_version: "1.0"
    gateway_api_version: "v1.7.0"
    gateway_api_sha256: "4e2602c4cbe1afbc394d86f4ac6522e1a5263b01133bba1e40a6d1a549e753a1"
    local_path_provisioner_version: "v0.0.38"
    scylla_manager_scylla_tag: "2026.2.5"
  tasks: []
Y
cat > "$W/src/ops/deploy/ansible/playbooks/setup-argocd.yml" <<'Y'
- name: argocd
  hosts: target
  vars:
    argocd_chart_default: "10.9.7"
    argocd_chart_version: "{{ argocd_version | default(argocd_chart_default) }}"
    argocd_image_pins:
      "10.2.2": v3.4.10
    argocd_namespace: argocd
  tasks: []
Y
cat > "$W/src/ops/deploy/ansible/playbooks/setup-host-hardening.yml" <<'Y'
- name: hardening
  hosts: target
  vars:
    node_exporter_version: "1.12.1"
    node_exporter_sha256: "b51d8a76aa2a9156a55d501aca6276fae09e262259a5e4e831d2c2222f084e63"
    node_exporter_port: 9100
    smartctl_exporter_version: "0.14.0"
    smartctl_exporter_sha256: "875983cd27affc5a682401930e5a8eea3f06c325fe6d6a7228c5547d882685b3"
  tasks: []
Y
cat > "$W/src/ops/deploy/ansible/playbooks/setup-caddy.yml" <<'Y'
- name: caddy
  hosts: pi1,pi2
  vars:
    caddy_version: "2.10.0"
    peer_ip: "10.0.0.2"
  tasks: []
Y
cat > "$W/src/ops/deploy/ansible/playbooks/setup-consul.yml" <<'Y'
- name: consul
  hosts: pi1,pi2,target
  vars:
    consul_version: "1.20.6"
    consul_checksums:
      arm64: 96ba60faadde5d92f36d536818a6382159344983c79529015e5d991fd1199d4b
      amd64: 37fc6f213a44c6db3a2b912966fb1415939e9b189ce1bc1eb07b7f87449a28c2
    consul_datacenter: "schnappy"
  tasks: []
Y
cat > "$W/src/ops/deploy/ansible/playbooks/setup-pi-services.yml" <<'Y'
- name: pi services
  hosts: pi1,pi2
  vars:
    keycloak_db_user: keycloak
  tasks: []
Y
printf 'keycloak_version: "26.5.7"\nkeycloak_sha256: "%s"\n' "$(printf '34%.0s' $(seq 32))" > "$W/src/ops/deploy/ansible/vars/keycloak.yml"
cat > "$W/src/ops/deploy/ansible/playbooks/setup-istio.yml" <<'Y'
- name: istio
  hosts: target
  vars:
    istio_version: "1.31.1"
  tasks: []
Y
printf 'forgejo_version: "15.0.11"\nforgejo_checksums:\n  arm64: %s\n' "$(printf 'cd%.0s' $(seq 32))" > "$W/src/ops/deploy/ansible/vars/forgejo.yml"
printf 'vault_version: "1.21.4"\n' > "$W/src/ops/deploy/ansible/vars/vault.yml"
printf 'patroni_version: "4.1.5"\n' > "$W/src/ops/deploy/ansible/vars/patroni.yml"
echo "image: a:1" > "$W/src/infra/clusters/v.yaml"; echo "image: b:1" > "$W/src/platform/helm/v.yaml"
mkdir -p "$W/src/ops/scripts"; printf 'image=renovate/renovate:44.198.3@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\n' > "$W/src/ops/scripts/upgrade-renovate.sh"
# infra's istiod app as production's: the chart beside the values' git source
cat > "$W/src/infra/clusters/production/argocd/apps/istiod.yaml" <<'Y'
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: istiod
spec:
  sources:
    - repoURL: https://blob.istio.io/istio-release/charts
      chart: istiod
      targetRevision: 1.31.1
    - repoURL: https://git.pmon.dev/schnappy/infra.git
      targetRevision: main
      ref: values
Y
# the charts ops restates (setup-kubeadm's cert_manager_version, cnpg_chart_version, plugin_barman_cloud_chart_version)
# as production's Argo apps carry them
for c in "cert-manager cert-manager v1.21.3" "cnpg cloudnative-pg 0.29.1" "plugin-barman-cloud plugin-barman-cloud 0.9.0"; do
  set -- $c
  printf 'apiVersion: argoproj.io/v1alpha1\nkind: Application\nmetadata:\n  name: %s\nspec:\n  sources:\n    - repoURL: https://charts.example\n      chart: %s\n      targetRevision: %s\n' \
    "$1" "$2" "$3" > "$W/src/infra/clusters/production/argocd/apps/$1.yaml"
done
# the Pis' restore check's Postgres pins (17 by its tag, 18 by its digest) and production's data cluster image (infra)
PGA=$(printf 'a%.0s' $(seq 64)) PGB=$(printf 'b%.0s' $(seq 64)) PGC=$(printf 'c%.0s' $(seq 64))
cat > "$W/src/ops/deploy/ansible/playbooks/setup-pi-restore-check.yml" <<Y
- name: restore check
  hosts: pis
  vars:
    pi_restore_check_pg_images:
      "17": "ghcr.io/cloudnative-pg/postgresql:17"
      "18": "ghcr.io/cloudnative-pg/postgresql:18.7-system-trixie@sha256:$PGA"
    pi_restore_check_pg_base_max_age_h: 30
  tasks: []
Y
mkdir -p "$W/src/infra/clusters/production/schnappy-production-data" "$W/src/infra/clusters/production/scylla-manager"
# Scylla Manager's backend ScyllaDB as production's values pin it (ops' scylla_manager_scylla_tag restates it)
printf 'image:\n  tag: 3.12.1\nscylla:\n  scyllaImage:\n    tag: 2026.2.5\n' > "$W/src/infra/clusters/production/scylla-manager/values.yaml"
printf 'cnpg:\n  imageName: ghcr.io/cloudnative-pg/postgresql:18.7-system-trixie@sha256:%s\n' "$PGA" \
  > "$W/src/infra/clusters/production/schnappy-production-data/values.yaml"
for r in infra platform ops; do (cd "$W/src/$r" && g add -A && g commit -qm base && g push -q origin main 2> /dev/null); done
# unit <repo> <unit> <sed on its files> <file>...: the unit's branch on origin, the clone left on main
unit() {
  (cd "$W/src/$1" && g switch -q -c "renovate/$2" && sed -i "$3" "${@:4}" && g commit -qam "$2" && g push -q origin "renovate/$2" 2> /dev/null \
    && g switch -q main && g branch -q -D "renovate/$2")
}
unit infra wave-patches 's/a:1/a:2/' clusters/v.yaml
unit platform wave-patches 's/b:1/b:2/' helm/v.yaml
unit infra observability 's/a:1/a:3/' clusters/v.yaml
unit ops kubernetes-1.36.7 's/1.36.6-1.1/1.36.7-1.1/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops cilium-1.21 's/"1.20.4"/"1.21.0"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops forgejo 's/15.0.11/15.0.12/' deploy/ansible/vars/forgejo.yml
unit ops vault 's/1.21.4/1.21.5/' deploy/ansible/vars/vault.yml
unit ops follows 's/v1.21.3/v1.21.4/' deploy/ansible/playbooks/setup-kubeadm.yml
unit infra cnpg-chart 's/targetRevision: 0.29.1/targetRevision: 0.29.2/' clusters/production/argocd/apps/cnpg.yaml
unit infra cnpg-both 's/targetRevision: 0.29.1/targetRevision: 0.29.2/' clusters/production/argocd/apps/cnpg.yaml
unit ops cnpg-both 's/cnpg_chart_version: "0.29.1"/cnpg_chart_version: "0.29.2"/' deploy/ansible/playbooks/setup-kubeadm.yml
# the Barman Cloud plugin's chart beside the operator's (2026-12-12): restated the same way
unit infra plugin-chart 's/targetRevision: 0.9.0/targetRevision: 0.9.1/' clusters/production/argocd/apps/plugin-barman-cloud.yaml
unit infra plugin-both 's/targetRevision: 0.9.0/targetRevision: 0.9.1/' clusters/production/argocd/apps/plugin-barman-cloud.yaml
unit ops plugin-both 's/plugin_barman_cloud_chart_version: "0.9.0"/plugin_barman_cloud_chart_version: "0.9.1"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops unknown 's/"1.0"/"1.1"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops bad-value 's/"1.20.4"/"1.21.0; rm -rf x"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops argocd 's/"10.9.7"/"10.18.0"/' deploy/ansible/playbooks/setup-argocd.yml
unit ops argocd-pin 's/v3.4.10/v3.4.11/' deploy/ansible/playbooks/setup-argocd.yml
unit ops argocd-ns 's/argocd_namespace: argocd/argocd_namespace: elsewhere/' deploy/ansible/playbooks/setup-argocd.yml
unit ops argocd-tasks 's/tasks: \[\]/tasks: [{debug: {msg: x}}]/' deploy/ansible/playbooks/setup-argocd.yml
unit ops argocd-bad 's/"10.9.7"/"10.18.0 -e x=y"/' deploy/ansible/playbooks/setup-argocd.yml
unit ops node-exporter 's/"1.12.1"/"1.13.0"/; s/b51d8a76aa2a9156a55d501aca6276fae09e262259a5e4e831d2c2222f084e63/'"$(printf 'ab%.0s' $(seq 32))"'/' deploy/ansible/playbooks/setup-host-hardening.yml
unit ops node-exporter-port 's/node_exporter_port: 9100/node_exporter_port: 9101/' deploy/ansible/playbooks/setup-host-hardening.yml
unit ops smartctl-exporter 's/"0.14.0"/"0.15.0"/; s/875983cd27affc5a682401930e5a8eea3f06c325fe6d6a7228c5547d882685b3/'"$(printf 'cd%.0s' $(seq 32))"'/' deploy/ansible/playbooks/setup-host-hardening.yml
unit ops smartctl-exporter-bad 's/"0.14.0"/"{{ lookup(1) }}"/' deploy/ansible/playbooks/setup-host-hardening.yml
unit infra pi-pin "s/$PGA/$PGB/" clusters/production/schnappy-production-data/values.yaml
unit ops pi-pin "s/$PGA/$PGB/" deploy/ansible/playbooks/setup-pi-restore-check.yml
unit ops pi-pin-lag "s/$PGA/$PGC/" deploy/ansible/playbooks/setup-pi-restore-check.yml
unit ops pi-pin-other 's/pi_restore_check_pg_base_max_age_h: 30/pi_restore_check_pg_base_max_age_h: 40/' deploy/ansible/playbooks/setup-pi-restore-check.yml
unit ops caddy 's/"2.10.0"/"2.10.2"/' deploy/ansible/playbooks/setup-caddy.yml
unit ops consul 's/"1.20.6"/"1.20.7"/; s/96ba60faadde5d92f36d536818a6382159344983c79529015e5d991fd1199d4b/1111111111111111111111111111111111111111111111111111111111111111/; s/37fc6f213a44c6db3a2b912966fb1415939e9b189ce1bc1eb07b7f87449a28c2/2222222222222222222222222222222222222222222222222222222222222222/' deploy/ansible/playbooks/setup-consul.yml
unit ops consul-dc 's/"1.20.6"/"1.20.7"/; s/"schnappy"/"other"/' deploy/ansible/playbooks/setup-consul.yml
unit ops consul-task 's/"1.20.6"/"1.20.7"/; s/tasks: \[\]/tasks: [{name: x, command: id}]/' deploy/ansible/playbooks/setup-consul.yml
unit ops keycloak 's/"26.5.7"/"26.8.2"/; s/: "3434[34]*"$/: "3333333333333333333333333333333333333333333333333333333333333333"/' deploy/ansible/vars/keycloak.yml
unit ops keycloak-conn 's/^keycloak_version: "26.5.7"$/keycloak_version: "26.8.2"\nansible_ssh_common_args: "1"/' deploy/ansible/vars/keycloak.yml
unit ops keycloak-pis 's/keycloak_db_user: keycloak/keycloak_db_user: other/' deploy/ansible/playbooks/setup-pi-services.yml
unit ops caddy-peer 's/"2.10.0"/"2.10.2"/; s/10.0.0.2/10.0.0.3/' deploy/ansible/playbooks/setup-caddy.yml
unit ops caddy-task 's/"2.10.0"/"2.10.2"/; s/tasks: \[\]/tasks: [{name: x, command: id}]/' deploy/ansible/playbooks/setup-caddy.yml
unit ops caddy-bad 's/"2.10.0"/"2.10.2 -e x=y"/' deploy/ansible/playbooks/setup-caddy.yml
# Renovate's own image (the copy runs no Renovate): a new x.y.z@sha256 pin smoke-run; a tag alone refused
unit ops renovate-image 's/44.198.3@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/44.258.1@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb/' scripts/upgrade-renovate.sh
unit ops renovate-full 's/44.198.3@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/45.6.0-full@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb/' scripts/upgrade-renovate.sh
unit ops renovate-tag 's/44.198.3@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/44.258.1/' scripts/upgrade-renovate.sh
# Istio's version restated in setup-istio.yml and setup-kubeadm.yml moves with infra's istiod chart (wave-patches,
# 2026-11-16): every sidecar brought to it after (the istio-1.32 review, 2026-11-20)
ISTIOD=clusters/production/argocd/apps/istiod.yaml
ISTIO_OPS="deploy/ansible/playbooks/setup-istio.yml deploy/ansible/playbooks/setup-kubeadm.yml"
unit infra istio-follow 's/targetRevision: 1.31.1/targetRevision: 1.31.4/' $ISTIOD
unit ops istio-follow 's/"1.31.1"/"1.31.4"/' $ISTIO_OPS
# a unit with a smoke (Renovate's own image) and a mesh restart: the smoke after every step that changes the copy
unit infra smoke-and-mesh 's/targetRevision: 1.31.1/targetRevision: 1.31.4/' $ISTIOD
(cd "$W/src/ops" && g switch -q -c renovate/smoke-and-mesh && sed -i 's/"1.31.1"/"1.31.4"/' $ISTIO_OPS \
  && sed -i 's/44.198.3@sha256:a\{64\}/44.258.1@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb/' scripts/upgrade-renovate.sh \
  && g commit -qam smoke-and-mesh && g push -q origin renovate/smoke-and-mesh 2> /dev/null && g switch -q main && g branch -q -D renovate/smoke-and-mesh)
unit infra istio-skew 's/targetRevision: 1.31.1/targetRevision: 1.32.0/' $ISTIOD
unit ops istio-skew 's/"1.31.1"/"1.31.4"/' $ISTIO_OPS
unit infra istio-half 's/targetRevision: 1.31.1/targetRevision: 1.31.4/' $ISTIOD
unit ops istio-half 's/"1.31.1"/"1.31.4"/' deploy/ansible/playbooks/setup-istio.yml
unit infra istio-chart-only 's/targetRevision: 1.31.1/targetRevision: 1.31.4/' $ISTIOD
unit infra istio-chart-bad 's/targetRevision: 1.31.1/targetRevision: 1.32/' $ISTIOD
unit infra istio-kubeadm-alone 's/a:1/a:8/' clusters/v.yaml
unit ops istio-kubeadm-alone 's/"1.31.1"/"1.31.4"/' deploy/ansible/playbooks/setup-kubeadm.yml
# cut before main moves Istio (at the end, below): its tips read the old version, a move it never made (the open units
# cut before wave-patches read 1.31.1 at their tips beside main's 1.31.4 - one planned a restart down to 1.31.1)
unit infra stale-other 's/a:1/a:9/; s/targetRevision: 0.29.1/targetRevision: 0.29.3/' clusters/v.yaml clusters/production/argocd/apps/cnpg.yaml
unit ops stale-other 's/"0.29.1"/"0.29.3"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit infra istio-task 's/a:1/a:5/' clusters/v.yaml
# a data operator's chart version restated in setup-kubeadm's play vars moves with infra's chart (2026-11-17)
unit infra data-follow 's/a:1/a:7/; s/targetRevision: 0.29.1/targetRevision: 0.29.2/' clusters/v.yaml clusters/production/argocd/apps/cnpg.yaml
unit ops data-follow 's/"0.29.1"/"0.29.2"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops istio-task 's/"1.31.1"/"1.31.4"/; s/tasks: \[\]/tasks: [{name: x, command: id}]/' deploy/ansible/playbooks/setup-istio.yml
unit ops istio-alone 's/"1.31.1"/"1.31.4"/' deploy/ansible/playbooks/setup-istio.yml
unit infra istio-other 's/a:1/a:6/' clusters/v.yaml
unit ops istio-other 's/istio_version: "1.31.1"/istio_version: "1.31.1"\n    istio_cni_version: "1.31.4"/' deploy/ansible/playbooks/setup-istio.yml
# what the copy hands Ansible on this workstation: a version or a hash, never a template, never a connection setting
# Gateway API's CRDs and local-path's provisioner: setup-kubeadm installs each itself (no Argo app holds them) - a unit
# moving one is proven by its tag of the playbook, never waved through as a chart's restatement (batch-1, 2026-11-29: the
# Gateway API step by hand)
GW_NEW=$(printf 'ab%.0s' $(seq 32))
unit ops gateway-api-1.8 's/"v1.7.0"/"v1.8.0"/; s/4e2602c4cbe1afbc394d86f4ac6522e1a5263b01133bba1e40a6d1a549e753a1/'"$GW_NEW"'/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops gateway-api-bad 's/"v1.7.0"/"v1.8.0 -e x=y"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops gateway-api-gone 's/"v1.7.0"/"v1.8.0"/; /gateway_api_sha256/d' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops local-path 's/"v0.0.38"/"v0.0.39"/' deploy/ansible/playbooks/setup-kubeadm.yml
# Scylla Manager's backend ScyllaDB: ops' tag restates infra's scylla-manager values - the two move together or not at all
unit infra scylla-infra-alone 's/tag: 2026.2.5/tag: 2026.3.4/' clusters/production/scylla-manager/values.yaml
unit infra scylla-both 's/tag: 2026.2.5/tag: 2026.3.4/' clusters/production/scylla-manager/values.yaml
unit ops scylla-both 's/"2026.2.5"/"2026.3.4"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops scylla-ops-alone 's/"2026.2.5"/"2026.3.4"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops vault-jinja 's/"1.21.4"/"{{ lookup('"'"'pipe'"'"', '"'"'id'"'"') }}"/' deploy/ansible/vars/vault.yml
unit ops forgejo-conn 's/^forgejo_version: "15.0.11"$/forgejo_version: "15.0.12"\nansible_ssh_common_args: "1"/' deploy/ansible/vars/forgejo.yml
unit ops forgejo-hash-jinja 's/: cdcd[c-d]*$/: "{{ x }}"/' deploy/ansible/vars/forgejo.yml
unit ops forgejo-vault-tag 's/"15.0.11"/!vault |\n  $ANSIBLE_VAULT;1.1;AES256/' deploy/ansible/vars/forgejo.yml
unit ops argocd-pin-jinja 's/v3.4.10/"{{ lookup('"'"'env'"'"', '"'"'HOME'"'"') }}"/' deploy/ansible/playbooks/setup-argocd.yml
unit ops kubeadm-task 's/tasks: \[\]/tasks: [{name: x, command: id, tags: [cilium]}]/; s/"1.20.4"/"1.21.0"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops kubeadm-follow-jinja 's/"v1.21.3"/"{{ lookup('"'"'pipe'"'"', '"'"'id'"'"') }}"/; s/"1.20.4"/"1.21.0"/' deploy/ansible/playbooks/setup-kubeadm.yml
unit ops argocd-task 's/"10.9.7"/"10.18.0"/; s/tasks: \[\]/tasks: [{name: x, command: id}]/' deploy/ansible/playbooks/setup-argocd.yml
unit ops node-exporter-task 's/"1.12.1"/"1.13.0"/; s/tasks: \[\]/tasks: [{name: x, command: id}]/' deploy/ansible/playbooks/setup-host-hardening.yml
# a vars file as production's is: its unchanged values no versions (an arch, a host name) - its version moved alone
(cd "$W/src/ops" && printf 'vault_version: "1.21.4"\nvault_arch: "arm64"\nvault_pi_dns: "vault.schnappy.io"\nvault_checksums:\n  arm64: %s\n  amd64: %s\nvault_unseal_shares: 3\nvault_tls: true\nvault_peers: ["1.0.0", "1.0.1"]\n' "$(printf 'aa%.0s' $(seq 32))" "$(printf 'bb%.0s' $(seq 32))" > deploy/ansible/vars/vault.yml \
  && g commit -qam "vault vars as production's" && g push -q origin main 2> /dev/null)
unit ops vault-real 's/"1.21.4"/"1.21.5"/; s/  arm64: aa*$/  arm64: '"$(printf 'cc%.0s' $(seq 32))"'/' deploy/ansible/vars/vault.yml
unit ops vault-flag 's/vault_tls: true/vault_tls: false/; s/"1.21.4"/"1.21.5"/' deploy/ansible/vars/vault.yml
unit ops vault-list 's/\["1.0.0", "1.0.1"\]/["1.0.0", "1.0.2"]/; s/"1.21.4"/"1.21.5"/' deploy/ansible/vars/vault.yml
unit ops vault-list-jinja 's/\["1.0.0", "1.0.1"\]/["1.0.0", "{{ x }}"]/' deploy/ansible/vars/vault.yml
unit ops vault-nested-jinja 's/  amd64: bb*$/  amd64: "{{ lookup('"'"'pipe'"'"', '"'"'id'"'"') }}"/' deploy/ansible/vars/vault.yml
(cd "$W/src/ops" && g switch -q -c renovate/pis && sed -i 's/15.0.11/15.0.12/' deploy/ansible/vars/forgejo.yml \
  && sed -i 's/4.1.5/4.1.6/' deploy/ansible/vars/patroni.yml && sed -i 's/1.36.6-1.1/1.36.7-1.1/' deploy/ansible/playbooks/setup-kubeadm.yml \
  && g commit -qam pis && g push -q origin renovate/pis 2> /dev/null && g switch -q main && g branch -q -D renovate/pis)
(cd "$W/src/ops" && g switch -q -c renovate/docs-only && echo x > README && g add README && g commit -qm d \
  && g push -q origin renovate/docs-only 2> /dev/null && g switch -q main && g branch -q -D renovate/docs-only)
# a unit that also changes what vouches for the build hashes (a vendor's key) - the operator's, never a unit's
(cd "$W/src/ops" && g switch -q -c renovate/vault-keyed && sed -i 's/1.21.4/1.21.5/' deploy/ansible/vars/vault.yml \
  && mkdir -p renovate/keys && echo key > renovate/keys/hashicorp.asc && g add -A && g commit -qm k \
  && g push -q origin renovate/vault-keyed 2> /dev/null && g switch -q main && g branch -q -D renovate/vault-keyed)
fails=0
check() { if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "    got:  $2"; echo "    want: $3"; fails=$((fails + 1)); fi; }
plan() { COPY_UNIT_SRC="$W/src" bash "$OPS/scripts/copy-unit.sh" "$1" --plan 2>&1; }
check "infra and platform: test:copy:change on both branches" "$(plan wave-patches)" \
  "test:copy:change INFRA_REF=renovate/wave-patches PLATFORM_REF=renovate/wave-patches"
check "infra alone: platform's main stands for it" "$(plan observability)" \
  "test:copy:change INFRA_REF=renovate/observability PLATFORM_REF=main"
check "Kubernetes: upgrade-kubeadm to the version and its pinned package revision (never the repository's newest), restarts expected" "$(plan kubernetes-1.36.7)" \
  "test:copy:playbook PLAYBOOK=upgrade-kubeadm.yml ARGS='-e k8s_upgrade_to=1.36.7 -e k8s_upgrade_package=1.36.7-1.1' RESTARTS_EXPECTED=true"
check "Cilium: setup-kubeadm's Cilium tasks at the version" "$(plan cilium-1.21)" \
  "test:copy:playbook PLAYBOOK=setup-kubeadm.yml ARGS='--tags cilium -e cilium_version=1.21.0'"
out=$(plan forgejo)
f=$(sed -n "s/^test:copy:playbook PLAYBOOK=upgrade-forgejo.yml ARGS='-e @\([^']*\)'$/\1/p" <<< "$out")
check "Forgejo: upgrade-forgejo with the branch's vars file" "$( [ -n "$f" ] && head -1 "$f")" 'forgejo_version: "15.0.12"'
check "  written in the ops repo's .copy (not this one's)" "$(case "$f" in "$W/src/ops/.copy/"*) echo yes;; *) echo "no: $f";; esac)" yes
out=$(plan vault)
check "Vault: upgrade-vault with the branch's vars, the Vagrant vars beside" \
  "$(sed -E "s/@[^ ]*vault.yml/@VAULT/" <<< "$out")" "test:copy:playbook PLAYBOOK=upgrade-vault.yml ARGS='-e @VAULT -e @vars/vault-vagrant.yml'"
out=$(plan pis)
check "several parts at once: Kubernetes first, then Patroni, then Forgejo (production's order)" \
  "$(sed -nE 's/^test:copy:playbook PLAYBOOK=([a-z-]+\.yml).*/\1/p' <<< "$out" | tr '\n' ' ')" "upgrade-kubeadm.yml upgrade-patroni.yml upgrade-forgejo.yml "
# the copy runs main's playbook: the unit's new values must reach it (-e), or main's version is what gets proven
vars_of() { sed -n "s/^test:copy:playbook PLAYBOOK=$1 ARGS='-e @\([^ ']*\).*/\1/p" <<< "$2"; }
out=$(plan argocd); f=$(vars_of setup-argocd.yml "$out")
check "Argo CD's chart: setup-argocd on the copy with the branch's chart version handed to it, its Vault values beside, its pods restarting" \
  "$(sed "s|@$f|@VARS|" <<< "$out") | $( [ -n "$f" ] && cat "$f")" \
  "test:copy:playbook PLAYBOOK=setup-argocd.yml ARGS='-e @VARS -e @vars/vault-vagrant.yml' RESTARTS_EXPECTED=true | argocd_chart_default: 10.18.0"
out=$(plan argocd-pin); f=$(vars_of setup-argocd.yml "$out")
check "an image pinned on a chart: the same proof, the branch's pins handed to it" "$( [ -n "$f" ] && tr '\n' ' ' < "$f")" \
  "argocd_image_pins:   10.2.2: v3.4.11 "
out=$(plan argocd-ns); rc=$?
check "another setup-argocd value: refused, named" "$rc $(grep -c 'REFUSED.*setup-argocd.yml argocd_namespace' <<< "$out")" "1 1"
out=$(plan argocd-tasks); rc=$?
check "setup-argocd's tasks changed, no value: refused" "$rc $(grep -c 'REFUSED.*setup-argocd.yml (its tasks)' <<< "$out")" "1 1"
out=$(plan argocd-bad); rc=$?
check "Argo CD's chart no version: refused" "$rc $(grep -c 'REFUSED.*no version' <<< "$out")" "1 1"
check "Gateway API: setup-kubeadm's gateway-api tasks, the branch's version and its bundle's hash handed to them" \
  "$(plan gateway-api-1.8)" \
  "test:copy:playbook PLAYBOOK=setup-kubeadm.yml ARGS='--tags gateway-api -e gateway_api_version=v1.8.0 -e gateway_api_sha256=$GW_NEW'"
out=$(plan gateway-api-bad); rc=$?
check "  its version no version (an option in it): refused, nothing run" \
  "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
out=$(plan gateway-api-gone); rc=$?
check "  its bundle's hash gone from the branch: refused, nothing run (never '-e gateway_api_sha256=None')" \
  "$rc $(grep -c "^REFUSED: the unit's value 'None' is no version or hash" <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
check "local-path: setup-kubeadm's local-path tasks at the branch's version" "$(plan local-path)" \
  "test:copy:playbook PLAYBOOK=setup-kubeadm.yml ARGS='--tags local-path -e local_path_provisioner_version=v0.0.39'"
out=$(plan scylla-infra-alone); rc=$?
check "Scylla Manager's backend ScyllaDB moved in infra's values alone: refused, ops' tag and infra's named" \
  "$rc $(grep -c "scylla_manager_scylla_tag 2026.2.5 .*scylla-manager/values.yaml scylla.scyllaImage.tag 2026.3.4" <<< "$out")" "1 1"
out=$(plan scylla-ops-alone); rc=$?
check "  ops' tag moved alone: refused, named" \
  "$rc $(grep -c "scylla_manager_scylla_tag 2026.3.4 .*scylla.scyllaImage.tag 2026.2.5" <<< "$out")" "1 1"
out=$(plan scylla-both); rc=$?
check "  both moved together: no ops step of its own (Argo on the copy)" "$rc $out" \
  "0 test:copy:change INFRA_REF=renovate/scylla-both PLATFORM_REF=main"
out=$(plan follows); rc=$?
check "a value production's Argo charts carry, moved in ops alone: refused - it disagrees with production's chart" \
  "$rc $(grep -c 'cert_manager_version v1.21.4' <<< "$out")" "1 1"
out=$(plan cnpg-chart); rc=$?
check "an infra unit moving a chart ops restates, ops not moved with it: refused, the value and the chart named" \
  "$rc $(grep -c 'REFUSED: ops restates' <<< "$out") $(grep -c "cnpg_chart_version 0.29.1 .*cloudnative-pg \['0.29.2'\]" <<< "$out")" "1 1 1"
out=$(plan cnpg-both); rc=$?
check "  both moved together: not refused for it" "$(grep -c 'REFUSED: ops restates' <<< "$out")" "0"
out=$(plan plugin-chart); rc=$?
check "  the Barman Cloud plugin's chart moved in infra alone: refused, the value and the chart named" \
  "$rc $(grep -c "plugin_barman_cloud_chart_version 0.9.0 .*plugin-barman-cloud \['0.9.1'\]" <<< "$out")" "1 1"
out=$(plan plugin-both); rc=$?
check "  both moved together: no ops step of its own (Argo on the copy)" \
  "$rc $out" "0 test:copy:change INFRA_REF=renovate/plugin-both PLATFORM_REF=main"
out=$(plan unknown); rc=$?
check "a changed value with no known proof: refused, named" "$rc $(grep -c 'REFUSED.*some_other_version' <<< "$out")" "1 1"
out=$(plan bad-value); rc=$?
check "a value that is no version (a command in it): refused" "$rc $(grep -c 'REFUSED.*no version' <<< "$out")" "1 1"
check "Renovate's image moved (x.y.z@sha256): its smoke step - the new image, run and its validator on both presets" \
  "$(plan renovate-image)" "test:copy:renovate-image IMAGE=renovate/renovate:44.258.1@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
check "Renovate's image moved to its -full variant (45's image with Python): its smoke step on that image" \
  "$(plan renovate-full)" "test:copy:renovate-image IMAGE=renovate/renovate:45.6.0-full@sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
out=$(plan renovate-tag); rc=$?
check "Renovate's image moved to a tag alone (no digest): refused, named" "$rc $(grep -c 'REFUSED.*upgrade-renovate.sh (its image not one renovate/renovate:x.y.z@sha256 pin)' <<< "$out")" "1 1"
out=$(plan docs-only); rc=$?
# an ops path outside deploy/ansible (here a README; the Renovate image in scripts/upgrade-renovate.sh rode a wave
# unproven that way, skipped - its review, 2026-11-23): refused by name, never skipped
check "an ops file outside deploy/ansible: refused, named - never skipped" "$rc $(grep -c 'REFUSED.*README (outside deploy/ansible: no proof on the copy)' <<< "$out")" "1 1"
out=$(plan no-such); rc=$?
check "no branch anywhere: refused, no such unit" "$rc $(grep -c 'no such unit' <<< "$out")" "1 1"
out=$(plan 'Bad/Name'); rc=$?
check "a name that is no unit's: refused before anything" "$rc $(grep -c '^REFUSED' <<< "$out")" "2 1"
out=$(plan node-exporter); f=$(vars_of setup-host-hardening.yml "$out")
check "node_exporter's version and its hash: production's setup-host-hardening on the copy, the branch's two handed to it" \
  "$(sed "s|@$f|@VARS|" <<< "$out") | $( [ -n "$f" ] && tr '\n' ' ' < "$f")" \
  "test:copy:playbook PLAYBOOK=setup-host-hardening.yml ARGS='-e @VARS' | node_exporter_sha256: $(printf 'ab%.0s' $(seq 32)) node_exporter_version: 1.13.0 "
# the Pis' restore check's Postgres image: moved to exactly the image production's data cluster runs at the unit's infra
# head, proven by the copy's own restore check run in it (test:pi-restore-check, its vars handed); one production does
# not run, or another value of the playbook: refused
out=$(plan pi-pin); f=$(sed -n "s/^test:pi-restore-check -- -e @\(.*\)$/\1/p" <<< "$out")
check "the Pis' Postgres pin moved with production's image: the copy's restore check run in it, after the infra change" \
  "$(grep -c '^test:copy:change INFRA_REF=renovate/pi-pin' <<< "$out") $(grep -n '' <<< "$out" | grep -E 'test:copy:change|test:pi-restore-check' | cut -d: -f1 | tr '\n' ' ')| $( [ -n "$f" ] && grep -c "18.7-system-trixie@sha256:$PGB" "$f")" \
  "1 1 2 | 1"
out=$(plan pi-pin-lag); rc=$?
check "  a pin production does not run (its data cluster on another digest): refused, named" \
  "$rc $(grep -c 'pi_restore_check_pg_images (its 18 not the image production runs' <<< "$out") $(grep -c 'test:pi-restore-check' <<< "$out")" "1 1 0"
out=$(plan pi-pin-other); rc=$?
check "  another value of the playbook: refused, named" \
  "$rc $(grep -c 'setup-pi-restore-check.yml pi_restore_check_pg_base_max_age_h' <<< "$out")" "1 1"
for u in vault-jinja forgejo-conn forgejo-hash-jinja forgejo-vault-tag argocd-pin-jinja; do
  out=$(plan "$u"); rc=$?
  check "  $u: a value the copy would hand Ansible that is no version or hash (a template, a connection setting, a tag): refused" \
    "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
done
out=$(plan kubeadm-task); rc=$?
check "setup-kubeadm's tasks changed beside its Cilium version (main's tasks are what the copy runs): refused" \
  "$rc $(grep -c 'REFUSED.*setup-kubeadm.yml (its tasks)' <<< "$out")" "1 1"
for u in argocd-task node-exporter-task; do
  out=$(plan "$u"); rc=$?
  check "  $u: its playbook's tasks changed beside its version (production would run them, the copy main's): refused" \
    "$rc $(grep -c '(its tasks)' <<< "$out")" "1 1"
done
out=$(plan kubeadm-follow-jinja); rc=$?
check "a value production's charts carry (no proof of its own) made a template beside a Cilium bump: refused (no-downgrade's loop renders every value)" \
  "$rc $(grep -c 'REFUSED' <<< "$out")" "1 1"
out=$(plan vault-real)
check "a vars file as production's (an arch, a host name, a count, a flag, a list unchanged): its version and hash moved - proven" \
  "$(grep -c '^test:copy:playbook PLAYBOOK=upgrade-vault.yml' <<< "$out")" "1"
for u in vault-flag vault-list; do
  out=$(plan "$u")
  check "  $u: a flag flipped / a list of versions changed beside it - proven (no template in either)" \
    "$(grep -c '^test:copy:playbook PLAYBOOK=upgrade-vault.yml' <<< "$out")" "1"
done
for u in vault-list-jinja vault-nested-jinja; do
  out=$(plan "$u"); rc=$?
  check "  $u: a template inside a list / inside a nested value: refused" "$rc $(grep -c '^REFUSED' <<< "$out")" "1 1"
done
out=$(plan smartctl-exporter); f=$(vars_of setup-host-hardening.yml "$out")
check "smartctl_exporter's version and its hash: production's setup-host-hardening on the copy, the branch's two handed to it" \
  "$(sed "s|@$f|@VARS|" <<< "$out") | $( [ -n "$f" ] && tr '\n' ' ' < "$f")" \
  "test:copy:playbook PLAYBOOK=setup-host-hardening.yml ARGS='-e @VARS' | smartctl_exporter_sha256: $(printf 'cd%.0s' $(seq 32)) smartctl_exporter_version: 0.15.0 "
out=$(plan smartctl-exporter-bad); rc=$?
check "  its version no version (a template): refused" "$rc $(grep -c '^REFUSED' <<< "$out")" "1 1"
out=$(plan node-exporter-port); rc=$?
check "  another of its values (its port): refused, no known proof" "$rc $(grep -c 'node_exporter_port' <<< "$out")" "1 1"
out=$(plan caddy); f=$(vars_of setup-caddy.yml "$out")
check "Caddy's version: production's setup-caddy on the copy's Pis, the branch's version handed to it (it builds the pinned one)" \
  "$(sed "s|@$f|@VARS|" <<< "$out") | $( [ -n "$f" ] && tr '\n' ' ' < "$f")" \
  "test:copy:playbook PLAYBOOK=setup-caddy.yml ARGS='-e @VARS' | caddy_version: 2.10.2 "
out=$(plan consul); f=$(vars_of upgrade-consul.yml "$out")
check "Consul's version: production's upgrade-consul on the copy (the rolling upgrade), the branch's version and hashes handed to it" \
  "$(sed "s|@$f|@VARS|" <<< "$out" | grep upgrade-consul) | $( [ -n "$f" ] && awk '{ gsub(/["\047]/, "") } /consul_version:/ { v = $2 } /amd64:/ { a = substr($2, 1, 4) } /arm64:/ { r = substr($2, 1, 4) } END { print v, a, r }' "$f")" \
  "test:copy:playbook PLAYBOOK=upgrade-consul.yml ARGS='-e @VARS' | 1.20.7 2222 1111"
for u in consul-dc consul-task; do
  out=$(plan "$u"); rc=$?
  check "  $u: another of its values, or its tasks: refused" \
    "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
done
out=$(plan keycloak); f=$(sed -n "s/^test:copy:playbook PLAYBOOK=upgrade-keycloak.yml ARGS='-e @\([^']*\)'$/\1/p" <<< "$out")
check "Keycloak's version: upgrade-keycloak.yml with the branch's vars file (its version and hash)" \
  "$( [ -n "$f" ] && awk '{ gsub(/["\047]/, "") } /keycloak_version:/ { v = $2 } /keycloak_sha256:/ { h = substr($2, 1, 4) } END { print v, h }' "$f")" "26.8.2 3333"
for u in keycloak-conn keycloak-pis; do
  out=$(plan "$u"); rc=$?
  check "  $u: a connection variable smuggled into its vars file, or setup-pi-services changed (no proof): refused" \
    "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
done
for u in caddy-peer caddy-task caddy-bad; do
  out=$(plan "$u"); rc=$?
  check "  $u: another of its values, its tasks, or no version beside it: refused" \
    "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c 'test:copy:playbook' <<< "$out")" "1 1 0"
done
out=$(plan istio-follow); rc=$?
check "Istio's version beside infra's istiod chart: Argo on the copy, then every sidecar brought to the chart's version" \
  "$rc $(tr '\n' '|' <<< "$out")" \
  "0 test:copy:change INFRA_REF=renovate/istio-follow PLATFORM_REF=main|test:copy:playbook PLAYBOOK=restart-mesh-workloads.yml ARGS='-e istio_version=1.31.4'|"
for u in istio-skew:"setup-istio.yml is 1.31.4" istio-half:"setup-kubeadm.yml is 1.31.1" istio-chart-only:"setup-istio.yml is 1.31.1"; do
  out=$(plan "${u%%:*}"); rc=$?
  check "  ${u%%:*}: ops' istio_version not the chart's (${u#*:}) - refused, nothing run" \
    "$rc $(grep -c "REFUSED: renovate/${u%%:*} moves istiod's chart to .*, ops' istio_version in deploy/ansible/playbooks/${u#*:} " <<< "$out") $(grep -c '^test:copy' <<< "$out")" \
    "1 1 0"
done
out=$(plan istio-chart-bad); rc=$?
check "  istiod's chart to no X.Y.Z version (1.32, a float to YAML): refused" \
  "$rc $(grep -c "REFUSED: istiod's chart on the branch is no X.Y.Z version ('1.32')" <<< "$out")" "1 1"
out=$(plan istio-kubeadm-alone); rc=$?
check "  setup-kubeadm's istio_version moving, istiod's chart not: refused" \
  "$rc $(grep -c "REFUSED.*setup-kubeadm.yml istio_version (istiod's chart does not move with it)" <<< "$out")" "1 1"
out=$(plan data-follow); rc=$?
check "a data operator's chart version in setup-kubeadm's play vars beside infra's chart: no ops step of its own (Argo on the copy)" \
  "$rc $out" "0 test:copy:change INFRA_REF=renovate/data-follow PLATFORM_REF=main"
out=$(plan istio-task); rc=$?
check "  setup-istio's tasks changed beside it: refused" "$rc $(grep -c 'REFUSED.*setup-istio.yml (its tasks)' <<< "$out")" "1 1"
out=$(plan istio-other); rc=$?
check "  another value in setup-istio.yml (not a chart's restated version): refused" \
  "$rc $(grep -c 'REFUSED.*setup-istio.yml istio_cni_version' <<< "$out")" "1 1"
out=$(plan istio-alone); rc=$?
check "  setup-istio's version alone, no chart moving with it: refused" \
  "$rc $(grep -c "REFUSED.*setup-istio.yml istio_version (istiod's chart does not move with it)" <<< "$out")" "1 1"
out=$(plan vault-keyed); rc=$?
check "a unit changing the vendors' keys (renovate/keys): refused, never proven" \
  "$rc $(grep -c 'changes what vouches for the build hashes (renovate/keys/hashicorp.asc)' <<< "$out")" "1 1"
# run mode: the branch's build hashes checked (COPY_UNIT_PINS, a stub saying its arguments) before any proof step; a
# check that fails refuses the unit, nothing proven (task, a stub saying what it was asked)
mkdir -p "$W/bin"
# the task stub notes the locale's encoding as Ansible reads it at its start (it refuses any but UTF-8)
printf '#!/bin/bash\necho "task $* moves=${COPY_UNIT_MOVES-unset}" >> "$W/ran"\npython3 -c "import locale; locale.setlocale(locale.LC_ALL, \\"\\"); print(locale.getlocale()[1])" > "$W/locale" 2>&1\nexit "${TASK_RC:-0}"\n' > "$W/bin/task"
# the proof's record for the copy's follow (scripts/copy-follow.sh), a stub saying what it was asked and after how many tasks
printf '#!/bin/bash\necho "$* after $(grep -c "^task" "$W/ran" 2> /dev/null || true) task(s)" >> "$W/follow"\n' > "$W/bin/follow"
printf '#!/bin/bash\necho "pins $*" >> "$W/ran"\nexit "${PINS_RC:-0}"\n' > "$W/bin/pins"
chmod +x "$W/bin/task" "$W/bin/pins" "$W/bin/follow"
runit() { rm -f "$W/ran" "$W/follow"; PATH="$W/bin:$PATH" W="$W" COPY_UNIT_SRC="$W/src" COPY_UNIT_PINS="$W/bin/pins" COPY_UNIT_FOLLOW="$W/bin/follow" \
  bash "$OPS/scripts/copy-unit.sh" "$1" > "$W/run.out" 2>&1; echo $?; }
rc=$(runit vault)
check "run: the build hashes checked first - the branch's changed pins (--check --changed --base main --ref renovate/vault) against main's keys - then the proof; proven" \
  "$rc $(head -1 "$W/ran") | $(sed -n 2p "$W/ran" | cut -d' ' -f1-2) | $(grep -c 'PROVEN' "$W/run.out")" \
  "0 pins --check --changed --base main --ref renovate/vault --root $W/src/ops --keys $OPS/renovate/keys | task test:copy:playbook | 1"
check "  its proof steps in a UTF-8 locale - Ansible refuses any other (LC_ALL=C: 'Detected None', the runner's first build 2026-11-16)" \
  "$(tr -d '-' < "$W/locale" | tr 'A-Z' 'a-z')" "utf8"
check "  the proof recorded for the copy's follow: dropped before the first step, written only when every step passed" \
  "$(tr '\n' '|' < "$W/follow")" "unproven after 0 task(s)|proven vault after $(grep -c '^task' "$W/ran") task(s)|"
rc=$(TASK_RC=1 runit vault)
check "  a step that fails: the unit not proven, no record written (the copy does not follow production from it)" \
  "$rc $(tr '\n' '|' < "$W/follow") $(grep -c 'PROVEN' "$W/run.out")" "1 unproven after 0 task(s)| 0"
rc=$(PINS_RC=1 runit vault)
check "run: a build-hash check that fails refuses the unit - no proof step run" \
  "$rc $(grep -c '^task' "$W/ran") $(grep -c "REFUSED: renovate/vault's build hashes" "$W/run.out")" "1 0 1"
rc=$(runit wave-patches)
check "run: a unit with no ops branch: no build-hash check (infra's and platform's charts carry no ops pin)" \
  "$rc $(grep -c '^pins' "$W/ran")" "0 0"
check "the clones stay on main (the unit's branches fetched beside, never checked out)" \
  "$(for r in infra platform ops; do git -C "$W/src/$r" branch --show-current; done | sort -u)" "main"
# main moves Istio, its chart and ops' restatements together, after stale-other was cut
(cd "$W/src/infra" && sed -i 's/targetRevision: 1.31.1/targetRevision: 1.31.2/' $ISTIOD && g commit -qam istio && g push -q origin main 2> /dev/null)
(cd "$W/src/ops" && sed -i 's/"1.31.1"/"1.31.2"/' $ISTIO_OPS && g commit -qam istio && g push -q origin main 2> /dev/null)
out=$(plan stale-other); rc=$?
check "a unit cut before main moved Istio (its tips read the old version): no move of its own - no restart, no refusal" \
  "$rc $(tr '\n' '|' <<< "$out")" "0 test:copy:change INFRA_REF=renovate/stale-other PLATFORM_REF=main|"
out=$(plan istio-follow); rc=$?
check "  an Istio unit cut before it: its own move (its merge base's 1.31.1 to 1.31.4) - the restart to its version" \
  "$rc $(tr '\n' '|' <<< "$out")" \
  "0 test:copy:change INFRA_REF=renovate/istio-follow PLATFORM_REF=main|test:copy:playbook PLAYBOOK=restart-mesh-workloads.yml ARGS='-e istio_version=1.31.4'|"
out=$(plan smoke-and-mesh)
check "a smoke after every step that changes the copy (the checks run once, after the last of those - a smoke run before them found no backup to restore)" \
  "$(sed -E 's/^(test:[a-z:-]+) (PLAYBOOK=[a-z-]+\.yml)?.*/\1 \2/' <<< "$out" | tr '\n' '|')" \
  "test:copy:change |test:copy:playbook PLAYBOOK=restart-mesh-workloads.yml|test:copy:renovate-image |"
# production's twin of the plan (--production): the proof's order and its values, as scripts/upgrade-wave.sh runs it
prod() { COPY_UNIT_SRC="$W/src" bash "$OPS/scripts/copy-unit.sh" "$1" --production 2>&1; }
check "production's plan: the unit's merges (a repo it does not touch: none), then the verify" "$(prod wave-patches | tr '\n' '|')" \
  "merge infra renovate/wave-patches|merge platform renovate/wave-patches|verify|"
check "  infra alone" "$(prod observability | tr '\n' '|')" "merge infra renovate/observability|verify|"
out=$(prod vault)
check "  a Pi's playbook: production's task, the proof's vars file, the copy's own Vault values left out" \
  "$(sed -E 's/@[^ ]*vault.yml/@VAULT/' <<< "$out")" "task --yes deploy:vault:upgrade -- -e @VAULT"
check "  setup-kubeadm's tagged tasks, Argo CD, Keycloak: their tasks with the proof's arguments" \
  "$(prod gateway-api-1.8 | sed -E 's/ -e gateway_api_sha256=[0-9a-f]+//'; prod argocd | sed -E 's/@[^ ]+/@VARS/'; prod keycloak | sed -E 's/@[^ ]+/@VARS/')" \
  "task --yes deploy:kubeadm -- --tags gateway-api -e gateway_api_version=v1.8.0
task --yes deploy:argocd -- -e @VARS
task --yes deploy:keycloak:upgrade -- -e @VARS"
check "  the sidecars' restart: after the builds have ended; a smoke with nothing to apply: no line" \
  "$(prod smoke-and-mesh | tr '\n' '|')" \
  "merge infra renovate/smoke-and-mesh|verify|builds-ended|task --yes deploy:mesh:restart -- -e istio_version=1.31.4|"
out=$(prod pi-pin); f=$(sed -n "s/^task --yes deploy:pi-restore-check -- -e @\(.*\)$/\1/p" <<< "$out")
check "  the Pis' restore check: production's task with the proof's images, after the merge" \
  "$(grep -c '^merge infra renovate/pi-pin$' <<< "$out") $([ -n "$f" ] && grep -c pi_restore_check_pg_images "$f")" "1 1"
out=$(prod argocd-ns); rc=$?
check "  a unit the proof refuses: refused here the same, nothing planned" "$rc $(grep -c '^REFUSED' <<< "$out") $(grep -c -E '^(task|merge)' <<< "$out")" "1 1 0"
# what the unit moves judged by the check after its last step that changes the copy, never earlier: an earlier step's
# check asked for a later playbook's moves (wave-patches, 2026-11-27: cilium and kube-apiserver "NOT MOVED" at the end
# of test:copy:change, before setup-kubeadm and upgrade-kubeadm ran); a smoke step runs no check
echo "x 1 2" > "$W/moves.txt"
rc=$(COPY_UNIT_MOVES="$W/moves.txt" runit istio-follow)
check "run: the unit's moves handed to its last copy-changing step alone (the change's check before the restart's has none)" \
  "$rc | $(grep '^task' "$W/ran" | sed 's/ .* moves=/ moves=/' | tr '\n' '|')" \
  "0 | task moves=unset|task moves=$W/moves.txt|"
# the copy's whole check once: every copy-changing step but the unit's last is told to run none (CHECK=no) - eleven steps
# each followed by the whole check were eleven times its 23 minutes (wave-patches, 2026-12-25)
check "  the checks once, after the last copy-changing step: the change before the restart told CHECK=no, the restart not" \
  "$(awk '/^task /{print $2 (/ CHECK=no /?" CHECK=no":"")}' "$W/ran" | tr '\n' '|')" \
  "test:copy:change CHECK=no|test:copy:playbook|"
rc=$(COPY_UNIT_MOVES="$W/moves.txt" runit renovate-image)
check "  a unit with no copy-changing step (an image smoke alone): no step handed the moves - none runs the check" \
  "$rc $(grep -c "^task.*moves=$W/moves.txt" "$W/ran")" "0 0"
echo "copy-unit: $([ $fails -eq 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails -eq 0 ]
