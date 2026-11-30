#!/bin/bash
# Plan 132's volumes:
# - setup-volumes.yml: the disk guard (empty - on; holding anything - refused unless named exactly); the LV's fstab line
#   only ever written after its mount; the migration's copy (real rsync: sparse files, hard links; a copy that missed a
#   file fails the second pass); the rescue that puts the old directory back; the pool's metrics.
# - tasks/node-containers-stop.yml: the order (kubelet, each container, the sandboxes, containerd) and the refusal while
#   a process holds a file under the volumes.
# - volumes-snapshot.yml: its arguments, take's guards (the pool's reserve, one snapshot at a time), merge's guards (named,
#   the unit reverted first) and the merge's order.
# - The Taskfile's production tasks, the copy's second disk and each inventory's data disk.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
exec "$PY" - <<'PY_VOLUMES'
import atexit, json, os, re, shutil, stat, subprocess, sys, tempfile, time
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import condition, render  # noqa: E402
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
work = tempfile.mkdtemp()
atexit.register(shutil.rmtree, work, True)
def flat(ts):
    for t in ts or []:
        yield t
        for k in ("block", "rescue", "always"):
            yield from flat(t.get(k))
SV = yaml.safe_load(open("deploy/ansible/playbooks/setup-volumes.yml"))[0]
S = list(flat(SV["tasks"]))
st = lambda name: next(t for t in S if str(t.get("name", "")).startswith(name))
V = SV["vars"]
def stubs(d, names, record):
    os.makedirs(d, exist_ok=True)
    for n in names:
        p = os.path.join(d, n)
        open(p, "w").write(f'#!/bin/sh\necho "{n} $*" >> "{record}"\n')
        os.chmod(p, 0o755)

# ── the disk guard ───────────────────────────────────────────────────────────────────────────────────────────────
g = st("A disk that holds anything")["ansible.builtin.assert"]["that"]
empty = ["disk /dev/vdb disk"]
holding = ["disk /dev/nvme0n1 disk", "disk /dev/nvme0n1p1 part ext4 /mnt/storage"]
whole_fs = ["disk /dev/vdb disk ext4"]
check("the disk guard: the volume group there - on; an empty disk - on; a disk holding a filesystem - refused, unless "
      "named exactly (another device named - refused); a filesystem on the whole disk - refused",
      [condition(g, _has_vg=True, _disk_content=holding, volumes_disk="/dev/nvme0n1"),
       condition(g, _has_vg=False, _disk_content=empty, volumes_disk="/dev/vdb"),
       condition(g, _has_vg=False, _disk_content=holding, volumes_disk="/dev/nvme0n1"),
       condition(g, _has_vg=False, _disk_content=holding, volumes_disk="/dev/nvme0n1", volumes_wipe="/dev/nvme0n1"),
       condition(g, _has_vg=False, _disk_content=holding, volumes_disk="/dev/nvme0n1", volumes_wipe="/dev/nvme1n1"),
       condition(g, _has_vg=False, _disk_content=whole_fs, volumes_disk="/dev/vdb")],
      [True, True, False, True, False, False])
rs = st("Read the state")["ansible.builtin.set_fact"]
lines = ["vg=no", "mounted=/dev/mapper/data-volumes", "held=yes"] + holding
check("the state read: the mount's source, the volumes held, the disk's lines",
      (render(rs["_mounted_from"], _state={"stdout_lines": lines}), render(rs["_held"], _state={"stdout_lines": lines}),
       render(rs["_has_vg"], _state={"stdout_lines": lines})),
      ("/dev/mapper/data-volumes", True, False))
check("the thin LV never overcommitted: a share of the pool (60%), the pool 90% of the volume group, 2 GB of metadata; "
      "errors when full set by lvchange after the pool exists (lvcreate refuses it for a thin pool - the copy, 2026-11-30)",
      (V["volumes_lv_percent_of_pool"], V["volumes_pool_percent_of_vg"],
       st("The thin pool")["ansible.builtin.command"]["argv"][-5:], "--errorwhenfull" in json.dumps(st("The thin pool")),
       st("The pool errors when full")["ansible.builtin.command"]["argv"][:3]),
      (60, 90, ["--poolmetadatasize", "{{ volumes_metadata_size }}", "-n", "{{ volumes_pool }}", "{{ volumes_vg }}"], False,
       ["lvchange", "--errorwhenfull", "y"]))
ewf = st("The pool errors when full")
check("errors-when-full on a run again: already set (rc 5, said) - not a failure; any other refusal - failed; set now - changed",
      [condition(ewf["failed_when"], _ewf={"rc": 5, "stderr": "  Error when full is already set for data/pool."}),
       condition(ewf["failed_when"], _ewf={"rc": 5, "stderr": "  Volume group \"data\" not found"}),
       condition(ewf["changed_when"], _ewf={"rc": 0, "stderr": ""})], [False, True, True])
check("each piece made only when missing - a run stopped half-way (the volume group made, no pool) taken up again",
      [st(n).get("when") for n in ("The physical volume and the volume group", "The thin pool", "The thin LV", "Its filesystem")]
      + [st("The volume group, the thin pool and the LV").get("when")],
      ["not _has_vg", "not _has_pool", "not _has_lv", "not _has_fs", None])
sl = ["vg=yes", "pool=no", "lv=no", "fs=", "mounted=", "held=yes", "disk /dev/vdb disk LVM2_member"]
check("the state read: a volume group without its pool - the pool, the LV and the filesystem all still to make",
      [render(rs[k], _state={"stdout_lines": sl}) for k in ("_has_vg", "_has_pool", "_has_lv", "_has_fs")], [True, False, False, False])

# ── the fstab line only after its mount ──────────────────────────────────────────────────────────────────────────
writers = [t for t in S if "ansible.builtin.shell" in t and ">> /etc/fstab" in t["ansible.builtin.shell"]["cmd"]]
order = []
for t in writers:
    cmd = t["ansible.builtin.shell"]["cmd"]
    order.append(cmd.index("mount {{ volumes_device }} {{ volumes_mount }}") < cmd.index(">> /etc/fstab"))
check("the LV's fstab line written only by the two tasks that mount it, each after its mount; no lineinfile on fstab "
      "(a line before the copy would mount the empty LV over the volumes at a reboot)",
      (sorted(t["name"].split(" - ")[0] for t in writers), order,
       [t["name"] for t in S if t.get("ansible.builtin.lineinfile", {}).get("path") == "/etc/fstab"]),
      (["Fresh", "The old directory aside, the LV mounted in its place"], [True, True], []))

# ── the copy, against real rsync ─────────────────────────────────────────────────────────────────────────────────
def tree(src):
    os.makedirs(os.path.join(src, "pvc-1_ns_pg"), exist_ok=True)
    open(os.path.join(src, "pvc-1_ns_pg", "data"), "w").write("rows" * 1000)
    os.link(os.path.join(src, "pvc-1_ns_pg", "data"), os.path.join(src, "pvc-1_ns_pg", "data.link"))
    with open(os.path.join(src, "pvc-1_ns_pg", "sparse"), "wb") as f:
        f.seek(50 * 1024 * 1024); f.write(b"x")
