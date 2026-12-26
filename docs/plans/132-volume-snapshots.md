# Plan 132: volume snapshots on ten, to undo any upgrade without a restore

Status: proposed 2026-11-30. This is the minimum plan: the must-haves only, with the could-adds listed last.

**2026-12-26, the operator: the store unit no longer freezes writes nor takes a snapshot.** No upgrade was ever
undone here, and the freeze took monitor, admin, chat, chess and masi away for each unit (11:29-11:35 on 2026-12-26,
ScyllaDB 2026.4). `task --yes deploy:store-unit UNIT=<unit> UNIT_PRS=<repo>#N,...` now runs the unit with the apps up:
a running store backup waited for, the row counts before, the unit, the store checked, no table with fewer rows. What
goes wrong is fixed forward or restored from the store's backup. Step 4 and decision 1 below are history. The
snapshot playbook (`volumes-snapshot.yml`) and platform's `writeFreeze` switch stay where they are, used by nothing
in the upgrade path.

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

   CNPG may fail over during the restart. On the copy's second rehearsal (2026-12-01), production's cluster came back
   with its replica as primary, on timeline 2. Its shutdown was clean and writes were stopped, so nothing was lost,
   but the primary afterwards is whichever instance CNPG names.
3. **The thin pool can never fill by accident.** A full pool would stop every volume, so:
   - **No overcommit:** the data LV has a fixed size (about 500 GB) well below the pool (about 840 GB). The volumes
     (106 GB today) can never fill the pool by themselves; the rest is reserve for snapshot changes.
   - **Automatic extension:** LVM's dmeventd extends the pool from the VG's unallocated 10% when it crosses 80%
     (`thin_pool_autoextend_threshold` and `thin_pool_autoextend_percent` in `lvm.conf`).
   - **Metadata:** a fixed 2 GB, instead of LVM's small default, since full metadata blocks the pool too.
   - **Snapshot discipline:**
     - only store-touching units take one;
     - none is taken when the pool is over 50% full;
     - each is removed within 24 hours of being taken (the operator, 2026-12-01; LvmThinSnapshotOld fires at 24 h).

     Removing the snapshot is also the relief valve: it frees everything its changes used.
   - **Errors, not hangs:** `--errorwhenfull y`, so a full pool fails writes at once. Otherwise LVM queues them for 60
     s and then fails them anyway, with tasks hung meanwhile. Either way, writes that fail can leave a filesystem
     needing repair (lvmthin(7)), and full metadata needs the pool's offline repair. The pool must never fill: that is
     what the reserve, the extension and the alerts are for. If it does fill, platform's LvmThinPoolCriticallyFull
     runbook gives the recovery: free space, then fsck, or for metadata, lvmthin(7)'s repair.
   - **Alerts as the backstop:** pool data or metadata over 70% (warning) and 85% (page), any snapshot older than 24
     hours, and the readings themselves stale or missing while the LV is mounted. The usage is exported through
     node_exporter's textfile collector. A blank reading is left out, never written as 0.
