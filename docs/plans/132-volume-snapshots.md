# Plan 132: volume snapshots on ten, to undo any upgrade without a restore

Status: proposed 2026-11-30. This is the minimum plan: the must-haves only, with the could-adds listed last.

## Why

Routine upgrades must not risk data. Today a store's one-way upgrade is undone by restoring that store's backup, and
the backups are taken by each store at its own moment: CNPG continuously, ScyllaDB at 03:00 UTC, Kafka at 02:30,
ClickHouse at 02:15. This covers Postgres majors, ScyllaDB release lines, OpenSearch, Kafka, ClickHouse and the
operators. A restore is the slowest and riskiest path, and it can lose up to a day.

A snapshot of every volume taken at one instant, with writes stopped, makes the undo exact and fast. No data leaves the
disk and nothing is restored. The Pi-store backups stay what they are: the answer to losing the disk or the host.

## Facts (read 2026-11-30)

- **ten's disks:** two NVMe of 931 GB each.
- **Where the volumes live:** local-path hostPath PVs under `/opt/local-path-provisioner`, on the root ext4
  (`nvme1n1p2`). 106 GB, all live. The 19 GB of retired and orphaned directories (the old `schnappy_*` namespace,
  Elasticsearch, OpenObserve) were deleted on 2026-11-30.
- **The second disk:** `nvme0n1` is one ext4 partition at `/mnt/storage`, with 869 GB free since the old k3s data
  (201 GB) was deleted on 2026-11-30. It holds only `nvd-cache` (224 MB, Woodpecker's hostPath for the dependency
  check). The old `backups` directory, Velero test backups from March, was deleted the same day.
