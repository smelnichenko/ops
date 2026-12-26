#!/usr/bin/env bash
# wave-current.sh - before a wave reads its builds: the local infra and platform mains brought to production's
# (fetched now, fast-forward only - the copy's mirror clones the LOCAL repositories), and the unit's branches judged as
# the copy will judge them (scripts/copy-main-current.sh: each holds production's main, CD's app promotions aside).
# The wave of 2026-12-26 stopped at "the copy ready" twice for these: the mains were where the wave before had left
# them, and the second unit's branches had been cut before the first unit landed.
# Exit: 0 every main at production's and every branch of the unit holding it; 3 a branch behind (the wave has Renovate
# rebase it, then asks again); 1 a main that cannot be brought (not checked out, or no fast-forward).
#
# Usage: scripts/wave-current.sh <unit>
# Env:   WAVE_REPOS (default "../infra ../platform", read from the ops checkout)
set -euo pipefail
unit=${1:?usage: $0 <unit>}
cd "$(dirname "$0")/.."
args=()
for repo in ${WAVE_REPOS:-../infra ../platform}; do
  git -C "$repo" fetch -q --prune origin
  if [ "$(git -C "$repo" rev-parse --abbrev-ref HEAD)" != main ]; then
    echo "$repo: main is not checked out - the wave brings no other branch forward"
    exit 1
  fi
  if ! git -C "$repo" merge -q --ff-only origin/main; then
    echo "$repo: main does not fast-forward to origin/main"
    exit 1
  fi
  args+=("$repo")
  if git -C "$repo" rev-parse -q --verify "origin/renovate/$unit^{commit}" > /dev/null; then
    args+=("$repo:origin/renovate/$unit")
  fi
done
scripts/copy-main-current.sh "${args[@]}" || exit 3
