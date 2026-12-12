#!/bin/bash
# Plan 132's volumes:
# - setup-volumes.yml: the disk guard (empty - on; holding anything - refused unless named exactly); the LV's fstab line
#   only ever written after its mount; the migration's copy (real rsync: sparse files, hard links; a copy that missed a
#   file fails the second pass); the rescue that puts the old directory back; the pool's metrics.
# - tasks/node-containers-stop.yml: the order (kubelet, each container, the sandboxes, containerd) and the refusal while
#   a process holds a file under the volumes.
# - volumes-snapshot.yml: its arguments, take's guards (the pool's reserve, one snapshot at a time), merge's guards (named,
#   the unit reverted first) and the merge's order; the CNPG clusters that archive to a store recorded and fenced before
#   anything stops (every instance's PostgreSQL down, a failed or empty listing no proof), still fenced after the start;
#   finish refused unless each archives under a new serverName and is still fenced (or unfenced by an earlier finish),
#   then the fences lifted, every replica streaming, a base backup each with archiving working, the record gone.
# - The Taskfile's production tasks, the copy's second disk and each inventory's data disk.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
exec "$PY" - <<'PY_VOLUMES'
import atexit, datetime, json, os, re, shutil, stat, subprocess, sys, tempfile, time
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
blank = {"report": [{"lv": [
    {"vg_name": "data", "lv_name": "pool", "lv_attr": "twi---tz--", "origin": "", "data_percent": "", "metadata_percent": "", "lv_time": now}]}]}
mb = subprocess.run(["python3", "-c", py], input=json.dumps(blank), capture_output=True, text=True).stdout
check("the metrics: a pool whose use reads blank (inactive, unreadable) - no line for it, never 0 (a 0 would clear the pool alerts; none fires LvmThinMetricsMissing)",
      ("lvm_thin_pool_data_percent{" in mb, "lvm_thin_pool_metadata_percent{" in mb), (False, False))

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
      [condition(tk, _pool_pct=50.0, _snapshots=[], volumes_take_max_pool_percent=50, _records={"matched": 0}),
       condition(tk, _pool_pct=50.1, _snapshots=[], volumes_take_max_pool_percent=50, _records={"matched": 0}),
       condition(tk, _pool_pct=10.0, _snapshots=["pre-a"], volumes_take_max_pool_percent=50, _records={"matched": 0})], [True, False, False])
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
check("finish is an action", condition(a, action="finish", name="pre-a"), True)

