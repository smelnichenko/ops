#!/usr/bin/env bash
# upgrade-riders.sh <unit> <heads file> <riders file> - the riders folded into the unit's branches, as the bot. A rider
# is the operator's pull request that needs a copy run (labelled rides-next-unit, scripts/upgrade-label.py --riders: open,
# onto main, CI green, in a repo the unit has a part in): it is proven with the next unit instead of a run of its own - one
# copy run for everything (operator, 2026-11-29). In each repo with a rider: the riders merged into renovate/<unit> at its
# head (the heads file's), then main when the branch lacks it - one push a repo, so one CI run; a rider already in the
# branch (an earlier run's fold) counted, not merged again. Planned, proven, reviewed and merged as the unit's own from
# then on (scripts/upgrade-cycle.sh); closed after its verify (--close-riders).
#
# Before the first push the unit is labelled stop-updating (Renovate never rewrites the riders out of its branches). Left
# for a later unit, said: a rider that conflicts with the branch, whose head moved since it was read, or whose repo's
# branch moved from its head or conflicts with main.
#
# The riders file is written with the riders now in the unit's branches ("<repo> <number> <head>" a line) - an earlier
# run's still on a branch kept, though not ridden this run - removed when none. Exit 0 nothing pushed, 10 pushed (the
# runner reads the new heads), 1 a failure (the listing not read among them) - what was pushed before it stays (a later
# run counts it as folded).
#
# Env: UPGRADE_FORGEJO_GIT (default https://git.pmon.dev), UPGRADE_FORGEJO_TOKEN (the bot's, never on a command line)
set -uo pipefail
unit=${1:?usage: upgrade-riders.sh <unit> <heads file> <riders file>} heads=${2:?usage} out=${3:?usage}
ops=$(cd "$(dirname "$0")/.." && pwd)
forgejo=${UPGRADE_FORGEJO_GIT:-https://git.pmon.dev}
bot_git() {  # as scripts/upgrade-cycle.sh's: the token through a credential helper of the call's own, to Forgejo's host alone
  local host=${forgejo#*://}; host=${host%%/*}
  GIT_TERMINAL_PROMPT=0 git -c credential.helper= -c "credential.helper=!f() { test \"\$1\" = get || exit 0; h=; while IFS== read -r k v && [ -n \"\$k\" ]; do [ \"\$k\" != host ] || h=\$v; done; test \"\$h\" = $host && printf 'username=renovate-bot\\npassword=%s\\n' \"\$UPGRADE_FORGEJO_TOKEN\"; }; f" "$@"
}
runner_commit() {  # runner_commit <mirror> <tree> <parent> <parent> <message>: a merge commit of the runner's
  env GIT_AUTHOR_NAME="Upgrade Runner" GIT_AUTHOR_EMAIL=upgrade-runner@pmon.dev GIT_COMMITTER_NAME="Upgrade Runner" \
    GIT_COMMITTER_EMAIL=upgrade-runner@pmon.dev git -C "$1" commit-tree "$2" -p "$3" -p "$4" -m "$5" < /dev/null
}
base=${TMPDIR:-$ops/.upgrade-cycle}; mkdir -p "$base"
work=$(mktemp -d "$base/riders.XXXXXX") || { echo "riders: no work directory"; exit 1; }
trap 'rm -rf "$work"' EXIT
all=$work/riders folded=$work/folded
: > "$folded"
"$ops/scripts/upgrade-label.py" "$unit" --riders > "$all" || { echo "riders: not read - the run stops (riders on its branch would go unnamed)"; exit 1; }
grep -E '^schnappy/[a-z0-9-]+ [0-9]+ [0-9a-f]{40}$' "$all" > "$work/valid" || true
# an earlier run's riders (the riders file): still named while their head is on the unit's branch - withdrawn since
# (unlabelled, closed), or left this run by a main conflict, their commits stay on it (the riders review, 2026-11-29)
prev=$work/prev
grep -E '^schnappy/[a-z0-9-]+ [0-9]+ [0-9a-f]{40}$' "$out" > "$prev" 2> /dev/null || : > "$prev"
[ -s "$work/valid" ] || [ -s "$prev" ] || { echo "riders: none"; rm -f "$out"; exit 0; }
pushes=()
for repo in $(cut -d' ' -f1 "$work/valid" | sort -u); do
  tip=$(awk -v r="$repo" '$1 == r {print $3}' "$heads")
  [[ $tip =~ ^[0-9a-f]{40}$ ]] || { echo "RIDER LEFT $repo: renovate/$unit has no head there - a later unit"; continue; }
  m=$work/${repo#*/}.git
  git init -q --bare "$m" < /dev/null || { echo "riders: no mirror for $repo"; exit 1; }
  refs=("+refs/heads/renovate/$unit:refs/unit" "+refs/heads/main:refs/main")
  while read -r r n _; do [ "$r" != "$repo" ] || refs+=("+refs/pull/$n/head:refs/rider/$n"); done < "$work/valid"
  bot_git -C "$m" -c fetch.fsckObjects=true fetch -q --no-tags "$forgejo/$repo.git" "${refs[@]}" < /dev/null \
    || { echo "RIDER LEFT $repo: its branches not fetched - a later unit"; continue; }
  [ "$(git -C "$m" rev-parse refs/unit)" = "$tip" ] || { echo "RIDER LEFT $repo: renovate/$unit moved from its head - a later unit"; continue; }
  commit=$tip mine=()
  while read -r r n head; do
    [ "$r" = "$repo" ] || continue
    [ "$(git -C "$m" rev-parse -q --verify "refs/rider/$n")" = "$head" ] || { echo "RIDER LEFT $repo#$n: its head moved since it was read - a later unit"; continue; }
    if git -C "$m" merge-base --is-ancestor "$head" "$commit"; then
      echo "RIDER $repo#$n already in renovate/$unit"; mine+=("$repo $n $head"); continue
    fi
    tree=$(git -C "$m" merge-tree --write-tree "$commit" "$head" 2> /dev/null) \
      || { echo "RIDER LEFT $repo#$n: it conflicts with renovate/$unit - a later unit"; continue; }
    commit=$(runner_commit "$m" "$tree" "$commit" "$head" "rides-next-unit: $repo#$n merged into renovate/$unit, proven with it") \
      || { echo "riders: $repo#$n's merge commit not made"; exit 1; }
    echo "RIDER $repo#$n merged into renovate/$unit"; mine+=("$repo $n $head")
  done < "$work/valid"
  if [ "$commit" != "$tip" ] && ! git -C "$m" merge-base --is-ancestor refs/main "$commit"; then
    if ! tree=$(git -C "$m" merge-tree --write-tree "$commit" refs/main 2> /dev/null); then
      echo "RIDER LEFT $repo: main conflicts with renovate/$unit and its riders - they ride a later unit"; continue
    fi
    commit=$(runner_commit "$m" "$tree" "$commit" "$(git -C "$m" rev-parse refs/main)" "Merge main into renovate/$unit (its riders with it)") \
      || { echo "riders: $repo's main merge commit not made"; exit 1; }
  fi
  [ "${#mine[@]}" -eq 0 ] || printf '%s\n' "${mine[@]}" >> "$folded"
  [ "$commit" = "$tip" ] || pushes+=("$repo $commit")
done
if [ "${#pushes[@]}" -gt 0 ]; then
  "$ops/scripts/upgrade-label.py" "$unit" stop-updating \
    || { echo "riders: the unit not labelled stop-updating - nothing pushed (Renovate would rewrite the riders out)"; exit 1; }
  for p in "${pushes[@]}"; do
    read -r repo commit <<< "$p"
    bot_git -C "$work/${repo#*/}.git" -c core.hooksPath=/dev/null push -q "$forgejo/$repo.git" "$commit:refs/heads/renovate/$unit" < /dev/null \
      || { echo "riders: the push to $repo refused"; exit 1; }
    echo "RIDERS PUSHED $repo renovate/$unit $commit"
  done
fi
# an earlier run's rider not named this run: still named while its head is on the unit's branch (as pushed now)
while read -r repo n head; do
  grep -qx "$repo $n $head" "$folded" && continue
  m=$work/${repo#*/}.git
  if [ ! -d "$m" ]; then
    git init -q --bare "$m" < /dev/null || { echo "riders: no mirror for $repo"; exit 1; }
    bot_git -C "$m" -c fetch.fsckObjects=true fetch -q --no-tags "$forgejo/$repo.git" "+refs/heads/renovate/$unit:refs/unit" < /dev/null \
      || { echo "riders: renovate/$unit not fetched in $repo - its earlier riders not judged"; exit 1; }
  fi
  now=$(printf '%s\n' "${pushes[@]}" | awk -v r="$repo" '$1 == r {print $2}')
  [ -n "$now" ] || now=$(git -C "$m" rev-parse refs/unit)
  if git -C "$m" merge-base --is-ancestor "$head" "$now" 2> /dev/null; then
    echo "RIDER $repo#$n still on renovate/$unit (not ridden this run): named for the review"; echo "$repo $n $head" >> "$folded"
  fi
done < "$prev"
if [ -s "$folded" ]; then cp -- "$folded" "$out"; else rm -f "$out"; fi
[ "${#pushes[@]}" -eq 0 ] || exit 10
exit 0
