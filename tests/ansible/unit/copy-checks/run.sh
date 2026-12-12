#!/bin/bash
# scripts/copy-checks.sh with every check stubbed, in a copy of its tree: each check's exit judged as its own;
# a check reads nothing of the caller's stdin (job control gave the jobs the caller's pipe - one that read it would
# take the caller's input, or stop on SIGTTIN from a terminal while wait -n waited for ever).
set -u
ROOT=$(cd "$(dirname "$0")/../../../.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/scripts" "$T/deploy/ansible/venv/bin" "$T/bin" "$T/.copy"
mkdir -p "$T/scripts/lib"; cp "$ROOT/scripts/lib/process-groups.sh" "$T/scripts/lib/"
cp "$ROOT/scripts/copy-checks.sh" "$ROOT/scripts/clickhouse-expected.sh" "$T/scripts/"
cat > "$T/bin/vagrant" <<'STUB'
#!/bin/sh
echo "Host kubeadm"
STUB
# every check: what it read on stdin (nothing, within a second), and exit 1 for the metrics one. IGNORE_TERM: the
# storage check (LONG) ignores a TERM
cat > "$T/deploy/ansible/venv/bin/ansible-playbook" <<'STUB'
#!/bin/bash
# LONG=<file>: the storage check runs on (its PID in the file) until the script's cleanup stops it - one that ran
# its course leaves <file>.finished (the cleanup's wait waited it out)
# SLOW_TERM: it takes a second to end on a TERM (.stopping as it starts, .slow then). STOPPER=<file>: the data check stops itself (SIGSTOP), its
# PID in the file. ALL_PASS: the metrics check passes too. GO=<file>: every other check ends only once the file is there
case "$*" in *storage-check*) [ -z "${LONG:-}" ] || { echo $$ > "$LONG"
  [ -z "${SLOW_TERM:-}" ] || trap 'echo > "$LONG.stopping"; sleep 1; echo > "$LONG.slow"; exit 143' TERM
  [ -z "${IGNORE_TERM:-}" ] || trap '' TERM
  sleep 30 & wait $!; echo > "$LONG.finished"; } ;; esac
# held for GO 120 s at most (a stop that never comes ends the hold, never spins on: the case fails, it does not hang)
case "$*" in *storage-check*) ;; *) [ -z "${GO:-}" ] || for _ in $(seq 2400); do [ -e "$GO" ] && break; sleep 0.05; done ;; esac
case "$*" in */data-check.yml*) [ -z "${STOPPER:-}" ] || { echo $$ > "$STOPPER"; kill -STOP $$; } ;; esac
got=$(timeout 1 cat 2> /dev/null || true)
echo "check $* read stdin: [$got]"
# the ssh config the checks' ssh reads (VAGRANT_SSH_CONFIG): its keepalives, its connect bound
case "$*" in */storage-check.yml*) echo "sshcfg: $(grep -E '^ *(ServerAliveInterval|ServerAliveCountMax|ConnectTimeout) ' \
  "${VAGRANT_SSH_CONFIG:-/dev/null}" | tr -s ' ' | sed 's/^ //' | paste -sd, -) after: $(sed -n 1p "${VAGRANT_SSH_CONFIG:-/dev/null}")" ;; esac
case "$*" in *metrics-check*) [ -n "${ALL_PASS:-}" ] || exit 1 ;; esac
STUB
cat > "$T/scripts/vagrant-smoke.sh" <<'STUB'
#!/bin/bash
[ -z "${GO:-}" ] || for _ in $(seq 2400); do [ -e "$GO" ] && break; sleep 0.05; done
got=$(timeout 1 cat 2> /dev/null || true)
echo "smoke $* read stdin: [$got]"
STUB
chmod +x "$T/bin/vagrant" "$T/deploy/ansible/venv/bin/ansible-playbook" "$T/scripts/vagrant-smoke.sh"
# the platform ref the checks read ClickHouse's compatibility and users from: branch p (the script's second argument),
# its pin 25.8 and its users replaced by schnappy alone; branch q keeps the image's default user beside one of its own
mkdir -p "$T/platform/helm/schnappy-observability/files"
ch_users() {  # ch_users <compat or empty> <replace attribute> <user...>
  local c=$1 r=$2; shift 2
  printf '<clickhouse><profiles><default>%s</default></profiles><users%s>%s</users></clickhouse>\n' \
    "${c:+<compatibility>$c</compatibility>}" "$r" "$(printf '<%s/>' "$@")"
}
ch_users 25.8 ' replace="replace"' schnappy > "$T/platform/helm/schnappy-observability/files/clickhouse-users.xml"
# the backup job's user, mounted when infra's values turn backups on
printf '<clickhouse><users><backup/></users></clickhouse>\n' > "$T/platform/helm/schnappy-observability/files/clickhouse-backup-user.xml"
git -C "$T/platform" init -q -b p && git -C "$T/platform" add -A \
  && git -C "$T/platform" -c user.name=t -c user.email=t@t commit -q -m p