# ── the merge's CNPG clusters: fenced across it, each under its new archive before the fence lifts ─────────────────
# A kubectl played by a state file: the Clusters (each archiving through the Barman Cloud plugin as production's do -
# one without a store, one whose serverName is its name, one with a backup section of volume snapshots alone), each
# instance's container and PostgreSQL (up for some probes after its
# fence, or for ever), the data on each volume (its PG_VERSION, standby.signal or not). It answers only the calls the
# playbook makes - an unknown jsonpath or an exec into another container fails - and refuses a fence while the record
# is missing, and a fence lifted before the record says unfenced. Every call logged.
kb = os.path.join(work, "kbin"); os.makedirs(kb, exist_ok=True)
KSTATE, KLOG = os.path.join(work, "k.json"), os.path.join(work, "k.log")
RECORD = os.path.join(work, "rec", "pre-a.json")
FENCE_JP = "jsonpath={.metadata.annotations.cnpg\\.io/fencedInstances}"
RUN_JP = 'jsonpath={.status.containerStatuses[?(@.name=="postgres")].state.running.startedAt}'
PROBE = "cat /var/lib/postgresql/data/pgdata/PG_VERSION; if [ -e /var/lib/postgresql/data/pgdata/standby.signal ]; then echo standby; else echo primary; fi"
open(os.path.join(kb, "kubectl"), "w").write(f"""#!{sys.executable}
import json, os, sys
a = sys.argv[1:]
s = json.load(open({KSTATE!r}))
open({KLOG!r}, "a").write(" ".join(a) + "\\n")
def save(): json.dump(s, open({KSTATE!r}, "w"))
def die(m): sys.exit("kubectl stub: " + m + ": " + repr(a))
if a[:3] != ["--kubeconfig", "/etc/kubernetes/admin.conf", "--request-timeout=60s"]: die("not the playbook's kubectl")
a = a[3:]
ns = a[a.index("-n") + 1] if "-n" in a else None
if ns: i = a.index("-n"); a = a[:i] + a[i + 2:]
def cl(ref): return s["clusters"][ns + "/" + ref.split("/", 1)[1]]
if a[:2] == ["get", "--raw"]: sys.exit(0 if s.get("readyz", True) else 1)
if a[0] == "annotate":
    if "--dry-run=server" in a: sys.exit("the CNPG webhook is not answering" if s.get("webhook_down") else 0)
    c = cl([x for x in a if x.startswith("clusters.")][0]); an = c["metadata"].setdefault("annotations", {{}})
    kv = a[-1]
    if kv.endswith("-"):
        if not json.load(open({RECORD!r})).get("unfenced"): die("a fence lifted before the record says unfenced")
        if s.get("unfence_fail") == ns + "/" + c["metadata"]["name"]: sys.exit("the server is currently unable to handle the request")
        an.pop(kv[:-1], None)
    else:
        if not os.path.exists({RECORD!r}): die("a fence before the record")
        k, v = kv.split("=", 1); an[k] = v
    save(); sys.exit(0)
if a[0] == "exec":
    pod = a[1].split("/")[-1]
    if a[2:5] != ["-c", "postgres", "--"]: die("an exec not into the postgres container")
    cmd = a[5:]
    if cmd == ["pg_isready", "-q", "-h", "/controller/run"]:
        n = s["pg"].get(ns + "/" + pod, 0)
        c = s["clusters"][ns + "/" + pod.rsplit("-", 1)[0]]
        if c["metadata"].get("annotations", {{}}).get("cnpg.io/fencedInstances") != '["*"]' or n < 0: sys.exit(0)
        if n > 0: s["pg"][ns + "/" + pod] = n - 1; save(); sys.exit(0)
        sys.exit(2)
    if cmd == ["sh", "-c", {PROBE!r}]:
        d = s["data"].get(ns + "/" + pod)
        if d is None: sys.exit("error: container not found")
        print(d[0]); print(d[1]); sys.exit(0)
    if cmd[:3] == ["psql", "-qAt", "-c"] and "pg_stat_replication" in cmd[3]:
        print(s["streaming"].get(ns + "/" + pod, "0")); sys.exit(0)
    die("an unknown exec")
if a[0] == "get" and a[1] == "pods":
    if s.get("pods_fail"): sys.exit("the server is currently unable to handle the request")
    sel = a[a.index("-l") + 1]
    if not sel.endswith(",cnpg.io/podRole=instance") or a[-2:] != ["-o", "name"]: die("not the instances' listing")
    print("\\n".join("pod/" + p for p in s["pods"].get(ns + "/" + sel.split(",")[0].split("=")[1], []))); sys.exit(0)
if a[0] == "get" and a[1].startswith("pod/"):
    if a[2:] != ["-o", {RUN_JP!r}]: die("an unknown pod read")
    print("" if a[1][4:] in s.get("stopped_containers", []) else "2026-12-01T00:00:00Z", end=""); sys.exit(0)
if a[0] == "get" and a[1] == "clusters.postgresql.cnpg.io" and a[2:] == ["-A", "-o", "json"]:
    print(json.dumps({{"items": list(s["clusters"].values())}})); sys.exit(0)
if a[0] == "get" and a[1].startswith("clusters.postgresql.cnpg.io/"):
    if s.get("cluster_read_fail"): sys.exit("the server is currently unable to handle the request")
    c = cl(a[1])
    if s.get("unhealthy", 0) > 0 and c["status"].get("phase"):
        s["unhealthy"] -= 1; save(); c = dict(c, status=dict(c["status"], phase="Waiting for the instances to become active"))
    if a[2:] == ["-o", "json"]: print(json.dumps(c)); sys.exit(0)
    if a[2:] == ["-o", {FENCE_JP!r}]: print(c["metadata"].get("annotations", {{}}).get("cnpg.io/fencedInstances", ""), end=""); sys.exit(0)
die("an unknown get")
""")
os.chmod(os.path.join(kb, "kubectl"), 0o755)
open(os.path.join(kb, "lvs"), "w").write(f"""#!/bin/sh
[ -z "$LVS_FAIL" ] || exit 5
[ "$*" = "--noheadings -o lv_time data/pre-a" ] || {{ echo "lvs stub: $*" >&2; exit 3; }}
echo '  2026-12-01 00:00:00 +0000'
""")
os.chmod(os.path.join(kb, "lvs"), 0o755)
TAKEN = int(datetime.datetime(2026, 12, 1, tzinfo=datetime.timezone.utc).timestamp())
BARMAN = "barman-cloud.cloudnative-pg.io"
def cnpg(name, ns, instances, server=None, store=True, primary=None, major=18, backup=None):
    # a store: the Barman Cloud plugin's entry - its ObjectStore, the archive's name its serverName parameter (unset: the
    # cluster's); a backup section given instead (volume snapshots, an in-tree store) - no entry
    pl = [{"name": BARMAN, "isWALArchiver": True,
           "parameters": {"barmanObjectName": name + "-objectstore", **({"serverName": server} if server else {})}}] if store and backup is None else None
    p = primary or name + "-1"
    return {"metadata": {"name": name, "namespace": ns},
            "spec": {"instances": instances, **({"backup": backup} if backup is not None else {}), **({"plugins": pl} if pl else {})},
            "status": {"phase": "Cluster in healthy state", "readyInstances": instances, "currentPrimary": p, "targetPrimary": p,
                       "pgDataImageInfo": {"majorVersion": major}}}
