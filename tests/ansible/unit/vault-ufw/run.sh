#!/bin/bash
# setup-vault-pi.yml's firewall for Vault's cluster port (8201: request forwarding and HA between the two Vaults): open
# to the two Pis only. 8200 (the API) opened to both Pis too: setup-consul's step-down reads both Vaults from the Pi
# holding the root token (today through an older LAN-wide rule, the operator's to close).
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PYVU'
import sys
import yaml
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
play = next(p for p in yaml.safe_load(open("deploy/ansible/playbooks/setup-vault-pi.yml"))
            if any("UFW default deny" == t.get("name") for t in p.get("tasks") or []))
tasks = play["tasks"]
cluster = [t for t in tasks if "community.general.ufw" in t and str(t["community.general.ufw"].get("port")) == "8201"]
check("8201 opened to both Pis alone (their addresses, one rule each)",
      [(t["community.general.ufw"].get("from_ip"), sorted(str(x) for x in t.get("loop") or [])) for t in cluster],
      [("{{ item }}", ["{{ hostvars['pi1']['ansible_host'] }}", "{{ hostvars['pi2']['ansible_host'] }}"])])
api = [t for t in tasks if "community.general.ufw" in t
       and str(t["community.general.ufw"].get("port")) == "8200" and "ansible_host" in str(t)]
check("8200 opened to both Pis (their addresses, one rule each)",
      [sorted(str(x) for x in t.get("loop") or []) for t in api],
      [["{{ hostvars['pi1']['ansible_host'] }}", "{{ hostvars['pi2']['ansible_host'] }}"]])
print("vault-ufw: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYVU
