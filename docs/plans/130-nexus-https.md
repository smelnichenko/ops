# Nexus over HTTPS: every CI build through Caddy, the plain ports closed to pipelines

Status: done 2026-12-11 (decided 2026-11-21: HTTPS preferred, the traffic being small; the Docker mirror on its own
name). Every live repository's builds fetch from Nexus over HTTPS, and their pods reach the Pis on 443 and 3000 alone
(infra #114, live 18:47). The week after, to 2026-12-18: 551 builds, none of the 89 failed steps names a fault reaching Nexus. Closed
2026-12-23.

## Why

Every pipeline reaches the Pis' Nexus over plain HTTP: Maven, npm and PyPI at `http://192.168.11.5:8081` (Vault's
`nexus_url`, `nexus_npm_registry`), the Gradle wrapper at `http://nexus.pmon.dev:8081`, and Kaniko's Docker mirror at
`nexus.pmon.dev:8082` with `--insecure-registry`. Nothing verifies what comes back: a host on the LAN answering for
192.168.11.5 hands every build its dependencies and base images. Caddy on both Pis already terminates TLS for Nexus with
the `*.pmon.dev` wildcard; the builds just never used it.

## Production now (read live, 2026-11-21)

- `nexus.pmon.dev` and `nexus-docker.pmon.dev` resolve to the VIP 192.168.11.5 from the router, ten, pi1 and pi2 (the
  second since the operator's router record, 2026-11-21; it resolved to ten's gateway before, though Caddy has had its
  site since the dual-Pi move). The VIP is on pi2; Nexus runs only on the VIP holder.
- `https://nexus.pmon.dev/repository/maven-public/`: 200. `https://nexus-docker.pmon.dev/v2/`: 401 with
  `Bearer realm="https://nexus-docker.pmon.dev/v2/token"`; an anonymous token, then `library/alpine:3.20`'s manifest: 200.
- Load: a cold masi dependency resolve (991 requests, 572 MB) took 35 s over HTTPS and 32 s over HTTP. Caddy spent
  about 2 CPU-seconds on pi2, and Nexus 5 CPU-seconds either way. Cached CI builds ask far less.
- The `woodpecker-pipeline` NetworkPolicy (infra `cluster-config/woodpecker-networkpolicies.yaml`) already lets pipeline
  pods reach 192.168.11.5:443 (their clone from git.pmon.dev), so no policy change is needed to move.

Inventory, read again 2026-12-11 on every repo's main: image builds moved from Kaniko to BuildKit on 2026-12-02, so the
Docker mirror is one file now, no longer a flag in twelve pipelines.

| live repo | what still says plain HTTP |
|---|---|
| ci-tools | `buildkit/buildkitd.toml`: the Docker Hub mirror of every image build |
| ops | the Vault seed (`nexus_url`, `nexus_npm_registry`), setup-woodpecker's legacy secret, CLAUDE.md |
| admin, chat, chess, masi, monitor, radio-scheduler, leetcode, radar | the Gradle wrapper's `distributionUrl`; `allowInsecureProtocol` |
| masi | the face models' URL, in `Dockerfile` and `build.gradle` |
| target-scorer | `PIP_TRUSTED_HOST` in its pipelines; the index address in `docker/ten.Dockerfile` |
| site | nothing of its own (`nexus_npm_registry` from Vault) |

## Steps

Ordered so that nothing goes red midway: the URLs move before anything that only works with them. One push per repo
per round (the CI queue); the app repos through one PR at a time, the GitOps repos to main.

1. **Pilot - done 2026-12-11.** Every client in CI's own image, its cache empty, against `https://nexus.pmon.dev`: npm
   on Node 22 and 26, pip on Python 3.13 without its trusted host, the Gradle wrapper and 236 jars on Temurin 25. Then
   chess PR 32 (closed, not merged): a pipeline pod on ten fetched the 135 MB Gradle distribution over HTTPS.
2. **The Vault values** (ops). `seed-vault-secrets.yml` sets `nexus_url: https://nexus.pmon.dev` and
   `nexus_npm_registry: https://nexus.pmon.dev/repository/npm-public/`, as does setup-woodpecker.yml's legacy copy. Seeded
   with `task deploy:seed-secrets -- --tags ci-addresses`, which writes the addresses and keeps every token as Vault
   holds it; External Secrets refreshes `woodpecker-ci-secrets` within the hour, or at once when forced. Every Gradle home in the CI cache resolves its dependencies once
   more (a repository's address is part of their key): one slower build per home. `allowInsecureProtocol` is harmless
   over HTTPS, so nothing breaks before step 3. Way back, in minutes and with no code change: setup-ci-bot.yml's
   ROLLBACK - `vault kv rollback -version=<before> secret/schnappy/woodpecker-ci`, then force External Secrets.
3. **Per repo, one change each.**
   - ci-tools: the mirror `nexus-docker.pmon.dev`, without `http = true`. Its own CI builds a real image through it
     before `:latest` moves.
   - The Gradle wrapper: `distributionUrl=https\://nexus.pmon.dev/repository/gradle-distributions/...` (8 repos). The
     pinned `distributionSha256Sum` stays: it is the same file. `allowInsecureProtocol` goes with it.
   - target-scorer first: its pipelines derive `PIP_TRUSTED_HOST` from the address, so until that goes pip fetches over
     HTTPS without checking the certificate. With it, its image's index address.
   - masi's face-model URLs.
   - Each repo's proof is its own CI and CD.
4. **Renovate**. The wrapper's checksum task (ops `renovate/apps.json`, monitor-9a's) must keep the `https\://` URL a
   bump writes; checked on the first wrapper bump after step 3, or by a dry run before it.
5. **Close the plain ports to pipelines** (infra, and setup-woodpecker.yml's own copy of the policy). Once no repo whose
   pipelines use Nexus names 8081/8082, drop both from `woodpecker-pipeline`'s egress to the VIP. An old branch still
   naming them fails its build until main is merged into it: nothing to wait for. NetworkPolicy changes are not on the
   closed list: a copy run first. The ports stay open on the LAN for the
   workstation and radar's optional mirror; that is not this plan.
6. **Docs.** ops CLAUDE.md's Nexus section and the vagrant inventory's `pi_served_names` comment (true for
   `nexus-docker` only since 2026-11-21).

## Not in scope

- Nexus's own HTTP listeners on the Pis: the workstation and radar still reach 8081 directly.
- Image digest pins: already decided separately (Renovate `pinDigests` for the app Dockerfiles, live 2026-11-21).

## Done when

Every live repo's pipelines fetch from Nexus over HTTPS only; `git grep` for `:8081`, `:8082`, `insecure-registry`,
`allowInsecureProtocol` and `PIP_TRUSTED_HOST` finds nothing in any live repo; the pipeline NetworkPolicy has no
8081/8082; a week of green builds after.
