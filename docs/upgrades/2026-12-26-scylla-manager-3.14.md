# Scylla Manager and its agents 3.14.1 - applied 2026-12-26 (by hand)

Times are EET, each read from the run's own timestamped log.

- Scylla Manager and every agent 3.13.1 -> 3.14.1 (released 2026-12-16), by the registry's digests: the Manager's image,
  its backend cluster's agent, production's and the test environment's agents (infra #142), and the two pins where Argo
  does not install the Manager (ops #232). Renovate does not see these pins: a hand-made unit on the branch
  renovate/scylla-manager-3.14. The ScyllaDB path's step before the 2026.4 release line - Manager 3.13 stops at
  ScyllaDB 2026.3.
- One review for this step and the next (ScyllaDB 2026.4), 2026-12-26: no blocker here. 3.14 holds ScyllaDB 2026.3 and
  2026.4; no change to the backend's schema between 3.13.1 and 3.14.1; server and agents of 3.13 and 3.14 work with each
  other, so the order Argo rolls them in does not matter. 3.14.1 starts in FIPS 140-3 mode and serves TLS 1.3 only: the
  agents' clients here are the Manager and scylla-operator 1.24, the backup store is reached over plain http.
- Proven on the Vagrant copy (rebuilt 01:00-01:57: the data operators' ops half changed a file its base is built from):
  the copy leaves the test environment out and refuses a ref that changes it, so the proof ran production's part alone,
  as a local branch never pushed. Change and checks 01:58-02:16 (17 min 6 s), the checks holding Manager's backup and
  restore under 3.14.1; agent 3.14.1 on the copy's ScyllaDB, REST and CQL UP, no container killed for memory.
- Production: no Manager task running; infra #142 (c6ed26f0) merged 02:16, settled and quiet 02:19 (3 min 6 s). The
  Manager and the three ScyllaDB pods (production, test, the Manager's backend) restarted once each.
- Seen after it: until 02:22 the Manager answered "no cluster config available" for both clusters - it started while
  their pods were restarting and reads their configuration again every 5 minutes. No alert fired. From 02:22: both
  clusters UN, CQL and REST UP, agent 3.14.1; the daily backup and weekly repair tasks registered; the public sites 200.
- ops #232 (352dde87) merged 02:23 with [CI SKIP]; this record is the commit CI judges.
- Not one-way until ScyllaDB 2026.4 lands: the way back is the two reverts. After 2026.4 the Manager cannot go back to
  3.13.

## After it: ScyllaDB 2026.4.2, as far as the test environment

- Renovate's run 02:28-02:29 rebased the release line's three pull requests onto this main (infra #90 and #91,
  platform #91): cut before the data operators' unit, their trees still held operator 1.23 and agents 3.13.1.
- Proven on the copy as the Manager's step left it (no rebuild): infra and platform renovate/scylladb-2026.4, change
  and checks 02:30-02:43 (12 min 34 s). On the copy after it: ScyllaDB 2026.4.2, UN, one schema version, the schema job
  complete, Manager 3.14.1 sees it (CQL and REST UP), its backup and repair tasks registered, no container killed for
  memory.
- The test environment first: infra #91 (070946f4) merged 02:43, settled and quiet 02:47 (3 min 6 s) - the test
  ScyllaDB on 2026.4.2, UN, its schema job complete. One-way for that cluster's data from its first start.
- Production's unit is the store unit (plan 132): its write freeze and the lift are open and green (infra #143 and
  #144, on renovate/ names: the push hook knows no name for the pair), the unit is infra #90 with platform #91.
  Not run when this was written.
