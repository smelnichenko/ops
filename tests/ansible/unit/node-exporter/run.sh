#!/bin/bash
# setup-host-hardening.yml's node_exporter: the unit as rendered for production - bound to the node's LAN address (not
# every interface), the root filesystem and /boot kept while the kubelet's and containerd's per-pod mounts are left out
# (Go's regexp and Python's agree on this pattern), the download checked against the pinned sha256 and the binary
# replaced only when the version differs; the check at the end reads the root filesystem's free space. And
# smartctl_exporter's download as node_exporter's (its pinned sha256, the checked file unpacked); both downloads retried.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import yaml, jinja2, ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
PYTHONDONTWRITEBYTECODE=1 exec "$PY" - <<'PY_NODEEXP'
import re, shlex, sys, yaml, jinja2
fails = 0
def check(name, got, want):
    global fails
    print(("PASS " if got == want else "FAIL ") + name)
    if got != want:
        print(f"    got:  {got!r}\n    want: {want!r}")
        fails += 1
play = yaml.safe_load(open("deploy/ansible/playbooks/setup-host-hardening.yml"))[0]
v = dict(play["vars"])
tasks = {t["name"]: t for t in play["tasks"]}
env = jinja2.Environment(undefined=jinja2.StrictUndefined)
# the play's vars resolved as production's inventory leaves them (no node_ip_override)
for _ in range(3):
    v = {k: env.from_string(x).render(**v) if isinstance(x, str) else x for k, x in v.items()}
unit = env.from_string(tasks["Write node_exporter systemd unit"]["ansible.builtin.copy"]["content"]).render(**v)
# ExecStart and its continuation lines (each ending in a backslash)
lines = []
for l in unit.split("ExecStart=", 1)[1].splitlines():
    lines.append(l.strip().rstrip("\\"))
    if not l.rstrip().endswith("\\"):
        break
start = " ".join(lines)
args = shlex.split(start)
flag = lambda f: next((a.split("=", 1)[1] for a in args if a.startswith(f + "=")), None)
check("bound to ten's LAN address on 9100", flag("--web.listen-address"), "192.168.11.2:9100")
check("runs unprivileged", "DynamicUser=true" in unit, True)
check("the textfile collector reads the jobs' results (the offsite git mirror's last good run)",
      flag("--collector.textfile.directory"), "/var/lib/node_exporter/textfile")
td = tasks["The node_exporter textfile directory - root's, each job's file its own"]["ansible.builtin.file"]
check("  its directory root's, 0755, made before the unit", (env.from_string(td["path"]).render(**v), td["state"], td["owner"], td["group"],
      td["mode"], list(tasks).index("The node_exporter textfile directory - root's, each job's file its own")
      < list(tasks).index("Write node_exporter systemd unit")),
      ("/var/lib/node_exporter/textfile", "directory", "root", "root", "0755", True))
exclude = re.compile(flag("--collector.filesystem.mount-points-exclude"))
kept = ["/", "/boot", "/boot/efi", "/var", "/opt", "/var/lib/kubelet"]
gone = ["/dev", "/proc", "/sys", "/run/credentials/x.service", "/var/lib/kubelet/pods/u/volumes/kubernetes.io~csi/v/mount",
        "/run/containerd/io.containerd.runtime.v2.task/k8s.io/id/rootfs", "/var/lib/containerd/io.containerd.grpc.v1.cri/x",
        "/run/netns/cni-1"]
check("the root filesystem and its peers kept", [m for m in kept if exclude.search(m)], [])
check("per-pod and pseudo mounts left out", [m for m in gone if not exclude.search(m)], [])
# Cilium's per-pod veths (lxc*) out of netdev and netclass; the node's own interfaces in
for f in ("--collector.netdev.device-exclude", "--collector.netclass.ignored-devices"):
    rx = re.compile(flag(f) or "^$never")
    check(f"{f}: the pods' lxc veths out, the node's own interfaces in",
          ([d for d in ("lxc4a1b2c3d4e5f", "lxc_health") if not rx.search(d)],
           [d for d in ("enp3s0", "eno1", "br0", "cilium_host", "cilium_vxlan", "lo") if rx.search(d)]), ([], []))
get = tasks["Download node_exporter, its checksum checked"]["ansible.builtin.get_url"]
check("the download checked against the pinned sha256", env.from_string(get["checksum"]).render(**v),
      "sha256:" + v["node_exporter_sha256"])
check("  a 64-hex sha256 pinned", bool(re.fullmatch(r"[0-9a-f]{64}", v["node_exporter_sha256"])), True)
check("  the release asset of the pinned version", env.from_string(get["url"]).render(**v),
      f"https://github.com/prometheus/node_exporter/releases/download/v{v['node_exporter_version']}/"
      f"node_exporter-{v['node_exporter_version']}.linux-amd64.tar.gz")
check("the binary replaced only on another version",
      tasks["Move node_exporter into place"]["when"], "_node_exporter_version.stdout != node_exporter_version")
check("the unpack reads the checked file, not the URL",
      tasks["Unpack node_exporter"]["ansible.builtin.unarchive"]["src"], "{{ _node_exporter_tmp.path }}/{{ node_exporter_archive_name }}")
