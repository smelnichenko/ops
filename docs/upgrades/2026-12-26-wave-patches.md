# wave-patches (ClickHouse 26.8.73.10, aws-cli 2.44.7, Renovate 45.49.6) - applied 2026-12-26

Times are EET, each read from the run's own timestamped log (`task upgrade:wave UNIT=wave-patches`).

- ClickHouse 26.8.72.6 -> 26.8.73.10 (infra #145, platform #155: production's values, the chart's default, platform's
  CI), aws-cli 2.44.6 -> 2.44.7 (platform #155), Renovate 45.49.0 -> 45.49.6 (ops #234). No test twin exists for it.
- In production: the unit proven on the copy 16:54-17:12 (18 min 05 s), infra #145 (bc399625) and platform #155
  (e966b1e4) merged 17:13, Argo applies them 3 min 07 s, ops #234 (98024107) merged 17:16 with [CI SKIP], production
  verified 17:17.
- After it: ClickHouse on 26.8.73.10, restarted once, 35,254 log rows in the three minutes after; every Argo
  application Synced and Healthy. The first Renovate run on 45.49.6 started 17:18.
- It took five starts of the tool, the unit itself never at fault:
  1. 13:23 - the local infra and platform mains were where the wave before (observability) had left them, and this
     unit's branches had been cut before that one landed. Now the tool's own step (scripts/wave-current.sh, ops #236).
  2. 13:40 and 3. 14:46 - "the copy ready" failed in its smoke: the copy's 18 GB node ran out of memory (the kernel:
     global_oom, 14:13 and 15:43) and killed masi, the second time after a full 59-minute build. A readiness run that
     fails forgets the copy's base, so each retry was a whole build.
  4. 15:46 - stopped by hand four minutes in, when the owner had the copy's node raised to 20 GB (ops #237).
  5. 15:58 - on 20 GB: the copy ready in 56 min 34 s, no memory kill (2.1 GB available at rest, where 18 GB left
     0.6 - 1.6).
- Seen on the way, not fixed: a failed on-demand smoke on the copy leaves K6SmokeTestFailing firing there for a day
  (each run carries its own testid label), so every later check on that copy fails until it is built anew.
