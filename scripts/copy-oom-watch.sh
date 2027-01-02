#!/usr/bin/env bash
# copy-oom-watch.sh - every OOM kill in the Vagrant copy's VMs named as it happens, its kernel report kept on the host.
#   watch          one detached watcher per checkout (it holds .copy/oom-watch.alive for its life): it follows each
#                  running VM's kernel log from its boot over ssh, again after each reboot; each kill recorded once in
#                  .copy/oom/<vm>-<UTC>-<pid>.log (the whole report) and .copy/oom/kills.log (one line), and written to
#                  the listeners. The caller's stdout, a terminal or a regular file (never a pipe), becomes a listener
#                  while the caller's parent lives. It ends after a whole grace with no VM running.
#   report [since] the kills.log lines of kills since a time (default: since the copy's VMs were created); exit 0
#   stop           ends the watcher
# Env:   COPY_OOM_POLL (5 s), COPY_OOM_GRACE (1800 s), COPY_OOM_CONNECT (ssh ConnectTimeout, 10 s),
#        COPY_OOM_ALIVE (ssh ServerAliveInterval, 5 s; 3 missed end a connection); tests: COPY_VAGRANTFILE, COPY_OOM_DIR,
#        COPY_OOM_UPTIME, COPY_OOM_MACHINES, COPY_OOM_VIRSH, COPY_OOM_VAGRANT, COPY_OOM_SSH (stubs' paths)
set -euo pipefail
export LC_ALL=C
ops=$(cd "$(dirname "$0")/.." && pwd)
vagrantfile=${COPY_VAGRANTFILE:-$ops/Vagrantfile}
dir=${COPY_OOM_DIR:-$ops/.copy}
uptime=${COPY_OOM_UPTIME:-/proc/uptime}
machines_dir=${COPY_OOM_MACHINES:-$(dirname "$vagrantfile")/.vagrant/machines}
virsh_bin=${COPY_OOM_VIRSH:-virsh}
vagrant_bin=${COPY_OOM_VAGRANT:-vagrant}
ssh_bin=${COPY_OOM_SSH:-ssh}
poll=${COPY_OOM_POLL:-5}
grace=${COPY_OOM_GRACE:-1800}
connect=${COPY_OOM_CONNECT:-10}
alive=${COPY_OOM_ALIVE:-5}
for v in grace connect alive; do
  [[ ${!v} =~ ^[0-9]+$ ]] || { echo "REFUSED: copy-oom-watch's $v is '${!v}' - a whole number"; exit 2; }
done
[[ $poll =~ ^[0-9]+(\.[0-9]+)?$ ]] || { echo "REFUSED: copy-oom-watch's poll is '$poll' - seconds"; exit 2; }
oom=$dir/oom
state=$dir/oom-watch
prefix="$(basename "$(dirname "$vagrantfile")")_"
ssh_opts=(-o BatchMode=yes -o "ConnectTimeout=$connect" -o "ServerAliveInterval=$alive" -o ServerAliveCountMax=3)
virsh_() { timeout 30 "$virsh_bin" -c qemu:///system "$@" 7>&-; }

machines() {
  awk '/^[[:space:]]*#/ { next }
       match($0, /config\.vm\.define "[^"]+"/) { split(substr($0, RSTART, RLENGTH), q, "\""); print q[2] }' "$vagrantfile"
}
running() {  # the machines whose domain is active, one a line; fails when libvirt cannot be asked
  local active m
  active=$(virsh_ list --name) || return 1
  while read -r m; do
    if grep -qxF "$prefix$m" <<< "$active"; then echo "$m"; fi
  done < <(machines)
}
now_s() { local u _; read -r u _ < "$uptime"; echo "${u%.*}"; }
start_time() {  # a process's start (clock ticks since boot): a pid alive and not reused
  local st f
  st=$(cat "/proc/$1/stat" 2> /dev/null) || return 1
  read -ra f <<< "${st##*) }"
  echo "${f[19]}"
}
live_watcher() {
  local p
  p=$(cat "$dir/oom-watch.pid" 2> /dev/null) && [[ $p =~ ^[0-9]+$ ]] || return 1
  tr '\0' ' ' < "/proc/$p/cmdline" 2> /dev/null | grep ' _loop \?$' > /dev/null
}
log() { echo "$(date '+%F %T') $*" >> "$dir/oom-watch.log"; }

