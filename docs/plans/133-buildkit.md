# Plan 133: image builds move from Kaniko to BuildKit

Status: DONE 2026-12-02. Every image build of the 13 pipelines runs rootless BuildKit under the node's `ci-buildkit`
AppArmor and seccomp profiles, admitted by an allowlist that keeps every other pod from naming a Localhost profile;
Kaniko is gone (ops #143, infra #100, ci-tools #11 #12 #13 #14, sonar-scanner #12, keycloak-theme #4 #5, platform #99,
hyperfoil #12, game-scp #6, chess #31, chat #38, admin #40, monitor #52, site #92 #93 #94, masi #290, ansible-lint
#20). Each deployed app's first image matched its last Kaniko image, config and files (chess's but for setgid on two
directories - fixed in the BuildKit image the same night, below). What the move found is under Lessons.
Turning seccomp on for every other pod is plan 135 (docs/plans/135-seccomp-default.md).

## Why

Every image we deploy is built by Kaniko (`gcr.io/kaniko-project/executor:debug`) in a Woodpecker step. Google archived
Kaniko on 2025-06-03: no more fixes, security ones included. On 2026-12-01 Renovate proposed a community fork
(`ghcr.io/osscontainertools/kaniko`) in nine repos; the operator chose BuildKit, Docker's own builder, instead.

## Facts (read 2026-12-01)

- **Where Kaniko runs.** 13 pipelines:
  - the CD of admin, chat, chess, masi, monitor, site, game-scp and keycloak-theme;
  - the CD of ansible-lint, ci-tools, hyperfoil and sonar-scanner;
  - ci-tools' CI (a build without a push);
  - platform's `apt-cache.yaml`.
- **What production runs of them:** the six apps through Argo; hyperfoil's `:latest` every night at 03:00
  (`schnappy-production-hyperfoil-load`, `IfNotPresent`); apt-cacher-ng pinned to a tag by hand. Nothing deploys
  keycloak-theme's image (its CD only pushes it). Every CI pulls `ci-tools:latest`; ops' CI pulls `ansible-lint:latest`.
- **The flags differ by repo:**
  - context: `.` in most; `.docker-context` in site and game-scp; `apt-cache` in platform; game-scp and sonar-scanner
    pass no `--dockerfile`;
  - destinations: one (`<repo>:<sha>`) in most; two (`:<sha>` and `:latest`) in sonar-scanner, hyperfoil and
    ansible-lint;
  - cache: the eight app CDs `--cache=true --cache-repo=git.pmon.dev/schnappy/<repo>/cache`; the others none;
  - Docker Hub through Nexus (`--registry-mirror=nexus.pmon.dev:8082`, plain HTTP) everywhere but game-scp;
  - ci-tools also writes a bare-digest file, which `ci-promote-latest` reads, and sets labels; sonar-scanner passes a
    build arg.
- **Every Kaniko step runs as uid 0** (`securityContext: {runAsNonRoot: false, runAsUser: 0, runAsGroup: 0}`), root
  only inside its pod's user namespace; ops' ci-nonroot harness names it as CI's one root exception. The registry login
  is a Docker `config.json` written in the step from the `registry_user` and `registry_token` CI secrets.
- **Where the step runs.** The `woodpecker` namespace enforces Pod Security **baseline**: no privileged container, no
  added capability such as SYS_ADMIN, no `Unconfined` seccomp or AppArmor profile; a `Localhost` profile is allowed.
  Every step pod has its own user namespace of 65536 IDs (`WOODPECKER_BACKEND_K8S_USER_NAMESPACES=true`). Step pods run
  with no seccomp filter (kubelet `seccompDefault: false`, the live value; ops does not set it) and under containerd's
  default AppArmor profile, `cri-containerd.apparmor.d`, which has `deny mount,`.
