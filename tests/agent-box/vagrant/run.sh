#!/usr/bin/env bash
# Integration test of agent-box (ops: deploy/ansible/playbooks/roles/agent_box, setup-agent-box.yml, verify-agent-box.yml,
# remove-agent-box.yml) on a throw-away VM: the real run, the verification, and for each thing the role sets up a manual
# change that the verification must detect; then the removal. The VM has two boxes (boxes.yml): the test shows that
# each keeps to its own toll and its own keys, and reaches nothing of the other. Then a second VM is set up by the role
# as it was before boxes, with one account for the host, and the role of today takes it to boxes. The plays run from
# this machine over ssh. On success the VM is destroyed; on failure it is kept for inspection
# (`vagrant destroy -f` in this directory removes it).
# Moved from schnappy/agent-box with its role (2027-01-01).
set -euo pipefail
cd "$(dirname "$0")"
ops=$(cd ../../.. && pwd)
out=$(mktemp)
# What this run makes for itself: the extra variables, the test repository, the test certificate, and Ansible's ssh
# ControlPath sockets (start_vm makes a directory in it for each VM).
ctl=$(mktemp -d)
# On exit, also end this run's ssh ControlMaster processes: they would persist for a minute, connected to a destroyed VM.
trap 'pkill -f "ssh: $ctl/" || true; rm -rf "$out" "$ctl"' EXIT
# The last commit of the role before boxes, in schnappy/agent-box where the role was until 2027-01-01: the migration
# test sets a VM up with the role as it was then.
before=de8094fed17bae6e87575bd289e061650aa065bd

say() { printf '== %s\n' "$*"; }
# Prints what failed and the end of the failed step's output (without the lines of vagrant's Ruby stack trace, which
# hide the error).
die() { printf 'FAILED: %s\n' "$*" >&2; [ -s "$out" ] && grep -vE '^[[:space:]]+from /' "$out" | tail -25 >&2; exit 1; }
guest() { ssh -F vm.ssh -o LogLevel=ERROR agent-box-test "$@"; }
# Every play gets as extra variables toll's address for the VM, which is only known once the VM is up (lan-allow.json is
# written then), and the two boxes.
run_play() { PYTHONWARNINGS="ignore::UserWarning:ansible._internal._ssh._ssh_agent" ANSIBLE_FORCE_COLOR=0 ANSIBLE_SSH_CONTROL_PATH_DIR="$sockets" "$ops/deploy/ansible/venv/bin/ansible-playbook" -i inventory.yml -e "@$ctl/lan-allow.json" "$@" >"$out" 2>&1; }
play() { ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" run_play -e "@boxes.yml" "$@"; }
# the setup without the verification it imports: the test runs that itself, where it wants it
apply() { play "$ops/deploy/ansible/playbooks/setup-agent-box.yml" --skip-tags verify --limit "${HOST_AS:-agent-box-test}" "$@"; }
# the dry run as deploy:agent-box:check runs it: no root
check() { apply --check --diff -e ansible_become=false "$@"; }
verify() { play "$ops/deploy/ansible/playbooks/verify-agent-box.yml" --limit agent-box-test; }
# The verification must fail, and its output must contain the given text.
verify_fails() { if verify; then die "the verification passed with $1"; fi; grep -q "$2" "$out" || die "the verification failed, but its output lacks \"$2\""; }
# A file of the cgroup of an account's slice: the first box's, or the one of the UID given.
slice_cgroup() { guest "cat /sys/fs/cgroup/user.slice/user-${2:-$uid}.slice/$1"; }
# Runs a command as the account of the first box, or of the second, with its HOME and XDG_RUNTIME_DIR, so that
# `systemctl --user` reaches its user manager and `docker` uses its CLI context "rootless".
as_agent() { guest "sudo -H -u agent env XDG_RUNTIME_DIR=/run/user/$uid $*"; }
as_agent2() { guest "sudo -H -u agent2 env XDG_RUNTIME_DIR=/run/user/$uid2 $*"; }
# The HTTP status code of a URL (000: no connection), requested as a box's account on the VM, and from inside its
# container.
from_account() { guest "sudo -u agent curl -s -m 5 -o /dev/null -w '%{http_code}' $1" || true; }
from_account2() { guest "sudo -u agent2 curl -s -m 5 -o /dev/null -w '%{http_code}' $1" || true; }
from_container() { as_agent docker exec agent-work curl -s -m 10 -o /dev/null -w '%{http_code}' "$1" || true; }
from_container2() { as_agent2 docker exec agent-work curl -s -m 10 -o /dev/null -w '%{http_code}' "$1" || true; }
# The HTTP status code of a URL requested by the VM's own user: a client on the host itself.
from_host() { guest "curl -s -m 5 -o /dev/null -w '%{http_code}' $1" || true; }
# What the HTTPS test server (key-server.py) answers a box's container at the given path: the login the request arrived
# with, which is the key the box's toll put in.
key_in_container() { as_agent docker exec agent-work curl -s -m 10 "https://internal.test/$1" || true; }
key_in_container2() { as_agent2 docker exec agent-work curl -s -m 10 "https://internal.test/$1" || true; }
# The log of a box's toll: a line for each request of the box. toll writes it to the disk every fifth of a second, so
# `logged` waits for a text to appear in it.
toll_log() { guest "sudo sh -c 'cat /var/lib/toll/$1/state/log/*'"; }
logged() { for _ in $(seq 20); do toll_log "$1" | grep -F "$2" >/dev/null && return 0; sleep 0.5; done; return 1; }
# The length of the answer to a name lookup (example.org) sent as the given user straight to a UDP port of the VM's
# address; nothing when no answer comes.
name_answer() { guest "sudo -u $1 python3 -c 'import socket, sys; s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(3); s.connect((sys.argv[1], int(sys.argv[2]))); s.send(bytes.fromhex(sys.argv[3])); print(len(s.recv(512)))' $lan $2 123401000001000000000000076578616d706c65036f72670000010001" 2>/dev/null || true; }
# An account as the role leaves it: no supplementary group, a closed home, the slice limits, no sudo, a locked password.
account_is_set_up() {
  [ "$(guest "id -nG $1")" = "$1" ] || die "groups of $1: $(guest "id -nG $1")"
  [ "$(guest "sudo stat -c %a:%U /home/$1")" = "700:$1" ] || die "home of $1: $(guest "sudo stat -c %a:%U /home/$1")"
  [ "$(slice_cgroup memory.max "$2")" = 536870912 ] || die "memory.max of $1: $(slice_cgroup memory.max "$2")"
  [ "$(slice_cgroup cpu.max "$2")" = "200000 100000" ] || die "cpu.max of $1: $(slice_cgroup cpu.max "$2")"
  guest "sudo -n -l -U $1" | grep "not allowed" >/dev/null || die "sudo of $1"
  guest "sudo grep -q '^$1:!' /etc/shadow" || die "the password of $1 is not locked"
}
# Two HTTP test servers bound to all addresses of the VM, which an account reaches at no address: it has no way out but
# its toll, and toll does not pass a request for an internal address that names no listed site. Returns once both
# accept connections.
test_servers() {
  local p
  for p in 18080 18081; do
    guest "setsid -f python3 -m http.server $p --directory /srv/recordings >/dev/null 2>&1"
    guest "until curl -s -o /dev/null http://127.0.0.1:$p/; do sleep 0.2; done"
  done
}
# Starts the VM, with what the role's runs need around it: two names for the VM's own address, the key files of the two
# boxes, and the stand-in for Paca. Called twice: for the new host, and for the host that had the layout before boxes.
start_vm() {
  local f
  vagrant up --provider libvirt >"$out" 2>&1 || die "vagrant up"
  vagrant ssh-config >vm.ssh
  # Ansible's ssh ControlPath sockets, in a directory of this VM only: a socket left for an earlier VM points at one that
  # was destroyed since, and a play that reuses it hangs.
  sockets=$(mktemp -d -p "$ctl")
  guest 'command -v python3 >/dev/null' || die "the box has no python3"
  guest 'sudo chmod 700 /home/vagrant'
  lan=$(guest "hostname -I | cut -d' ' -f1")
  printf '{"agent_box_toll_address":"%s"}\n' "$lan" >"$ctl/lan-allow.json"
  # Two names that resolve to the VM's own address: internal.test is listed for the containers in toll, other.test is
  # not; servers answer there later. And the key files the boxes name, one for each box.
  guest "printf '%s internal.test other.test\\n' $lan | sudo tee -a /etc/hosts >/dev/null"
  guest "printf 'OTHER=x\\nTEST_TOKEN=s3cret\\n' | sudo tee /etc/agent-box-test-key.env >/dev/null && sudo chmod 600 /etc/agent-box-test-key.env"
  guest "printf 'TEST_TOKEN=s3cret2\\n' | sudo tee /etc/agent-box-test-key2.env >/dev/null && sudo chmod 600 /etc/agent-box-test-key2.env"
  # A stand-in for Paca at internal.test, port 80: the two lists the skill installer reads (our board's own answers,
  # test/vagrant/paca), a repository for the agents' workspaces (served over plain HTTP), and the file the toll checks
  # fetch. Up before the first run, which installs the agents' tools and clones the workspaces.
  guest 'sudo mkdir -p /srv/fixture/api/v1 && echo charts | sudo tee /srv/fixture/one.txt >/dev/null'
  for f in skills plugins; do guest "sudo tee /srv/fixture/api/v1/$f >/dev/null" <"paca/api/v1/$f"; done
  # the test repository, made here (the box has no git) and copied over
  if [ ! -d "$ctl/factory.git" ]; then
    if ! { git -C "$ctl" init -q -b main repo && echo "the test repository" >"$ctl/repo/README.md" && git -C "$ctl/repo" add README.md \
      && git -C "$ctl/repo" -c user.name=t -c user.email=t@t commit -q -m one && git clone -q --bare "$ctl/repo" "$ctl/factory.git" \
      && git -C "$ctl/factory.git" update-server-info; }; then die "the test repository"; fi
  fi
  tar -C "$ctl" -cf - factory.git | guest 'sudo tar -C /srv/fixture -xf -'
  guest "sudo setsid -f python3 -m http.server 80 --directory /srv/fixture >/dev/null 2>&1"
  # the same at an odd port: toll passes HTTP at any port
  guest "sudo setsid -f python3 -m http.server 8081 --directory /srv/fixture >/dev/null 2>&1"
  # (the box has no curl yet: Docker's installation brings it)
  guest "until python3 -c 'import urllib.request; urllib.request.urlopen(\"http://127.0.0.1/one.txt\", timeout=2)' 2>/dev/null; do sleep 0.2; done"
  # A directory on the VM for the read-only mount, with a file that only root can write.
  guest 'sudo mkdir -p /srv/recordings && echo charts | sudo tee /srv/recordings/one.txt >/dev/null'
}
# Docker is a prerequisite of the host, as on karabas: docker-ce with the rootless extras and the buildx plugin, from
# Docker's apt repository.
machine_docker() { guest 'sudo sh -s' <machine-docker.sh >"$out" 2>&1 || die "installing Docker on the VM"; }
# An HTTPS site at internal.test (key-server.py), which answers with the key a box's toll put into the request: toll
# puts keys into HTTPS requests alone. Its certificate is made here and trusted by the VM, as toll must trust a site
# whose HTTPS it opens. Before toll is first started: it reads the VM's trusted certificates once.
key_server() {
  local f
  if [ ! -f "$ctl/internal.crt" ]; then
    openssl req -x509 -newkey rsa:2048 -nodes -keyout "$ctl/internal.key" -out "$ctl/internal.crt" -days 2 \
      -subj /CN=internal.test -addext subjectAltName=DNS:internal.test >"$out" 2>&1 || die "the certificate of the HTTPS test server"
  fi
  guest 'sudo mkdir -p /srv/key-server && sudo chmod 700 /srv/key-server'
  for f in internal.crt internal.key; do guest "sudo tee /srv/key-server/$f >/dev/null" <"$ctl/$f"; done
  guest 'sudo tee /srv/key-server/key-server.py >/dev/null' <key-server.py
  guest 'sudo cp /srv/key-server/internal.crt /usr/local/share/ca-certificates/agent-box-test.crt && sudo update-ca-certificates' >"$out" 2>&1 \
    || die "the VM does not take the certificate of the HTTPS test server"
  guest "sudo setsid -f python3 /srv/key-server/key-server.py /srv/key-server/internal.crt /srv/key-server/internal.key >/dev/null 2>&1"
  guest "until curl -s -o /dev/null https://internal.test/; do sleep 0.2; done"
}

say "start the VM"
start_vm

say "the setup without Docker on the host: refused with a clear error, nothing created"
apply && die "the run went on without Docker on the host"
grep -q "lacks Docker's rootless tools" "$out" || die "the error does not name Docker's rootless tools"
[ -z "$(guest 'getent passwd agent agent2' || true)" ] || die "an account was created on a host without Docker"

machine_docker
test_servers
key_server

say "check mode without root on the unconfigured host: changes nothing, reports what check mode cannot show"
check || die "check mode"
grep -q "The account agent does not exist yet" "$out" || die "check mode does not report that the first box's account does not exist yet"
grep -q "The account agent2 does not exist yet" "$out" || die "check mode does not report that the second box's account does not exist yet"
grep -q "CPUQuota 200% (2 physical cores)" "$out" || die "check mode does not count 2 physical cores of 4 logical CPUs"
[ -z "$(guest 'getent passwd agent agent2' || true)" ] || die "check mode created an account"
[ -z "$(guest 'ls -d /etc/systemd/system/user-*.slice.d 2>/dev/null')" ] || die "check mode wrote the slice drop-in"

say "the verification on the unconfigured host: fails with a clear error"
verify && die "the verification passed without the accounts"
grep -q "The account agent does not exist on this host" "$out" || die "the verification does not say the account is missing"

# the factory's pause is given to a user of its own (inventory.yml, agent_box_pause_user)
guest 'sudo useradd -m -s /bin/bash pauser' || die "the pause's user"

say "the setup: creates each box's account with its slice limits, and its verification passes"
apply || die "the run"
verify || die "the verification after the run"
uid=$(guest 'id -u agent')
uid2=$(guest 'id -u agent2')
account_is_set_up agent "$uid"
account_is_set_up agent2 "$uid2"

say "rootless Docker: one dockerd, running as the account, in its slice, and reporting rootless mode"
[ "$(guest 'pgrep -u agent -x dockerd | wc -l')" = 1 ] || die "dockerd processes of the account: $(guest 'pgrep -u agent -x dockerd | wc -l')"
where=$(guest "cat /proc/\$(pgrep -u agent -x dockerd)/cgroup")
case $where in *"/user.slice/user-$uid.slice/"*) ;; *) die "the account's dockerd runs in the cgroup $where" ;; esac
as_agent docker info >"$out" 2>&1 || die "the account's docker CLI does not reach its rootless daemon"
grep -q rootless "$out" || die "the account's Docker does not report rootless mode"

