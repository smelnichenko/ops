# Plan 138: Renovate on a schedule, and an agent pipeline for its pull requests

Status: DRAFT 2026-12-25, written at the operator's request from the hand-off of their planning chat of the same day
(stack and pipeline below). Nothing is installed and nothing was run. Decisions the operator has to make are listed at
the end.

## Why

Renovate runs only when someone starts it. Its cluster pull requests were last touched on 3 and 12 December; from
karabas, where the repositories moved on 16 December, it has never run. The operator wants it to run regularly over the
cluster repositories and the app repositories, and wants the work that comes out of it handled by a pipeline of agents
("software factory"), with a human merging.

## Facts (read 2026-12-25)

**Renovate as it is**
- One bot account, `renovate-bot`. Image pinned by digest (`renovate/renovate:45.30.3-full`), `platform=forgejo`,
  started by `scripts/upgrade-renovate.sh`, which reads `RENOVATE_TOKEN` from `ops/.env`.
- Cluster (`infra`, `platform`, `ops`): `task upgrade:check` (read-only) and `task upgrade:renovate`. Preset
  `renovate/upgrade-cycle.json`: 20 units, automerge off, every update waits for approval on the dependency dashboard,
  3 days' release age. A unit is applied by hand: reviewed, proven on the Vagrant copy (`task test:copy:unit`), merged,
  its deploy tasks run, production checked (`scripts/upgrade-verify.sh`).
- Apps (13 repositories): `task upgrade:apps:check`, `task upgrade:apps:run`, `task upgrade:apps:merge`. Preset
  `renovate/apps.json`: patch, pin and digest updates merge themselves on green CI; a repository's other updates come as
  one pull request ("app wave"); majors as their own. Every app repository extends the preset.
- Open Renovate pull requests now: infra 5, platform 3, ops 1, apps 0.

**History that binds this plan**
- 2026-11-16: the Woodpecker cron for Renovate was removed. Its token was `renovate-bot`'s, which can push to `infra`,
  `platform` and `ops`, and every pipeline could mount it.
- 2026-11-29: plan 120's automated upgrade runner, with its review and fix agents, was removed. It applied two
  production units while its own scripts took 111 commits.

**Access today**
- `infra`, `platform` and `ops` have no branch protection. `renovate-bot` is a collaborator on `infra`. A push to
  `infra`'s `main` is deployed to production by Argo CD.
- The app repositories protect `main` with a required status check (`ci/woodpecker/pr/ci`) for merging a pull request,
  but a direct push to `main` is allowed to every account with write access.
- karabas has Docker and `ops/.env`; it has no kubeconfig and no ssh access to the cluster host.
- agent-box (`schnappy/agent-box`) is on karabas: the account `agent`, cgroup limits, rootless Docker, the container
  `agent-work` with all capabilities dropped, and firewall rules that block private address ranges for the account
  except the git server. The agent's sessions do not run in it yet.

**The proposed stack, checked against its documentation**
- Hermes Agent, Kanban: confirmed as the hand-off describes it. The board is a SQLite database
  (`~/.hermes/kanban.db`), states triage, todo, ready, running, blocked, review, done, archived. The dispatcher runs
  inside the gateway process and picks up ready cards every 60 seconds by default. Workers are separate processes that
  use the `kanban_*` tools. A workspace is a temporary directory by default; a git worktree has to be requested. A
  review starts the assigned profile with the bundled `sdlc-review` skill. Cards can be created from the command line
  with an idempotency key, so a script can feed the board.
- Hermes' "completion contract" for pull requests works through the `gh` command and GitHub's API only. On Forgejo a
  card has to be `local-only`: the CI result must be read from Forgejo's commit status API by the worker, and enforced
  by Forgejo's own branch protection.
- Hermes' installer needs no root if `libatomic1` is present; it installs into `$HERMES_HOME`, downloads a pinned `uv`
  and Node, and optionally a browser (`--skip-browser`).
- herdr is a terminal multiplexer for interactive agent sessions (0.9.5). It is the operator's console and not part of
  the automation.
