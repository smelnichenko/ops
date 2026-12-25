# kubernetes-1.37 - applied 2026-12-25 (by hand)

Times are EET, each read from the run's own timestamped log. One-way: etcd 3.7 does not go back to 3.6 (the owner's
go-ahead 21:38, asked right before).

- Before it, the same day: Cilium 1.21.0-pre.5 (1.21 is the line that supports 1.37), cert-manager 1.22.0 (1.21 supports
  Kubernetes to 1.36), and the tooling's 1.37 entries (ops #224: its packages and containerd range, a rebuild's minor
  read off one line, etcd moved to the floor 3.7 wants before kubeadm 1.37 brings 3.7).
- Proven on the Vagrant copy 20:41-21:18 (the copy built 19:34-20:40 on production after the day's second wave): the
  infra and platform change (alpine/k8s 1.37.4) 3 min 17 s; upgrade-kubeadm.yml 10 min 43 s - etcd 3.6.8 -> 3.6.18
  healthy after 2 min 14 s, `kubeadm upgrade apply` v1.36.8 -> v1.37.4 in 7 min 8 s; the copy's whole check 22 min.
- Production: an etcd snapshot first (etcd-20261225-193903.db). infra #38 (9aab45b9) and platform #41 (d41d5bc0) merged
  21:39, applied and quiet 21:42. `deploy:kubeadm:upgrade -e k8s_upgrade_to=1.37.4 -e k8s_upgrade_package=1.37.4-1.1`
  21:42-21:50, failed=0: etcd healthy on 3.6.18 after 51 s, the apply 6 min 3 s. ops #53 (01fd33d9) merged 21:51.
- Verified 21:52: the node Ready on v1.37.4; etcd 3.7.0-0, the API server, controller manager and scheduler v1.37.4,
  each ready; CoreDNS v1.14.6; every app Synced and Healthy, no critical alert; no pod with FailedCreatePodSandBox
  (1.37.3's note on user-namespace pods); the four public sites answer 200. kubeadm#3351 (the old manifest put back
  over 3.7's data when the apply's wait runs out) did not occur.
- After it: an etcd snapshot of the 3.7 data, by the backup's etcdctl 3.6.18 (etcd-20261225-195247.db) - taken and
  uploaded.
