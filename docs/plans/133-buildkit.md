# Plan 133: image builds move from Kaniko to BuildKit

Status: ON HOLD (the operator, 2026-12-01). Not to be carried out as written: its review found that both of
must-have 1's tries fail on ten. Containerd's AppArmor profile denies the mounts rootless BuildKit needs, and each
step pod's user namespace holds too few IDs for the image's subuid range; BuildKit as root needs CAP_SYS_ADMIN, which
baseline forbids. The road is the operator's: the maintained Kaniko fork Woodpecker itself moved to
(osscontainertools, cosign-signed, SLSA L3), or a remote BuildKit builder. The plan is rewritten for the chosen road,
with the review's other corrections. Until then Google's archived Kaniko keeps building.

## Why

Every image we deploy is built by Kaniko (`gcr.io/kaniko-project/executor:debug`) in a Woodpecker step. Google archived
Kaniko on 2025-06-03: no more fixes, security ones included. On 2026-12-01 Renovate proposed a community fork
(`ghcr.io/osscontainertools/kaniko`) in nine repos. That fork's maintainers are not named, and the step it would run
holds the registry token that pushes production's images. The operator decided on 2026-12-01 to move to BuildKit
instead: Docker's own builder, which the industry moved to (GitLab documents rootless BuildKit as its Kaniko
replacement).

## Facts (read 2026-12-01)

- **Where Kaniko runs.** 13 pipelines:
  - the CD of admin, chat, chess, masi, monitor, site, game-scp and keycloak-theme (deployed images);
  - the CD of ansible-lint, ci-tools, hyperfoil and sonar-scanner (CI and tool images);
  - ci-tools' CI (a build without a push);
  - platform's `apt-cache.yaml`.
- **The same flags everywhere:**
  - `--context`, `--dockerfile`, `--destination` (`git.pmon.dev/schnappy/<repo>:<7-char sha>`);
  - a registry layer cache (`--cache=true --cache-repo=git.pmon.dev/schnappy/<repo>/cache`);
  - Docker Hub through Nexus (`--registry-mirror=nexus.pmon.dev:8082`, plain HTTP);
  - `--skip-tls-verify-registry=git.pmon.dev`.

  A few repos add more: ci-tools writes a digest file and sets labels; sonar-scanner passes a build arg.
- **The registry login** is a Docker `config.json` written in the step from the `registry_user` and `registry_token`
  CI secrets. BuildKit reads the same file.
- **Where the step runs.** The `woodpecker` namespace enforces Pod Security **baseline** (audit and warn: restricted).
  Woodpecker runs every step pod in its own user namespace (`WOODPECKER_BACKEND_K8S_USER_NAMESPACES=true`). Kaniko runs
  as uid 0 there, which is root only inside the pod's user namespace.
- **Baseline forbids** a privileged container, extra capabilities such as SYS_ADMIN, and the `Unconfined` seccomp and
  AppArmor profiles.
