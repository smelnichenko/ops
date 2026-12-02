# Plan 136: masi's registry readable from Claude Code (MCP)

Status: written 2026-12-02 at the operator's request, reviewed (architecture pass) and corrected; approved the same
day. Must-haves 1 (masi #292) and 2 (ops #150) done; the first sign-in found Claude Code asking for offline_access, and
the operator chose capped offline tokens (design 3, below; ops: this change); must-have 3 next.

## Why

masi holds the job search: postings, companies, the application packages and which wait for the operator's click, its
sources' health. Today a question about them means the UI, or a Claude session running SQL and kubectl against
production. A Model Context Protocol (MCP) server inside masi gives Claude Code a few typed, read-only tools on that
data instead, under the operator's own login.

## Facts (read 2026-12-02)

- masi: Spring Boot 4.2, Java 25, two pods in production; its API under `/api/masi` behind the gateway (one HTTPRoute,
  no timeouts); every request carries a Keycloak access token that masi validates itself (`GatewayAuthFilter`: issuer
  and JWKS, no audience) and reads identity, roles and the token's client (`azp`, `GatewayUser.clientId`) from; handlers
  guarded by `@RequirePermission` (the operator holds `JOBS`, through the Admins composite with `MANAGE_USERS` and the
  rest). No other service, and not the gateway, checks a token's client or audience.
- The read handlers exist and hold the queries: `JobController` (list, one job), `CompanyController` (list, one
  company), `PackageController` (the page), `SourceController` (list). Lists go through `Paging` (default page 50) and
  `@BoundedList`; `BoundedResultsTest` and `ArchitectureTest` hold every `@RestController` handler to both. Packages
  belong to the caller.
- Keycloak: a new client carries every realm role its user holds unless `fullScopeAllowed` is off. ops'
  `setup-keycloak-clients.yml` ensures realm roles and the Admins composite but creates no client - production's
  clients live in the Keycloak database. The copy runs that playbook; it cannot do a browser sign-in. Sessions: 30 min
  idle, 10 h at most; access tokens 300 s.
- MCP in Java: `org.springframework.ai:mcp-spring-webmvc:2.1.0` (the MCP Java SDK 2.2.0's Spring MVC transports, on
  Spring 7.1 and Jackson 3.1 as Boot 4.2) and `io.modelcontextprotocol.sdk:mcp-json-jackson3:2.2.0`. Its stateless
  transport answers one JSON POST per call and keeps no session (the streamable one keeps sessions in a pod's memory -
  broken across two pods).
- Claude Code: an HTTP MCP server with OAuth sign-in (`claude mcp login`) against a pre-registered client
  (`clientId`, a fixed callback port, redirect `http://localhost:<port>/callback`), its authorization server named by
  `oauth.authServerMetadataUrl`; the token kept and refreshed by Claude Code. Servers added at local scope belong to one
  directory, and that directory's `.claude/settings.local.json` deny rules beat the user-scope allows.

## Design

1. **The server in masi** at `/api/masi/mcp`: one `@Configuration` - the stateless transport, `McpServer.sync` with
   immediate execution (the call runs on the request thread, so masi's permission check and the caller's scoping work)
   - and four tools, thin adapters that call the controllers' own GET handlers in process (the queries, `Paging`, the
   bounds and the guards come with them), the page size the handlers' default (50), none settable:
   - `search_jobs` (text, status, source, page) and `get_job` (id; the posting's text cut to a bound);
   - `list_packages` (state, page): the applications, which wait for a click, which were sent;
   - `sources` (state, page): each source's last run and state, worst first.
   No tool writes, sends or deletes. Companies wait: a job carries its company; recruiters' contacts never go to the
   model.
2. **The guard, in `SecurityConfig`:** `/mcp` requires `JOBS` before the MCP layer (inside it a refusal would come back
   as a 200); every other path refuses a token whose `azp` is `masi-mcp`. Only that one client is named, so `app`,
   k6-smoke and the partner clients are untouched.
3. **The Keycloak client `masi-mcp`**, created and kept by ops' `setup-keycloak-clients.yml` (new tasks: look it up,
   create it, converge it on a re-run, assert it): public, authorization code with PKCE (S256), the one redirect
   `http://localhost:<port>/callback`; `fullScopeAllowed` off and a scope mapping of `JOBS` alone, so its tokens carry
   `JOBS` and nothing else; password grants, implicit flow, the device grant and service accounts off. Offline tokens
   on, capped: Claude Code asks for `offline_access` whenever Keycloak offers it (the first sign-in failed
   `invalid_scope` without it), so the scope is optional (never default) and the client's offline sessions end after 7
   days unused or 30 days at most - its own attributes, which Keycloak 26 applies whether or not the realm limits offline
   sessions (the realm is read, never written: its offline idle must not be the shorter). Proven by Keycloak's example
   tokens for k6-smoke's account: asked for `openid`, roles `[JOBS]`; with `offline_access`, `JOBS` and nothing beyond
   `offline_access` (that imported account holds no `offline_access`); no client role, no other audience.