def kstate(**over):
    s = {"clusters": {"prod/pg": cnpg("pg", "prod", 2, "pg-pg18"), "infra/gr": cnpg("gr", "infra", 1),
                      "test/t": cnpg("t", "test", 1, store=False),
                      "snap/v": cnpg("v", "snap", 1, backup={"volumeSnapshot": {"className": "csi"}})},
         "pods": {"prod/pg": ["pg-1", "pg-2"], "infra/gr": ["gr-1"], "test/t": ["t-1"], "snap/v": ["v-1"]},
         "pg": {"prod/pg-1": 2, "prod/pg-2": 1, "infra/gr-1": 0},
         "data": {"prod/pg-1": ["18", "primary"], "prod/pg-2": ["18", "standby"], "infra/gr-1": ["18", "primary"]},
         "streaming": {"prod/pg-1": "1", "infra/gr-1": "0"}}
    s.update(over); json.dump(s, open(KSTATE, "w"))
    for f in (KLOG, RECORD):
        if os.path.exists(f): os.remove(f)
def edit(fn):
    st = json.load(open(KSTATE)); fn(st); json.dump(st, open(KSTATE, "w"))
def run_task(name, waits=60, env=None, **over):
    cmd = render(vt(name)["ansible.builtin.shell"]["cmd"], volumes_kubectl="kubectl --kubeconfig /etc/kubernetes/admin.conf --request-timeout=60s",
                 volumes_record=RECORD, volumes_vg="data", name="pre-a", volumes_fence_wait_s=waits, volumes_ready_wait_s=waits,
                 volumes_pgdata="/var/lib/postgresql/data/pgdata", volumes_new_server_name_py=V["volumes_new_server_name_py"], **over)
    for z in ("sleep 2", "sleep 5"): cmd = cmd.replace(z, "true")
    r = subprocess.run(["bash", "-c", cmd], env={**os.environ, "PATH": kb + ":" + os.environ["PATH"], **(env or {})}, capture_output=True, text=True)
    return r, (open(KLOG).read().splitlines() if os.path.exists(KLOG) else []), json.load(open(KSTATE))
V = VS["vars"]
READ, FENCE, WEND, STILL = ("Read them (refused", "The CNPG clusters that archive to a store recorded, then fenced",
                            "The window's end recorded", "The API server back, and every recorded CNPG cluster still fenced")
CHECK, LIFT = "Finish - each recorded CNPG cluster under its new serverName", "Finish - the fences lifted"
def read(**k):
    r, log, s = run_task(READ, **k)
    return r, (json.loads(r.stdout) if r.returncode == 0 else None)
def fence(read_out=None, **k):
    """the read, then the fence given its output - as the playbook hands it (CNPG_READ)"""
    if read_out is None:
        r0, read_out = read()
        assert r0.returncode == 0, r0.stderr
    return run_task(FENCE, env={"CNPG_READ": json.dumps(read_out)}, **k)
fenced_of = lambda s: {k: c["metadata"].get("annotations", {}).get("cnpg.io/fencedInstances") for k, c in s["clusters"].items()}

# the name regex: no trailing or doubled separator (a Backup or a path from it would be refused after the fences)
check("a snapshot's name: dots and dashes between letters and digits - on; one trailing, doubled, or upper case - refused",
      [condition(a, action="take", name=n) for n in ("pre-scylladb-2026.2", "pre-a", "pre-a.", "pre-a..b", "pre-a-", "pre-A")],
      [True, True, False, False, False, False])

# the read (take and merge)
kstate()
r, out = read()
check("the read: each cluster with a Barman Cloud plugin entry (its serverName parameter, or its name), its new name - the snapshot's name and UTC minute; one without a store, one backing up otherwise, left out",
      (r.returncode, out),
      (0, {"snapshot": "pre-a", "taken": TAKEN, "cnpg": [
          {"namespace": "prod", "name": "pg", "serverName": "pg-pg18", "newServerName": "pg-pg18-pre-a-202612010000"},
          {"namespace": "infra", "name": "gr", "serverName": "gr", "newServerName": "gr-pre-a-202612010000"}]}))
kstate(); edit(lambda st: st["clusters"]["prod/pg"]["spec"]["plugins"][0]["parameters"].update(serverName="pg-pg18-pre-scylladb-2026.2-202611300912"))
r, out = read()
check("the read: an earlier merge's suffix replaced, never stacked", out["cnpg"][0]["newServerName"], "pg-pg18-pre-a-202612010000")
kstate(); edit(lambda st: st["clusters"].update({"x/p": cnpg("p", "x", 1, store=False, backup={"barmanObjectStore": {"destinationPath": "s3://postgres-backups/", "serverName": "p-pg18"}})}))
r, out = read()
check("the read: a cluster archiving through CNPG's in-tree barmanObjectStore - refused, named (its serverName lives elsewhere; never passed over unfenced)",
      (r.returncode != 0, "x/p archive WAL otherwise than through the Barman Cloud plugin" in r.stderr, r.stdout), (True, True, ""))
kstate(); edit(lambda st: st["clusters"].update({"x/p": dict(cnpg("p", "x", 1, store=False), spec={"instances": 1, "plugins": [{"name": "other.example.io", "isWALArchiver": True}]})}))
r, out = read()
check("the read: a cluster archiving through another plugin - refused, named",
      (r.returncode != 0, "x/p archive WAL otherwise than through the Barman Cloud plugin" in r.stderr, r.stdout), (True, True, ""))
kstate(); edit(lambda st: st["clusters"]["infra/gr"]["spec"]["plugins"][0].pop("isWALArchiver"))
r, out = read()
check("the read: a Barman Cloud plugin entry that does not archive WAL (base backups alone, under its serverName) - recorded all the same",
      (r.returncode, [c["name"] for c in (out or {}).get("cnpg", [])]), (0, ["pg", "gr"]))
kstate(); edit(lambda st: st["clusters"]["prod/pg"]["metadata"].update(annotations={"cnpg.io/fencedInstances": '["pg-2"]'}))
r, out = read()
check("the read: a cluster fenced by someone else - refused, named (finish would lift that fence)",
      (r.returncode != 0, "prod/pg fenced by someone else" in r.stderr), (True, True))
kstate(); edit(lambda st: st["clusters"]["prod/pg"]["metadata"].update(annotations={"cnpg.io/fencedInstances": '["*"]'}))
os.makedirs(os.path.dirname(RECORD), exist_ok=True)
json.dump({"cnpg": [{"namespace": "prod", "name": "pg"}]}, open(RECORD, "w"))
r, out = read()
check("the read: this merge's own fence, from a run of it stopped earlier (its record names the cluster) - taken up again", r.returncode, 0)
kstate(); edit(lambda st: st["clusters"]["prod/pg"]["metadata"].update(annotations={"cnpg.io/fencedInstances": '["*"]'}))
r, out = read()
check("the read: a whole-cluster fence no record of this merge names - refused", r.returncode != 0, True)
kstate()
r, out = read(env={"LVS_FAIL": "1"})
check("the read: the snapshot's time not read - failed (never today's midnight from an empty date)",
      (r.returncode != 0, "time of snapshot pre-a not read" in r.stderr, r.stdout), (True, True, ""))
kstate()
r, out = read()
tk_msg = render(vt("Taken")["ansible.builtin.debug"]["msg"][1], _cnpg=out)
check("take: the serverNames a merge would need printed, each old -> new, to open their pull requests before a merge",
      ("prod/pg pg-pg18 -> pg-pg18-pre-a-202612010000" in " ".join(tk_msg.split()), "infra/gr gr -> gr-pre-a-202612010000" in " ".join(tk_msg.split()),
       "BEFORE a merge" in tk_msg), (True, True, True))
rb = vt("Take or merge - the CNPG clusters")
check("a take refused by the read drops the snapshot it took; a merge refused drops nothing",
      ([t["ansible.builtin.command"]["argv"] for t in rb["rescue"] if "ansible.builtin.command" in t], rb["rescue"][0].get("when"),
       rb["when"]), ([["lvremove", "--yes", "{{ volumes_vg }}/{{ name }}"]], "action == 'take'", "action in ['take', 'merge']"))
names = [t.get("name", "") for t in VS["tasks"]]
check("the read before the merge's block, after the take's snapshot",
      names.index("Take - one snapshot of every volume") < names.index(rb["name"]) < names.index("Merge - the volumes back to the snapshot"), True)

# the fence
kstate()
r, log, s = fence()
check("merge: the fence step succeeds on the fixture (the record written before the first fence - the stub refuses one before it)",
      (r.returncode, r.stderr), (0, ""))
rec = json.load(open(RECORD)) if os.path.exists(RECORD) else {"cnpg": [], "taken": None, "fenced": 0}
check("merge: each fenced (the clusters without a store not), every instance probed until its PostgreSQL is down",
      (r.returncode, fenced_of(s), sorted(set(l.split()[6] for l in log if "pg_isready" in l)), s["pg"]),
      (0, {"prod/pg": '["*"]', "infra/gr": '["*"]', "test/t": None, "snap/v": None}, ["pod/gr-1", "pod/pg-1", "pod/pg-2"],
       {"prod/pg-1": 0, "prod/pg-2": 0, "infra/gr-1": 0}))
check("merge: the record - the read's clusters and names, the snapshot's time, the time of the fence",
      (rec["cnpg"], rec["taken"], abs(rec["fenced"] - time.time()) < 60),
      ([{"namespace": "prod", "name": "pg", "serverName": "pg-pg18", "newServerName": "pg-pg18-pre-a-202612010000"},
        {"namespace": "infra", "name": "gr", "serverName": "gr", "newServerName": "gr-pre-a-202612010000"}], TAKEN, True))
dry = [i for i, l in enumerate(log) if "--dry-run=server" in l]
real = [i for i, l in enumerate(log) if " annotate " in l and "--dry-run=server" not in l]
check("merge: CNPG's webhook asked for every fence (a server dry run) before any is set",
      (len(dry), len(real), bool(dry) and bool(real) and max(dry) < min(real)), (2, 2, True))
kstate(webhook_down=True)
r, log, s = fence()
check("merge: CNPG's webhook not answering - failed with nothing recorded and nothing fenced",
      (r.returncode != 0, os.path.exists(RECORD), fenced_of(s)["prod/pg"]), (True, False, None))
kstate(stopped_containers=["pg-2"])
r, log, s = fence()
check("merge: an instance whose postgres container is not running counts as down - never probed, no refusal",
      (r.returncode, any("pod/pg-2 -c postgres -- pg_isready" in l for l in log)), (0, False))
kstate(pg={"prod/pg-1": -1, "prod/pg-2": 0, "infra/gr-1": 0})
r, log, s = fence(waits=1)
check("merge: a PostgreSQL still up past the wait - failed, the instance named (the stop comes after)",
      (r.returncode != 0, "prod/pg: pg-1 still runs PostgreSQL" in r.stderr), (True, True))
kstate(pods_fail=True)
r, log, s = fence()
check("merge: the instances' listing failed - failed, never 'fenced' with nothing waited for", (r.returncode != 0, "fenced:" in r.stdout), (True, False))
kstate(pods={"prod/pg": [], "infra/gr": ["gr-1"]})
r, log, s = fence()
check("merge: a cluster with no instance pod listed - failed, said", (r.returncode != 0, "prod/pg: no instance pod listed" in r.stderr), (True, True))
kstate(); fence()
r, log, s = run_task(WEND)
check("merge: the window's end recorded once every container has stopped (the backups up to it hold the undone history)",
      (r.returncode, abs(json.load(open(RECORD)).get("stopped", 0) - time.time()) < 60, os.path.exists(RECORD + ".tmp")), (0, True, False))
mt = [t.get("name", "") for t in vt("Merge - the volumes back to the snapshot")["block"]]
pos = lambda p: [i for i, n in enumerate(mt) if n.startswith(p)][0]
check("merge: the fence, then every container stopped, the window's end, the merge, the start, the fence checked, the message",
      [pos(FENCE), pos("Every container stopped"), pos(WEND), pos("The LV unmounted"), pos("Containerd and kubelet"), pos(STILL), pos("Merged")]
      == sorted([pos(FENCE), pos("Every container stopped"), pos(WEND), pos("The LV unmounted"), pos("Containerd and kubelet"), pos(STILL), pos("Merged")]),
      True)
kstate(); fence()
r, log, s = run_task(STILL)
check("merge: after the start, every recorded cluster still fenced - said", (r.returncode, r.stdout.split()), (0, ["prod/pg", "infra/gr"]))
edit(lambda st: st["clusters"]["infra/gr"]["metadata"].update(annotations={}))
r, log, s = run_task(STILL)
check("merge: a cluster no longer fenced after the start - failed, named", (r.returncode != 0, "infra/gr is no longer fenced" in r.stderr), (True, True))
kstate(); fence(); edit(lambda st: st.update(readyz=False))
r, log, s = run_task(STILL, waits=1)
check("merge: the API server not back - failed by its deadline", (r.returncode != 0, "API server not ready" in r.stderr), (True, True))
mm = " ".join(" ".join(render(m, name="pre-a", _merge={"stdout": "merged in 1 s"}, _still_fenced={"stdout_lines": ["prod/pg"]},
                              _cnpg={"cnpg": rec["cnpg"]}).split()) for m in vt("Merged")["ansible.builtin.debug"]["msg"])
check("merge: the message - still fenced, the pull requests opened before it to merge now (woodpecker's in its plugin entry), each name old -> new, then finish",
      ("Still fenced, PostgreSQL down: prod/pg" in mm, "opened before this merge" in mm, "prod/pg pg-pg18 -> pg-pg18-pre-a-202612010000" in mm,
       "action=finish -e name=pre-a" in mm, "the Barman Cloud plugin entry's serverName parameter in woodpecker's manifest" in mm),
      (True, True, True, True, True))

# the rescue: nothing started unless the volume is mounted from the LV
rs = render(vt("Failed - the volume mounted if it can be")["ansible.builtin.shell"]["cmd"], volumes_vg="data", volumes_lv="volumes",
            volumes_mount="/opt/lpp", volumes_device="/dev/null")
def rescue(source):
    rb_ = os.path.join(work, "rbin"); rec_ = os.path.join(work, "rescue.rec")
    if os.path.exists(rec_): os.remove(rec_)
    stubs(rb_, ["lvchange", "mount", "systemctl"], rec_)
    open(os.path.join(rb_, "findmnt"), "w").write(f"#!/bin/sh\necho 'findmnt' >> '{rec_}'\n[ -n '{source}' ] || exit 1\necho '{source}'\n")
    os.chmod(os.path.join(rb_, "findmnt"), 0o755)
    r = subprocess.run(["bash", "-c", rs], env={**os.environ, "PATH": rb_ + ":" + os.environ["PATH"]}, capture_output=True, text=True)
    return r, open(rec_).read()
r, calls = rescue("/dev/null")
check("the rescue: the volume mounted from the LV - containerd and kubelet started", (r.returncode, "systemctl start containerd kubelet" in calls), (0, True))
r, calls = rescue("")
check("the rescue: the volume not mounted from the LV - nothing started, said (the stores would start on an empty directory)",
      (r.returncode != 0, "systemctl" in calls, "left stopped" in r.stderr), (True, False, True))

# finish
fin = [t for t in VS["tasks"] if str(t.get("name", "")).startswith(("Finish - ", "Finished"))]
fnames = [t["name"] for t in fin]
check("finish: its tasks in order - the record, the checks, the lift, the message - each on finish alone",
      ([fnames.index(n) for n in ("Finish - the merge's record", "Finish - a merge of this snapshot left its record, and merged it",
        "Finish - the record read", "Finish - the record", [n for n in fnames if n.startswith("Finish - the Pi restore check")][0],
        [n for n in fnames if n.startswith(CHECK)][0], [n for n in fnames if n.startswith(LIFT)][0], "Finished")] == list(range(8)),
       {t.get("when") for t in fin}), (True, {"action == 'finish'"}))
fa = vt("Finish - a merge of this snapshot left its record")["ansible.builtin.assert"]["that"]
check("finish: refused without the merge's record, and while the snapshot is still there (nothing merged)",
      [condition(fa, _record={"stat": {"exists": e}}, name="pre-a", _snapshots=sn) for e, sn in ((True, []), (False, []), (True, ["pre-a"]))],
      [True, False, False])
pa = vt("Finish - the Pi restore check")["ansible.builtin.assert"]["that"]
check("finish: refused while the Pi restore check still names an old archive; its new name - on",
      [condition(pa, volumes_pi_restore_check_pg_server=srv, _rec={"cnpg": rec["cnpg"]}) for srv in ("pg-pg18", "pg-pg18-pre-a-202612010000")],
      [False, True])
def renamed(**names):
    def f(st):
        for k, v in names.items(): st["clusters"][k.replace("_", "/")]["spec"]["plugins"][0]["parameters"]["serverName"] = v
    edit(f)
NEW = dict(prod_pg="pg-pg18-pre-a-202612010000", infra_gr="gr-pre-a-202612010000")
kstate(); fence()
r, log, s = run_task(CHECK)
check("finish: no serverName changed - refused, each named with the one it needs",
      (r.returncode != 0, "prod/pg archives under pg-pg18, not pg-pg18-pre-a-202612010000" in r.stderr, "infra/gr archives under gr, not" in r.stderr),
      (True, True, True))
renamed(prod_pg="pg-pg17", infra_gr=NEW["infra_gr"])
r, log, s = run_task(CHECK)
check("finish: a changed name that is not the one recorded (an old archive's) - refused", (r.returncode != 0, "prod/pg archives under pg-pg17" in r.stderr), (True, True))
renamed(**NEW)
r, log, s = run_task(CHECK)
check("finish: every one under its new name, fenced, its primary data where CNPG names it - on", (r.returncode, r.stderr), (0, ""))
st0 = json.load(open(KSTATE)); st0["clusters"]["prod/pg"]["spec"]["backup"] = {"barmanObjectStore": {"serverName": NEW["prod_pg"]}}
st0["clusters"]["prod/pg"]["spec"].pop("plugins"); json.dump(st0, open(KSTATE, "w"))
r, log, s = run_task(CHECK)
check("finish: one moved off the Barman Cloud plugin (its new name in an in-tree barmanObjectStore) - refused, its archive unread (-)",
      (r.returncode != 0, "prod/pg archives under -, not pg-pg18-pre-a-202612010000" in r.stderr), (True, True))
kstate(); fence(); renamed(**NEW)
edit(lambda st: st["clusters"]["prod/pg"]["metadata"].update(annotations={}))
r, log, s = run_task(CHECK)
check("finish: one unfenced by hand before this finish - refused (its replicas may have mixed the histories)",
      (r.returncode != 0, "prod/pg is not fenced" in r.stderr), (True, True))
r0 = json.load(open(RECORD)); r0["unfenced"] = True; json.dump(r0, open(RECORD, "w"))
r, log, s = run_task(CHECK)
check("finish: unfenced by an earlier finish (its record says so) - on, a finish run again", r.returncode, 0)
kstate(); fence(); renamed(**NEW)
edit(lambda st: st["clusters"]["prod/pg"]["status"].update(currentPrimary="pg-2", targetPrimary="pg-2"))
r, log, s = run_task(CHECK)
check("finish: CNPG naming as primary an instance whose data is now a replica's (a switchover during the unit) - refused, both named",
      (r.returncode != 0, "prod/pg: primary data on [pg-1], CNPG names pg-2" in r.stderr), (True, True))
kstate(); fence(); renamed(**NEW)
edit(lambda st: st["clusters"]["prod/pg"]["status"].update(targetPrimary="pg-2"))
r, log, s = run_task(CHECK)
check("finish: a switchover under way (target not current) - refused", (r.returncode != 0, "target pg-2" in r.stderr), (True, True))
kstate(); fence(); renamed(**NEW)
edit(lambda st: st["data"].update({"prod/pg-1": ["17", "primary"], "prod/pg-2": ["17", "standby"]}))
r, log, s = run_task(CHECK)
check("finish: data at a PostgreSQL major CNPG does not run (a major undone) - refused, said",
      (r.returncode != 0, "prod/pg pg-1 holds PostgreSQL 17, CNPG runs 18" in r.stderr), (True, True))
