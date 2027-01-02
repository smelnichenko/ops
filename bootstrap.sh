#!/bin/bash
# External Secrets' login to the Pi Vault (vault-eso): Vault's Kubernetes auth written for the kube context's cluster,
# the login proven - see setup_vault_eso below.
#
# Prerequisites: kubectl on the cluster Vault serves; ssh to the Pi Vault; vault on PATH.
#
# Usage:
#   ./bootstrap.sh vault-eso     # task deploy:vault-eso

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}[bootstrap]${NC} $*"; }
warn() { echo -e "${YELLOW}[bootstrap]${NC} $*"; }
err()  { echo -e "${RED}[bootstrap]${NC} $*" >&2; }

# --- vault-eso (connect ESO to Pi Vault) ---
setup_vault_eso() {
  log "Configuring ESO → Pi Vault connection..."

  # the first Pi whose Vault serves - unsealed (VAULT_PIS, both by default): Vault and its root token are on both
  # (setup-vault-pi) - pinned to pi1, this step (DR step 5 too) failed while pi1 was down and pi2 served; a Pi that
  # answers with its Vault sealed (a reboot before its unseal) is passed over too. VAULT_PI names one
  local VAULT_PI="${VAULT_PI:-}" pis="${VAULT_PIS:-192.168.11.4 192.168.11.6}" pi
  if [[ -z $VAULT_PI ]]; then
    for pi in $pis; do
      # vault status: 0 unsealed, 2 sealed, 1 not reached (its CA root's alone - read under sudo)
      if ssh -o ConnectTimeout=5 -o BatchMode=yes "sm@${pi}" \
          "sudo VAULT_ADDR=https://127.0.0.1:8200 VAULT_CACERT=/etc/vault.d/tls/ca-cert.pem vault status" > /dev/null 2>&1; then
        VAULT_PI=$pi
        break
      fi
    done
    [[ -n $VAULT_PI ]] \
      || { err "No Pi's Vault serves ($pis: down, or sealed): Vault not reached"; return 1; }
    log "Vault through ${VAULT_PI} (the first Pi whose Vault serves)"
  fi
  # the cluster that Vault serves (K8S_EXPECTED: another pairing): a kube context left on another wrote that one into
  # production's Vault, and the applies below landed there
  local K8S_EXPECTED="${K8S_EXPECTED:-https://192.168.11.2:6443}"
  local K8S_CA K8S_HOST
  K8S_CA=$(kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}') \
    || { err "Cannot read the cluster's CA from the kubeconfig"; return 1; }
  K8S_HOST=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}') \
    || { err "Cannot read the cluster's server from the kubeconfig"; return 1; }
  [[ $K8S_HOST =~ ^https://[A-Za-z0-9.:-]+$ ]] \
    || { err "The cluster's server is not a plain https URL: $K8S_HOST"; return 1; }
  [[ $K8S_HOST == "$K8S_EXPECTED" ]] || {
    err "REFUSED: the kube context's cluster is $K8S_HOST, not $K8S_EXPECTED - the one Vault on $VAULT_PI serves" \
      "(kubectl config use-context; K8S_EXPECTED names another pairing)"
    return 1
  }
  # base64 alone: it goes into the script run as root on the Pi (a line of its own would end that heredoc)
  [[ $K8S_CA =~ ^[A-Za-z0-9+/]+=*$ ]] || { err "The cluster's CA (certificate-authority-data) is not base64"; return 1; }
  # the ExternalSecret that proves External Secrets' login on the new config - one Ready now, picked before anything
  # is written. None Ready (a rebuilt cluster, DR step 5: Vault's config names the old cluster's CA): nothing logs in
  # to lose - switched all the same, proven by one of them
  local es was picked
  picked=$(eso_proof_target) || return 1
  read -r es was <<< "$picked"
  [[ -n $es ]] || log "no ExternalSecret on the store yet (a fresh cluster) - the login is proven when Argo makes them"
  [[ -z $es || $was == ready ]] || warn "no ExternalSecret on the store Ready now (a rebuilt cluster?) - switching" \
    "all the same, proven by $es"
  local work
  work=$(mktemp -d) || return 1
  # this run's own directory, removed however the step ends
  trap 'rm -rf "$work"; trap - RETURN' RETURN

  # Vault's CA read from the Pi now, never a copy kept in a world-writable directory: a planted one made the cluster
  # trust another Vault
  if ! ssh "sm@${VAULT_PI}" "sudo cat /etc/vault.d/tls/ca-cert.pem" > "$work/vault-ca.pem" \
      || [[ ! -s "$work/vault-ca.pem" ]]; then
    err "Cannot read Vault's CA from the Pi (/etc/vault.d/tls/ca-cert.pem)"
    return 1
  fi

  # each step checked and said: bootstrap.sh runs without set -e (`all` goes on past a failed component), and a
  # failed apply went by unnoticed - the Pi's Vault then configured for a cluster that does not trust it
  local VAULT_CA_B64
  VAULT_CA_B64=$(base64 -w0 < "$work/vault-ca.pem") || { err "Cannot encode Vault's CA"; return 1; }

  # Create Vault CA secret in external-secrets namespace
  if ! kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: vault-pi-ca
  namespace: external-secrets
data:
  ca.crt: ${VAULT_CA_B64}
EOF
  then
    err "Cannot apply Secret external-secrets/vault-pi-ca (Vault's CA for ESO)"
    return 1
  fi
  # the same CA for the stale preview environments' sweeper (argocd): it reads Vault verified, not with curl -k. On a
  # new cluster Argo CD's namespace comes later (setup-argocd.yml labels it): made bare here, never applied - an apply
  # would own its labels, and the next one drop setup-argocd's
  if ! kubectl get namespace argocd > /dev/null 2>&1 && ! kubectl create namespace argocd > /dev/null; then
    err "Cannot create namespace argocd (for Vault's CA)"
    return 1
  fi
  if ! kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: vault-pi-ca
  namespace: argocd
data:
  ca.crt: ${VAULT_CA_B64}
EOF
  then
    err "Cannot apply Secret argocd/vault-pi-ca (Vault's CA for the preview environments' sweeper)"
    return 1
  fi

  # External Secrets' account may review tokens: Vault (no reviewer token of its own) reviews the short-lived token ESO
  # logs in with by that same token
  if ! kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: vault-token-reviewer
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: system:auth-delegator
subjects:
  - kind: ServiceAccount
    name: external-secrets
    namespace: external-secrets
EOF
  then
    err "Cannot apply ClusterRoleBinding vault-token-reviewer (ESO's tokens reviewed by Vault)"
    return 1
  fi

  # Vault's Kubernetes auth on the Pi: the script on ssh's stdin, the root token read there (on no command line - any
  # local user reads those in /proc), Vault verified against its CA (its certificate names 127.0.0.1); no
  # token_reviewer_jwt - each client's own token reviews itself. The config before printed first - kept here, said
  # with how to put it back by hand if External Secrets' login on the new one is not proven (a read failing otherwise
  # than "none" writes nothing); the role before the config, so a failure leaves the config as it was. A failure fails
  # the step
  if ! ssh "sm@${VAULT_PI}" "sudo bash -s" > "$work/config-before.json" <<REMOTE; then
set -euo pipefail
umask 077
d=\$(mktemp -d)
trap 'rm -rf "\$d"' EXIT
base64 -d > "\$d/ca.pem" <<'B64'
${K8S_CA}
B64
export VAULT_ADDR=https://127.0.0.1:8200 VAULT_CACERT=/etc/vault.d/tls/ca-cert.pem
VAULT_TOKEN=\$(cat /etc/vault-unseal/root-token)
export VAULT_TOKEN
if ! before=\$(vault read -format=json auth/kubernetes/config 2> "\$d/err"); then
  grep -q 'No value found' "\$d/err" || { cat "\$d/err" >&2; exit 1; }
  before='{}'
fi
printf '%s\n' "\$before"
vault write auth/kubernetes/role/eso-role bound_service_account_names=external-secrets \\
  bound_service_account_namespaces=external-secrets policies=eso-reader ttl=1h > /dev/null
vault write auth/kubernetes/config kubernetes_host='${K8S_HOST}' kubernetes_ca_cert=@"\$d/ca.pem" \\
  disable_local_ca_jwt=true > /dev/null
REMOTE
    err "Configuring Vault's Kubernetes auth on the Pi failed (above)"
    # read before it failed: whether the write was made is not known here (the connection may have dropped after it)
    eso_say_before "$work/config-before.json" "$VAULT_PI"
    return 1
  fi
  if [[ -n $es ]]; then
    eso_switch_proven "$es" "$work/config-before.json" "$VAULT_PI" || return 1
  fi
  log "ESO → Pi Vault configured"
}

# The ExternalSecret proving External Secrets' login on Vault's new config, printed with whether it was Ready: one of
# the store Ready before the switch ("<ns/name> ready"), else the first ("<ns/name> none-ready"); nothing printed on a
# fresh cluster (no ExternalSecret). A read that fails is an error, never "none"
eso_proof_target() {
  local store=vault-backend  # infra's clusters/production/cluster-config/cluster-secret-store.yaml
  local list es
  list=$(kubectl get externalsecret -A -o jsonpath="{range .items[?(@.spec.secretStoreRef.name==\"$store\")]}{.metadata.namespace}/{.metadata.name} {.status.conditions[?(@.type==\"Ready\")].status}{'\n'}{end}") \
    || { err "The ExternalSecrets of $store not listed - nothing switched"; return 1; }
  [[ -n $list ]] || return 0
  es=$(awk '$2 == "True" {print $1; exit}' <<< "$list")
  if [[ -n $es ]]; then
    printf '%s ready\n' "$es"
  else
    printf '%s none-ready\n' "$(awk 'NF {print $1; exit}' <<< "$list")"
  fi
}

# External Secrets' login on Vault's config as just written, proven: the ExternalSecret picked before the switch
# refreshed (External Secrets keeps no Vault token between syncs - each logs in). Not proven: the step fails, Vault's
# config left as written - the one read before the write said with how to put it back by hand
eso_switch_proven() {
  local es=$1 before=$2 pi=$3
  if eso_refreshed "$es"; then
    log "External Secrets logged in on the new config ($es refreshed)"
    return 0
  fi
  err "External Secrets' login on the new config NOT proven - Vault's config left as written; kubectl -n ${es%/*}" \
    "describe externalsecret ${es#*/}"
  eso_say_before "$before" "$pi"
  return 1
}

# One refresh of the ExternalSecret asked for and waited for (ESO_PROOF_SECONDS): its syncedResourceVersion (the
# generation and a hash of its labels and annotations) changed from before the force-sync annotation and Ready - the
# reconcile that saw it began after the annotation, so after Vault's write; a sync already running when Vault was
# written refreshes with the version from before. ESO writes the version on a successful sync alone: one never synced
# (a rebuilt cluster, DR step 5) has none before - any version since is its first sync. Read with a separator (empty
# fields shifted a whitespace split); a read that fails is never "refreshed"
eso_refreshed() {
  local es=$1 line before now ready end
  local path='{.status.syncedResourceVersion}|{.status.conditions[?(@.type=="Ready")].status}'
  if ! line=$(kubectl -n "${es%/*}" get externalsecret "${es#*/}" -o jsonpath="$path"); then
    err "ExternalSecret $es's synced version not read - nothing proven"
    return 1
  fi
  IFS='|' read -r before _ <<< "$line"
  kubectl -n "${es%/*}" annotate externalsecret "${es#*/}" force-sync="$(date +%s)" --overwrite > /dev/null \
    || { err "Cannot ask ExternalSecret $es to refresh"; return 1; }
  end=$((SECONDS + ${ESO_PROOF_SECONDS:-90}))
  while :; do
    if line=$(kubectl -n "${es%/*}" get externalsecret "${es#*/}" -o jsonpath="$path"); then
      IFS='|' read -r now ready <<< "$line"
      [[ -n $now && $now != "$before" && $ready == True ]] && return 0
    fi
    if ((SECONDS >= end)); then
      err "ExternalSecret $es not refreshed since asked (Ready ${ready:-unread}, synced version ${now:-none})"
      return 1
    fi
    sleep 2
  done
}

# Vault's config as read before the write, said with how to put it back by hand - when External Secrets' login on the
# new one is not proven, or this step does not know whether it wrote: its file is this run's, removed as the step ends.
# None of it secret: Vault reads back the cluster's address, its CA and settings, never a token. None there before (a
# fresh Vault): said so
eso_say_before() {
  local before=$1 pi=$2
  [[ -s $before ]] || return 0
  if python3 -c 'import json, sys; sys.exit(1 if json.load(open(sys.argv[1])).get("data") else 0)' "$before" 2> /dev/null
  then
    err "no config there before this run (auth/kubernetes/config on $pi: a fresh Vault) - nothing to put back"
    return 0
  fi
  err "Vault's config before this run (auth/kubernetes/config on $pi) - to put back by hand: its data below, then" \
    "as root on $pi: vault write auth/kubernetes/config - (that JSON on its stdin - never in a file on the Pi)"
  python3 -c 'import json, sys; print(json.dumps(json.load(open(sys.argv[1])).get("data") or {}, indent=1))' \
    "$before" >&2 || cat "$before" >&2
}

# --- Main ---
main() {
  case "${1:-}" in
    vault-eso) setup_vault_eso || { err "vault-eso failed"; exit 1; } ;;
    *)
      err "Usage: $0 vault-eso"
      exit 1
      ;;
  esac
}

main "$@"
