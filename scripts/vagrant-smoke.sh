#!/usr/bin/env bash
# vagrant-smoke.sh - run production's k6 smoke test against the Vagrant copy of production, on demand (after a
# change).
#
# The chart's PostSync hook runs it on every sync of the apps, as in production; this runs the very same Job when the
# test asks: rendered from platform's schnappy chart with production's values, changed only in what lets it run beside
# the hook without touching Argo's objects - its own Job and script ConfigMap names (this run's: a run left behind by
# a stopped check never deletes another's), no hook annotations, no retries.
# It reads the client secret the chart's ExternalSecret already made. TLS is verified as in production: the Vagrant
# copy serves production's own *.pmon.dev certificate (tests/ansible/copy/production-state.yml). Prints k6's checks;
# exit 0 only if k6 passed (set -e + pipefail carry the remote shell's exit 1 out). One failure alone runs it once more:
# its latency threshold crossed with every check passed and no request failed - the first requests after a step
# (Istio's sidecar steps restarting every pod: p95 2.9 and 3.1 s over 12 requests; Tempo's and ClickHouse's restarting
# no app: 2.09 and 2.69 s); that run decides.
# Any other failure stands (production's own Job retries every failure three times; this one, none but that).
#
# Leaves nothing behind: the remote shell deletes the run's Job and ConfigMap when it ends - also when its connection
# is gone (a heartbeat it writes fails then), its caller stopped.
#
# Usage: scripts/vagrant-smoke.sh [infra ref, default main] [platform ref, default main]
#        (the refs the mirror pushed; read from the ../infra and ../platform checkouts' git, never their working trees)
set -euo pipefail
ops=$(cd "$(dirname "$0")/.." && pwd)
infra_ref=${1:-main}
platform_ref=${2:-main}
mkdir -p "$ops/.copy"
work=$(mktemp -d "$ops/.copy/smoke.XXXX")
trap 'rm -rf "$work"' EXIT
name=vagrant-k6-smoke-$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')
# the run's bound (15 minutes) and its poll, given to the remote shell as its arguments - ssh forwards no environment and
# sudo resets it (the caller's were read on the VM as unset); numbers only: they go on that shell's command line. A
# poll of some time (0 polled the API server without a pause)
SMOKE_SECONDS=${SMOKE_SECONDS:-900} SMOKE_POLL=${SMOKE_POLL:-5}
[[ $SMOKE_SECONDS =~ ^[1-9][0-9]*$ && $SMOKE_POLL =~ ^([1-9][0-9]*(\.[0-9]+)?|0?\.[0-9]*[1-9][0-9]*)$ ]] \
  || { echo "SMOKE_SECONDS=$SMOKE_SECONDS SMOKE_POLL=$SMOKE_POLL: not numbers of seconds"; exit 1; }

git -C "$ops/../platform" archive "$platform_ref" helm/schnappy | tar -x -C "$work"
git -C "$ops/../infra" show "$infra_ref:clusters/production/schnappy-production-apps/values.yaml" > "$work/values.yaml"
helm template schnappy-production "$work/helm/schnappy" -n schnappy-production -f "$work/values.yaml" \
  --set smokeTest.enabled=true > "$work/rendered.yaml"

cat > "$work/pick.py" <<'EOF'
import sys, yaml
docs, name = [d for d in yaml.safe_load_all(open(sys.argv[1])) if d], sys.argv[2]
cms = [d for d in docs if d.get("kind") == "ConfigMap" and d["metadata"]["name"] == "schnappy-k6-smoke"]
jobs = [d for d in docs if d.get("kind") == "Job" and d["metadata"]["name"].endswith("-k6-smoke")]
if len(cms) != 1 or len(jobs) != 1:
    sys.exit(f"smoke render: expected one k6 Job and its script ConfigMap, got {len(jobs)} and {len(cms)}")
cm, job = cms[0], jobs[0]
# a smoke run's by its label: the next run removes what one left behind (its connection and its cleanup both cut)
labels = {"app.kubernetes.io/name": "vagrant-k6-smoke"}
cm["metadata"] = {"name": name, "labels": labels}
job["metadata"] = {"name": name, "labels": labels}
job["spec"]["backoffLimit"] = 0
mounts = [v for v in job["spec"]["template"]["spec"]["volumes"]
          if v.get("configMap", {}).get("name") == "schnappy-k6-smoke"]