4. **Claude Code, in a directory of its own** (not user scope: those sessions run shell commands unasked): the server
   added at local scope with `claude mcp add-json` (`clientId: masi-mcp`, the callback port,
   `oauth.authServerMetadataUrl: https://auth.pmon.dev/realms/schnappy/.well-known/openid-configuration`), signed in
   with `claude mcp login masi`; its `.claude/settings.local.json` denies Bash, Edit, Write, NotebookEdit, WebFetch and
   WebSearch and allows `mcp__masi__*`.

## Must-haves

1. **masi PR:** the server, the four tools, the guard. Tests: `tools/list` names the four; each answers from the test
   database as its handler does, paged; no token 401; a token without `JOBS` 403 at `/mcp`; a `masi-mcp` token 403 on
   another endpoint; two calls with no session between them both answer. masi's CI gates as always. Deployed (its CD)
   before the client exists, so no `masi-mcp` token predates the guard.
2. **ops PR:** the client tasks. A copy run (Keycloak on the Pis); check: the client exists as designed, a re-run
   changes nothing.
3. **Production:** the ops run; then on the workstation the sign-in, a token decoded (`azp` `masi-mcp`, roles exactly
   `[JOBS, offline_access]`, its refresh token `typ` `Offline` with `exp - iat` 7 days - the caps' one live proof),
   that token refused by an admin path that needs a permission
   (`/api/admin/users`, 403), and each tool called once with the answer compared with the UI's.

## Could-add later

- More tools (companies, calendar, reports, CV); claude.ai or the phone (a separate decision).

## The way back

The client `enabled: false` through the same playbook (tokens already issued live up to 300 s; its offline sessions end
with it), and `claude mcp remove masi`. The endpoint without a `masi-mcp` token is one more `JOBS` read of data the site
already reads.

## Risks

- **Untrusted text in the session.** Postings, company names and sources' errors are written by anyone on the web; a
  tool's answer lands in the Claude session that asked. The control is that session: in its own directory, with shell,
  edits and the web denied, it can read masi and nothing else - steered text has no tool to act with.
- **Keycloak and Claude Code's OAuth together are unproven** (the `resource` parameter, the scopes requested): must-have
  3's sign-in is the proof.
- **A stolen offline token** works for up to 7 days unused, 30 at most (not 30 minutes): it reads masi's four tools and
  nothing else - masi refuses it elsewhere, it carries `JOBS` alone, and no other service gives it more than a login.
  A public client's refresh token is a bearer key: a copy works from any host that reaches auth.pmon.dev and masi, beside
  the real one, and nothing notices the reuse - the caps are the limit. This workstation already holds far stronger
  keys. Revoked at Keycloak only: the user's offline session for `masi-mcp` (its admin console), or `enabled: false`
  through the playbook; `claude mcp logout masi` clears the local copy alone.