kstate(); fence(); renamed(**NEW)
edit(lambda st: st["data"].pop("prod/pg-2"))
r, log, s = run_task(CHECK)
check("finish: an instance's volume not read - refused, named", (r.returncode != 0, "prod/pg pg-2 not read" in r.stderr), (True, True))
kstate(); fence(); renamed(**NEW); edit(lambda st: st.update(cluster_read_fail=True))
r, log, s = run_task(CHECK)
check("finish: a cluster not read - failed, said", (r.returncode != 0, "prod/pg not read" in r.stderr), (True, True))
kstate(); fence(); run_task(WEND); renamed(**NEW)
r0 = json.load(open(RECORD)); r0["stopped"] = TAKEN + 3725; json.dump(r0, open(RECORD, "w"))
edit(lambda st: st.update(unhealthy=3))
r, log, s = run_task(LIFT)
check("finish: the record marked unfenced before any fence lifts, each lifted, waited until healthy with every replica streaming, the window said, the record gone",
      (r.returncode, list(fenced_of(s).values()), s.get("unhealthy"), r.stdout.strip().split("\n"), os.path.exists(RECORD)),
      (0, [None, None, None, None], 0, ["prod/pg: 2 of 2 ready, 1 streaming", "infra/gr: 1 of 1 ready, 0 streaming",
                                       "window 2026-12-01 00:00:00 to 2026-12-01 01:02:05 UTC"], False))
kstate(); fence(); run_task(WEND); renamed(**NEW)
edit(lambda st: st["clusters"]["prod/pg"]["status"].update(readyInstances=1))
r, log, s = run_task(LIFT, waits=1)
check("finish: an instance not ready under a healthy phase - failed by its deadline, said",
      (r.returncode != 0, "prod/pg not back 1 s after its fence lifted: Cluster_in_healthy_state, 1 of 2 ready" in r.stderr), (True, True))
kstate(streaming={"prod/pg-1": "0", "infra/gr-1": "0"}); fence(); run_task(WEND); renamed(**NEW)
r, log, s = run_task(LIFT, waits=1)
check("finish: a replica not streaming (one ahead of its primary, the copy's 0/22000000) - failed by its deadline, said",
      (r.returncode != 0, "0 of 1 replicas streaming" in r.stderr, os.path.exists(RECORD)), (True, True, True))
kstate(unfence_fail="infra/gr"); fence(); run_task(WEND); renamed(**NEW)
r, log, s = run_task(LIFT)
r2, log2, s2 = run_task(CHECK)
check("finish: a lift stopped half-way - the record already says unfenced, so a finish run again passes its check",
      (r.returncode != 0, json.load(open(RECORD)).get("unfenced"), r2.returncode), (True, True, 0))
fm = [" ".join(render(m, _unfenced={"stdout_lines": ["prod/pg: 2 of 2 ready, 1 streaming", "window 2026-12-01 00:00:00 to 2026-12-01 01:02:05 UTC"]},
                      _rec={"cnpg": rec["cnpg"]}).split()) for m in vt("Finished")["ansible.builtin.debug"]["msg"]]
check("finish: the message - each cluster's base backup command, the Pi restore check deployed, the window, Kafka's baseline",
      ("task deploy:postgres:base-backup -- -e pg_namespace=prod -e cluster=pg;" in fm[1], "-e pg_namespace=infra -e cluster=gr;" in fm[1],
       "task deploy:pi-restore-check" in fm[1], "window 2026-12-01 00:00:00 to 2026-12-01 01:02:05 UTC" in fm[2], "kafka-backup-baseline" in fm[2]),
      (True, True, True, True, True))

# take and remove
tk2 = vt("Take - the pool has its reserve")["ansible.builtin.assert"]["that"]
check("take: refused while a merge is unfinished (a record left)",
      [condition(tk2, _pool_pct=10.0, _snapshots=[], volumes_take_max_pool_percent=50, _records={"matched": m}) for m in (0, 1)], [True, False])
rm_ = vt("Remove - a record of this snapshot's aborted merge dropped")
check("remove: an aborted merge's record of this snapshot dropped with it",
      (rm_["ansible.builtin.file"], rm_["when"]), ({"path": "{{ volumes_record }}", "state": "absent"}, "action == 'remove'"))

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
