#!/bin/bash
# restart-mesh-workloads.yml (the Istio steps 03-09): the data tier restarts first and is back - Ready, not only on the
# new sidecar - before the apps restart onto it (production has one Postgres primary, one Kafka broker, one ScyllaDB
# node): a StatefulSet's replicas ready and updated, a CNPG cluster healthy with every instance ready, a Strimzi pod
# set's pods ready. A pod that has the new sidecar is not yet a pod that serves. The playbook on localhost against a
# kubectl stub: its pods take the target sidecar when their owner restarts, and the data tier turns ready only polls
# later; the stub records whether it was ready when the Deployment restarted. An owner it cannot restart still fails.
# And the sidecar's mode: istiod's ENABLE_NATIVE_SIDECARS flipped (or unset - native, Istio's default since 1.27), every
# pod of the other mode is restarted though its version is the target's; a pod's own nativeSidecar annotation decides
# for it; pods already in their mode are left alone. Each condition of "back" alone holds the apps (a StatefulSet's
# pods updated and its revisions one, a CNPG cluster's phase and its every instance, a Strimzi pod set of pods); the
# data loop's bound, its set -e (the pod list unreadable mid-loop), the 600 s rollout wait, the last wait, the cni wait
# and a Pending pod each a case that fails without it (test-quality audit, 2026-11-19 - each reverted and run).
set -u
cd "$(dirname "$0")/../../../.." || exit 1
AP=$(command -v ansible-playbook || echo deploy/ansible/venv/bin/ansible-playbook)
PY=$(dirname "$(readlink -f "$AP")")/python3
[ -x "$PY" ] || PY=python3
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "    got:  $2"; echo "    want: $3"; fails=$((fails + 1)); fi
}
mkdir "$W/bin" "$W/s"
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
# state: $S/<owner> exists once restarted; $S/polls.<owner> counts the readiness reads since
S=$W/s
echo "kubectl $*" >> "$W/calls"
a=" $* "
# READY_AFTER: polls until a data workload is ready; SLOW (one of db, pg, kafka) takes 6 - each kind's own wait shown
after() { [ "$1" = "${SLOW:-}" ] && echo 6 || echo "${READY_AFTER:-3}"; }
ready() { [ -e "$S/$1" ] && [ "$(cat "$S/polls.$1" 2>/dev/null || echo 0)" -ge "$(after "$1")" ]; }
poll() { [ -e "$S/$1" ] && echo $(( $(cat "$S/polls.$1" 2>/dev/null || echo 0) + 1 )) > "$S/polls.$1"; }
# TARGET: the version restarted onto (1.27.9; 1.26.9 - before native was Istio's default); the old one before it
v() { { [ "$1" = web ] && [ -n "${WEB_STALE:-}" ]; } && { echo 1.26.8; return; }
  [ -e "$S/$1" ] || [ -n "${SAME_VERSION:-}" ] && echo "${TARGET:-1.27.9}" || echo 1.26.8; }
# the sidecar's mode: OLD_MODE before its owner restarts it, NEW_MODE after (classic | native)
m() { [ -e "$S/$1" ] && echo "${NEW_MODE:-classic}" || echo "${OLD_MODE:-classic}"; }
# a data workload restarted: were the ones restarted before it ready again (one at a time)?
others() { local x r=ready; for x in pg kafka db; do [ "$x" = "$1" ] || { [ -e "$S/$x" ] && ! ready "$x" && r="NOT ready ($x)"; }; done
  echo "$1 restarted: others $r" >> "$W/data-order"; }
