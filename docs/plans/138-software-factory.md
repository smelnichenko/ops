# Plan 138: the software factory

Status: DRAFT, 2026-12-27. The runtime is agent-box on karabas, partly built; of the pipeline nothing is built yet.

A task is a card. It moves from left to right, one step at a time, and reaches `main` only through the check and the
merge. Every step is an agent of its own, working on karabas inside agent-box.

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

## How a specification is made

The card is not born by itself. The operator speaks; an agent turns what was said into a specification in
**OpenSpec**'s form (the operator's choice of 2026-12-27; Spec Kit, BMAD and Kiro were looked at and not taken):

- `proposal.md` - why, and what changes;
- `specs/` - what "done" means: requirements, each with at least one scenario (WHEN ... THEN ...) - the acceptance
  criteria;
- `tasks.md` - the work as a checklist; `design.md` only where the change needs technical decisions.

The operator reads it and corrects it by voice; the agent rewrites. Only an approved specification becomes a card.

## The runtime: agent-box on karabas

The operator's decision of 2026-12-27: agent-box (repository `agent-box`, an Ansible project), not kagent. kagent 1.1.1
on Agent Substrate was installed in the cluster the same day and removed again (infra #156, ops #255): open core whose
useful views are paid, a conversation readable only by its starter, no way for a board to wake it, and a sandbox with
no Docker for a project's test databases.

What agent-box gives, on karabas since 2026-12-24/25:
- **The Unix account `agent`**: locked password, no sudo, no groups, home 0700; a memory and CPU limit on all it runs.
- **Its own rootless Docker**, for the projects' test databases; the system Docker never reachable.
- **One container, `agent-work`**, all capabilities dropped, no new privileges, where every project is worked on and
  every agent session runs.
- **Firewall rules for the account**: the private address ranges blocked except an allow-list; our own services and
  the other hosts out of reach.

Still planned in agent-box: a read-only port of the radar station (4b), a project moved in and its full test run timed
there (5), a single deploy command and nothing else (6), the agent sessions moved into the container (7).

What agent-box does not give, against what a per-session sandbox would:
- **One container for every agent and project**: one agent's mess, or one injected prompt, reaches all the others.
- **The git token inside**: an agent can read it and send it anywhere.
- **The internet open**: only the private ranges are closed.

The model for every agent: Claude Opus 5.5 at effort high, through the Anthropic API. No cheaper model. Git: the
account `factory-bot`, write on the 13 app repositories and nothing else; on those, `main` keeps its required CI check
and direct pushes are closed for every account except the operator's. No agent gets access to the cluster, to
`infra`, `platform` or `ops`.

## To be worked out, each one, before this plan can be approved

1. **The board.** Researched on 2026-12-27 (https://claude.ai/artifact/SEw8KCfdabA5pUY8YzSRK6); without kagent a
   board that starts agents itself on a machine of ours fits. Read in depth the same evening:

   | | Multica (proposed) | Paperclip |
   |---|---|---|
   | Agents in `agent-work` | its daemon runs there as an ordinary user, connects out only, drives Claude Code (Opus 5.5 listed) | its server runs there with the agents, or agents reached over SSH (experimental, off by default) |
   | Server | official Helm chart 0.17.4, PostgreSQL | a container image; no Helm chart |
   | Forgejo | each card's pull request and build mirrored, the card moved to Done on merge; the agent opens the pull request itself | none: pull requests and reviews GitHub only |
   | Login | email code or Google; OIDC asked since April, not built | email and password; OIDC asked since April, not built |
   | One agent per card | a run bound to one agent | atomic checkout, a second agent refused |
   | Phone | installable web app | installable web app |
   | Licence, maturity | Apache 2.0 with terms (no reselling or hosting for others, the name kept); 62k stars, 460 contributors, releases most weekdays | MIT; 125k stars, 367 contributors, weekly; 12 security advisories, 5 critical |
   | Against it | Claude Code run with every prompt off; its token readable by the agent | agents beside the board's database and keys; secrets of the server visible to agents |

   Proposed: **Multica**, its server in the cluster, its daemon in `agent-work` on karabas. To settle with it: the
   login (email codes through our mail, or Keycloak in front), the agent's Forgejo tool for pull requests, and that its
   token is useless outside the board. Forgejo's own issues and Vikunja stay the fallbacks.
2. **How a card wakes an agent**: with Multica, assigning a card to an agent starts a run on the daemon in
   `agent-work`; the agent sets the card in progress, then in review, and the next step is the next agent's card.
   Never a runner of our own.
3. **The specification agent and voice**: where the operator speaks (the board's page, the phone), and how the
   approved specification lands in the repository and on the board.
4. **Our git server**: a git token per agent, and how it is kept from being read and sent anywhere when it sits in
   the container; pull requests opened and CI read through Forgejo's API.
5. **What a merge sets off.** A merge to `main` is deployed, on some repositories straight to production. What the
   merge agent merges goes live.
6. **Memory** - decided (the operator, 2026-12-27): **Hindsight**. Claude Code shares nothing between its
   sessions. Proposed shape:
   - the memory of one feature: the feature's OpenSpec folder on its branch (what is wanted, the requirements, the
     ticked tasks, the design) plus a notes file there for what was learned on the way - every agent of the feature
     checks out the same branch; and the card's comment thread;
   - what outlives a feature: Hindsight, one memory bank per repository ("how this project builds",
     "why reviews here fail"), reached by every agent through its tool connection.
   To work out: where it runs (the cluster, with an official Helm chart, or karabas), its database (PostgreSQL with
   vector search), its entry in agent-box's firewall allow-list, the model it uses to extract what to keep, and
   whether one bank per repository or also one per feature.
7. **agent-box's gaps** (above): one shared container, the token inside, the internet open - which of them the
   factory needs closed before the first card, and how.
8. **agent-box's planned steps** 4b to 7, finished before the first card.
9. **Cost and size**: tokens per card, measured on the first ones; karabas's memory and CPU under the account's
   limits with several agents at once.

## What is done, in order

1. The runtime: agent-box on karabas (steps 1 to 4 done; 4b to 7 planned).
2. The points above, each worked out with the operator.
3. One agent per step, its instructions in git; the board beside them.
4. The first card: one small real task, from the operator's dictated sentence to the merged pull request. The time it
   took and the tokens it cost are written down.
5. A specification or card whose text contains instructions to the agent is not obeyed (tried in a test repository).

## Rules

- No runner, scheduler or board of our own. If the technologies as shipped are not enough, this plan is reviewed, not
  extended (the lesson of plan 120).
- No agent deploys or pushes to `main` directly. The merge agent merges pull requests, and only those with a green
  required check and the review's approval.
- The operator's account is never limited by anything this plan sets up.

## References

- Planning board (2026-12-25): https://claude.ai/artifact/5pK5ThvvZgwje92wm1n7L9
- agent-box: https://git.pmon.dev/schnappy/agent-box
- Board research, 2026-12-27: https://claude.ai/artifact/SEw8KCfdabA5pUY8YzSRK6
- OpenSpec: https://github.com/Fission-AI/OpenSpec
- Thoughtworks Technology Radar, November 2026: https://www.thoughtworks.com/radar