- **Pod Security admits any `Localhost` profile name**, and the AppArmor package on ten (4.1) loads 76
  `flags=(unconfined)` profiles (runc, crun, buildah, rootlesskit, busybox, browsers and more): a pod naming one runs
  with AppArmor off. No pod names a `Localhost` profile today; four system pods (Cilium, istio-cni) set `Unconfined` in
  their privileged namespaces.
- **Tested on the workstation** (ten's kernel 6.12.118 and AppArmor 4.1), BuildKit v0.35.1 rootless with
  `--oci-worker-no-process-sandbox` (RUN steps share BuildKit's process namespace):
  - no seccomp filter, the default AppArmor profile: rootlesskit fails before any RUN step (`failed to share mount
    point: /: permission denied`); the flag does not help;
  - with AppArmor off: it builds, but the RUN step's uid map takes IDs 100000-165535, past a step pod's 65536;
  - under the `ci-buildkit` AppArmor profile (Design 1) with one subuid range `1001:64535`: a RUN step on each of eight
    bases (eclipse-temurin jre and jdk, node:26-alpine, nginx:alpine, keycloak, debian:13-slim, node:22-bookworm-slim,
    hyperfoil) builds, under `ci-buildkit (enforce)`;
  - but `apt-get` fails under that one range: its `_apt` user's group is `nogroup`, 65534, left unmapped (`setegid
    65534 failed`). With a second range, `1:999`, the map covers every ID to 65534 (rootlesskit takes both), apt
    installs, and ci-tools' and ansible-lint's own Dockerfiles build (crane's stage among them), as does
    nginx-unprivileged;
  - under containerd v2.3.6's RuntimeDefault seccomp profile (its `contrib/seccomp.DefaultProfile` for a container
    without SYS_ADMIN, generated as JSON): rootlesskit fails (`fork/exec /proc/self/exe: operation not permitted`) -
    `clone` with namespace flags, `unshare` and `mount` are refused. With `clone`'s condition dropped and `mount`,
    `pivot_root`, `setdomainname`, `sethostname`, `setns`, `umount2` and `unshare` allowed, apt and ci-tools'
    Dockerfile build.

  Not proven on ten: the setuid `newuidmap` and the nested user namespace inside a user-namespaced step pod.
- **Woodpecker v3.21** sets a step's AppArmor and seccomp profiles on its pod:
  `backend_options.kubernetes.securityContext.apparmorProfile` and `.seccompProfile`, each
  `{type: Localhost, localhostProfile: <name>}`; no server setting gates them.
- **BuildKit v0.35.1** is the latest release (2026-11-19). Rootless buildkitd reads its config only from
  `~/.config/buildkit/buildkitd.toml`; anywhere else the file is silently ignored.

## Design

Four pieces, then one step replaces another, repo by repo.

1. **The profiles**, each containerd's own default with what rootless BuildKit needs added:
   - AppArmor, `deploy/ansible/playbooks/files/apparmor-ci-buildkit`: containerd v2.3.6's default profile
     (`contrib/apparmor/template.go`, as rendered on Debian 13) named `ci-buildkit`, its `deny mount,` replaced by
     `mount, pivot_root,`. Its `abi <abi/3.0>` line stays: under 4.0 the kernel would mediate user-namespace creation
     for it, and every step would be refused;
   - seccomp, `deploy/ansible/playbooks/files/seccomp-ci-buildkit.json`: containerd v2.3.6's RuntimeDefault for a
     container without SYS_ADMIN, `clone`'s namespace-flag condition dropped, the seven calls above allowed, and the
     newer mount calls (`fsopen`, `open_tree` and the rest) answering ENOSYS as `clone3` does, so a runc that tries them
     falls back to `mount`.

   `tasks/node-config.yml` (`task deploy:node-config` on the live node) copies the AppArmor profile to
   `/etc/apparmor.d/ci-buildkit` and loads it on every run (`apparmor_parser -r`; at boot AppArmor loads it from
   there), and the seccomp profile to `/var/lib/kubelet/seccomp/ci-buildkit.json`: the kubelet passes that path, and
   containerd reads the file at each container create. Nothing uses them until a step names them.
2. **The admission rule.** infra's `clusters/production/cluster-config/localhost-profile-allowlist.yaml`: a
   ValidatingAdmissionPolicy and its binding (Deny). A pod may name a `Localhost` AppArmor or seccomp profile only from
   its namespace's allowlist - `ci-buildkit` and `ci-buildkit.json` in `woodpecker`, nothing elsewhere - read from the
   securityContext of the pod and of every container, and from the older annotations
   (`container.apparmor.security.beta.kubernetes.io/*`, `seccomp.security.alpha.kubernetes.io/pod`,
   `container.seccomp.security.alpha.kubernetes.io/*`). `Unconfined` stays as Pod Security has it (privileged
   namespaces only).
3. **The image.** ci-tools gains `buildkit/Dockerfile` (one RUN clears setgid from upstream's /home/user, below; USER set
   back to upstream's numeric `1000:1000`):
   `FROM moby/buildkit:v0.35.1-rootless`; `/etc/subuid` and `/etc/subgid` with the two ranges `user:1001:64535` and
   `user:1:999`; `/etc/buildkit/buildkitd.toml` with Docker Hub mirrored through Nexus over HTTP, named by `--config`
   (a missing or broken file stops buildkitd, where the user config path is silently skipped);
   `ENV BUILDKITD_FLAGS="--oci-worker-no-process-sandbox --config /etc/buildkit/buildkitd.toml"` and
   `BUILDCTL_CONNECT_RETRIES_MAX=50` (a step pod's CPU share is small). On a pull request ci-tools' CI pushes
   `git.pmon.dev/schnappy/buildkit:<sha>` and runs the smoke on it; after the merge its CD does the same, then moves
   `:latest` (the `org.opencontainers.image.revision` label `ci-promote-latest` wants), the chain starting after
   ci-tools' own promote (in Woodpecker a failed step skips every later one). The smoke runs the image as the steps
   will - uid 1000 under both profiles - on a real build of ci-tools' Dockerfile, then builds the BuildKit image by
   itself and pushes it to `buildkit:smoke` (the login, git.pmon.dev's certificate, a push). Renovate tracks the `FROM`
   line - the one place that holds the BuildKit version - and a bump can automerge only after that smoke.
4. **The step.** Image `git.pmon.dev/schnappy/buildkit:latest`, with
   `backend_options.kubernetes.securityContext: {runAsNonRoot: true, runAsUser: 1000, runAsGroup: 1000,
   apparmorProfile: {type: Localhost, localhostProfile: ci-buildkit}, seccompProfile: {type: Localhost,
   localhostProfile: ci-buildkit.json}}`. It writes the registry login to `$HOME/.docker/config.json`, then runs
   `buildctl-daemonless.sh build`, which starts BuildKit for the one build and stops it after:

| Kaniko | BuildKit |
|---|---|
| `--context=<dir> --dockerfile=<dir>/Dockerfile` | `--frontend dockerfile.v0 --local context=<dir> --local dockerfile=<dir>` |
| `--destination=<a>` (`--destination=<b>`) | `--output 'type=image,"name=<a>,<b>",push=true'` |
| `--cache=true --cache-repo=<repo>/cache` | `--export-cache type=registry,ref=<repo>/cache:buildkit,mode=max --import-cache type=registry,ref=<repo>/cache:buildkit` |
| `--registry-mirror`, `--insecure-registry` | the image's `buildkitd.toml` |
| `--build-arg K=V`, `--label k=v` | `--opt build-arg:K=V`, `--opt label:k=v` |
| `--digest-file=<f>` | `--metadata-file=<m>`, then `jq -r '."containerimage.digest"' <m> > <f>` |
| `--no-push` | `--output type=image,push=false` |

   `mode=max` keeps every stage's layers, as Kaniko's cache does (masi's Dockerfile relies on its builder stage being
   cached). `--skip-tls-verify-registry=git.pmon.dev` has no counterpart: step pods verify git.pmon.dev's certificate.
   game-scp's builds gain the Nexus mirror the others have. Each repo's PR also drops its Kaniko wait loops and the
   Kaniko mentions in its docs and comments.

## Must-haves

1. **The profiles on ten.** An ops PR with the two files and their tasks. A copy run, as it changes the node: the copy
   is rebuilt and cold-booted, and its check is `ci-buildkit (enforce)` loaded after the cold boot with no Ansible run
   since (shown 2026-12-01: the file written 19:51, the VM booted 19:55, the profile loaded); then `configure-node.yml`
   applied to the copy twice, the second run changing nothing (shown the same evening, every copy check green). (The
   copy has no Woodpecker; it proves the tasks and the loads, not a build.) Then on ten: `task deploy:node-config --
   --check --diff`, then the run. Check: `ci-buildkit (enforce)` loaded, `/var/lib/kubelet/seccomp/ci-buildkit.json`
   there, no pod restarted. Done 2026-12-01 23:25 (ops #143): the kubelet not restarted, restarts 116 before and after.
2. **The admission rule.** An infra PR, applied to the same copy (`test:copy:change`) and checked by server-side dry
   runs: a pod naming `busybox` refused; `ci-buildkit` or `ci-buildkit.json` outside `woodpecker` refused; both in
   `woodpecker` allowed; a pod naming none allowed - and the copy's checks see every pod start. In production the same
   dry runs. Done 2026-12-01 23:26 (infra #100): before it, on production, the five that must be refused were allowed;
   after it all eight cases as expected, and no real pod refused.
3. **The image.** A ci-tools PR (Design 3), built by Kaniko until ci-tools moves. ci-tools' CLAUDE.md gains the image
   under Rollback (copy a good `:<sha>` to `:latest`, then revert the `FROM` line) and the `FROM` line as its one
   pinned version.
4. **Proof on ten before any repo moves:** that PR's own smoke - the first build on ten under both profiles, in a user-
   namespaced step pod (`newuidmap`, the nested user namespace). A red pull request pages no one. If it fails on ten,
   nothing moves on and the operator decides.
5. **The same image as before.** For each deployed app's first BuildKit image: its config (entrypoint, cmd, user, env,
   workdir, exposed ports, labels) and its file listing (`crane export <image> - | tar tvf - | sort`: path, mode,
   owner) compared with its last Kaniko image's. Any difference is explained before it is promoted.
6. **One repo at a time, by risk:**
   1. images nothing deploys: sonar-scanner, keycloak-theme, then platform's apt-cache;
   2. hyperfoil: production runs its `:latest` every night, so its check is the next night's run, its pod's imageID the
      new digest;
   3. production apps with little traffic: game-scp, chess;
   4. chat, admin, monitor, site;
   5. masi last: each deploy cuts its long runs, so it moves when no run is due;
   6. ci-tools' CD, then ansible-lint's. A new ci-tools image runs a CI before anything else uses it; ansible-lint's
      `:latest` goes straight into ops' CI, so it moves when ops' CI can be watched. ops' ci-nonroot harness then
      loses its Kaniko exception.
7. **A check after each repo:** its CD green; the image pushed under the commit's tag; for a deployed app, Argo Synced
   and Healthy and the k6 smoke test passed; for a CI image, the next CI that uses it green. The first app's build log
   is read for the snapshotter BuildKit chose.
8. **The nine fork PRs closed** with a comment naming this plan. Renovate does not open a closed PR again.

## Lessons (2026-12-02)

- **Prove a repo's change before its merge, without deploying.** Each CD gained a manual event: the build (and its
  smoke, or the tests) on a branch, with sonar and every deploy step on a push to main only. A step may not depend on a
  step filtered out by its conditions (Woodpecker refuses the pipeline), so an image step that waited for sonar now
  follows the tests, and the deploy waits for both.
- **That reorder made a race in site:** its build step began with `npm ci` and ran beside sonar, which read
  `node_modules` - main went red (pipeline 366, paged), reverted, re-applied with the build on the tests'
  `node_modules`. The Java apps were safe: BuildKit takes only the paths their `COPY` lines name, and sonar writes
  `build/`. Parallelising steps means checking every writer of the shared workspace first.
- **Upstream's rootless image creates /home/user setgid,** and BuildKit's snapshots live under it, so every directory a
  build made inherited the bit (chess's `/app`). Cleared in the BuildKit image (ci-tools #13).
- **A cache write can fail where the image push succeeds** (Forgejo refused a blob both wrote at once): every cache
  export carries `ignore-error=true`.
- **Images that push `:latest` themselves** (sonar-scanner, hyperfoil, ansible-lint) now push `:<sha>`, smoke it, and
  promote with `ci-promote-latest` - which had to learn that a base image's revision label ("ubi9") is no commit
  (ci-tools #12).
- **Found, not caused:** hyperfoil's nightly CronJob pulls `:latest` with `IfNotPresent`, so ten runs whichever
  `:latest` it cached; a separate fix.

## The way back

For a repo: revert its step commit; Kaniko's image and each `<repo>/cache` stay until every repo has moved and run
stable. For an image that pushes `:latest` itself (sonar-scanner, hyperfoil, ansible-lint) and for `buildkit:latest`:
copy the previous good `:<sha>` to `:latest` with crane. The admission rule: delete its binding (revert the infra PR;
`kubectl delete` in an emergency). Once every repo has moved, every build depends on ten's kernel and the two profiles;
ten takes Debian's updates unattended, and a build that breaks after one is rolled back this way while it is fixed.

## Could-add later

- SBOM and provenance attestations, which BuildKit can attach to an image.
- A long-lived BuildKit service the steps connect to, instead of one BuildKit per build.

## Risks

- **A build step may mount and make namespaces**, inside its own user namespace (the kernel still limits which
  filesystems an unprivileged user namespace mounts). With mounts allowed, AppArmor's path rules on `/proc` and `/sys`
  can be sidestepped by a bind mount; what holds is the kernel - the step is uid 1000 in its own user namespace, nothing
  mapped to host root. Only pods in `woodpecker` may name the two profiles (the admission rule), and its pipelines are
  ours (only the operator and Renovate open PRs).
- **`--oci-worker-no-process-sandbox`:** a RUN step can see and signal its BuildKit, which lives for that build only.
  The seccomp profile leans on it too: with it, runc makes no session keyring, and `keyctl` (refused, EPERM) is never
  called; a step that sets `BUILDKITD_FLAGS` without the flag fails every RUN.
- **ID 65535 unmapped:** a Dockerfile that chowns to it fails the build.
- **The profiles are copies of containerd's.** A containerd upgrade that changes its AppArmor template or its default
  seccomp profile is not carried over; that upgrade's review compares them.
- **A profile not loaded or missing:** containerd refuses the step's container, and Woodpecker waits for the pod until
  the pipeline's timeout rather than failing at once.
- **The admission rule gates every pod:** a mistake in it refuses pods cluster-wide. Must-have 2's copy run is for
  that; the way back is its binding.
- **A different image.** BuildKit and Kaniko can differ in layer order, ownership, or how `USER` and `WORKDIR` apply;
  must-have 5 compares config and files.
- **The cache moves.** Each repo's first BuildKit build runs uncached. If Forgejo's registry refuses BuildKit's cache
  index, the cache ref gains `image-manifest=true,oci-mediatypes=true`.
- **Disk.** A step's root is itself overlay, so BuildKit may fall back to its `native` snapshotter, which copies each
  layer on ten's root disk; must-have 7 reads which it chose.
