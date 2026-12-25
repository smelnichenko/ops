# wave-patches (the day's second wave) - applied 2026-12-25 (by hand)

Times are EET, each read from the run's own timestamped log.

- cert-manager 1.21.4 -> 1.22.0, browserless 2.66.1 -> 2.68.0, Argo CD's chart 10.20.12 -> 10.20.13 (Argo CD 3.6.7:
  two critical and two high advisories fixed), Renovate's image 45.30.12 -> 45.49.0. No test-environment unit.
- Its one review 18:01-18:10 (infra #139, platform #154, ops #226): no blocker for cert-manager, the chart or Renovate.
  browserless 2.68.0 was 6.6 hours old when the branch was cut - ghcr gives Renovate no release dates, so the preset's
  three days do not apply and the copy's proof and the review are its gate (plan 120); Chromium 160 -> 161; masi's own
  CI still runs 2.66.0. Taken with the wave: the upstream diff read in full touches nothing masi uses, and the way
  back is one digest line on a pod that holds no data.
- cert-manager 1.21 supports Kubernetes to 1.36 and 1.22 supports 1.34-1.38: this wave lands before Kubernetes 1.37.
- Proven on the Vagrant copy 18:49-19:23 (the copy built 16:46-17:45): the infra and platform change 2 min 36 s,
  Argo CD's chart 3 min 51 s, the copy's whole check 23 min 39 s, Renovate's image 3 min 40 s.
- Merged 19:24: infra #139 (428fd348), platform #154 (d3e1d76a). Argo applied both, settled and quiet 19:30
  (6 min 20 s). `deploy:argocd` with the proof's values 1 min 45 s, failed=0. ops #226 (4450ad0c) merged 19:33.
- Verified 19:35: every app Synced and Healthy, no critical alert; cert-manager's three Deployments on v1.22.0, the
  cert-manager and cluster-config apps Synced and Healthy (the issuers' new default field left them in sync); Argo CD
  v3.6.7; `check:production:acme` issued and deleted its staging certificate, failed=0; the masi-browser pod Running
  at 294Mi of its 1536Mi.
