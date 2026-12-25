# wave-patches - applied 2026-12-25 (by hand)

Times are EET, each read from the run's own timestamped log.

- One review of the whole wave (three diffs) 12:15; no upstream blocker. The preset's gap it found (fluent-bit's CI
  copy not moved with the chart's image) fixed in ops #220 before the wave's platform build.
- Test environment first: infra #138 (9c637258: Valkey 9.2.2, the Postgres image's rebuild) merged 13:56, platform #153
  (db21c2c9: curl 8.24.0) 14:09. The test Postgres on the new image 13:59 - a vector query answers (the extension
  installed 0.8.7, 1.0.0 available), masi-test logged no error. Verified 14:11: settled and quiet.
- Proven on the Vagrant copy 13:36-14:38 (the copy built 12:28-13:33): the infra and platform change 8 min 39 s,
  Gateway API 1 min, local-path 1 min 20 s, Argo CD 1 min 40 s, Patroni 1 min 19 s, Vault 1 min 30 s, Forgejo 1 min 21 s,
  Keycloak 1 min 58 s, the mesh restart with the copy's whole check 32 min, the Pis' restore check 5 min, Renovate's
  image 4 min. The restore check first ran before the checks that make its backups (the checks run once a unit since
  ops #221) and failed for it; run after them it passed - copy-unit.sh now runs the smokes last.
- Merged 14:38-14:39: infra #137 (5ae6b890), platform #152 (61499de9). Argo applied both, settled and quiet 14:46
  (7 min 13 s). ops #213 (b0aa05a6) merged 15:12, after production's steps.
- Production steps, the proof's order and the proof's values, each failed=0: Gateway API v1.7.1 (12 s), local-path
  v0.0.39 (35 s), Argo CD chart 10.20.12 / v3.6.6 (1 min 2 s), Patroni 4.1.6 (29 s), Vault 2.2.3 (54 s), Forgejo 15.0.14
  (38 s), Keycloak 26.8.4 (1 min 42 s), the Pis' restore check (9 s), a running build waited for (3 min 18 s), the mesh
  restart to Istio 1.32.2 (14 min 51 s). 14:46-15:10.
- Verified 15:11: every app Synced and Healthy, no critical alert (no hold: the owner, 2026-12-25); every running pod
  on the 1.32.2 sidecar; pmon.dev, git.pmon.dev, auth.pmon.dev and ci.pmon.dev answer 200.
- With the wave, as its images moved: cert-manager 1.21.4, Velero chart 12.2.6, Grafana 13.4.1, ClickHouse 26.8.72.6,
  fluent-bit 5.2.2, Centrifugo 6.10.6, browserless 2.66.1, the etcd backup's etcd 3.6.18, alpine/k8s 1.36.8.
- Backups the moves call for, 15:13-16:09: etcd snapshot (21 s); ClickHouse's logs (7 min 33 s); base backups of
  schnappy-grafana-pg (26 s), schnappy-sonarqube-pg (36 s), woodpecker-postgres (6 min 17 s) and
  schnappy-production-postgres (46 min 48 s, backup 20261225T132220 - the playbook gave up on it after its ten
  minutes while it ran on: the database is 28.8 GB now, masi's house_address 25.6 GB; tasks/cnpg-backup.yml waits
  for the backup's end since). Its Backup object upgrade-base-backup-1798204910 is left in schnappy-production.

