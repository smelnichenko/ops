# Monitor Application

Web page monitoring application that extracts numeric values using regex patterns and tracks them over time. Multi-user with Keycloak SSO authentication.

## CI/CD

Woodpecker CI (`.woodpecker/`), running on the Kubernetes backend in the `woodpecker` namespace. Each pipeline step runs as a real k8s pod — logs captured automatically by Fluent-bit's pod log tail.

**CI** (`ci.yaml`): Push to non-main branches or PRs → parallel test jobs (path-filtered by changed files)
**CD** (`cd.yaml`): Push to main → parallel test jobs → image builds (rootless BuildKit) → commit image tag to infra repo → Argo CD deploys

Change detection: CI uses Woodpecker's `when.path` webhook filtering. CD uses git-diff against `CI_PREV_COMMIT_SHA` (previous pipeline commit).

Jobs run independently in parallel (only for changed components):
- **backend**: `./gradlew test` + SonarQube analysis (quality gate blocks CI, informational on CD)
- **frontend**: `tsc --noEmit` + `vitest run --coverage` + SonarQube analysis (quality gate blocks CI, informational on CD)
- **infra**: `helm lint` + SonarQube analysis on Dockerfiles/Helm/Ansible YAML
- **update-infra** (CD only): runs after image builds pass, commits image tags to `schnappy/infra` repo on Forgejo

Image builds use rootless BuildKit (no Docker daemon). Deployment via Argo CD GitOps — Woodpecker commits image tags to infra repo, Argo CD detects changes and reconciles Applications. All secrets (app, Forgejo, Woodpecker) managed via Vault + ESO.

### Argo CD (GitOps)

Argo CD manages cluster state from the `schnappy/infra` Git repository on Forgejo. App-of-apps pattern with root Application managing child Applications in `argocd` namespace. UI at `cd.pmon.dev` with Keycloak SSO.

**Infra repo structure:** `clusters/production/` with `argocd/` (Application manifests), `cluster-config/` (raw manifests like ClusterIssuers, NetworkPolicies), and per-component `values.yaml` files.

**Deploy flow:** Push code → Woodpecker builds image → Woodpecker commits new tag to `values.yaml` in infra repo → Argo CD detects change → syncs Application → k8s rolling update.

**Key commands:**
```bash
# Check Argo CD status
ssh ten 'sudo kubectl get applications -n argocd'

# Check sync status
ssh ten 'sudo kubectl get applications -n argocd -o wide'

# Force refresh
ssh ten 'sudo kubectl annotate application schnappy -n argocd argocd.argoproj.io/refresh=hard --overwrite'

# Check Application details
ssh ten 'sudo kubectl describe application schnappy -n argocd'
```

**Installation:** `task deploy:argocd` (Ansible playbook `setup-argocd.yml`)
**Forgejo credentials:** Argo CD reads Forgejo as the NON-admin `argocd-reader` - `task deploy:argocd-reader` (`setup-argocd-reader.yml`) derives what Argo CD reads from infra's Applications/ApplicationSets (`scripts/argocd-repos.py`: code read on what they clone, code and pull requests read on what the PR generator lists - Forgejo's pulls API wants both), mints its read:repository token into Vault `argocd/forgejo-readonly` (token, username); infra's ExternalSecrets put it into `forgejo-readonly-token` and the repo-creds `forgejo-repo-creds` (creationPolicy Merge - setup-argocd makes the Secret and, where it has none, writes the reader's credentials from Vault). A new repository Argo CD reads goes into `deploy/ansible/vars/argocd-reader-repos.yml` (a run refuses while infra's main derives otherwise). On a rebuild, setup-argocd gives the repo-creds the reader's credentials from Vault (Argo CD installs ESO itself). ROLLOUT, in order: (1) infra's commit (the `forgejo-repo-creds` ExternalSecret, the stale-PR sweeper reading `pulls/<n>`) pushed and argocd-extras synced; (2) `task deploy:argocd-reader`; (3) both ExternalSecrets force-synced (`kubectl annotate externalsecret forgejo-readonly-token forgejo-repo-creds-es -n argocd force-sync=$(date +%s) --overwrite`); (4) check-argocd-repos ALL-OK and one real infra commit synced; (5) `task deploy:argocd-reader:retire-admin-tokens`. ROLLBACK (only before retire - it deletes the admin's tokens and takes kubectl's last-applied annotation off `forgejo-repo-creds`, the one copy of the admin's username and token left once the ExternalSecret merged the reader's in): revert infra's `forgejo-repo-creds.yaml` and wait until argocd-extras shows the revert synced (before that, selfHeal makes the ExternalSecret again); `kubectl delete externalsecret forgejo-repo-creds-es -n argocd` (Retain keeps the keys); the old username/password back from that annotation, stdin end to end, never echoed: `kubectl -n argocd get secret forgejo-repo-creds -o jsonpath='{.metadata.annotations.kubectl\.kubernetes\.io/last-applied-configuration}' | python3 -c 'import json, sys; d = json.load(sys.stdin)["stringData"]; print(json.dumps({"stringData": {k: d[k] for k in ("username", "password")}}))' | kubectl -n argocd patch secret forgejo-repo-creds --type merge --patch-file /dev/stdin`; for the PR generator `vault kv rollback -version=<read> secret/argocd/forgejo-readonly` on the VIP Pi (VAULT_TOKEN from the root-token file) and force-sync forgejo-readonly-token. `task deploy:argocd-reader:retire-admin-tokens` deletes the admin's tokens Argo CD held - only after check-argocd-repos is ALL-OK and one real infra commit synced; it refuses while any argocd repository/repo-creds Secret for the Forgejo host has another username than the reader, or ten (kagent's `kagent-skills-git` too - kagent off holds none) still holds a token it would delete
**UI:** `https://cd.pmon.dev/` (Keycloak SSO, Admins = admin role, Users = readonly)

### Checking CI/CD Status

**Woodpecker UI:** `https://ci.pmon.dev/` (OAuth via Forgejo)

**Woodpecker pipeline pods:**
```bash
# List running pipeline pods
ssh ten 'sudo kubectl get pods -n woodpecker -l pipeline'

# Check server/agent status
ssh ten 'sudo kubectl get pods -n woodpecker'

# Server logs
ssh ten 'sudo kubectl logs woodpecker-server-0 -n woodpecker --tail=50'
```

**Woodpecker API and repo management** (the upstream server image is `FROM scratch`: no
`woodpecker-cli`, not even `ls`, inside the pod; no `woodpecker-api-token` secret exists — no tracked
manifest ever created one):
```bash
# Personal access token: ci.pmon.dev → user menu → "CLI & API" (route /user/cli-and-api)
export WOODPECKER_TOKEN=...
curl -sS -H "Authorization: Bearer $WOODPECKER_TOKEN" https://ci.pmon.dev/api/repos | jq '.[] | {id, full_name, active}'
curl -sS -H "Authorization: Bearer $WOODPECKER_TOKEN" https://ci.pmon.dev/api/repos/17/pipelines | jq '.[0]'   # 17 = schnappy/masi
curl -sS -H "Authorization: Bearer $WOODPECKER_TOKEN" -X POST https://ci.pmon.dev/api/repos/17/pipelines/2   # restart pipeline 2

# Activate a new repo / add crons: ci.pmon.dev UI → Add repository (after Forgejo repo creation), Settings → Crons
# Commit status is mirrored to Forgejo (private repos need credentials) - sm's own, from git's credential helper (the
# admin's FORGEJO_READONLY_TOKEN is retired), to curl on its stdin config, never its command line:
printf 'protocol=https\nhost=git.pmon.dev\n\n' | git credential fill \
  | awk -F= '/^username=/{u=$2} /^password=/{p=$2} END{printf "user = \"%s:%s\"\n", u, p}' \
  | curl -sS -K - https://git.pmon.dev/api/v1/repos/schnappy/<repo>/commits/<sha>/status
```

**Pipeline step logs** (Woodpecker steps run as `wp-<id>` pods, service containers as
`wp-svc-<id>-<name>`, in the `woodpecker` namespace; Fluent-bit ships them to ClickHouse — the old
Elasticsearch `podlogs-*` path is dead):
```bash
# step pods of the last 15 minutes, then the tail of one step
kubectl -n schnappy-infra exec schnappy-clickhouse-0 -c clickhouse -- clickhouse-client -q \
  "SELECT pod, min(timestamp), count() FROM logs.podlogs WHERE namespace='woodpecker' AND pod LIKE 'wp-%' AND timestamp > now() - INTERVAL 15 MINUTE GROUP BY pod ORDER BY 2 FORMAT PrettyCompactNoEscapes"
kubectl -n schnappy-infra exec schnappy-clickhouse-0 -c clickhouse -- clickhouse-client -q \
  "SELECT message FROM logs.podlogs WHERE namespace='woodpecker' AND pod='wp-<id>' ORDER BY timestamp FORMAT TSVRaw" | tail -40
# A red pipeline whose ONLY step is the clone with "could not read Username" is the queued-pipeline
# credential loss — restart it, it is not the diff.
```

**SonarQube API** — use the maintained helper (token from `ops/.env`, queries
`https://sonar.pmon.dev` directly; the old kubectl-exec recipes targeted the
retired `schnappy` namespace):
```bash
# Quality gate + unresolved issues (project key optional; defaults from cwd)
bash ~/.claude/skills/full-review/sonar.sh schnappy-monitor

# Analysis/CE history: SonarQube UI at https://sonar.pmon.dev (admin login)
```

## Quick Start

```bash
# Local development
task dev              # Start all infra + backend + frontend
task dev:infra        # Start only infra (for IDE debugging)
task dev:monitoring   # Include Prometheus & Grafana
task dev:stop         # Stop

# Tests
task test             # Backend + E2E
task test:backend     # Gradle tests
task test:e2e         # Playwright E2E
task test:hyperfoil:load    # Hyperfoil load test in prod (~5min)
task test:hyperfoil:stress  # Hyperfoil stress test in prod (~6min)
task test:dual-pi-clean  # Vagrant: full dual-Pi HA from fresh destroy
task test:dual-pi        # Vagrant: dual-Pi HA without destroy (fast iteration)
task test:vault-unseal   # Vagrant: Vault auto-unseal after cold start
task test:logs        # Vagrant: ClickHouse + Fluent-bit log pipeline
task test:grafana     # Vagrant: Grafana + Prometheus integration
task test:kafka-scylla        # Vagrant: Kafka + ScyllaDB integration
task test:dr          # Vagrant: disaster recovery
task test:keycloak    # Vagrant: Keycloak SSO integration
task test:nexus       # Vagrant: Nexus repository manager
task test:argocd      # Vagrant: Argo CD GitOps integration

# Deploy to target
task deploy:argocd       # Install/update Argo CD (GitOps controller)
task deploy:nexus        # Deploy Nexus repository manager on Pi
task deploy:pi-services  # Forgejo, Keycloak, versitygw, HAProxy on Pis
task deploy:woodpecker   # Deploy Woodpecker CI
task deploy:velero       # The offsite git mirror on ten (Velero itself is Argo CD's: skipped)
task deploy:full         # Fresh kubeadm + pi-services + argocd + app
task deploy:status    # Check pods

# Backups (velero CLI installed on ten)
velero backup get                              # List backups
velero backup create my-backup                 # Manual full backup
velero backup create --from-schedule velero-schnappy-daily my-snap  # From schedule template
velero restore create --from-backup <name>     # Restore
velero schedule get                            # List schedules

# External Secrets' login to the Pi Vault (cert-manager, ESO, Istio: setup-kubeadm.yml; the rest: Argo CD)
task deploy:vault-eso        # ./bootstrap.sh vault-eso
```

## Architecture

```
Frontend (React) → HAProxy (TCP 443) → Istio Gateway (TLS + routing)
                                        ├─ Admin service (monitor_admin DB) ← auth, users, groups, permissions
                                        ├─ Core app (monitor DB)            ← monitors, RSS, inbox, webhooks, game
                                        ├─ Chat service (monitor_chat DB)   ← channels, messages
                                        ├─ Chess service (monitor_chess DB)  ← chess games
                                        └─ Masi service (masi DB, /api/masi) ← IT job registry, CV tuning (+ masi-browser pod)
                           ↓
                     PostgreSQL (shared instance, separate databases)
                           ↓
                     VictoriaMetrics → Grafana

Admin → Kafka (user.events) → Core app UserEventConsumer → syncs users table
                             → Chat service UserEventConsumer → syncs chat_users table

Logging (namespace: schnappy-infra)
  ├─ ClickHouse (StatefulSet)     ← log storage + search (logs.podlogs)
  └─ Fluent-bit (DaemonSet)       ← ships pod logs to ClickHouse; viewed in Grafana

Chat (namespace: schnappy)
  ├─ Kafka (StatefulSet, KRaft)    ← message bus for chat + user events
  ├─ ScyllaDB (StatefulSet)        ← message persistence (day-bucketed)
  └─ WebSocket (STOMP/SockJS)      ← real-time delivery

Forgejo (the Pis, pi1/pi2 + VIP)   ← git hosting (source code + webhooks, container registry)

Woodpecker CI (namespace: woodpecker) ← CI/CD pipeline execution
  ├─ Server (StatefulSet)          ← orchestrates pipelines, UI at ci.pmon.dev
  ├─ Agent (StatefulSet, 2 replicas) ← creates pipeline pods via k8s API
  └─ Pipeline pods (transient)     ← build/test/update-infra steps, logs in ClickHouse logs.podlogs

Argo CD (namespace: argocd)        ← GitOps controller
  ├─ argocd-server                 ← UI at cd.pmon.dev, API, Keycloak SSO
  ├─ argocd-repo-server            ← Git clone + Helm template rendering
  ├─ argocd-application-controller ← reconciles Applications → deploys apps
  └─ argocd-redis                  ← caching layer

Nexus Repository Manager (Pi, systemd) ← caching proxy for artifacts + Docker
  ├─ https://nexus.pmon.dev (Caddy → :8081) → Maven Central, npmjs, PyPI (proxy), the web UI
  └─ https://nexus-docker.pmon.dev (Caddy → :8082) → Docker Hub, Elastic, Quay (Docker group)
apt-cacher-ng (namespace: schnappy)     ← caching proxy for apt in Docker builds
  └─ :3142 → Debian/Ubuntu mirrors (sonar-scanner's image build, by its http_proxy build-arg)

Pi backup store (192.168.11.5:9000)  ← versitygw S3 gateway on pi1+pi2 over Gluster (VIP)
Velero (namespace: velero)       ← k8s backup orchestrator → Pi backup store
  ├─ schnappy-daily (2 AM)        ← schnappy namespace, 7-day retention
  └─ full-weekly (Sun 3 AM)      ← all namespaces, 30-day retention
```

**Stack** (majors as running 2026-12-06): Java 25, Spring Boot 4.2, Istio sidecar mesh 1.32, React 19, TypeScript 6, Vite 8, PostgreSQL 18 (CNPG), Kafka 4.3 (KRaft, Strimzi), ScyllaDB 2026.2, Recharts, Bucket4j, Rome (RSS), Anthropic SDK, ClickHouse 26.8, Fluent-bit 5.2, kubeadm 1.36, Cilium CNI 1.20 (kube-proxy replacement), Helm, Ansible, Forgejo, Woodpecker CI, Velero 1.18, SpringDoc OpenAPI

## Authentication & Authorization

- **Keycloak SSO:** All authentication via Keycloak at `auth.pmon.dev`, realm `schnappy`
- **JWT validation:** Each service validates Keycloak JWTs locally via `GatewayAuthFilter` (extracts claims from JWT payload)
- Frontend uses Keycloak access tokens directly (`Authorization: Bearer` header, PKCE)
- No cookies, no CSRF — Bearer tokens work for web, mobile, and CLI
- Each service provisions users on first authenticated request via `UserProvisioner` interface in `GatewayAuthFilter` (5min per-UUID cache). Admin service calls `UserSyncService.ensureUser()` directly; other services call admin's `POST /auth/ensure-user` if UUID not in local user table
- Istio gateway routes requests to backend services via HTTPRoutes; each service's `GatewayAuthFilter` extracts `sub` (UUID) and permissions from JWT payload directly
- Registration and password reset handled by Keycloak (self-registration enabled)
- Permissions mapped as Keycloak realm roles: `PLAY`, `CHAT`, `EMAIL`, `METRICS`, `MANAGE_USERS`
- No shared library — each service has its own `security/` package with `GatewayAuthFilter`, `GatewayUser`, `Permission`, `RequirePermission`, `PermissionInterceptor`, `UserProvisioner`
- User ID resolved from UUID via local user table (Envoy passes UUID from Keycloak `sub` claim as `X-User-UUID` header)

### Keycloak

- **Realm:** `schnappy` at `https://auth.pmon.dev`
- **Clients:** `app` (public, PKCE), `forgejo` (confidential), `grafana` (confidential), `k6-smoke` (confidential, service account)
- **Realm roles:** PLAY, CHAT, EMAIL, METRICS, MANAGE_USERS + composites (Users, Admins)
- **Default role:** Users (METRICS + PLAY)
- **Token lifetimes:** access=5min, refresh=30min, SSO session=10h
- **Custom theme:** `schnappy/keycloak-theme` Docker image (PF5, dark gradient)
- **Declarative config:** Realm JSON in ConfigMap, init container templates secrets, `--import-realm` on first deploy
- **Admin console:** `auth.pmon.dev/admin/` (permanent admin user)

### Istio Sidecar Mesh

Istio classic sidecar mode v1.25 provides per-pod mTLS and L7 routing. Only `schnappy` namespace is enrolled in the mesh (`istio.io/rev=default` label).

- **Components:** istiod (control plane), istio-cni (iptables redirection), per-pod sidecar proxies (classic mode, `ENABLE_NATIVE_SIDECARS=false`)
- **CNI:** Cilium with `socketLB.hostNamespaceOnly=true` for Istio compatibility (prevents eBPF DNAT in pod namespaces)
- **Gateway:** Istio Gateway API in schnappy namespace with `externalIPs: [192.168.11.2]`
- **Routing:** HTTPRoutes (Gateway API) for pmon.dev, ci, cd, grafana, logs, reports, sonar (auth + git on Pi Caddy)
- **TLS:** Wildcard cert `*.pmon.dev` via cert-manager DNS-01 (Porkbun webhook), terminated at Istio gateway
- **mTLS:** STRICT PeerAuthentication namespace-wide; per-service AuthorizationPolicies with SPIFFE identity; port-level PERMISSIVE for versitygw (9000) and Mimir (9009)
- **Cross-namespace routing:** ReferenceGrants for argocd and woodpecker namespaces
- **Helm chart:** `schnappy-mesh` — Gateway, HTTPRoutes, ServiceAccounts, PeerAuthentication, AuthorizationPolicies, Certificates, ReferenceGrants
- **Jobs:** All Job templates include `curl -X POST localhost:15020/quitquitquit` to terminate sidecar after completion
- **Init containers:** Removed `wait-for-postgres` init containers (incompatible with STRICT mTLS; Spring Boot retries on its own)

**Public paths** (no JWT required): `/api/auth/approval-mode`, `/api/webhooks/**`, `/api/health`, `/api/permissions/required`, `/api/actuator/**`, `/api/swagger-ui/**`

