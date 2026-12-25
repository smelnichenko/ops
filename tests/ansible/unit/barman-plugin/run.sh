#!/bin/bash
# The backup tooling on the Barman Cloud plugin (CNPG-I) - CNPG's in-tree Barman Cloud (barmanObjectStore) goes in 1.32,
# and a Backup or a recovery still naming it fails against a Cluster that archives through the plugin. Each piece as the
# file holds it, rendered by Ansible's templar:
# - tasks/cnpg-backup.yml (postgres-base-backup.yml's and the copy's restore check's Backup): method plugin, the plugin
#   named - without method plugin CNPG takes barmanObjectStore ("the cluster has no backup section").
# - the copy's restore-check.yml: the cluster's archive read from its plugin entry (serverName - the cluster's name when
#   unset or empty - in the ObjectStore it names); a cluster archiving otherwise refused; the side cluster recovers
#   through the plugin from that ObjectStore and archive, in the same namespace, and archives nowhere (no plugins entry,
#   no backup section: it would write into production's archive).
# - the DR drill: the test Postgres (setup-test-postgres.yml) archives through the plugin into
#   tasks/test-postgres-objectstore.yml's ObjectStore only when asked (test_postgres_backups - test-dr.yml asks; the
#   other tests need no plugin), the store <cluster>-objectstore with no serverName of its own, its credentials the
#   Secret beside it; test-dr.yml's Backup is the plugin's and each recovery reads that store and archive, the store
#   applied again first (the namespace was gone).
# - setup-kubeadm.yml installs the plugin beside the CNPG operator where it installs the operator.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
exec "$PY" - <<'PY_BARMAN_PLUGIN'
import sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from ansible.parsing.dataloader import DataLoader  # noqa: E402
from ansible.template import Templar  # noqa: E402
from templar import as_loaded, condition, render  # noqa: E402
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
def tpl(value, **variables):
    """a task's value (a definition, a dict of facts) as Ansible renders it"""
    return Templar(loader=DataLoader(), variables=as_loaded(variables)).template(as_loaded(value))
def flat(ts):
    for t in ts or []:
        yield t
        for k in ("block", "rescue", "always"):
            yield from flat(t.get(k))
def task(tasks, prefix):
    found = [t for t in flat(tasks) if str(t.get("name", "")).startswith(prefix)]
    assert len(found) == 1, f"{prefix}: {len(found)} tasks"
    return found[0]
BARMAN = "barman-cloud.cloudnative-pg.io"

# ── tasks/cnpg-backup.yml ────────────────────────────────────────────────────────────────────────────────────────
cb = yaml.safe_load(open("deploy/ansible/playbooks/tasks/cnpg-backup.yml"))
bk = tpl(task(cb, "Back the cluster up now")["kubernetes.core.k8s"]["definition"], cnpg_backup="b-1", pg_namespace="ns", cluster="pg")
check("cnpg-backup: the Backup is the Barman Cloud plugin's (method plugin, the plugin named), of the cluster given",
      bk, {"apiVersion": "postgresql.cnpg.io/v1", "kind": "Backup", "metadata": {"name": "b-1", "namespace": "ns"},
           "spec": {"method": "plugin", "pluginConfiguration": {"name": BARMAN}, "cluster": {"name": "pg"}}})

done_task = task(cb, "The backup completes")
check("  its end waited for two hours at most (ten minutes gave up on production's hour-long base backup, 2026-12-25); "
      "ended by a phase, never by time alone",
      (done_task.get("retries"), done_task.get("delay"), "completed" in done_task["until"] and "failed" in done_task["until"],
       done_task.get("failed_when")), (720, 10, True, "_cnpg_backup_phase.stdout != 'completed'"))

# ── the copy's restore-check.yml ─────────────────────────────────────────────────────────────────────────────────
rc_play = yaml.safe_load(open("tests/ansible/copy/restore-check.yml"))[0]
rt = rc_play["tasks"]
what = task(rt, "What is recovered")
def recovered(spec, cluster="schnappy-production-postgres"):
    """the facts the task sets for a cluster of this spec, and whether the archive's assert passes on them"""
    v = dict(_spec=spec, cluster=cluster, _backup="upgrade-restore-check-1", **what.get("vars", {}))
    f = tpl(what["ansible.builtin.set_fact"], **v)
    ok = condition(task(rt, "The cluster archives to an object store")["ansible.builtin.assert"]["that"], **f)
    return f["_server"], f["_store"], ok
def entry(**params):
    return {"name": BARMAN, "isWALArchiver": True, "parameters": params}