# one VM's kernel log, one connection: its boot id, then the journal from the boot on, each kill recorded once
read -r -d '' follower << 'PY' || true
import fcntl, json, os, re, subprocess, sys, time
from datetime import datetime, timezone

vm, cfg, ssh_bin, ssh_opts, ops, oom, state, logf = sys.argv[1:9]
opts = ssh_opts.split()
HEAD = re.compile(r'^(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:[.,]\d+)?(?:Z|[+-]\d\d:?\d\d)) \S+ kernel: ?(.*)$')
KILLED = re.compile(r'Killed process (\d+) \((.*)\) total-vm:\d+kB, anon-rss:(\d+)kB, file-rss:\d+kB, shmem-rss:(\d+)kB')
REAPER = re.compile(r'^oom_reaper: ')
GROUP = re.compile(r'memory\.oom\.group')
TASK = re.compile(r'^\[\s*\d+\]\s+(.*)$')


def log(msg):
    with open(logf, 'a', encoding='utf-8') as f:
        f.write(time.strftime('%Y-%m-%d %H:%M:%S ') + msg + '\n')


def mb_pages(n):
    return round(n * 4 / 1024)


def mb_kb(n):
    return round(n / 1024)


def locked(path):
    f = open(path, 'a')
    fcntl.flock(f, fcntl.LOCK_EX)
    return f


def seen(key):
    try:
        with open(os.path.join(oom, 'seen'), encoding='utf-8') as f:
            return key in f.read().splitlines()
    except FileNotFoundError:
        return False


def start_time(pid):
    try:
        with open(f'/proc/{pid}/stat') as f:
            return f.read().rsplit(') ', 1)[1].split()[19]
    except (OSError, IndexError):
        return None


def tell(line):
    path = os.path.join(state, 'listeners')
    with locked(path + '.lock'):
        try:
            with open(path, encoding='utf-8') as f:
                entries = f.read().splitlines()
        except FileNotFoundError:
            entries = []
        kept = []
        for e in entries:
            parts = e.split(' ', 2)
            if len(parts) != 3 or start_time(parts[0]) != parts[1]:
                continue
            try:
                fd = os.open(parts[2], os.O_WRONLY | os.O_APPEND | os.O_NONBLOCK | os.O_NOCTTY)
                try:
                    os.write(fd, (line + '\n').encode())
                finally:
                    os.close(fd)
            except OSError:
                continue
            kept.append(e)
        with open(path + '.new', 'w', encoding='utf-8') as f:
            f.write(''.join(k + '\n' for k in kept))
        os.replace(path + '.new', path)


def pod(memcg):
    m = re.search(r'-pod([0-9a-f_]+)\.slice', memcg) or re.search(r'/pod([0-9a-f-]+)(?:/|$)', memcg)
    if not m:
        return f'in cgroup {memcg}' if memcg else 'in no cgroup the report names'
    uid = m.group(1).replace('_', '-')
    static = re.fullmatch(r'[0-9a-f]{32}', uid) is not None
    r = subprocess.run([ssh_bin, '-F', cfg, *opts, vm, 'sudo -n crictl pods -o json'],
                       stdin=subprocess.DEVNULL, capture_output=True)
    what = f'a static pod (uid {uid})' if static else f'pod uid {uid}'
    if r.returncode != 0:
        return f'in {what} - not named: crictl on {vm} failed (rc {r.returncode})'
    try:
        items = json.loads(r.stdout).get('items') or []
    except ValueError:
        return f'in {what} - not named: crictl on {vm} gave no JSON'
    for it in items:
        md = it.get('metadata') or {}
        if md.get('uid') == uid:
            src = (it.get('annotations') or {}).get('kubernetes.io/config.source')
            return f"in {'static pod ' if src == 'file' or static else ''}{md.get('namespace')}/{md.get('name')}"
    return f'in {what} - not named: crictl on {vm} lists no such pod'


