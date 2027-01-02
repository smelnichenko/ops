# Plan 141: Consul out - etcd for Patroni, the locks and Vault's storage; HAProxy on static addresses

Status: asked for 2027-01-02; written before anything is built. Every step is tested in full on Vagrant VMs first:
the throwaway rig of step 2, then the copy (plan 125: pi1, pi2 and kubeadm as Vagrant VMs)
before each production step, with its way back proven there. Nothing reaches the Pis or ten without a green run on
the VMs.

## Why

Vault and Consul came in at the system's earliest stage, not by a deliberate choice; neither is meant to stay. The
rules for any product in the system, set 2027-01-02: free of charge, an OSI-approved licence, no Enterprise or other
paid edition beside the free one. HashiCorp Consul fails them (BSL 1.1, Consul Enterprise). Of the options weighed
(the research of 2027-01-02, with the cluster's history), Consul is removed first and Vault decided about while doing
it; plan 140 (the factory's agents on other machines) comes after.

How Consul came in: on 2026-04-04, with Patroni and the second Pi, to give Patroni and Vault a third voter on ten
(ops b5f5a2c2); Vault moved into it the next day, because its Raft on two nodes deadlocked on a leader restart
(ops 489a4918). No alternative was named then; etcd, ZooKeeper and Patroni's own Raft were never tried as a DCS.

## The decisions (2027-01-02)

- Consul's four jobs go: HAProxy's node DNS to static addresses; the distributed locks to etcd; Patroni's DCS to
  etcd; Vault's storage to Vault's etcd backend.
- Vault stays for now, on etcd. PostgreSQL as Vault's storage: no. Vault's own Raft would need a third Vault server
  with unseal keys, which ten may not be.
- etcd has three members: pi1, pi2 and ten. ten's member is accepted because it holds Vault's data only as Vault's
  barrier encrypts it - no Vault process and no unseal keys on ten.
- Whether Vault itself later leaves the system is decided during this plan; OpenBao is out.

## What Consul does today

Three servers, pi1, pi2 and ten, `bootstrap_expect = 3`, HTTP API on 127.0.0.1, gossip encrypted, ACLs off
(setup-consul.yml). Its users:

| User | What it uses |
|---|---|
| Vault | its storage and HA lock, through the local agent (setup-vault-pi.yml) |
| Patroni | its DCS through the local agent, ttl 30, loop_wait 10, retry_timeout 10 (setup-patroni.yml) |
| HAProxy | `pi1.node.consul`, `pi2.node.consul` at 127.0.0.1:8600; the leader still by Patroni's `/primary` (setup-pi-services.yml) |
| restarts of Caddy, Forgejo, HAProxy, Keycloak | `consul lock pi-restart` (files/pi-restart-locked.sh) |
| the tier-0 backup | `consul lock -child-exit-code pi-tier0-backup`, and `consul snapshot save` (setup-pi-backups.yml) |
| the restore check | `consul lock pi-restore-check`, a throwaway `consul agent -dev` (files/pi-restore-check.sh) |
| Patroni's pause | a marker key by check-and-set (scripts/patroni-pause.py) |
| setup-patroni's first-install guard | `service/<scope>/leader` (tasks/patroni-leader-guard.yml) |
| restarts of the Pis and of Consul | Raft leadership and Vault's active role handed away first (tasks/consul-leader-off.yml, vault-step-down.yml) |

The surface: about 84 files and 1,250 lines of ops outside docs, and the unit harnesses consul-handover,
consul-ports, consul-quorum, consul-way-back, patroni-leader-guard, patroni-pause-marker, pi-restart-lock,
pi-backup-day. Every measured behaviour the playbooks were written around (Patroni's leader demotes ~10 s after its
Pi's Consul agent goes; `consul lock`'s exit codes; a 15 s lock delay; 168 h rejoin age) is measured again on etcd.

## The target

- **etcd**, one cluster of three members (pi1, pi2, ten), its own, on ports other than Kubernetes' 2379-2381 on ten,
  peer and client TLS, client authentication on; the newest release at build time, its one-way minors gated like
  Consul's (scripts/upgrade-stores.json).
- **Patroni** with `etcd3` and every member's address, so that one Pi's etcd restart no longer demotes the leader.
- **The locks** by `etcdctl lock <name> <command>`, behind the same wrappers, their exit codes measured.
- **Vault** on its `etcd` storage backend, HA through it, the data moved by `vault operator migrate`.
- **HAProxy** on the Pis' addresses from the inventory.
- **The tier-0 backup**: an etcd snapshot (Vault's encrypted data, Patroni's state, the locks) in place of Consul's,
  with the restore check restoring it into a throwaway etcd and counting Vault's and Patroni's keys.

## The steps

0. **This plan**, reviewed (architecture and platform reliability), with the open points below answered.
1. **HAProxy on static addresses.** The three lines before ops 28f0f1ba; HAProxy restarted under `pi-restart`, one Pi
   at a time; a copy run first. It removes the 60-90 s wait for Consul DNS after a boot. Way back: the DNS lines.
2. **A throwaway rig**, three Vagrant VMs, as versitygw's bake-off (plan 074), a test of its own under tests/: etcd, Patroni on etcd, the lock wrappers,
   Vault on etcd - through partition, a member's loss, a power cut of all three, a Pi reboot during a lock, an etcd
   restart during a Patroni pause. Measured: every behaviour in the table above, the lock's exit codes and delays,
   Vault's failover and `vault operator migrate`'s run time on a copy of production's size.
3. **etcd beside Consul in production** (setup-etcd.yml), nothing using it yet; its snapshot added to the tier-0
   backup and to the restore check beside Consul's. Way back: remove it.
4. **The locks to etcd**: pi-restart, the tier-0 backup, the restore check. Way back: the Consul wrappers.
5. **Patroni's DCS to etcd**, in plan 131's order: Patroni paused and stopped, the DCS switched, the primary's Patroni
   started first (a Patroni on an empty DCS can promote the replica). A short window with PostgreSQL unmanaged:
   Forgejo and Keycloak away for it; a maintenance window. The pause marker and the leader guard rewritten for etcd.
   Way back: the Consul DCS, with Consul untouched until sign-off.
6. **Vault's storage to etcd**: both Vaults stopped, `vault operator migrate` from Consul to etcd, Vault started on
   etcd and unsealed; Consul's `vault/` left untouched until sign-off. Way back: Vault pointed at Consul again.
7. **Backups and their proof on etcd alone**: the tier-0 backup and the restore check without Consul, a restore
   drilled on the copy, restore-consul.yml and restore-vault.yml replaced by their etcd forms, each way back
   rehearsed (plan 131's bar).
8. **Consul removed**: its services, data, ports and units on the three machines, setup-consul.yml, upgrade-consul.yml,
   restore-consul.yml, its harnesses, its entries in scripts/upgrade-stores.json and the copy's checks.

## Open points, to answer in step 0

- Vault's etcd storage backend: its support status in the Vault release running (HashiCorp lists some backends as
  community-supported) and its HA behaviour - read in Vault's own documentation before step 2.
- Patroni's failsafe mode (named in plan 101, not set): whether it is set with the move, against the 2026-05-08 kind
  of outage (the switch down 90 s, the DCS unreachable).
- ten's etcd ports and its place beside Kubernetes' etcd: a kubeadm upgrade must not touch it.
- etcd's version policy: one-way minors, the snapshot bound to the version, the restore check using production's
  exact etcd.
- The cost, measured by the history: a swap of a stateless thing took a day (versitygw); making the DCS, locks and
  pauses safe took two months (plan 101). This plan is of the second kind.