- **BuildKit's own Kubernetes examples** run rootless BuildKit with seccomp and AppArmor `Unconfined`, and with
  `--oci-worker-no-process-sandbox` (RUN steps share BuildKit's process namespace). Tested 2026-12-01 on the
  workstation (ten's kernel, 6.12.118; Docker's default AppArmor profile has containerd's `deny mount` rule), BuildKit
  v0.35.1 rootless with that flag, one RUN step:
  - default seccomp: rootlesskit cannot make its user namespace (`fork/exec /proc/self/exe: operation not permitted`);
  - no seccomp filter, default AppArmor: rootlesskit cannot make `/` shared (`failed to share mount point: /:
    permission denied`), before any RUN step;
  - both `Unconfined`: it builds, and the RUN step's uid map takes IDs 100000-165535, past the 65536 a step pod's user
    namespace holds.

  The flag lifts neither block. Step pods on ten already run with no seccomp filter (kubelet `seccompDefault: false`;
  Woodpecker sets no profile), so the blocks there are AppArmor's `deny mount`, then the ID range.
- **A road that keeps baseline, tested the same day on the workstation:** rootless BuildKit with the flag and no
  seccomp filter built a RUN step on each of the eight bases our Dockerfiles use (eclipse-temurin jre and jdk,
  node:26-alpine, nginx:alpine, keycloak, debian:13-slim, node:22-bookworm-slim, hyperfoil) with two changes:
  - **an AppArmor profile of our own:** containerd v2.3.6's default (`contrib/apparmor/template.go`, as rendered on
    Debian 13), named `ci-buildkit`, with `deny mount,` replaced by `mount, remount, pivot_root,`. Baseline allows a
    `Localhost` profile, and Woodpecker v3.21 sets one on a step's pod:
    `backend_options.kubernetes.securityContext.apparmorProfile: {type: Localhost, localhostProfile: ci-buildkit}`.
    The cost: a build step may mount, within its own user namespace;
  - **a subuid range inside a step pod's 65536 IDs:** the image's `/etc/subuid` and `/etc/subgid` set to
    `user:1001:64535`. The RUN step's map then ends at 65535. IDs 64536-65535 (`nobody`, 65534) are left unmapped, so a
    Dockerfile that chowns to one fails; none of ours does. The kubelet's `userNamespaces.idsPerPod` would instead
    widen every user-namespaced pod on ten, needs `kubelet` entries in `/etc/subuid` and `/etc/subgid` (ten has none),
    and may recreate every container.

  Not proven on ten: the setuid `newuidmap` and the nested user namespace inside a user-namespaced step pod. What it
  adds: the profile loaded on ten by Ansible, a derived BuildKit image built in ci-tools, and the `backend_options` line
  in each repo's build step. The Kaniko fork is an image swap.
- **BuildKit v0.35.1** is the latest release (2026-11-19); its image is `moby/buildkit:v0.35.1-rootless`.

## Design

One step replaces another, repo by repo; nothing else in a pipeline changes. The new step runs
`buildctl-daemonless.sh build` from `moby/buildkit:<version>-rootless`, which starts BuildKit for the one build and
stops it after. Each Kaniko flag has a BuildKit equivalent:

| Kaniko | BuildKit |
|---|---|
| `--context=. --dockerfile=Dockerfile` | `--frontend dockerfile.v0 --local context=. --local dockerfile=.` |
| `--destination=<image>` | `--output type=image,name=<image>,push=true` |
| `--cache=true --cache-repo=<repo>/cache` | `--export-cache type=registry,ref=<repo>/cache:buildkit --import-cache type=registry,ref=<repo>/cache:buildkit` |
| `--registry-mirror=nexus.pmon.dev:8082` and `--insecure-registry` | `buildkitd.toml`: `[registry."docker.io"] mirrors = ["nexus.pmon.dev:8082"]` and `[registry."nexus.pmon.dev:8082"] http = true` |
| `--skip-tls-verify-registry=git.pmon.dev` | `[registry."git.pmon.dev"] insecure = true` |
| `--build-arg K=V`, `--label k=v` | `--opt build-arg:K=V`, `--opt label:k=v` |
| `--digest-file` | `--metadata-file` (its `containerimage.digest`) |
| `--no-push` | `--output type=image,push=false` |

The image is pinned by its exact tag. CI images take a plain tag, and Renovate tracks it.

## Must-haves

1. **A build that works under baseline, proven first.** On a branch of ci-tools, its CI's build check, which pushes
   nothing, runs BuildKit instead of Kaniko. It tries in this order and stops at the first that builds:
   1. rootless, `--oci-worker-no-process-sandbox`, the default seccomp and AppArmor profiles;
   2. the same as uid 0 inside the pod's user namespace, as Kaniko runs now.

   If neither builds, nothing moves on: the operator decides between an exception and another road (Decisions).
2. **The same image as before.** For the first repo moved, the new image's config is compared with the last Kaniko
   image's: entrypoint, cmd, user, env, workdir, exposed ports and labels. Any difference is explained before the next
   repo moves.
3. **One repo at a time, by risk:**
   1. ci-tools' CI check (step 1);
   2. images nothing deploys to production: sonar-scanner and hyperfoil, then platform's apt-cache;
   3. production apps with little traffic: game-scp, chess;
   4. chat, admin, monitor, site;
   5. keycloak-theme, which production's login uses. It moves on a day with time to watch it;
   6. masi last: each deploy cuts its long runs, so it moves when no run is due;
   7. ci-tools' and ansible-lint's CD. Every CI pulls these images (ops' suite runs in ansible-lint's), so each new
      image runs a CI before anything else uses it.
4. **A check after each repo:** its CD green; the image pushed under the commit's tag; for a deployed app, Argo Synced
   and Healthy and the k6 smoke test passed; for a CI image, the next CI that uses it green.
5. **The nine fork PRs closed** with a comment naming this plan. Renovate remembers a closed PR and does not open the
   same replacement again.

## Could-add later

- A shared step, for example in ci-tools' image, instead of the same step written into each repo.
- SBOM and provenance attestations, which BuildKit can attach to an image.
- A long-lived BuildKit service the steps connect to, instead of one BuildKit per build.

## Risks

- **No configuration works under baseline.** Then BuildKit needs an exception: seccomp and AppArmor `Unconfined` for
  the build steps. That is a security decision, not a detail. See Decisions.
- **`--oci-worker-no-process-sandbox`.** A Dockerfile's RUN steps can see and signal BuildKit's processes. Each
  build's BuildKit lives for that build only, inside the step's own pod and user namespace, and the Dockerfiles are
  ours.
- **A different image.** BuildKit and Kaniko can differ in layer order, file ownership or how they apply `USER` and
  `WORKDIR`. Must-have 2 compares the configs, and the first deployed app's smoke test exercises the result.
- **The cache moves.** The registry cache starts empty, so each repo's first BuildKit build runs uncached and slower.
  The old Kaniko cache in `<repo>/cache` stays until it is deleted by hand.

## Decisions for the operator

1. If step 1 finds no configuration that works under baseline, which road:
   - an `Unconfined` exception for build steps only;
   - a long-lived BuildKit service in a namespace of its own, the exception confined there;
   - stay on Google's archived Kaniko until something better exists.
2. The order in must-have 3.
