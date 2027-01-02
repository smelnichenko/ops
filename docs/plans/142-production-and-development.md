# Plan 142: production and development apart

## Goal

What runs on ten is two subsets. Production is the product and everything it runs on. Development is the tools and
environments we build it with. The Vagrant copy is built from the production subset alone. The development subset goes
on top of a running copy only when the work is on it, and then the copy holds all of ten. A copy run for ops work never
brings up Paca, agentmemory, Woodpecker, SonarQube or the test environment.

## The subsets

| Subset | Applications |
|---|---|
| production | cluster-config, argocd-extras (its production parts), cert-manager, porkbun-webhook, external-secrets, metrics-server, istio-base, istiod, istio-cni, cnpg, plugin-barman-cloud, strimzi, scylla-operator, scylla-manager, prometheus, schnappy-observability, velero, schnappy-infra-data, schnappy-infra-mesh (the gateway), the production environment (schnappy-production-apps, -data, -mesh, -realtime) |
| development | paca, paca-database, agentmemory, woodpecker, schnappy-sonarqube, the test environment (schnappy-test, schnappy-test-apps, -data, -mesh), schnappy-pr-envs, argocd-extras' preview parts (stale-pr-envs-cronjob, preview-shared-secrets, the pr-envs project) |

Development runs on production's subset (Istio, the gateway, the operators, External Secrets, observability).
Production depends on nothing of development.

## infra

- `root` keeps `clusters/production/argocd/apps/`: the production subset, plus one Application, `development`, in
  the last wave. It points at `clusters/production/argocd/development/`, which holds the development subset's
  Applications.
- The environment ApplicationSets stay as they are and keep generating both environments: a changed generator deletes
  the test environment's Applications, and their finalizer deletes its resources. The test environment is
  development's because its namespace Application, `schnappy-test`, is in `development/`: the copy's production set
  leaves out the directories of every environment whose Application is there.
- argocd-extras' preview parts move into `development/`.
- The move deletes and restarts nothing. `root` does not prune, every moved Application keeps its name, and
  `development` adopts it as it stands.

## agentmemory

agentmemory is development, but it runs in schnappy-production and keeps its data in production's CNPG cluster. It
moves to a namespace of its own with a CNPG cluster of its own, as Paca has. Its database is moved once, with
agentmemory stopped for the move.

## The copy (ops)

One copy at a time (aqua holds one), of one of two sets. `.copy/copy-set` records which:

| Set | What the copy holds |
|---|---|
| production (the default) | the base (the Pis, the node) and the production subset |
| development | the same, and the development subset on top: all of ten, nothing left out |

The development copy is the full copy. What the copy leaves out today because it reaches git.pmon.dev runs in it
too, pointed at the copy's Forgejo: Woodpecker signs in through the copy's Forgejo, and the PR-environment generator
reads the copy's Forgejo API. The mirror rewrites those addresses as it rewrites the rest.

Tasks:

- `task test:copy:build [SET=development]`: builds the base, then the production subset, then, for development,
  the development Application mirrored and settled.
- `task test:copy:ready [SET=development]`: reverts to the base snapshot and boots it. The snapshot is the same for
  both sets. For development it adds the development layer on top. Moving from one set to the other is a `ready` with
  the other `SET`.
- `test:copy:change`, `test:copy:check`, `test:copy:playbook`, `test:copy:unit` and `test:copy:drop` work on the copy
  as it stands. `check` runs production's checks always, and development's on a development copy:
  - Paca's API answers;
  - agentmemory's MCP server answers;
  - Woodpecker's server and SonarQube answer;
  - the test environment's apps pass the k6 smoke;
  - a pull request opened on the copy's Forgejo gets its preview environment, and Woodpecker runs its pipeline;
  - every Application of production's Argo CD is in the copy's, by name (the copy's inventory against production's).
- `scripts/copy-unit.sh` picks the set: a unit that touches development's files is proven on a development copy, the
  rest on a production copy.

What the copy needs for each set:

- `scripts/vagrant-gitops-mirror.py`:
  - it mirrors the development Application only for development;
  - the hand list of left-out paths (INFRA_DROP) goes.
- `scripts/production-inventory.sh` records each subset apart. A copy is judged against the parts of production's
  inventory it holds.
- Both sets pause the factory, as the copy does now.
- The node's memory:
  - measured at rest for each set;
  - the Vagrantfile and the host guard take the set's size;
  - vagrant-libvirt applies a new size when the node boots.
- The development set needs the Secrets made by hand in production (Paca's, agentmemory's). The copy makes them as
  production made them: infra's own one-time scripts (`paca-once.sh`, `agentmemory-once.sh`) run on the copy's node
  after the development mirror, agentmemory's Claude token a stand-in.

## The copy's memory: why it ran out

Since 2026-12-26 the copy's node has 20 GB, because at 18 GB the kernel killed its pods.

Measured on 2027-01-02, a copy at 18 GB with all of today's applications:

- At rest its node had 0.5 GB available. It has never had room: 16.95 of 18 GB used on 2026-11-14, 16.4 to 17.4
  after Kubernetes 1.37, 17.46 now.