### Permissions (RBAC)

- **Permissions:** `PLAY`, `CHAT`, `EMAIL`, `METRICS`, `MANAGE_USERS` (Keycloak realm roles)
- **Default role:** Users (METRICS, PLAY) — assigned to new registrations
- **Composite roles:** Admins (all five permissions)
- Permissions extracted from Keycloak `realm_access.roles` claim by each service's `GatewayAuthFilter` (from JWT payload)
- Enforcement via `@RequirePermission` AOP annotation + `PermissionInterceptor` in each service
- All services read from `GatewayUser` (populated from gateway headers + JWT payload)

| Service | Controller | Permission |
|---|---|---|
| Core app | `MonitorController` | METRICS |
| Core app | `RssFeedController` | METRICS |
| Core app | `InboxController` | EMAIL |
| Core app | `GameController` | PLAY |
| Chat | `ChatController` | CHAT |
| Chess | `ChessController` | PLAY |
| Admin | `AdminController` | MANAGE_USERS |

## API Endpoints

```
# Auth (service-initiated, not user-facing)
POST /api/auth/ensure-user               # Called on first authenticated request — provisions user from Keycloak claims

# Page Monitoring (authenticated, user-scoped)
GET  /api/monitor/pages                    # List pages
GET  /api/monitor/results/{page}           # Results (paginated)
GET  /api/monitor/results/{page}/latest    # Latest result
POST /api/monitor/check/{page}             # Manual trigger
GET  /api/monitor/stats/{page}             # 24h statistics

# Page Monitor CRUD (authenticated)
GET    /api/monitor/config                 # List user's page monitors
POST   /api/monitor/config                 # Create page monitor
PUT    /api/monitor/config/{id}            # Update page monitor
DELETE /api/monitor/config/{id}            # Delete page monitor

# RSS Keyword Monitoring (authenticated, user-scoped)
GET  /api/rss/feeds                        # List feeds
GET  /api/rss/results/{feed}               # Results (paginated)
GET  /api/rss/results/{feed}/chart-data    # Multi-line chart data
POST /api/rss/check/{feed}                 # Manual trigger
POST /api/rss/generate-collections         # AI-generate collections from feed + prompt

# RSS Feed CRUD (authenticated)
GET    /api/rss/config                     # List user's RSS monitors
POST   /api/rss/config                     # Create RSS monitor
PUT    /api/rss/config/{id}                # Update RSS monitor
DELETE /api/rss/config/{id}                # Delete RSS monitor

# Inbox (authenticated, EMAIL permission)
GET  /api/inbox/emails                     # List received emails (paginated)
GET  /api/inbox/emails/{id}                # Single email detail

# Auth (public)
GET  /api/auth/approval-mode              # { mode } — for frontend messaging
# Auth (authenticated)
GET  /api/auth/approval-status            # { status, reason } — for PendingApproval polling

# Admin (authenticated, MANAGE_USERS permission)
GET    /api/admin/users                    # List all users with groups/permissions
PUT    /api/admin/users/{id}/enabled       # Block/unblock { enabled: true/false }
GET    /api/admin/users/{id}/groups        # List user's groups
PUT    /api/admin/users/{id}/groups        # Set user's groups { groupIds: [1,2] }
GET    /api/admin/groups                   # List all groups with permissions
POST   /api/admin/groups                   # Create group { name, description, permissions }
PUT    /api/admin/groups/{id}              # Update group
DELETE /api/admin/groups/{id}              # Delete group (cannot delete Admins)
GET    /api/admin/approvals                # List pending registration approvals
POST   /api/admin/approvals/{id}/approve   # Approve registration
POST   /api/admin/approvals/{id}/decline   # Decline registration

# Chat (authenticated, CHAT permission)
GET    /api/chat/channels                    # List user's channels
POST   /api/chat/channels                    # Create channel { name, type }
POST   /api/chat/channels/{id}/join          # Join channel
POST   /api/chat/channels/{id}/leave         # Leave channel
GET    /api/chat/channels/{id}/messages      # Messages (paginated, ?limit=50)
POST   /api/chat/channels/{id}/messages      # Send message { content, parentMessageId }
POST   /api/chat/channels/{id}/read          # Mark as read
# WebSocket: STOMP over SockJS at /api/ws/chat
# Subscribe: /topic/channel.{channelId}
# Send: /app/chat.send { channelId, content, parentMessageId }

# E2E Encryption (authenticated, CHAT permission, requires chat.e2eEnabled)
GET    /api/chat/keys                          # Get user's keys (public + encrypted private)
POST   /api/chat/keys                          # Upload key pair (first time)
PUT    /api/chat/keys                          # Re-encrypt private key (password change)
GET    /api/chat/keys/public?userIds=1,2,3     # Batch fetch public keys
GET    /api/chat/channels/{id}/keys            # Get channel key bundles for current user
POST   /api/chat/channels/{id}/keys            # Set encrypted channel keys for members
POST   /api/chat/channels/{id}/keys/rotate     # Rotate key (new version, wrap for members)

# Webhooks (public, signature-verified)
POST /api/webhooks/resend                  # Resend inbound email webhook

# System (public)
GET  /api/health                           # Health check
GET  /api/permissions/required             # Permission-to-feature mapping
GET  /api/actuator/health                  # Spring actuator health
GET  /api/actuator/prometheus              # Metrics

# Swagger/OpenAPI (all services)
GET  /api/swagger-ui.html                 # Swagger UI (per-service, via Envoy routing)
```

## Configuration

Monitor/feed configuration is stored in the database and managed per-user via the `/monitors` UI page or CRUD API endpoints. The `application.yml` only contains infrastructure settings:

```yaml
# application.yml
monitor:
  auth:
    approval:
      mode: ${REGISTRATION_APPROVAL_MODE:ai}    # ai, admin, or skip
      criteria: ${REGISTRATION_APPROVAL_CRITERIA:}  # AI evaluation prompt
      default-group: ${REGISTRATION_APPROVAL_DEFAULT_GROUP:Users}
  enabled: true
  http:
    connect-timeout: 10s
    read-timeout: 30s
    user-agent: "Mozilla/5.0 ..."
  ai:
    enabled: ${AI_ENABLED:false}
    api-key: ${ANTHROPIC_API_KEY:}
    model: ${AI_MODEL:claude-sonnet-4-5-20250929}
  mail:
    enabled: ${MAIL_ENABLED:false}
    from-address: ${MAIL_FROM:noreply@example.com}
    app-url: ${APP_URL:http://localhost:3000}
  rate-limit:
    enabled: true
    requests-per-minute: 300
  webhook:
    resend:
      enabled: ${RESEND_WEBHOOK_ENABLED:false}
      signing-secret: ${RESEND_WEBHOOK_SECRET:}
      api-key: ${RESEND_API_KEY:}
```

## Directory Structure

```
monitor/
├── .woodpecker/                # CI/CD (Woodpecker CI)
│   ├── ci.yaml                # Test on push to non-main
│   └── cd.yaml                # Test + build + deploy on push to main
├── backend/                    # Spring Boot API
│   └── src/main/java/         # Java source
└── CLAUDE.md
```

Helm chart, deployment automation, frontend, games, tests, and infrastructure config live in the `schnappy/platform` repo.

## Key Classes (Core App — monitor repo)

| File | Purpose |
|------|---------|
| `SecurityConfig.java` | Spring Security config — trusts gateway headers |
| `GatewayAuthFilter.java` | Reads X-User-* headers + JWT payload, populates SecurityContext |
| `GatewayUser.java` | User identity record from gateway headers + JWT |
| `PermissionInterceptor.java` | AOP aspect enforcing `@RequirePermission` |
| `UserEventConsumer.java` | Kafka consumer: syncs users from admin service + creates default monitors |
| `MonitorController.java` | Page monitoring REST API + CRUD |
| `RssFeedController.java` | RSS monitoring REST API + CRUD |
| `PageMonitorService.java` | HTTP fetch & regex matching |
| `RssFeedMonitorService.java` | RSS parsing & keyword counting |
| `MonitorScheduler.java` | Dynamic CRON scheduling from DB |
| `AiCollectionGeneratorService.java` | AI-powered RSS collection generation (Anthropic SDK) |
| `WebhookController.java` | Resend inbound email webhook (public, Svix-verified) |
| `InboxController.java` | Received email listing (authenticated, user-scoped) |
| `GameController.java` | Slot machine game |
| `UserProvisioner.java` | Functional interface for user auto-provisioning |
| `UserProvisionerAdapter.java` | Calls admin `POST /auth/ensure-user` if UUID not in local users table |
| `GlobalExceptionHandler.java` | Catch-all exception handler (prevents stack trace leaks) |

### Key Classes (Admin Service — admin repo)

| File | Purpose |
|------|---------|
| `SecurityConfig.java` | Spring Security config — trusts gateway headers |
| `GatewayAuthFilter.java` | Reads X-User-* headers + JWT payload, populates SecurityContext |
| `GatewayUser.java` | User identity record from gateway headers + JWT |
| `PermissionInterceptor.java` | AOP aspect enforcing `@RequirePermission` |
| `UserProvisioner.java` | Functional interface for user auto-provisioning |
| `UserProvisionerAdapter.java` | Implements UserProvisioner, delegates to UserSyncService |
| `AuthController.java` | User provisioning endpoint (`POST /auth/ensure-user`) |
| `UserSyncService.java` | Ensure-user provisioning (create/update user from Keycloak claims) |
| `AdminController.java` | User management, group CRUD, registration approvals |
| `AdminService.java` | Admin business logic + safety checks |
| `RegistrationApprovalService.java` | Approval orchestration (skip/admin/ai) |
| `UserEventProducer.java` | Publishes USER_CREATED/ENABLED/DISABLED to Kafka |
| `KeycloakSyncService.java` | Syncs user roles & enabled status to Keycloak via Admin REST API |
| `KeycloakAdminConfig.java` | Keycloak Admin Client bean factory (conditional on `monitor.keycloak.enabled`) |

### Key Classes (Chat Service — chat repo)

| File | Purpose |
|------|---------|
| `SecurityConfig.java` | Spring Security config — trusts gateway headers |
| `GatewayAuthFilter.java` | Reads X-User-* headers + JWT payload, populates SecurityContext |
| `GatewayUser.java` | User identity record from gateway headers + JWT |
| `PermissionInterceptor.java` | AOP aspect enforcing `@RequirePermission` |
| `ChatController.java` | Channel and message REST API |
| `ChatService.java` | Chat business logic |
| `ChatMessageConsumer.java` | Kafka consumer: persists messages to ScyllaDB + WebSocket delivery |
| `UserEventConsumer.java` | Kafka consumer: syncs users from admin service to chat_users table |

### Key Classes (Chess Service — chess repo)

| File | Purpose |
|------|---------|
| `SecurityConfig.java` | Spring Security config — trusts gateway headers |
| `GatewayAuthFilter.java` | Reads X-User-* headers + JWT payload, populates SecurityContext |
| `GatewayUser.java` | User identity record from gateway headers + JWT |
| `PermissionInterceptor.java` | AOP aspect enforcing `@RequirePermission` |
| `ChessController.java` | Chess game REST API |

## DB Schema

```
users (id, uuid, email, enabled, last_path, created_at)
groups (id, name, description, created_at)
group_permissions (id, group_id, permission)
user_groups (id, user_id, group_id)
page_monitors (id, user_uuid, name, url, pattern, cron, enabled, created_at, updated_at)
rss_feed_monitors (id, user_uuid, name, url, cron, fetch_content, count_window, chart_period, enabled, ...)  -- max_articles: unused, dropped later
rss_collections (id, feed_monitor_id, name)
rss_metric_defs (id, collection_id, name, keywords)
rss_articles (id, user_uuid, feed_name, article_key, text, published_at)  -- every article a feed listed, kept 30 days; counted over count_window
monitor_results (id, user_uuid, page_name, url, pattern, extracted_value, ...)
rss_feed_results (id, user_uuid, feed_name, url, article_count, ...)
rss_metric_counts (id, result_id, collection_name, metric_name, count)
monitor_run_claims (kind, monitor_id, slot, claimed_at)  -- one scheduled run per check per slot across replicas, kept 2 days
received_emails (id, user_uuid, resend_email_id, from_address, to_addresses, subject, body_html, body_text, received_at, created_at)
-- Chat service (monitor_chat DB)
chat_users (id, uuid, email, enabled, created_at, updated_at)
channels (id, uuid, name, type, system, encrypted, current_key_version, created_by, created_at)
channel_members (id, channel_id, user_id, joined_at, last_read_at)
user_keys (id, user_id, public_key, encrypted_private_key, pbkdf2_salt, pbkdf2_iterations, key_version, created_at, updated_at)
channel_key_bundles (id, channel_id, user_id, key_version, encrypted_channel_key, wrapper_public_key, created_at)

-- ScyllaDB (keyspace: chat)
messages_by_channel ((channel_id, bucket), message_id, user_id, username, content, parent_message_id, edited, deleted, message_type, metadata)
messages_by_user (user_id, message_id, channel_id, bucket, content)
reactions_by_message ((channel_id, bucket, message_id), emoji, user_id, username)
attachments_by_message ((channel_id, bucket, message_id), attachment_id, url, filename, content_type, size_bytes)
```

## Frontend Pages

| Route | Component | Permission | Purpose |
|-------|-----------|------------|---------|
| `/` | Dashboard | METRICS | Overview with charts |
| `/page/:name` | PageDetail | METRICS | Stats, history, manual trigger |
| `/rss` | RssDashboard | METRICS | RSS feeds overview |
| `/rss/:feedName` | RssFeedDetail | METRICS | RSS feed details |
| `/monitors` | MonitorConfig | METRICS | CRUD for page & RSS monitors |
| `/chat` | Chat | CHAT | Channel list + messaging |
| `/chat/:channelId` | Chat | CHAT | Specific channel view |
| `/inbox` | Inbox | EMAIL | Received emails (via Resend webhook) |
| `/game` | Game | PLAY | Game |
| `/admin` | Admin | MANAGE_USERS | User & group management |

## Deployment

### Production

```bash
# All secrets managed via Vault KV → ESO → k8s Secrets. Single source of truth.
# .env provides initial values for Vault seeding only.

# Configure in .env (Vault seed + deploy-time)
TARGET_HOST=192.168.11.2
TARGET_USER=sm
TARGET_SSH_KEY=/home/sm/.ssh/id_ed25519
FORGEJO_ADMIN_USER=admin            # Seeded to Vault → ESO → forgejo-admin secret
FORGEJO_ADMIN_PASSWORD=<secure>
FORGEJO_ADMIN_EMAIL=admin@pmon.dev
BACKUP_ACCESS_KEY=velero-admin        # Pi backup store (versitygw) root creds
BACKUP_SECRET_KEY=<secure>
PORKBUN_API_KEY=pk1_...              # DNS-01 cert validation
PORKBUN_SECRET_KEY=sk1_...

# One-time: Seed all secrets into Pi Vault (from .env on ten)
# task deploy:seed-secrets

# Deploy
task deploy:argocd       # Install/update Argo CD (GitOps controller)
task deploy:full         # Fresh kubeadm + pi-services + argocd + app
task deploy:pi-services  # Forgejo, Keycloak, versitygw, HAProxy on Pis
task deploy:woodpecker   # Deploy Woodpecker CI
task deploy:velero       # The offsite git mirror on ten (Velero itself is Argo CD's: skipped)
task deploy:status       # Check status
task deploy:undeploy  # Remove (keeps data)
```

**Access:** `https://pmon.dev/` | Grafana: `https://grafana.pmon.dev/` | Logs: `https://logs.pmon.dev/` | CI: `https://ci.pmon.dev/`

**Build & deploy flow (CD pipeline + Argo CD GitOps):**
- Push to main triggers Woodpecker CD pipeline
- Incremental: only rebuilds changed components (backend/frontend)
- Docker images built with rootless BuildKit and pushed to Forgejo container registry (`git.pmon.dev`)
- `update-infra` step commits new image tags to `values.yaml` in `schnappy/infra` repo on Forgejo
- Argo CD detects change in infra repo, syncs Application
- Rolling update with new images

**Production settings:**
- Containerd and kubeadm data on NVMe (`/mnt/storage`)
- PVCs via local-path-provisioner at `/opt/local-path-provisioner`
- Network policies enabled (default-deny with explicit allow rules)
- Monitoring stack disabled (enable with `prometheus.enabled: true`)

**Networking:**
- Single interface: `enp1s0f0` (192.168.11.0/24) on unmanaged switch
- kubeadm cluster with Cilium CNI (kube-proxy replacement, eBPF), `--pod-network-cidr=10.42.0.0/16`, `--service-cidr=10.43.0.0/16`
- Istio gateway service with `externalIPs: [192.168.11.2]` — directly reachable on node IP ports 80/443
- Router port-forwards 80/443 from public IP to 192.168.11.2
- **DNS:** `*.pmon.dev` resolved via upstream DNS (public A records → 192.168.11.2). CoreDNS `hosts` plugin only for internal-only entries (vault-pi). No `*.pmon.dev` entries in CoreDNS (breaks SOA resolution for cert-manager DNS-01)
- **TLS:** Wildcard cert `*.pmon.dev` via cert-manager DNS-01 (Porkbun webhook), single `letsencrypt-dns` ClusterIssuer
- **No AAAA records** — server does not serve IPv6 for the app

## Performance Tuning (10-core / 64GB target)

**JVM:**
- Virtual threads enabled (`spring.threads.virtual.enabled: true`)
- Heap: `-Xmx2g -XX:+UseZGC` (monitor), `-Xmx1g` (admin/chat/chess), `-Xmx512m` test / `-Xmx768m` prod (masi) via `JAVA_OPTS` env var in Helm deployment (configurable via `app.javaOpts`)
- Entrypoint: `sh -c "exec java $JAVA_OPTS -jar app.jar"`

**HikariCP:** `maximum-pool-size: 20`, `minimum-idle: 5` (configurable via `app.hikari.*`)

**PostgreSQL:** custom args in deployment (configurable via `postgres.*`)
- `shared_buffers=512MB`
- `effective_cache_size=2GB`
- `work_mem=32MB`
- `maintenance_work_mem=128MB`
- `max_parallel_workers_per_gather=4`
- `max_parallel_workers=6`
- `max_worker_processes=10`
- `effective_io_concurrency=200` (NVMe)
- `random_page_cost=1.1` (NVMe)

**Resource limits (production):**

| Pod | CPU req/limit | Memory req/limit |
|-----|---------------|------------------|
| Backend (monitor) | 200m / 4000m | 2Gi / 4Gi |
| Admin | 100m / 2000m | 1Gi / 2Gi |
| Chat | 100m / 2000m | 1Gi / 2Gi |
| Chess | 100m / 2000m | 1Gi / 2Gi |
| Frontend (site) | 100m / 2000m | 64Mi / 256Mi |
| PostgreSQL | 250m / 4000m | 1Gi / 2Gi |
| Valkey | 100m / 1000m | 64Mi / 512Mi |
| Kafka | 250m / 2000m | 1536Mi / 2Gi |
| ScyllaDB | 200m / 4000m | 2Gi / 4Gi |
| ClickHouse | 100m / 2000m | 512Mi / 8Gi |
| Fluent-bit | 100m / 1000m | 128Mi / 512Mi |
| VictoriaMetrics | 100m / 2000m | 256Mi / 2Gi |
| Keycloak | 200m / 2000m | 1Gi / 2Gi |
| SonarQube | 200m / 2000m | 2Gi / 4Gi |
| Forgejo | 100m / 1000m | 256Mi / 1Gi |
| Woodpecker Server | 100m / 500m | 128Mi / 256Mi |
| Woodpecker Agent (x2) | 100m / 500m | 128Mi / 256Mi |
| Backup MinIO | 50m / 500m | 256Mi / 1Gi |
| Velero | 100m / 1000m | 128Mi / 512Mi |
| apt-cacher-ng | 25m / 200m | 32Mi / 128Mi |