- **Snapshot support:** none. ten has no LVM or other snapshot-capable volume.
- **Disk health (SMART, 2026-11-30):** both Samsung 980 PRO 1 TB, firmware 5B2QGXA7, PASSED, with no media errors and no
  error-log entries.
  - `nvme0n1` (the target): 2% used, 19 TB written, 1,393 h. 829 unsafe shutdowns from past power losses; no integrity
    errors.
  - `nvme1n1` (root, today's volumes): 20% used, 75.3 TB written, 5,768 h, about 300 GB written a day. Moving the
    volumes off it also slows its wear.

## Design

- **The pool:** `nvme0n1` becomes one LVM physical volume, in a volume group `data`, holding a thin pool of about 90%
  of the disk.
- **The volume:** one thin LV, `volumes` (ext4), mounted at `/opt/local-path-provisioner`.
- **The path stays the same**, so no PV object, StorageClass or local-path setting changes.
- **Kernel support:** LVM thin (dm-thin) is in the mainline kernel, so no DKMS module has to survive kernel updates.

## Must-haves

1. **Host setup in ops' playbooks:** the volume group, thin pool, LV and fstab mount.
   - Idempotent, and it refuses a disk that holds a filesystem with data.
   - `nvd-cache` moves to the root disk, with Woodpecker's hostPath following it.
2. **Migration, in one maintenance window:**
   1. Stop kubelet and containerd. Every pod on ten stops; the Pis stay up.
   2. `rsync -aHAX` the volume directory (106 GB, all live) onto the LV.
   3. Mount the LV at `/opt/local-path-provisioner` and start again.
   4. Check every Argo app Synced and Healthy, each store's own check, and the smoke test.

   The old directory stays on the root disk, untouched, until the next day. It is then deleted, with the operator's
   OK at that time.
3. **The thin pool can never fill by accident.** A full pool would stop every volume, so:
   - **No overcommit:** the data LV has a fixed size (about 500 GB) well below the pool (about 840 GB). The volumes
     (106 GB today) can never fill the pool by themselves; the rest is reserve for snapshot changes.
   - **Automatic extension:** LVM's dmeventd extends the pool from the VG's unallocated 10% when it crosses 80%
     (`thin_pool_autoextend_threshold` and `thin_pool_autoextend_percent` in `lvm.conf`).
   - **Metadata:** a fixed 2 GB, instead of LVM's small default, since full metadata blocks the pool too.
   - **Snapshot discipline:**
     - only store-touching units take one;
     - none is taken when the pool is over 50% full;
     - each is removed within a day of the unit being verified.

     Removing the snapshot is also the relief valve: it frees everything its changes used.
   - **Errors, not hangs:** `--errorwhenfull y`, so a full pool fails writes at once instead of queueing them. Nothing
     already written is damaged. Recovery: remove the snapshot and restart the affected pods.
   - **Alerts as the backstop:** pool data or metadata over 70% (warning) and 85% (page), and any snapshot older than
     24 hours. The usage is exported through node_exporter's textfile collector.
4. **The upgrade procedure for a unit that touches a store** (the stores in `scripts/upgrade-stores.json`):
   1. Stop writes: the apps' replicas to 0 through git, and their CronJobs suspended.
   2. Take the snapshot: `lvcreate -s -n pre-<unit> data/volumes`. One command, and it takes milliseconds.
   3. Apply the unit and check the store.
   4. If it's good: bring the apps back, and remove the snapshot the next day.
   5. If it's bad:
      1. Put the old version back in git, and let Argo sync it. etcd is not on the volumes, so the new version must
         not start again on the old data.
      2. `task deploy:volumes:snapshot -- -e action=merge -e name=pre-<unit> -e confirm=pre-<unit> -e unit_reverted=true`.
         It does these steps in order:
         1. Fence every CNPG cluster that archives to a store (PostgreSQL shut down; the fence lives in etcd, so
            it holds across the merge).
         2. Stop every container and `umount` the volume.
         3. `lvconvert --merge data/pre-<unit>`.
         4. Mount it and start.
      3. Give each fenced CNPG cluster a new serverName in git, and let Argo sync it. That means `backupServerName`,
         plus `recoveryServerName` where it is set; production's cluster also needs it in the Pi restore check.
      4. `task deploy:volumes:snapshot -- -e action=finish -e name=pre-<unit>`. It lifts the fences, waits until
         every instance is ready and every replica streams, and takes a base backup into each new archive.

      The volumes are exactly as they were at step 2, and nothing written to the volumes since is wanted (writes
      stopped at step 1). The backup store is not on the volumes, though. Whatever it received since step 2 is a
      backup of the history the merge undid:
      - **CNPG's WAL archive.** It keeps receiving WAL during the unit, every 5 minutes at least (`archive_timeout`).
        After the merge, each primary writes those same WAL names again with different content, and a replica
        restoring from the archive replays the undone history. On the copy (2026-12-01) the replica reached
        0/22000000 while its primary restarted at 0/1500B288, and streaming stopped. Hence the fence and the new
        archive: the old one stays as it is, and recovers any point before the snapshot.
      - **The nightly backups**, if one ran during the unit (ClickHouse, Kafka, ScyllaDB, Velero's weekly volume
        backup). Each is a full, self-contained backup, and is the newest of its store until the next night. finish
        prints the window. Kafka's guard then refuses the next dump and names the topics; move their BASELINE
        (`task deploy:kafka-backup-baseline`), as a restore does.

   A unit that touches no store (app images, stateless charts) takes no snapshot and stops nothing.
5. **Rehearsed on the copy first.** The kubeadm VM gets a second disk. The rehearsal runs:
   - the migration;
   - a snapshot;
   - a real store upgrade;
   - the merge back.

   The copy's data and survival checks prove nothing was lost, and the timings are recorded.

   The first rehearsal (2026-11-30 to 12-01) went as follows:
   - **Migration:** 894 MB copied in 6 s, with the node down 5 min 10 s. Every check passed.
   - **Snapshot:** taken after marker A.
   - **Store upgrade:** ScyllaDB 2026.2.11, after which marker B was written.
   - **Merge back:** took 1 s. A and P are present and B is gone, in Postgres and in ScyllaDB, and ScyllaDB is on
     2026.1.16 again.

   The copy's checks after the merge then found the backup-store gap described in step 4.5: the replica's
   divergence and Kafka's guard refusing.

## Could-add later

- The Pis' data (Patroni, Consul and Vault, Forgejo, Keycloak). Their way backs stay as rehearsed.
- etcd (`/var/lib/etcd`) on the same volume group, for undoing a kubeadm upgrade. Today that is the hourly etcd snapshot.
- Shipping snapshots off the host. A snapshot is not a backup: it lives on the same disk.
- Mirroring the volume disk.
- Reattaching the volumes after an in-place rebuild, instead of restoring them.

## Risks

- **A full thin pool** blocks every volume. Must-have 3 makes this need about 340 GB rewritten during one snapshot's life, on 106 GB of data.
- **Copy-on-write cost** while a snapshot exists: snapshots are kept short, removed within a day.
- **The disk:** the volumes move from one disk to the other, so they still sit on a single disk, as today.
- **The migration window:** every pod on ten is down for it. The estimate is 20-40 minutes, unverified; the
  rehearsal measures it.

## Decisions for the operator

1. The write freeze during a store unit: the apps are down for the unit's duration, usually minutes. That is the
   price of the guarantee.
2. When the migration window is.
