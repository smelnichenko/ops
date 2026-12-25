#!/bin/bash
# Every Kubernetes package a minor pins is held - kubeadm, kubelet, kubectl and the minor's kubernetes-cni and
# cri-tools - after a build (setup-kubeadm.yml) and after a minor's upgrade (upgrade-kubeadm.yml): unheld, an apt upgrade
# on the node moved the CNI plugins and crictl past the minor's pins (ten held the first three only, read 2026-10-09).
# The upgrade installs the minor's pair over the held ones (allow_change_held_packages), as it does kubelet's. A build
# installs what the upgrade left: its minor, its apt repository and its pair follow k8s_package_version alone.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 "$PY" - <<'PY'
import re, sys
sys.path.insert(0, "tests/ansible/unit")
from plays import actions, load, plays, tasks  # noqa: E402
fails = 0


def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))


def held(path):
    out = set()
    for t in tasks(load(path)):
        for m, v in actions(t):
            if m.endswith("dpkg_selections") and (v or {}).get("selection") == "hold":
                names = t.get("loop") if "{{ item }}" in str(v.get("name")) else [v.get("name")]
                out |= set(names or [])
    return out


ALL = {"kubeadm", "kubelet", "kubectl", "kubernetes-cni", "cri-tools"}
check("setup-kubeadm.yml holds every Kubernetes package", sorted(held("deploy/ansible/playbooks/setup-kubeadm.yml") & ALL),
      sorted(ALL))
up = "deploy/ansible/playbooks/upgrade-kubeadm.yml"
pinned = {re.sub(r"=.*", "", p) for v in plays(load(up))[0]["vars"]["minor_packages"].values() for p in v}
check("the upgrade's minor packages are kubernetes-cni and cri-tools", sorted(pinned), ["cri-tools", "kubernetes-cni"])
check("upgrade-kubeadm.yml holds them and kubeadm, kubelet, kubectl", sorted(held(up) & ALL), sorted(ALL))
inst = next((v for t in tasks(load(up)) for m, v in actions(t)
             if m.endswith(".apt") and "minor_packages" in str((v or {}).get("name"))), {})
check("  and installs the minor's pair over the held ones", inst.get("allow_change_held_packages"), True)
# A rebuild installs what the upgrade left: setup-kubeadm.yml's minor, apt repository and pair all read off
# k8s_package_version - the one line Renovate's unit moves (the minor written beside it stayed 1.36 under 1.37.4-1.1,
# and cri-tools 1.36.0-1.1 is in the 1.37 repository too) - rendered as Ansible renders the play's own vars and tasks.
from templar import as_loaded, render  # noqa: E402
su = "deploy/ansible/playbooks/setup-kubeadm.yml"
play_vars = plays(load(su))[0]["vars"]
upgrade_pins = plays(load(up))[0]["vars"]["minor_packages"]
check("setup-kubeadm.yml's pair for each minor it lists is upgrade-kubeadm.yml's",
      {m: sorted(f"{k}={v}" for k, v in pair.items()) for m, pair in play_vars["k8s_minor_packages"].items()},
      {m: sorted(upgrade_pins.get(m, [])) for m in play_vars["k8s_minor_packages"]})
repo = next(v for t in tasks(load(su)) for m, v in actions(t)
            if m.endswith(".copy") and (v or {}).get("dest") == "/etc/apt/sources.list.d/kubernetes.list")
inst = next(v for t in tasks(load(su)) for m, v in actions(t)
            if m.endswith(".apt") and "k8s_package_version" in str((v or {}).get("name")))
for package in (play_vars["k8s_package_version"], "1.37.4-1.1"):
    minor = ".".join(package.split(".")[:2])
    given = {**as_loaded(play_vars), "k8s_package_version": package}
    pair = sorted(upgrade_pins.get(minor, []))
    check(f"k8s_package_version {package} alone: the {minor} repository, and the {minor} pair with it",
          (render(repo["content"], **given).split()[-2], sorted(render(n, **given) for n in inst["name"])),
          (f"https://pkgs.k8s.io/core:/stable:/v{minor}/deb/", sorted([f"{x}={package}" for x in ("kubeadm", "kubelet", "kubectl")] + pair)))
print("k8s-package-holds: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY
