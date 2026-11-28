#!/bin/bash
# argocd-reader's cases, part 2 of 4 (tests/ansible/unit/argocd-reader/part2.py): run side by side with the others
exec env ARGOCD_READER_PART=2 bash "$(dirname "$0")/../argocd-reader/run.sh"
