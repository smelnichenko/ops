# Plan 139: a project onto the software factory by one task

Status: approved 2027-01-01, to be built after it was written down. The first project is masi; the trial
(`schnappy/factory`, the board's project "Factory trial") is removed by the same mechanism.

## Why

Asked for 2027-01-01: a mechanism that puts a new or an existing project onto the factory by one task, through
Ansible, with no sequence of steps repeated by hand; and the trial ended, masi put on the factory in its place. The
trial of plan 138 was set up by hand, step by step, over 2026-12-24 to
2027-01-01: the board's project, its agents, their keys, the automations, the repository link, the bots' rights, the
boxes. None of it can be repeated for a second project without that history.

Decided on the way, 2027-01-01:

- The rule of plan 138 item 5, that a machine merge may put only the test environment in motion, belonged to the
  trial and ended with it. masi's deploy order stays as it is: every push to its `main` goes to test and production.
- Onboarding writes the keys Paca issues into ops's `.env` (point 3 of the approved proposal).

## What a project on the factory is (read from the trial, 2027-01-01)

| Where | What | The trial |
|---|---|---|
| Forgejo | the bots' rights on the repository | factory-bot admin (the Builder's pushes, and the board's connection, which merges), factory-spec write, factory-intake write, factory-review read (Forgejo refuses an approval by a pull request's own author, so the Reviewer is an account of its own) |
| Forgejo | the label that sends a person's pull request to Intake | `paca:intake` |
| Forgejo | Paca's webhook | registered by Paca when the repository is linked (`/api/v1/git/webhooks/<key>`) |
| Forgejo | branch protection of `main` | the repository's own, unchanged: CI's status (`ci/woodpecker/pr/ci`), no required approval - masi has the same |
| Paca | the project | name, description, card prefix (FT); its five statuses (Refinement, Backlog, Todo, In Progress, Done) |
| Paca | four agents, members of the project as Editors | Builder, Reviewer, Spec, Intake: ACP, Claude Code, `claude-opus-5-5`, effort high, 120 minutes a session |
| Paca | each agent's MCP key and bridge token | issued once by Paca; today in `.env` as `PACA_<ROLE>_KEY`, `PACA_<ROLE>_BRIDGE_TOKEN` |
| Paca | the repository link | through the project's connection of factory-bot's token; git settings: runs started by people with write |
| Paca | Intake's trigger | `auto_review` for pull requests by renovate-bot and sm |
| Paca | five automations | a linked pull request goes to the Reviewer; a comment on it asks the Reviewer again; a review decides (an approval merges, changes back to the Builder twice at most); a merge moves the card to Done and hands the card it blocks to Spec; a card moved to Done by hand does the same |
| Boxes | four, one per agent | `agent`, `reviewer`, `spec`, `intake` on aqua: each with its own toll, keys and container; the workspace `/work/factory-trial`, cloned from `schnappy/factory`; each agent's role in its box's CLAUDE.md |
| Forgejo accounts | factory-bot, factory-review, factory-spec, factory-intake | their tokens in `.env` (`FACTORY_*_TOKEN`), one account per role, shared by every project |

## Why four boxes for each project

- Paca's bridge holds one working folder for each agent, for good: every session of the agent starts in it (Paca
  0.24.0, `apps/acp-bridge/internal/runner/runner.go`, `r.workspace`). One agent therefore works on one repository.
- The agents are project-scoped: an agent belongs to one project on the board.
- An agent's key to the board sits in its box's toll, one key for a site. Two agents in one box would act on the board
  with one key.

So each project has its own four agents, and each agent its own box. masi replaces the trial: four boxes before, four
after. A second project after it is four more.

## The mechanism

All in ops, as every other setup is:

- `deploy/ansible/vars/factory.yml`: the projects. For each, its name (the boxes' and keys' names are made from it),
  its repository, its board project's name, description and card prefix, the authors whose pull requests go to Intake.
  Everything the same for every project is there once: the four roles, their Forgejo accounts and rights, the model,
  effort and session limit, the statuses, the automations, the role texts with the project's repository in them.
- `deploy/ansible/playbooks/setup-factory.yml`, `task deploy:factory`: brings every project listed to that state, then
  sets up the boxes (the `agent_box` role, as `task deploy:agent-box` does today). A second run changes nothing.
  `task deploy:factory:check` reads what it would change.
- A project is taken off by the same task: marked `state: absent` in `vars/factory.yml`, in place of a removal
  command with its names typed out (decided 2027-01-01). The entry can stay; a run then finds nothing to take off.

What `task deploy:factory` does for a project, in order:

1. **Forgejo** (its API, as the admin of ops's `.env`): the four accounts get their rights on the repository; the label
   `paca:intake` exists. Nothing else of the repository changes: its branch protection, its CI and its CD stay the
   repository's own.
2. **Paca** (its API, as the board's admin; the password read from the cluster's secret `paca-secrets`, where Paca's
   chart keeps it): the project with its prefix; its statuses; the four agents with their settings, members as Editors;
   the connection of factory-bot's token and the repository linked through it, with Paca's webhook registered; the git
   settings; Intake's trigger; the five automations, made from the trial's definitions with the project's own statuses
   and members put in. An object that exists is compared and corrected, not made again. First the board's Paca's
   Gitea/Forgejo plugin (`com.paca.gitea`), which links the repositories: installed from Paca's marketplace when the
   board lacks it, enabled, and our git server among the hosts it may reach (its manifest's `allowedOutboundDomains`;
   a self-hosted server must be listed there - on production added by hand on 2026-12-28).
3. **Keys**: when it makes an agent - or finds one whose key, bridge token or id is missing from `.env` or names
   another agent - it has Paca issue them and writes them into ops's `.env` (`FACTORY_<PROJECT>_<ROLE>_PACA_KEY`,
   `FACTORY_<PROJECT>_<ROLE>_BRIDGE_TOKEN`, with the agent's id `FACTORY_<PROJECT>_<ROLE>_AGENT_ID` and the board
   project's `FACTORY_<PROJECT>_PROJECT_ID`, which the boxes need: the bridge's agent and the project whose stale
   conversations a box stops; the file keeps its mode 0600; the values never printed, `no_log`). This is the first time
   ops writes `.env`; every other key stays put there by the operator. The boxes read these lines from the file itself
   (`vars/agent-box.yml`): the run that wrote them started with an environment that lacks them.