- The kernel killed masi's JVM (0.76 GB anon and its 0.5 GB heap) 15 minutes after masi started, as on 2026-12-25
  when masi seeded its places. The kernel's report: 13.1 GB anon and 3.7 GB shmem at the kill. Of that:
  - 9 JVMs: 4.2 GB anon and ~2.4 GB of ZGC heaps;
  - kube-apiserver: 1.7 GB;
  - 25 Istio sidecars: 1.4 GB;
  - Argo CD: 0.6 GB;
  - the containerd shims: 0.5 GB.
- kube-apiserver without its watch cache: 1.44 GB against 1.79 GB.
- Production's pods on ten: 36.6 GB. Of that, development 7.4 GB:
  - the test environment: 6.8 GB;
  - Paca: 0.27 GB;
  - agentmemory: 0.18 GB;
  - Woodpecker: 0.13 GB.
- The copy's production pods: ~15 GB. The full copy then needs a node of about 24 GB. With the Pis (4 GB) and the
  host's reserve (2 GB) that is 30 GB, and aqua has 26 GB available with the factory paused. The development layer
  has to come down by about 4 GB in the copy, most of it the test environment.

This task finishes it, with the split's copy runs:

- The production copy is built at 18 GB.
- At rest, the memory of every pod and of the kernel is read from the node's cgroups and `/proc/meminfo`, and saved in
  `.copy/`.
- The kernel's OOM reports are saved from the node's journal into `.copy/` before the VMs go, with every process's
  memory in them.
- Prometheus scrapes kube-apiserver, in production and in the copy, so its memory has a history.
- The copy runs at the smallest settings that are enough, not production's: every value found by measurement on the
  copy, the production copy first, then the development layer.
  - A JVM's heap: the live set measured from its GC log (`-Xlog:gc`) at rest, at start (masi's places) and through a
    full `test:copy:check`; `-Xmx` the largest live set with headroom for allocation during a collection, `-Xms` the
    same. It is enough when the same run logs no ZGC "Allocation Stall" and no OutOfMemoryError (Oracle's ZGC guide:
    too little headroom stalls the application threads, and that is to be avoided).
  - A JVM's memory outside the heap: Native Memory Tracking (`-XX:NativeMemoryTracking=summary`, read with `jcmd`
    from a JDK container beside the pod), by category. Then one flag at a time, each kept only when it measurably
    lowers the committed memory: the malloc arenas (`MALLOC_ARENA_MAX`), the optimizing compiler
    (`-XX:TieredStopAtLevel=1`), the code cache.
  - The stores and the rest (Postgres' shared buffers, Kafka's and OpenSearch's heaps, Scylla, ClickHouse,
    Prometheus, Mimir, SonarQube's three JVMs, the Istio sidecars): what each uses at rest and through the checks,
    against what it is given.
  - kube-apiserver's watch cache: measured without it.
  - Disks: every volume's used bytes after the data seed and a full check run, and each VM's disk on aqua; a volume's
    size and a VM's disk from them.
  - Each value written in the overlay with what it was measured at.

- An OOM watch runs beside every copy run (build, ready, change, check, unit, the development layer). It follows the
  node's and the Pis' kernel logs and every pod's `OOMKilled`, from the VMs' first boot to the run's end. A kill
  is reported in the run's output as it happens: the process and pod killed, its memory, and the node's memory at
  that moment. The kernel's full report goes into `.copy/oom/`.

Acceptance:

1. The cause is named with the numbers that show it: what holds the memory that did not before, from the saved
   measurements and OOM reports.
2. Both copies fit on aqua: the production copy, and the development copy (the development subset on top of it).
   Each runs at rest on its node with at least 2 GB available, and through a full `test:copy:check` with no OOM
   kill. The host guard lets each one start with the factory paused.
3. Every pod's memory request in the copy's overlays is its measured use at rest, written beside it. Each node's size
   is the sum of the requests and the node's own measured use (kernel, kubelet, containerd), with the margin named.
   The Vagrantfile and the host guard hold both sizes.
4. An OOM kill during any copy run is in the run's output when it happens, naming what was killed and why, and its
   report is in `.copy/oom/`. A test kills a pod for memory on the copy and finds it reported.
5. kube-apiserver's memory is a series in production's Prometheus.

## Order

1. infra: the split, deleting and restarting nothing.
2. ops: the copy's mirror, tasks, inventory and checks for each subset. The mirror reads the development subset from
   infra, so both are proven together: the production copy built from nothing on infra's branch
   (`test:copy:build INFRA_REF=<branch>`), then the development layer on it (`test:copy:development`). infra merges
   first, then ops. The copy proof of the ops branch follows: the production copy then builds without Paca's and
   agentmemory's Secrets.
3. The copy's memory (the task above), on the copy runs of steps 1 and 2. It is done when its acceptance holds.
4. agentmemory out of production's namespace and database.
5. Paca's and agentmemory's Secrets in Vault, read by External Secrets, their current values copied once (open: a
   decision pending).

## Tests

- Unit: the mirror's sets (`mirror-set`: what the production set leaves out and refuses, the development set
  mirrors), the inventory's tree (`version-inventory-tree`), the inventory's two parts (`production-inventory`), the
  set's inventory (`copy-set-inventory`), and `test:copy:development` in `copy-tasks/expected.json`.
- The copy: the production copy built from nothing, its checks, its memory at rest; then the development layer on it,
  its checks and the node's memory.
