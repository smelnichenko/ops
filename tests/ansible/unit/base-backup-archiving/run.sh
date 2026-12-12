#!/bin/bash
# postgres-base-backup.yml's gate before the backup, as the playbook holds it - run by ansible-playbook on localhost
# (become dropped, retries cut to 2 with no delay, the backup itself a no-op), kubectl a stub: CNPG's ContinuousArchiving
# condition alone was the gate, and right after a major upgrade it can still be the old major's True. Now a WAL file is
# switched on the primary and must reach the store (pg_stat_archiver): archived passes; the archiver behind - the
# condition True all the while - fails. First of all the cluster archives through the Barman Cloud plugin (the backup is
# the plugin's): no plugin entry, or one that is not the WAL archiver - refused before any WAL is switched.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
AP=$(command -v ansible-playbook || echo deploy/ansible/venv/bin/ansible-playbook)
PY=$(dirname "$(readlink -f "$AP")")/python3
[ -x "$PY" ] || PY=python3
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir "$W/bin"
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
echo "$*" >> "$CALLS"
case "$*" in
  # the jsonpath as the shell hands it over: the plugin's entry by its name, its isWALArchiver ("" without the entry)
  *'{.spec.plugins[?(@.name=="barman-cloud.cloudnative-pg.io")].isWALArchiver}'*) echo -n "${PLUGIN-true}" ;;
  *ContinuousArchiving*) echo -n True ;;
  *"get backups.postgresql.cnpg.io -o json"*)
    [ -n "${BACKUPS:-}" ] && echo "$BACKUPS" || echo '{"items": []}'
    exit "${BACKUPS_RC:-0}" ;;
  *currentPrimary*) echo -n pg-1 ;;
  # psql -At with two -c: the record's file name, then the switch's LSN - a line each
  *pg_switch_wal*) printf '%s\n0/5000078\n' "${SWITCHED-000000010000000000000005}" ;;
  *pg_stat_archiver*) echo "$ARCHIVED" ;;
esac
STUB
chmod +x "$W/bin/kubectl"
W=$W "$PY" - <<'PY'
import os, yaml
W = os.environ["W"]
play = yaml.safe_load(open("deploy/ansible/playbooks/postgres-base-backup.yml"))
for p in play:
    p.pop("become", None)
    p["vars"]["kubectl"] = "kubectl"
    for t in p["tasks"]:
        if "retries" in t:
            t["retries"], t["delay"] = 2, 0
        if t.get("ansible.builtin.include_tasks") == "tasks/cnpg-backup.yml":
            t.pop("ansible.builtin.include_tasks")
            t["ansible.builtin.debug"] = {"msg": "BACKUP TAKEN"}
yaml.safe_dump(play, open(os.path.join(W, "play.yml"), "w"), sort_keys=False)
open(os.path.join(W, "hosts.yml"), "w").write(
    "all:\n  hosts:\n    target: {ansible_connection: local, ansible_python_interpreter: '{{ ansible_playbook_python }}'}\n")
PY
fails=0
case_() {  # case_ <name> <archived WAL> <want rc 0|1> <backup taken: 1|0> [<switches: 1|0>]
  : > "$W/calls"
  out=$(PATH="$W/bin:$PATH" CALLS="$W/calls" ARCHIVED=$2 ANSIBLE_NOCOLOR=1 "$AP" -i "$W/hosts.yml" "$W/play.yml" 2>&1)
  rc=$?; [ $rc = 0 ] || rc=1
  got="$rc $(grep -c 'BACKUP TAKEN' <<< "$out") $(grep -c pg_switch_wal "$W/calls")"
  if [ "$got" = "$3 $4 ${5:-1}" ]; then echo "PASS $1"; return; fi
  echo "FAIL $1: got '$got' (rc, backup, WAL switched), want '$3 $4 ${5:-1}'"; grep -E "fatal|FAILED" <<< "$out" | head -2
  fails=$((fails + 1))
}
case_ "the switched WAL archived: the backup taken" 000000010000000000000005 0 1
# an idle server's switch alone names the file still open (25-versitygw, 2026-10-14): a record written first, in the
# same psql, and the file holding it named - the one waited for
rec=$(grep -c 'pg_walfile_name(pg_logical_emit_message' "$W/calls"); sw=$(grep -c 'pg_switch_wal()' "$W/calls")
if [ "$rec $sw" = "1 1" ] && grep -q 'emit_message.*pg_switch_wal' "$W/calls"; then echo "PASS the record written, its file named, then the switch - one psql"
else echo "FAIL the record written, its file named, then the switch - one psql: got '$rec $sw'"; fails=$((fails + 1)); fi
case_ "archived past it: the backup taken" 000000010000000000000007 0 1
# the plugin's backup needs the plugin's archive: a cluster archiving otherwise refused first, nothing switched
PLUGIN= case_ "no Barman Cloud plugin entry (an in-tree barmanObjectStore cluster): refused, no WAL switched, no backup" \
  000000010000000000000005 1 0 0
PLUGIN=false case_ "the plugin entry not the WAL archiver: refused, no WAL switched, no backup" \
  000000010000000000000005 1 0 0
case_ "the archiver behind it, the condition True: refused, no backup" 000000010000000000000003 1 0
case_ "nothing archived yet: refused" "" 1 0
SWITCHED= case_ "the switch answering no WAL file name: refused (anything archived would pass)" \
  000000010000000000000003 1 0
# a backup of the cluster still running (a run that timed out left it): another is not stacked beside it
backup() {  # backup <cluster> <phase>: the Backup list with one of that cluster's in that phase
  printf '{"items": [{"metadata": {"name": "old"}, "spec": {"cluster": {"name": "%s"}}, "status": {"phase": "%s"}}]}' \
    "$1" "$2"
}
BACKUPS=$(backup schnappy-production-postgres running) \
  case_ "a backup of the cluster still running: refused, none stacked" 000000010000000000000005 1 0
BACKUPS=$(backup schnappy-production-postgres completed) \
  case_ "the cluster's earlier backup completed: taken" 000000010000000000000005 0 1
# CNPG retries these (its IsDone is completed or failed alone): not ended - none stacked beside them
BACKUPS=$(backup schnappy-production-postgres walArchivingFailing) \
  case_ "  one failing on its WAL (retried by CNPG): refused, none stacked" 000000010000000000000005 1 0
BACKUPS=$(backup schnappy-production-postgres "invalid backup definition") \
  case_ "  one with an invalid definition (retried): refused, none stacked" 000000010000000000000005 1 0
BACKUPS=$(backup other running) case_ "another cluster's running: taken" 000000010000000000000005 0 1
BACKUPS_RC=1 case_ "the Backup list's read failing (its output a list all the same): refused" \
  000000010000000000000005 1 0
echo "base-backup-archiving: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