def record(block, ts, k):
    when = datetime.fromisoformat(ts.replace('Z', '+00:00')).astimezone(timezone.utc)
    pid, name, anon_kb, shmem_kb = k.group(1), k.group(2), int(k.group(3)), int(k.group(4))
    key = f'{boot} {when.strftime("%Y-%m-%dT%H:%M:%SZ")} {pid}'
    lock = os.path.join(oom, '.lock')
    with locked(lock):
        if seen(key):
            return ''
    msgs = []
    for line in block:
        m = HEAD.match(line)
        msgs.append(m.group(2) if m else line.strip())
    text = '\n'.join(msgs) + '\n'
    fields, flags = {}, set()
    for msg in msgs:
        if msg.startswith('oom-kill:'):
            for kv in msg[len('oom-kill:'):].split(','):
                if '=' in kv:
                    a, b = kv.split('=', 1)
                    fields[a] = b
                else:
                    flags.add(kv)
    by_name = {}
    for msg in msgs:
        t = TASK.match(msg)
        if t:
            c = t.group(1).split(None, 10)
            if len(c) == 11 and c[4].isdigit():
                n = by_name.setdefault(c[10], [0, 0])
                n[0] += int(c[4])
                n[1] += 1
    top = sorted(by_name.items(), key=lambda kv: -kv[1][0])[:5]
    most = ', '.join(f"{n}{' x%d' % c if c > 1 else ''} {mb_pages(p)} MB" for n, (p, c) in top) or 'no task dump'
    constraint = fields.get('constraint', '')
    if constraint == 'CONSTRAINT_MEMCG':
        u = re.search(r'^memory: usage (\d+)kB, limit (\d+)kB', text, re.M)
        why = (f"cgroup (CONSTRAINT_MEMCG: the container's own memory limit was hit, {fields.get('oom_memcg', '?')})"
               + (f' - usage {mb_kb(int(u.group(1)))} MB, limit {mb_kb(int(u.group(2)))} MB' if u else ''))
    elif constraint == 'CONSTRAINT_NONE' or 'global_oom' in flags:
        aa = re.search(r'(?<![\w])active_anon:(\d+)(?=\s)', text)
        ia = re.search(r'(?<![\w])inactive_anon:(\d+)(?=\s)', text)
        sh = re.search(r'(?<![\w-])shmem:(\d+)(?=\s)', text)
        why = 'global (the node out of memory)' + (
            # the anon LRU holds shmem too: anon is the rest of it
            f' - the node held {mb_pages(int(aa.group(1)) + int(ia.group(1)) - int(sh.group(1)))} MB anon, '
            f'{mb_pages(int(sh.group(1)))} MB shmem'
            if aa and ia and sh else " - the report holds no Mem-Info")
    elif not fields:
        why = 'no report printed for it (the kernel rate-limits its OOM reports)'
    else:
        why = f'constraint {constraint or "not in the report"}'
    where = pod(fields.get('task_memcg', '')) if fields else 'in a cgroup the kernel did not print'
    path = os.path.join(oom, f'{vm}-{when.strftime("%Y%m%dT%H%M%SZ")}-{pid}.log')
    shown = os.path.relpath(path, ops) if path.startswith(ops + '/') else path
    line = (f'OOM KILL on {vm} at {when.strftime("%Y-%m-%dT%H:%M:%SZ")}: {name} (pid {pid}) {where}, '
            f'anon {mb_kb(anon_kb)} MB, shmem {mb_kb(shmem_kb)} MB; {why}; most: {most}; report {shown}')
    with locked(lock):
        if seen(key):
            return ''
        with open(path, 'w', encoding='utf-8') as f:
            f.write(''.join(b + '\n' for b in block))
        with open(os.path.join(oom, 'kills.log'), 'a', encoding='utf-8') as f:
            f.write(line + '\n')
        with open(os.path.join(oom, 'seen'), 'a', encoding='utf-8') as f:
            f.write(key + '\n')
    tell(line)
    return path


inp = sys.stdin.buffer
boot = inp.readline().decode('utf-8', 'replace').strip()
if not boot:
    sys.exit(3)
os.makedirs(oom, exist_ok=True)
open(os.path.join(state, 'connected.' + vm), 'w').close()
try:
    os.unlink(os.path.join(state, 'failing.' + vm))
except FileNotFoundError:
    pass
log(f'{vm}: its kernel log followed (boot {boot})')
block, tail, group = None, None, False
for raw in iter(inp.readline, b''):
    line = raw.decode('utf-8', 'replace').rstrip('\n')
    m = HEAD.match(line)
    cont = not m and line[:1].isspace()
    msg = m.group(2) if m else ''
    k = KILLED.search(msg)
    if tail is not None:
        # after a kill: its oom.group's kills and the reaper's lines; a kill without an oom.group line is another
        group = group or bool(GROUP.search(msg))
        if cont or REAPER.search(msg) or GROUP.search(msg) or (k and group):
            if tail:
                with open(tail, 'a', encoding='utf-8') as f:
                    f.write(line + '\n')
            continue
        tail, group = None, False
    if ' invoked oom-killer: ' in msg:
        block = [line]
        continue
    if k:
        tail = record((block or []) + [line], m.group(1), k)
        block = None
    elif block is not None:
        block.append(line)
PY

follow() {
  local vm=$1 cfg=$state/ssh-config.$vm rc
  if [ ! -s "$cfg" ]; then
    if (cd "$(dirname "$vagrantfile")" && "$vagrant_bin" ssh-config "$vm") > "$cfg.new" 2> "$state/vagrant-$vm.err"; then
      mv "$cfg.new" "$cfg"
    else
      [ -e "$state/failing.$vm" ] || log "$vm: vagrant ssh-config failed ($(tail -1 "$state/vagrant-$vm.err")) - tried each poll while it runs"
      touch "$state/failing.$vm"
      return 1
    fi
  fi
  rm -f "$state/connected.$vm"
  "$ssh_bin" -F "$cfg" "${ssh_opts[@]}" "$vm" \
    'cat /proc/sys/kernel/random/boot_id && exec sudo -n journalctl -k -b -f -o short-iso --no-pager' 2> "$state/ssh-$vm.err" \
    | python3 -I -c "$follower" "$vm" "$cfg" "$ssh_bin" "${ssh_opts[*]}" "$ops" "$oom" "$state" "$dir/oom-watch.log"
  rc=("${PIPESTATUS[@]}")
  if [ -e "$state/connected.$vm" ]; then
    log "$vm: its kernel log's connection ended (ssh rc ${rc[0]}, reader rc ${rc[1]}) - followed again while it runs"
  else
    [ -e "$state/failing.$vm" ] || log "$vm: its kernel log not reached (ssh rc ${rc[0]}: $(tail -1 "$state/ssh-$vm.err")) - tried each poll while it runs"
    touch "$state/failing.$vm"
  fi
}

