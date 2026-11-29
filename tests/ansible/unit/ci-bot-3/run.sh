#!/bin/bash
# ci-bot's cases, part 3 of 4 (tests/ansible/unit/ci-bot/part3.py): run side by side with the others
exec env CI_BOT_PART=3 bash "$(dirname "$0")/../ci-bot/run.sh"