4. **The upgrade procedure for a unit that touches a store** (the stores in `scripts/upgrade-stores.json`):
   One command runs steps 1 to 4 in this order for a ScyllaDB unit (the operator, 2026-12-01), in production only:
   `task --yes deploy:store-unit UNIT=<unit> FREEZE_PR=infra#N UNFREEZE_PR=infra#N UNIT_PRS=<repo>#N,...`.
   The unfreeze PR is a branch on top of the freeze's, opened against main before the freeze merges.
   The freeze is platform's `writeFreeze: true` in infra's production apps values, and the unfreeze is its revert.
   It merges as the bot, checks ScyllaDB against its frozen row counts, and stops at the first failed step
   (its header says what then); step 5, the merge back, stays by hand.
   1. Stop writes: the apps' replicas to 0 through git, and their CronJobs suspended (decided 2026-12-01).
   2. Take the snapshot: `task deploy:volumes:snapshot -- -e action=take -e name=pre-<unit>`. One `lvcreate`, and it
      takes milliseconds. It is refused if any CNPG cluster could not be undone: one archiving through a plugin, or one
      someone else fenced. It prints each archiving CNPG cluster's serverName for after a merge. That name is the
      old one plus `-<snapshot>-<the snapshot's UTC minute>`, so it has never been used before.
   3. Apply the unit and check the store.
   4. If it's good: bring the apps back, and remove the snapshot within 24 hours of taking it.
   5. If it's bad:
      1. Put the old version back in git, and let Argo sync it. etcd is not on the volumes, so the new version must
         not start again on the old data.
      2. Open the pull requests naming each CNPG cluster's new serverName, and get them green now, while CI runs.
         Woodpecker's own database is one of the fenced clusters, so CI is down from the next step until finish.
         Do not merge them yet: merged before the fence, a primary would archive the undone history into the new
         archive. The names go in:
         - infra: `backupServerName` in a chart's values, and `recoveryServerName` where it is set (production's
           Postgres; it names the archive a disaster recovery reads); woodpecker's in its manifest
           (`spec.backup.barmanObjectStore.serverName`);
         - ops: `pi_restore_check_pg_server` in `setup-pi-restore-check.yml`, production's new name.
      3. `task deploy:volumes:snapshot -- -e action=merge -e name=pre-<unit> -e confirm=pre-<unit> -e unit_reverted=true`.
         It does these steps in order:
         1. Fence every CNPG cluster that archives to a store (PostgreSQL shut down; the fence lives in etcd, so
            it holds across the merge). It asks CNPG's webhook first: an operator unit's revert must have the old
            operator answering.
         2. Stop every container and `umount` the volume. The record of the window ends here.
         3. `lvconvert --merge data/pre-<unit>`.
         4. Mount it and start. The clusters stay fenced.
      4. Merge the pull requests from step 2. Argo may not finish syncing while PostgreSQL is down (a hook that needs
         it waits), but each Cluster's spec carries its new name, which is what finish checks.
      5. `task deploy:volumes:snapshot -- -e action=finish -e name=pre-<unit>`. It is refused until each cluster
         archives under its new name, is still fenced, and the Pi restore check names no old archive. It also reads
         each instance's volume while fenced: CNPG's status is in etcd, which the merge did not undo. A switchover
         during the unit leaves it naming as primary an instance whose data is now a replica's, and an undone
         PostgreSQL major leaves data CNPG cannot run. Then it lifts the fences and waits until every instance is ready
         and every replica streams.
      6. For each cluster, `task deploy:postgres:base-backup -- -e pg_namespace=<ns> -e cluster=<name>`. That is the
         first base backup in its new archive, and it proves archiving there through `pg_stat_archiver`. Then
         `task deploy:pi-restore-check`, and the apps back.

      The volumes are exactly as they were at step 2, and nothing written to the volumes since is wanted. Writes
      stopped at step 4.1, except these, which keep writing to ten's volumes and lose what they wrote during the unit:
      - CI, SonarQube and Grafana. Woodpecker numbers its next pipelines again from where the snapshot left it.
      - The observability stack: logs (fluent-bit into ClickHouse), metrics (Prometheus, Mimir, the pushgateway),
        traces (Tempo), Alertmanager's state, s3gw, and ScyllaDB Manager's own ScyllaDB. A ClickHouse unit's store
        keeps receiving logs throughout.
      - The test environment: its apps keep writing to their own Postgres, ScyllaDB and Kafka on the same volumes.
      - kagent's Postgres and the infra apt cache.
      A merge back also erases the logs and metrics that show why the unit failed: note them before merging.

      The backup store is not on the volumes, though. Whatever it received since step 2 is a backup of the history
      the merge undid:
      - **CNPG's WAL archive.** It keeps receiving WAL during the unit, every 5 minutes at least (`archive_timeout`).
        After the merge, each primary writes those same WAL names again with different content, and a replica
        restoring from the archive replays the undone history. On the copy (2026-12-01) the replica reached
        0/22000000 while its primary restarted at 0/1500B288, and streaming stopped. Hence the fence and the new
        archive. The old archive stays as it is, unpruned, because retention runs only for a cluster's current
        name. Deleting it is a stateful delete, with the operator's OK. It recovers a point before the snapshot only
        with a recovery target before the window finish prints, and no chart here sets a target today. Without one,
        it replays the undone unit.
      - **The nightly backups**, if one ran during the unit (ClickHouse, Kafka, ScyllaDB, Velero's weekly volume
        backup). Each is a full, self-contained backup, and is the newest of its store until the next night. finish
        prints the window. Kafka's guard then refuses the next dump and names the topics: move their BASELINE
        (`task deploy:kafka-backup-baseline`), as a restore does. Velero's daily backup of the cluster's objects,
        taken while fenced, holds the Clusters with their fence: a restore from it starts them fenced.

      A PostgreSQL major is not undone this way yet. CNPG's status records the new major, and its webhook refuses
      the older image in git, so finish refuses. That class keeps its own way back until it is rehearsed.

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

   The second rehearsal (2026-12-01) ran the procedure above, on a copy built fresh:
   - **Migration:** 653 MB copied in 4 s. Every check passed. CNPG failed over during the restart (see 2).
   - **take:** right after marker A; it printed both clusters' new names.
   - **Store upgrade:** ScyllaDB 2026.2.11, with every check green, then marker B. Kafka dumped four times in the
     window: three times from the checks and once from its own nightly run.
   - **merge:** reverted in git first. Both clusters were fenced before the stop, the merge itself took 0 s, and both
     were still fenced after the start. CNPG declined to switch over a fenced primary. The window, from the snapshot
     to the stop, was 47 minutes.
   - **New names:** pushed while fenced; Argo applied them to both Clusters.
   - **finish:** took 15 s. Production's replica came back streaming at its primary's exact LSN.
   - **Base backups** (`deploy:postgres:base-backup`): both completed into the new archives, and archiving there is
     proven.
   - **Kafka:** the guard refused the next dump, naming two topics, and their BASELINE moved. That exposed a bug in
     the baseline task: two topics are written as one malformed line. Its fix is a pull request of its own.
   - **Every check passed.** The copy's inventory is production's again, A and P are present, B is gone, and ScyllaDB
     is on 2026.1.16.

   On the copy, merge and finish ran outside `test:copy:playbook`, because its checks cannot pass while the clusters
   are fenced. So the copy's isolation and its inventory reference were redone by hand afterwards.

