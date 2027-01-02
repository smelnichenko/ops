#!/bin/bash
# scripts/copy-set-inventory.sh: production's inventory for the copy's set - production's part for a production copy,
# with the development subset's for a development copy, sorted into one file, its path printed; no set recorded, a set
# of another name, a part empty: refused, nothing written.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/inv"
printf 'image b/two 2\nimage a/one 1\n' > "$W/inv/prod-inventory.txt"
printf 'image c/paca 3\nimage a/one 1\n' > "$W/inv/prod-inventory-development.txt"
export COPY_SET_FILE=$W/copy-set COPY_INVENTORY_DIR=$W/inv COPY_SET_INVENTORY=$W/out/set.txt
fails=0
check() {  # name, got, want
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1: got '$2', want '$3'"; fails=$((fails + 1)); fi
}
run() { out=$(bash scripts/copy-set-inventory.sh 2>&1); rc=$?; }
echo production > "$COPY_SET_FILE"; run
check "a production copy: production's part alone, sorted, its path printed" "$rc $out $(paste -sd, "$W/out/set.txt")" \
  "0 $W/out/set.txt image a/one 1,image b/two 2"
echo development > "$COPY_SET_FILE"; run
check "a development copy: both parts, one line each, sorted" "$rc $(paste -sd, "$W/out/set.txt")" \
  "0 image a/one 1,image b/two 2,image c/paca 3"
rm -f "$W/out/set.txt"
rm -f "$COPY_SET_FILE"; run
check "no set recorded: refused, nothing written" "$rc $([ -e "$W/out/set.txt" ] && echo written || echo none)" "2 none"
echo testing > "$COPY_SET_FILE"; run
check "a set of another name: refused, nothing written" "$rc $([ -e "$W/out/set.txt" ] && echo written || echo none)" "2 none"
echo development > "$COPY_SET_FILE"; : > "$W/inv/prod-inventory-development.txt"; run
check "a part empty (never read): refused, nothing written" "$rc $([ -e "$W/out/set.txt" ] && echo written || echo none)" "2 none"
echo "copy-set-inventory: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
