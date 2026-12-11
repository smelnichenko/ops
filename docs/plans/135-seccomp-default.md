# Plan 135: seccomp on for every pod

Status: written 2026-12-01 at the operator's decision the same evening (with plan 133's own profiles and admission
rule), reviewed (architecture pass) and cut to the minimum. DONE 2026-12-02 (ops #147): both must-haves, below. The
workloads not restarted since switch at their next start.

## Why

Seccomp filters which system calls a process may make. On ten the kubelet's `seccompDefault` is `false` (the live
value; ops never sets it), so every container that names no seccomp profile runs with no filter at all. Pod Security
baseline lets that pass: it forbids only an explicit `Unconfined`. Turning `seccompDefault` on gives every such
container containerd's `RuntimeDefault` profile - the profile most of the cluster already asks for.

## Facts (read 2026-12-01, live)

- 203 containers name `RuntimeDefault`; 6 name `Unconfined` and 1 is privileged - all seven in the `cilium` DaemonSet
  (an explicit profile wins over the default; containerd applies no seccomp to a privileged container).
- Containers that name none and will change (38 owners): istiod and istio-cni's `install-cni`; the `cilium-envoy`
  DaemonSet; coredns; cert-manager's porkbun webhook; local-path-provisioner and the helper pods it starts for every
  volume (CI's workspaces among them); the blackbox exporter and the infra gateway; s3gw's and SonarQube's setup Jobs
  (aws-cli, curl - their servers already run `RuntimeDefault`); in production and test the Kafka pool, Strimzi's entity
  operator, the Postgres init Job and the ScyllaDB datacenter; scylla-manager and its datacenter; the scylla-operator
  and its webhook; Velero (server, node agent, kopia maintenance Jobs); Woodpecker's server and agent; and every CI step
  but the BuildKit build steps (plan 133). No pipeline uses Docker-in-Docker, Testcontainers or a privileged step.
- `RuntimeDefault` is containerd v2.3.6's default (`contrib/seccomp`): Linux AIO (`io_setup`, `io_submit`, ...),
  `seccomp`, `membarrier`, `sched_setaffinity` allowed; `io_uring_*` and `keyctl` absent; namespaces, mounts, `bpf`,
  `perf_event_open` refused to a container without the matching capability. ScyllaDB already runs Linux AIO (its log:
  `Reactor backend: linux-aio`).
- The kubelet uses a container's profile, then its pod's, then the default; the default applies when a container
  starts - a restarted container switches at once, a running one never. The kubelet's restart leaves running
  containers alone.
- node-config.yml keeps kubelet settings in `/var/lib/kubelet/config.yaml` and in the `kube-system/kubelet-config`
  ConfigMap (kubeadm rewrites the file from it on an upgrade), writing only the keys it lists, and restarts the kubelet
  only when the file changed.

## Design

`seccompDefault: "true"` in node-config.yml's kubelet settings (the file and the ConfigMap, under a key of its own - a
string: the ConfigMap's patch compares text, and a YAML bool would reach it as Python's True and patch on every run).
upgrade-kubeadm.yml's checks before and after an upgrade want it with the other settings node-config keeps (the grace,
the image GC thresholds), so no kubeadm upgrade drops it. The kubelet-grace harness: the ConfigMap's true kept and false
patched, the file's line added, replaced or kept, both upgrade checks. Every workload then switches on its own next
start: a deploy, a crash, a node reboot (ten reboots after unattended upgrades). Nothing is recreated for it.

## Must-haves

1. **The copy.** Its base is rebuilt (deploy/ansible is in its fingerprint) and cold-booted, so every pod starts under
   the setting; every copy check green, and the setting read back - `seccompDefault: true` in the kubelet's live config
   (`/api/v1/nodes/<node>/proxy/configz`), and `Seccomp: 2` in a ScyllaDB process's `/proc/<pid>/status`. A workload
   that fails under it is named with its own error before production.
   *Done 2026-12-02 (04:30-05:40 EET):* base built from nothing, every copy check green, inventories match. Read back:
   configz, the file and the ConfigMap `seccompDefault: true`; of the 104 running containers 103 at `Seccomp: 2`, both
   ScyllaDB processes among them - the one at 0 is cilium-agent (privileged). upgrade-kubeadm's two checks, run on the
   copy node, read back exactly the settings they want.
2. **ten.** Outside the nightly pipelines (depcheck 02:00 UTC, pitest 03:30 UTC: a red one on main pages), with no
   merge until this step ends. `task deploy:node-config -- --check --diff`, then the run (the kubelet restarted once);
   `seccompDefault: true` in its live config - a run cut short between the file and the restart leaves the file
   written and the kubelet on the old value (a re-run sees the file unchanged): configz disagreeing with the file means
   `systemctl restart kubelet`. Every new CI step pod runs under the default from that restart. Then the pods the copy
   cannot run: Woodpecker's server and agent restarted once, between pipelines, and one pull request pipeline re-run in
   each repo with step images of its own - ops, platform, infra, masi, site, monitor, radar, game-scp (a red pull
   request pages no one; the BuildKit builds keep their own profile) - each green before the merges resume.
   *Done 2026-12-02 (04:53 UTC, after the nightly pipelines and both main CIs, Woodpecker idle):* the preview showed
   the file's line, one kubelet restart and the ConfigMap's one line; the run changed those three. configz, the file
   and the ConfigMap `true`; upgrade-kubeadm's two checks, run on ten, read back exactly the kept list; restarts 115
   before and after. Of 146 containers 108 filtered, 38 not yet (the Facts' owners, and the cilium agent -
   privileged). Woodpecker's server and agent restarted (their pods deleted, so Argo sees no drift) and filtered
   since. CI under the default, all green: masi 1428, site 371, monitor 227, radar 2192 (pull request pipelines re-run),
   ops 1392, platform 964, infra 1439 (an empty commit on a throwaway branch, deleted after), game-scp 22 (a manual
   run on such a branch: an image tag nothing runs).

## The way back

A forward change: `seccompDefault: "false"` in node-config.yml, then `task deploy:node-config` (the file and the
ConfigMap written, the kubelet restarted, its live value read back by the run itself), and the broken workload
restarted. It runs from the change's branch, before its merge: ops merges wait for CI, which runs on ten's Woodpecker -
the thing that may be broken. A revert would not do it - node-config writes only the keys it lists, so a removed key
keeps its value. For one workload alone: `seccompProfile: {type: Unconfined}` in its values, what it runs with today
(Pod Security admits it outside the baseline namespaces, argocd and woodpecker). Only the node-wide way back exists for
Woodpecker and CI's steps (woodpecker is a baseline namespace), ScyllaDB (its ScyllaCluster has no securityContext
field) and coredns (kubeadm owns its Deployment).

## Risks

- **A workload that makes a refused call** - most likely among those the copy leaves out (Woodpecker and CI's steps,
  SonarQube's Jobs, the test environment). Must-have 2's CI run covers the steps; the others switch on their next
  start and fail loudly if they do.
- **The kubelet restart** on ten: seconds; running pods untouched.
- **A failure days later.** The workloads not restarted switch at their next start - most likely all at once, at an
  unattended-upgrades reboot. A workload failing at its first start after must-have 2 is this plan's until shown
  otherwise (its error read for a refused call), whatever else moved with it.