check("restore-check: the archive from the cluster's plugin entry - its serverName, the ObjectStore it names; archives - on",
      recovered({"imageName": "i", "plugins": [entry(barmanObjectName="pg-objectstore", serverName="pg-pg18")]}),
      ("pg-pg18", "pg-objectstore", True))
check("restore-check: the entry found by its name among other plugins",
      recovered({"imageName": "i", "plugins": [{"name": "other.example.io"}, entry(barmanObjectName="s", serverName="a")]}),
      ("a", "s", True))
check("restore-check: no serverName, or an empty one - the cluster's name (as the plugin takes it)",
      [recovered({"imageName": "i", "plugins": [entry(barmanObjectName="s", **p)]})[0] for p in ({}, {"serverName": ""})],
      ["schnappy-production-postgres", "schnappy-production-postgres"])
check("restore-check: a cluster archiving through CNPG's in-tree barmanObjectStore (no plugin entry) - refused",
      recovered({"imageName": "i", "backup": {"barmanObjectStore": {"destinationPath": "s3://b/", "serverName": "pg-pg18"}}})[2], False)
check("restore-check: a plugin entry that is not the WAL archiver - refused",
      recovered({"imageName": "i", "plugins": [{"name": BARMAN, "parameters": {"barmanObjectName": "s"}}]})[2], False)
check("restore-check: a plugin entry naming no ObjectStore - refused",
      recovered({"imageName": "i", "plugins": [entry(serverName="pg-pg18")]})[2], False)
side = task(rt, "A side cluster recovered from the object store")["kubernetes.core.k8s"]["definition"]
sd = tpl(side, recovered="upgrade-restore-check", pg_namespace="schnappy-production", _image="img", _store="pg-objectstore",
         _server="pg-pg18", _base={"stdout": "upgrade-restore-check-1 20261212T010203"},
         _spec={"storage": {"storageClass": "local-path"}, "inheritedMetadata": {"annotations": {"a": "b"}}})
check("restore-check: the side cluster recovers that backup through the plugin, from that ObjectStore and archive",
      (sd["spec"]["bootstrap"], sd["spec"]["externalClusters"]),
      ({"recovery": {"source": "origin", "recoveryTarget": {"backupID": "20261212T010203"}}},
       [{"name": "origin", "plugin": {"name": BARMAN, "parameters": {"barmanObjectName": "pg-objectstore", "serverName": "pg-pg18"}}}]))
check("restore-check: the side cluster in the cluster's namespace (beside its ObjectStore), archiving nowhere (no plugins, no backup)",
      (sd["metadata"]["namespace"], "plugins" in sd["spec"], "backup" in sd["spec"]), ("schnappy-production", False, False))
names = [t.get("name", "") for t in rt]
check("restore-check: the archive read and refused before the fresh backup is taken",
      names.index(what["name"]) < names.index("The cluster archives to an object store through the Barman Cloud plugin")
      < names.index("A fresh base backup"), True)

# ── the DR drill's test Postgres and its store ──────────────────────────────────────────────────────────────────
os_tasks = yaml.safe_load(open("tests/ansible/tasks/test-postgres-objectstore.yml"))
secret = tpl(task(os_tasks, "The test Postgres' backup store credentials Secret")["kubernetes.core.k8s"]["definition"], ns="t")
store = tpl(task(os_tasks, "The test Postgres' Barman Cloud ObjectStore")["kubernetes.core.k8s"]["definition"], ns="t")
stp = yaml.safe_load(open("tests/ansible/tasks/setup-test-postgres.yml"))
ct = task(stp, "Ephemeral CNPG Cluster")
def test_cluster(**v):
    return tpl(ct["kubernetes.core.k8s"]["definition"], ns="t", test_pg_image="img", **ct.get("vars", {}), **v)
cl = test_cluster(test_postgres_backups=True)
creds = store["spec"]["configuration"]["s3Credentials"]
check("the test store: an ObjectStore <cluster>-objectstore in the Cluster's namespace, no serverName of its own (the plugin's rule)",
      (store["apiVersion"], store["kind"], store["metadata"], "serverName" in store["spec"], "serverName" in store["spec"]["configuration"]),
      ("barmancloud.cnpg.io/v1", "ObjectStore", {"name": cl["metadata"]["name"] + "-objectstore", "namespace": cl["metadata"]["namespace"]},
       False, False))
check("the test store: its credentials the Secret beside it, each key there; the test versitygw's postgres-backups bucket",
      ({c["name"] for c in creds.values()}, all(c["key"] in secret["stringData"] for c in creds.values()),
       store["spec"]["configuration"]["destinationPath"], store["spec"]["configuration"]["endpointURL"]),
      ({secret["metadata"]["name"]}, True, "s3://postgres-backups/", "http://versitygw-test.velero.svc:9000"))
check("the test Postgres with backups: archives through the plugin into that store, under its own name; no in-tree backup section",
      (cl["spec"]["plugins"], "backup" in cl["spec"]),
      ([{"name": BARMAN, "isWALArchiver": True, "parameters": {"barmanObjectName": store["metadata"]["name"], "serverName": "schnappy-postgres"}}], False))
check("the test Postgres without backups (the other tests: no store made there): no plugins entry",
      (test_cluster()["spec"]["plugins"], test_cluster(test_postgres_backups=False)["spec"]["plugins"]), ([], []))
inc = task(stp, "The Barman Cloud plugin's store for the test Postgres")
stp_names = [t.get("name", "") for t in stp]
check("the test Postgres: its store made first, only when backups are asked for",
      (inc["ansible.builtin.include_tasks"], condition(inc.get("when", True), test_postgres_backups=True), condition(inc.get("when", True)),
       stp_names.index(inc["name"]) < stp_names.index(ct["name"])),
      ("test-postgres-objectstore.yml", True, False, True))
dr = yaml.safe_load(open("tests/ansible/test-dr.yml"))
drt = [t for p in dr if "tasks" in p for t in p["tasks"]]
setup = task(drt, "Stand up in-cluster test postgres")
check("test-dr: its test Postgres with backups", (setup["ansible.builtin.import_tasks"], setup.get("vars")),
      ("tasks/setup-test-postgres.yml", {"test_postgres_backups": True}))
check("test-dr: the drill's Backup is the Barman Cloud plugin's",
      task(drt, "DR: Trigger CNPG barman backup")["kubernetes.core.k8s"]["definition"]["spec"],
      {"method": "plugin", "pluginConfiguration": {"name": BARMAN}, "cluster": {"name": cl["metadata"]["name"]}})
for suite in ("DR", "OFFSITE"):
    rec = task(drt, f"{suite}: Recover Postgres via CNPG bootstrap.recovery")
    spec = rec["kubernetes.core.k8s"]["definition"]["spec"]
    ext = {e["name"]: e for e in spec["externalClusters"]}[spec["bootstrap"]["recovery"]["source"]]
    i = [t.get("name") for t in drt].index(rec["name"])
    check(f"test-dr {suite}: the recovery reads the test Postgres' archive through the plugin from its store, archiving nowhere",
          (ext, "plugins" in spec, "backup" in spec),
          ({"name": "backup-source", "plugin": {"name": BARMAN, "parameters": {
              "barmanObjectName": store["metadata"]["name"], "serverName": cl["spec"]["plugins"][0]["parameters"]["serverName"]}}}, False, False))
    check(f"test-dr {suite}: the store applied again right before it (the namespace was gone)",
          drt[i - 1].get("ansible.builtin.include_tasks"), "tasks/test-postgres-objectstore.yml")

# ── setup-kubeadm.yml: the plugin beside the operator ───────────────────────────────────────────────────────────
kp = yaml.safe_load(open("deploy/ansible/playbooks/setup-kubeadm.yml"))[0]
kt = kp["tasks"]
op = task(kt, "Install CNPG operator")
pl = task(kt, "Install the Barman Cloud plugin for CNPG")
h = pl["kubernetes.core.helm"]
check("setup-kubeadm: the Barman Cloud plugin installed right after the operator, in its namespace, wherever the operator is",
      (kt.index(pl) == kt.index(op) + 1, h["chart_ref"], h["chart_version"], h["release_namespace"] == op["kubernetes.core.helm"]["release_namespace"],
       pl.get("when") == op.get("when")),
      (True, "cnpg/plugin-barman-cloud", "{{ plugin_barman_cloud_chart_version }}", True, True))
src = open("deploy/ansible/playbooks/setup-kubeadm.yml").read().splitlines()
ann = [src[i - 1].strip() for i, line in enumerate(src) if line.strip().startswith("plugin_barman_cloud_chart_version:")]
check("setup-kubeadm: the plugin's version a play var Renovate moves (its chart in the operator's repository)",
      (ann, render("{{ v is version('0.0.0', '>') }}", v=str(kp["vars"]["plugin_barman_cloud_chart_version"]))),
      (["# renovate: datasource=helm depName=plugin-barman-cloud registryUrl=https://cloudnative-pg.github.io/charts"], True))
print(f"barman-plugin: {'ALL-PASS' if fails == 0 else str(fails) + ' FAILED'}")
sys.exit(1 if fails else 0)
PY_BARMAN_PLUGIN
