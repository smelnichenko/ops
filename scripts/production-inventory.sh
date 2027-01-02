#!/usr/bin/env bash
# production-inventory.sh - production's version inventory as it runs now, the record the Vagrant copy is built to and
# judged against. Read-only on production: ten's inventory (scripts/version-inventory.sh; the open preview
# environments left out - no copy has them) and both Pis' (scripts/version-inventory-pi.sh), in two parts: production's
# (the development subset left out, by name as infra's ref holds it - scripts/vagrant-gitops-mirror.py
# --development-names) sorted into tests/ansible/copy/prod-inventory.txt, and what ten holds beyond it, the
# development subset's, into tests/ansible/copy/prod-inventory-development.txt. Then the Pis' service versions
# into tests/ansible/copy/pi-versions.yml: where a Pi runs another Forgejo, Patroni, Vault, Consul, Keycloak or
# versitygw than the playbooks pin (they install their own where a service is missing), the copy is pinned to
# production's - Forgejo and Vault with the amd64 checksum the playbooks verify (the Vagrant VMs are amd64), kept from
# the file when its version is unchanged, else read from the release; versitygw only where its task file has the
# checksums. Both Pis must run the same version of each; a Pi that does not answer, or answers stale or
# not-running, refuses: the copy is not built to a guess.
#
# Usage: scripts/production-inventory.sh
# Env:   PROD_TEN, PROD_PIS (default sm@192.168.11.2; sm@192.168.11.4 sm@192.168.11.6), COPY_INFRA_REF (the infra
#        ref the copy is built from: main), COPY_INFRA_DIR (../infra); tests: INVENTORY_DEVELOPMENT_NAMES
set -euo pipefail
ops=$(cd "$(dirname "$0")/.." && pwd)
cd "$ops"
ten=${PROD_TEN:-sm@192.168.11.2}
read -r -a pis <<< "${PROD_PIS:-sm@192.168.11.4 sm@192.168.11.6}"
ssh_=(ssh -o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=4)
out=tests/ansible/copy/prod-inventory.txt
dev_out=tests/ansible/copy/prod-inventory-development.txt
pins=tests/ansible/copy/pi-versions.yml
mkdir -p .copy
work=$(mktemp -d "$ops/.copy/production-inventory.XXXX")
trap 'rm -rf "$work"' EXIT

# the namespaces no copy has: the preview environments open now (the list read first, on its own: an ssh failing
# inside the pipeline would read as "no preview open")
namespaces=$("${ssh_[@]}" "$ten" 'kubectl get namespaces -o name')
[ -n "$namespaces" ] || { echo "ten listed no namespace"; exit 1; }
previews=$(sed 's#^namespace/##' <<< "$namespaces" | { grep -E '^schnappy-pr-[0-9]+$' || true; } | tr '\n' ' ')
excluded="${previews% }"
development=${INVENTORY_DEVELOPMENT_NAMES:-$(scripts/vagrant-gitops-mirror.py --development-names \
  --infra "${COPY_INFRA_DIR:-$ops/../infra}" --infra-ref "${COPY_INFRA_REF:-main}")}
[ -n "$development" ] || { echo "no development subset read from infra"; exit 1; }
"${ssh_[@]}" "$ten" "INVENTORY_EXCLUDE_NAMESPACES='$excluded' INVENTORY_EXCLUDE_APPS='$development' bash -s" \
  < scripts/version-inventory.sh > "$work/ten"
[ -s "$work/ten" ] || { echo "ten's inventory came back empty"; exit 1; }
"${ssh_[@]}" "$ten" "INVENTORY_EXCLUDE_NAMESPACES='$excluded' bash -s" < scripts/version-inventory.sh > "$work/ten-all"
[ -s "$work/ten-all" ] || { echo "ten's whole inventory came back empty"; exit 1; }
for pi in "${pis[@]}"; do
  "${ssh_[@]}" "$pi" 'sudo -n bash -s' < scripts/version-inventory-pi.sh > "$work/pi.$pi"
  [ -s "$work/pi.$pi" ] || { echo "$pi's inventory came back empty"; exit 1; }
done
# byte order, whoever runs it (the runner's C.UTF-8, a shell's en_US: kagent-crds before kagent or after - a diff of
# nothing but order); every reader sorts again, so the order is the file's own
LC_ALL=C sort -u "$work/ten" "$work"/pi.* > "$work/inventory"
LC_ALL=C sort -u "$work/ten-all" | LC_ALL=C comm -13 "$work/inventory" - > "$work/development"
if grep -E '^pi .* (stale|not-running|unknown)$' "$work/inventory"; then
  echo "a Pi service above is stale, not running or of no known version - production's version is not known: fix the Pi, then read again"
  exit 1
fi
# the Pis' pins from it - both files moved in only once both are written: a failed checksum read leaves neither changed
[ ! -f "$pins" ] || cp "$pins" "$work/pins"
scripts/pi-versions.py "$work/inventory" "$work/pins"
mv "$work/inventory" "$out"
mv "$work/development" "$dev_out"
mv "$work/pins" "$pins"
echo "production's inventory: $(wc -l < "$out") lines -> $out, the development subset's $(wc -l < "$dev_out") -> $dev_out" \
  "(left out: ${excluded:-no preview open}); the Pis' pins -> $pins"
