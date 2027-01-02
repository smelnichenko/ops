#!/usr/bin/env bash
# copy-set-inventory.sh - production's inventory for the set the Vagrant copy holds (.copy/copy-set): production's part
# (tests/ansible/copy/prod-inventory.txt) for a production copy, with the development subset's part
# (prod-inventory-development.txt) for a development copy - written to .copy/prod-inventory-set.txt, its path printed.
# A copy with no set recorded, or a set of another name, refused.
#
# Usage: scripts/copy-set-inventory.sh
# Env:   COPY_SET_FILE (.copy/copy-set), COPY_INVENTORY_DIR (tests/ansible/copy), COPY_SET_INVENTORY
#        (.copy/prod-inventory-set.txt)
set -euo pipefail
ops=$(cd "$(dirname "$0")/.." && pwd)
set_file=${COPY_SET_FILE:-$ops/.copy/copy-set}
dir=${COPY_INVENTORY_DIR:-$ops/tests/ansible/copy}
out=${COPY_SET_INVENTORY:-$ops/.copy/prod-inventory-set.txt}
[ -r "$set_file" ] || { echo "REFUSED: no set recorded for the copy ($set_file)" >&2; exit 2; }
set=$(cat "$set_file")
case "$set" in
  production) files=("$dir/prod-inventory.txt") ;;
  development) files=("$dir/prod-inventory.txt" "$dir/prod-inventory-development.txt") ;;
  *) echo "REFUSED: the copy's set is '$set' - production or development" >&2; exit 2 ;;
esac
for f in "${files[@]}"; do [ -s "$f" ] || { echo "REFUSED: $f is empty or missing" >&2; exit 2; }; done
mkdir -p "$(dirname "$out")"
LC_ALL=C sort -u "${files[@]}" > "$out.new"
mv "$out.new" "$out"
echo "$out"
