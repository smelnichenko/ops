# Plan 132: volume snapshots on ten, to undo any upgrade without a restore

Status: proposed 2026-11-30. The operator is still choosing between LVM thin and ZFS (see "LVM thin or ZFS" below).
This is the minimum plan: the must-haves only, with the could-adds listed last.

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
- **Snapshot support:** none. ten has no LVM, ZFS or btrfs volume.

## Design

- **The pool:** `nvme0n1` becomes one LVM physical volume, in a volume group `data`, holding a thin pool of about 90%
  of the disk.
- **The volume:** one thin LV, `volumes` (ext4), mounted at `/opt/local-path-provisioner`.
- **The path stays the same**, so no PV object, StorageClass or local-path setting changes.
- **Kernel support:** LVM thin (dm-thin) is in the mainline kernel, so no DKMS module has to survive kernel updates.

## LVM thin or ZFS (open: the operator's choice)

| | LVM thin | ZFS |
|---|---|---|
| Kernel support | Mainline (dm-thin); nothing rebuilt on kernel updates | Out-of-tree (`zfs-dkms`, Debian contrib), rebuilt on every kernel update |
| ten's unattended upgrades and 07:30 reboot | No new risk | A failed or lagging module build leaves the pool unimported after the reboot: every volume missing |
| One snapshot of all stores | Yes, with every volume on one LV | Yes, across per-store datasets (`zfs snapshot -r` is atomic) |
| Roll back a single store | No: one LV is all or nothing | Yes, `zfs rollback` per dataset |
| Silent corruption | Not detected | Checksums detect it (single disk: detection, no repair) |
| Compression | None | lz4/zstd |
| Off-host copies | None built in | Incremental `zfs send` |
| Memory | Nothing extra | ARC takes half the RAM by default; must be capped on ten (62 GB shared with the pods) |
| Main failure mode | The thin pool filling up (the 80% alert) | A module/kernel mismatch at boot; database fragmentation over time |
| Day-to-day | Two commands: snapshot, and merge back | Datasets, per-store properties (recordsize), ARC tuning, module upkeep |

**Recommended: LVM thin.** The goal is that routine work never endangers data. ZFS's one structural risk, a module
mismatch on an auto-rebooting single node, is a routine-work failure, while LVM thin adds no new moving part. With
writes frozen during a store unit, the all-or-nothing rollback costs nothing, because nothing is written after the
snapshot.

**Choose ZFS** for per-store rollback, checksums, or off-host `zfs send`. Then the kernel and `zfs-dkms` are held and
moved together as one unit, outside the unattended upgrades.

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
3. **A thin-pool alert:** the pool's data and metadata usage exported (node_exporter textfile collector), alerting at
   80%. A full thin pool stops every volume.
4. **The upgrade procedure for a unit that touches a store** (the stores in `scripts/upgrade-stores.json`):
   1. Stop writes: the apps' replicas to 0 through git, and their CronJobs suspended.
   2. Take the snapshot: `lvcreate -s -n pre-<unit> data/volumes`. One command, and it takes milliseconds.
   3. Apply the unit and check the store.
   4. If it's good: bring the apps back, and remove the snapshot the next day.
   5. If it's bad:
      1. Stop kubelet and containerd, and `umount` the volume.
      2. `lvconvert --merge data/pre-<unit>`.
      3. Mount, put the old version back in git, and start.

      The volumes are exactly as they were at step 2. Nothing is lost, because nothing was written after it.

   A unit that touches no store (app images, stateless charts) takes no snapshot and stops nothing.
5. **Rehearsed on the copy first.** The kubeadm VM gets a second disk. The rehearsal runs:
   - the migration;
   - a snapshot;
   - a real store upgrade;
   - the merge back.

   The copy's data and survival checks prove nothing was lost, and the timings are recorded.

## Could-add later

- The Pis' data (Patroni, Consul and Vault, Forgejo, Keycloak). Their way backs stay as rehearsed.
- etcd (`/var/lib/etcd`) on the same volume group, for undoing a kubeadm upgrade. Today that is the hourly etcd snapshot.
- Shipping snapshots off the host. A snapshot is not a backup: it lives on the same disk.
- Mirroring the volume disk.
- Reattaching the volumes after an in-place rebuild, instead of restoring them.

## Risks

- **A full thin pool** blocks every volume: must-have 3.
- **Copy-on-write cost** while a snapshot exists: snapshots are kept short, removed within a day.
- **The disk:** the volumes move from one disk to the other, so they still sit on a single disk, as today.
- **The migration window:** every pod on ten is down for it. The estimate is 20-40 minutes, unverified; the
  rehearsal measures it.

## Decisions for the operator

1. The write freeze during a store unit: the apps are down for the unit's duration, usually minutes. That is the
   price of the guarantee.
2. When the migration window is.
