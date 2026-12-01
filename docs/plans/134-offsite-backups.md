# Plan 134: backups that survive the house and a stolen key

Status: ON HOLD (the operator, 2026-12-01), while the operator weighs the effort. This is the minimum plan: the
must-haves only, with the could-adds listed last.

## Why

Every backup lives on the two Pis' NVMe disks, which Gluster mirrors to each other. One mistake, one stolen key or one
bad night in the house can take every copy at once. The fix is the usual one, the 3-2-1 rule: three copies, on two
kinds of storage, one of them offsite. At our size (about 100 GB once the waste is gone) the offsite copy costs a euro
or two a month.

## Facts (an inventory read 2026-12-01: playbooks, charts, values and the live store)

### What is backed up today

| What | How, when | Where | Kept | Restore-tested in production |
|---|---|---|---|---|
| CNPG Postgres: production (5 DBs), grafana, sonarqube, woodpecker | barman WAL plus a nightly base backup | `postgres-backups` | 30 days | production's only, daily (Pi restore check) |
| ScyllaDB | Scylla Manager, 03:00 UTC | `scylla-backups` | 7 snapshots | no (the copy only) |
| Kafka (every topic, offsets) | CronJob 02:30 UTC | `kafka-backups` | 7 dumps | no (the copy only) |
| ClickHouse (`logs`) | CronJob 02:15 UTC | `clickhouse-backups` | 7 | no (the copy only) |
| etcd | CronJob, hourly | `etcd-backups` | 7 days | yes, daily |
| Velero (cluster objects, no volumes) | daily, plus weekly full | `velero` | 7 and 30 days | no (the copy only) |
| Pi tier-0: Consul snapshot (Vault's data), Forgejo and Keycloak Postgres dumps, realm exports | systemd timer 02:40 UTC, both Pis | `pi-backups` | 30 days | yes, daily |
| Forgejo's repositories | a nightly mirror from ten | the `backup-git-mirror` Gluster volume, on the same Pis | never pruned | no (the copy only) |

The store is versitygw over Gluster: both Pis hold the data, and ten holds a metadata-only arbiter. It is about
170 GB per Pi.

### What is wrong with it

1. **Nothing leaves the house.** The "offsite git mirror" lands on the same two Pis. Losing the house loses all the
   data, and every key needed to restore it: Vault's unseal keys and root token live on the Pis and on this
   workstation. Whether an offsite copy of them exists was not verified.
2. **One key can delete everything.**
   - The store has a single root S3 key and no versioning, object lock or WORM.
   - That key is in Vault, in Kubernetes Secrets in five namespaces, in env files on both Pis, and in `ops/.env` on
     this workstation (mode 0664, readable by every account, until 2026-12-01; now 0600).
3. **The store holds the key to itself.**
   - Kubernetes Secrets are not encrypted in etcd (the API server has no encryption provider).
   - The hourly etcd snapshots and the Velero tarballs therefore carry every Secret in plaintext, the store's own key
     included, inside the store.
4. **Gluster copies mistakes.** A delete or a corruption on one Pi reaches the other at once. There are no
   snapshots and no bitrot detection.
5. **Backups are unencrypted at rest,** except Vault's data inside the Consul snapshot (Vault's own barrier).
6. **Most backups are restore-tested only on the copy.** In production, only CNPG production, etcd and tier-0 are
   restored, daily, by the Pi restore check.
7. **Gaps:**
   - Forgejo and Keycloak's Postgres (Patroni) has no WAL archiving, so up to 24 hours can be lost.
   - Forgejo's data volume (packages, attachments) and Nexus are not backed up; most of it can be rebuilt.
8. **Waste,** about 70 GB:
   - an orphaned PG17 barman archive (35 GB) that no retention covers;
   - `upgrade-backups` (35 GB) and retired Gluster bricks.
9. **Unwatched:** the Pis' disk space and Gluster's heal state.

## Must-haves

1. **An offsite copy, every night.**
   - **Encrypted before it leaves**, so the provider holds only ciphertext. That means restic, or rclone with its
     crypt layer, run on a Pi after the 02:40 tier-0 backup.
   - **Immutable for N days** through the provider's object lock. No key at home can delete or overwrite it, not
     even the one that writes it.
   - All of the store's buckets except the waste. The git mirror goes too.
   - **Effort:** half a day. One playbook (the tool, its pinned version, a systemd timer), the provider's bucket, two
     keys (write, and delete kept away from home). One alert: the last offsite run older than 26 hours.
2. **Keys that survive the house.**
   - The offsite repository's password, Vault's unseal keys and root token are kept in the operator's own custody, a
     password manager or paper, away from the house's machines.
   - Checked once against the running Vault.
   - **Effort:** an hour, mostly the operator's.
3. **An offsite restore test, monthly.**
   - Restore the newest offsite copy of CNPG production and of tier-0 into a scratch place, the way the Pi restore
     check does, reading from the provider, not from the Pis.
   - **Effort:** half a day, reusing the Pi restore check's scripts.
4. **The waste deleted.** It is a stateful delete, so each exact command goes to the operator for an OK first.
   **Effort:** an hour.

**Must-haves in all: about two days of work, and €1–2 a month.**

## Could-add later

- etcd encryption at rest, so Secrets leave plaintext out of etcd's snapshots and Velero's tarballs.
- One key per writer at the store, instead of one root key everywhere.
- WAL archiving for the Pi Postgres (Forgejo, Keycloak), from a 24-hour RPO to minutes.
- Alerts for the Pis' disk space and Gluster's heal state.
- Forgejo's data volume in the backups.

## Decisions for the operator

1. **The offsite provider.** Backblaze B2 is simple and cheap, with object lock. AWS S3 has object lock plus an
   archive tier, and an account exists. Others are possible.
2. **How long the offsite copy is locked:** 30 days covers CNPG's window, while a longer lock costs a little more.
3. **Key custody:** where the operator keeps the offsite password and Vault's keys.
4. **The effort:** all four must-haves, or the offsite copy (1, 2) first.
