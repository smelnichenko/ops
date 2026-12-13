#!/usr/bin/env bash
# backup-copy.sh - the second copy of the Pi backup store, on karabas (setup-karabas-backup-copy.yml). Run by
# backup-copy.service as the unprivileged user backup-copy, its settings and the store's credentials from
# /etc/backup-copy/env:
#   sync   every bucket of the store mirrored into $COPY_DIR/<bucket> (rclone sync: what the store deletes by its own
#          retention leaves the copy too - the dated ZFS snapshot root takes after each good run keeps it). A bucket the
#          store lists with under $COPY_MIN_SHARE % of the objects the copy holds is refused, the whole run failed: a
#          wiped bucket or a half-answering store is no reason to empty the copy.
#   mark   restore-checks/karabas-copy/last-report and last-success written in the store: infra's restore-check-age
#          fails (KubeJobFailed) when last-success is older than its limit.
set -euo pipefail
umask 077

: "${COPY_DIR:?}" "${COPY_STATE:?}" "${COPY_MIN_SHARE:?}"
report="$COPY_STATE/report"

case "${1:-}" in
sync)
    : > "$report"
    buckets=$(rclone lsf --dirs-only store:)
    [ -n "$buckets" ] || { echo "backup-copy: the store lists no bucket - refused" | tee -a "$report"; exit 1; }
    refused=""
    for b in $buckets; do
        b=${b%/}
        mkdir -p "$COPY_DIR/$b"
        held=$(find "$COPY_DIR/$b" -type f | wc -l)
        listed=$(rclone lsf -R --files-only "store:$b" | wc -l)
        # a bucket the copy holds little of is no measure (a new one, a first run): only a shrink below the share fails
        if [ "$held" -ge 100 ] && [ $(( listed * 100 )) -lt $(( held * COPY_MIN_SHARE )) ]; then
            echo "backup-copy: $b: the store lists $listed objects, the copy holds $held - under ${COPY_MIN_SHARE} %, refused" \
                | tee -a "$report"
            refused="$refused $b"
            continue
        fi
        rclone sync "store:$b" "$COPY_DIR/$b" --checkers 8 --transfers 4 --stats-one-line --stats 0 2>&1 | tail -5
        echo "backup-copy: $b: $listed objects listed, $(find "$COPY_DIR/$b" -type f | wc -l) held" | tee -a "$report"
    done
    [ -z "$refused" ] || { echo "backup-copy: FAILED:$refused" | tee -a "$report"; exit 1; }
    ;;
mark)
    ts=$(date -u +%Y%m%dT%H%M%SZ)
    { echo "$ts karabas-copy"; cat "$report"; } | rclone rcat "store:restore-checks/karabas-copy/last-report"
    echo "$ts" | rclone rcat "store:restore-checks/karabas-copy/last-success"
    echo "backup-copy: marked $ts"
    ;;
*)
    echo "usage: $0 sync|mark" >&2
    exit 2
    ;;
esac
