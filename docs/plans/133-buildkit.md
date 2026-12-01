# Plan 133: image builds move from Kaniko to BuildKit

Status: rewritten 2026-12-01 for the road the operator chose the same day - rootless BuildKit kept under baseline by an
AppArmor profile of our own and a BuildKit image whose subuid ranges fit a step pod - then reviewed (architecture pass,
same day) and corrected. The first version was held: both of its tries fail on ten (Facts). Until each repo moves,
Google's archived Kaniko keeps building it.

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
- **Tested on the workstation** (ten's kernel 6.12.118 and AppArmor 4.1), BuildKit v0.35.1 rootless with
  `--oci-worker-no-process-sandbox` (RUN steps share BuildKit's process namespace), no seccomp filter:
  - under the default AppArmor profile: rootlesskit fails before any RUN step (`failed to share mount point: /:
    permission denied`); the flag does not help;
  - with AppArmor off: it builds, but the RUN step's uid map takes IDs 100000-165535, past a step pod's 65536;
  - under the `ci-buildkit` profile (Design 1) with one subuid range `1001:64535`: a RUN step on each of eight bases
    (eclipse-temurin jre and jdk, node:26-alpine, nginx:alpine, keycloak, debian:13-slim, node:22-bookworm-slim,
    hyperfoil) builds, under `ci-buildkit (enforce)`;
  - but `apt-get` fails under that one range: its `_apt` user's group is `nogroup`, 65534, left unmapped (`setegid
    65534 failed`). With a second range, `1:999`, the map covers every ID to 65534 (rootlesskit takes both), apt
    installs, and ci-tools' and ansible-lint's own Dockerfiles build (crane's stage among them), as does
    nginx-unprivileged.

  Not proven on ten: the setuid `newuidmap` and the nested user namespace inside a user-namespaced step pod.
- **Woodpecker v3.21** sets a step's AppArmor profile on its pod:
  `backend_options.kubernetes.securityContext.apparmorProfile: {type: Localhost, localhostProfile: <name>}`; no
  server setting gates it.
- **BuildKit v0.35.1** is the latest release (2026-11-19). Rootless buildkitd reads its config only from
  `~/.config/buildkit/buildkitd.toml`; anywhere else the file is silently ignored.

## Design

Three pieces, then one step replaces another, repo by repo.

1. **The profile.** `deploy/ansible/playbooks/files/apparmor-ci-buildkit`: containerd v2.3.6's default profile
   (`contrib/apparmor/template.go`, as rendered on Debian 13, its `abi <abi/3.0>` line kept) named `ci-buildkit`, with
   `deny mount,` replaced by `mount, remount, pivot_root,`. Two tasks in `tasks/node-config.yml` (run on the live node
   by `task deploy:node-config`): copy it to `/etc/apparmor.d/ci-buildkit`, and load it (`apparmor_parser -r`) when the
   file changed or `ci-buildkit (enforce)` is missing from `/sys/kernel/security/apparmor/profiles`. At boot AppArmor
   loads it from `/etc/apparmor.d`. Nothing uses it until a step names it.
2. **The image.** ci-tools gains `buildkit/Dockerfile`, COPY lines only, so upstream's numeric `USER 1000:1000` stays:
   `FROM moby/buildkit:v0.35.1-rootless`; `/etc/subuid` and `/etc/subgid` with the two ranges `user:1001:64535` and
   `user:1:999`; `/home/user/.config/buildkit/buildkitd.toml` with Docker Hub mirrored through Nexus over HTTP;
   `ENV BUILDKITD_FLAGS=--oci-worker-no-process-sandbox`. ci-tools' CI builds it without a push. Its CD pushes
   `git.pmon.dev/schnappy/buildkit:<sha>` (with the `org.opencontainers.image.revision` label `ci-promote-latest`
   wants); checks it by running a real build with it (step 3's, once step 3 has passed; Kaniko's check until then);
   and moves `:latest`, as it does for ci-tools' own image. Renovate tracks the `FROM` line: the one place that holds
   the BuildKit version.
3. **The step.** Image `git.pmon.dev/schnappy/buildkit:latest`, with
   `backend_options.kubernetes.securityContext: {runAsNonRoot: true, runAsUser: 1000, runAsGroup: 1000,
   apparmorProfile: {type: Localhost, localhostProfile: ci-buildkit}}`. It writes the registry login to
   `$HOME/.docker/config.json`, then runs `buildctl-daemonless.sh build`, which starts BuildKit for the one build and
   stops it after:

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

1. **The profile on ten.** An ops PR with the file and the two tasks. A copy run, as it changes the node: a change
   under `deploy/ansible` rebuilds the copy and cold-boots it, so its check is `ci-buildkit (enforce)` after the cold
   boot - the profile loaded from `/etc/apparmor.d`, which ten shows only after its next reboot. (The copy has no
   Woodpecker; it proves the tasks and the load, not a build.) Then on ten: `task deploy:node-config -- --check
   --diff`, then the run. Check: `ci-buildkit (enforce)` among ten's loaded profiles, no pod restarted.
2. **The image.** A ci-tools PR; merged, its CD pushes `buildkit:<sha>` and `:latest`, built by Kaniko until ci-tools
   moves. ci-tools' CLAUDE.md gains the image under Rollback (copy a good `:<sha>` to `:latest`) and the `FROM` line as
   its one pinned version.
3. **Proof on ten before any repo moves.** On a ci-tools branch, its CI's build check (it pushes nothing) runs the new
   step for ci-tools' own image. If it fails on ten, nothing moves on and the operator decides.
4. **The same image as before.** For each deployed app's first BuildKit image: its config (entrypoint, cmd, user, env,
   workdir, exposed ports, labels) and its file listing (`crane export <image> - | tar tvf - | sort`: path, mode,
   owner) compared with its last Kaniko image's. Any difference is explained before it is promoted.
5. **One repo at a time, by risk:**
   1. images nothing deploys: sonar-scanner, keycloak-theme, then platform's apt-cache;
   2. hyperfoil: production runs its `:latest` every night, so its check is the next night's run, its pod's imageID the
      new digest;
   3. production apps with little traffic: game-scp, chess;
   4. chat, admin, monitor, site;
   5. masi last: each deploy cuts its long runs, so it moves when no run is due;
   6. ci-tools' CD, then ansible-lint's. A new ci-tools image runs a CI before anything else uses it; ansible-lint's
      `:latest` goes straight into ops' CI, so it moves when ops' CI can be watched. ops' ci-nonroot harness then
      loses its Kaniko exception.
6. **A check after each repo:** its CD green; the image pushed under the commit's tag; for a deployed app, Argo Synced
   and Healthy and the k6 smoke test passed; for a CI image, the next CI that uses it green. The first app's build log
   is read for the snapshotter BuildKit chose.
7. **The nine fork PRs closed** with a comment naming this plan. Renovate does not open a closed PR again.

## The way back

For a repo: revert its step commit; Kaniko's image and each `<repo>/cache` stay until every repo has moved and run
stable. For an image that pushes `:latest` itself (sonar-scanner, hyperfoil, ansible-lint) and for `buildkit:latest`:
copy the previous good `:<sha>` to `:latest` with crane. Once every repo has moved, every build depends on ten's kernel,
its AppArmor and the kubelet's `seccompDefault: false`; ten takes Debian's updates unattended, and a build that breaks
after one is rolled back this way while it is fixed.

## Could-add later

- SBOM and provenance attestations, which BuildKit can attach to an image.
- A long-lived BuildKit service the steps connect to, instead of one BuildKit per build.

## Risks

- **A build step may mount**, inside its own user namespace (the kernel still limits which filesystems an unprivileged
  user namespace mounts). Only steps that name `ci-buildkit` get it; the Dockerfiles are ours.
- **`--oci-worker-no-process-sandbox`:** a RUN step can see and signal its BuildKit, which lives for that build only.
- **ID 65535 unmapped:** a Dockerfile that chowns to it fails the build.
- **The profile is a copy of containerd's.** A containerd upgrade that changes its template is not carried over; that
  upgrade's review compares the two.
- **A different image.** BuildKit and Kaniko can differ in layer order, ownership, or how `USER` and `WORKDIR` apply;
  must-have 4 compares config and files.
- **The cache moves.** Each repo's first BuildKit build runs uncached. If Forgejo's registry refuses BuildKit's cache
  index, the cache ref gains `image-manifest=true,oci-mediatypes=true`.
- **Disk.** A step's root is itself overlay, so BuildKit may fall back to its `native` snapshotter, which copies each
  layer on ten's root disk; must-have 6 reads which it chose.
