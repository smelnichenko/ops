# Plan 140: the factory's agents on other machines - `reach`, with radar and pi4 as the pilot

Status: asked for 2027-01-02 by the operator; this is the design they set out in the conversation, written down before it
is built. The pilot: radar on the factory, its agents reaching pi4.

**On hold since 2027-01-02, until the cluster's secret store is replaced.** The operator's rules for any product in the
system (2027-01-02): free of charge, an OSI-approved licence, no Enterprise or other paid edition beside the free one.
HashiCorp Vault and Consul fail them (BSL 1.1, Enterprise editions); the report "Аналоги Teleport цены и лицензии"
(/home/sm/scratch/claude-research/reports/, with the cluster's history weighed) found no Teleport-class product that
passes, and OpenBao (MPL-2.0) as the store to move to. The operator's decisions on the way:

- the agents' ssh certificates come from the cluster's main store, once it is OpenBao - not from Vault, not from a
  separate factory CA on aqua ("completely unacceptable"), and not from plain per-box keys (no expiry);
- ten holds no voter and no unseal shares of the new store;
- so this plan waits for the store's move. Its helper's AppRole would be a store credential on aqua, against the rule of
  2026-11-30 (nothing of production on the workstation): that exception is to be asked for when this plan resumes.

Everything else here - `reach`, the boxes' firewall rules, the account on the machine, the record on it - does not
depend on the store, and is built with the rest when the plan resumes.

## Why

The operator, 2027-01-02: a project such as radar is developed "mostly through ssh" on another machine - a Raspberry Pi
with its radios -, "and the software running on it, the radio, is reached on ports of its own". The factory's boxes let
nothing out but toll (HTTP and HTTPS, with the keys held in it; plan 138). So: "we need some configuration, a whitelist
or the like"; "a generic solution - a project in which the agent goes onto some other machine"; "I want to understand
how these whitelists are configured". Then: "let us try to build it, with radar as the pilot; the second machine is
pi4; radar's documents say what it works with, which machine, which address, which ports - generate it from the
project".

What the operator settled on the way, 2027-01-02:

- ssh is the way of working, not an API on the machine.
- sudo on the machine is not a list of commands ("impossible to predict; tools and scripts get written along the
  way"): a level - all, none, or a list where one fits.
- No split into test and production machines: "operations in production by the agents themselves may happen". What
  guards a machine is the entry that names it, the record on it, and the certificate's reach.

## What other factories do (from knowledge, not researched for this plan)

- An allowlist per repository or environment (GitHub's coding agent: a firewall with an allowlist per repository;
  OpenAI's Codex cloud: no internet by default, domains allowed per environment); pairs of host and port for what is not
  HTTP.
- ssh with no key in the sandbox: short-lived certificates from an SSH CA (Vault's SSH secrets engine, Teleport,
  Smallstep), or a broker that holds the credentials (HashiCorp Boundary, Teleport, Tailscale SSH) - as toll holds
  them for HTTP.
- Sessions recorded (Teleport, Tailscale SSH).

## The configuration: `reach`, per project in `vars/factory.yml`

```yaml
factory_projects:
  - name: radar
    repository: schnappy/radar
    board: radar
    prefix: RADAR
    intake_authors: [renovate-bot, sm]
    # the machines this project's agents may reach past toll
    reach:
      - host: pi4                 # the machine's name, in ops's inventory (below)
        roles: [builder]          # which of the project's agents; without it, the Builder alone
        ssh:
          user: factory           # the account on the machine, made by ops
          sudo: all               # all (no password) | none | a list of exact commands
        ports:                    # other TCP ports, directly, not through toll
          - {port: 1234, what: rsp_tcp, the RSPdx-R2}
          - {port: 1235, what: rsp_tcp, the RSP1A}
          - {port: 1244, what: the channelizer of the RSPdx-R2}
          - {port: 1245, what: the channelizer of the RSP1A}
          - {port: 8088, what: the radio agent (HTTP, its token)}
```

Taken from radar's documents: pi4 at 192.168.11.7 (radar `deploy/ansible/inventory/receivers.yml`, its admin sm);
rsp_tcp 1234 and 1235, their channels ten ports above (the same file, `radar_rsptcp_more`, `radar_channelizers`);
the radio agent 8088 (radar's role, `radar_agent_port`). On 2027-01-02 pi4 listened on 22 and 1234.

The machine is named, never given as an address: ops's inventory gets it (pi4, at its address, reached by its
admin), in a group of its own, `factory_reach`. No ops playbook runs on every host, so no other play reaches it.

## What `task deploy:factory` makes of it

1. **The box's firewall rules** (its nftables table, plan 138): the pairs of the machine's address and each port -
   22 and those listed - let out past toll for the boxes of the roles named, and nothing else.
2. **The ssh helper**, a service per box on the host beside its toll (`factory-ssh-<box>`, as its own user, outside
   the box's account and container): an ssh agent holding the key, whose certificate it gets from Vault when it has
   none or it has expired - at the moment of a connection, in the ssh handshake. The container gets its socket
   (`SSH_AUTH_SOCK`), an `ssh_config` (`Host pi4`, its address, `User factory`) and a `known_hosts` with the machine's
   host key read at setup. The key and the certificate never enter the container.
3. **Vault** (ops's, on the Pis): the SSH secrets engine with its CA; a role per project - the principal `factory`, the
   project's machines only, a lifetime of 2 hours (an agent's session; an open ssh session outlives its certificate,
   which is checked at the login only); an AppRole per box for its helper, allowed that role alone.
4. **The machine**, by ops over ssh as its admin: the account `factory`; sshd trusting Vault's CA for the principal
   `factory` and that account only (`TrustedUserCAKeys`, `AuthorizedPrincipalsFile`); sudo at the level given; the
   ssh session and sudo's I/O log (`log_output`) on the machine.

An entry taken out of `reach`, or the project marked `state: absent`, undoes all four in the same run.

## Working on the machine

- A reconnection after the machine rebooted is a plain `ssh`: the helper gets a certificate by itself.
- A job that outlives a session runs on the machine as a systemd unit (`systemd-run --unit=...`), its output on the
  disk and in journald: the next session - or the next card - reads where it got to. The agent writes on the card and
  in agentmemory what it did and where it stopped.
- ssh's connection multiplexing (ControlMaster) keeps access open as long as its master connection: bounded by the
  agent's session.

## How it is tested

A VM test of its own beside `test:factory`: a second VM as the machine reached, Vault in a container (dev mode) with
its SSH engine, and `setup-factory.yml` with a project whose `reach` names it. Checked: the listed ports open from the
right box and closed from the others; an unlisted port closed; ssh as `factory` works with the helper's certificate
and without a key in the container; an expired certificate replaced at the next connection; sudo at each level; the
record of a session on the machine; the entry removed and all of it gone. No step is tried first on pi4.

## The pilot

1. This plan.
2. The mechanism and its test (above).
3. radar onto the factory (`vars/factory.yml`, with `reach` as above) and pi4 into ops's inventory; `task
   deploy:factory` - the operator's, sudo.
4. A first card on radar that works on pi4.

Known before it starts:

- radar's CI runs no backend suite: `task gate` before every push (radar's CLAUDE.md) - in the box, with its Docker
  for the tests' containers.
- radar's live station runs on karabas (`task deploy:live`, the machine the operator works at); this pilot reaches pi4
  only. karabas would be a `reach` entry of its own.
- pi4 runs ufw, which lets the radio agent's port in from 192.168.11.0/24 only (radar's role): aqua, where the boxes
  are, is in it.