case "$a" in
  *" rollout status deployment/${ROLLOUT_FAIL:-none} "*) exit 1 ;;
  *" rollout status "*) exit 0 ;;
  # the env's value by the playbook's exact jsonpath (a malformed one reads nothing)
  *" get deployment istiod -o jsonpath={.spec.template.spec.containers[0].env[?(@.name==\"ENABLE_NATIVE_SIDECARS\")].value} "*)
    printf '%s' "${NATIVE_ENV-false}" ;;
  *" get deployment istiod "*ENABLE_NATIVE*) exit 0 ;;
  *" get deployment istiod "*) echo "docker.io/istio/pilot:${TARGET:-1.27.9}" ;;
  # CNI_OLD: the istio-cni DaemonSet still on the version before the target
  *" get daemonset istio-cni-node "*) [ -n "${CNI_OLD:-}" ] && echo "docker.io/istio/install-cni:1.26.8" \
      || echo "docker.io/istio/install-cni:${TARGET:-1.27.9}" ;;
  *" get pods,replicasets -A -o json "*)
    echo x >> "$S/podreads"
    [ -n "${PODS_FAIL_AFTER:-}" ] && [ "$(wc -l < "$S/podreads")" -gt "$PODS_FAIL_AFTER" ] \
      && { echo "error: the server is currently unable to handle the request" >&2; exit 1; }
    pod() {  # pod <ns> <name> <owner kind> <owner> <version> [<mode> [<its nativeSidecar annotation> [<labels json> [<phase>]]]]
      # mode: classic, native, or init (an istio-proxy init container without restartPolicy Always - no native sidecar)
      local proxy="{\"name\": \"istio-proxy\", \"image\": \"istio/proxyv2:$5\"" ann="" lab=""
      [ -z "${7:-}" ] || ann=", \"annotations\": {\"sidecar.istio.io/nativeSidecar\": \"$7\"}"
      [ -z "${8:-}" ] || lab=", \"labels\": $8"
      case "${6:-classic}" in
        native) spec="\"initContainers\": [$proxy, \"restartPolicy\": \"Always\"}], \"containers\": [{\"name\": \"app\"}]" ;;
        init) spec="\"initContainers\": [$proxy}], \"containers\": [{\"name\": \"app\"}]" ;;
        *) spec="\"containers\": [$proxy}]" ;;
      esac
      echo "{\"kind\": \"Pod\", \"metadata\": {\"namespace\": \"$1\", \"name\": \"$2\", \"ownerReferences\": [{\"kind\": \"$3\", \"name\": \"$4\"}]$ann$lab},
      \"status\": {\"phase\": \"${9:-Running}\"}, \"spec\": {$spec}}"; }
    echo "{\"items\": [$(pod d db-0 StatefulSet db "$(v db)" "$(m db)"), $(pod d pg-1 Cluster pg "$(v pg)" "$(m pg)"),
      $(pod d kafka-0 StrimziPodSet kafka "$(v kafka)" "$(m kafka)"), $(pod a web-x ReplicaSet web-rs "$(v web)" "$( [ -e "$S/web" ] && m web || echo "${WEB_MODE:-$(m web)}")" "${WEB_ANN:-}" "" "${WEB_PHASE:-Running}"),
      $(pod g gw-x ReplicaSet gw-rs "$(v gw)" classic "" '{"sidecar.istio.io/inject": "false"}'),
      {\"kind\": \"ReplicaSet\", \"metadata\": {\"namespace\": \"g\", \"name\": \"gw-rs\", \"ownerReferences\": [{\"kind\": \"Deployment\", \"name\": \"gw\"}]}},
      $(pod g gw2-x ReplicaSet gw2-rs "$(v gw2)" classic "" '{"gateway.networking.k8s.io/gateway-name": "gw2"}'),
      {\"kind\": \"ReplicaSet\", \"metadata\": {\"namespace\": \"g\", \"name\": \"gw2-rs\", \"ownerReferences\": [{\"kind\": \"Deployment\", \"name\": \"gw2\"}]}},
      $(pod g gw3-x ReplicaSet gw3-rs "$(v gw3)" classic "" '{"istio.io/gateway-name": "gw3"}'),
      {\"kind\": \"ReplicaSet\", \"metadata\": {\"namespace\": \"g\", \"name\": \"gw3-rs\", \"ownerReferences\": [{\"kind\": \"Deployment\", \"name\": \"gw3\"}]}}
      ${JOB:+, $(pod a job-x Job job-1 "$(v job)" classic)},
      {\"kind\": \"ReplicaSet\", \"metadata\": {\"namespace\": \"a\", \"name\": \"web-rs\", \"ownerReferences\": [{\"kind\": \"Deployment\", \"name\": \"web\"}]}}
      ${ODD:+, $(pod a odd-0 Lonely odd 1.26.8)}]}" ;;
  *" rollout restart statefulset/db "*) others db; touch "$S/db" ;;
  *" annotate clusters.postgresql.cnpg.io pg "*) others pg; touch "$S/pg" ;;
  *" annotate strimzipodsets.core.strimzi.io kafka "*) others kafka; touch "$S/kafka" ;;
  *" rollout restart deployment/gw "*) touch "$S/gw" ;;
  *" rollout restart deployment/gw2 "*) touch "$S/gw2" ;;
  *" rollout restart deployment/gw3 "*) touch "$S/gw3" ;;
  *" rollout restart deployment/web "*)
    touch "$S/web"
    { ready db && ready pg && ready kafka && echo "web restarted: data tier ready" || echo "web restarted: data tier NOT ready"; } >> "$W/order" ;;
  *" get statefulset db "*) poll db; r=0 u=1 cur=b; ready db && r=1
    case ${READY_SHAPE:-} in sts-updated) u=0 ;; sts-revision) cur=a ;; esac
    echo "{\"spec\": {\"replicas\": 1}, \"status\": {\"readyReplicas\": $r, \"updatedReplicas\": $u, \"currentRevision\": \"$cur\", \"updateRevision\": \"b\"}}" ;;
  *" get clusters.postgresql.cnpg.io pg "*) poll pg; ph="Upgrading cluster"; r=1; ready pg && { ph="Cluster in healthy state"; r=2; }
    case ${READY_SHAPE:-} in cnpg-instances) r=1 ;; cnpg-phase) ph="Upgrading cluster" ;; esac
    echo "{\"spec\": {\"instances\": 2}, \"status\": {\"phase\": \"$ph\", \"readyInstances\": $r}}" ;;
  *" get strimzipodsets.core.strimzi.io kafka "*) poll kafka; p=1 r=0; ready kafka && r=1
    [ "${READY_SHAPE:-}" = strimzi-nopods ] && { p=0; r=0; }
    echo "{\"status\": {\"pods\": $p, \"readyPods\": $r}}" ;;
  # the sidecar-or-opt-out check's read: a, d and g meshed (istio.io/rev=default), x not; in a, a pod with a sidecar
  # container and one with a native sidecar; BARE adds one with none - none (no opt-out), ann or lab (inject "false"
  # as an annotation or a label), unmeshed (in x), going (being deleted), pending (not running)
  *" get namespaces,pods -A -o json "*)
    ns() { echo "{\"kind\": \"Namespace\", \"metadata\": {\"name\": \"$1\"$2}}"; }
    bp() { echo "{\"kind\": \"Pod\", \"metadata\": {\"namespace\": \"$1\", \"name\": \"bare-x\"$2}, \"status\": {\"phase\": \"${3:-Running}\"}, \"spec\": {\"containers\": [{\"name\": \"app\"}]}}"; }
    case "${BARE:-}" in
      none) bare=$(bp a "") ;;
      ann) bare=$(bp a ', "annotations": {"sidecar.istio.io/inject": "false"}') ;;
      lab) bare=$(bp a ', "labels": {"sidecar.istio.io/inject": "false"}') ;;
      unmeshed) bare=$(bp x "") ;;
      going) bare=$(bp a ', "deletionTimestamp": "2026-11-29T00:00:00Z"') ;;
      pending) bare=$(bp a "" Pending) ;;
      *) bare="" ;;
    esac
    m=', "labels": {"istio.io/rev": "default"}'
    echo "{\"items\": [$(ns a "$m"), $(ns d "$m"), $(ns g "$m"), $(ns x ""),
      {\"kind\": \"Pod\", \"metadata\": {\"namespace\": \"a\", \"name\": \"classic-x\"}, \"status\": {\"phase\": \"Running\"}, \"spec\": {\"containers\": [{\"name\": \"app\"}, {\"name\": \"istio-proxy\"}]}},
      {\"kind\": \"Pod\", \"metadata\": {\"namespace\": \"d\", \"name\": \"native-x\"}, \"status\": {\"phase\": \"Running\"}, \"spec\": {\"initContainers\": [{\"name\": \"istio-proxy\", \"restartPolicy\": \"Always\"}], \"containers\": [{\"name\": \"app\"}]}}${bare:+, $bare}]}" ;;
  *) echo "unexpected: $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$W/bin/kubectl"
W=$W "$PY" - <<'PY'
import os, yaml
W = os.environ["W"]
play = yaml.safe_load(open("deploy/ansible/playbooks/restart-mesh-workloads.yml"))
for p in play:
    p.pop("become", None)
    p["hosts"] = "target"
    for t in p["tasks"]:  # the stub answers at once: no wait between tries
        if "delay" in t:
            t["delay"] = 0
    p["vars"]["data_delay"] = 0  # the data tier's own reads too
yaml.safe_dump(play, open(os.path.join(W, "play.yml"), "w"), sort_keys=False)
open(os.path.join(W, "hosts.yml"), "w").write(
    "all:\n  hosts:\n    target: {ansible_connection: local, ansible_python_interpreter: '{{ ansible_playbook_python }}'}\n")
PY
run() {  # run <env...>: rc - TARGET=<version> among them the version restarted onto (its -e istio_version too);
  # SIDECAR_MODE=<m> the run's -e sidecar_mode
  local t=1.27.9 a m=()
  for a in "$@"; do case "$a" in TARGET=*) t=${a#TARGET=} ;; SIDECAR_MODE=*) m=(-e "sidecar_mode=${a#SIDECAR_MODE=}") ;; esac; done
  rm -f "$W"/s/* "$W/calls" "$W/order" "$W/data-order"
  timeout 120 env "$@" PATH="$W/bin:$PATH" W="$W" ANSIBLE_NOCOLOR=1 "$AP" -i "$W/hosts.yml" "$W/play.yml" -e kubeconfig=/x \
    -e istio_version="$t" "${m[@]}" > "$W/out" 2>&1
  echo "rc=$?"
}
check "the data tier ready (3 reads after its restart): green" "$(run X=1)" "rc=0"
check "  the apps restarted onto a data tier that is ready again, not only on the new sidecar" \
  "$(cat "$W/order" 2>/dev/null)" "web restarted: data tier ready"
check "  each data workload's readiness read" \
  "$(grep -c -e ' get statefulset db ' "$W/calls") $(grep -c ' get clusters.postgresql.cnpg.io pg ' "$W/calls") \
$(grep -c ' get strimzipodsets.core.strimzi.io kafka ' "$W/calls")" "$(echo 3 3 3)"
for slow in db pg kafka; do
  run SLOW=$slow > /dev/null
  check "  $slow the last one ready: the apps waited for it" "$(cat "$W/order" 2>/dev/null)" "web restarted: data tier ready"
  check "  $slow slow: the data tier one at a time - each restarted after the one before it is ready again, Postgres first, then Kafka" \
    "$(tr '\n' ';' < "$W/data-order" 2>/dev/null)" "pg restarted: others ready;kafka restarted: others ready;db restarted: others ready;"
done
check "a restarted Deployment not rolling out (its new pod stuck): never green" \
  "$(run X=1 ROLLOUT_FAIL=web | cut -c1-4) $(grep -c 'rollout status deployment/web' "$W/calls") $(grep -c 'SIDECARS AT' "$W/out")" "rc=2 1 0"
check "an owner it cannot restart: refused before any restart" \
  "$(run ODD=1) $(grep -c -E ' rollout restart | annotate ' "$W/calls")" "rc=2 0"
check "a data workload never ready: the apps not restarted" "$(run READY_AFTER=999 | cut -c1-4) $(grep -c 'deployment/web' "$W/calls")" \
  "rc=2 0"
check "  its bound: Postgres (the first) read data_tries (60) times, then refused by name - never polled for ever" \
  "$(grep -c ' get clusters.postgresql.cnpg.io pg ' "$W/calls") $(grep -c 'Cluster d/pg not back after 60 reads - the apps not restarted' "$W/out")" "60 1"
# each condition of "back" alone: the workload ready by every other one, that one false - never back, the apps waited
for shape in "sts-updated:a StatefulSet's pods ready, not updated" "sts-revision:a StatefulSet's revisions apart (mid-roll)" \
  "cnpg-instances:a CNPG cluster healthy by its phase, one instance of two not ready" \
  "cnpg-phase:a CNPG cluster's instances ready, its phase not healthy" "strimzi-nopods:a Strimzi pod set of no pods (0 of 0 ready)"; do
  check "${shape#*:}: not back - refused, the apps not restarted" \
    "$(run READY_SHAPE="${shape%%:*}" | cut -c1-4) $(grep -c 'not back after 60 reads' "$W/out") $(grep -c 'deployment/web' "$W/calls")" "rc=2 1 0"
done
check "the pod list unreadable mid-loop (the API server away): the run stops there (set -e), never takes the workload for back" \
  "$(run PODS_FAIL_AFTER=1 | cut -c1-4) $(grep -c -E '(Cluster|StrimziPodSet|StatefulSet) d/[a-z]+ back ' "$W/out") $(grep -c 'deployment/web' "$W/calls")" "rc=2 0 0"
check "every restarted Deployment's rollout (web, the three gateways) waited for 600 s - no shorter (a Recreate pod: an image pull, an init)" \
  "$(run X=1 | cut -c1-4) $(grep -c -E ' rollout status (deployment|daemonset)/' "$W/calls") $(grep -E ' rollout status (deployment|daemonset)/' "$W/calls" | grep -vc -- ' --timeout=600s$')" \
  "rc=0 4 0"
check "a restarted Deployment's pods never on the new sidecar (the data tier fine): the last wait refuses - never SIDECARS AT" \
  "$(run WEB_STALE=1 | cut -c1-4) $(grep -c 'rollout restart deployment/web' "$W/calls") $(grep -c 'SIDECARS AT' "$W/out")" "rc=2 1 0"
check "istio-cni not on the target: refused before any restart" \
  "$(run CNI_OLD=1 | cut -c1-4) $(grep -c -E ' rollout restart | annotate ' "$W/calls")" "rc=2 0"
check "a Pending pod with the old sidecar (not yet scheduled, an image pulling): restarted too" \
  "$(run WEB_PHASE=Pending) $(grep -c 'rollout restart deployment/web' "$W/calls")" "rc=0 1"
# the mode: every sidecar on the target version already
restarted() { grep -c -E ' rollout restart | annotate ' "$W/calls"; }
check "native sidecars switched on (istiod's ENABLE_NATIVE_SIDECARS true), every pod classic: all four restarted, the data tier first, green" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true NEW_MODE=native) $(restarted) $(cat "$W/order" 2>/dev/null)" "rc=0 4 web restarted: data tier ready"
check "  unset (Istio's default since 1.27: native): the same" "$(run SAME_VERSION=1 NATIVE_ENV= NEW_MODE=native) $(restarted)" "rc=0 4"
check "  every pod native already: nothing restarted" "$(run SAME_VERSION=1 NATIVE_ENV=true OLD_MODE=native NEW_MODE=native) $(restarted)" "rc=0 0"
check "  a pod whose own annotation keeps it classic (nativeSidecar false): left alone, the other three restarted" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true NEW_MODE=native WEB_ANN=false) $(restarted) $(grep -c 'deployment/web' "$W/calls")" "rc=0 3 0"
check "classic again (ENABLE_NATIVE_SIDECARS false), every pod native: all restarted onto classic" \
  "$(run SAME_VERSION=1 NATIVE_ENV=false OLD_MODE=native NEW_MODE=classic) $(restarted)" "rc=0 4"
check "  a pod native by its own annotation (the Kafka backup's kind): left alone" \
  "$(run SAME_VERSION=1 NATIVE_ENV=false OLD_MODE=native NEW_MODE=classic WEB_ANN=true) $(grep -c 'deployment/web' "$W/calls")" "rc=0 0"
check "  restarted pods coming back in the wrong mode: never green (the wait for the mode, not the version alone) - the data tier's wait stops it before the apps" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true NEW_MODE=classic | cut -c1-4) $(grep -c 'deployment/web' "$W/calls")" "rc=2 0"
# a gateway's pod (the proxy its workload): its version judged, never its mode - native switched on, it stays classic
check "  a gateway's pod - by each label alone (inject false; Gateway API's gateway-name; Istio's gateway-name): never restarted for its mode, the run green" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true NEW_MODE=native) $(grep -c 'deployment/gw$' "$W/calls") $(grep -c 'deployment/gw2$' "$W/calls") $(grep -c 'deployment/gw3$' "$W/calls")" "rc=0 0 0 0"
check "  but each restarted for its version (an Istio upgrade)" \
  "$(run NATIVE_ENV=false) $(grep -c 'deployment/gw$' "$W/calls") $(grep -c 'deployment/gw2$' "$W/calls") $(grep -c 'deployment/gw3$' "$W/calls")" "rc=0 1 1 1"
check "unset below 1.27 (classic was Istio's default then): classic pods left alone" \
  "$(run TARGET=1.26.9 SAME_VERSION=1 NATIVE_ENV=) $(restarted)" "rc=0 0"
check "  a value neither true nor false: Istio's default for the version (1.27: native) - classic pods restarted" \
  "$(run SAME_VERSION=1 NATIVE_ENV=maybe NEW_MODE=native) $(restarted)" "rc=0 4"
check "  an annotation False: native, as Istio reads it (only exactly \"false\" is classic) - left alone" \
  "$(run SAME_VERSION=1 NATIVE_ENV=false OLD_MODE=native NEW_MODE=classic WEB_ANN=False) $(grep -c 'deployment/web' "$W/calls")" "rc=0 0"
check "  an annotation True (any case): native for that pod" \
  "$(run SAME_VERSION=1 NATIVE_ENV=false OLD_MODE=native NEW_MODE=classic WEB_ANN=True) $(grep -c 'deployment/web' "$W/calls")" "rc=0 0"
check "an istio-proxy init container without restartPolicy Always: no native sidecar - restarted onto one" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true OLD_MODE=native NEW_MODE=native WEB_MODE=init) $(grep -c 'rollout restart deployment/web' "$W/calls")" "rc=0 1"
check "a Job's pod of the other mode: listed, never restarted (it ends on its own), the run green" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true OLD_MODE=native NEW_MODE=native JOB=1) $(restarted) $(grep -c "Jobs left to finish on their own sidecar: \['Job a job-1'\]" "$W/out")" "rc=0 0 1"
# -e sidecar_mode: the switch's run refused until istiod injects that mode (else every pod reads in its mode: a green no-op)
check "sidecar_mode=native while istiod still injects classic (Argo not synced yet): refused, nothing restarted" \
  "$(run SAME_VERSION=1 NATIVE_ENV=false SIDECAR_MODE=native | cut -c1-4) $(restarted) $(grep -q 'wait until Argo synced istiod' "$W/out" && echo said || echo silent)" "rc=2 0 said"
check "  sidecar_mode=native once istiod injects native: the run as without it" \
  "$(run SAME_VERSION=1 NATIVE_ENV=true NEW_MODE=native SIDECAR_MODE=native) $(restarted)" "rc=0 4"
check "  sidecar_mode=classic for the way back, istiod classic: green" "$(run SAME_VERSION=1 NATIVE_ENV=false SIDECAR_MODE=classic) $(restarted)" "rc=0 0"
check "  sidecar_mode neither native nor classic: refused" "$(run SAME_VERSION=1 NATIVE_ENV=false SIDECAR_MODE=Native | cut -c1-4) $(restarted)" "rc=2 0"
# every running pod of a meshed namespace has a sidecar or opts out of one (the istio-1.32 review, 2026-11-29): the wait
# for the target judges only the pods that have one, so an injection change leaving a pod with none fails here
check "a running pod in a meshed namespace with no sidecar and no opt-out: never green, named - never SIDECARS AT" \
  "$(run BARE=none | cut -c1-4) $(grep -c 'a/bare-x' "$W/out") $(grep -c 'SIDECARS AT' "$W/out")" "rc=2 1 0"
check "  one opting out by an annotation, by a label (sidecar.istio.io/inject false): green" \
  "$(run BARE=ann) $(run BARE=lab)" "rc=0 rc=0"
check "  one in a namespace not meshed, one being deleted, one not running: green" \
  "$(run BARE=unmeshed) $(run BARE=going) $(run BARE=pending)" "rc=0 rc=0 rc=0"
echo "restart-mesh-order: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
