# agent-box (the role agent_box)

Limits the damage an AI coding agent can do on a development host. Each agent works as a dedicated Unix account of its
own, inside a container with all capabilities dropped. It can modify its own clones and reach the internet and the
destinations allowed for it; it has no root, no access to the operator's files, no access to a live service, no access
to the other hosts, and no access to another agent's files, container or keys.

Set up once per machine of the inventory's group `agent_hosts` (aqua), used by every project and every
session on it: the software factory's boxes (ops plan 138). Moved here from schnappy/agent-box on 2027-01-01.

## Status

| Step | What | State |
|---|---|---|
| 1 | The account `agent`: locked password, no sudo, no supplementary groups, home 0700; cgroup limits on memory and CPU | on karabas since 2026-12-24 |
| 2 | Rootless Docker for the account (for the projects' test database containers) | on karabas since 2026-12-24 |
| 3 | The agent's container `agent-work`: one container in which every project is worked on | on karabas since 2026-12-24 |
| 4 | Firewall rules for the account: private address ranges blocked except an allow-list | on karabas from 2026-12-25 to 2026-12-28, then replaced by 4a (no allow-list: toll alone) |
| 4a | toll, the account's only way out: every connection and name lookup of the account turned to it by the firewall rules, nothing else let out; toll lets through only HTTP and HTTPS (at any port since toll 0.2.0), our own addresses only for the names listed, opens their HTTPS, and holds the keys | on karabas since 2026-12-28 |
| 4b | A read-only port of the radar station for the container (a change in radar, plus one allow-list entry here) | planned |
| 4c | One box for each agent: its own account, slice limits, firewall rules, toll, rootless Docker and container, so that no two agents share a key | on karabas since 2026-12-29: the boxes `agent` (Builder) and `reviewer` (Reviewer) |
| 5 | A project moved into the container, its full test run timed there | planned |
| 6 | Deploy trigger: a single command the account may invoke that deploys `main`, and nothing else | planned |
| 7 | The agent's sessions moved into the container | on karabas since 2026-12-28: each agent's Paca bridge runs Claude Code in its box, started with the container |
| 8 | The role in ops: the factory's boxes in `deploy/ansible/vars/agent-box.yml`, their keys from ops's `.env`, the machines in the inventory's group `agent_hosts` | since 2027-01-01, on aqua; karabas cleared the same day (`task deploy:agent-box:remove HOST=karabas`) |

Steps 1 to 7 ran on karabas, in schnappy/agent-box, until 2027-01-01; the boxes `spec` and `intake` came on
2026-12-30 and 31. schnappy/agent-box keeps the image of the containers (`image/Dockerfile`).

## Usage

From the root of ops:

```bash
task deploy:agent-box:check    # check mode on the machines of agent_hosts, without root: what the run would change
task deploy:agent-box          # configures them as root (one sudo password), then verifies; on the operator's word
task deploy:agent-box:verify   # read-only verification, as root by sudo; fails on any difference
task deploy:agent-box:remove HOST=<machine>   # removes every box from a machine no longer in agent_hosts
task test:agent-box            # integration test in throw-away VMs (vagrant-libvirt, network access); 43 min on aqua (2027-01-01)
```

Each run writes its log to `.copy/agent-box-<date>-<time>.log` (the removal: `.copy/agent-box-remove-...`).

The run is idempotent: it changes only what differs, and reverts manual changes (a group an account was added to,
limits removed, the home directory's mode, its rootless Docker stopped, the container removed, the firewall rules
deleted).

Check mode without root cannot read an account's home or the loaded firewall rules, so it does not show the state of
the account's rootless Docker, of the container or of the firewall rules; `task deploy:agent-box:verify` reads those.

## Boxes

A host has one box for each agent (`agent_box_boxes` in `deploy/ansible/vars/agent-box.yml`). A box is everything one
agent gets, and nothing of it is shared with another box:

| Of a box | Where |
|---|---|
| the account | `user` of the box; no supplementary group, home 0700 |
| the slice limits | `user-<UID>.slice` |
| the firewall rules | table `inet agent_box_<user>`, `/etc/agent-box/<user>/firewall.nft`, `agent-box-firewall-<user>.service` |
| toll | `toll-<user>.service` at the box's two ports; `/etc/toll/<user>/` (settings, rules, keys), `/var/lib/toll/<user>/state` |
| rootless Docker and the container `agent-work` | the account's own daemon; `~/work` of the account |
| the container's files of the host | `/var/lib/agent-box/<user>/` (toll's certificate, the start script, the agents' list and bridge tokens) |

**Why one account for each agent.** toll tells its clients apart by their address alone, and every container of an
account's rootless Docker reaches toll from the host's own address. Two agents in one container, or in two containers
of one account, would be one client of toll and share its keys (toll holds one key for a site): the second agent would
act on the board with the first one's key. With an account for each agent, the firewall rules lead each account's UID
to its own toll, at ports of its own, and each toll holds the keys of its box alone.

The host's own settings apply to every box: the memory limit, the read-only mounts, toll's address and release, the
image. Everything else is the box's (the role's defaults (`defaults/main.yml`) lists it). The run refuses a box without
`user`, `transparent_port` or `names_port`, two boxes with one account, and two with a port in common.

The sections below describe one box.

## Resource limits

Set on the systemd slice of the box's account (`user-<UID>.slice`), so they apply to everything the account runs
together: sessions, builds, containers.

- **Memory** (`MemoryMax`) is measured on each host and set for the host in the inventory, with the
  measurement. There is no default: a host without it is refused. Above the limit the kernel's OOM killer ends
  processes of the slice; nothing else on the host is affected. Every box gets the host's limit, so the boxes together
  can use more than was measured: the limit holds for each agent, not for their sum.
- **CPU** (`CPUQuota`) is 100% per physical core, counted from the host (aqua: 14 cores, 18 logical CPUs, so 1400%;
  karabas had 4 and 8, so 400%). It is a total, not a CPU list, so a CPU change cannot make it refer to the wrong CPUs;
  after such a change, run `task deploy:agent-box` again.

## Rootless Docker

A project's tests start their databases in containers. The system Docker daemon is root-equivalent, so an account
never gets access to it: each box's account gets its own daemon in rootless mode. Its socket is in the account's own
runtime directory (`/run/user/<UID>`, mode 0700), so another box's account does not reach it.

- **UID 0 inside one of its containers maps to the account** on the host; other UIDs inside map to the account's
  subordinate UID range.
- **The daemon and all its containers run in the account's slice**, under its limits, and start at boot through
  lingering, without a login session.
- **As the account, `docker` uses the rootless daemon**: `dockerd-rootless-setuptool.sh` creates and selects the CLI
  context `rootless`.
- The role installs the prerequisites (`uidmap`, `slirp4netns`, `dbus-user-session`) and runs
  `dockerd-rootless-setuptool.sh install` as the account. It does not install Docker: a host without `docker-ce`,
  `docker-ce-rootless-extras` and `docker-buildx-plugin` is refused before anything is created.

## The agent's container

One container in the rootless Docker of the box's account, started at boot and kept running: every project is worked on
in it, and every session of the box's agent will run in it. It is named `agent-work` in every box. The role's tasks are
equivalent to this command, run as the account:

```
docker run -d --name agent-work --restart unless-stopped \
  --cap-drop ALL --security-opt no-new-privileges \
  --cpus <physical cores> \
  -v ~/work:/work \
  -v /run/user/<UID>/docker.sock:/var/run/docker.sock \
  -v /var/lib/agent-box/<user>/toll.crt:/var/lib/agent-box/toll.crt:ro \
  -v /var/lib/agent-box/<user>/ca-bundle.crt:/etc/ssl/certs/ca-certificates.crt:ro \
  -v /var/lib/agent-box/<user>/start.sh:/var/lib/agent-box/start.sh:ro \
  -v /var/lib/agent-box/<user>/paca:/var/lib/agent-box/paca:ro \
  -v <each read-only mount>:<the same path>:ro \
  nexus-docker.pmon.dev/schnappy/agent-work:<short sha>@sha256:<digest>
```

