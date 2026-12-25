# data-operators, with Scylla Manager's backend ScyllaDB - applied 2026-12-26 (by hand)

Times are EET, each read from the run's own timestamped log.

- scylla-operator 1.23.0 -> 1.24.0, the scylla-manager chart 1.23.0 -> 1.24.0, Strimzi 1.3.1 -> 1.4.0 - and, in the
  same unit, Scylla Manager's own backend ScyllaDB 2026.2.5 -> 2026.3.8 (its tag pinned by hand: infra #140 and ops
  #229 carry it). The unit's one review (2026-12-25): operator 1.24's support matrix holds ScyllaDB 2026.3 - 2026.4
  and no 2026.2, so the backend moves with it; it found no dependency between the two in the operator's code, and the
  two were proven and applied together.
- Proven on the Vagrant copy (built 23:18-00:14 on Kubernetes 1.37.4, the first build on it): the infra change settled
  in 5 min 35 s (00:15-00:20). The copy's whole check then failed on the copy's own memory - its 18 GB node ran out
  (the kernel: global_oom, 00:15:48, as the unit's images loaded) and killed masi, whose pod read OOMKilled until it
  was replaced; with that pod replaced, every check passed 00:28-00:40, 11 min 44 s side by side (the lanes' first
  run; in a row they were 23.6 min).
- Production: a snapshot of the backend's data in place first (nodetool snapshot pre-2026-3-8, 2.68 MiB); no store
  backup running. infra #140 (a60fca57) merged 00:47; settled and quiet 00:52 (4 min 9 s). Every ScyllaDB pod
  (production, test, Manager's backend) and both Kafka brokers restarted once, as the review said they would.
- Verified 00:52: the three ScyllaClusters on 2026.3.8, ready; scylla-operator 1.24.0; Strimzi 1.4.0 with both Kafkas
  Ready (operatorLastSuccessfulVersion 1.4.0, metadata 4.3-IV0, Kafka 4.3.1); Manager 3.13.1 sees both app clusters
  UN; the namespace scylla-operator-node-tuning appeared (the operator's own, not in git); the four public sites 200.
- ops #229 (7126493f) merged 00:53 with [CI SKIP] in its merge title: this record is the commit CI judges (merged
  plain, a unit's ops half left main red until its record landed - twice on 2026-12-25).
- Next on the ScyllaDB path: Manager and its agents to 3.14 (3.13's matrix ends at 2026.3), then ScyllaDB 2026.4.