**Rate limiting:** Not currently active (Envoy Gateway rate limiter removed during Istio migration; Bucket4j previously removed).

### Local Development

```bash
task dev              # http://localhost:3000 (all infra + backend + frontend)
task dev:infra        # Start only infra (postgres, valkey, kafka, scylla, minio) for IDE debugging
task dev:monitoring   # + Prometheus :9090, Grafana :3001
task dev:logs         # Tail logs
task dev:clean        # Stop + remove volumes
```

## Build Info

Header tooltip (hover over title) shows separate FE and BE version info:
- Format: `FE: abc1234 · Feb 1, 14:30` / `BE: def5678 · Feb 7, 09:30`
- FE info baked in at compile time via Vite (`VITE_GIT_HASH`, `VITE_BUILD_TIME`)
- BE info baked in at compile time via Spring Boot build-info plugin (`BuildProperties` bean)
- BE env vars `GIT_HASH` and `BUILD_TIME` passed via Helm `--set` during deploy

## Helm Charts

Located in the `schnappy/platform` repo under `helm/`. Split into 5 charts by lifecycle, all deploying to namespace `schnappy`. Each chart uses `nameOverride: schnappy` so resource names are identical across charts.

| Chart | Path | Argo CD App | Changes when |
|---|---|---|---|
| `schnappy` | `helm/schnappy` | `schnappy` | Code pushes (daily) — app, admin, chat, chess, envoy gateway, site, game |
| `schnappy-data` | `helm/schnappy-data` | `schnappy-data` | Version bumps (monthly) — postgres, valkey, kafka, scylla, s3gw (versitygw), apt-cache |
| `schnappy-auth` | `helm/schnappy-auth` | — | **TEST-ONLY** (Vagrant E2E). Production Keycloak is bare-metal on Pis via setup-pi-services.yml. |
| `schnappy-observability` | `helm/schnappy-observability` | `schnappy-observability` | Dashboard/config (weekly) — ClickHouse+Fluent-bit logging, prometheus, grafana, alertmanager, kube-state-metrics |
| `schnappy-sonarqube` | `helm/schnappy-sonarqube` | `schnappy-sonarqube` | QG/rule changes (rare) — sonarqube + its CNPG cluster (schnappy-sonarqube-pg) |

**Cross-chart design:** All pods have `app.kubernetes.io/part-of: schnappy` label. Network policies use `nameOverride`-derived selector labels for cross-chart pod references. Default-deny NP is a raw manifest in `cluster-config/` (namespace-wide `podSelector: {}`).