6. **Production migration: done 2026-12-01**, with the operator's go. The command was
   `task --yes deploy:volumes -- -e volumes_wipe=/dev/nvme0n1`, from ops 415ed8eb, started once CI was idle.
   - **The copy:** 104,216 MB in 280 s.
   - **The node was down 12 min 50 s:**
     - kubelet stopped at 11:01:15;
     - the graceful stop of every container took 8 minutes, up to 2 minutes' grace each, 16 at a time;
     - containerd stopped at 11:09:12;
     - everything started again at 11:14:05.
   - **The disk:** nvme0n1 was wiped. It held only `/mnt/storage`, with a stale NVD cache from March that nothing
     mounted.
   - **The pool:** `data/pool` is 838 GB, 13.2 % data and 2.84 % metadata used. The LV `volumes` is 503 GB, 22 % used.
     The pool errors when full, and its metrics are exported every 60 s.
   - **CNPG:** no failover this time.
   - **The old directory** stays at `/opt/local-path-provisioner.pre-lvm` (107 GB on `/`), to be deleted with the
     operator's OK.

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
- **The migration window:** every pod on ten is down for it. Production's took 12 min 50 s. Stopping the
  containers took 8 minutes of that, and copying 104 GB took 280 s.

## Decisions for the operator

All taken on 2026-12-01:

1. The write freeze during a store unit: yes. The apps are down for the unit's length, usually minutes. That is the
   price of the guarantee.
2. The migration window: done on 2026-12-01, 11:01-11:14 EET.
3. The snapshot alert at 24 hours against the removal timing: a snapshot is removed within 24 hours of being taken,
   and the alert stays at 24 hours.
4. The old directory, `/opt/local-path-provisioner.pre-lvm`: deleted after a day of production running clean on the LV.
