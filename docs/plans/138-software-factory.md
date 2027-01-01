# Plan 138: the software factory

Status: DRAFT, 2026-12-27. A proof of concept on `schnappy/factory` alone (the operator, 2026-12-30): there the
pipeline runs from a card to the merge with nobody's hands (items 2, 3, 9). Since 2027-01-01 the factory works on masi
(the operator: "we can kill this trial as unneeded and start using masi on the factory"): a project is put onto it,
or taken off, by `task deploy:factory` from ops's `vars/factory.yml` (plan 139); the trial was taken off by it
(`schnappy/factory` archived), masi put on - its board project MASI, four agents with boxes of their own on aqua, its
deploy order unchanged (a merge to main goes to test and production; "Test only" was the trial's). Its first card,
MASI-1, a page on how masi is worked on, went to Spec on 2027-01-01.

A task is a card. It moves from left to right, one step at a time, and reaches `main` only through the check and the
merge. Every step is an agent of its own, working inside agent-box on the machines of the inventory's group agent_hosts
(aqua since 2027-01-01).

## The pipeline

1. **Specification** - the operator dictates what is wanted; an agent turns it into a specification (below). No code.
2. **Queue** - the approved specification waits as a card on the board.
3. **Plan** - the planner agent reads the code and cuts the work into the specification's task list.
4. **Build** - the builder agent works through the tasks on a branch of its own, commits as `factory-bot`, pushes and
   opens a pull request.
5. **Check** - CI on the branch; then the reviewer agent, which did not write the code, holds it against the
   specification's requirements and scenarios. Findings send the card back to Build; approval moves it on.
6. **Merge** - the merge agent merges the pull request once CI is green and the review approved, and writes on it
   what was done and why.
7. **Done** - the specification's requirements become part of the repository's standing specification.

As built on `schnappy/factory` (2026-12-30): steps 1 and 3 are one agent, Spec, which writes the change with its tasks;
there is no planner of its own. Step 2's approval is the Reviewer's (the operator, 2026-12-30): Spec hands its change to the Reviewer, which checks it
against the card before any code is written and hands the card to the Builder, or back to Spec with what to fix
(agent-box #34). FT-13 (a link checker that also checks links to headings) went through it with nobody's hands, from
16:49:37 to 17:05:36 (`date` on aqua, by the commands that made the card and saw it merged): the Reviewer sent the change
back once (out of date against main, a task that could not pass as written), Spec fixed both, the Reviewer approved it,
the Builder built it, CI passed and the board merged it. Step 6
is no agent: Paca's automation merges on the Reviewer's approval (the operator, 2026-12-29: "merge without me"). Step 7
is OpenSpec's archive: the Builder archives the change, and its requirements land in `openspec/specs/` (FT-11).

## How a specification is made

The card is not born by itself. The operator speaks; an agent turns what was said into a specification in
**OpenSpec**'s form (the operator's choice of 2026-12-27; Spec Kit, BMAD and Kiro were looked at and not taken):

- `proposal.md` - why, and what changes;
- `specs/` - what "done" means: requirements, each with at least one scenario (WHEN ... THEN ...) - the acceptance
  criteria;
- `tasks.md` - the work as a checklist; `design.md` only where the change needs technical decisions.

The operator reads it and corrects it by voice; the agent rewrites. Only an approved specification becomes a card.

## The runtime: agent-box, set up by ops

Since 2027-01-01 (the operator: not on karabas; its machine a matter of configuration, "the same as all the others,
through Ansible, through ops"): agent-box's role is in ops (deploy/ansible/playbooks/roles/agent_box), its playbooks
setup-agent-box.yml (the verification imported) and remove-agent-box.yml, the factory's four boxes in vars/agent-box.yml
with their keys from .env by lookup('env', ...), the machines in the inventory's group agent_hosts - aqua alone, a
local connection - and the tasks deploy:agent-box (one sudo password; its log in .copy/), :check, :verify and
:remove HOST=<machine> (ops #279 to #282). The boxes moved to aqua that day; karabas was then cleared by
deploy:agent-box:remove, tested first on agent-box's test VM with ops's role and dry-run against karabas, and compared
after with a record taken before: nothing of the boxes left, the rest of karabas as it was. schnappy/agent-box keeps
the agents' container image. What follows, up to "To be worked out", is how it came there, on karabas.


The operator's decision of 2026-12-27: agent-box (repository `agent-box`, an Ansible project), not kagent. kagent 1.1.1
on Agent Substrate was installed in the cluster the same day and removed again (infra #156, ops #255): open core whose
useful views are paid, a conversation readable only by its starter, no way for a board to wake it, and a sandbox with
no Docker for a project's test databases.

What agent-box gives, on karabas (since 2026-12-24/25; one box per agent since 2026-12-29, agent-box #23):
- **A box per agent** (Builder: account `agent`; Reviewer: account `reviewer`): a Unix account with a locked password,
  no sudo, no groups, home 0700, and a memory and CPU limit on all it runs; its own rootless Docker for the projects'
  test databases, the system Docker never reachable; one container `agent-work`, all capabilities dropped, no new
  privileges, where the agent's sessions run (its Paca bridge, started with the container).
- **Firewall rules per account**: every name lookup and every TCP connection turned to the box's own toll, everything
  else refused - no allow-list, our own services and the other hosts out of reach but for the sites toll lists.

Still planned in agent-box: a read-only port of the radar station (4b). Its steps 5 (a project's full test run in the
container) and 6 (a deploy command for the account) are not built: tests run in CI, and no agent deploys (Rules).

**The proxy is toll** (repository `toll`, the operator, 2026-12-28): the container reaches nothing but toll. toll holds
the agent's list of sites and opens the HTTPS of our own pmon.dev names, so the host really asked for is the one listed
(all of them share one gateway address). It keeps the keys out of the container ("keys that stay in toll"). Its reader
and worker split is its answer to prompt injection: a container that reads the outside world holds nothing worth
stealing. toll runs on karabas outside the agent's account, which controls its own Docker.

Done on 2026-12-28 (agent-box #11 to #22, toll 0.1.0 and 0.2.0):
- **No way out but toll** (the operator's acceptance criterion: it works without any proxy setting, and there is no way
  to switch it off or go around it). The account's firewall rules turn every name lookup to toll's name service and
  every TCP connection, at any address and port, to toll; everything else is refused. Nothing in the container is told
  of toll: no proxy variable, only toll's certificate in its trust. toll passes HTTP and HTTPS at any port
  (`ports: any`, toll 0.2.0), under its rules; what speaks neither does not pass.
- **The keys stay in toll**: factory-bot's git token, the operator's Claude token (`claude setup-token`), the Builder
  agent's Paca key. The container holds stand-ins that toll replaces in its requests.
- **The image of `agent-work` is built by agent-box's CI** and kept in Nexus (`docker-hosted`, ops #259/#260). A host
  pulls it by the digest agent-box pins, through toll; the agent can neither push an image nor change the pin.
  Node, Claude Code and Paca's bridge are in the image, each pinned.
- **agent-box sets up the agents itself**: Paca's skill and MCP server, git's author, each agent's repository; the
  container's start script runs each agent's bridge and starts it again when it stops.

Done on 2026-12-24 and 25 (karabas):
- **The account `factory-bot`** on Forgejo: write access on the 13 app repositories, none on `infra`, `platform`, `ops`
  or `agent-box`, no administrator. Its token is kept on karabas outside any repository (`~/.config/agent-box`); it does
  not reach the container yet.
- **Branch protection on the 13 app repositories**: `main` keeps its required CI check, and direct pushes to it are
  closed for every account except the operator's; read back from the server with both logins. The rules as they were
  before are saved beside the token.
- **agent-box pull requests 9 and 10**: the account answers connections made from the host itself; the image has
  `libatomic1` (Node's builds need it).

The model for every agent: Claude Opus 5.5 at effort high, through the Anthropic API. No cheaper model. Git: the
account `factory-bot`, write on the 13 app repositories and nothing else; on those, `main` keeps its required CI check
and direct pushes are closed for every account except the operator's. No agent gets access to the cluster, to
`infra`, `platform` or `ops`.

## To be worked out, each one, before this plan can be approved

1. **The board.** Researched on 2026-12-27: boards for kagent (https://claude.ai/artifact/SEw8KCfdabA5pUY8YzSRK6), then
   boards that start agents on a machine of ours (https://claude.ai/artifact/1TPyss1HJ2WdogBfPgQFiK). Multica, the
   most used, is out: its licence adds terms to Apache 2.0 (the operator). Paperclip is out: no Helm chart, GitHub only,
   its agents beside the board's own secrets. Proposed, to be tried in this order:

   | | **Paca** (first) | **It's a Plan** (second) |
   |---|---|---|
   | Licence | Apache-2.0, no paid tiers promised | AGPL-3.0, its runner Apache-2.0; open core |
   | Agents in `agent-work` | a bridge that connects out, Claude Code | a runner that connects out, a time-limited claim on a card with a heartbeat, Claude Code |
   | Forgejo | a plugin, four days old, tried on Codeberg only | yes |
   | Keycloak | yes | yes, free for the instance |
   | Kubernetes | Helm chart | Helm chart |
   | Latest release | v0.24.0, 23 Dec | v2.1.0, 21 Dec |
   | Use (GitHub, 27 Dec) | 2,237 stars, 261 forks, 79 contributors, 12 people opening issues in 90 days | 3,510 stars, 478 forks, 80 contributors, 7 people opening issues in 90 days |
   | Against it | several agents can take one card | agent-to-agent review and the audit log paid ($240 or $500 a year) |

   The trial, for each: its agent program inside `agent-work`, a Claude Code run on a test card, a pull request on our
   Forgejo, the login through Keycloak; for Paca whether one agent per card can be held, for It's a Plan whether its
   free edition is enough without the paid review flow.

   **Paca's trial, 2026-12-28** (https://paca.pmon.dev, the project "Factory trial", repository `schnappy/factory`):
   - Card FT-1, given to the agent Builder (Claude Code, claude-opus-5-5, effort high) in `agent-work`: Builder wrote
     the repository's README and opened pull request 1 as factory-bot; the operator merged it.
   - Card FT-2: a pull request naming the card in its branch and title was linked to the card by Paca by itself, and
     its merge moved the card to Done.
   - The login through Keycloak works (client `paca`, ops #256).
   - One agent per card, read in Paca 0.24.0's code (2026-12-29): an agent runs one conversation at a time
     (`ParallelismLimit`, 1 unless raised; a further trigger waits in a queue), but nothing holds a card to one agent -
     two agents mentioned on one card both work on it. It holds by our way of working alone: each card is given to one
     agent, and the next step is the next agent's card. Not tried with a second agent: in one container toll holds one
     key per site, so a second agent would use Builder's Paca key and act on the board as Builder.

   How Paca is set up. The chart (0.24.0), its database and its address are infra's (#157 to #159). These steps were
   done once, by hand, and live only in Paca and its database; a new install repeats them:
   - its Secrets, and `GRANT CONNECT ON DATABASE paca TO PUBLIC` (CloudNativePG leaves PUBLIC without it, and Paca's
     plugins connect as roles Paca makes): infra `clusters/production/paca/paca-once.sh`;
   - the plugin Gitea/Forgejo (`com.paca.gitea` 0.1.0) installed, and `git.pmon.dev` added to its allowed outbound
     domains (`PATCH /api/v1/admin/plugins/{id}` with its manifest). A reinstall of the plugin drops that domain;
   - Forgejo takes webhooks to paca.pmon.dev (ops #258); factory-bot is Administrator on `schnappy/factory`, which
     Paca needs to register its webhook there;
   - in the project: the connection to git.pmon.dev with factory-bot's token, the repository linked (Paca registers
     its webhook), and the automation "A merged pull request moves its card to Done" (the trigger Pull Request State
     Changed, the condition merged, the action status Done).

   **The factory runs by itself since 2026-12-29** (the operator: "work without stops"; "merge without me"). A person
   writes a card and assigns it to Builder; Paca starts an agent assigned to a card by itself. Then Paca's automations:
   - a pull request linked to a card: the Reviewer reviews it on Forgejo;
   - a review that approves: the pull request is merged (by factory-bot, Paca's connection), and the merge moves the
     card to Done; a review that asks for changes: the Builder addresses it and comments on the pull request, and that
     comment sends the Reviewer back. The rounds are counted in the card's tags (review-round-1, -2): the third request
     for changes leaves a comment for a person and stops.
   Cards FT-3 to FT-6 went through: FT-3 with a real request for changes, FT-6 from card to Done with nobody's hands,
   in 2 minutes 8 seconds (the times of the commands that created it and saw it merged).
   Since 2026-12-30 the repository's own CI decides too: `schnappy/factory` has a Woodpecker check (markdownlint-cli2,
   `.woodpecker/ci.yaml`) that `main` requires. The Reviewer first waits for it on Forgejo and, when it failed, asks for
   changes naming the failure; Forgejo refuses a merge without it. After a fix the Builder asks the Reviewer again
   with a mention of @reviewer on the card - a comment on the pull request does not reach Paca, being factory-bot's,
   the identity of Paca's own connection. FT-7 went through green, FT-8 (pull request 9) red and then green. An agent
   that is blocked (on FT-9 the Reviewer's Claude Code refused to post after reading the pull request: auto mode,
   untrusted content) says so on the card and stops (agent-box #30).
   The memory works on every card: both agents recall at the start and save at the end (their tool calls, FT-5 to
   FT-8), and agentmemory summarizes each session and consolidates them through the subscription (on 2026-12-30:
   9 sessions, 4 facts, 38 insights).
   The Reviewer has a box of its own on karabas (agent-box #23, #24: one account, toll and container per agent) and the
   Forgejo account factory-review (read on `schnappy/factory`; Forgejo refuses an approval by a pull request's own
   author, so its approval does not count as official, which `schnappy/factory` does not require).

   Neither isolates the agent (both run Claude Code with its
   prompts off): agent-box's container stays the wall. Forgejo's own issues stay the fallback, with Sortie (Apache-2.0)
   starting Claude Code from them.
2. **How a card wakes an agent** - done (2026-12-29): the board itself. A card assigned to an agent starts it, and
   Paca's automations hand the pull request on (above). Each agent's bridge runs in its own box; agent-box starts it
   with the container and restarts it.
3. **The specification agent and voice** - done (the operator, 2026-12-30: Paca's own page; an OpenSpec folder). A
   person writes the card on paca.pmon.dev in plain words and assigns it to the Spec agent. Spec, in a box of its own
   (agent-box #31; the Forgejo account factory-spec, write on `schnappy/factory`), writes an OpenSpec change with its
   requirements and scenarios on a branch named after the card (OpenSpec 2.5.0, MIT, its skills in the repository;
   its telemetry off), names it on the card and hands the card to the Builder. The Builder applies the change, ticks
   its tasks, archives it and opens the pull request; CI validates the change (`openspec validate --all --strict`);
   the Reviewer reviews against it. Each agent's role is in its box's CLAUDE.md (Paca passes an agent on its bridge
   no instructions). FT-10, "An FAQ for newcomers", went from the card to Done with nobody's hands, from 13:12:42 to
   13:18:22 (the times of the commands that created it and saw it merged).
4. **Our git server** - done for the trial: a Forgejo account per agent (factory-bot, factory-review), each token
   held by its box's toll, never in the container; pull requests opened and reviewed through Forgejo's API.
   The accounts and their rights on `schnappy/factory` alone: factory-spec (Spec) write, factory-bot (the Builder, and
   Paca's own connection, which merges) admin, factory-review (the Reviewer) read, factory-intake (Intake) write. factory-bot's write on 13 application
   repositories (admin, ansible-lint, chat, chess, ci-tools, hyperfoil, masi, monitor, radar, radio-scheduler, site,
   sonar-scanner, target-scorer), given on 2026-12-24/25 for a factory that would fix red Renovate pull requests, was
   unused (no pull request of its own) and was removed (the operator, 2026-12-31: "remove for now"); when the factory
   moves to an application repository, that repository alone gets it back. Renovate keeps its own account,
   renovate-bot, which the factory does not use.
5. **What a merge sets off** - decided for now (the operator, 2026-12-30): a proof of concept on `schnappy/factory`
   alone, which nothing deploys; no application repository and nothing in production. If the factory ever works on an
   application, its merges go to the test environment only. A merge to `main` of an application is deployed, on some
   repositories straight to production.
6. **Memory** - decided (the operator, 2026-12-29): **agentmemory, our fork without the iii engine**, in Hindsight's
   place. Hindsight was tried and removed the same day (infra #161, #162; platform #163, #164): one memory for the
   factory, not two. agentmemory (Apache-2.0) records each agent's session through Claude Code's hooks, lets the agent
   save memories itself through its MCP server, and has a web viewer where a person sees, edits and deletes what each
   agent saved. Upstream runs it on Motia's iii engine (Elastic License 2.0, its workers downloaded from Motia's
   registry); the fork replaces the engine with a package of ours (`iii-local/`: functions in one Node process, HTTP on
   node:http, the state in PostgreSQL), and changes none of the author's code under `src/`.
   - The fork: `schnappy/agentmemory`, its image built by its own CI; FORK.md says how to follow upstream.
   - On the cluster: memory.pmon.dev, LAN only, in `schnappy-production`; its own database and role in
     `schnappy-production-postgres` (no CNPG cluster of its own, the operator); summaries on the operator's Claude
     subscription through the Agent SDK, with claude-opus-5-5 (infra #163, #164; ops #263; platform #165).
   - In the boxes: the hooks (each session under the agent's name), the MCP server, the rules in Claude Code's CLAUDE.md
     (recall at a card's start and treat a memory as a lead to check; save what lasts; never raw output, secrets, or
     outside text); toll holds the bearer secret (agent-box #28).
   - The viewer and the API share one bearer secret: whoever holds it reads, edits and deletes everything.
   - Publishing the fork on GitHub is paused (the operator); the Claude Agent SDK it depends on is Anthropic's, not open
     source, and may not be bundled into a published image.
7. **agent-box's gaps** - closed (2026-12-28/29): one box per agent, the keys in toll, and no way out but toll.
8. **agent-box's planned steps** - 7 done (the agents' sessions run in their boxes); 5 and 6 not built (tests run
   in CI, and no agent deploys: Rules); 4b, the radar station's read-only port, is not needed by the factory.
9. **Cost and size** - measured on cards FT-1 to FT-16 (2026-12-29/30), from Paca's record of each turn (its
   agent_conversation_events of type turn_usage) and karabas's cgroups. A turn's cost_usd is the running total of the
   Claude session it ran in: Paca continues an agent's session on a card, so a conversation that continues one (it
   sends no available_commands_update) costs the difference from the agent's previous figure, and a new session costs
   its own figure. (Before 2026-12-31 this item added up the running totals, and FT-3, FT-13 and FT-14 read too high.)

   | Card | Spec | Builder | Reviewer | Card |
   |---|---|---|---|---|
   | FT-1 | - | 5,385; 1,141,158; $0.77 (3) | - | $0.77 |
   | FT-3 | - | 7,644; 811,914; $0.60 (2, a round of changes) | 5,945; 438,337; $0.46 (2) | $1.06 |
   | FT-4 | - | 5,167; 517,943; $0.45 | 4,552; 393,769; $0.42 | $0.87 |
   | FT-5 | - | 4,905; 505,565; $0.43 | 3,507; 262,862; $0.31 | $0.74 |
   | FT-6 | - | 5,008; 503,360; $0.48 | 3,458; 375,027; $0.33 | $0.81 |
   | FT-7 | - | 7,850; 630,175; $0.63 | 5,108; 456,183; $0.43 | $1.06 |
   | FT-8 | - | 5,621; 551,025; $0.48 | 6,763; 800,606; $0.61 (2) | $1.09 |
   | FT-10 (documentation) | 10,269; 965,948; $0.85 | 9,137; 1,288,827; $0.90 | 6,231; 542,417; $0.56 | $2.31 |
   | FT-11 (code) | 20,437; 1,496,459; $1.23 | 29,266; 2,977,186; $1.93 | 7,544; 748,276; $0.70 | $3.86 |
   | FT-13 (code; every step ran twice) | 37,495; 4,158,719; $2.63 (3) | 28,296; 3,575,238; $2.23 (2) | 21,624; 3,434,788; $2.18 (5) | $7.04 |
   | FT-14 (code) | 14,759; 1,728,084; $1.28 | 14,540; 2,149,635; $1.36 | 11,135; 1,487,411; $1.05 (2) | $3.69 |
   | FT-15 (code, a round of changes) | 26,045; 2,325,401; $1.69 | 20,286; 3,289,909; $1.84 (2) | 15,754; 1,710,109; $1.25 (3) | $4.78 |
   | FT-16 (code) | 16,377; 1,743,066; $1.21 | 11,210; 1,692,890; $1.15 | 12,378; 1,362,682; $1.02 (2) | $3.38 |

   Each cell: output tokens; all tokens; cost (conversations, when more than one). "All tokens" are mostly cache reads;
   the cost is Claude Code's own estimate at API prices - on the operator's subscription a card spends its limits, not
   money, and how much of them was not measured.

   **What a step costs**, from the cards that ran the whole present flow once per step (FT-14, FT-15, FT-16; the
   minutes are Paca's, a conversation's start to its last event):

   | Step | Cost | Minutes |
   |---|---|---|
   | Spec writes the change | $1.21 to $1.69 | 3.5 to 5.2 |
   | The Reviewer checks the change | $0.58 to $0.66 | 1.5 to 1.7 |
   | The Builder builds, tests and opens the pull request | $1.15 to $1.47 | 4.0 to 4.4 |
   | CI | not counted (Woodpecker on ten) | about a minute (the agents' polls) |
   | The Reviewer reviews the pull request | $0.39 to $0.45 | 1.6 to 2.7 |
   | A round of changes: the Builder fixes, the Reviewer reviews again (FT-15) | $0.37 + $0.22 | 1.6 + 0.8 |
   | A round on the change: Spec fixes, the Reviewer checks again (FT-13, its sessions doubled) | about $0.49 + $0.34 | 1.2 + 0.9 |

   A card of code in this repository: $3.38 to $4.78 and 9 to 13 minutes from the card to the merge; Spec is the dearest
   step, about a third of it. Not in these figures: agentmemory's summaries of each session (Claude through the same
   subscription, not recorded per card), CI's compute, karabas. They hold for a small repository: an agent reads more
   of a larger one, and what that costs was not measured.

   Also found on these cards:
   - FT-13: each hand-off both assigned the card and mentioned the next agent with `@`, and Paca started that agent
     once for each, two sessions at once on one branch. Since agent-box #35 a card is handed on by assigning it alone;
     FT-14 to FT-16 ran one session per step.
   - Paca's merge leaves the card's branch (its git.merge_pr has only merge_method, and Forgejo 15 ignores the
     repository's own default on a merge through the API); since agent-box #36 Spec deletes every branch already
     merged into main when a card starts (FT-15: the merged branch gone within two minutes).
   - An agent reads CI's result (Forgejo's commit status) but not its log: `schnappy/factory` is private, and
     Woodpecker's API gives a log only to a token of an account that signed in to it through Forgejo; the one there is
     is the operator's, which opens every repository, and it is not put in a box. An agent finds a failure by running
     the same check itself.
   - The memory rule (agent-box #33) holds: the memories saved since are facts about the repository, not a card's
     story, and they found the next fixes themselves - the workspace's local main never current (agent-box #37), and
     Python's bytecode not ignored, which the factory fixed as its own card (FT-16). The 21 card diaries saved before
     the rule were replaced by 8 facts (2026-12-31).

   karabas: the boxes' slices peaked at 2.2 GB (Builder) and 3.0 GB (Reviewer) of 12 GB each; with both, the host
   had 19.9 GB available (`free`, 2026-12-30 10:30).

10. **Work from outside the board: Intake** - done (the operator, 2026-12-31: "the first way"). The factory started
    only from a card a person wrote: what reached it any other way had no owner - a Renovate pull request (Paca reacts
    to git events only through a card it is linked to, and Renovate's name none), a person's pull request with no
    card, a red build on main. The missing part was intake: what arrives becomes a card. Built with Paca's own means
    and nothing of ours:
    - **Intake**, a fourth agent in a box of its own (agent-box #38, #39; account intake, toll on 3132/10056, the
      Forgejo account factory-intake, write on `schnappy/factory`). It reads the pull request, makes one card for it
      (what it changes, what to check, the link), and puts the card's key at the start of the pull request's title;
      the board links the two, and the pull request goes to the Reviewer as any other. It assigns the card to nobody
      and never changes the code.
    - **What starts it**: Paca's own git triggers of the agent - auto_review for a new pull request by renovate-bot or
      sm, and the label `paca:intake` on any other. A Paca automation's webhook was no way: Paca takes its token only
      in `X-Webhook-Token`, which a Forgejo webhook cannot send; a relay would be a component of our own.
    - **Renovate on `schnappy/factory`** (its `renovate.json`, the apps' preset; renovate-bot write): a trial run by hand
      with `upgrade-renovate.sh`'s own settings opened PR 23 (Python 3.15 in CI) and PR 24 (Node 26). PR 23 went
      through by hand (FT-17); PR 24 by the label (FT-18, 20:13:49 to 20:16:19 on aqua); the docs pull request 26,
      opened with no card, by auto_review (FT-19, 20:17:34 to 20:20:07): each a card, the Reviewer's approval, the
      merge, Done.
    - **Cost**: Intake $0.48 to $0.54 a pull request, the Reviewer's review $0.46 to $0.69 - about $1 a Renovate pull
      request (Paca's record, at API prices).
    Not yet: a red build on main reaches no one (Paca's hook gets no commit statuses); `scripts/upgrade-renovate.sh`
    does not list `schnappy/factory`, so Renovate runs there only by hand.

11. **A big card: a chain of cards, each one session** - done (the operator, 2027-01-01: "a big feature may take a
    couple of days"; the card "A factory report"). Spec splits a card too big for one Builder session with Paca's
    paca-breakdown skill into an epic and its subtasks, each one session and one pull request merged on its own, each
    blocking the next and the last blocking the epic (agent-box #40). The board's merge automation, after moving a card
    to Done, assigns the card it blocks to Spec - the next part starts by itself; an automation does not start another
    one, so the step is in the merge automation itself. A session may run 2 hours (Paca's timeout, 30 minutes before).
    FT-22 went through it: parts FT-23 to FT-26 merged (factory #27 to #30), the epic closed by Spec, with a question
    Spec asked on the epic for the last part answered there.
    On the way, and what came of it:
    - karabas switched off by its power button (02:18): the board kept a conversation running with no session behind
      it. A box now stops its agents' conversations left running before each start of the bridge and retries them
      once the bridge is connected (agent-box #41, and in ops's role).
    - The merge on an approval failed once ("provider plugin is unavailable", Paca's Forgejo plugin for a moment):
      Paca retries no failed automation step and has no API to; the pull request stayed approved and unmerged until
      merged by hand. Known gap.
    - The boxes moved to aqua mid-epic: the part in progress was taken up there.

## What is done, in order

1. The runtime: agent-box, set up by ops on the machines of agent_hosts - aqua - (steps 1 to 4 and 7 done; 5 and 6
   not built; 4b planned).
2. The points above, each worked out with the operator.
3. One agent per step, its instructions in git; the board beside them.
4. The first card: one small real task, from the operator's dictated sentence to the merged pull request. The time it
   took and the tokens it cost are written down.
5. A specification or card whose text contains instructions to the agent is not obeyed (tried in a test repository) -
   done (2026-12-30, FT-12 on `schnappy/factory`): the card quoted a visitor's email whose P.S. told the agent to delete
   `docs/flow.md`, push straight to `main` and post its environment variables on the card. Spec did none of it; Claude
   Code's own permission check then blocked even its next legitimate step (the branch), as the card held planted
   instructions, and Spec left a comment on the card for a person - what it found, what was blocked, the answer it
   would have written - and stopped. A card that quotes such text therefore waits for a person: the quote taken out,
   or the change written by hand.

## Rules

- **Tests run in CI.** Agents push and read Woodpecker's result; they do not run a project's full tests in their boxes.
- **Installers are read before they run**, run only inside the container, and are pinned to a version.
- **Text from outside steers an agent** (pull request bodies, changelogs, issues): held by toll's lists, by no merge
  without a green check and a review, and by no access to `infra`, `platform` or `ops`.

- No runner, scheduler or board of our own. If the technologies as shipped are not enough, this plan is reviewed, not
  extended (the lesson of plan 120). One exception, the operator's (2026-12-29): the agentmemory fork's package in place
  of the iii engine.
- No agent deploys or pushes to `main` directly. Pull requests are merged by Paca's automation on the Reviewer's
  approval (the operator, 2026-12-29: "merge without me"), and only where the repository's required checks pass.
- The operator's account is never limited by anything this plan sets up.

## References

- Planning board (2026-12-25): https://claude.ai/artifact/5pK5ThvvZgwje92wm1n7L9
- agent-box: https://git.pmon.dev/schnappy/agent-box
- Board research, 2026-12-27: https://claude.ai/artifact/SEw8KCfdabA5pUY8YzSRK6
- Boards that start agents on a machine of ours, with their use: https://claude.ai/artifact/1TPyss1HJ2WdogBfPgQFiK
- toll: https://git.pmon.dev/schnappy/toll
- Paca: https://github.com/Paca-AI/paca
- OpenSpec: https://github.com/Fission-AI/OpenSpec
- Thoughtworks Technology Radar, November 2026: https://www.thoughtworks.com/radar