cp = st("The volumes copied")["ansible.builtin.shell"]["cmd"]
def copy(src, dst, path=None):
    env = dict(os.environ)
    if path: env["PATH"] = path + ":" + env["PATH"]
    r = subprocess.run(["bash", "-c", render(cp, volumes_mount=src, volumes_staging=dst)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout + r.stderr
real = shutil.which("rsync")
if real is None:
    # CI's image (git.pmon.dev/schnappy/ansible-lint) has no rsync: said, not hidden - the checks run where it is
    print("SKIP the copy against real rsync (hard links, sparse files, a missed file caught): no rsync in this image")
else:
    src, dst = os.path.join(work, "src"), os.path.join(work, "dst"); os.makedirs(dst); tree(src)
    rc, out = copy(src, dst)
    got = (rc, "copied in" in out)
    if rc == 0:
        d = os.stat(os.path.join(dst, "pvc-1_ns_pg", "data")); sp = os.stat(os.path.join(dst, "pvc-1_ns_pg", "sparse"))
        got += (d.st_nlink, sp.st_blocks * 512 < 1024 * 1024)
    check("the copy: every file, hard links kept as links, a sparse file kept sparse; the second pass finds nothing",
          got, (0, True, 2, True))
    # a copy that missed a file: an rsync that skips one on its real pass - the second (dry) pass finds it
    sk = os.path.join(work, "skip"); os.makedirs(sk)
    open(os.path.join(sk, "rsync"), "w").write(f'#!/bin/sh\ncase "$*" in *-aHAXSn*) exec {real} "$@";; *) exec {real} --exclude=sparse "$@";; esac\n')
    os.chmod(os.path.join(sk, "rsync"), 0o755)
    dst2 = os.path.join(work, "dst2"); os.makedirs(dst2)
    rc2, out2 = copy(src, dst2, sk)
    check("a copy that missed a file: the second pass names it and the step fails", (rc2 != 0, "sparse" in out2), (True, True))

# ── the rescue: the old directory back in service ────────────────────────────────────────────────────────────────
resc = st("Failed - the old directory back in service")["ansible.builtin.shell"]["cmd"]
mnt, aside = os.path.join(work, "lpp"), os.path.join(work, "lpp.pre-lvm")
os.makedirs(aside); open(os.path.join(aside, "pvc-x"), "w").write("data"); os.makedirs(mnt)   # as just after the mv and mkdir
fstab = os.path.join(work, "fstab"); open(fstab, "w").write("/dev/mapper/data-volumes /x ext4 defaults 0 2\nUUID=1 / ext4 defaults 0 1\n")
rec = os.path.join(work, "rescue.rec"); sb = os.path.join(work, "rbin")
stubs(sb, ["systemctl", "umount"], rec)
open(os.path.join(sb, "findmnt"), "w").write("#!/bin/sh\nexit 1\n"); os.chmod(os.path.join(sb, "findmnt"), 0o755)
script = render(resc, volumes_mount=mnt, volumes_aside=aside, volumes_staging=os.path.join(work, "stg"),
                volumes_device="/dev/mapper/data-volumes").replace("/etc/fstab", fstab)
subprocess.run(["bash", "-c", script], env={**os.environ, "PATH": sb + ":" + os.environ["PATH"]}, capture_output=True)
check("the rescue: the old directory back at the path, the LV's fstab line gone, containerd and kubelet started",
      (os.path.exists(os.path.join(mnt, "pvc-x")), os.path.exists(aside), open(fstab).read().count("data-volumes"),
       open(rec).read().strip()),
      (True, False, 0, "systemctl start containerd kubelet"))

# ── the stop: its order, and nothing left holding a file ─────────────────────────────────────────────────────────
NS = yaml.safe_load(open("deploy/ansible/playbooks/tasks/node-containers-stop.yml"))[0]["ansible.builtin.shell"]["cmd"]
vm = os.path.join(work, "vol"); os.makedirs(vm); open(os.path.join(vm, "f"), "w").write("x")
srec = os.path.join(work, "stop.rec"); sbin = os.path.join(work, "sbin")
stubs(sbin, ["systemctl"], srec)
open(os.path.join(sbin, "crictl"), "w").write(f'#!/bin/sh\necho "crictl $*" >> "{srec}"\ncase "$1" in ps) echo c1;; pods) echo p1;; esac\n')
os.chmod(os.path.join(sbin, "crictl"), 0o755)
# findmnt lists two subPath bind mounts (and the volume itself) until umount has been called on them
fm = os.path.join(work, "fm.state")
open(os.path.join(sbin, "findmnt"), "w").write(f"""#!/bin/sh
echo /opt/local-path-provisioner
[ -e "{fm}.a" ] || echo /var/lib/kubelet/pods/u1/volume-subpaths/pvc-1/prometheus/2
[ -e "{fm}.b" ] || echo /var/lib/kubelet/pods/u1/volume-subpaths/pvc-1/prometheus/2/x
""")
open(os.path.join(sbin, "umount"), "w").write(f"""#!/bin/sh
echo "umount $*" >> "{srec}"
case "$1" in *prometheus/2) touch "{fm}.a";; *prometheus/2/x) touch "{fm}.b";; esac
""")
for f in ("findmnt", "umount"): os.chmod(os.path.join(sbin, f), 0o755)
stop = lambda: subprocess.run(["bash", "-c", render(NS, volumes_mount=vm, volumes_stop_grace_s=120)],
                              env={**os.environ, "PATH": sbin + ":" + os.environ["PATH"]}, capture_output=True, text=True)
r1 = stop()
calls = open(srec).read().split("\n")[:-1]
holder = subprocess.Popen(["sleep", "30"], stdin=open(os.path.join(vm, "f")))
time.sleep(0.2)
r2 = stop()
holder.kill()
check("the stop: kubelet, then each container (graceful), then the sandboxes, then containerd; a process still holding a "
      "file under the volumes - refused, its pid named",
      (r1.returncode, calls, r2.returncode, str(holder.pid) in r2.stderr),
      (0, ["systemctl stop kubelet", "crictl ps -q", "crictl --timeout 300s stop --timeout 120 c1", "crictl pods -q",
           "crictl --timeout 300s stopp p1", "systemctl stop containerd",
           "umount /var/lib/kubelet/pods/u1/volume-subpaths/pvc-1/prometheus/2/x",
           "umount /var/lib/kubelet/pods/u1/volume-subpaths/pvc-1/prometheus/2"], 1, True))
r0 = stop()   # the subPath mounts gone (unmounted above), no process holding a file
check("the stop with no subPath bind mount left and nothing holding a file - done (grep finding none is no failure)",
      (r0.returncode, r0.stderr.strip()), (0, ""))
for f in (fm + ".a", fm + ".b"):
    if os.path.exists(f): os.remove(f)
open(os.path.join(sbin, "umount"), "w").write(f'#!/bin/sh\necho "umount $*" >> "{srec}"\n')   # an umount that does nothing
r3 = stop()
check("kubelet's subPath bind mounts unmounted deepest first, the volume itself left; one still mounted after - refused, counted",
      (r3.returncode, "2 kubelet subPath bind mounts still mounted" in r3.stderr), (1, True))
NSP = NS
check("the stop in parallel, each request given 300 s (crictl's 2 s default cut StopPodSandbox off; one by one took 11 "
      "minutes on the copy)",
      [l.split("|")[1].strip() for l in NSP.splitlines() if l.strip().startswith("crictl ") and "|" in l],
      ["xargs -r -P 16 -n 1 crictl --timeout 300s stop --timeout {{ volumes_stop_grace_s }} > /dev/null",
       "xargs -r -P 16 -n 1 crictl --timeout 300s stopp > /dev/null"])
check("the migration and the merge both stop through that one task",
      [any(t.get("ansible.builtin.include_tasks") == "tasks/node-containers-stop.yml" for t in flat(p["tasks"]))
       for p in (SV, yaml.safe_load(open("deploy/ansible/playbooks/volumes-snapshot.yml"))[0])], [True, True])

# ── the pool's metrics ───────────────────────────────────────────────────────────────────────────────────────────
ms = render(st("The pool's metrics")["ansible.builtin.copy"]["content"], node_exporter_textfile_dir="/x", volumes_vg="data")
py = ms.split("python3 -c '", 1)[1].rsplit("' > \"$out.tmp\"", 1)[0]
now = time.strftime("%Y-%m-%d %H:%M:%S +0000", time.gmtime(time.time() - 3600))
sample = {"report": [{"lv": [
    {"vg_name": "data", "lv_name": "pool", "lv_attr": "twi-aotz--", "origin": "", "data_percent": "12.50", "metadata_percent": "1.20", "lv_time": now},
    {"vg_name": "data", "lv_name": "volumes", "lv_attr": "Vwi-aotz--", "origin": "", "data_percent": "20.83", "metadata_percent": "", "lv_time": now},
    {"vg_name": "data", "lv_name": "pre-x", "lv_attr": "Vwi---tz-k", "origin": "volumes", "data_percent": "20.8", "metadata_percent": "", "lv_time": now}]}]}
mo = subprocess.run(["python3", "-c", py], input=json.dumps(sample), capture_output=True, text=True).stdout
age = re.search(r'lvm_thin_snapshot_age_seconds\{vg="data",lv="pre-x",origin="volumes"\} (\d+)', mo)
check("the metrics: the pool's data and metadata use, each snapshot's age (an hour here); the volumes LV no snapshot",
      ('lvm_thin_pool_data_percent{vg="data",lv="pool"} 12.50' in mo, 'lvm_thin_pool_metadata_percent{vg="data",lv="pool"} 1.20' in mo,
       bool(age) and 3590 <= int(age.group(1)) <= 3700, 'lv="volumes"' in mo),
      (True, True, True, False))

# ── volumes-snapshot.yml ─────────────────────────────────────────────────────────────────────────────────────────
VS = yaml.safe_load(open("deploy/ansible/playbooks/volumes-snapshot.yml"))[0]
T = list(flat(VS["tasks"]))
vt = lambda name: next(t for t in T if str(t.get("name", "")).startswith(name))
a = vt("An action and a snapshot's name")["ansible.builtin.assert"]["that"]
check("its arguments: take/remove/merge with a pre-<unit> name - on; another action, no name, a name not pre-<unit> - refused",
      [condition(a, action="take", name="pre-scylladb-2026.2"), condition(a, action="merge", name="pre-x"),
       condition(a, action="drop", name="pre-x"), condition(a, action="take"), condition(a, action="take", name="volumes")],
      [True, True, False, False, False])
lvs = json.dumps({"report": [{"lv": [{"lv_name": "pool", "lv_attr": "twi", "origin": "", "data_percent": "50.00"},
                                     {"lv_name": "volumes", "lv_attr": "Vwi", "origin": "", "data_percent": "20"},
                                     {"lv_name": "pre-a", "lv_attr": "Vwi", "origin": "volumes", "data_percent": "20"}]}]})
rd = vt("Read them")["ansible.builtin.set_fact"]
check("the pool's use and the snapshots read from lvs",
      (render(rd["_pool_pct"], _lvs={"stdout": lvs}, volumes_pool="pool"), render(rd["_snapshots"], _lvs={"stdout": lvs}, volumes_lv="volumes")),
      (50.0, ["pre-a"]))
tk = vt("Take - the pool has its reserve")["ansible.builtin.assert"]["that"]
check("take: the pool at 50% and no snapshot - on; at 50.1% - refused; a snapshot there - refused (one at a time)",
      [condition(tk, _pool_pct=50.0, _snapshots=[], volumes_take_max_pool_percent=50),
       condition(tk, _pool_pct=50.1, _snapshots=[], volumes_take_max_pool_percent=50),
       condition(tk, _pool_pct=10.0, _snapshots=["pre-a"], volumes_take_max_pool_percent=50)], [True, False, False])
mg = vt("Merge - named, and the unit reverted")["ansible.builtin.assert"]["that"]
check("merge: named exactly and the unit reverted - on; not named, another name, not reverted - refused",
      [condition(mg, name="pre-a", confirm="pre-a", unit_reverted="true"), condition(mg, name="pre-a", unit_reverted="true"),
       condition(mg, name="pre-a", confirm="pre-b", unit_reverted="true"), condition(mg, name="pre-a", confirm="pre-a")],
      [True, False, False, False])
mc = vt("The LV unmounted and deactivated")["ansible.builtin.shell"]["cmd"]
mb = os.path.join(work, "mbin")
def merge(active_after_tries=0, snapshot_left=False):
    """the merge script against stubs: lvchange -an fails `active_after_tries` times (udev holding the device), the
    snapshot gone after the merge unless `snapshot_left`"""
    rec = os.path.join(work, "merge.rec")
    if os.path.exists(rec): os.remove(rec)
    cnt = os.path.join(work, "an.count"); open(cnt, "w").write("0")
    stubs(mb, ["umount", "lvconvert", "mount", "udevadm"], rec)
    open(os.path.join(mb, "lsblk"), "w").write("#!/bin/sh\necho ' 253:9'\n")
    open(os.path.join(mb, "lvchange"), "w").write(f"""#!/bin/sh
echo "lvchange $*" >> "{rec}"
case "$*" in *"--activate n"*) n=$(cat "{cnt}"); echo $((n + 1)) > "{cnt}"; [ "$n" -ge {active_after_tries} ] || exit 5;; esac
""")
    open(os.path.join(mb, "lvs"), "w").write(f"""#!/bin/sh
case "$*" in *lv_active*) n=$(cat "{cnt}"); [ "$n" -gt {active_after_tries} ] || echo active; exit 0;; esac
{"exit 0" if snapshot_left else "exit 5"}
""")
    for f in ("lsblk", "lvchange", "lvs"): os.chmod(os.path.join(mb, f), 0o755)
    r = subprocess.run(["bash", "-c", render(mc, volumes_mount="/opt/lpp", volumes_vg="data", volumes_lv="volumes", name="pre-a",
                                             volumes_device="/dev/mapper/data-volumes").replace("sleep 1", "true")],
                       env={**os.environ, "PATH": mb + ":" + os.environ["PATH"]}, capture_output=True, text=True)
    return r, [l for l in open(rec).read().split("\n")[:-1] if not l.startswith("lvchange --activate n")], open(rec).read().count("--activate n")
r, calls, tries = merge()
check("the merge: unmounted, udev settled, deactivated, merged, activated, mounted - in that order",
      (r.returncode, calls, tries),
      (0, ["umount /opt/lpp", "udevadm settle", "lvconvert --merge data/pre-a", "lvchange --activate y data/volumes", "mount /opt/lpp"], 1))
r, calls, tries = merge(active_after_tries=3)
check("the merge: the LV held a moment after the umount (udev) - retried until it deactivates, then merged",
      (r.returncode, tries, "lvconvert --merge data/pre-a" in calls), (0, 4, True))
r, calls, tries = merge(active_after_tries=99)
check("the merge: the LV still held after 20 s - failed before any merge, the holders listed",
      (r.returncode != 0, tries, "lvconvert --merge data/pre-a" in calls, "still active after 20 s" in r.stderr), (True, 20, False, True))
r, calls, tries = merge(snapshot_left=True)
check("the merge: the snapshot still there after it - failed, said", (r.returncode != 0, "still there" in r.stderr), (True, True))

# ── the wiring ───────────────────────────────────────────────────────────────────────────────────────────────────
tasks = yaml.safe_load(open("Taskfile.yml"))["tasks"]
check("the production tasks: a prompt each, production's inventory, their playbook",
      [(bool(tasks[n].get("prompt")), "inventory/production.yml" in tasks[n]["cmds"][0] and p in tasks[n]["cmds"][0])
       for n, p in (("deploy:volumes", "setup-volumes.yml"), ("deploy:volumes:snapshot", "volumes-snapshot.yml"))],
      [(True, True), (True, True)])
inv = lambda f: yaml.safe_load(open(f"deploy/ansible/inventory/{f}.yml"))["all"]["hosts"]["target"].get("volumes_disk")
check("each target names its data disk; the copy's kubeadm VM has a second disk",
      (inv("production"), inv("vagrant"), 'v.storage :file, size: "40G"' in open("Vagrantfile").read()),
      ("/dev/nvme0n1", "/dev/vdb", True))
print(f"volumes: {'ALL-PASS' if fails == 0 else str(fails) + ' FAILED'}")
sys.exit(1 if fails else 0)
PY_VOLUMES
