#!/usr/bin/env bash
# ci-lint.sh - the build's ansible-lint: every playbook, when the change touches Ansible's tree or the lint's own
# config - or when its files are not known (scripts/ci-changed.sh: ALL). A change that touches neither has nothing for
# the lint to say, and the lint is the build's second-longest step (2026-12-25: a build is the change's own checks).
# Env: CI_LINT (the lint's command - the harness's stand-in; default ansible-lint over every playbook)
set -euo pipefail
cd "$(dirname "$0")/.."
changed=$(bash scripts/ci-changed.sh)
if grep -q -E '^ALL|deploy/ansible/|\.ansible-lint' <<< "$changed"; then  # a here-string: no writer for grep -q to cut off
  ${CI_LINT:-ansible-lint deploy/ansible/playbooks/*.yml --exclude deploy/ansible/roles/}
else
  echo "no playbook touched by this change - nothing to lint"
fi