- Not checked, as the hand-off says: whether Hindsight is configured per profile, and whether herdr shows the
  dispatcher's workers.
- From the planning board: the repositories have tests that can be trusted (the operator's answer: yes).

## Principles

1. **Renovate stays a plain scheduled program.** Running it needs no agent and no LLM.
2. **No runner of our own.** The pipeline is Hermes' Kanban, profiles and skills as shipped. Our own code is limited to
   a timer, and one small script that turns Renovate's open pull requests into cards. This is the lesson of plan 120.
3. **A human merges.** No agent merges, deploys, or pushes to `main`.
4. **The bot's token never reaches an agent.** It can change production through `infra`.
5. **Agents run only inside agent-box**, with a git account of their own that has write access to the app repositories
   and nothing else.
6. **Tests run in CI.** Workers push and wait for Woodpecker; they do not run Gradle on karabas (one Gradle build at a
   time there).

## Order of work

### Stage 1: Renovate on a timer (independent of everything below)

- Two systemd user timers of `sm` on karabas: one runs `task upgrade:apps:run`, one runs `task upgrade:renovate`.
  The bot's token stays where it is today, with `sm`.
- They run from a clone of `ops` kept only for this, brought to `origin/main` before each run, so that a session's
  working checkout is never used or changed. Its `.env` holds the two Renovate variables and nothing else.
- A missed run (machine off) is made up at the next start (`Persistent=true`).
- What a run did is in its journal and in each repository's dependency dashboard, as now.
- The unit files and the installer for them live in `ops`, with a test, like the other scripts.

Verified by: one timer-started run for the apps and one for the cluster compared with a hand-started run (same pull
requests opened or refreshed, same log); a run with the git server unreachable ends as failed and the next one works.

### Stage 2: the agent container, finished (agent-box)

What agent-box still lacks for any work in it:
- a project moved in (clone, toolchain through `mise`, the CI path), and how sessions are started in the container.

What it lacks for this pipeline:
- **Firewall (done, agent-box pull request 9):** the account answers connections made from the host itself, so the
  Hermes dashboard is reachable from karabas. New outgoing connections to private ranges stay blocked.
- **Image (done, agent-box pull request 10):** `libatomic1` for Hermes' Node.
- **A second long-running container** from the same image for the Hermes gateway, with the work directory mounted and
  without the Docker socket: workers do not need Docker, because tests run in CI.
- **Secrets in the container:** the pipeline's own git token and an LLM API key, in a file of mode 0600 in the work
  directory. Nothing from `ops/.env`.

### Stage 3: the pipeline, for the app repositories

- **Git account:** a new Forgejo account (`factory-bot`), created by the operator, with write access to the app
  repositories only. It must be a different author than `renovate-bot`: Renovate leaves a branch alone once someone
  else has committed to it, and would overwrite commits that look like its own.
- **Before it gets a token:** direct pushes to `main` are closed on the app repositories, so that write access means
  "may push branches and open pull requests", not "may change `main`".
- **Install:** Hermes into the container's work directory with its installer (read first, version pinned,
  `--skip-browser`); three profiles, planner, builder and reviewer; the gateway with the dispatcher, one worker at a time.
- **Feeding the board:** after each Renovate run for the apps, a script lists Renovate's open pull requests that did
  not merge themselves (CI red, or a minor or major update) and creates one card per pull request, with the pull
  request as idempotency key. The card is the specification: the pull request, what it updates, the CI state, and the
  acceptance criteria (CI green on the branch; no change beyond what the update needs; the breaking changes named from
  the changelog).
- **Flow:** planner (only where an update needs more than one change) → builder (a git worktree of the pull request's
  branch; commits as `factory-bot`; pushes; reads the CI result from Forgejo) → reviewer (did not write the change;
  `sdlc-review`; sends it back or approves) → a comment on the pull request with what was done and why → the card waits
  for the operator, who merges.
- **Memory:** Hindsight in local mode, one bank for this board, so that what was learned about a dependency is known to
  all three profiles. It needs the LLM key for extraction.
- **herdr:** on the operator's own machine; whether it shows the dispatcher's workers is checked on the first card.

