#!/bin/bash
# setup-host-hardening.yml's reserved ports: the sysctl line rendered from host_reserved_ports, the ports ten's services
# are known to listen on among them (Hubble's 4244 first: its bind race, the copy 2026-11-20 and 2026-12-11), each inside
# the local port range the same file widens (a port outside it needs no reserving), and the play's check red on a live
# list that lacks one - also on the kernel's merged form and Cilium's NodePorts added, green.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
"$PY" -c 'import ansible, yaml' || { echo "host-reserved-ports: no python3 with ansible and yaml"; exit 2; }
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYHRP'
import re, subprocess, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, as_loaded
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n  got  {got!r}\n  want {want!r}"))
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-host-hardening.yml"))[0]
wanted = play["vars"]["host_reserved_ports"]
(net,) = [t for t in play["tasks"] if t.get("ansible.builtin.copy", {}).get("dest") == "/etc/sysctl.d/90-network.conf"]
conf = render(net["ansible.builtin.copy"]["content"], host_reserved_ports=as_loaded(wanted))
line = re.search(r"^net\.ipv4\.ip_local_reserved_ports\s*=\s*(\S+)$", conf, re.M)
check("90-network.conf: the reserved ports' line rendered", bool(line), True)
def ports(text):
    out = set()
    for part in text.split(","):
        low, _, high = part.partition("-")
        out.update(range(int(low), int(high or low) + 1))
    return out
reserved = ports(line.group(1)) if line else set()
lo, hi = map(int, re.search(r"^net\.ipv4\.ip_local_port_range\s*=\s*(\d+)\s+(\d+)$", conf, re.M).groups())
# ten's fixed listeners (ss -ltn, 2026-12-11), by their service
TEN = {"etcd": [2379, 2380, 2381], "cilium health": [4240], "hubble": [4244], "apiserver": [6443],
       "consul": [8300, 8301, 8302, 8500, 8503, 8600], "node_exporter": [9100], "operator": [9234, 9891, 9963],
       "smartctl_exporter": [play["vars"]["smartctl_exporter_port"]], "envoy": [9878, 9964], "agent": [9879, 9890],
       "kubelet": [10248, 10250], "controller-manager": [10257], "scheduler": [10259], "glusterd": [24007]}
for service, ps in TEN.items():
    check(f"reserved: {service} {ps}", [p for p in ps if p not in reserved], [])
check("every reserved port inside the local port range it is kept out of", sorted(p for p in reserved if not lo <= p <= hi), [])
check("NodePorts reserved (as Cilium reserves them)", {30000, 32767} <= reserved, True)
# the play's check, as the play runs it
(task,) = [t for t in play["tasks"] if t.get("name") == "The node's own services' ports reserved"]
script = "deploy/ansible/playbooks/" + render(task["ansible.builtin.script"]["cmd"], host_reserved_ports=as_loaded(wanted)).split()[0]
arg = ",".join(map(str, wanted))
def run(live):
    r = subprocess.run([sys.executable, script, arg, live], capture_output=True, text=True)
    return r.returncode, r.stdout.strip()
merged = "2379-2381,4240,4244,6443,8300-8302,8500,8503,8600,9100,9234,9633,9878-9879,9890-9891,9962-9965,10248-10259,24007-24008,30000-32767"
check("check: the kernel's merged list -> green", run(merged)[0], 0)
check("check: Cilium's NodePorts added again -> green", run(merged + ",30000-32767")[0], 0)
rc, out = run(merged.replace(",4244", ""))
check("check: Hubble's 4244 missing -> red, naming it", (rc, "4244" in out), (1, True))
rc, out = run("")
check("check: nothing reserved (the file never loaded) -> red", rc, 1)
check("check: the rendered argument as the play quotes it is the list", render(task["ansible.builtin.script"]["cmd"], host_reserved_ports=as_loaded(wanted)).split()[1].strip("'"), arg)
print("host-reserved-ports: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYHRP
