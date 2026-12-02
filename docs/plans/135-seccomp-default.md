# Plan 135: seccomp on for every pod

Status: written 2026-12-01 at the operator's decision the same evening (with plan 133's own profiles and admission
rule), reviewed (architecture pass) and cut to the minimum; implementing 2026-12-02 (branch feat/seccomp-default),
must-have 1 next.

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
string, as kubeadm writes it back, so a later run does not flip it), and the kubelet-grace harness's cases for it
(true, "true", false). Every workload then switches on its own next start: a deploy, a crash, a node reboot (ten
reboots after unattended upgrades). Nothing is recreated for it.

## Must-haves

1. **The copy.** Its base is rebuilt (deploy/ansible is in its fingerprint) and cold-booted, so every pod starts under
   the setting; every copy check green, and the setting read back - `seccompDefault: true` in the kubelet's live config
   (`/api/v1/nodes/<node>/proxy/configz`), and `Seccomp: 2` in a ScyllaDB process's `/proc/<pid>/status`. A workload
   that fails under it is named with its own error before production.
2. **ten.** `task deploy:node-config -- --check --diff`, then the run (the kubelet restarted once); `seccompDefault:
   true` in its live config. Then the pods the copy cannot run: Woodpecker's server and agent restarted once, between
   pipelines, and one ci-tools pull request's CI green (its test steps under `RuntimeDefault`, its BuildKit builds
   under their own profile as before - a red pull request pages no one) before any repo's CD runs.

## The way back

A forward change: `seccompDefault: "false"` in node-config.yml, then `task deploy:node-config` (the file and the
ConfigMap written, the kubelet restarted), and the broken workload restarted. A revert would not do it - node-config
writes only the keys it lists, so a removed key keeps its value. For one workload alone: `seccompProfile:
{type: Unconfined}` in its values, what it runs with today (Pod Security admits it outside the baseline namespaces,
argocd and woodpecker).

## Risks

- **A workload that makes a refused call** - most likely among those the copy leaves out (Woodpecker and CI's steps,
  SonarQube's Jobs, the test environment). Must-have 2's CI run covers the steps; the others switch on their next
  start and fail loudly if they do.
- **The kubelet restart** on ten: seconds; running pods untouched.
