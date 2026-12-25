#!/bin/bash
# Runs every Ansible unit harness (localhost plays, no infrastructure). Each
# harness directory carries its own run.sh; a non-zero exit fails the build.
# Usage: tests/ansible/unit/run.sh [harness directory, default this one]
# UNIT_JOBS harnesses run side by side, as processes (default 4 - one by one the suite outgrew Woodpecker's 60 min
# limit, 2026-10-20; CI's step sets 8, its 8 CPUs since 2026-11-25); each one's output is printed whole, in the suite's
# order.
set -u
# a directory that is none fails (an empty H globbed /*/run.sh)
H=$(cd "${1:-$(dirname "$0")}" && pwd) || exit 1
JOBS=${UNIT_JOBS:-4}
[[ $JOBS =~ ^[1-9][0-9]*$ ]] || { echo "UNIT_JOBS=$JOBS: a positive number of harnesses at once"; exit 1; }
# everything the runner makes lives here, removed at its end (a harness's own temp directory too: eleven left Python
# temp directories in /tmp - RAM here - on every run)
ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
shopt -s nullglob
harnesses=("$H"/*/run.sh)
[ "${#harnesses[@]}" -gt 0 ] || { echo "no harness in $H (a directory of harness directories)"; exit 1; }

# Which harnesses this run takes: all of them - or, UNIT_CHANGED=<file> (the change's files as git's --name-status
# prints them, or "ALL <why>": scripts/ci-changed.sh), those the change touches by what each really OPENS (reads.py and
# its map, reads.json - a harness opening none of the changed files cannot change its verdict). Those run in a private
# copy of the tree with their opens recorded, and one that opens what the map does not hold for it fails: the map is
# renewed in the same change. UNIT_RECORD=<file>: every harness run so and the map written there - with UNIT_CHANGED
# beside it, the harnesses the change touches alone, their entries renewed in the map and the others kept.
TRACE=""
if [ -n "${UNIT_CHANGED:-}" ]; then
  chosen=$(python3 "$H/reads.py" select "$H/reads.json" "$UNIT_CHANGED") || { echo "unit suite: the harnesses to run not chosen"; exit 1; }
  case $chosen in
    ALL*) echo "unit suite: every harness (${#harnesses[@]}) - ${chosen#ALL }" ;;
    *)
      all=${#harnesses[@]} kept=()
      for r in "${harnesses[@]}"; do
        if grep -qxF "$(basename "$(dirname "$r")")" <<< "$chosen"; then kept+=("$r"); fi
      done
      harnesses=("${kept[@]}")
      echo "unit suite: ${#harnesses[@]} of $all harnesses - those this change touches"
      [ "${#harnesses[@]}" -gt 0 ] || exit 0
      TRACE=check ;;
  esac
fi
if [ -n "${UNIT_RECORD:-}" ]; then
  TRACE=record
  mkdir "$ROOT/records"
fi

# run_one <index> <run.sh>: the harness's output in $ROOT/<index>.log, its verdict (0/1) in $ROOT/<index>.rc
run_one() {
  local i=$1 r=$2 name fence scratch rc=0 t0=$SECONDS
  name=$(basename "$(dirname "$r")")
  # fenced: no harness reaches a real host - ssh, kubectl, vagrant and virsh here fail loudly (a harness's own stubs, earlier
  # on its PATH, answer instead); one did, reading ten's clock over ssh (2026-10-07/08). Each call leaves a hit, and a
  # harness that left one fails - also when it tolerated the call's failure (the exit 97 could pass a negative case, the
  # FENCED line unseen). A fence of its own per harness, so the one named is the one that called; FENCE exported: a
  # harness that rebuilds its PATH puts it first again
  fence="$ROOT/fence-$i"; scratch="$ROOT/tmp-$i"
  mkdir -p "$fence" "$scratch"
  for tool in ssh kubectl vagrant virsh; do
    printf '#!/bin/sh\necho "FENCED: a unit harness ran %s $*" >&2\necho "%s $*" >> "%s/hits"\nexit 97\n' \
      "$tool" "$tool" "$fence" > "$fence/$tool"
    chmod +x "$fence/$tool"
  done
  {
    echo "== $name"
    # each harness started as CI's container and a terminal start it: no signal blocked (a tool's shell blocks SIGCHLD -
    # harmless to bash's traps, measured 2026-10-08, but not how CI runs them); every signal a harness's cases send at
    # its default - an ignored one survives the exec and cannot be trapped by bash (a caller's `nohup`, or this runner's
    # own background jobs, which ignore INT and QUIT, made a stop case pass on nothing); SIGPIPE and SIGXFSZ too: Python
    # ignores them (a write to a closed pipe then no longer ends a shell - vagrant-smoke's heartbeat case)
    # (a harness that runs this runner itself - on its own directory of harnesses - is handed neither variable)
    if [ -n "$TRACE" ]; then
      FENCE=$fence PATH="$fence:$PATH" TMPDIR=$scratch env -u UNIT_CHANGED -u UNIT_RECORD \
        python3 "$H/reads.py" run "$r" "$ROOT/$i.reads" < /dev/null || rc=1
    else
    FENCE=$fence PATH="$fence:$PATH" TMPDIR=$scratch env -u UNIT_CHANGED -u UNIT_RECORD python3 -c 'import os, signal, sys
signal.pthread_sigmask(signal.SIG_SETMASK, [])
for s in (signal.SIGPIPE, signal.SIGXFSZ, signal.SIGINT, signal.SIGHUP, signal.SIGQUIT, signal.SIGTERM):
    signal.signal(s, signal.SIG_DFL)
os.execvp("bash", ["bash", sys.argv[1]])' "$r" < /dev/null || rc=1
    fi
    if [ -s "$fence/hits" ]; then
      echo "FENCED: $name reached a real host: $(tr '\n' ';' < "$fence/hits")"
      rc=1
    fi
    if [ "$TRACE" = check ]; then
      python3 "$H/reads.py" stale "$H/reads.json" "$name" "$ROOT/$i.reads" || rc=1
    elif [ "$TRACE" = record ] && [ -s "$ROOT/$i.reads" ]; then
      cp "$ROOT/$i.reads" "$ROOT/records/$name.json"
    fi
    # its last line: its time on the clock and its processes' CPU time - where the step's minutes go (long on the clock,
    # short on CPU: it waits; its CPU near its clock: it competes for the step's CPUs). `times` in this shell, never in a
    # $( ): a subshell's own children are none, its count 0
    times > "$ROOT/$i.times"
    echo "-- $name: $((SECONDS - t0)) s, $(awk 'NR == 2 { split($1, u, /[ms]/); split($2, k, /[ms]/)
      printf "%d", u[1] * 60 + u[2] + k[1] * 60 + k[2] }' "$ROOT/$i.times") s CPU"
  } > "$ROOT/$i.log" 2>&1
  rm -rf "$fence" "$scratch"
  echo "$rc" > "$ROOT/$i.rc.tmp" && mv "$ROOT/$i.rc.tmp" "$ROOT/$i.rc"
}

rc=0
next=0   # the first harness whose output is not printed yet
# flush: print every finished harness's output from $next on, in the suite's order, up to the first still running
flush() {
  while [ "$next" -lt "${#harnesses[@]}" ] && [ -e "$ROOT/$next.rc" ]; do
    cat "$ROOT/$next.log"
    [ "$(cat "$ROOT/$next.rc")" = 0 ] || rc=1
    next=$((next + 1))
  done
}
running=0
for i in "${!harnesses[@]}"; do
  if [ "$running" -ge "$JOBS" ]; then
    wait -n
    running=$((running - 1))
    flush
  fi
  run_one "$i" "${harnesses[$i]}" &
  running=$((running + 1))
done
wait
flush
# every job has ended: a harness still unprinted recorded no verdict - its runner killed (OOM, a stray kill) - a failure,
# named, and the ones after it printed and judged as usual
while [ "$next" -lt "${#harnesses[@]}" ]; do
  if [ -e "$ROOT/$next.rc" ]; then
    flush
    continue
  fi
  name=$(basename "$(dirname "${harnesses[$next]}")")
  # its log (its heading first) as far as it got
  if [ -s "$ROOT/$next.log" ]; then cat "$ROOT/$next.log"; else echo "== $name"; fi
  echo "NO VERDICT: $name - its runner ended before recording one"
  rc=1
  next=$((next + 1))
done
if [ "$TRACE" = record ]; then
  python3 "$H/reads.py" join "$ROOT/records" "$UNIT_RECORD" && echo "unit suite: the map written - $UNIT_RECORD" || rc=1
fi
exit $rc
