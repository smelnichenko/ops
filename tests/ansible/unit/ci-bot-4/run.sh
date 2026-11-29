#!/bin/bash
# ci-bot's cases, part 4 of 4 (tests/ansible/unit/ci-bot/part4.py): run side by side with the others
exec env CI_BOT_PART=4 bash "$(dirname "$0")/../ci-bot/run.sh"