4. **Boxes**: four for the project, named `<project>-<role>` (masi-builder, masi-reviewer, masi-spec, masi-intake),
   their toll ports given in order of the list, each with the project's workspace `/work/<project>` cloned from its
   repository, its role text, its Forgejo account's token and its keys. The boxes of every project are made from the
   list: `vars/agent-box.yml`'s hand-written boxes go.

What `task deploy:factory` does for a project marked `state: absent`: the board's project deleted (Paca marks it
deleted and keeps its rows); Paca's webhook and the four accounts' rights removed from the repository; its keys removed
from `.env` (every line starting with `FACTORY_<PROJECT>_`); the repository archived when the entry says
`archive_repository: true`, else left as it is; then its four boxes removed (the removal tasks of
`remove-agent-box.yml`, box by box), before the boxes of the projects on the factory are set up, which may take their
toll ports. A project set up before this mechanism - the trial - names its own boxes and keys in its entry (`boxes`,
`env_names`).

## The factory's pause

aqua holds the factory's boxes (about 10.5 GB for masi's four, 2027-01-02) and the Vagrant copy (24.6 GB) only one at a
time. `deploy/ansible/playbooks/factory-pause.yml`:

- `task factory:pause`: Paca's git pause switch on for every project listed (no event of the git server starts an
  agent), then each box's rootless Docker stopped on `agent_hosts` - its container and the agents' bridges with it.
- `task factory:resume`: each box's Docker started, each container seen running (the bridge connects, the start script
  stops and retries the board's conversations left running), then the switch off. `task deploy:factory` resumes too.
- The boxes are stopped and started through a root script the `agent_box` role writes,
  `/usr/local/lib/agent-box/box-docker stop|start|status`, with the host's boxes written into it, and a sudo rule
  (`/etc/sudoers.d/agent-box-pause`) that lets `agent_box_pause_user` (sm on aqua) run exactly that script with those
  three words, without a password: the pause needs no one at the keyboard.
- The copy pauses the factory itself before its VMs start (`_copy:base` before `vagrant up`, `test:copy:ready` before
  a reverted base boots) and resumes it when the copy is dropped (`test:copy:drop`). The copy's VMs stay up between
  runs, so the factory stays paused while they exist.
- A card assigned to an agent while the factory is paused fails on the board: its bridge is away.

## How it is tested

A VM test of its own, `tests/factory/vagrant` (`task test:factory`): a throw-away Forgejo (production's release, behind
a TLS front as `git.test`: the plugin speaks HTTPS only, and trusts the test's CA) and a throw-away Paca of production's
release (its API with PostgreSQL, Valkey and its object store, as Paca's own compose files run it, the plugin
installed from the marketplace) in containers in the VM, a test repository on that Forgejo, and `setup-factory.yml`
run against them with a `.env` of the test's: every object made, a second run with no change, an object changed by
hand on each side and corrected, a key removed from `.env` and issued again (the one before it refused), check mode
on a second project making nothing, then the removal - refused while the project is listed - and nothing of the
project left on either. The boxes made from the projects are the `agent_box` role's, tested by `task test:agent-box`
(plan 138). No step is tried first on the real board or the real Forgejo. The pause: `task test:factory` turns the
board's switch on (a second pause changes nothing) and off; `task test:agent-box` stops and starts both test boxes'
Docker through the script as a user of its own, whose bridges go and come back, and whom the rule gives nothing else.

## The move to masi

1. masi listed in `vars/factory.yml`: repository `schnappy/masi`, prefix MASI, Intake for renovate-bot and sm (as the
   trial had).
2. The trial in `vars/factory.yml` too, marked `state: absent`: its board "Factory trial", its boxes `agent`,
   `reviewer`, `spec`, `intake`, its keys (`PACA_*`), `schnappy/factory` archived (read-only, not deleted).
3. One `task deploy:factory`: the trial off - its boxes first, as masi's take their toll ports -, then masi's board,
   agents, keys and boxes.
4. Plan 138 updated: the factory works on masi.
5. A first small card on masi's board.

Known before it starts:

- The agents read masi's own `CLAUDE.md` (Claude Code loads the repository's file), so masi's rules are theirs.
- Spec writes OpenSpec changes into the repository; masi has no `openspec/` folder yet. Spec's role says to run
  `openspec init` on its branch when there is none.
- The operator's and this session's pull requests on masi (account sm) go to Intake and the Reviewer, as on the trial.
- Renovate merges some of masi's pull requests itself (the preset's automerge); those may merge before the Reviewer
  has read them.
- agentmemory is one memory for every agent: the trial's memories stay in it, and masi's agents recall them too.

## Order of the work

1. This plan.
2. The playbooks, the vars file and the tasks; the VM test extended; `ops-precheck` and the test green.
3. The move to masi (above).
