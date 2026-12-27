#!/usr/bin/env bash
# kagent-setup.sh - the one-time, by-hand part of installing kagent 1.1 on Agent Substrate: what no chart makes
# (kagent's setup/helm page; infra's clusters/production/argocd/apps/kagent.yaml installs the charts). Run against the
# cluster kubectl points at. Safe to run again: each step is skipped when its result exists.
#
#   identity   the certificate and token pools (kubectl-ate), the Secret actor-id-ca-certs, the ConfigMap
#              ate-api-authentication - before the substrate-podcert / substrate applications can start their pods
#   store      the Secret with the bundled RustFS's keys (the chart's fixed evaluation keys)
#   database   each project's setup.sql as the superuser inside kagent-postgres (roles, login users, schemas), CONNECT
#              on the database for the four login users, and the four Secrets with the connection strings. The
#              passwords are made here and go to the database and the Secrets through stdin, printed nowhere. A
#              database made anew (its namespace recreated) gets the roles and all four Secrets again.
#
# kubectl-ate and the two setup.sql are fetched at Substrate's and kagent's release tag into a cache folder and
# checked against the sha256 written here; a new release means new sums (read from the release page).
#
# Usage: scripts/kagent-setup.sh identity|store|database      (task deploy:kagent-setup -- <step>)
set -euo pipefail
KAGENT_VERSION=1.1.0       # the setup.sql of the kagent release whose schema the controller expects (1.1.1: unchanged)
SUBSTRATE_VERSION=1.1.0
cache=${XDG_CACHE_HOME:-$HOME/.cache}/kagent-setup/$SUBSTRATE_VERSION
mkdir -p "$cache/bin" "$cache/sql"
fetch() {   # url, file, sha256
  if ! { [ -f "$2" ] && echo "$3  $2" | sha256sum -c --status; }; then
    curl -fsSL -o "$2.part" "$1"
    echo "$3  $2.part" | sha256sum -c --status || { echo "REFUSED: $1 does not have the sha256 written here" >&2; rm -f "$2.part"; exit 1; }
    mv "$2.part" "$2"
  fi
}
fetch "https://github.com/kagent-dev/substrate/releases/download/v$SUBSTRATE_VERSION/kubectl-ate-linux-amd64" \
  "$cache/bin/kubectl-ate" f5b976de5fd81b217776a983a2481fdb3f1de3be1b049e0f8d6c8af4bb40b98b
chmod +x "$cache/bin/kubectl-ate"
fetch "https://raw.githubusercontent.com/kagent-dev/kagent/refs/tags/v$KAGENT_VERSION/go/core/pkg/postgressetup/setup.sql" \
  "$cache/sql/kagent-setup.sql" ed02e38bd6ae05c6ac9b374610d3728bdb9c8749e238e358b92a146cd1184f59
fetch "https://raw.githubusercontent.com/kagent-dev/substrate/refs/tags/v$SUBSTRATE_VERSION/pkg/postgressetup/setup.sql" \
  "$cache/sql/substrate-setup.sql" 609aa9900dcee152a9e8cc75b9fd6ec57f37e70ed9dfd73c820cf2e2bf310a09
here=$cache
PATH="$cache/bin:$PATH"
step=${1:?identity|store|database}

have() { kubectl get "$1" "$2" -n "$3" > /dev/null 2>&1; }

case "$step" in
identity)
  for ns in podcertificate-controller-system ate-system; do
    kubectl get namespace "$ns" > /dev/null 2>&1 || kubectl create namespace "$ns"
  done
  for pool in service-dns-ca-pool postgres-ca-pool pod-identity-ca-pool; do
    have secret "$pool" podcertificate-controller-system && { echo "have $pool"; continue; }
    kubectl ate admin make-ca-pool --ca-id=1 --key-type=ED25519 --name="$pool" \
      --secret-namespace=podcertificate-controller-system
  done
  have secret actor-id-jwt-pool ate-system && echo "have actor-id-jwt-pool" ||
    kubectl ate admin make-jwt-pool --key-id=1 --name=actor-id-jwt-pool --secret-namespace=ate-system
  have secret actor-id-ca-pool ate-system && echo "have actor-id-ca-pool" ||
    kubectl ate admin make-ca-pool --ca-id=1 --key-type=ED25519 --name=actor-id-ca-pool --secret-namespace=ate-system
  have secret egress-mitm-ca-pool ate-system && echo "have egress-mitm-ca-pool" ||
    kubectl ate admin make-ca-pool --ca-id=1 --key-type=ECDSAP256 --name=egress-mitm-ca-pool --secret-namespace=ate-system
  if have secret actor-id-ca-certs ate-system; then echo "have actor-id-ca-certs"; else
    # the pool's root certificate (public), as PEM
    kubectl get secret actor-id-ca-pool -n ate-system -o jsonpath='{.data.pool}' | base64 --decode |
      jq -r '.CAs[0].RootCertificateDER' | base64 --decode | openssl x509 -inform der -outform pem |
      kubectl create secret generic actor-id-ca-certs -n ate-system --from-file=ca.crt=/dev/stdin
  fi
  if have configmap ate-api-authentication ate-system; then echo "have ate-api-authentication"; else
    issuer=$(kubectl get --raw /.well-known/openid-configuration | jq -r .issuer)
    printf 'jwtProviders:\n- name: kubernetes\n  issuer: %s\n  audiences: [api.ate-system.svc]\n  certificateAuthorityFile: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt\n  discoveryTokenFile: /var/run/secrets/kubernetes.io/serviceaccount/token\n' "$issuer" |
      kubectl create configmap ate-api-authentication -n ate-system --from-file=authentication.yaml=/dev/stdin
  fi
  ;;
