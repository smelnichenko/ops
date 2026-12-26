#!/usr/bin/env bash
# copy-follow.sh - the Vagrant copy FOLLOWS production instead of being built anew. A unit is proven on the copy, then
# lands in production in the proof's own order: the copy that proved it is, with production's main on it, production
# again - the same steps taken, in the same order. Until 2026-12-26 every unit began with a build all the same (57 min
# measured that day, the base's snapshot saving 21 of them at best), the owner asking since the 25th that the copy be
# created rarely. test:copy:ready asks here first; the follow itself is the Taskfile's test:copy:follow (main mirrored
# onto the copy, Argo settled on it, then the judge every build ends on: the copy's inventory against production's).
#   proven <unit>   copy-unit.sh, when the unit's whole proof passed: the unit and the commits the copy ran, kept
#   unproven        the record dropped: a proof begun, a follow done or failed, a copy built
#   check           exit 0: the copy can follow, said; exit 3: it cannot, each reason a line (the caller builds):
#       - no unit proven on the copy as it stands, or the copy halted after a run, or a machine not running;
#       - a commit the proof ran is not in production's main (the unit has not landed - the local main, which
#         copy-main-current.sh holds at origin's);
#       - what builds the base moved otherwise than by Renovate's units: a file of it changed outside a commit, or by
#         a commit that is not the bot's, or the Taskfile's base steps changed (copy-snapshot.sh changed, the files
#         against the proven base's list; their commits since the base was saved). A unit's pins in those files the
#         proof applied itself - production's inventory judges that at the follow's end; anything else is in no copy
#         until one is built.
#
# Usage: scripts/copy-follow.sh proven <unit> | unproven | check
# Env:   COPY_DIR (.copy), COPY_FOLLOW_BOT (the author of Renovate's commits, "Renovate Bot"), VIRSH (default
#        "virsh -c qemu:///system"), COPY_INFRA_DIR / COPY_PLATFORM_DIR (as copy-refs.sh: ../infra, ../platform)
set -euo pipefail
cd "$(dirname "$0")/.."
C=${COPY_DIR:-.copy}
D=$C/snapshot
BOT=${COPY_FOLLOW_BOT:-Renovate Bot}
read -r -a VIRSH <<< "${VIRSH:-virsh -c qemu:///system}"
say() { echo "copy-follow: $*"; }
case "${1:-}" in
  proven)
    [ "$#" = 2 ] || { echo "usage: $0 proven <unit>" >&2; exit 2; }
    mkdir -p "$C"
    echo "$2 $(scripts/copy-refs.sh infra) $(scripts/copy-refs.sh platform)" > "$C/copy-proof.new"
    mv "$C/copy-proof.new" "$C/copy-proof"
    say "recorded: $(cat "$C/copy-proof")" ;;
  unproven)
    rm -f "$C/copy-proof" ;;
  check)
    why=()
    unit="" infra="" platform=""
    if [ -s "$C/copy-proof" ]; then read -r unit infra platform < "$C/copy-proof" || true; fi
    [ -n "$unit" ] && [ -n "$infra" ] && [ -n "$platform" ] || why+=("no unit proven on the copy as it stands")
    [ ! -f "$C/copy-used" ] || why+=("the copy was halted after a run")
    mapfile -t machines < <(sed -n 's/^[[:space:]]*config\.vm\.define[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p' Vagrantfile)
    [ "${#machines[@]}" -gt 0 ] || why+=("no machine in the Vagrantfile")
    for m in "${machines[@]}"; do
      id=.vagrant/machines/$m/libvirt/id
      if [ ! -s "$id" ]; then why+=("$m not created"); continue; fi
      st=$(timeout 30 "${VIRSH[@]}" domstate "$(cat "$id")" 2> /dev/null) || st="not read"
      [ "$st" = running ] || why+=("$m is '$st', not running")
    done
    if [ -n "$unit" ]; then
      for pair in "infra:${COPY_INFRA_DIR:-../infra}:$infra" "platform:${COPY_PLATFORM_DIR:-../platform}:$platform"; do
        IFS=: read -r repo dir sha <<< "$pair"
        git -C "$dir" merge-base --is-ancestor "$sha" main 2> /dev/null \
          || why+=("the $repo commit the proof ran (${sha:0:10}) is not in production's main - $unit has not landed")
      done
    fi
    if [ -f "$D/meta" ] && [ -f "$D/tree.list" ]; then
      # when the base was saved, as a date git reads (a bare "@<seconds>" is no date to its --since)
      created=$(date -u -d "@$(awk '$1 == "created" { print $2 }' "$D/meta")" +%Y-%m-%dT%H:%M:%SZ)
      if changed=$(scripts/copy-snapshot.sh changed); then
        while IFS= read -r f; do
          [ -n "$f" ] || continue
          if [ "$f" = Taskfile.yml:base-steps ]; then why+=("the Taskfile's base steps changed since the base was built"); continue; fi
          [ -z "$(git status --porcelain -- "$f")" ] || { why+=("$f differs from its last commit"); continue; }
          authors=$(git log --no-merges --since="$created" --format=%an -- "$f" | sort -u)
          [ -n "$authors" ] || { why+=("$f changed since the base was built, by no commit found"); continue; }
          others=$(grep -vxF "$BOT" <<< "$authors" | paste -sd ',' || true)
          [ -z "$others" ] || why+=("$f changed since the base was built by $others - not a Renovate unit's pin")
        done <<< "$changed"
      else
        why+=("what builds the base not compared with the base's record")
      fi
    else
      why+=("no proven base's record of what built it")
    fi
    if [ "${#why[@]}" -gt 0 ]; then
      say "the copy cannot follow production - it is reverted or built:"
      printf '  - %s\n' "${why[@]}"
      exit 3
    fi
    say "the copy follows production: $unit proven on it (infra ${infra:0:10}, platform ${platform:0:10}), both in production's main; what builds its base moved by Renovate's units alone" ;;
  *) echo "usage: $0 proven <unit> | unproven | check" >&2; exit 2 ;;
esac