if len(mounts) != 1:
    sys.exit("smoke render: the Job no longer mounts ConfigMap schnappy-k6-smoke - update this script")
mounts[0]["configMap"]["name"] = name
# every sample tagged with the run's name: its metrics told apart in Mimir from the PostSync hook's own k6 (the same
# namespace and source tags) - the remote shell asks for them by it
k6 = [c for c in job["spec"]["template"]["spec"].get("containers", []) if c.get("name") == "k6"]
if len(k6) != 1 or k6[0].get("command", [])[:2] != ["k6", "run"]:
    sys.exit("smoke render: the Job's k6 container no longer runs 'k6 run' - update this script")
k6[0]["command"][2:2] = ["--tag", f"testid={name}"]
print(yaml.safe_dump_all([cm, job], sort_keys=False))
EOF

cd "$ops"
# plain ssh with the VMs' config when the caller has it (VAGRANT_SSH_CONFIG, scripts/copy-checks.sh): Vagrant
# runs one action per machine at a time, so a `vagrant ssh` beside another one fails - and each costs its start-up
# (vagrant ssh's own "Connection ... closed." noise dropped; any other error is kept)
vssh() {
  if [ -n "${VAGRANT_SSH_CONFIG:-}" ]; then
    ssh -F "$VAGRANT_SSH_CONFIG" "$1" "$2"
  else
    vagrant ssh "$1" -c "$2" 2> >(grep -v '^Connection to .* closed\.' >&2)
  fi
}
# one run of the Job under its own name: its output said, and kept ($work/out); its exit the run's
smoke() {
local name=$1
python3 "$work/pick.py" "$work/rendered.yaml" "$name" > "$work/smoke.yaml" || return 1
vssh kubeadm "cat > /tmp/$name.yaml" < "$work/smoke.yaml" || return 1
# One remote shell does the whole run, polling the Job's end itself: no waiter to stop, none to outlive it. Each poll
# writes a heartbeat (a carriage return, dropped here): once the connection is gone the write fails and the shell ends
# - its EXIT trap deletes the run's Job and ConfigMap, silently (a write would end it at once).
vssh kubeadm "sudo bash -s $name $SMOKE_SECONDS $SMOKE_POLL" <<'SH' | tr -d '\r' | tee "$work/out"
set -u
NAME=$1 SMOKE_SECONDS=$2 SMOKE_POLL=$3
# every call bounded: a hung API server held the poll for good
K="kubectl --kubeconfig /etc/kubernetes/admin.conf --request-timeout=30s -n schnappy-production"
cleanup() {
  $K delete job "$NAME" --ignore-not-found --wait=false > /dev/null 2>&1
  $K delete configmap "$NAME" --ignore-not-found > /dev/null 2>&1
  rm -f "/tmp/$NAME.yaml" "/tmp/$NAME.ended" "/tmp/$NAME.seen"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM PIPE
# what an earlier run left (its connection and its cleanup both cut - its own end deletes it otherwise), said so:
# only what outlived any run's bound (another run's, still within it, is that run's own)
cutoff=$(( $(date +%s) - SMOKE_SECONDS - 300 ))
if left=$($K get job,configmap -l app.kubernetes.io/name=vagrant-k6-smoke \
    -o jsonpath='{range .items[*]}{.kind}/{.metadata.name} {.metadata.creationTimestamp}{"\n"}{end}' 2>&1); then
  gone=""
  while read -r obj made; do
    [ -n "$obj" ] && [ "$(date -d "$made" +%s)" -lt "$cutoff" ] || continue
    $K delete "${obj,,}" --ignore-not-found --wait=false > /dev/null 2>&1 && gone+=" ${obj#*/}"
  done <<< "$left"
  [ -z "$gone" ] || echo "an earlier run's leftovers removed:$gone"
else
  echo "an earlier run's leftovers not read: $(tr '\n' ' ' <<< "$left")"
fi
$K apply -f "/tmp/$NAME.yaml" || { echo "SMOKE FAILED: the Job not applied"; exit 1; }
rm -f "/tmp/$NAME.yaml"
ended=""
# 15 minutes by the clock (180 polls of up to 35 s each were up to 105) - the VM's uptime: bash's SECONDS follows the
# wall clock, which a step moves (chrony's at the VM's boot)
read -r up _ < /proc/uptime
end=$(( ${up%.*} + SMOKE_SECONDS ))
while read -r up _ < /proc/uptime && [ "${up%.*}" -lt "$end" ]; do
  printf '\r' 2> /dev/null
  # read back from a file, never a command substitution: bash 5.2 runs a pending trap as it parses one and loses it
  # there ("trap: unexpected EOF") - a signal arriving then went unheeded (scripts/copy-checks.sh says more)
  $K get job "$NAME" -o jsonpath='{.status.conditions[?(@.status=="True")].type}' > "/tmp/$NAME.ended" 2> /dev/null
  ended=""; read -r ended < "/tmp/$NAME.ended" || true
  case "$ended" in *Complete* | *Failed*) break ;; esac
  sleep "$SMOKE_POLL"
done
echo "--- k6 checks"
$K logs "job/$NAME" -c k6 --tail=80 | grep -E '[✓✗]|http_req_failed|level=(error|warning)' | head -40
passed=$($K get job "$NAME" -o jsonpath='{.status.succeeded}')
# its checks are printed above; a failed pod left behind would hold the next settle wait (argo-settled.yml) - the
# EXIT trap deletes the Job and its ConfigMap
# k6 exits 0 with its remote write failing (the observability review, 2026-11-25): passed only once the run's own metrics
# are in Mimir - k6_checks_rate, which production's K6Smoke rules read, under the run's testid (pick.py tags them)
if [ "$passed" = 1 ]; then
  seen=0
  for _ in {1..12}; do
    # read back from a file, as the wait above: no command substitution while the traps are armed
    $K get --raw "/api/v1/namespaces/schnappy-infra/services/schnappy-mimir:9009/proxy/prometheus/api/v1/query?query=count(k6_checks_rate%7Btestid%3D%22$NAME%22%7D)" 2> /dev/null \
      | python3 -c 'import json, sys; print(len(json.load(sys.stdin)["data"]["result"]))' > "/tmp/$NAME.seen" 2> /dev/null || echo 0 > "/tmp/$NAME.seen"
    seen=0; read -r seen < "/tmp/$NAME.seen" || true
    [ "${seen:-0}" -gt 0 ] && break
    sleep "$SMOKE_POLL"
  done
  [ "${seen:-0}" -gt 0 ] || { echo "SMOKE FAILED: k6 passed, but its metrics never reached Mimir (k6_checks_rate, testid $NAME - its remote write)"; exit 1; }
fi
if [ "$passed" = 1 ]; then echo "SMOKE PASSED"; else echo "SMOKE FAILED${ended:+ ($ended)}"; exit 1; fi
SH
}

# the run failed on its latency alone, as k6 printed it: its one error the http_req_duration threshold crossed, every
# check passed (the checks' threshold among them), no request failed
latency_only() {
  awk '
    /level=error/ { if ($0 ~ /thresholds on metrics .http_req_duration. have been crossed/) dur = 1; else other = 1 }
    /✗/ { if ($0 ~ /✗ .p\(95\)<[0-9]+. /) lat = 1; else other = 1 }
    /✓/ { passed = 1 }
    /http_req_failed[.]*: 0\.00% / { none_failed = 1 }
    END { exit !(dur && lat && passed && none_failed && !other) }' "$1"
}

if smoke "$name"; then exit 0; fi
latency_only "$work/out" || exit 1
# a second chance whatever the step restarted: the first requests after Tempo's or ClickHouse's step crossed it with no
# production container restarted (2026-10-10); production's own Job retries any failure three times
echo "SMOKE: its latency threshold alone crossed (the first requests after a change) - once more, that run decides"
name=vagrant-k6-smoke-$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')
smoke "$name"
