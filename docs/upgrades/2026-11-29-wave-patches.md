# wave-patches - applied 2026-11-29 (by hand)

- Proven on the Vagrant copy 13:20-15:12 EET (run 11's proof, green); reviewed - 10 findings, all fixed: the fix agent's
  comment (infra), platform #84 (browserless STRICT_TOKEN_USE), infra #83 (production's own browserless, OpenSearch and
  rclone pins at the unit's versions - the three apps render the same as the unit alone), platform #83 (Alertmanager's
  mail through the global SMTP block; its binary the chart's), infra #82 (every rclone of the etcd backup the upload
  container's), ops (CI images on plain tags no finding; the preset's copy of Renovate's matching read at 44.264.1).
- Before the merge: etcd snapshot etcd-20261129-142125.db.
- Merged 16:23 EET: infra #64 (6987c153) + #83 (2a207ce0), platform #64 (eaefe3e9) + #84 (5fe58618), ops #62 (5ee6997c).
  Argo settled 16:30 (every app Synced and Healthy on the merge commits, every pod ready).
- Production steps: deploy:kubeadm:upgrade 1.36.7 (ten v1.36.7), deploy:cilium:upgrade 1.20.5, deploy:forgejo:upgrade
  (pi1, pi2), deploy:host-hardening, deploy:pi-restore-check - each failed=0.
- Backups the moves call for: etcd etcd-20261129-143931.db; Kafka dump 20261129T143952Z (Kafka holds everything its
  dumps held); ClickHouse logs/20261129T144145Z; restore-check age OK; CNPG base backups of schnappy-grafana-pg,
  schnappy-sonarqube-pg, schnappy-production-postgres, woodpecker-postgres (WAL archiving True each).
- Verified 16:55-17:06 (the hold stopped early, the operator's call): 31/31 apps Synced and Healthy, no pod outside
  Running/Completed, no alert but Watchdog.
