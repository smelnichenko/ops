# observability (kube-prometheus-stack 94.7.1) - applied 2026-12-26, the wave tool's first real run

Times are EET, each read from the run's own timestamped log (`task upgrade:wave UNIT=observability`).

- kube-prometheus-stack 94.5.0 -> 94.7.1 (infra #146, platform #156's CI pin), and blackbox-exporter's
  prometheus-config-reloader v0.95.2 -> v0.96.0 (platform #156). No test twin exists for the unit.
- The wave's one review (2026-12-26, with the patches unit): no blocker. On production's values the chart's change is
  labels alone - Grafana, Alertmanager, kube-state-metrics and node-exporter are off in this chart and pinned
  elsewhere; operator v0.95.2, Prometheus v3.16.0 and all ten CRDs unchanged. The reloader is taken as Renovate
  proposes it, a minor ahead of the operator the chart ships (v0.96.0 comes with chart 96.8): its code did not change
  between the two tags; the template's "reuses the operator's reloader image" is no longer true until the chart
  catches up.
- The wave, as the tool timed it (12:04-13:23):
  - 58 min 39 s  the copy ready - a full rebuild: the Manager unit's ops half had changed a file its base is built from
  - 14 min 31 s  the unit proven on the copy
  - 4 min 09 s   infra #146 (822de59f) and platform #156 (e612db12) merged 13:18, Argo applies them (verify)
  - 1 min 02 s   production verified after the wave; 7 s the inventory read
- After it: Prometheus and its operator did not restart (pods 8 days old), blackbox-exporter came back 2/2 on the new
  reloader, the application Synced and Healthy.
- What the run showed in the tool, fixed in this change: it left the local infra and platform mains where its own
  merges had been made from, so the next unit stopped at "the copy ready"; and that unit's branches, cut before this
  one landed, had to be rebased by hand through Renovate (scripts/wave-current.sh, the wave's new step).