**CD pipelines:** All 8 repos still target `clusters/production/schnappy/values.yaml` (the core app chart's values file). Only image tags live there; data/auth/observability/sonarqube values files are updated manually.

**Infra repo values:** `clusters/production/schnappy-production-apps/values.yaml`, `schnappy-production-data/values.yaml`, `schnappy-production-mesh/values.yaml`, `schnappy-observability/values.yaml`, `schnappy-sonarqube/values.yaml`, `schnappy-test-apps/values.yaml`. (No `schnappy-auth` values — chart is Vagrant-only.)

## Load Testing

**Smoke tests** (k6): Go through the Istio ingress gateway, validate the full request path.
**Load/stress tests** (Hyperfoil): Bypass the gateway, hit backend services directly (monitor, chat, chess). Vert.x/Netty async engine avoids coordinated omission.

The k6 smoke runs as the Argo PostSync hook Job (`schnappy-production-k6-smoke`,
`schnappy-test-k6-smoke`) after every sync of the app charts; there is no scheduled
CronJob in prod (the `schnappy-test` chart that carries it is disabled there). The
Vagrant DR drill (`task dr:drill`, Suite 4) runs that CronJob against a restored
namespace.

```bash
# k6 smoke: the last PostSync hook's output (the Job lives 24 h; older runs are
# in ClickHouse logs.podlogs, container='k6'); re-trigger via an Argo sync
kubectl logs job/schnappy-production-k6-smoke -n schnappy-production -c k6

# Hyperfoil load test (direct to backends; the CronJob runs it daily at 03:00 UTC)
task test:hyperfoil:load

# Hyperfoil stress / spike / soak (manual)
task test:hyperfoil:stress
```

- **Hyperfoil image:** `git.pmon.dev/schnappy/hyperfoil:latest` - the hyperfoil repo's build of `quay.io/hyperfoil/hyperfoil:0.30.0` plus rclone (for the report upload), moved to `:latest` only after its smoke test; standalone mode, `/deployment/bin/run.sh`
- **Multi-host:** monitor:8080, chat:8080, chess:8080 — `authority` header selects target per request
- **Load profile:** open-model, ramp 5→50 users/s (1m) + sustained 50 users/s (3m) = 5min
- **Stress profile:** closed-model (`always` phase), 200→500→1000→2000 concurrent users, 90s each = 6min
- **Auth:** Service account `k6-smoke` (client_credentials grant), JWT decoded in shell for X-User-UUID/X-User-Email headers (Hyperfoil sends these itself because it bypasses the gateway's JWT-to-header mapping)
- **JVM:** `-Xmx256m` (load), `-Xmx1g` (stress), both `-XX:+UseZGC -Dio.hyperfoil.cpu.usage.threshold=99`, via the JAVA_OPTS env var
- **Reports:** the HTML report uploaded with rclone to s3gw's `hyperfoil-reports` bucket (with an index page) and served at `reports.pmon.dev` (LAN only) - `load/<date>_<time>`; a report not written or not uploaded fails the Job
- **Schedule and limits (load):** CronJob daily 03:00 UTC, `concurrencyPolicy: Forbid`, `startingDeadlineSeconds: 3600`, `activeDeadlineSeconds: 1800`
- **Network policies:** Hyperfoil pods have egress to backend services + Keycloak; backend NPs (app, admin, chat, chess) + Keycloak NP allow ingress from hyperfoil-load/stress pods
- **Prometheus integration:** Not yet — Hyperfoil lacks native remote write. Future: pushgateway or custom exporter

## Troubleshooting

**Helm stuck:** `helm rollback schnappy <revision> -n schnappy`

**Pod not updating:** Images use `pullPolicy: Never`, so Ansible does `rollout restart` after deploy.

**Empty dashboard:** Fresh deploy = empty DB. Register a user, then add monitors via `/monitors` page.

**kubectl:** kubeadm cluster, `KUBECONFIG=/etc/kubernetes/admin.conf` or `~/.kube/config`

## AI Collection Generation

When configuring RSS feed monitors, users can click "Generate with AI" to auto-generate collections, metrics, and keywords from a natural language prompt. The system fetches sample articles from the feed, sends titles+descriptions to Claude, and returns structured collections that are appended to the form for review before saving.

- **Feature-flagged:** `monitor.ai.enabled` (disabled by default, no API key required unless enabled)
- **Anthropic SDK:** `com.anthropic:anthropic-java:2.15.0` with structured output (`outputConfig`)
- **Model:** Configurable, defaults to Sonnet; production uses Haiku (`claude-haiku-4-5-20251001`) for cost
- **Cost:** ~$0.01/generation (Sonnet), ~$0.0005/generation (Haiku)
- **No recurring cost:** AI is only used at config time, cron checks use local keyword matching
- **Endpoint:** `POST /api/rss/generate-collections` with `{ url, prompt }` body
- **Key files:** `AiProperties.java`, `AiCollectionGeneratorService.java`, `ai-secret.yaml`

## Inbound Email (Resend Webhook)

Receive inbound emails via Resend webhook, store them in the database, and display in the `/inbox` page. Emails are matched to users by comparing the `to` address against registered user emails.

- **Feature-flagged:** `monitor.webhook.resend.enabled` (disabled by default)
- **Webhook URL:** `POST /api/webhooks/resend` (public, Svix signature-verified)
- **Svix verification:** HMAC-SHA256 via `com.svix:svix:1.56.0`; signing secret from Resend dashboard (`whsec_...`)
- **Body fetch:** Webhook payload only includes metadata; full body fetched from `GET https://api.resend.com/emails/receiving/{id}` using full-access API key
- **User matching:** `to` address matched against `users.email`; supports `Name <email>` format; unmatched emails stored with `userId=null`
- **Idempotent:** Deduplicates by `resend_email_id` (unique constraint)
- **Rate limit exempt:** Webhook path skips rate limiting (signature verification is sufficient)
- **Key files:** `WebhookController.java`, `InboxController.java`, `ResendWebhookService.java`, `WebhookProperties.java`, `ReceivedEmail.java`, `webhook-secret.yaml`
- **Two API keys:** Sending key for SMTP (`MAIL_PASSWORD`), full-access key for receiving API (`RESEND_API_KEY`)

## Forgejo (Self-Hosted Git Forge)

Self-hosted Git forge at `https://git.pmon.dev/` for source hosting and the container registry, on both Pis behind the
keepalived VIP (Caddy on each Pi proxies to its own Forgejo); repositories and package storage on the pair's Gluster
volume. CI/CD handled by Woodpecker CI.

- **Database:** Patroni-backed Postgres via PgBouncer/HAProxy on each Pi
- **HTTPS only:** `DISABLE_SSH`, no keys file for the Pis' sshd (`SSH_CREATE_AUTHORIZED_KEYS_FILE = false`) - every
  remote, Argo CD source and CI clone is HTTPS. Turning SSH back on needs `forgejo admin regenerate keys` as the forgejo
  user on each Pi (the keys file lives in each Pi's own home)
- **No sign-up:** `DISABLE_REGISTRATION` - accounts are made by the admin (CLI or admin API): the CI bot, argocd-reader,
  the offsite mirror's reader, `scripts/onboard-dev.py` (pre-created, linked to the Keycloak sub; a first Keycloak
  sign-in makes no account)
- **Config alone:** `task deploy:pi-services -- --tags forgejo-config [--check --diff]` - app.ini with the database host
  it names; Forgejo restarts where its unit or config differ from what it last loaded (pending by content, so a failed
  restart is made by the next run), one Pi at a time, guarded
- **Orphaned package blobs:** `task deploy:forgejo:orphans -- --check` counts them; `-- -e forgejo_orphans_expected=N`
  removes them at that count, uploads held by a table lock meanwhile, and reads again
- **Upgrade:** `task deploy:forgejo:upgrade` (dump first, both stopped, the VIP's Pi first - git.pmon.dev down ~1 min)
- **Key files:** `deploy/ansible/playbooks/setup-pi-services.yml`, `forgejo-doctor.yml`, `upgrade-forgejo.yml`

## Woodpecker CI

CI/CD pipeline execution via Woodpecker CI with Kubernetes backend. Pipelines triggered by Forgejo webhooks.

- **Namespace:** `woodpecker`
- **Server:** StatefulSet, UI at `https://ci.pmon.dev/` (OAuth via Forgejo)
- **Agent:** StatefulSet (2 replicas), creates pipeline pods via k8s API
- **Backend:** Kubernetes — each step runs as a real pod in `woodpecker` namespace
- **Image builds:** rootless BuildKit (ci-tools' `buildkit` image, no Docker daemon; plan 133)
- **Deploy step:** `update-infra` commits image tags to `values.yaml` in `schnappy/infra` repo; Argo CD handles actual deployment
- **Secrets:** All via Vault + ESO (single source of truth):
  - `woodpecker-ci-secrets` — ESO from `secret/schnappy/woodpecker-ci`. Its Forgejo credentials (infra_repo_token, registry_user, registry_token, clone_token) are the NON-admin `woodpecker-ci` account's: `task deploy:ci-bot` (`setup-ci-bot.yml`) makes the account and its teams `schnappy/ci` (code write on infra alone, packages write) and `schnappy/ci-clone` (code read on what pipelines clone), mints one token per use (write:repository / write:package / read:repository, and `pull_token` read:package - the image pull secrets `forgejo-registry` in every namespace, new environments' too via `create-environment.yml`) and writes them there, every other property kept; each run rotates them, never deleting one a live Secret still holds. `seed-vault-secrets.yml` keeps those five as Vault has them (.env only for a first install). Sonar, nexus, nvd, renovate from .env via the seed. `task deploy:ci-bot:retire-admin-tokens` deletes the admin's tokens CI used before (.env's and those in woodpecker-ci's Vault history), only once ten's ExternalSecret is Ready and its Secret hands CI Vault's tokens. A run prints `woodpecker-ci v<read> -> v<written>`; ROLLBACK: on the Pi holding the VIP (VAULT_TOKEN from `/etc/vault-unseal/root-token`, never on a command line) `vault kv rollback -version=<read> secret/schnappy/woodpecker-ci`, then `kubectl annotate externalsecret woodpecker-ci-secrets-es -n woodpecker force-sync=$(date +%s) --overwrite`. After a Vault restore: `task deploy:ci-bot` again
  - `woodpecker-forgejo-secret` — ESO from `secret/schnappy/woodpecker-forgejo` (client_id, client_secret)
  - `woodpecker-default-agent-secret` — ESO from `secret/schnappy/woodpecker` (agent-secret)
  - ExternalSecret manifests in `clusters/production/cluster-config/` (Argo CD cluster-config Application)
- **Pipeline cancellation:** Disabled (`WOODPECKER_PIPELINE_CANCEL_RUNNING=false`) — new pushes queue instead of cancelling
- **Agent config:** `CONNECT_RETRY_COUNT=30`, `MAX_WORKFLOWS=1` per agent
- **Key files:** `.woodpecker/ci.yaml`, `.woodpecker/cd.yaml`, `deploy/ansible/playbooks/setup-woodpecker.yml` (platform repo)
- **API:** personal access token from the UI (user menu → "CLI & API"); there is no in-cluster token secret and no CLI in the `FROM scratch` server image
- **SQLite DB:** on ten under the PVC's local path — derive it, the id changes: `kubectl get pv $(kubectl get pvc data-woodpecker-server-0 -n woodpecker -o jsonpath='{.spec.volumeName}') -o jsonpath='{.spec.local.path}'` (then `woodpecker.sqlite` inside)
- **Repo management caveats:**
  - Deleting a repo in the UI/API is a soft-delete (sets `active=0`, keeps the DB row); the UNIQUE constraint on `full_name` blocks re-adding
  - To fully remove: scale down server → delete row from SQLite → scale back up
  - To re-activate with new Forgejo repo ID: update `forge_remote_id` + `active=1` in SQLite
  - Always activate through the UI (Add repository), not DB manipulation, for proper webhook token generation
- **Dependency cache:** every Gradle/npm step mounts the PVC `ci-cache` (infra `clusters/production/woodpecker/manifests`) as `volumes: [ci-cache:/cache]` with `GRADLE_USER_HOME=/cache/gradle` / `npm_config_cache=/cache/npm` (+ `npm ci --prefer-offline`); the k8s backend mounts an EXISTING claim by name and needs the repo's **Settings → Trusted → Volumes** flag (linter: `Insufficient trust level to use volumes`). `backend_options.kubernetes.volumes`/`hostPath` is not a Woodpecker option and was silently ignored (depcheck re-downloaded the NVD database nightly since March). Without the cache a build is ~1,300 Nexus requests
- **Pipeline logs:** Fluent-bit → ClickHouse `logs.podlogs` (namespace `woodpecker`, pods `wp-<id>` / `wp-svc-<id>-<name>`); see the query recipe above
- **Local lint parity:** CI lints with `git.pmon.dev/schnappy/ansible-lint:latest`; a differently versioned local ansible-lint disagrees on rules — lint the way CI does. The image's collections live under `/root/.ansible`, so run as root (a `-u`/`HOME` override loses them) and remove the root-owned cache the linter drops into the checkout in the same container: `docker run --rm -v "$PWD:/w" -w /w git.pmon.dev/schnappy/ansible-lint:latest bash -c 'ansible-lint deploy/ansible/playbooks/*.yml --exclude deploy/ansible/roles/; rc=$?; rm -rf /w/.ansible; exit $rc'`. The Ansible unit harness runs the same way: `... bash -c 'bash tests/ansible/unit/run.sh; rc=$?; rm -rf /w/.ansible; exit $rc'`
- **Registered repos (ids from the live `repos` table, 2026-09-17):** 1 admin, 2 chat, 3 chess, 4 game-scp, 5 infra, 6 keycloak-theme, 7 monitor, 8 ops, 9 platform, 10 site, 11 hyperfoil, 12 sonar-scanner, 13 ansible-lint, 16 radar, 17 masi (all active; no api-gateway row). Always re-check with `GET /api/repos` before acting on an id

### SonarQube gate enforcement per repo

- **site, monitor:** the CI `sonar` step runs on every pipeline and `sonar.qualitygate.wait=true`, so a red gate fails the pull request (site caught a single MINOR new violation this way on 2026-09-19).
- **masi:** enforced since 2026-09-21 (masi #18). The pull-request pipeline's `sonar` step waits for the gate, fails when `SONAR_TOKEN`/`SONAR_HOST_URL` are missing (never skips green), and analyses into **`schnappy-masi-pr`** — SonarQube CE has no branch analysis, and two open PRs writing into one project made its issues flip between branches. `schnappy-masi` is written by cd.yaml (main) alone, `wait=false`. Both gates OK on 2026-09-21: 0 issues, 86 % coverage, hotspots reviewed in the code (`// NOSONAR` with the reason, so they hold in either project). `schnappy-masi-pr`'s new code starts at its first analysis (2026-09-20): it judges what pull requests change, `schnappy-masi` judges everything. Lombok builder TYPES named in source must be declared (`public static class XBuilder {}`), or the analyzer loses the method's semantics and reports false dead stores. A new project's first analysis blames back to the root commit; masi's root is an empty commit and jgit needs the empty tree stored (`git hash-object -t tree -w /dev/null`) in a full clone.

## Nexus Repository Manager (Pi)

Caching proxy for Maven, npm, PyPI, and Docker on the Pi (192.168.11.4). Replaces the 3 separate `distribution/distribution` registry mirrors.

- **Host:** Pi (192.168.11.4), systemd service, Nexus OSS 3.90.1
- **JVM:** OpenJDK 21, `-Xms512m -Xmx2g`, data at `/mnt/data/nexus`
- **Addresses (HTTPS, through Caddy on the VIP's Pi; plan 130):** `https://nexus.pmon.dev` (web UI, Maven, npm, PyPI, raw) and `https://nexus-docker.pmon.dev` (the Docker group; ci-tools' `buildkitd.toml` uses it as Docker Hub's mirror)
- **Plain ports 8081 and 8082:** open on the LAN only; CI pods cannot reach them (infra's `woodpecker-pipeline` NetworkPolicy)
- **Repositories:** `docker-hub`, `docker-elastic`, `docker-quay` (proxies) → `docker-group` (group on 8082); `maven-central` → `maven-public`; `npm-registry` → `npm-public`; `pypi-proxy` + `pytorch-cpu` (hosted: PyTorch's CPU wheels, uploaded by setup-nexus.yml's converge play; PyTorch's own index cannot be proxied) → `pypi-public`; `gradle-distributions` (raw proxy → `https://services.gradle.org/distributions/`); `models` (raw hosted: model files builds fetch, each pinned by its sha256 and uploaded once by setup-nexus.yml - InsightFace's buffalo_l for masi's image, fetched from here before GitHub)
- **CI's deploy account `ci-deploy`:** uploads to `maven-releases` (hosted, each version once; in `maven-public` - both Nexus's defaults, asserted) and nothing else; test-impact's cd.yaml publishes its Gradle plugin with it on a `v*` tag. `setup-nexus.yml` converges it (`tasks/nexus-ci-deploy.yml`, also `task deploy:nexus -- --tags converge`), its password `.env`'s `NEXUS_CI_DEPLOY_PASSWORD`, set every run; `seed-vault-secrets.yml` writes the same into Vault's woodpecker-ci (`nexus_deploy_user`, `nexus_deploy_password`), infra's `woodpecker-ci-secrets` hands them to pipelines
- **CI integration:** `NEXUS_URL` and `NPM_CONFIG_REGISTRY` from Woodpecker secrets (`task deploy:seed-secrets -- --tags ci-addresses` writes the two addresses to Vault, every token kept); `build.gradle` uses Nexus when `NEXUS_URL` env var is set, falls back to Maven Central otherwise
- **Gradle wrapper:** All repos' `gradle-wrapper.properties` point to `https://nexus.pmon.dev/repository/gradle-distributions/` for cached Gradle distribution downloads
- **Community Edition usage limit:** 100,000 requests/day (trailing 24 h, aggregated hourly) or 40,000 components; above it Nexus stops caching NEW components: a proxy answers `403 PAYMENT REQUIRED`, the group `404` for anything not already cached, while cached artifacts keep serving 200 — so a Gradle build passes and `npm ci` fails on one new package. Check `GET /service/rest/internal/ui/usage-metrics` (admin) → `requests_per_last_24h`, and `request.log` under `/mnt/data/nexus/log/` for who; it clears by itself once the window drops (2026-09-18: 111k, all CI pods on ten, fixed by the pipelines' `ci-cache` volume)
- **EULA:** Community Edition requires EULA acceptance via REST API (GET disclaimer, POST back with `accepted: true`)
- **Cleanup:** 30-day retention policy for cached artifacts
- **Decommissions:** Old registry mirrors (ports 5000-5002) stopped and disabled
- **Key files:** `deploy/ansible/playbooks/setup-nexus.yml` (platform repo)
- **Test:** `task test:nexus` (Vagrant integration test)

## apt-cacher-ng (k8s)

Caching proxy for Debian/Ubuntu apt packages, used by sonar-scanner's image build. Runs in the schnappy namespace.

- **Image:** `git.pmon.dev/schnappy/apt-cacher-ng:1.0` (own build from `infra/apt-cache/Dockerfile`, Debian trixie-slim)
- **Port 3142:** apt caching proxy
- **CI integration:** sonar-scanner's `cd.yaml` passes the build-arg `http_proxy=http://schnappy-infra-apt-cache.schnappy-infra.svc.cluster.local:3142`; no other image build uses it
- **Network policy:** Ingress from woodpecker namespace (pipeline pods), egress to external HTTP/HTTPS (upstream apt mirrors)
- **Storage:** 10Gi PVC (production), 5Gi (default)
- **Helm:** `aptCache.enabled: true` (default)

## Backups (Velero → Pi backup store)

Automated k8s cluster backups using Velero, stored on the **versitygw** S3
gateway on the Pis (a stateless object=file gateway over the shared GlusterFS
backup volume; replaced MinIO 2026-06-27, Plans 074/076).

- **Namespace:** `velero`
- **Backup storage:** Pi backup store (versitygw) at `192.168.11.5:9000` (keepalived VIP; versitygw runs on **both** pi1+pi2 over Gluster — root creds in `/etc/versitygw/env`, sourced from `BACKUP_ACCESS_KEY`/`BACKUP_SECRET_KEY`)
- **versitygw:** Apache-2.0 S3 gateway, deb install via `task deploy:versitygw`; stateless so no consul lock (not a dual-writer hazard)
- **Velero chart:** `vmware-tanzu/velero` (v11.4.0) with `velero-plugin-for-aws`
- **Node agent:** Enabled for PVC filesystem backups (`defaultVolumesToFsBackup: true`)
- **Snapshots:** Disabled (no snapshot support on local-path-provisioner)
- **Postgres:** CNPG ScheduledBackup `schnappy-production-postgres-daily`, 01:30 UTC - a barman base backup plus the
  continuous WAL archive, into the Pi backup store (production's cluster only; the test environment's has none)
- **Velero schedules:**
  - `velero-schnappy-daily`: 2 AM UTC, `schnappy-production` namespace, 7-day retention
  - `velero-full-weekly`: Sunday 3 AM UTC, all namespaces, 30-day retention
- **etcd:** CronJob `kube-system/etcd-backup`, hourly, to the Pi store's `etcd-backups` bucket, 7 days kept
- **Vault: no snapshot job exists** (read 2026-10-05). Vault keeps its data in Consul on the Pis, and nothing takes a
  Consul snapshot; the Pis' nightly `vault-backup` cron tars `/var/lib/vault`, which holds no secrets. Plan 101
  (docs/plans/101-pi-upgrade.md) adds the Consul snapshot.
- **Git repositories:** the offsite git mirror on ten (`offsite-backup.timer`, 04:00; `task deploy:velero`) pushes every
  repository of the Forgejo organisation to the Pis' `backup-git-mirror` volume (`/mnt/backups/git-mirror`) - every ref,
  none deleted, replaced commits kept in the reflog; read by a non-admin reader (`git-mirror`), pushed through the
  Pis' `git-mirror-gate`. A failed run retries by itself (45 min, backing off to 6 h; no start limit). Run it now:
  `ssh ten sudo systemctl start offsite-backup.service`. Watched by OffsiteGitMirrorMissing/-Shrank; proven on the
  Vagrant copy by `tests/ansible/copy/offsite-mirror-check.yml`
- **Key files:** `deploy/ansible/playbooks/setup-velero.yml` (ops repo), Helm templates in platform repo

The previous setup ran a local MinIO instance on ten's SATA SSD at
`/mnt/backups/minio` with rsync replication to a Pi. That tier was
retired during the 2026-04-20/21 hardening session when MinIO moved
to its distributed Pi deployment; the SATA SSD itself was unmounted +
removed 2026-05-08 once nothing referenced it any more.

**Backup commands:**
```bash
task deploy:backup          # Manual backup of schnappy namespace
task deploy:backup:status   # Check backup status
```

### Restore Procedures

**App restore (from Velero backup):**
```bash
# List available backups
ssh ten 'sudo kubectl exec deploy/velero -n velero -- velero backup get --kubeconfig /etc/kubernetes/admin.conf'

# Restore from backup (recreates namespace + PVCs + data)
ssh ten 'sudo kubectl exec deploy/velero -n velero -- velero restore create --from-backup <backup-name> --kubeconfig /etc/kubernetes/admin.conf'
```

**Pi backup store outage:**
versitygw runs on both Pis over the replicated Gluster backup volume behind the keepalived VIP: one Pi lost, the
other serves. If both Pis are lost, the Velero BSL goes Unavailable and every backup with it - there is no copy
outside the Pis (the offsite git mirror's copy of the code is on the same pair, in the same house). Restores are
proven by the Pi restore check (`setup-pi-restore-check.yml`).

**Vault (both Pis lost):**
Pi Vault uses Consul as its storage backend — data lives in Consul KV, not
in Vault's own files. Recovery means restoring the Consul cluster + re-sealing:

```bash
# 1. Bring Consul + Vault back up on both Pis
task deploy:vault-pi

# 2. Keys are on /etc/vault-unseal/unseal-keys (root-only). If both Pis are
# completely destroyed, restore the keys from offline backup (USB/safe/paper)
# and place them at /etc/vault-unseal/unseal-keys before starting vault-unseal.

# 3. Re-seed app secrets from .env
task deploy:seed-secrets
```

**DR test:** `task test:dr` — automated Vagrant test covering pod recovery, Velero backup/restore, and offsite restore.

## Centralized Logging (ClickHouse)

Fluent-bit → ClickHouse, queried through Grafana's ClickHouse datasource or `clickhouse-client`.
The former ELK stack (Elasticsearch, Kibana, `logs.pmon.dev`, `podlogs-*` indices) is gone: no
manifests, no pods; any recipe that queries Elasticsearch for logs is obsolete.

- **Namespace:** `schnappy-infra` (StatefulSet `schnappy-clickhouse`, DaemonSet `schnappy-fluentbit`)
- **ClickHouse:** the chart's `clickhouse.image` (26.8 today), HTTP :8123, user `schnappy`, db `logs`,
  table `logs.podlogs` (columns: timestamp, level, namespace, pod, container, node, app, component,
  stream, message, trace_id, span_id, labels, fields); pod-log TTL `clickhouse.retention.days`
  (default 30) applied by `clickhouse-init-job.yaml`, which also sets fsync_after_insert on it (an insert is on
  the disk before ClickHouse answers); the events table (`clickhouse.events.enabled`,
  TTL `retentionDays` 180) is chart-only and off in production
- **Fluent-bit:** tails `/var/log/containers`, lifts traceId/spanId to columns and extracts the level
  in Lua (`fluentbit-configmap.yaml`); CI step pods (`wp-*` in `woodpecker`) are captured like any pod
- **Query:** `kubectl -n schnappy-infra exec schnappy-clickhouse-0 -c clickhouse -- clickhouse-client -q "SELECT ... FROM logs.podlogs WHERE namespace='...' ORDER BY timestamp FORMAT TSVRaw"`

**Key files** (platform repo, `helm/schnappy-observability/templates/`): `clickhouse-statefulset.yaml`,
`clickhouse-configmap.yaml`, `clickhouse-init-job.yaml`, `clickhouse-secret.yaml`,
`clickhouse-service.yaml`, `fluentbit-daemonset.yaml`, `fluentbit-configmap.yaml`, `fluentbit-rbac.yaml`.

**Vagrant test:** `task test:logs` — deploys ClickHouse + Fluent-bit in Vagrant and verifies log shipping.

## Security Notes

- **JWT:** RS256 asymmetric signing via Keycloak JWKS; Envoy Gateway validates JWTs natively via C++ `jwt_authn` filter (microseconds per decode, no JVM overhead); `realm_access.roles` carries permissions; `sub` claim is UUID
- **RBAC:** Group-based permissions enforced via AOP `@RequirePermission` annotation; permissions mapped as Keycloak realm roles; admin safety checks prevent self-lockout (can't remove own MANAGE_USERS, can't disable self, can't delete Admins group); disabled users rejected at service level
- **Auth:** Bearer tokens only (no cookies, no CSRF needed); frontend uses Keycloak PKCE flow with memory-only token storage; registration and password reset handled entirely by Keycloak
- **Data isolation:** All queries scoped by `userId` from JWT; `@JsonIgnore` on `userId` in all entities to prevent info leaks in JSON responses
- **Webhooks:** Svix HMAC-SHA256 signature verification; replay protection via timestamp check; idempotent (deduplicates by `resendEmailId`); rate limiting skipped (signature is sufficient)
- **Rate limiting:** Per-service Bucket4j rate limiting (300 req/min per user)
- **Error handling:** Global `@ControllerAdvice` exception handler prevents stack trace leaks; returns generic "Internal server error"
- **Actuator:** Only `health` and `prometheus` endpoints exposed; `show-details: never` on public health endpoint
- **SSRF protection:** URL validator blocks internal IPs, validates DNS at request time (prevents rebinding), checks every redirect hop
- **ReDoS protection:** Nested quantifier detection, 500-char pattern limit, 5-second regex timeout, 512KB body limit
- **Containers:** Run as non-root, drop all capabilities, `readOnlyRootFilesystem` on the app/frontend/valkey/postgres/s3gw/grafana/prometheus containers (the ClickHouse server container is writable; only its init container and init Job are read-only)
- **Secrets:** All secrets in Vault KV v2 (`secret/schnappy/*`), synced to k8s Secrets via ESO ExternalSecrets; Helm `existingSecret` pattern skips inline secret creation; Forgejo + Woodpecker secrets also via Vault + ESO (ExternalSecrets in `clusters/production/cluster-config/`); containerd registry config populated via Ansible (`setup-kubeadm.yml`); `.env` only for initial Vault seeding; `.env` in `.gitignore`
- **Network policies:** Default-deny ingress+egress for all pods; DNS (port 53) allowed for all; explicit ingress+egress rules per pod (app→postgres/valkey/s3gw/ES/external HTTPS, frontend→app, grafana→prometheus, etc.); app external egress blocks RFC1918 ranges; also applied to forgejo and velero namespaces
- **Docker images:** the stores pinned to a version, none on `:latest` (CNPG's postgresql and OpenSearch by tag and digest; Valkey, Kafka, ScyllaDB, versitygw by tag); `:latest` only on our own CI and load-test images, moved by their CD after a smoke run
- **Frontend:** No `dangerouslySetInnerHTML`; postMessage origin validation on Game iframe; open redirect protection on login redirects
- **Nginx:** Security headers (HSTS, CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy) on all locations including `/game/`

## Chat Service

Real-time messaging with Kafka message bus and ScyllaDB persistence.

- **Always-on:** Kafka + ScyllaDB are mandatory infrastructure (like PostgreSQL). No feature flag.
- **Kafka:** Apache Kafka 4.3 (Strimzi), KRaft mode (no ZooKeeper), single broker, 3 topics: `chat.messages` (12 partitions), `chat.events` (6), `chat.notifications` (3)
- **ScyllaDB:** 2026.2, single node, CQL protocol on port 9042; `--developer-mode=1` only in Vagrant tests (production uses `--overprovisioned=1` without developer mode)
- **Message flow:** REST/WebSocket → ChatService → KafkaProducer → Kafka → ChatMessageConsumer (persistence group → ScyllaDB, delivery group → WebSocket fan-out)
- **Data model:** PostgreSQL for channels + members + user cache (relational), ScyllaDB for messages (day-bucketed partitions: `PRIMARY KEY ((channel_id, bucket), message_id)`)
- **User cache:** `chat_users` table in monitor_chat DB, populated from Kafka user events and gateway headers; Valkey is read-through cache
- **WebSocket:** STOMP over SockJS at `/ws/chat`, JWT auth via HandshakeInterceptor (cookie or header)
- **Presence:** Valkey sorted set (`chat:presence`) with 60s heartbeat TTL
- **Permission:** `CHAT` permission required (group-based RBAC)
- **Key files:** `backend/src/main/java/io/schnappy/monitor/chat/` (all chat Java code), Helm templates `kafka-*.yaml`, `scylla-*.yaml` in platform repo
- **Test:** `task test:kafka-scylla` (Vagrant integration test — Kafka + ScyllaDB + schema/topics jobs + network policies)
- **Plan:** `chat-service-plan.md` (platform repo)

**Resource usage (production):**

| Pod | CPU req/limit | Memory req/limit |
|-----|---------------|------------------|
| Kafka | 250m / 2000m | 1Gi / 2Gi |
| ScyllaDB | 500m / 4000m | 2Gi / 4Gi |

### E2E Encryption

Optional end-to-end encryption for chat channels. When enabled, messages are encrypted client-side before being sent; the server only stores ciphertext.

- **Feature-flagged:** `monitor.chat.e2e-enabled` (disabled by default); Helm value `chat.e2eEnabled`
- **Identity keys:** ECDH P-256 key pair per user (Web Crypto API native, no npm packages)
- **Private key protection:** PBKDF2(password, 16-byte salt, 600k iterations) → AES-256-GCM wrapping key; encrypted PKCS8 private key stored server-side
- **Channel key:** Random AES-256-GCM symmetric key per encrypted channel
- **Channel key distribution:** Ephemeral ECDH per wrap; wrapped key + ephemeral public key stored in `channel_key_bundles` table
- **Message encryption:** AES-256-GCM, random 12-byte IV, stored as `base64(iv || ciphertext || tag)`
- **Key rotation:** New channel key on member removal (forward secrecy for kicked members); old key versions retained for historical message decryption
- **Password reset:** Regenerates key pair; old encrypted chat history becomes unreadable (warning shown on reset pages)
- **Key endpoints:** `GET/POST/PUT /chat/keys`, `GET /chat/keys/public`, `GET/POST /chat/channels/{id}/keys`, `POST /chat/channels/{id}/keys/rotate` — all return 404 when E2E disabled
- **Frontend:** `crypto.ts` (Web Crypto wrapper), `keyStore.ts` (in-memory key cache, cleared on logout)
- **DB tables:** `user_keys` (identity key pairs), `channel_key_bundles` (per-member encrypted channel keys)
- **Plan:** `e2e-encryption-plan.md` (platform repo)

## SonarQube (Code Quality)

Self-hosted SonarQube CE (26.11, infra's `schnappy-sonarqube/values.yaml` pins the image) at `https://sonar.pmon.dev/` for static analysis and code coverage.

- **Namespace:** `schnappy-infra` (Argo app `schnappy-sonarqube`, platform `helm/schnappy-sonarqube`); its database is its own CNPG cluster `schnappy-sonarqube-pg`, backed up daily to the Pi store
- **Feature-flagged:** `sonarqube.enabled` in Helm (disabled by default); it needs `sonarqube.cnpg.enabled` and `vault.secretsEnabled`
- **Projects:** one per service, plus a `-pr` project where pull requests analyse - declared in infra's `schnappy-sonarqube/values.yaml`.
- **Coverage:**
  - Backend services: JaCoCo → XML report, excludes jOOQ generated code and config/dto/entity from coverage
  - Frontend: `@vitest/coverage-v8` → LCOV report
- **Quality gates:**
  - `Service` (default) — 80% new code coverage, no new bugs/vulnerabilities
  - `Frontend` — 70% new code coverage (assigned to `schnappy-site`)
- **Setup:** nothing by hand. The chart's setup Job (a sync hook running `files/setup.sh`) migrates the database, sets the admin password from Vault, makes the quality gates and the projects, and - when none exists - generates the `ci` analysis token and writes it to Vault (woodpecker-ci's `sonar_token`).
- **CI integration:** Quality gate blocks CI (`sonar.qualitygate.wait=true`); CD runs analysis informational-only (`wait=false`)
- **Secrets:** `SONAR_TOKEN` and `SONAR_HOST_URL` in Forgejo repository secrets
- **Dedicated PostgreSQL:** Separate from app database
- **Key files:** `backend/build.gradle` (sonar config), Helm templates `sonarqube-*.yaml` in platform repo
- **Test:** `task test:sonarqube` (Vagrant integration test)
- **Plans:** `sonarqube-ci-plan.md`, `sonarqube-config-plan.md` (platform repo)

## Future TODOs

- [ ] Alerting (Slack/email)
- [ ] Hyperfoil → Prometheus metrics (pushgateway or custom exporter)
