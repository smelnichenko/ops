#!/usr/bin/env bash
# backup-copy-snapshot.sh - after a good copy (backup-copy.service's ExecStartPost, as root): a dated read-only ZFS
# snapshot of the copy, and the copy's snapshots older than $COPY_KEEP_DAYS destroyed. The copy's user cannot touch a
# snapshot: what a bad sync or a wiped store deletes stays in the days before it.
set -euo pipefail

: "${COPY_DATASET:?}" "${COPY_KEEP_DAYS:?}"

zfs snapshot "$COPY_DATASET@copy-$(date -u +%Y%m%dT%H%M%SZ)"

cutoff=$(( $(date -u +%s) - COPY_KEEP_DAYS * 86400 ))
zfs list -H -p -t snapshot -o name,creation -s creation -d 1 "$COPY_DATASET" | while read -r name created; do
    case "$name" in
        "$COPY_DATASET@copy-"*)
            if [ "$created" -lt "$cutoff" ]; then
                zfs destroy "$name"
                echo "backup-copy: $name destroyed (older than $COPY_KEEP_DAYS days)"
            fi
            ;;
    esac
done
