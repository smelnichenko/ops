#!/bin/bash
# setup-ci-bot.yml - Woodpecker CI's own Forgejo account - run for real by ansible-playbook against a fake Forgejo
# (its API as 15.x answers: users, teams, repositories as a caller sees them, scoped tokens; fakeforgejo.py) and a fake
# Vault (KV v2 with versions and check-and-set; fakevault.py), the real community.hashi_vault modules writing to it:
#   - the bot is no admin (one made admin by hand is made a user again), its two teams scoped exactly (code write on
#     infra alone + packages write; code read on what pipelines clone; nothing else, no repository made), holding the
#     bot alone - a team of that name with anyone else in it, or the bot in a team of anyone's, refused untouched;
#   - three tokens on the bot (minted as the bot), each its scope alone, proven, written to Vault with every other
#     property kept (read, merged, written with the version read); a rerun keeps the account and teams, mints anew and
#     keeps the ones Vault held, deleting older; a failure after a mint deletes the new ones, Vault unchanged; a sealed
#     Vault refuses before any mint; no preview;
#   - --tags retire deletes the admin's tokens .env names as CI's, only once Vault hands CI none of them;
#   - no secret on any command line over every run: every process's /proc/<pid>/cmdline read all the while
#     (secrets-off-argv's, read statically), curl, forgejo, vault, ssh, kubectl fenced;
#   - seed-vault-secrets.yml's own woodpecker-ci tasks: Vault's CI bot properties kept over .env's old admin tokens,
#     a first install takes them from .env (the Vagrant copy's placeholders), a sealed Vault refuses.
# Needs hvac (the hashi_vault modules): the CI image has it; where it is missing this says SKIPPED.
set -u
# its cases in four parts, a harness each (ci-bot-2, -3 and -4 run this with CI_BOT_PART): ~45 playbook runs in a
# row were the unit step's critical path
PART=${CI_BOT_PART:-1}
NAME=ci-bot; [ "$PART" = 1 ] || NAME=ci-bot-$PART
H=$(cd "$(dirname "$0")/../ci-bot" && pwd)
ROOT=$(cd "$H/../../../.." && pwd)
AP=$(command -v ansible-playbook 2>/dev/null \
  || { [ -x "$ROOT/deploy/ansible/venv/bin/ansible-playbook" ] && echo "$ROOT/deploy/ansible/venv/bin/ansible-playbook"; })
[ -x "${AP:-}" ] || { echo "$NAME: no ansible-playbook found (PATH, repo venv)"; exit 2; }
PY="$(dirname "$AP")/python3"; [ -x "$PY" ] || PY=python3
if ! "$PY" -c 'import hvac' 2> /dev/null; then
  echo "$NAME: SKIPPED here: no hvac beside $AP - the CI image runs it"
  exit 0
fi
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
cd "$ROOT" || exit 1
# its own limit, 30 min: 15 killed it silently in CI on a busy ten (2026-10-27, pipelines 887-888: the step 1137 s, its
# 4 CPUs shared with a 20-core load) - locally ~5 min; Woodpecker's own limit is 60. Reached, it says so
LIMIT=${CI_BOT_LIMIT_S:-1800}
PYTHONDONTWRITEBYTECODE=1 timeout "$LIMIT" "$PY" -B "$H/drive.py" "$AP" "$W" "$PART" "$NAME"
rc=$?
[ "$rc" != 124 ] || echo "$NAME: TIMED OUT after $LIMIT s (its own limit) - FAILED"
exit "$rc"
