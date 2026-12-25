#!/usr/bin/env bash
# ci-changed.sh - the files a build's change touches, as `git diff --name-status` prints them, or the one line
# "ALL <why>" when they cannot be known: what tests/ansible/unit/run.sh (UNIT_CHANGED) picks its harnesses by, and what
# the lint step reads to know whether a playbook moved.
#   - main: every commit since main's last build, when that one was green (Woodpecker's previous pipeline); else ALL -
#     a red or killed build before this one leaves what it did not judge.
#   - a branch: against the newest commit of main the branch holds - the forge's own merge of a pull request into main
#     ("Merge pull request ... into main", with [CI SKIP] after it where a unit's ops half was merged so). The step's git holds no credentials and the clone no origin/main, so main is
#     found in the branch's own history; an older commit of main than the true base only adds files (never fewer).
#     None in the clone's depth: ALL.
# Env (Woodpecker's): CI_COMMIT_BRANCH, CI_PREV_PIPELINE_STATUS, CI_PREV_PIPELINE_EVENT, CI_PREV_COMMIT_SHA. Run by
# hand (the precheck) it reads the branch checked out.
set -euo pipefail
cd "$(dirname "$0")/.."
branch=${CI_COMMIT_BRANCH:-$(git symbolic-ref -q --short HEAD || true)}
if [ "$branch" = main ]; then
  if [ "${CI_PREV_PIPELINE_STATUS:-}" = success ] && [ "${CI_PREV_PIPELINE_EVENT:-}" = push ] && [ -n "${CI_PREV_COMMIT_SHA:-}" ] \
    && git merge-base --is-ancestor "$CI_PREV_COMMIT_SHA" HEAD 2> /dev/null; then
    base=$CI_PREV_COMMIT_SHA
  else
    echo "ALL main's build before this one is not a green one of an ancestor (${CI_PREV_PIPELINE_STATUS:-none} at ${CI_PREV_COMMIT_SHA:-none})"
    exit 0
  fi
else
  base=$(git log --merges -n 1 --format=%H -E --grep='^Merge pull request .* into main( \[CI SKIP\])?$' HEAD)
  [ -n "$base" ] || { echo "ALL no commit of main found in this clone's history"; exit 0; }
fi
git diff --name-status "$base" HEAD