git -C "$T/platform" checkout -q -b q
ch_users '' '' grafana > "$T/platform/helm/schnappy-observability/files/clickhouse-users.xml"
git -C "$T/platform" -c user.name=t -c user.email=t@t commit -q -am q
# branch r: a compatibility that is no version (a template - an extra var is one in Ansible)
git -C "$T/platform" checkout -q -b r
ch_users "{{lookup('pipe','id')}}" '' grafana > "$T/platform/helm/schnappy-observability/files/clickhouse-users.xml"
git -C "$T/platform" -c user.name=t -c user.email=t@t commit -q -am r
export COPY_PLATFORM_DIR="$T/platform"
# the infra ref (the script's first argument): branch i, ClickHouse's backups off; branch b, on (its backup user expected)
mkdir -p "$T/infra/clusters/production/schnappy-observability"
printf 'clickhouse:\n  enabled: true\n' > "$T/infra/clusters/production/schnappy-observability/values.yaml"
git -C "$T/infra" init -q -b i && git -C "$T/infra" add -A && git -C "$T/infra" -c user.name=t -c user.email=t@t commit -q -m i
git -C "$T/infra" checkout -q -b b
printf 'clickhouse:\n  enabled: true\n  backup:\n    enabled: true\n' > "$T/infra/clusters/production/schnappy-observability/values.yaml"
git -C "$T/infra" -c user.name=t -c user.email=t@t commit -q -am b
git -C "$T/infra" checkout -q i
export COPY_INFRA_DIR="$T/infra"
t0=$(date +%s)
out=$(echo "THE CALLER'S INPUT" | PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/copy-checks.sh" i p 2>&1)
rc=$?
took=$(( $(date +%s) - t0 ))
# a process's parent, process group, session and command name, from /proc (CI's image has no ps)
proc_info() {  # proc_info <pid>: "<ppid> <pgid> <sid> <comm>" - nothing for no such process
  local stat comm
  stat=$(cat "/proc/$1/stat" 2> /dev/null) && comm=$(cat "/proc/$1/comm" 2> /dev/null) || return 0
  set -- ${stat##*) }
  echo "$2 $3 $4 $comm"
}
fails=0
gone() {  # gone <pid file>: the process it names no more there - a moment allowed for its teardown
  local pid; pid=$(cat "$1" 2> /dev/null) || { echo "no-pid"; return; }
  for _ in $(seq 20); do [ -e "/proc/$pid" ] || { echo gone; return; }; sleep 0.1; done
  echo "running"
}
check() {
  if [ "$2" = "$3" ]; then echo "PASS $1"; return; fi
  echo "FAIL $1: got $2, want $3"; printf '%s\n' "$out" | sed 's/^/    /'; fails=$((fails + 1))
}
check "no check read the caller's stdin" "$(grep -c "THE CALLER'S INPUT" <<< "$out")" 0
check "every check's ssh: vagrant's own config, then keepalives 15 s x4 and a 30 s connect bound - a stalled VM ends its check" \
  "$(grep -c '^sshcfg: ServerAliveInterval 15,ServerAliveCountMax 4,ConnectTimeout 30 after: Host kubeadm$' <<< "$out")" 1
# each check's own command, exactly (the stubs echo their arguments): the data check VERIFIES (a seed there re-seeds
# and passes), the isolation's proof alone, none in check mode, the smoke on the refs in their order, Kafka's dump by
# production's backup check (its guard against the build's dump)
for want in "check -i inventory/vagrant.yml ../../tests/ansible/copy/data-check.yml -e mode=verify read stdin: []" \
    "check -i inventory/vagrant.yml ../../tests/ansible/copy/storage-check.yml read stdin: []" \
    "check -i inventory/vagrant.yml playbooks/production-data-check.yml read stdin: []" \
    "check -i inventory/vagrant.yml ../../tests/ansible/copy/isolate-cluster.yml --tags proof read stdin: []" \
    "check -i inventory/vagrant.yml playbooks/kafka-backup-check.yml -e kafka_backup_expect_judged=true read stdin: []" \
    "smoke i p read stdin: []"; do
  check "the exact command: ${want% read stdin*}" "$(grep -cxF -- "$want" <<< "$out")" 1
done
check "the survival check is given ClickHouse's compatibility and users as the platform ref sets them" \
  "$(grep -c 'survival-check.yml -e mode=verify -e clickhouse_compat=25.8 -e clickhouse_users=schnappy read' <<< "$out")" 1
check "eight checks judged" "$(grep -c '^===== check ' <<< "$out")" 8
check "the failing one named, the run failed" "$rc $(grep -o 'COPY CHECKS FAILED: metrics' <<< "$out")" \
  "1 COPY CHECKS FAILED: metrics"
check "it ends once its checks have: the bound's watchdog not waited out" "$([ "$took" -lt 15 ] && echo prompt || echo "$took s")" \
  prompt
# infra's values turning ClickHouse's backups on: the backup job's user expected beside schnappy
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/copy-checks.sh" b p < /dev/null 2>&1); rc=$?
check "ClickHouse's backups on in infra's values: the backup user expected too" \
  "$rc $(grep -c 'survival-check.yml -e mode=verify -e clickhouse_compat=25.8 -e clickhouse_users=backup,schnappy read' <<< "$out")" "0 1"
# a platform ref with no pin and no replaced list: no compatibility, the image's default user beside the file's
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/copy-checks.sh" i q < /dev/null 2>&1); rc=$?
check "no pin: compatibility empty; no replace: the image's default user kept" \
  "$rc $(grep -c 'survival-check.yml -e mode=verify -e clickhouse_compat= -e clickhouse_users=default,grafana read' <<< "$out")" "0 1"
# the scrape pools a change removes on purpose reach the metrics check; none given, none let go; anything but pool names
# refused before any check (one Ansible extra var: a space would split it into another)
check "no pools gone given: the metrics check lets none go" \
  "$(grep -c 'metrics-check.yml -e scrape_pools_gone= read' <<< "$out")" 1
out=$(ALL_PASS=1 COPY_SCRAPE_POOLS_GONE=serviceMonitor/a/b/0,podMonitor/c/d/1 PATH="$T/bin:$PATH" timeout -k 5 60 \
  bash "$T/scripts/copy-checks.sh" i q < /dev/null 2>&1); rc=$?
check "the pools a change removes given to the metrics check" \
  "$rc $(grep -c 'metrics-check.yml -e scrape_pools_gone=serviceMonitor/a/b/0,podMonitor/c/d/1 read' <<< "$out")" "0 1"
for bad in 'a b' ',a' 'a,' 'a,,b'; do
  out=$(ALL_PASS=1 COPY_SCRAPE_POOLS_GONE="$bad" PATH="$T/bin:$PATH" timeout -k 5 60 \
    bash "$T/scripts/copy-checks.sh" i q < /dev/null 2>&1); rc=$?
  check "pools gone '$bad' (a space, an empty name): refused before any check" \
    "$rc $(grep -c 'scrape pool names, comma-separated' <<< "$out") $(grep -c '^===== check' <<< "$out")" "1 1 0"
done
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/copy-checks.sh" i r < /dev/null 2>&1); rc=$?
check "a compatibility that is no version (a template from the ref): refused before any check" \
  "$rc $(grep -c 'not a version and user names' <<< "$out") $(grep -c '^===== check' <<< "$out")" "1 1 0"
# a ref the platform repo does not have: refused before any check (no guessed pin)
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/copy-checks.sh" i nosuchref < /dev/null 2>&1); rc=$?
check "a platform ref that is not there: refused before any check" \
  "$rc $(grep -c 'not read from platform nosuchref' <<< "$out") $(grep -c '^===== check' <<< "$out")" "1 1 0"
# the bound: a whole number of seconds (no number: sleep fails at once - no bound at all), above every check's own -
# each check playbook's until retries and delays summed, the play's vars rendered, and each try's own time: PER_TRY for
# a command over ssh (kubectl, psql, curl - its seconds; the slowest whole check of 240 took 158 s) and what a try
# waits by its own word on top (a Kafka consumer's --timeout-ms: 60 s a try, left out the bound was 350 s short); the
# smoke's own 15 minutes
out=$(COPY_CHECKS_SECONDS=30m PATH="$T/bin:$PATH" timeout -k 5 30 bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null 2>&1); rc=$?
check "a bound that is no whole number of seconds: refused before any check" \
  "$rc $(grep -c 'not a whole number' <<< "$out") $(grep -c '^===== check' <<< "$out")" "1 1 0"
budget=$(cd "$ROOT" && PY=python3 && { python3 -c 'import ansible' 2> /dev/null || PY=deploy/ansible/venv/bin/python3; } \
  && PYTHONDONTWRITEBYTECODE=1 "$PY" -c '
import re, sys
import yaml
sys.path.insert(0, "tests/ansible/unit")
from templar import render, trust_as_template
def walk(ts):
    for t in ts or []:
        yield t
        for k in ("block", "rescue", "always"):
            yield from walk(t.get(k))
PER_TRY = 5
worst = int(re.search(r"SMOKE_SECONDS:-(\d+)", open("scripts/vagrant-smoke.sh").read()).group(1))
for c in ("data", "survival", "storage", "metrics"):
    total = 0
    for p in yaml.safe_load(open(f"tests/ansible/copy/{c}-check.yml")):
        v = {k: trust_as_template(x) if isinstance(x, str) else x for k, x in (p.get("vars") or {}).items()}
        for t in walk(p.get("tasks")):
            if "until" in t:
                own = sum(int(ms) / 1000 for ms in re.findall(r"--timeout-ms\s+(\d+)", str(t)))
                # a loop waits its until once an item (a literal list: its length)
                items = len(t["loop"]) if isinstance(t.get("loop"), list) else 1
                total += items * (int(render(str(t.get("retries", 3)), **v)) + 1) * (int(render(str(t.get("delay", 5)), **v))
                                                                                      + PER_TRY + own)
    worst = max(worst, total)
print(int(worst))')
default=$(grep -oP 'bound=\$\{COPY_CHECKS_SECONDS:-\K[0-9]+' "$ROOT/scripts/copy-checks.sh")
check "the bound by default above every check's own (the longest: $budget s)" \
  "$([ -n "$budget" ] && [ -n "$default" ] && [ "$default" -gt "$budget" ] && echo above || echo "${default:-none} vs ${budget:-none}")" \
  above
check "  and not far above it (under 1.25 times the longest: a runaway default is a hang left unbounded for hours)" \
  "$([ -n "$budget" ] && [ -n "$default" ] && [ $((default * 100)) -lt $((budget * 125)) ] && echo near || echo "${default:-none} vs ${budget:-none}")" \
  near

# the script stopped (a TERM, as an interrupted full run sends): the checks still running stopped with it - the storage
# check runs on here until then; the script is this test's own child, checked so before it is signalled. The other
# checks held until the TERM (a GO file never made): one ending first raced the TERM on a busy CI host
LONG="$T/long.pid" GO="$T/never" PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null > "$T/term.out" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
if [ "$(proc_info "$sp" | awk '{print $1, $4}')" = "$$ bash" ]; then
  kill -TERM "$sp"
fi
wait "$sp"; rc=$?
out=$(cat "$T/term.out")
check "a TERM to the script: it ends (130), the check still running stopped - its process gone, not left asleep" \
  "$rc $([ -e "$T/long.pid.finished" ] && echo finished || echo stopped) $(gone "$T/long.pid")" "130 stopped gone"

# a TERM between a job's start and its record (its PID not kept yet): stopped with the others, at once - not waited
# out. Forced in a copy: the TERM sent right after the storage check's start, or the watchdog's
for at in storage watchdog; do
  if [ $at = storage ]; then
    sed 's|^  "\$@" > "\$logs/\$name" 2>&1 < /dev/null &$|&\n  [ "$name" != storage ] \|\| kill -TERM $$|' \
      "$T/scripts/copy-checks.sh" > "$T/scripts/unrecorded.sh"
  else
    sed 's|^  && : > "\$logs/timed-out" && kill -TERM \$\$ ) < /dev/null > /dev/null 2>&1 &$|&\nkill -TERM $$|' \
      "$T/scripts/copy-checks.sh" > "$T/scripts/unrecorded.sh"
  fi
  check "the copy with a TERM before the $at's record made" "$(grep -c '^ *\(\[.*\] || \)\?kill -TERM \$\$$' "$T/scripts/unrecorded.sh")" 1
  rm -f "$T/long.pid" "$T/long.pid.finished"
  t0=$(date +%s)
  out=$(LONG="$T/long.pid" COPY_CHECKS_SECONDS=20 PATH="$T/bin:$PATH" timeout -k 5 60 \
    bash "$T/scripts/unrecorded.sh" i p < /dev/null 2>&1); rc=$?
  took=$(( $(date +%s) - t0 ))
  check "a TERM before the $at's PID was kept: the run ends at once (130), the storage check stopped, not run out" \
    "$rc $([ "$took" -lt 8 ] && echo prompt || echo "$took s") $([ -e "$T/long.pid.finished" ] && echo finished || echo stopped)" \
    "130 prompt stopped"
done
# the bound reached just as the last check ended (its TERM after the verdict's loop): every check judged - the verdict
# stands, nothing "not judged". Forced in a copy: the watchdog's act right after the loop
sed 's|^own_jobs left_$|: > "$logs/timed-out"; kill -TERM $$\n&|' "$T/scripts/copy-checks.sh" \
  > "$T/scripts/late.sh"
check "the copy with the bound's act after the loop made" "$(grep -c '^: > "\$logs/timed-out"; kill -TERM \$\$$' "$T/scripts/late.sh")" 1
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/late.sh" i p < /dev/null 2>&1); rc=$?
check "the bound reached after every check was judged: the verdict stands (passed), nothing said not judged" \
  "$rc $(grep -c '^COPY CHECKS PASSED' <<< "$out") $(grep -c 'NOT JUDGED\|not ended within' <<< "$out")" "0 1 0"
# the bound reached as a failed check is judged (its TERM right after its log is printed): that check named - failed or
# not judged, never neither (judged, its failure not yet counted, it was in no line). The storage check runs on, so
# the metrics one is not the last. Forced in a copy
sed 's|^      cat "\$logs/\${names\[\$i\]}"$|&\n      [ "${names[$i]}" != metrics ] \|\| { : > "$logs/timed-out"; kill -TERM $$; }|' \
  "$T/scripts/copy-checks.sh" > "$T/scripts/judging.sh"
check "the copy with the bound's act as the metrics check is judged made" \
  "$(grep -c '^      \[ "\${names\[\$i\]}" != metrics \]' "$T/scripts/judging.sh")" 1
rm -f "$T/long.pid" "$T/long.pid.finished"
out=$(LONG="$T/long.pid" STOP_GRACE=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/judging.sh" i p \
  < /dev/null 2>&1); rc=$?
check "the bound reached as the failed metrics check is judged: it is named (failed or not judged), the run fails" \
  "$rc $(grep -E '^COPY CHECKS (NOT JUDGED|FAILED):' <<< "$out" | grep -c '[: ]metrics\b')" "1 1"
# the script killed outright (no cleanup runs): its watchdog, left behind, signals nothing when its bound comes - its
# parent gone, the PID may be another process's. Forced in a copy that waits after starting its checks
sed 's|^watchdog=\$!$|&\necho "$watchdog" > "$logs/watchdog.pid"; sleep 6|' "$T/scripts/copy-checks.sh" \
  > "$T/scripts/killed.sh"
check "the copy that waits made (its watchdog kept, then its PID written)" \
  "$(grep -c '^watchdog=\$!$' "$T/scripts/killed.sh") $(grep -c '^echo "\$watchdog" > "\$logs/watchdog.pid"; sleep 6$' "$T/scripts/killed.sh")" "1 1"
rm -rf "$T/.copy"/copy-checks.*
ALL_PASS=1 COPY_CHECKS_SECONDS=2 PATH="$T/bin:$PATH" bash "$T/scripts/killed.sh" i p < /dev/null \
  > /dev/null 2>&1 &
sp=$!
# the watchdog started (its PID written), then the script killed
timeout 10 bash -c 'until ls "$0"/copy-checks.*/watchdog.pid > /dev/null 2>&1; do sleep 0.1; done' "$T/.copy"
wd=$(cat "$T/.copy"/copy-checks.*/watchdog.pid 2> /dev/null)
if [ "$(proc_info "$sp" | awk '{print $1, $4}')" = "$$ bash" ]; then
  kill -KILL "$sp"
fi
wait "$sp" 2> /dev/null
# its bound come and gone: the watchdog ended (10 s at most) - not a fixed wait
timeout 10 bash -c 'while [ -n "$0" ] && [ -e "/proc/$0" ]; do sleep 0.1; done' "${wd:-}"
check "killed outright: the watchdog's PID read, its bound come and gone" "$([ -n "$wd" ] && [ ! -e "/proc/$wd" ] && echo gone || echo "${wd:-no pid}")" gone
check "killed outright: its watchdog's bound, come, signals nothing (no timed-out mark)" \
  "$(ls "$T/.copy"/copy-checks.*/timed-out 2> /dev/null | wc -l)" 0
rm -rf "$T/.copy"/copy-checks.*
# a check that ignores a TERM: killed after the grace, said - its process gone, the run ended
rm -f "$T/long.pid" "$T/long.pid.finished"
LONG="$T/long.pid" IGNORE_TERM=1 STOP_GRACE=1 PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null > "$T/ignore.out" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
t0=$(date +%s)
if [ "$(proc_info "$sp" | awk '{print $1, $4}')" = "$$ bash" ]; then
  kill -TERM "$sp"
fi
wait "$sp"; rc=$?
took=$(( $(date +%s) - t0 ))
out=$(cat "$T/ignore.out")
check "a check ignoring the TERM: killed after the grace, said; its process gone, the run ended at once after" \
  "$rc $(grep -c 'outlived the stop by 1 s - killed' <<< "$out") $(gone "$T/long.pid") $([ "$took" -lt 8 ] && echo prompt || echo "$took s")" \
  "130 1 gone prompt"

# the stop's grace a whole number of seconds, refused before any check otherwise: a fraction aborted the cleanup's
# arithmetic - nothing KILLed, the checks left running
out=$(STOP_GRACE=1.5 PATH="$T/bin:$PATH" timeout -k 5 30 bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null 2>&1); rc=$?
check "STOP_GRACE=1.5: refused before any check, said" \
  "$rc $(grep -c '^STOP_GRACE=1.5: not a whole number of seconds$' <<< "$out") $(grep -c '^===== check' <<< "$out")" "1 1 0"
# the output's reader gone before the TERM (a tee a Ctrl-C ended): the check ignoring the TERM KILLed all the same, the
# run's work directory removed - a write first ended the cleanup (SIGPIPE) with the check left running
rm -f "$T/long.pid" "$T/long.pid.finished"; rm -rf "$T/.copy"/copy-checks.*
mkfifo "$T/pipe"
cat "$T/pipe" > /dev/null & reader=$!
# the other checks held until the TERM (a GO file never made): one ending between the reader's end and the TERM wrote
# to the dead reader - SIGPIPE, 141, the case below's (a busy CI host)
LONG="$T/long.pid" GO="$T/never" IGNORE_TERM=1 STOP_GRACE=1 PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null > "$T/pipe" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
[ "$(proc_info "$reader" | awk '{print $1, $4}')" = "$$ cat" ] && kill "$reader"
wait "$reader" 2> /dev/null
if [ "$(proc_info "$sp" | awk '{print $1, $4}')" = "$$ bash" ]; then
  kill -TERM "$sp"
fi
wait "$sp"; rc=$?
out=""
check "the output's reader gone: the check ignoring the TERM KILLed all the same, the work directory gone, 130" \
  "$rc $(gone "$T/long.pid") $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "130 gone 0"
pid=$(cat "$T/long.pid" 2> /dev/null)
if [ -n "$pid" ] && [ "$(proc_info "$pid" | awk '{print $4}')" = ansible-playboo ]; then kill -KILL "$pid"; fi
rm -f "$T/pipe"

# the output's reader gone with no signal to the script (a tee killed alone), the other checks ending only then: the
# first's end written - SIGPIPE ends the script, bash runs its cleanup all the same, which must go on to its end: the
# deaf check KILLed (not run to its own end), the work directory removed (its message to the dead reader ended the
# cleanup, the directory left)
rm -f "$T/long.pid" "$T/long.pid.finished" "$T/go2"; rm -rf "$T/.copy"/copy-checks.*
mkfifo "$T/pipe2"
cat "$T/pipe2" > /dev/null & reader=$!
GO="$T/go2" LONG="$T/long.pid" IGNORE_TERM=1 STOP_GRACE=1 PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null > "$T/pipe2" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
[ "$(proc_info "$reader" | awk '{print $1, $4}')" = "$$ cat" ] && kill "$reader"
wait "$reader" 2> /dev/null
: > "$T/go2"
wait "$sp"; rc=$?
check "the reader gone, no signal to the script: its cleanup run to its end - the deaf check gone, the work directory removed" \
  "$rc $(gone "$T/long.pid") $([ -e "$T/long.pid.finished" ] && echo ran-out || echo stopped) $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "141 gone stopped 0"
pid=$(cat "$T/long.pid" 2> /dev/null)
if [ -n "$pid" ] && [ "$(proc_info "$pid" | awk '{print $4}')" = ansible-playboo ]; then kill -KILL "$pid"; fi
rm -f "$T/pipe2" "$T/go2"
# ... and a TERM right after that SIGPIPE, landing in the cleanup before it turned deaf (forced: the cleanup's first line
# sends it): the cleanup still runs to its end - the deaf check gone, the work directory removed (the TERM's trap ran
# inside the cleanup and exited it, the checks left running: 20 in 60 by natural timing)
sed 's|^  local groups$|&\n  kill -TERM $$|' "$T/scripts/copy-checks.sh" > "$T/scripts/term-in-cleanup.sh"
rm -f "$T/long.pid" "$T/long.pid.finished" "$T/go3"; rm -rf "$T/.copy"/copy-checks.*
mkfifo "$T/pipe3"
cat "$T/pipe3" > /dev/null & reader=$!
GO="$T/go3" LONG="$T/long.pid" IGNORE_TERM=1 STOP_GRACE=1 PATH="$T/bin:$PATH" bash "$T/scripts/term-in-cleanup.sh" i p \
  < /dev/null > "$T/pipe3" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
[ "$(proc_info "$reader" | awk '{print $1, $4}')" = "$$ cat" ] && kill "$reader"
wait "$reader" 2> /dev/null
: > "$T/go3"
wait "$sp"; rc=$?
check "a TERM in the cleanup a SIGPIPE began: the cleanup still runs to its end - the deaf check gone, the work directory removed" \
  "$(gone "$T/long.pid") $([ -e "$T/long.pid.finished" ] && echo ran-out || echo stopped) $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "gone stopped 0"
pid=$(cat "$T/long.pid" 2> /dev/null)
if [ -n "$pid" ] && [ "$(proc_info "$pid" | awk '{print $4}')" = ansible-playboo ]; then kill -KILL "$pid"; fi
rm -f "$T/pipe3" "$T/go3"
# the bound reached with the output's reader gone: on_signal's own writes (not ended, not judged) go to a dead reader -
# deaf to the SIGPIPE, it goes on: not judged (1), the deaf check gone, the work directory removed
rm -f "$T/long.pid" "$T/long.pid.finished"; rm -rf "$T/.copy"/copy-checks.*
mkfifo "$T/pipe4"
cat "$T/pipe4" > /dev/null & reader=$!
GO="$T/never" LONG="$T/long.pid" IGNORE_TERM=1 STOP_GRACE=1 COPY_CHECKS_SECONDS=4 PATH="$T/bin:$PATH" \
  bash "$T/scripts/copy-checks.sh" i p < /dev/null > "$T/pipe4" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
[ "$(proc_info "$reader" | awk '{print $1, $4}')" = "$$ cat" ] && kill "$reader"
wait "$reader" 2> /dev/null
wait "$sp"; rc=$?
check "the bound reached, the reader gone: not judged (1), the deaf check gone, the work directory removed" \
  "$rc $(gone "$T/long.pid") $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "1 gone 0"
pid=$(cat "$T/long.pid" 2> /dev/null)
if [ -n "$pid" ] && [ "$(proc_info "$pid" | awk '{print $4}')" = ansible-playboo ]; then kill -KILL "$pid"; fi
rm -f "$T/pipe4"
# a TERM landing in the cleanup an ordinary exit began (forced: the cleanup's first line sends it): the verdict and the
# cleanup stand - the exit's own code, the work directory removed (not 130 with the directory left)
sed 's|^  local groups$|&\n  kill -TERM $$|' "$T/scripts/copy-checks.sh" > "$T/scripts/tic.sh"
rm -rf "$T/.copy"/copy-checks.*
PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/tic.sh" i p < /dev/null > /dev/null 2>&1; rc=$?
check "a check failed, a TERM in the cleanup: 1, the work directory removed" \
  "$rc $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "1 0"
rm -rf "$T/.copy"/copy-checks.*
ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/tic.sh" i p < /dev/null > /dev/null 2>&1; rc=$?
check "every check passed, a TERM in the cleanup: 0, the work directory removed" \
  "$rc $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "0 0"
rm -rf "$T/.copy"/copy-checks.*
mkdir -p "$T/bin-novagrant"; printf '#!/bin/sh\nexit 1\n' > "$T/bin-novagrant/vagrant"; chmod +x "$T/bin-novagrant/vagrant"
PATH="$T/bin-novagrant:$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/tic.sh" i p < /dev/null > /dev/null 2>&1; rc=$?
check "vagrant ssh-config failed, a TERM in the cleanup: 1, the work directory removed" \
  "$rc $(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "1 0"
rm -rf "$T/.copy"/copy-checks.* "$T/bin-novagrant"
# on_signal's return (the bound reached as the last check ended - the verdict goes on) arms the reader-gone trap again:
# the PIPE handler stays on_signal's, not left ignored
check "on_signal's return arms the INT/TERM, HUP and PIPE traps again" \
  "$(sed -n '/^on_signal() {/,/^}/p' "$T/scripts/copy-checks.sh" | grep -cE "trap 'on_signal (130' INT TERM|129' HUP|141' PIPE)")" 3
# ... and where no PID can be made reused (CI: no user namespaces): its watchdog ended and reaped just before the last
# stop, the stops it asks for recorded - none names the watchdog's PID (one the system may give another process)
python3 - "$T/scripts/copy-checks.sh" "$T/scripts/reaped-wd.sh" "$T" <<'PYSEAM'
import sys
s = open(sys.argv[1]).read()
src = "source scripts/lib/process-groups.sh\n"
old = "own_jobs left_\n"
assert s.count(src) == 1 and s.count(old) == 1
s = s.replace(src, src + 'stop_groups() { echo "stop_groups $*" >> "%s/stops"; }\n' % sys.argv[3])
s = s.replace(old, 'kill -TERM -- "-$watchdog"; wait "$watchdog" 2> /dev/null; echo "$watchdog" > "%s/wd2.pid"\n' % sys.argv[3] + old)
open(sys.argv[2], "w").write(s)
PYSEAM
rm -f "$T/stops" "$T/wd2.pid"
ALL_PASS=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/reaped-wd.sh" i p < /dev/null > /dev/null 2>&1
wd2=$(cat "$T/wd2.pid" 2> /dev/null)
check "its watchdog reaped before the last stop: no stop names its PID (the copy made, the PID read)" \
  "$([ -n "$wd2" ] && echo read || echo none) $(grep -sw -- "$wd2" "$T/stops" | wc -l)" "read 0"
# its watchdog ended and reaped before the script's last stop of it, its PID then another process's (forced in a PID
# namespace of its own: the next PID set to the watchdog's, a session-leading sleep of this test's given it) - never
# signalled by that PID. Where user namespaces are not allowed, said loudly and not run
if unshare -Urpf --mount-proc true 2> /dev/null; then
  cat > "$T/reuse.sh" <<'REUSE'
set -u
T=$1
mkfifo "$T/go"
python3 - "$T/scripts/copy-checks.sh" "$T/scripts/reuse-copy.sh" "$T" <<'PYINS'
import sys
s = open(sys.argv[1]).read()
old = "own_jobs left_\n"
assert s.count(old) == 1
ins = ('kill -TERM -- "-$watchdog"; wait "$watchdog" 2> /dev/null; echo "$watchdog" > "%s/wd.pid"; read -r _ < "%s/go"\n'
       % (sys.argv[3], sys.argv[3]))
open(sys.argv[2], "w").write(s.replace(old, ins + old))
PYINS
rm -f "$T/wd.pid"
ALL_PASS=1 PATH="$T/bin:$PATH" bash "$T/scripts/reuse-copy.sh" i p < /dev/null > "$T/reuse.out" 2>&1 &
sp=$!
for _ in $(seq 200); do [ -s "$T/wd.pid" ] && break; sleep 0.05; done
wd=$(cat "$T/wd.pid" 2> /dev/null)
[ -n "$wd" ] || { echo "no watchdog PID"; exit 2; }
echo $((wd - 1)) > /proc/sys/kernel/ns_last_pid
setsid sleep 1000 < /dev/null > /dev/null 2>&1 &
mine=$!
[ "$mine" = "$wd" ] || { echo "PID not reused ($mine, not $wd)"; kill "$mine"; echo go > "$T/go"; wait; exit 2; }
for _ in $(seq 50); do read -r st < "/proc/$mine/stat"; set -- ${st##*) }; [ "$3 $4" = "$mine $mine" ] && break; sleep 0.02; done
echo go > "$T/go"
wait "$sp"
for _ in $(seq 20); do [ -e "/proc/$mine" ] || break; sleep 0.05; done
if [ -e "/proc/$mine" ]; then echo LIVES; kill "$mine"; else echo SIGNALLED; fi
wait "$mine" 2> /dev/null
REUSE
  got=$(unshare -Urpf --mount-proc bash "$T/reuse.sh" "$T" 2>&1 | tail -1)
  check "the watchdog's PID another process's by its last stop (a PID namespace of its own): that process not signalled" \
    "$got" LIVES
else
  echo "SKIP the watchdog's reused PID - user namespaces not allowed here (unshare -Urpf): not tested on this host"
fi

# a check bash collected outside wait -n (a `jobs` reported it ended - out of the job table, wait -n returns 127, `wait
# <pid>` still has its status): judged by that status - a failure failed, all passing passed (measured on bash 5.2)
sed 's|^start smoke scripts/vagrant-smoke.sh "$infra_ref" "$platform_ref"$|&\nsleep 1; jobs > /dev/null|' \
  "$T/scripts/copy-checks.sh" > "$T/scripts/collected.sh"
check "the collecting copy made" "$(grep -c '^sleep 1; jobs > /dev/null$' "$T/scripts/collected.sh")" 1
out=$(PATH="$T/bin:$PATH" bash "$T/scripts/collected.sh" i p < /dev/null 2>&1); rc=$?
check "checks collected outside wait -n: judged by their status - the failing one failed" \
  "$rc $(grep -c '^===== check metrics (exit 1, its status read after)$' <<< "$out") \
$(grep -c '^COPY CHECKS FAILED: metrics$' <<< "$out") $(grep -c 'NOT JUDGED' <<< "$out")" "1 1 1 0"
out=$(ALL_PASS=1 PATH="$T/bin:$PATH" bash "$T/scripts/collected.sh" i p < /dev/null 2>&1); rc=$?
check "checks collected outside wait -n, all passing: the step's checks pass" \
  "$rc $(grep -c '^COPY CHECKS PASSED' <<< "$out") $(grep -c 'NOT JUDGED' <<< "$out")" "0 1 0"
# a check stopped (SIGSTOP): wait -n reports its stop, not its end - not judged, said; the cleanup ends it (a stopped
# group acts on no TERM until continued)
rm -f "$T/stopper.pid"
out=$(STOPPER="$T/stopper.pid" COPY_CHECKS_SECONDS=3 PATH="$T/bin:$PATH" timeout -k 5 30 \
  bash "$T/scripts/copy-checks.sh" i p < /dev/null 2>&1); rc=$?
check "a check stopped by a signal: the checks' bound ends them, said; it not judged, the run fails; the cleanup ends it" \
  "$rc $(grep -c '^COPY CHECKS NOT JUDGED: data$' <<< "$out") $(grep -c 'not ended within 3 s' <<< "$out") \
$(gone "$T/stopper.pid")" "1 1 1 gone"
# a second signal during the cleanup's wait for a check that takes a second to end (a Ctrl-C pressed twice; a kill
# sent twice): the cleanup goes on to its end - the check's own stop done, the run's work directory removed. TERM: a
# background job here ignores INT (no job control), and the trap takes both alike
rm -f "$T/long.pid" "$T/long.pid.slow" "$T/long.pid.stopping" "$T/long.pid.finished"; rm -rf "$T/.copy"/copy-checks.*
LONG="$T/long.pid" SLOW_TERM=1 PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p \
  < /dev/null > "$T/twice.out" 2>&1 &
sp=$!
timeout 10 bash -c 'until [ -s "$0" ]; do sleep 0.1; done' "$T/long.pid"
if [ "$(proc_info "$sp" | awk '{print $1, $4}')" = "$$ bash" ]; then
  # the second once the check's own stop has begun - inside the cleanup's wait
  kill -TERM "$sp"
  timeout 10 bash -c 'until [ -e "$0" ]; do sleep 0.05; done' "$T/long.pid.stopping"
  kill -TERM "$sp" 2> /dev/null
fi
wait "$sp"; rc=$?
check "a TERM twice, the second in the cleanup: it goes on - the check's own stop done, the work directory gone" \
  "$rc $([ -e "$T/long.pid.slow" ] && echo slow-done || echo cut) $(gone "$T/long.pid") \
$(ls -d "$T/.copy"/copy-checks.* 2> /dev/null | wc -l)" "130 slow-done gone 0"
# a TERM landing as a check is judged, while its line is expanded (forced in a copy: a command substitution in that line
# sends it, just before the elapsed time): the run ends (130), the check still running stopped. Bash 5.2 lost it to the
# elapsed time's own $(date +%s) - parsed with the TERM pending, the trap failed to parse - which failed with it and
# ended the judging loop: PASSED, 0, no check judged (the case above, on a loaded CI host: 0, the check stopped)
sed 's|^\(      echo "===== check \${names\[\$i\]}\)\( (exit \$rc, after \)|\1$(kill -TERM $$)\2|' \
  "$T/scripts/copy-checks.sh" > "$T/scripts/term-judged.sh"
check "the copy with a TERM sent as a check's line is expanded made" \
  "$(grep -c '^      echo "===== check \${names\[\$i\]}\$(kill -TERM \$\$) (exit \$rc, after ' "$T/scripts/term-judged.sh")" 1
rm -f "$T/long.pid" "$T/long.pid.finished"; rm -rf "$T/.copy"/copy-checks.*
out=$(LONG="$T/long.pid" STOP_GRACE=1 PATH="$T/bin:$PATH" timeout -k 5 60 bash "$T/scripts/term-judged.sh" i p \
  < /dev/null 2>&1); rc=$?
check "a TERM as a check is judged: acted on - 130, the check still running stopped, never PASSED" \
  "$rc $([ -e "$T/long.pid.finished" ] && echo finished || echo stopped) $(gone "$T/long.pid") \
$(grep -c '^COPY CHECKS PASSED' <<< "$out")" "130 stopped gone 0"

# a "check" that is no child of the script: its own process, started here - a sleep in a session of its own (job
# control off, so setsid does not fork: $! is the sleep), proven so before its PID is used, killed by this test alone.
# wait -n can never return it: the script must say so (its guard), and its cleanup must signal only its own jobs' groups
# - a PID it did not start (1 would be `kill -- -1`: every process of the user) never
set +m
setsid sleep 1000 < /dev/null > /dev/null 2>&1 &
ghost=$!
trap 'kill "$ghost" 2> /dev/null; rm -rf "$T"' EXIT
# setsid starts its session and execs the sleep in its own time (CI: read still as "setsid" in the shell's group) -
# read until it has, a bounded wait
for _ in $(seq 100); do
  read -r gppid gpgid gsid gcomm <<< "$(proc_info "$ghost")"
  [ "$gpgid $gsid $gcomm" = "$ghost $ghost sleep" ] && break
  sleep 0.05
done
if [ "$gpgid $gsid $gcomm" != "$ghost $ghost sleep" ]; then
  echo "FAIL the test's own process is not a session-leading sleep ($ghost: $gpgid $gsid $gcomm) - not used"
  exit 1
fi
sed -i 's|^start smoke scripts/vagrant-smoke.sh "$infra_ref" "$platform_ref"$|&\nnames+=(ghost); pids+=("$GHOST")|' \
  "$T/scripts/copy-checks.sh"
check "the ghost added to the copy" "$(grep -c 'pids+=("$GHOST")' "$T/scripts/copy-checks.sh")" 1
out=$(GHOST=$ghost PATH="$T/bin:$PATH" bash "$T/scripts/copy-checks.sh" i p < /dev/null 2>&1)
rc=$?
check "wait -n with no check ended: the guard says so, the run fails" \
  "$rc $(grep -c 'with no check ended' <<< "$out")" "1 1"
check "the checks not judged named, each with its log (the ghost has none)" \
  "$(grep -c '^COPY CHECKS NOT JUDGED: ghost$' <<< "$out") $(grep -c '^===== check ghost (not judged)$' <<< "$out")" "1 1"
check "the failures judged before it summarized too (metrics, its stub failing)" \
  "$(grep -c '^COPY CHECKS FAILED: metrics$' <<< "$out")" 1
check "its cleanup signalled only its own jobs: the foreign process lives" \
  "$(proc_info "$ghost" | awk '{print $4}')" sleep
if [ "$fails" = 0 ]; then echo "copy-checks: ALL-PASS"; else echo "copy-checks: $fails FAILED"; exit 1; fi
