#!/bin/bash
# argocd-reader's cases, part 4 of 4 (tests/ansible/unit/argocd-reader/part4.py): run side by side with the others
exec env ARGOCD_READER_PART=4 bash "$(dirname "$0")/../argocd-reader/run.sh"