# smartctl_exporter's download as node_exporter's: get_url against its pinned sha256 (unarchive from a URL checks
# nothing), the unpack reading the checked file; both downloads retried (one GitHub 618 ended a copy build, 2026-12-01)
sget = tasks["Download smartctl_exporter, its checksum checked"]["ansible.builtin.get_url"]
check("smartctl_exporter's download checked against its pinned sha256", env.from_string(sget["checksum"]).render(**v),
      "sha256:" + v["smartctl_exporter_sha256"])
check("  a 64-hex sha256 pinned", bool(re.fullmatch(r"[0-9a-f]{64}", v["smartctl_exporter_sha256"])), True)
check("  the release asset of the pinned version", env.from_string(sget["url"]).render(**v),
      "https://github.com/prometheus-community/smartctl_exporter/releases/download/"
      f"v{v['smartctl_exporter_version']}/smartctl_exporter-{v['smartctl_exporter_version']}.linux-amd64.tar.gz")
check("  the unpack reads the checked file, not the URL",
      tasks["Unpack smartctl_exporter"]["ansible.builtin.unarchive"]["src"], "{{ _smartctl_tmp.path }}/{{ smartctl_exporter_archive_name }}")
check("  in a preview too, as the unpack reads the file (the move into place skipped there)",
      (tasks["Download smartctl_exporter, its checksum checked"].get("check_mode"), tasks["Unpack smartctl_exporter"].get("check_mode"),
       "not ansible_check_mode" in tasks["Move smartctl_exporter into place"]["when"]), (False, False, True))
sys.path.insert(0, "tests/ansible/unit")
from templar import condition  # noqa: E402
inst = tasks["The installed smartctl_exporter at the pinned version"]
check("smartctl_exporter's installed binary must report the pinned version - the copy's proof of a unit moving it (no SMART "
      "device there: the service never starts)",
      [condition(inst["failed_when"], _smartctl_installed={"stdout": out}, smartctl_exporter_version="0.14.0") for out in ("0.14.0", "0.13.0", "")],
      [False, True, True])
names = [t["name"] for t in play["tasks"]]
check("  after the move into place, in a run that changes things (a preview moves nothing)",
      (names.index("Move smartctl_exporter into place") < names.index("The installed smartctl_exporter at the pinned version"),
       inst["when"]), (True, "not ansible_check_mode"))
check("  read with the same command the play reads the installed version with",
      inst["ansible.builtin.shell"].strip().splitlines()[-1] == tasks["Check installed smartctl_exporter version"]["ansible.builtin.shell"].strip().splitlines()[-1],
      True)
play = open("deploy/ansible/playbooks/setup-host-hardening.yml").read()
check("both exporters' versions tracked by Renovate from their GitHub releases (where the binary and its checksum come from)",
      ["# renovate: datasource=github-releases depName=%s versioning=semver\n    %s_version:" % (dep, var) in play
       for dep, var in (("prometheus-community/smartctl_exporter", "smartctl_exporter"),
                        ("prometheus/node_exporter", "node_exporter"))],
      [True, True])
dl = [tasks[n] for n in ("Download node_exporter, its checksum checked", "Download smartctl_exporter, its checksum checked")]
check("both downloads retried until they succeed (a bounded number of times)",
      [(t.get("retries", 0) >= 1, t.get("delay", 0) >= 1, t.get("until", "").endswith("is succeeded"),
        t["register"] in t.get("until", "")) for t in dl], [(True, True, True, True)] * 2)
verify = tasks["Verify node_exporter serves the root filesystem, on the pinned version"]["until"]
check("the check at the end reads /'s free space", "'mountpoint=\"/\"'" in verify and "node_filesystem_avail_bytes" in verify, True)
sys.path.insert(0, "tests/ansible/unit")
from templar import condition  # noqa: E402
FS = 'node_filesystem_avail_bytes{device="/dev/sda1",fstype="ext4",mountpoint="/"} 1e+10'
BI = lambda ver: 'node_exporter_build_info{branch="HEAD",goversion="go1.24",revision="x",version="%s"} 1' % ver
body = lambda *lines: {"status": 200, "content": "\n".join(lines)}
check("  and the pinned version running, by its own build_info - another version, or none named, not yet (a binary left in "
      "place served the old one)",
      [condition(verify, _node_exporter_check=b, node_exporter_version="1.13.1") for b in (
          body(FS, BI("1.13.1")), body(FS, BI("1.12.1")), body(FS), body(FS, BI("1.13.10")), body(FS, '# HELP x version="1.13.1"'))],
      [True, False, False, False, False])
svc = tasks["Enable + start node_exporter"]["ansible.builtin.systemd"]
st = lambda b, u: env.from_string(svc["state"]).render(_node_exporter_bin={"changed": b}, _node_exporter_unit={"changed": u})
check("restarted on a new binary or a new unit, else only started (a changed flag takes effect now)",
      [st(True, False), st(False, True), st(False, False)], ["restarted", "restarted", "started"])
check("  enabled, the unit re-read", (svc.get("enabled"), svc.get("daemon_reload")), (True, True))
print("node-exporter: " + ("ALL-PASS" if fails == 0 else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY_NODEEXP