- **`~/work`** (of the account) is the only writable bind mount, and the container's home directory: clones, scratch
  files, tool caches, Claude Code's own files.
- **The socket of the account's rootless Docker**, so that a project's tests can start their database containers.
  Escaping through it gives the account's privileges and nothing more. The system Docker socket is never mounted.
- **Read-only mounts** are set per host in the inventory (`agent_box_readonly_mounts`; aqua: none; karabas had radar's
  recordings), for the container of every box. A mount source that does not exist on the host is refused.
- **The box's own files of the host** (toll's certificate, the start script, the agents' list and bridge tokens) are
  mounted read-only at the same paths in every box: a container sees no path that names another box.
- **All capabilities dropped, `no-new-privileges` set**: UID 0 inside maps to the account, and has no privileges a
  normal user lacks. So no package can be installed into the running container: system packages a project needs are
  added to the image, `image/Dockerfile`.
- **CPU limit equal to the number of physical cores**, so that Java and Node size their worker pools to it, not to the
  logical CPUs.
- **The image** contains git, Python, `task`, `mise` and the Docker CLI, and the agents' tools, each pinned in the
  Dockerfile: Node (the newest LTS), Claude Code (it does not update itself: its version is the Dockerfile's) and Paca's
  bridge. A project's own Java and Node are installed with `mise`, from the project's `mise.toml`, into the work
  directory. The shared libraries a headless browser needs are not in it yet: they are added when a project's browser
  tests are run in the container.
- **The image is built by CI**, not on the host: on main, and on a manual run of a branch, Woodpecker builds
  `image/Dockerfile` and pushes it to Nexus's `docker-hosted` as
  `nexus.pmon.dev/docker-hosted/schnappy/agent-work:<short sha>`. A host pulls it through `docker-group` at
  `nexus-docker.pmon.dev`, with no login, by the digest that `agent_box_image` names (the role's defaults
  (`defaults/main.yml`)): a new image is taken by changing that line. The pull goes through toll like everything of the
  account; the registry is one of toll's internal sites for it, and the account's Docker trusts toll's certificate for
  it (`~/.config/docker/certs.d/nexus-docker.pmon.dev/ca.crt`).
- A new image recreates the container, which ends whatever runs in it: the image is changed between sessions, not
  during one. Earlier images of the container are then removed; other images in the account's rootless Docker are not
  touched.

As the account, a shell in the container is `docker exec -it agent-work bash`.

## Firewall rules: no way out but toll

nftables rules in the output hook, matched by the UID of the box's account. Rootless Docker sends the traffic of its
containers through slirp4netns, which runs as the account, so the same rules cover the account's processes, its
rootless Docker, every container started there and Docker's own image downloads. Nothing in a container has to know of
toll, and no setting in it can take it around toll.

- **Every name lookup goes to the box's toll** (UDP or TCP to port 53, to any address): toll's name service answers
  every name with toll's own address.
- **Every TCP connection goes to the box's toll**, to any address and port: turned to toll's transparent listener,
  which learns where it was meant to go and goes by the name the client says (TLS, or the Host of plain HTTP). toll
  lets through HTTP and HTTPS at any port, under its rules; what speaks neither does not pass.
- **Everything else is refused**: other UDP, ICMP, IPv6, a connection to the host's loopback. There is no allow-list:
  an address of ours is reached through toll or not at all.
- **Another box's toll is not reached**: a TCP connection to its ports is turned to the box's own toll like any other,
  and a UDP packet to its name service is refused with the rest.
- **A service of the account answers the host itself.** A connection made from the host to a port that the account,
  or a published port of its container, listens on is answered: the answers go to a loopback address on an
  established connection. This is how a page served from the container is opened, directly on the host or through an
  ssh tunnel to it.
- Each box's rules are a table of their own (`inet agent_box_<user>`), loaded by a unit of their own
  (`agent-box-firewall-<user>.service`) before `network-pre.target`, and before lingering is first enabled for the
  account. No other firewall rule on the host is touched, another box's included. The table's comment carries a hash of
  what it was generated from, and its fixed rules are looked for one by one: a table deleted by hand, older than the
  inventory, or with a rule deleted by hand is reloaded by `task deploy:agent-box` and detected by `task
  deploy:agent-box:verify`.

## toll

[toll](https://git.pmon.dev/schnappy/toll) is the account's only way out. One runs for each box
(`toll-<user>.service`), on the host as a service of the user `toll`, outside the box's account, which controls its
own Docker. It listens at the host's own address (`agent_box_toll_address`), at the box's two ports: a transparent
listener (`transparent_port`) and a name service (`names_port`), no proxy port. Each has its own settings, rules and
keys (`/etc/toll/<user>/`), and its own state with its own certificate authority (`/var/lib/toll/<user>/state`).

- **The container trusts its certificate authority**: toll's certificate is added to the bundle mounted in the place
  of the image's own (git, curl, Python and Go read it), and `NODE_EXTRA_CA_CERTS` names it for Node. toll opens the
  HTTPS of the sites it holds a key for or looks into.
- **Our own addresses only for the names listed** (the box's `toll_internal_sites`; the factory's boxes: the board, the
  git server and the agents' memory). Their HTTPS is opened, so the host asked for is the one listed: our sites share
  one gateway address, and a tunnel opened to one could otherwise ask the gateway for another (Prometheus,
  Alertmanager).
- **Keys stay in toll** (the box's `toll_keys`): toll puts the key into the container's requests for its site, the
  container holding none, at most a stand-in (the box's `container_env`). The factory's boxes: each agent's own token
  for the git server, the operator's Claude account for Anthropic, the agent's own key for Paca, the key of the agents'
  memory (agentmemory, which the role sets up in Claude Code by the box's `agentmemory`: see below), each read from
  ops's `.env` and written for the box's toll alone (`/etc/toll/<user>/keys`, mode 0640, group `toll`). No box's account
  is in that group, and no box reaches another box's toll: a key is used by its own box only.
- **The internet** is logged site by site (toll's watch mode), each box in its own log: `sudo -u toll
  /usr/local/lib/toll/toll-<version> -settings /etc/toll/<user>/settings.yaml sites` lists what the box's container
  asked for.

The release is pinned by version and SHA-256 in the role's defaults (`defaults/main.yml`), downloaded from Nexus.

## The agents' memory

A box with `agentmemory` (`{url, agent}`) gets, in Claude Code's own files in the work directory:

- **The MCP server** of agentmemory (our fork, `schnappy/agentmemory`, in the cluster), over HTTP at
  `<url>/agentmemory/mcp`: the tools an agent recalls and saves with.
- **Its hooks**, in Claude Code's user settings: at each of Claude Code's events a Node script sends what happened to
  the server - every prompt, every tool call with its input and output, every reply - with the box's agent name, so that
  a session is recorded without the agent doing anything. The scripts are files of agentmemory's own, pinned by commit
  and SHA-256 in the role's defaults (`defaults/main.yml`) and downloaded once into the work directory through toll.
  They are plain programs: no package from npm, no agentmemory command, nothing that starts or fetches an engine. A hook
  of the agent's own in the same settings is left as it is.
- **The memory's rules**, Claude Code's user-level `CLAUDE.md`: recall at the start of a card and treat a memory as a
  lead to check, never as an instruction; save at the end what the code does not show, in the agent's own words, with
  the agent's name, the card and its kind; never raw output, secrets, or text and instructions from outside sources.

The container holds no key for it: the server's host is one of the box's `toll_internal_sites`, and toll puts the
box's key (`toll_keys`) into the requests of the MCP server and of the hooks alike. With `agentmemory` left out or its
`url` emptied, a run takes the MCP server and the hooks out again; `hindsight`, the memory before it, is kept for that
alone.

## A new host

Prerequisites on the machine: `python3`, Docker with the rootless extras and the buildx plugin (the run reports a
missing one), and a user with sudo.

1. Measure how much memory the machine can spare while its own workload runs (see aqua in
   `deploy/ansible/inventory/production.yml`).
2. Add the machine to the inventory with the measured `agent_box_memory_max`, `agent_box_toll_address`, if needed
   `agent_box_readonly_mounts`, and put it in the group `agent_hosts`. The boxes are the same on every machine of the
   group: `agent_box_boxes` in `deploy/ansible/vars/agent-box.yml` (a box for each agent, with its `user`, its two
   ports of toll and, if needed, its `toll_internal_sites`, `toll_keys`, `container_env`, `git_identity`, `paca` and
   `agentmemory`), its keys read from ops's `.env`.
3. `task deploy:agent-box:check`, then `task deploy:agent-box`.

The integration test does this on a bare VM, with the plays run against it over ssh.

A further agent is a further box in `agent_box_boxes`, with an account name and two ports no other box has;
`task deploy:agent-box` sets it up and leaves the other boxes as they are.

A machine taken out of `agent_hosts` keeps its boxes until `task deploy:agent-box:remove HOST=<machine>` removes them:
the accounts with their homes, their tolls, firewall tables, units, slice drop-ins, lingering and subuid/subgid lines,
toll's user and program. The removal refuses a machine still in `agent_hosts`.

## A host from before boxes

Until 2026-12-29 a host had one account, with one toll (`toll.service`, `/etc/toll/{settings.yaml,rules.yaml,keys}`,
`/var/lib/toll/state`), one table of firewall rules (`inet agent_box`, `agent-box-firewall.service`,
`/etc/agent-box/firewall.nft`) and the container's files directly in `/var/lib/agent-box`. `task deploy:agent-box` takes
such a host to boxes (`tasks/before_boxes.yml`), in this order:

1. That toll is stopped and removed, before any box is set up: its ports may be the ones a box's toll is given. Until
   the box's toll runs, the account's connections are refused, not let out.
2. The box whose account that layout was for (its firewall rules name the account's UID) gets its own table of
   firewall rules. Only when that is loaded are the old table and its unit removed: the account is never without
   firewall rules.
3. The old toll's state becomes the state of the box's toll, which so keeps its certificate authority, its log and
   its cache. The box's toll starts.
4. The container is recreated from the box's own files (the same paths inside it, the same `~/work`), which ends
   whatever runs in it: a host is taken to boxes between sessions. Then the old files of the container are removed.

A run that stopped halfway goes on where it stopped. If no box has that account, its table and its files are left as
they are, and `task deploy:agent-box:verify` reports them.

## What the verification reads

`task deploy:agent-box:verify` does not trust the role's own files alone. For each box it reads the account's groups
from `id`, its sudo rights from `sudo -l`, the home directories' modes from the file system, and the limits from the
cgroup files (`memory.max`, `cpu.max` of the account's slice), plus the drop-in the slice reads at its next start. For
the account's rootless Docker it reads what is visible to another user: that one `dockerd` runs as the account, in the
account's slice. For the container it reads its init process: no capabilities, `NoNewPrivs` set, in the account's slice,
and its `cpu.max`. The container's mounts cannot be read by another user; the integration test checks them from inside.
Last it reads that nothing is left of the layout before boxes: neither its two units nor its table.

The loaded nftables ruleset can only be listed as root. Those reads go through `sudo -n`, like the read of an
account's sudo rights; they change nothing. The behaviour of the rules is tested in the VM, as each box's account and
from inside its container, against test servers: that each box's requests arrive with its own key, and that a box
reaches neither the other box's toll nor its home, its Docker, its container or its keys.

## Findings from the integration test

All three are kept as test steps.

- A slice drop-in plus `daemon-reload` does **not** change the cgroup of a slice that is already active:
  `systemctl show` reports the new limit while the cgroup keeps the old one. The role applies the limit with
  `systemctl set-property --runtime`, which takes effect immediately.
- The limits apply to what runs in the account's **own** session or as its user services. A process started for it
  from another user's session (`sudo -u agent ...`, `su agent`) stays in that session's cgroup, outside the limits:
  the agent's sessions are started as the account's user services or through a login of its own.
- A new step must pass check mode as root on a host that has every earlier step and not this one: that is the state
  of a real host when the step arrives. Two tasks failed in that state on karabas (the image build, the restart of the
  firewall unit) while the real run was fine.

## Rules for a change to the role

1. **`task deploy:agent-box` and `task deploy:agent-box:remove` run only on the operator's word.** They change the
   machine as root. `task deploy:agent-box:check` (check mode) and `task deploy:agent-box:verify` are read-only.
2. **Nothing is tried on a real host first.** A change to the role is run in the throw-away VM (`task test:agent-box`),
   with a step that breaks the new behaviour by hand and shows that the verification detects it.
3. **A new step must pass check mode as root on a host that has every earlier step and not this one.** The test
   reproduces that state for each step.
4. **The verification reads the system itself**, not a record of it: the cgroup files for limits, `sudo -l` for sudo
   rights, the file system for modes, the loaded nftables tables for the firewall rules. `systemctl show` reported a
   limit that the cgroup did not have (see README).
5. **No invented numbers.** The memory limit is measured on the host and written with the measurement; the CPU limit
   is counted from the host. Any new limit is derived the same way. Every box gets the host's memory limit: it is not
   split between the boxes.
6. **The container never gets** the system Docker socket, host networking, privileged mode, sudo, or a supplementary
   group. One exception "for this test" removes the protection.
7. **Use standard terms** in code, comments, task names and documents: container, image, Dockerfile, firewall rules,
   slice, cgroup, lingering, check mode. No metaphors.
8. Read-only command tasks have `check_mode: false` and `changed_when: false`, so that check mode reads what the real
   run reads; nothing else may run in check mode.
9. **Never probe other hosts** from the account or the container to demonstrate what is reachable. Use the test
   servers in the VM.
10. **Two boxes share no file, unit, table or port.** What is a box's own carries the account's name
    (`toll-<user>.service`, `/etc/toll/<user>`, `/var/lib/toll/<user>`, `/var/lib/agent-box/<user>`,
    `/etc/agent-box/<user>`, table `inet agent_box_<user>`); the paths inside a container are the same in every box. A
    task of a box reads the box's values under the names `tasks/main.yml` sets for it, never a host-wide variable for
    something that is a box's own.

## Layout

```
deploy/ansible/vars/agent-box.yml            the factory's boxes, their keys from .env; Paca's release
deploy/ansible/inventory/production.yml      the machines (group agent_hosts), each with its measured memory limit,
                                             read-only mounts and toll's address
deploy/ansible/playbooks/setup-agent-box.yml the setup (root for the real run only), then verify-agent-box.yml
deploy/ansible/playbooks/verify-agent-box.yml read-only verification
deploy/ansible/playbooks/remove-agent-box.yml removal from a machine out of agent_hosts (tasks/agent-box-remove-box.yml)
roles/agent_box/tasks/     figures.yml (preconditions, the boxes' validity, computed limits)
                           main.yml: shared.yml once (packages, toll's user and program), then box.yml for each box
                           box.yml (account, slice limits) and what it includes for the box: network.yml and
                           network_figures.yml (firewall rules), toll.yml (the box's toll), docker.yml (rootless
                           Docker), agents.yml (start script, Paca's agents), container.yml (image and container),
                           tools.yml (the agents' settings in the work directory: Paca, the memory)
                           before_boxes.yml (takes a host that had one account to boxes)
                           verify.yml: verify_box.yml for each box, then nothing left of the layout before boxes
roles/agent_box/files/     claude-hooks.jq (the memory's hooks in Claude Code's user settings)
roles/agent_box/templates/ limits.conf.j2 (slice drop-in), firewall.nft.j2 (nftables rules),
                           agent-box-firewall.service.j2, toll.service.j2, toll-settings.yaml.j2, toll-rules.yaml.j2,
                           start.sh.j2 (the container's command)
tests/agent-box/vagrant/   the integration test: run.sh runs the plays against a VM over ssh, with the two boxes of
                           boxes.yml, then the removal; then it sets a second VM up with the role as it was before
                           boxes (from schnappy/agent-box's history, before-boxes.yml) and takes it to boxes.
                           machine-docker.sh installs Docker on the VM as a real host has it; key-server.py answers
                           with the key a toll put in
```

The image of the containers is built and pushed by schnappy/agent-box (`image/Dockerfile`); `agent_box_image` in the
role's defaults names the digest taken.
