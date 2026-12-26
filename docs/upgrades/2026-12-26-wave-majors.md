# wave-majors (External Secrets 3.0.0, kube-prometheus-stack 96.9.4, Patroni 5.0.0) - applied 2026-12-26

Times are EET, from the run's own log (`task upgrade:wave UNIT=wave-majors`). No review before it (the owner's way since
that day: Renovate's units as they come, the copy's proof the judge).

- External Secrets 2.15.0 -> 3.0.0 and kube-prometheus-stack 94.7.1 -> 96.9.4 (infra #148), platform's CI pin of that
  chart and its postgres client image 18 -> 19 (platform #158), Patroni 4.1.6 -> 5.0.0 on the Pis (ops #242).
- The unit's platform build was red once, for real: the chart ships Prometheus v3.17.0 and the rules were unit-tested
  with promtool v3.16.0. Fixed forward on the unit's branch (platform 8c69073: the promtool image v3.17.0).
- As the tool timed it: the copy ready 53 min 15 s (a build), the unit proven on the copy 14 min 53 s (19:17-19:32),
  infra a1e77cd5 and platform 0401549e merged 19:32, Argo applies them 4 min 09 s, deploy:patroni:upgrade 28 s, ops
  3b444adc merged 19:37 with [CI SKIP], production verified 19:38.
- After it: every Argo application Synced and Healthy; External Secrets v3.0.0, all 72 ExternalSecrets SecretSynced;
  Prometheus v3.17.0 ready with 29 rule groups (141 rules); Patroni 5.0.0 on both Pis, pi2 the leader, pi1 streaming;
  the public sites 200.