say "a container in rootless Docker: UID 0 inside is the account outside, and it runs in the account's slice"
[ "$(as_agent docker run --rm busybox id -u 2>/dev/null)" = 0 ] || die "a container did not run as UID 0 inside"
as_agent docker run -d --name held busybox sleep 300 >"$out" 2>&1 || die "a container did not start"
pid=$(guest 'pgrep -n -x sleep')
owner=$(guest "ps -o user= -p $pid")
where=$(guest "cat /proc/$pid/cgroup")
as_agent docker rm -f held >/dev/null 2>&1
[ "$owner" = agent ] || die "UID 0 inside a container is $owner outside"
case $where in *"/user.slice/user-$uid.slice/"*) ;; *) die "a container of the account runs in the cgroup $where" ;; esac

say "the socket of the system Docker daemon is not writable by the account"
guest 'sudo -u agent test -w /var/run/docker.sock' && die "the account can write to the system Docker socket, which is root-equivalent"
guest 'sudo -u agent2 test -w /var/run/docker.sock' && die "the second box's account can write to the system Docker socket, which is root-equivalent"

say "the container agent-work: no capabilities, no-new-privileges, CPU limit = physical cores, base tools present"
[ "$(as_agent docker exec agent-work id -u)" = 0 ] || die "the container does not run as UID 0 inside"
case "$(as_agent docker exec agent-work grep CapEff /proc/self/status)" in *0000000000000000) ;; *) die "the container has effective capabilities" ;; esac
case "$(as_agent docker exec agent-work grep CapBnd /proc/self/status)" in *0000000000000000) ;; *) die "the container has capabilities in its bounding set" ;; esac
case "$(as_agent docker exec agent-work grep NoNewPrivs /proc/self/status)" in *1) ;; *) die "the container lacks no-new-privileges" ;; esac
[ "$(as_agent docker exec agent-work cat /sys/fs/cgroup/cpu.max)" = "200000 100000" ] || die "cpu.max in the container: $(as_agent docker exec agent-work cat /sys/fs/cgroup/cpu.max)"
for t in git python3 task mise docker; do
  as_agent docker exec agent-work "$t" --version >/dev/null 2>&1 || die "the container has no $t"
done
# The library the Node builds of installers load (see the Dockerfile).
as_agent docker exec agent-work ldconfig -p | grep 'libatomic\.so\.1 ' >/dev/null || die "the container has no libatomic.so.1"

say "the container's mounts: /work is writable, the read-only mount is read-only, no host home directory is mounted"
as_agent docker exec agent-work touch /work/created-in-container || die "the container cannot write to /work"
[ "$(guest 'sudo stat -c %U /home/agent/work/created-in-container')" = agent ] || die "a file created in the container is owned on the host by $(guest 'sudo stat -c %U /home/agent/work/created-in-container')"
[ "$(as_agent docker exec agent-work cat /srv/recordings/one.txt)" = charts ] || die "the container cannot read its read-only mount"
as_agent docker exec agent-work touch /srv/recordings/written-from-container >/dev/null 2>&1 && die "the container wrote to its read-only mount"
[ -z "$(as_agent docker exec agent-work ls /home)" ] || die "host home directories are visible in the container: $(as_agent docker exec agent-work ls /home)"

say "from inside the container, a sibling container starts in the account's rootless Docker"
[ "$(as_agent docker exec agent-work docker run --rm busybox echo sibling 2>/dev/null)" = sibling ] || die "the container cannot start a sibling container in the account's rootless Docker"
as_agent docker exec agent-work docker info >"$out" 2>&1 || die "the container does not reach a Docker daemon"
grep -q rootless "$out" || die "the Docker daemon the container reaches is not the account's rootless one"