Verified by: one real pull request that is red taken through the pipeline to a green branch and a review comment;
the time it took and what it cost in tokens written down; a pull request body that contains instructions is not
obeyed (tried with a test repository).

### Stage 4: the cluster repositories, analysis only

- The timer's `task upgrade:renovate` keeps the dashboards and the approved units' pull requests current.
- For each open unit a card: the agent reads the release notes between the two versions, names the breaking changes,
  checks the unit against the other units' versions (for example Kubernetes, Cilium and Istio), and writes that as a
  comment on the pull request. Its git account has no write access to these repositories; the comment is all it does.
- The proof on the Vagrant copy, the merge, the deploy and the production check stay with the operator, as today. The
  container has no VMs and no cluster access, and gets none.

Verified by: one unit analysed and its comment compared with the operator's own review of the same unit.

## What this plan does not do

- No agent merges or deploys anything.
- No automated proof on the Vagrant copy and no automated apply of a cluster unit (plan 120's runner stays removed).
- No change to Renovate's presets.
- Nothing beyond Renovate's pull requests goes through the pipeline yet.

## Risks

- **Text from outside steers an agent.** Changelogs, release notes and pull request bodies are read by agents that can
  push. Held by: no merge rights, no write access to the cluster repositories, no bot token, the firewall rules, the
  human merge.
- **The installers are third-party scripts** (`curl | bash`). They are read before they run, run only inside the
  container, and their versions are pinned.
- **Hermes' pull-request gate does not work with Forgejo.** The CI gate rests on Forgejo's required status check and
  on the worker reading the commit status.
- **Cost.** Each card spends LLM tokens. Held by: one worker at a time, one card per pull request, Hermes' iteration
  limit; measured on the first cards before the schedule is widened.
- **Growing a tool of our own again.** Held by principle 2: if the timer and the feeding script are not enough, the
  plan is reviewed, not extended.

## State (2026-12-25)

**This plan is a draft. The operator has not reviewed it, and nothing in it is approved.** Nothing of stages 1, 3 and 4
is built, and nothing more is built from this document before the review. The points below are single answers given
while the draft was written and things already done on the git server; they do not approve the plan.

Answered or done:
1. **Order.** The agent container first (agent-box), then the pipeline.
2. **The account `factory-bot`** exists. It is a collaborator with write access on the 13 app repositories of
   `scripts/upgrade-renovate.sh --apps` and has no access to `infra`, `platform`, `ops` or `agent-box`. It is not an
   administrator. Its token is kept on karabas outside any repository and reaches the container through the role.
3. **Branch protection, app repositories.** `main` keeps its required CI check. Direct pushes to `main` are closed for
   every account except `sm`; read back from the server with both logins. The operator's account is never limited by
   anything this plan sets up.
4. **Branch protection, `infra`, `platform`, `ops`.** Left as they are. Not part of this plan.
5. **The radar station's read-only port for the container** is not built.

6. **LLM:** Claude Opus 5.5 (`claude-opus-5-5`) at effort `high`, through the Anthropic API, for the three profiles.
   No cheaper model for any of them. The API key is put into the container by the operator.

Taken as proposed, changeable at any time:
7. **Scope:** Renovate on a schedule, its app pull requests through the pipeline, the cluster units as analysis only.
8. **Schedule:** the presets' own (the app preset expects Mondays).
9. **Hindsight:** one bank for the board.
10. **A blocked card** is shown on the dashboard only.
11. **Stage 1's timers** run under `sm` on karabas.

## References

- Hand-off and board from the planning chat (2026-12-25): https://claude.ai/artifact/5pK5ThvvZgwje92wm1n7L9
- Hermes Kanban: https://hermesagent.com/docs/user-guide/features/kanban
- herdr: https://herdr.dev/docs/
- `docs/renovate-setup.md`, `scripts/upgrade-renovate.sh`, `renovate/apps.json`, `renovate/upgrade-cycle.json`
- Plan 120 (the automated upgrade cycle, removed)
- agent-box: https://git.pmon.dev/schnappy/agent-box