store)
  if have secret kagent-rustfs-credentials ate-system; then echo "have kagent-rustfs-credentials"; else
    kubectl create secret generic kagent-rustfs-credentials -n ate-system \
      --from-literal=AWS_ACCESS_KEY_ID=rustfsadmin --from-literal=AWS_SECRET_ACCESS_KEY=rustfsadmin
  fi
  ;;
database)
  # skipped only when the database itself already has the roles AND the Secret is there: a database made anew (its
  # namespace recreated) gets the roles and all four Secrets again, the two in ate-system replaced
  pod=$(kubectl get pods -n kagent -l cnpg.io/cluster=kagent-postgres,cnpg.io/instanceRole=primary -o jsonpath='{.items[0].metadata.name}')
  [ -n "$pod" ] || { echo "no primary pod of kagent-postgres yet"; exit 1; }
  made=$(kubectl exec -n kagent "$pod" -c postgres -- psql -U postgres -d kagent -At -c "select count(*) from pg_roles where rolname in ('kagent_owner_user','substrate_owner_user')")
  if [ "$made" = "2" ] && have secret kagent-postgres-owner kagent; then echo "the roles and the Secrets are there: database step skipped"; exit 0; fi
  ko=$(openssl rand -hex 24); kr=$(openssl rand -hex 24); so=$(openssl rand -hex 24); sr=$(openssl rand -hex 24)
  # the variables each setup.sql asks for, then the script itself: all on stdin, nothing on a command line
  { printf '\\set kagent_schema kagent\n\\set kagent_owner_role kagent_owner\n\\set kagent_owner_user kagent_owner_user\n'
    printf '\\set kagent_readwrite_role kagent_readwrite\n\\set kagent_readwrite_user kagent_readwrite_user\n'
    printf '\\set kagent_owner_password %s\n\\set kagent_readwrite_password %s\n' "$ko" "$kr"
    cat "$here/sql/kagent-setup.sql"; } |
    kubectl exec -i -n kagent "$pod" -c postgres -- psql -U postgres -d kagent --no-psqlrc --set=ON_ERROR_STOP=1 \
      --single-transaction --quiet --file=/dev/stdin
  { printf '\\set substrate_schema substrate\n\\set substrate_owner_role substrate_owner\n\\set substrate_owner_user substrate_owner_user\n'
    printf '\\set substrate_readwrite_role substrate_readwrite\n\\set substrate_readwrite_user substrate_readwrite_user\n'
    printf '\\set substrate_owner_password %s\n\\set substrate_readwrite_password %s\n' "$so" "$sr"
    cat "$here/sql/substrate-setup.sql"; } |
    kubectl exec -i -n kagent "$pod" -c postgres -- psql -U postgres -d kagent --no-psqlrc --set=ON_ERROR_STOP=1 \
      --single-transaction --quiet --file=/dev/stdin
  # CloudNativePG leaves PUBLIC without CONNECT on the database it makes (its access list: temporary tables alone),
  # and the setup scripts count on PostgreSQL's default: without this grant the login users are refused
  # ("permission denied for database", 2026-12-27)
  kubectl exec -n kagent "$pod" -c postgres -- psql -U postgres -d kagent --set=ON_ERROR_STOP=1 --quiet -c \
    "GRANT CONNECT ON DATABASE kagent TO kagent_owner_user, kagent_readwrite_user, substrate_owner_user, substrate_readwrite_user"
  db="kagent-postgres-rw.kagent.svc:5432/kagent?sslmode=require"
  kubectl get namespace ate-system > /dev/null 2>&1 || kubectl create namespace ate-system
  printf 'postgresql://kagent_owner_user:%s@%s' "$ko" "$db" |
    kubectl create secret generic kagent-postgres-owner -n kagent --from-file=ownerConnectionString=/dev/stdin --dry-run=client -o yaml | kubectl apply -f - > /dev/null && echo "secret kagent-postgres-owner set"
  printf 'postgresql://kagent_readwrite_user:%s@%s' "$kr" "$db" |
    kubectl create secret generic kagent-postgres-readwrite -n kagent --from-file=readWriteConnectionString=/dev/stdin --dry-run=client -o yaml | kubectl apply -f - > /dev/null && echo "secret kagent-postgres-readwrite set"
  printf 'postgresql://substrate_owner_user:%s@%s' "$so" "$db" |
    kubectl create secret generic substrate-postgres-owner -n ate-system --from-file=ownerConnectionString=/dev/stdin --dry-run=client -o yaml | kubectl apply -f - > /dev/null && echo "secret substrate-postgres-owner set"
  printf 'postgresql://substrate_readwrite_user:%s@%s' "$sr" "$db" |
    kubectl create secret generic substrate-postgres-readwrite -n ate-system --from-file=readWriteConnectionString=/dev/stdin --dry-run=client -o yaml | kubectl apply -f - > /dev/null && echo "secret substrate-postgres-readwrite set"
  kubectl exec -n kagent "$pod" -c postgres -- psql -U postgres -d kagent -At -c \
    "select string_agg(nspname, ',' order by nspname) from pg_namespace where nspname in ('kagent','substrate')"
  ;;
*) echo "identity|store|database" >&2; exit 2 ;;
esac