say "the second box: its own rootless Docker and its own container agent-work, beside the first"
[ "$(guest 'pgrep -u agent2 -x dockerd | wc -l')" = 1 ] || die "dockerd processes of the second box's account: $(guest 'pgrep -u agent2 -x dockerd | wc -l')"
where=$(guest "cat /proc/\$(pgrep -u agent2 -x dockerd)/cgroup")
case $where in *"/user.slice/user-$uid2.slice/"*) ;; *) die "the second box's dockerd runs in the cgroup $where" ;; esac
[ "$(as_agent docker ps --format '{{.Names}}')" = agent-work ] || die "the containers of the first box: $(as_agent docker ps --format '{{.Names}}')"
[ "$(as_agent2 docker ps --format '{{.Names}}')" = agent-work ] || die "the containers of the second box: $(as_agent2 docker ps --format '{{.Names}}')"
[ "$(as_agent docker inspect -f '{{.Id}}' agent-work)" != "$(as_agent2 docker inspect -f '{{.Id}}' agent-work)" ] || die "the two boxes have one container"
[ "$(as_agent2 docker exec agent-work id -u)" = 0 ] || die "the second box's container does not run as UID 0 inside"
case "$(as_agent2 docker exec agent-work grep CapEff /proc/self/status)" in *0000000000000000) ;; *) die "the second box's container has effective capabilities" ;; esac
[ "$(as_agent2 docker exec agent-work cat /sys/fs/cgroup/cpu.max)" = "200000 100000" ] || die "cpu.max in the second box's container: $(as_agent2 docker exec agent-work cat /sys/fs/cgroup/cpu.max)"
as_agent2 docker exec agent-work touch /work/created-in-second-container || die "the second box's container cannot write to /work"
[ "$(guest 'sudo stat -c %U /home/agent2/work/created-in-second-container')" = agent2 ] || die "a file created in the second box's container is not its account's on the host"
guest 'sudo test ! -e /home/agent/work/created-in-second-container' || die "the two boxes have one work directory"
[ "$(as_agent2 docker exec agent-work cat /srv/recordings/one.txt)" = charts ] || die "the second box's container cannot read the read-only mount"

