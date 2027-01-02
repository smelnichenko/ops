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
from templar import as_loaded, condition  # noqa: E402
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
print(f"barman-plugin: {'ALL-PASS' if fails == 0 else str(fails) + ' FAILED'}")
sys.exit(1 if fails else 0)
PY_BARMAN_PLUGIN
