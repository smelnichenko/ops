#!/bin/bash
# ci-bot's cases, part 2 of 4 (tests/ansible/unit/ci-bot/part2.py): run side by side with the others
exec env CI_BOT_PART=2 bash "$(dirname "$0")/../ci-bot/run.sh"