say "firewall rules, as the account: no way out but toll"
[ "$(guest "curl -s -m 5 -o /dev/null -w '%{http_code}' http://172.17.0.1:18081/")" = 200 ] || die "the test servers do not answer another user: the next checks prove nothing"
[ "$(from_account "http://$lan:18080/")" != 200 ] || die "the account reaches a LAN port past toll"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the account reaches the host's loopback"
[ "$(from_account "http://172.17.0.1:18080/")" != 200 ] || die "the account reaches the bridge address of the system Docker daemon"
[ "$(from_account2 "http://$lan:18080/")" != 200 ] || die "the second box's account reaches a LAN port past toll"
[ "$(from_account2 "http://127.0.0.1:18080/")" = 000 ] || die "the second box's account reaches the host's loopback"

say "firewall rules, from the container: the same; the internet only through toll, which nothing in it is told of"
[ -z "$(as_agent docker exec agent-work printenv HTTPS_PROXY)$(as_agent docker exec agent-work printenv https_proxy)" ] || die "the container has a proxy setting"
[ "$(from_container "http://$lan:18080/")" != 200 ] || die "the container reaches a LAN port past toll"
[ "$(from_container "http://$lan:18081/")" != 200 ] || die "the container reaches a LAN port past toll"
case "$(from_container https://download.docker.com/)" in 2*|3*) ;; *) die "the container cannot reach the internet through toll: $(from_container https://download.docker.com/)" ;; esac
[ "$(from_container http://1.1.1.1:8080/)" != 200 ] || die "the container reaches a port toll does not pass"
[ "$(as_agent docker exec agent-work getent hosts example.org | cut -d' ' -f1)" = "$lan" ] || die "a name lookup from the container is not answered by toll: $(as_agent docker exec agent-work getent hosts example.org)"
[ "$(as_agent docker exec agent-work getent ahostsv4 example.org | head -1 | cut -d' ' -f1)" = "$lan" ] || die "a name lookup is answered past toll"
[ "$(from_container2 "http://$lan:18080/")" != 200 ] || die "the second box's container reaches a LAN port past toll"
case "$(from_container2 https://download.docker.com/)" in 2*|3*) ;; *) die "the second box's container cannot reach the internet through its toll: $(from_container2 https://download.docker.com/)" ;; esac
[ "$(as_agent2 docker exec agent-work getent hosts example.org | cut -d' ' -f1)" = "$lan" ] || die "a name lookup from the second box's container is not answered by its toll"

say "toll: runs as its own user; the container's requests go through it, our own addresses only for the listed name"
guest 'systemctl is-active --quiet toll-agent' || die "the first box's toll is not running"
[ "$(guest "ps -o user= -C toll-$(guest 'ls /usr/local/lib/toll' | sed -n 's/^toll-//p')" | sort -u)" = toll ] || die "toll does not run as the user toll"
[ "$(guest 'sudo stat -c %a:%U /var/lib/toll /var/lib/toll/agent /etc/toll/agent/keys/internal.test' | tr '\n' ' ')" = "700:toll 700:toll 640:root " ] || die "toll's state or key is not kept from others"
[ "$(guest 'sudo cat /etc/toll/agent/keys/internal.test')" = s3cret ] || die "the key file does not hold the key alone"
guest 'sudo grep -q "host: other.test, file: /etc/toll/agent/keys/other.test, header: X-Test-Key" /etc/toll/agent/rules.yaml' || die "a key's header is not in toll's rules"
guest 'sudo grep -qF "internal_sites: [\"internal.test\", \"nexus-docker.pmon.dev\"]" /etc/toll/agent/rules.yaml' || die "the image's registry is not an internal site in toll's rules"
guest 'sudo cmp -s /var/lib/agent-box/agent/toll.crt /home/agent/.config/docker/certs.d/nexus-docker.pmon.dev/ca.crt' || die "the account's Docker does not trust toll's certificate for the image's registry"
[ "$(as_agent docker exec agent-work printenv TEST_STANDIN)" = held-by-toll ] || die "the box's container variable is not in the container"
toll_log agent | grep download.docker.com >/dev/null || die "toll's log does not show the container's site"
[ "$(from_container http://internal.test/one.txt)" = 200 ] || die "the container cannot reach the listed internal site through toll: $(from_container http://internal.test/one.txt)"
[ "$(from_container http://other.test/one.txt)" != 200 ] || die "toll lets the container reach an internal site that is not listed"
[ "$(from_container http://internal.test:8081/one.txt)" = 200 ] || die "the container cannot reach a site at an odd port through toll: $(from_container http://internal.test:8081/one.txt)"
[ "$(from_container http://other.test:8081/one.txt)" != 200 ] || die "at an odd port toll lets the container reach an internal site that is not listed"
[ "$(from_container "http://$lan/one.txt")" != 200 ] || die "the container reaches an internal site by its address alone"
cert=$(guest 'sudo sed -n 2p /var/lib/toll/agent/state/authority/authority.crt')
as_agent docker exec agent-work grep -qF "$cert" /etc/ssl/certs/ca-certificates.crt || die "the container's bundle lacks toll's certificate"
as_agent docker exec agent-work grep -qF "$cert" /var/lib/agent-box/toll.crt || die "the container lacks toll's certificate for Node"

say "each box behind its own toll: its own ports, its own certificate authority, its own keys, its own log"
guest 'systemctl is-active --quiet toll-agent2' || die "the second box's toll is not running"
[ "$(guest "sudo ss -Hltn 'sport = :3129 or sport = :3130' | wc -l")" = 2 ] || die "the two tolls do not listen at their own transparent ports: $(guest 'sudo ss -Hltn')"
[ "$(guest "sudo ss -Hlun 'sport = :10053 or sport = :10054' | wc -l")" = 2 ] || die "the two tolls do not answer names at their own ports: $(guest 'sudo ss -Hlun')"
[ "$(guest 'sudo cat /etc/toll/agent2/keys/internal.test')" = s3cret2 ] || die "the second box's key file does not hold its own key"
cert2=$(guest 'sudo sed -n 2p /var/lib/toll/agent2/state/authority/authority.crt')
[ -n "$cert2" ] && [ "$cert2" != "$cert" ] || die "the two tolls have one certificate authority"
as_agent2 docker exec agent-work grep -qF "$cert2" /etc/ssl/certs/ca-certificates.crt || die "the second box's container does not trust its own toll"
as_agent2 docker exec agent-work grep -qF "$cert" /etc/ssl/certs/ca-certificates.crt && die "the second box's container trusts the first box's toll"
guest 'sudo cmp -s /var/lib/agent-box/agent2/toll.crt /home/agent2/.config/docker/certs.d/nexus-docker.pmon.dev/ca.crt' || die "the second box's Docker does not trust its own toll for the image's registry"
[ "$(from_container2 http://internal.test/one.txt)" = 200 ] || die "the second box's container cannot reach the listed internal site through its toll: $(from_container2 http://internal.test/one.txt)"
[ "$(from_container2 http://other.test/one.txt)" != 200 ] || die "the second box's toll lets its container reach an internal site that is not listed"
# The key each toll puts in: the HTTPS test server answers with the login the request arrived with.
[ "$(key_in_container key-of-agent)" = "Basic $(printf 'bot:s3cret' | base64)" ] || die "the first box's request did not arrive with the first box's key: $(key_in_container key-of-agent)"
[ "$(key_in_container2 key-of-agent2)" = "Basic $(printf 'bot2:s3cret2' | base64)" ] || die "the second box's request did not arrive with the second box's key: $(key_in_container2 key-of-agent2)"
# A login the container sends itself does not arrive: the box's key takes its place.
[ "$(as_agent2 docker exec agent-work curl -s -m 10 -u bot:s3cret https://internal.test/key-of-agent2)" = "Basic $(printf 'bot2:s3cret2' | base64)" ] \
  || die "the second box's container reached the site with a login of its own choice"
logged agent '"path":"/key-of-agent"' || die "the first box's toll did not log the first box's request"
logged agent2 '"path":"/key-of-agent2"' || die "the second box's toll did not log the second box's request"
toll_log agent | grep -F '"path":"/key-of-agent2"' >/dev/null && die "the first box's toll took a request of the second box"
toll_log agent2 | grep -F '"path":"/key-of-agent"' >/dev/null && die "the second box's toll took a request of the first box"
[ "$(as_agent2 docker exec agent-work printenv TEST_STANDIN2)" = held-by-toll ] || die "the second box's container variable is not in its container"
[ -z "$(as_agent2 docker exec agent-work printenv TEST_STANDIN)" ] || die "the first box's container variable is in the second box's container"
[ -z "$(as_agent docker exec agent-work printenv TEST_STANDIN2)" ] || die "the second box's container variable is in the first box's container"

say "a box reaches nothing of the other box: not its toll, its home, its Docker, its container, its keys"
# Its toll's transparent port. A request sent straight to it by the VM's own user is taken by the first box's toll, whose
# log names the site asked for; the same request by the second box's account is turned to its own toll.
guest "curl -s -m 5 -o /dev/null -H 'Host: asked-by-host.test' http://$lan:3129/" || true
logged agent asked-by-host.test || die "the first box's toll does not log a request sent straight to its port: the next checks prove nothing"
guest "sudo -u agent2 curl -s -m 5 -o /dev/null -H 'Host: asked-by-agent2.test' http://$lan:3129/" || true
logged agent2 asked-by-agent2.test || die "a request of the second box's account to the first box's toll was not turned to its own toll"
toll_log agent | grep -F asked-by-agent2.test >/dev/null && die "the second box's account reached the first box's toll"
guest "sudo -u agent curl -s -m 5 -o /dev/null -H 'Host: asked-by-agent.test' http://$lan:3130/" || true
logged agent asked-by-agent.test || die "a request of the first box's account to the second box's toll was not turned to its own toll"
toll_log agent2 | grep -F asked-by-agent.test >/dev/null && die "the first box's account reached the second box's toll"
# Nor does its own toll, which no firewall rule holds, bring it the other box's key. internal.test is the VM itself, so
# the second box's toll takes a request for the first toll's port there to be one for the listed site.
[ "$(as_agent2 docker exec agent-work curl -s -m 10 https://internal.test:3129/key-of-agent)" != "Basic $(printf 'bot:s3cret' | base64)" ] \
  || die "through its own toll the second box got an answer made with the first box's key"
# Its toll's name service.
[ -n "$(name_answer vagrant 10053)" ] || die "the first box's name service does not answer the VM's own user: the next checks prove nothing"
[ -n "$(name_answer agent 10053)" ] || die "the first box's account gets no answer from its own toll's name service"
[ -n "$(name_answer agent2 10054)" ] || die "the second box's account gets no answer from its own toll's name service"
[ -z "$(name_answer agent2 10053)" ] || die "the second box's account reached the first box's name service"
[ -z "$(name_answer agent 10054)" ] || die "the first box's account reached the second box's name service"
# Its home, its Docker and its container.
guest 'sudo -u agent2 ls /home/agent' >/dev/null 2>&1 && die "the second box's account reads the first box's home"
guest 'sudo -u agent ls /home/agent2' >/dev/null 2>&1 && die "the first box's account reads the second box's home"
as_agent docker --host "unix:///run/user/$uid/docker.sock" ps >/dev/null 2>&1 || die "the first box's account does not reach its own Docker by its socket: the next check proves nothing"
as_agent2 docker --host "unix:///run/user/$uid/docker.sock" ps >/dev/null 2>&1 && die "the second box's account reached the first box's Docker"
as_agent docker --host "unix:///run/user/$uid2/docker.sock" ps >/dev/null 2>&1 && die "the first box's account reached the second box's Docker"
pid=$(guest 'pgrep -u agent -x tini')
guest "sudo -u agent kill -0 $pid" || die "the first box's account cannot signal its own container: the next check proves nothing"
guest "sudo -u agent2 kill -0 $pid" 2>/dev/null && die "the second box's account can signal the first box's container"
guest "sudo -u agent2 ls /proc/$pid/root/" >/dev/null 2>&1 && die "the second box's account reads the files of the first box's container"
# Its keys: the one its toll holds, and its bridge token.
guest 'sudo -u agent2 cat /etc/toll/agent/keys/internal.test' >/dev/null 2>&1 && die "the second box's account reads a key of the first box's toll"
guest 'sudo -u agent cat /etc/toll/agent2/keys/internal.test' >/dev/null 2>&1 && die "the first box's account reads a key of the second box's toll"
guest 'sudo -u agent cat /etc/toll/agent/keys/internal.test' >/dev/null 2>&1 && die "a box's account reads a key of its own toll"
guest 'sudo -u agent cat /var/lib/agent-box/agent/paca/test-agent-1.token' >/dev/null || die "the first box's account cannot read its own bridge token: the next check proves nothing"
guest 'sudo -u agent2 cat /var/lib/agent-box/agent/paca/test-agent-1.token' >/dev/null 2>&1 && die "the second box's account reads the first box's bridge token"
# In its container a box sees its own files at the paths every box has, and no path of another box.
[ "$(as_agent2 docker exec agent-work cat /var/lib/agent-box/paca/agents.list)" = "test-agent-2 /work/ws2" ] || die "the second box's container does not see its own agents' list"
[ "$(as_agent2 docker exec agent-work ls /var/lib/agent-box | tr '\n' ' ')" = "paca start.sh toll.crt " ] || die "the second box's container sees more than its own files: $(as_agent2 docker exec agent-work ls /var/lib/agent-box | tr '\n' ' ')"

say "the agents' tools in the image, their settings in the work directory, the agent's workspace, and its bridge started with the container"
in_work() { as_agent docker exec -w /work agent-work sh -c "'$*'"; }
in_work2() { as_agent2 docker exec -w /work agent-work sh -c "'$*'"; }
[ "$(in_work 'command -v node') $(in_work 'node --version')" = "/usr/local/bin/node v26.15.1" ] || die "Node of the image in the container: $(in_work 'node --version')"
[ "$(in_work 'claude --version' | cut -d' ' -f1)" = 2.1.358 ] || die "Claude Code of the image in the container: $(in_work 'claude --version')"
[ "$(in_work 'paca-acp-bridge version')" = "paca-acp-bridge 0.24.0" ] || die "Paca's bridge of the image in the container"
[ "$(as_agent docker inspect -f '{{.Config.Image}}' agent-work)" = "$(grep -A1 "^agent_box_image:" "$ops/deploy/ansible/playbooks/roles/agent_box/defaults/main.yml" | tail -1 | tr -d " " | sed 's/:[^:@/]*@/@/')" ] \
  || die "the container does not run the image pinned in the defaults"
[ "$(as_agent2 docker inspect -f '{{.Config.Image}}' agent-work)" = "$(as_agent docker inspect -f '{{.Config.Image}}' agent-work)" ] || die "the two boxes' containers do not run the same image"
in_work 'test -f /work/.claude/skills/paca/SKILL.md' || die "Paca's skill is not installed for Claude Code"
in_work 'claude mcp get paca' | grep -F '@paca-ai/paca-mcp@0.24.0' >/dev/null || die "Paca's MCP server is not set up for Claude Code"
# agentmemory's MCP server, at the box's address; `claude mcp get` tries the server, so the request shows in the box's toll
agentmemory_mcp() { in_work 'claude mcp get agentmemory' 2>/dev/null | sed -n 's/^ *URL: //p'; }
[ "$(agentmemory_mcp)" = https://internal.test/agentmemory/mcp ] || die "agentmemory's MCP server is not set up for Claude Code: $(in_work 'claude mcp get agentmemory' 2>&1 | tr '\n' ' ')"
logged agent '"path":"/agentmemory/mcp' || die "Claude Code's request to agentmemory's MCP server did not go through the box's toll"
# its hooks: the pinned files in the work directory (fetched through the box's toll, their SHA-256 the pinned one), and
# in Claude Code's user settings one command line for each hook of their manifest, with the box's server and agent name
hooks_commit=$(sed -n 's/^agent_box_agentmemory_hooks_version: *//p' "$ops/deploy/ansible/playbooks/roles/agent_box/defaults/main.yml")
[ -n "$hooks_commit" ] || die "the defaults name no commit for agentmemory's hooks"
hooks_dir=/work/.local/share/agent-box/agentmemory-hooks/$hooks_commit
in_work "test -f $hooks_dir/.complete && test -f $hooks_dir/hooks/hooks.json && test -f $hooks_dir/scripts/session-start.mjs" \
  || die "agentmemory's hooks are not in the work directory"
manifest_hooks=$(in_work "jq \"[.hooks[][].hooks[]] | length\" $hooks_dir/hooks/hooks.json")
[ "${manifest_hooks:-0}" -gt 0 ] || die "the manifest of agentmemory's hooks names none"
ours_hooks() { in_work 'grep -c "AGENTMEMORY_URL=.https://internal.test. AGENT_ID=.test-builder. node ./work/.local/share/agent-box/agentmemory-hooks/" /work/.claude/settings.json' 2>/dev/null || true; }
[ "$(ours_hooks)" = "$manifest_hooks" ] || die "Claude Code's user settings do not hold agentmemory's $manifest_hooks hooks with the box's server and agent name: $(ours_hooks)"
# one of them, run as Claude Code runs it (its command line, a hook's input on stdin): its request goes to the box's
# server through the box's toll
in_work 'jq -r ".hooks.SessionStart[0].hooks[0].command" /work/.claude/settings.json >/work/.cache/agentmemory-hook.sh' || die "reading the SessionStart hook's command"
in_work 'cd /work/ws1 && echo {} | sh /work/.cache/agentmemory-hook.sh' || die "agentmemory's SessionStart hook failed"
logged agent '"path":"/agentmemory/session/start' || die "the request of agentmemory's hook did not go through the box's toll"
in_work 'grep -q "You are the agent \*\*test-builder\*\*" /work/.claude/CLAUDE.md && grep -q "agentId: \"test-builder\"" /work/.claude/CLAUDE.md' \
  || die "Claude Code's user-level CLAUDE.md does not carry the memory's rules with the box's agent name"
[ "$(in_work 'git config --global user.name')" = factory-bot-test ] || die "the agents' commits are not by the set author"
[ "$(in_work 'cat /work/ws1/README.md')" = "the test repository" ] || die "the agent's repository is not in its workspace"
[ "$(guest 'sudo stat -c %a:%u /var/lib/agent-box/agent/paca/test-agent-1.token')" = "400:$uid" ] || die "the bridge token is not the account's alone"
[ "$(guest 'cat /var/lib/agent-box/agent/paca/agents.list')" = "test-agent-1 /work/ws1" ] || die "the agents' list"
# the bridge runs for the listed agent (the stand-in is no Paca: it keeps trying to connect, as it does when Paca is away)
bridge_pid() { in_work 'pgrep -f "paca-acp-bridge run --agent-id test-agent-1"' 2>/dev/null | head -1; }
for _ in $(seq 40); do [ -n "$(bridge_pid)" ] && break; sleep 1; done
first=$(bridge_pid)
[ -n "$first" ] || die "the agent's bridge does not run: $(in_work 'tail -3 /work/.cache/paca/test-agent-1.log')"
in_work 'grep -q "agent_id=test-agent-1" /work/.cache/paca/test-agent-1.log' || die "the bridge does not log for the listed agent"
# stopped, it is started again by the start script within its ten seconds
in_work "kill $first"
for _ in $(seq 40); do now=$(bridge_pid); [ -n "$now" ] && [ "$now" != "$first" ] && break; sleep 1; done
[ -n "$(bridge_pid)" ] && [ "$(bridge_pid)" != "$first" ] || die "the agent's bridge is not started again after it stops"
# the second box: its own author, its own workspace, its own agent's bridge with its own token
in_work2 'test -f /work/.claude/skills/paca/SKILL.md' || die "Paca's skill is not installed in the second box"
in_work2 'claude mcp get agentmemory' >/dev/null 2>&1 && die "the second box, given none, has an MCP server of agentmemory's"
in_work2 'grep -q agentmemory-hooks /work/.claude/settings.json' 2>/dev/null && die "the second box, given no agentmemory, has its hooks"
in_work2 'test -e /work/.claude/CLAUDE.md' && die "the second box, given no agentmemory, has the memory's rules"
[ "$(in_work2 'git config --global user.name')" = factory-bot-test2 ] || die "the second box's commits are not by its own author"
[ "$(in_work2 'cat /work/ws2/README.md')" = "the test repository" ] || die "the second box's repository is not in its workspace"
[ "$(guest 'sudo stat -c %a:%u /var/lib/agent-box/agent2/paca/test-agent-2.token')" = "400:$uid2" ] || die "the second box's bridge token is not its account's alone"
[ "$(guest 'sudo cat /var/lib/agent-box/agent2/paca/test-agent-2.token')" = s3cret2 ] || die "the second box's bridge token is not its own"
bridge_pid2() { in_work2 'pgrep -f "paca-acp-bridge run --agent-id test-agent-2"' 2>/dev/null | head -1; }
for _ in $(seq 40); do [ -n "$(bridge_pid2)" ] && break; sleep 1; done
[ -n "$(bridge_pid2)" ] || die "the second box's bridge does not run: $(in_work2 'tail -3 /work/.cache/paca/test-agent-2.log')"
in_work2 'ps -eo args' | grep -F 'agent-id test-agent-1' >/dev/null && die "the first box's agent runs in the second box's container"

# As on karabas, where the account's rootless Docker ran before toll came: its view of /etc is a copy taken at its start,
# so the certificate files must be where a file written later is seen.
say "toll's certificate files written while the account's Docker runs: the container starts with them"
as_agent systemctl --user restart docker || die "restarting the account's Docker"
guest 'sudo rm -f /var/lib/agent-box/agent/toll.crt /var/lib/agent-box/agent/ca-bundle.crt'
as_agent docker rm -f agent-work >/dev/null || die "removing the container"
apply || die "the run after the files were removed"
as_agent docker exec agent-work grep -qF "$cert" /etc/ssl/certs/ca-certificates.crt || die "the container did not start with toll's certificate"
for _ in $(seq 40); do [ -n "$(bridge_pid)" ] && break; sleep 1; done
[ -n "$(bridge_pid)" ] || die "the recreated container does not start the agent's bridge"

say "the setup a second time: no changes; check mode without root: no changes"
apply || die "the second run"
grep -q "changed=[1-9]" "$out" && die "the second run changed something"
check || die "check mode on the configured host"
grep -q "changed=[1-9]" "$out" && die "check mode on the configured host reports changes"

say "the factory's pause: its user stops and starts both boxes' Docker through the script - no password, nothing else"
as_pauser() { guest "sudo -u pauser $*"; }
guest 'sudo /usr/sbin/visudo -cf /etc/sudoers.d/agent-box-pause' >/dev/null || die "the pause's sudo rule does not parse"
as_pauser sudo -n true >/dev/null 2>&1 && die "the pause's user may run anything as root"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker purge >/dev/null 2>&1 && die "the script ran with another word than stop, start or status"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker status >"$out" 2>&1 || die "the pause's status"
grep -qx 'agent: running' "$out" && grep -qx 'agent2: running' "$out" || die "the status does not say both boxes' Docker runs"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker stop >"$out" 2>&1 || die "the pause"
grep -qx 'agent: stopped (was running)' "$out" && grep -qx 'agent2: stopped (was running)' "$out" || die "the pause did not stop both"
[ -z "$(guest 'pgrep -u agent dockerd; pgrep -u agent2 dockerd' || true)" ] || die "a box's Docker still runs after the pause"
[ -z "$(guest 'pgrep -u agent -f paca-acp-bridge; pgrep -u agent2 -f paca-acp-bridge' || true)" ] || die "a bridge still runs after the pause"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker stop >"$out" 2>&1 || die "a second pause"
grep -q 'was running' "$out" && die "a second pause stopped something"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker start >"$out" 2>&1 || die "the resume"
grep -qx 'agent: running (was stopped)' "$out" && grep -qx 'agent2: running (was stopped)' "$out" || die "the resume did not start both"
for _ in $(seq 40); do [ -n "$(bridge_pid)" ] && [ -n "$(bridge_pid2)" ] && break; sleep 1; done
[ -n "$(bridge_pid)" ] && [ -n "$(bridge_pid2)" ] || die "a box's bridge did not come back after the resume"
as_pauser sudo -n /usr/local/lib/agent-box/box-docker start >"$out" 2>&1 || die "a second resume"
grep -q 'was stopped' "$out" && die "a second resume started something"
verify || die "the verification after the pause and the resume"

# From here the plays run from this machine against the VM over ssh: each manual change must be detected.
say "the plays over ssh: no changes, the verification passes, check mode as root reports no changes"
apply || die "the run over ssh"
grep -q "changed=0 " "$out" || die "the run over ssh changed something"
verify || die "the verification over ssh"
apply --check --diff || die "check mode as root on the configured host"
grep -q "changed=0 " "$out" || die "check mode as root on the configured host reports changes"

say "the account's systemd user manager runs in its slice without a login session"
# Every user service of the account is a child of this process. (Read from the process, not started through the
# account's D-Bus session bus: the bare box does not have dbus-user-session.)
[ "$(guest "systemctl is-active user@$uid.service")" = active ] || die "the account's systemd user manager is not running"
where=$(guest "cat /proc/\$(systemctl show -p MainPID --value user@$uid.service)/cgroup")
case $where in *"/user.slice/user-$uid.slice/"*) ;; *) die "the account's systemd user manager runs in the cgroup $where" ;; esac

say "account added to the sudo group by hand: detected, then removed from it"
guest 'sudo usermod -aG sudo agent'
verify_fails "the account in the sudo group" "has supplementary groups"
apply || die "the run"
[ "$(guest 'id -nG agent')" = agent ] || die "still in: $(guest 'id -nG agent')"
verify || die "the verification after the group was removed"

say "sudo rights granted by a sudoers rule: detected"
guest "echo 'agent ALL=(ALL) NOPASSWD: ALL' | sudo tee /etc/sudoers.d/agent-test >/dev/null"
verify_fails "a sudoers rule for the account" "sudo rights for agent"
guest 'sudo rm /etc/sudoers.d/agent-test'
verify || die "the verification after the rule was removed"

say "slice drop-in deleted by hand: detected, then written again"
guest "sudo rm /etc/systemd/system/user-$uid.slice.d/50-agent-box.conf"
verify_fails "no slice drop-in" "The slice drop-in of"
apply || die "the run"
verify || die "the verification after the drop-in was written again"

say "cgroup limits removed by hand, drop-in untouched: detected, then applied again"
guest "sudo systemctl set-property --runtime user-$uid.slice MemoryMax=infinity CPUQuota="
[ "$(slice_cgroup memory.max)" = max ] || die "memory.max was not removed: the next check proves nothing"
[ "$(slice_cgroup cpu.max)" = "max 100000" ] || die "cpu.max was not removed: the next check proves nothing"
verify_fails "no cgroup limits" "memory.max of the slice of"
apply || die "the run"
[ "$(slice_cgroup memory.max)" = 536870912 ] || die "memory.max: $(slice_cgroup memory.max)"
[ "$(slice_cgroup cpu.max)" = "200000 100000" ] || die "cpu.max: $(slice_cgroup cpu.max)"
verify || die "the verification after the limits were applied again"

say "the account's rootless Docker stopped by hand: detected, then started again"
as_agent systemctl --user stop docker
verify_fails "the account's rootless Docker stopped" "rootless dockerd processes of agent"
apply || die "the run"
verify || die "the verification after the account's rootless Docker was started again"

say "container deleted by hand: check mode as root passes and reports the plan; detected; recreated"
as_agent docker rm -f agent-work >/dev/null 2>&1
# The state of a host that has the account and its rootless Docker and never had the container: check mode as root
# must not fail on it (it did, on karabas, 2026-12-24, when the host built the image from a Dockerfile it had not copied).
apply --check --diff || die "check mode as root on a host without the container"
[ "$(guest 'pgrep -u agent -x tini | wc -l')" = 0 ] || die "check mode started the container"
guest 'sudo test ! -e /home/agent/.agent-box' || die "the build context of the hosts that built the image is still there"
verify_fails "no container" "init processes of the container agent-work of agent,"
apply || die "the run"
verify || die "the verification after the container was recreated"

say "the second box's container deleted by hand: detected, then recreated; the first box's container is left as it is"
kept=$(as_agent docker inspect -f '{{.Id}}' agent-work)
as_agent2 docker rm -f agent-work >/dev/null 2>&1
verify_fails "no container in the second box" "init processes of the container agent-work of agent2,"
apply || die "the run"
as_agent2 docker exec agent-work true || die "the second box's container was not recreated"
[ "$(as_agent docker inspect -f '{{.Id}}' agent-work)" = "$kept" ] || die "the first box's container was recreated with the second box's"
verify || die "the verification after the second box's container was recreated"

say "an agent-work tag the host built itself before: removed by the next run, the container keeps running"
image=$(as_agent docker inspect -f '{{.Image}}' agent-work)
as_agent docker tag "$image" agent-work:old-test
[ -n "$(as_agent docker images -q agent-work:old-test)" ] || die "the old tag was not created: the next check proves nothing"
apply || die "the run"
[ -z "$(as_agent docker images -q agent-work:old-test)" ] || die "the old image tag is still there after the run"
as_agent docker exec agent-work true || die "the container does not run after the old tag was removed"
verify || die "the verification after the old tag was removed"

say "a read-only mount that does not exist on the host: refused with a clear error, the container is left as it is"
apply -e '{"agent_box_readonly_mounts":["/srv/none"]}' && die "the run went on with a mount source that does not exist"
grep -q "is not a directory on" "$out" || die "the error does not name the missing directory"
verify || die "the verification after the refused run"

say "a service of the account answers the host itself, and no client elsewhere in the private ranges"
# A server of the account's own on every address of the VM. Asked over loopback, its answers go to 127.0.0.1; asked over
# the VM's LAN address, they go to that address, as they would to another host of the LAN.
guest "sudo -H -u agent setsid -f python3 -m http.server 18090 --directory /home/agent/work >/dev/null 2>&1"
guest "until sudo ss -ltn | grep ':18090 ' >/dev/null; do sleep 0.2; done"
[ "$(from_host http://127.0.0.1:18090/)" = 200 ] || die "the host gets no answer from a service of the account over loopback: $(from_host http://127.0.0.1:18090/)"
[ "$(from_host "http://$lan:18090/")" = 000 ] || die "a service of the account answers a client on a LAN address"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the account can open a connection to the host's loopback"
# nor the other box: its account, and its container
[ "$(from_account2 http://127.0.0.1:18090/)" = 000 ] || die "the second box's account reaches a service of the first box's account over loopback"
[ "$(from_account2 "http://$lan:18090/")" != 200 ] || die "the second box's account reaches a service of the first box's account"
[ "$(from_container2 "http://$lan:18090/")" != 200 ] || die "the second box's container reaches a service of the first box's account"

say "nftables table deleted by hand: detected, then loaded again"
guest 'sudo nft delete table inet agent_box_agent'
[ "$(from_account "http://127.0.0.1:18080/")" = 200 ] || die "deleting the table did not lift the restriction: the next checks prove nothing"
[ "$(from_account2 "http://127.0.0.1:18080/")" = 000 ] || die "deleting the first box's table lifted the second box's restriction"
verify_fails "no nftables table" "nftables table inet agent_box_agent is not loaded"
apply || die "the run"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the loopback is still reachable after the run"
verify || die "the verification after the table was loaded again"

say "the second box's nftables table deleted by hand: detected, then loaded again; the first box's stays loaded"
guest 'sudo nft delete table inet agent_box_agent2'
[ "$(from_account2 "http://127.0.0.1:18080/")" = 200 ] || die "deleting the second box's table did not lift its restriction: the next checks prove nothing"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "deleting the second box's table lifted the first box's restriction"
verify_fails "no nftables table of the second box" "nftables table inet agent_box_agent2 is not loaded"
apply || die "the run"
[ "$(from_account2 "http://127.0.0.1:18080/")" = 000 ] || die "the loopback is still reachable by the second box's account after the run"
verify || die "the verification after the second box's table was loaded again"

say "the rule that answers the host deleted by hand: detected, then loaded again"
guest "sudo nft -a list chain inet agent_box_agent account | awk '/ct state established ip daddr/ {print \$NF}' | xargs -r -I{} sudo nft delete rule inet agent_box_agent account handle {}"
[ "$(from_host http://127.0.0.1:18090/)" = 000 ] || die "deleting the rule changed nothing: the next checks prove nothing"
verify_fails "the answering rule deleted" "ct state established ip daddr 127.0.0.0/8 accept"
apply || die "the run"
[ "$(from_host http://127.0.0.1:18090/)" = 200 ] || die "the host gets no answer from a service of the account after the run"
verify || die "the verification after the rule was loaded again"

say "firewall unit, rules file and table deleted by hand: check mode as root passes and reports the plan; detected; restored"
# The state of a host that has the account, its rootless Docker and the container, and never had the firewall rules:
# check mode as root must not fail on it (it did, on karabas, 2026-12-25: it tried to restart a unit that check mode
# does not install).
guest 'sudo systemctl disable --now agent-box-firewall-agent.service >/dev/null 2>&1; sudo rm -rf /etc/agent-box/agent /etc/systemd/system/agent-box-firewall-agent.service; sudo systemctl daemon-reload'
[ "$(from_account "http://127.0.0.1:18080/")" = 200 ] || die "removing the firewall rules did not lift the restriction: the next checks prove nothing"
apply --check --diff || die "check mode as root on a host without the firewall rules"
grep -q "the real run writes the rules file" "$out" || die "check mode does not report that the rules would be loaded"
guest 'sudo test ! -e /etc/agent-box/agent' || die "check mode wrote the rules file"
[ "$(from_account "http://127.0.0.1:18080/")" = 200 ] || die "check mode loaded the rules"
verify_fails "no firewall rules" "nftables table inet agent_box_agent is not loaded"
apply || die "the run"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the loopback is still reachable after the run"
verify || die "the verification after the rules were restored"

say "the rule that turns connections to toll deleted by hand: detected, then loaded again"
guest "sudo nft -a list chain inet agent_box_agent turn | awk '/every connection to toll/ {print \$NF}' | xargs -r -I{} sudo nft delete rule inet agent_box_agent turn handle {}"
case "$(from_container https://download.docker.com/)" in 2*|3*) die "the container still reaches the internet with the rule deleted: the next checks prove nothing" ;; esac
verify_fails "the turning rule deleted" "dnat ip to $lan:3129"
apply || die "the run"
case "$(from_container https://download.docker.com/)" in 2*|3*) ;; *) die "the container does not reach the internet through toll after the run" ;; esac
verify || die "the verification after the rule was loaded again"

say "a box's toll stopped and its unit removed by hand: check mode as root passes and reports the plan; restored"
# The state of a host whose box has everything but its toll: check mode as root must not fail on it, though it installs
# no unit to start.
guest 'sudo systemctl disable --now toll-agent2.service >/dev/null 2>&1; sudo rm /etc/systemd/system/toll-agent2.service; sudo systemctl daemon-reload'
case "$(from_container2 https://download.docker.com/)" in 2*|3*) die "the second box's container reaches the internet without its toll: the next checks prove nothing" ;; esac
case "$(from_container https://download.docker.com/)" in 2*|3*) ;; *) die "the first box's container lost the internet with the second box's toll" ;; esac
apply --check --diff || die "check mode as root on a host without a box's toll"
grep -q "toll-agent2.service is not installed" "$out" || die "check mode does not report that the box's toll would be installed"
guest 'sudo test ! -e /etc/systemd/system/toll-agent2.service' || die "check mode installed the unit"
apply || die "the run"
case "$(from_container2 https://download.docker.com/)" in 2*|3*) ;; *) die "the second box's container does not reach the internet through its toll after the run" ;; esac
[ "$(guest 'sudo sed -n 2p /var/lib/toll/agent2/state/authority/authority.crt')" = "$cert2" ] || die "the second box's toll came back with another certificate authority"
verify || die "the verification after the box's toll was restored"

say "a container variable dropped from the first box: its container is recreated without it, the second box's is left as it is"
kept=$(as_agent2 docker inspect -f '{{.Id}}' agent-work)
sed 's/^    container_env: {TEST_STANDIN: held-by-toll}$/    container_env: {}/' boxes.yml >"$ctl/boxes-no-variable.yml"
cmp -s boxes.yml "$ctl/boxes-no-variable.yml" && die "the variable was not dropped from the boxes: the next checks prove nothing"
apply -e "@$ctl/boxes-no-variable.yml" || die "the run"
[ -z "$(as_agent docker exec agent-work printenv TEST_STANDIN)" ] || die "a variable dropped from the box is still in the container"
[ "$(as_agent2 docker inspect -f '{{.Id}}' agent-work)" = "$kept" ] || die "the second box's container was recreated for a change to the first box"
apply || die "the run"
[ "$(as_agent docker exec agent-work printenv TEST_STANDIN)" = held-by-toll ] || die "the variable is not back in the container"
apply || die "the run"
grep -q "changed=[1-9]" "$out" && die "a run with nothing changed recreated something"

say "agentmemory's MCP server and hooks: removed by hand, set up again; another address set by hand, replaced; dropped from the box, removed, a hook of the agent's own kept; an MCP server of Hindsight's left from before, removed"
in_work 'claude mcp remove --scope user agentmemory' >/dev/null || die "removing the MCP server by hand"
[ -z "$(agentmemory_mcp)" ] || die "the MCP server was not removed: the next check proves nothing"
in_work "rm /work/.claude/settings.json && rm -r $hooks_dir" || die "removing Claude Code's settings and the hooks by hand"
# Hindsight, the memory before agentmemory: no box names it any more, and a run takes out the server one still has
in_work 'claude mcp add --scope user --transport http hindsight https://internal.test/mcp/test-bank/' >/dev/null || die "setting an MCP server of Hindsight's by hand"
in_work 'claude mcp get hindsight' >/dev/null 2>&1 || die "Hindsight's MCP server was not set: the next check proves nothing"
apply || die "the run"
[ "$(agentmemory_mcp)" = https://internal.test/agentmemory/mcp ] || die "agentmemory's MCP server removed by hand is not set up again"
in_work "test -f $hooks_dir/.complete && test -f $hooks_dir/scripts/session-start.mjs" || die "agentmemory's hooks removed by hand are not fetched again"
[ "$(ours_hooks)" = "$manifest_hooks" ] || die "agentmemory's hooks, removed from Claude Code's settings by hand, are not set up again: $(ours_hooks)"
in_work 'claude mcp get hindsight' >/dev/null 2>&1 && die "an MCP server of Hindsight's, which no box names, is still set up for Claude Code"
in_work 'claude mcp remove --scope user agentmemory' >/dev/null || die "removing the MCP server by hand"
in_work 'claude mcp add --scope user --transport http agentmemory https://internal.test/another/agentmemory/mcp' >/dev/null || die "setting another address by hand"
[ "$(agentmemory_mcp)" = https://internal.test/another/agentmemory/mcp ] || die "the other address was not set: the next check proves nothing"
# a hook of the agent's own beside ours: a run leaves it where it is, with agentmemory and without
in_work 'jq ".hooks.Stop += [{hooks: [{type: \"command\", command: \"true\"}]}]" /work/.claude/settings.json >/work/.cache/settings.json && mv /work/.cache/settings.json /work/.claude/settings.json' \
  || die "adding a hook to Claude Code's settings by hand"
own_hook() { in_work 'jq -c "[.hooks.Stop[].hooks[] | select(.command == \"true\")] | length" /work/.claude/settings.json' 2>/dev/null || true; }
[ "$(own_hook)" = 1 ] || die "the hook was not added: the next checks prove nothing"
apply || die "the run"
[ "$(agentmemory_mcp)" = https://internal.test/agentmemory/mcp ] || die "another address of agentmemory's MCP server, set by hand, is not replaced"
[ "$(ours_hooks)" = "$manifest_hooks" ] || die "agentmemory's hooks beside a hook of the agent's own: $(ours_hooks)"
[ "$(own_hook)" = 1 ] || die "a run took a hook of the agent's own out of Claude Code's settings"
sed '/^    agentmemory: /d' boxes.yml >"$ctl/boxes-no-agentmemory.yml"
cmp -s boxes.yml "$ctl/boxes-no-agentmemory.yml" && die "agentmemory was not dropped from the boxes: the next checks prove nothing"
apply -e "@$ctl/boxes-no-agentmemory.yml" || die "the run"
in_work 'claude mcp get agentmemory' >/dev/null 2>&1 && die "agentmemory's MCP server, dropped from the box, is still set up for Claude Code"
in_work 'grep -q agentmemory-hooks /work/.claude/settings.json' && die "agentmemory's hooks, dropped from the box, are still in Claude Code's settings"
[ "$(own_hook)" = 1 ] || die "the hook of the agent's own went with agentmemory's"
apply || die "the run"
[ "$(agentmemory_mcp)" = https://internal.test/agentmemory/mcp ] || die "agentmemory's MCP server is not back"
[ "$(ours_hooks)" = "$manifest_hooks" ] || die "agentmemory's hooks are not back: $(ours_hooks)"
apply || die "the run"
grep -q "changed=[1-9]" "$out" && die "a run with nothing changed set the memory up again"

say "agent_box_memory_max changed: applied to the cgroup of each box's active slice immediately"
# Raised, not lowered: under 256M the kernel's OOM killer ended the second box's dockerd in the middle of this run
# (2026-12-29), the run's own commands in the container counting against the limit.
apply -e agent_box_memory_max=768M || die "the run"
[ "$(slice_cgroup memory.max)" = 805306368 ] || die "memory.max: $(slice_cgroup memory.max)"
[ "$(slice_cgroup memory.max "$uid2")" = 805306368 ] || die "memory.max of the second box: $(slice_cgroup memory.max "$uid2")"
verify_fails "a limit that differs from the inventory" "memory.max of the slice of"
apply || die "the run"
[ "$(slice_cgroup memory.max)" = 536870912 ] || die "memory.max: $(slice_cgroup memory.max)"
[ "$(slice_cgroup memory.max "$uid2")" = 536870912 ] || die "memory.max of the second box: $(slice_cgroup memory.max "$uid2")"

say "reboot: slice limits, firewall rules, each toll, rootless Docker and the containers are back without a login session"
vagrant reload >"$out" 2>&1 || die "the reboot"
vagrant ssh-config >vm.ssh
# Wait until the system manager and then the accounts' systemd user managers have finished starting.
guest 'sudo systemctl is-system-running --wait' >/dev/null 2>&1 || true
as_agent systemctl --user is-system-running --wait >/dev/null 2>&1 || true
as_agent2 systemctl --user is-system-running --wait >/dev/null 2>&1 || true
as_agent docker exec agent-work true || die "the container was not restarted after the reboot"
as_agent2 docker exec agent-work true || die "the second box's container was not restarted after the reboot"
test_servers
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "after the reboot the account reaches the host's loopback"
[ "$(from_account2 "http://127.0.0.1:18080/")" = 000 ] || die "after the reboot the second box's account reaches the host's loopback"
[ "$(from_container "http://$lan:18081/")" != 200 ] || die "after the reboot the container reaches a LAN port past toll"
case "$(from_container https://download.docker.com/)" in 2*|3*) ;; *) die "after the reboot the container does not reach the internet through toll" ;; esac
case "$(from_container2 https://download.docker.com/)" in 2*|3*) ;; *) die "after the reboot the second box's container does not reach the internet through its toll" ;; esac
[ "$(slice_cgroup memory.max)" = 536870912 ] || die "memory.max after the reboot: $(slice_cgroup memory.max)"
[ "$(slice_cgroup cpu.max)" = "200000 100000" ] || die "cpu.max after the reboot: $(slice_cgroup cpu.max)"
[ "$(slice_cgroup memory.max "$uid2")" = 536870912 ] || die "memory.max of the second box after the reboot: $(slice_cgroup memory.max "$uid2")"
verify || die "the verification after the reboot"

say "another user's home directory made world-accessible: detected"
guest 'sudo chmod 755 /home/vagrant'
verify_fails "a world-accessible home directory" "/home/vagrant"
guest 'sudo chmod 700 /home/vagrant'

say "the account's home directory made world-accessible: detected, then set back to 0700"
guest 'sudo chmod 755 /home/agent'
verify_fails "the account's home directory world-accessible" "home directory of agent"
apply || die "the run"
verify || die "the verification after the home directory was set back"

say "lingering disabled by hand: detected, then enabled again"
guest 'sudo loginctl disable-linger agent'
verify_fails "lingering disabled" "Lingering is not enabled"
apply || die "the run"
verify || die "the verification after lingering was enabled again"

say "a host without agent_box_memory_max: refused, nothing done to it"
HOST_AS=agent-box-test-unmeasured apply -e '{"agent_box_boxes":[{"user":"other","transparent_port":3131,"names_port":10055}]}' && die "the run went on without a memory limit set"
grep -q "has no agent_box_memory_max" "$out" || die "the error does not say what is missing"
guest 'getent passwd other' >/dev/null && die "an account was created on a host without a memory limit set"

say "a box without one of toll's ports, two boxes with one port, two with one account: each refused, nothing done"
apply -e '{"agent_box_boxes":[{"user":"other","transparent_port":3131}]}' && die "the run went on for a box without its name service's port"
grep -q "needs agent_box_boxes" "$out" || die "the error does not say what a box needs"
apply -e '{"agent_box_boxes":[{"user":"other","transparent_port":3131,"names_port":10055},{"user":"another","transparent_port":3132,"names_port":3131}]}' && die "the run went on for two boxes with one port"
grep -q "or a port twice (3131, 3132, 10055, 3131)" "$out" || die "the error does not name the port two boxes share"
apply -e '{"agent_box_boxes":[{"user":"other","transparent_port":3131,"names_port":10055},{"user":"other","transparent_port":3132,"names_port":10056}]}' && die "the run went on for two boxes with one account"
grep -q "names an account twice (other, other)" "$out" || die "the error does not name the account two boxes share"
[ -z "$(guest 'getent passwd other another' || true)" ] || die "an account was created for boxes that were refused"
verify || die "the verification after the refused runs"

say "ops's remove-agent-box.yml on this VM: refused while it is an agent host; then its two boxes removed, nothing of them left, the rest kept"
remove_play() { PYTHONWARNINGS="ignore::UserWarning:ansible._internal._ssh._ssh_agent" ANSIBLE_FORCE_COLOR=0 ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" ANSIBLE_SSH_CONTROL_PATH_DIR="$sockets" "$ops/deploy/ansible/venv/bin/ansible-playbook" "$ops/deploy/ansible/playbooks/remove-agent-box.yml" -e '{"agent_box_remove_users":["agent","agent2"]}' "$@" >"$out" 2>&1; }
# refused for the VM as an agent host (this test's inventory puts it in agent_hosts)
remove_play -i inventory.yml -e agent_box_remove_host=agent-box-test && die "the removal ran on a machine of agent_hosts"
grep -q "is in agent_hosts" "$out" || die "the refusal does not say why"
guest 'getent passwd agent agent2' >/dev/null || die "the refused removal removed an account"
# what is there before, to compare
uids=$(guest 'id -u agent; id -u agent2' | tr '\n' ' ')
failed_before=$(guest 'systemctl --failed --no-legend --plain | sort' || true)
printf 'all:\n  hosts:\n    removed-host:\n      ansible_host: agent-box-test\n      ansible_user: vagrant\n      ansible_ssh_common_args: "-F %s/vm.ssh"\n' "$PWD" >"$ctl/remove-inventory.yml"
remove_play -i "$ctl/remove-inventory.yml" -e agent_box_remove_host=removed-host || die "the removal"
grep -q "failed=0" "$out" || die "the removal had a failed task"
left=$(guest "getent passwd agent agent2 toll; ls -d /home/agent /home/agent2 /etc/toll /etc/agent-box /var/lib/agent-box /var/lib/toll /usr/local/lib/toll 2>/dev/null; sudo nft list tables | grep agent_box; ls /etc/systemd/system | grep -E '^(toll|agent-box-firewall)'; ls /etc/systemd/system/sysinit.target.wants | grep agent-box; ls /var/lib/systemd/linger | grep -x -E 'agent|agent2'; grep -E '^(agent|agent2):' /etc/subuid /etc/subgid; for u in $uids; do ls -d /etc/systemd/system/user-\$u.slice.d 2>/dev/null; ps -o pid= -u \$u; done" || true)
[ -z "$left" ] || die "the removal left: $left"
guest 'getent passwd vagrant >/dev/null && test -d /home/vagrant && test -x /usr/bin/docker' || die "the removal took what is not the boxes'"
failed_after=$(guest 'systemctl --failed --no-legend --plain | sort' || true)
[ "$failed_after" = "$failed_before" ] || die "units failed after the removal: $failed_after (before: $failed_before)"
remove_play -i "$ctl/remove-inventory.yml" -e agent_box_remove_host=removed-host || die "a second removal"
grep -q "failed=0" "$out" || die "a second removal had a failed task"

say "the new host passed: destroying its VM"
vagrant destroy -f >/dev/null 2>&1

# The second VM: a host as karabas was before boxes, set up by the role of that time (one account, one toll, one table of
# firewall rules), then taken to boxes by the role of today. The plays run from this machine over ssh.
say "a host in the layout before boxes: a new VM, set up by the role as it was"
start_vm
machine_docker
test_servers
key_server
mkdir "$ctl/before"
git clone -q https://git.pmon.dev/schnappy/agent-box.git "$ctl/agent-box" 2>"$out" || die "cloning schnappy/agent-box for the role as it was before boxes"
git -C "$ctl/agent-box" archive "$before" ansible.cfg playbooks roles 2>"$out" | tar -C "$ctl/before" -xf - || die "the role as it was before boxes ($before) is not in agent-box's history"
ANSIBLE_CONFIG="$ctl/before/ansible.cfg" run_play -e "@before-boxes.yml" "$ctl/before/playbooks/host.yml" --limit agent-box-test || die "the run of the role as it was before boxes"
uid=$(guest 'id -u agent')
guest 'systemctl is-active --quiet toll.service' || die "the toll of the layout before boxes is not running: the next checks prove nothing"
guest 'sudo nft list table inet agent_box' >/dev/null || die "the table of the layout before boxes is not loaded: the next checks prove nothing"
guest 'sudo test -e /etc/toll/keys/internal.test -a -e /var/lib/agent-box/start.sh -a -d /var/lib/agent-box/paca -a -d /var/lib/toll/state' || die "the files of the layout before boxes are not there: the next checks prove nothing"
cert=$(guest 'sudo sed -n 2p /var/lib/toll/state/authority/authority.crt')
[ "$(key_in_container key-before-boxes)" = "Basic $(printf 'bot:s3cret' | base64)" ] || die "before boxes the container's request did not arrive with the account's key: $(key_in_container key-before-boxes)"
as_agent docker exec agent-work touch /work/made-before-boxes || die "the container of the layout before boxes cannot write to /work"
[ "$(as_agent docker exec agent-work cat /work/ws1/README.md)" = "the test repository" ] || die "before boxes the agent's repository is not in its workspace"

say "check mode as root on that host: passes, reports the plan, changes nothing"
apply --check --diff || die "check mode as root on a host in the layout before boxes"
grep -q "toll-agent.service is not installed" "$out" || die "check mode does not report that the box's toll would be installed"
grep -q "The account agent2 does not exist yet" "$out" || die "check mode does not report that the second box's account does not exist yet"
guest 'systemctl is-active --quiet toll.service' || die "check mode stopped the toll of the layout before boxes"
guest 'sudo nft list table inet agent_box' >/dev/null || die "check mode deleted the table of the layout before boxes"
guest 'sudo test -e /etc/toll/keys/internal.test -a -e /var/lib/agent-box/start.sh -a -d /var/lib/toll/state -a ! -e /etc/toll/agent -a ! -e /etc/agent-box/agent' || die "check mode changed files"
guest 'getent passwd agent2' >/dev/null && die "check mode created the second box's account"

say "the verification on that host: fails, the box has no firewall rules of its own yet"
verify_fails "a host in the layout before boxes" "nftables table inet agent_box_agent is not loaded"

say "the run takes the host to boxes: the account is never without firewall rules, and keeps its toll's certificate authority, its key and its work directory"
# While the run goes on the account asks the host's loopback, five times a second: a connection it gets only while it
# has no firewall rules.
[ "$(from_host http://127.0.0.1:18080/)" = 200 ] || die "the test server does not answer on loopback: the next checks prove nothing"
guest "sudo sh -c 'setsid -f sudo -u agent sh -c \"while [ ! -e /srv/asked.stop ]; do curl -s -m 2 -o /dev/null -w %{http_code}, http://127.0.0.1:18080/; sleep 0.2; done\" >/srv/asked.log 2>&1'"
apply || die "the run on a host in the layout before boxes"
guest 'sudo touch /srv/asked.stop'
[ "$(guest 'grep -o "000," /srv/asked.log | wc -l')" -ge 20 ] || die "the account did not keep asking during the run: the next check proves nothing ($(guest 'cat /srv/asked.log'))"
guest 'grep -q 200 /srv/asked.log' && die "during the run the account was without firewall rules: $(guest 'cat /srv/asked.log')"
verify || die "the verification after the host was taken to boxes"
uid2=$(guest 'id -u agent2')
guest 'systemctl is-active --quiet toll.service' && die "the toll of the layout before boxes still runs"
guest 'sudo nft list table inet agent_box' >/dev/null 2>&1 && die "the table of the layout before boxes is still loaded"
left=$(guest 'sudo ls -d /etc/systemd/system/toll.service /etc/systemd/system/agent-box-firewall.service /etc/systemd/system/sysinit.target.wants/agent-box-firewall.service /etc/systemd/system/multi-user.target.wants/toll.service /etc/toll/settings.yaml /etc/toll/rules.yaml /etc/toll/keys /etc/agent-box/firewall.nft /var/lib/agent-box/toll.crt /var/lib/agent-box/ca-bundle.crt /var/lib/agent-box/start.sh /var/lib/agent-box/paca /var/lib/toll/state 2>/dev/null' || true)
[ -z "$left" ] || die "left of the layout before boxes: $left"
[ "$(guest 'sudo sed -n 2p /var/lib/toll/agent/state/authority/authority.crt')" = "$cert" ] || die "the box's toll did not keep the certificate authority of the layout before boxes"
as_agent docker exec agent-work grep -qF "$cert" /etc/ssl/certs/ca-certificates.crt || die "the box's container does not trust its toll"
as_agent "docker inspect -f '{{range .Mounts}}{{.Source}} {{end}}' agent-work" | grep -F '/var/lib/agent-box/agent/start.sh ' >/dev/null || die "the box's container does not run from the box's own files"
as_agent docker exec agent-work test -e /work/made-before-boxes || die "the box's container lost its work directory"
[ "$(as_agent docker exec agent-work cat /work/ws1/README.md)" = "the test repository" ] || die "the box's container lost its agent's workspace"
[ "$(key_in_container key-of-agent)" = "Basic $(printf 'bot:s3cret' | base64)" ] || die "the box's request did not arrive with its key: $(key_in_container key-of-agent)"
[ "$(key_in_container2 key-of-agent2)" = "Basic $(printf 'bot2:s3cret2' | base64)" ] || die "the new box's request did not arrive with its own key: $(key_in_container2 key-of-agent2)"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the box's account reaches the host's loopback"
[ "$(from_account2 "http://127.0.0.1:18080/")" = 000 ] || die "the new box's account reaches the host's loopback"
case "$(from_container https://download.docker.com/)" in 2*|3*) ;; *) die "the box's container does not reach the internet through its toll" ;; esac

say "a second run on that host: no changes"
apply || die "the second run"
grep -q "changed=0 " "$out" || die "the second run changed something"

say "the table of the layout before boxes loaded again by hand: detected, then removed, the box's own table stays"
guest "sudo sed 's/agent_box_agent/agent_box/g' /etc/agent-box/agent/firewall.nft | sudo nft -f -"
guest 'sudo nft list table inet agent_box' >/dev/null || die "the table was not loaded: the next checks prove nothing"
verify_fails "the table of the layout before boxes" "Left of the layout before boxes"
apply || die "the run"
guest 'sudo nft list table inet agent_box' >/dev/null 2>&1 && die "the table of the layout before boxes is still loaded after the run"
[ "$(from_account "http://127.0.0.1:18080/")" = 000 ] || die "the box's account reaches the host's loopback after the run"
verify || die "the verification after the table was removed"

say "passed: destroying the VM"
vagrant destroy -f >/dev/null 2>&1
rm -f vm.ssh
