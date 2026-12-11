#!/bin/bash
# argocd-reader's cases, part 3 of 4 (tests/ansible/unit/argocd-reader/part3.py): run side by side with the others
exec env ARGOCD_READER_PART=3 bash "$(dirname "$0")/../argocd-reader/run.sh"