case "${1:-}" in
  watch)
    mkdir -p "$dir" "$oom" "$state"
    exec 8> "$dir/oom-watch.lock"
    flock 8
    now_s > "$dir/oom-watch.wanted"
    out=$(readlink "/proc/$$/fd/1" 2> /dev/null || true)
    if [ -t 1 ] || [ -f "$out" ]; then
      if st=$(start_time "$PPID"); then
        entry="$PPID $st $out"
        (
          flock 6
          grep -qxF "$entry" "$state/listeners" 2> /dev/null || echo "$entry" >> "$state/listeners"
        ) 6>> "$state/listeners.lock"
        told="each kill written here too (while pid $PPID lives)"
      else
        told="this caller's parent (pid $PPID) gone: not told of kills"
      fi
    else
      told="this output is no terminal nor file (${out:-none}): not told of kills"
    fi
    if ! flock -n "$dir/oom-watch.alive" true && live_watcher; then
      echo "the OOM watcher watches already (pid $(cat "$dir/oom-watch.pid" 2> /dev/null || echo '?')); $told"
      exit 0
    fi
    rm -f "$dir/oom-watch.pid"
    env -i PATH="$PATH" HOME="$HOME" COPY_VAGRANTFILE="$vagrantfile" COPY_OOM_DIR="$dir" COPY_OOM_UPTIME="$uptime" \
      COPY_OOM_MACHINES="$machines_dir" COPY_OOM_VIRSH="$virsh_bin" COPY_OOM_VAGRANT="$vagrant_bin" COPY_OOM_SSH="$ssh_bin" \
      COPY_OOM_POLL="$poll" COPY_OOM_GRACE="$grace" COPY_OOM_CONNECT="$connect" COPY_OOM_ALIVE="$alive" \
      setsid "$0" _loop 8>&- > /dev/null 2>> "$dir/oom-watch.log" < /dev/null &
    child=$!
    end=$(($(now_s) + 30))
    while [ "$(now_s)" -lt "$end" ]; do
      { live_watcher && ! flock -n "$dir/oom-watch.alive" true; } && {
        echo "the OOM watcher watches (pid $(cat "$dir/oom-watch.pid")): each running VM's kernel log, each kill in $oom/kills.log; $told"
        exit 0
      }
      kill -0 "$child" 2> /dev/null || break
      sleep 0.05
    done
    echo "REFUSED: the OOM watcher did not start (pid $child) - $dir/oom-watch.log"
    exit 1
    ;;
  _loop)
    set +e
    exec 7> "$dir/oom-watch.alive"
    flock -w 10 7 || { log "watcher $$ not started: oom-watch.alive held past 10 s (the pid file: $(cat "$dir/oom-watch.pid" 2> /dev/null || echo none))"; exit 0; }
    echo $$ > "$dir/oom-watch.pid"
    log "watcher $$ started: each running VM's kernel log followed, polls ${poll} s apart"
    trap 'log "watcher $$ ended"; trap "" TERM; kill -TERM 0 2> /dev/null' EXIT
    declare -A fpid=()
    quiet=$(now_s) virsh_down=no
    while :; do
      if ! up=$(exec 7>&-; running); then
        [ "$virsh_down" = yes ] || log "libvirt's domains could not be listed (virsh) - still watching"
        virsh_down=yes
        sleep "$poll" 7>&-
        continue
      fi
      virsh_down=no
      if [ -n "$up" ]; then quiet=$(now_s); fi
      if [ -z "$up" ] && [ $(($(now_s) - quiet)) -ge "$grace" ]; then
        exec 9> "$dir/oom-watch.lock"
        flock 9
        wanted=$(cat "$dir/oom-watch.wanted" 2> /dev/null)
        if [[ $wanted =~ ^[0-9]+$ ]] && [ "$wanted" -gt "$quiet" ]; then
          quiet=$(now_s)
          exec 9>&-
        else
          exit 0
        fi
      fi
      while read -r vm; do
        if grep -qxF "$vm" <<< "$up"; then
          p=${fpid[$vm]:-}
          if [ -z "$p" ] || ! kill -0 "$p" 2> /dev/null; then
            follow "$vm" 7>&- < /dev/null &
            fpid[$vm]=$!
          fi
        else
          rm -f "$state/ssh-config.$vm"
        fi
      done < <(machines)
      sleep "$poll" 7>&-
    done
    ;;
  report)
    if [ -n "${2:-}" ]; then
      since=$(date -u -d "$2" '+%Y-%m-%dT%H:%M:%SZ' 2> /dev/null) || { echo "REFUSED: copy-oom-watch report's time '$2' - no time date reads"; exit 2; }
    else
      first=""
      while read -r vm; do
        t=$(stat -c %Y "$machines_dir/$vm/libvirt/id" 2> /dev/null) || continue
        if [ -z "$first" ] || [ "$t" -lt "$first" ]; then first=$t; fi
      done < <(machines)
      since=$(date -u -d "@${first:-0}" '+%Y-%m-%dT%H:%M:%SZ')
    fi
    kills=$(awk -v s="$since" '$1 == "OOM" && $2 == "KILL" { t = $6; sub(/:$/, "", t); if (t >= s) print }' "$oom/kills.log" 2> /dev/null || true)
    if [ -n "$kills" ]; then echo "$kills"; else echo "no OOM kill in the copy since $since"; fi
    ;;
  stop)
    if ! live_watcher; then echo "no OOM watcher runs"; exit 0; fi
    p=$(cat "$dir/oom-watch.pid")
    kill -TERM -- "-$p" 2> /dev/null || kill -TERM "$p" 2> /dev/null || true
    flock "$dir/oom-watch.alive" true
    while kill -0 -- "-$p" 2> /dev/null; do sleep 0.05; done  # its followers gone too
    rm -f "$dir/oom-watch.pid"
    echo "the OOM watcher (pid $p) stopped"
    ;;
  *) echo "usage: $0 watch | report [since] | stop"; exit 2 ;;
esac
