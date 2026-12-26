# Kubernetes 1.38.0, Woodpecker's chart 4.0.0, Renovate 45.49.9 - applied 2026-12-26

Times are EET, from each run's own log. No review before any of them (the owner's way since that day).

## Kubernetes 1.37.4 -> 1.38.0 (`task upgrade:wave UNIT=kubernetes-1.38`, its third start)

- infra #147 and platform #157 (the kubectl image alpine/k8s 1.38.0), ops #241 (the node's packages 1.38.0-1.1).
- As the tool timed it: the copy ready 60 min 03 s (a build), the unit proven on the copy 22 min 19 s (21:22-21:44,
  Kubernetes' own upgrade on the copy among its steps), infra dda87fce and platform 34407e96 merged 21:45, Argo
  applies them 5 min 09 s, deploy:kubeadm:upgrade 7 min 05 s (21:50-21:57), ops 950dd682 merged 21:57 with [CI SKIP],
  production verified 21:58.
- After it: the node Ready on v1.38.0 (containerd 2.3.6), the control plane's four pods ready, etcd 3.7.3-0 (kubeadm
  1.38's own, the minor 1.37 left), CoreDNS v1.15.0, every Argo application Synced and Healthy, the public sites 200.
- The Pis' daily restore check restores ten's etcd snapshot with production's own etcd image: its pin moved to
  3.7.3-0 with this record (the digest ten's kubelet pulled, the registry's the same).
- Its first two starts stopped before the copy, nothing merged: the unit's ops branch had been cut before the majors
  unit landed (rebased through Renovate by hand), then its ops build was red on the harness map (fixed on main, #249).
- Run outside two upstream support lists as read that day: containerd's table has no row for 1.38 yet, and
  scylla-operator 1.24's ends at 1.37. The copy's proof and production's checks passed on both.

## Woodpecker's chart 3.7.8 -> 4.0.0 (by hand: the preset sets it aside, the copy runs no Woodpecker)

- Chart 4.0.0 does not render with the values 3.7.8 took: its `probes` key is gone. Fixed forward on the unit's branch
  (infra 921ecaa: the two probes stated whole); rendered with it, 4.0.0 gives the same seven objects as 3.7.8.
- infra #149 (7b711579) merged 21:59, settled and quiet 22:02: the application Synced and Healthy on 4.0.0, the server
  restarted once, server and agent still v3.21.0 (their images are pinned in infra's values), the CI answering.
  ops #248 (41b9fbcb) merged 22:02 with [CI SKIP]. This record's own build is the pipeline that proves it runs.

## Renovate 45.49.6 -> 45.49.9 (ops only; by hand: the wave tool refuses a unit with no production step)

- Its proof needs no copy: the image's version, the config validator on both presets, a read-only lookup over infra,
  platform and ops - no error logged (22:03-22:06). ops #247 (57e48c7d) merged 22:07 with [CI SKIP].
