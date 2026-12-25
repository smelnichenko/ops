#!/bin/bash
# upgrade-kubeadm.yml's etcd step - etcd to the floor its next minor wants, before a Kubernetes minor whose kubeadm
# brings that minor - run by ansible-playbook on localhost: the playbook's own tasks (the read of etcd's version, its
# verdict, the fact, the include of tasks/etcd-floor-move.yml) with the playbook's own minor_etcd and etcd_curl, on a
# stub node. Its etcd answers curl as etcd does and follows its manifest's image as a kubelet makes it: still the old
# one, healthy, right after a change, then down for an ask (the API server's next with it), then the new one. ctr,
# kubectl and systemctl answer as the node's, and every call is written down in order. Skipped for a patch of a minor with no floor, for a run with only its proofs left and
# for an etcd at the floor already; taken below it - the image pulled before the manifest changes, the manifest as it
# was kept beside the manifests' directory, etcd and the API server waited for; a second run changes nothing; a pull
# that fails, an etcd that does not answer and an answer that is no version each stop the play with the node as it was.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
ROOT=$PWD
AP=$(command -v ansible-playbook || echo deploy/ansible/venv/bin/ansible-playbook)
PY=$(dirname "$(readlink -f "$AP")")/python3
[ -x "$PY" ] || PY=python3
unset ANSIBLE_CONFIG
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/bin" "$W/state"
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; printf '  got  %s\n  want %s\n' "$2" "$3"; fails=$((fails + 1)); fi
}

# ── the play: the step's tasks as the playbook holds them, in its order ──
order=$(W=$W ROOT=$ROOT "$PY" - <<'PY'
import os, yaml
W, ROOT = os.environ["W"], os.environ["ROOT"]
play = yaml.safe_load(open("deploy/ansible/playbooks/upgrade-kubeadm.yml"))[0]
flat = lambda ts: [x for t in ts for x in [t] + flat(t.get("block", []) + t.get("rescue", []) + t.get("always", []))]
tasks = flat(play["tasks"])
MOVE = "tasks/etcd-floor-move.yml"
at = lambda pick: next(i for i, t in enumerate(tasks) if pick(t))
step = {
    "read": at(lambda t: t.get("register") == "_etcd"),
    "verdict": at(lambda t: "_etcd.stdout" in str(t.get("ansible.builtin.assert", {}).get("that", ""))),
    "fact": at(lambda t: "_etcd_floor_image" in t.get("ansible.builtin.set_fact", {})),
    "move": at(lambda t: t.get("ansible.builtin.include_tasks") == MOVE),
}
# where the step stands among the tasks that change the node: read and judged before the first of them (the target
# minor's apt key), moved after the plan and before the apply
around = {
    "repository": at(lambda t: "apt_key_url" in t.get("vars", {})),
    "plan": at(lambda t: str(t.get("ansible.builtin.command", "")).startswith("kubeadm upgrade plan")),
    "apply": at(lambda t: str(t.get("ansible.builtin.command", "")).startswith("kubeadm upgrade apply")),
}
print(" ".join(k for k, _ in sorted({**step, **around}.items(), key=lambda kv: kv[1])))
mine = [dict(tasks[i]) for i in sorted(step.values())]
for t in mine:
    if t.get("ansible.builtin.include_tasks") == MOVE:
        t["ansible.builtin.include_tasks"] = f"{ROOT}/deploy/ansible/playbooks/{MOVE}"
mine.append({"name": "The step is over", "ansible.builtin.debug": {"msg": "STEP OVER, moved to [{{ _etcd_floor_image }}]"}})
v = play["vars"]
yaml.safe_dump([{"hosts": "localhost", "gather_facts": False, "tasks": mine, "vars": {
    # the playbook's own table and its own curl; the node's paths and tools are the stub's
    "minor_etcd": v["minor_etcd"], "etcd_curl": v["etcd_curl"],
    "etcd_manifest": f"{W}/kubernetes/manifests/etcd.yaml", "kubectl": "kubectl",
    "target_minor": "{{ minor }}", "_proofs_only": "{{ proofs_only | default(false) }}"}}],
    open(f"{W}/play.yml", "w"), sort_keys=False)
PY
)
check "in the playbook: etcd read and judged before the first change (the target's repository), moved between the plan and the apply" \
  "$order" "read verdict fact repository plan move apply"

# ── the stub node ──
export W
# the tag of the image in etcd's manifest - a command of its own: the stubs run under Ansible's shells, which hand on
# no function
cat > "$W/bin/tag" <<'STUB'
#!/bin/bash
sed -nE 's/^ *image: .*:([^:]+)$/\1/p' "$W/kubernetes/manifests/etcd.yaml"
STUB
tag() { "$W/bin/tag"; }
cat > "$W/bin/curl" <<'STUB'
#!/bin/bash
# etcd on its client port: only as the playbook's etcd_curl asks - bounded, with kubeadm's health-check certificate
url=${!#}; path=${url#https://127.0.0.1:2379}
for need in "--max-time " "--cacert /etc/kubernetes/pki/etcd/ca.crt " "--cert /etc/kubernetes/pki/etcd/healthcheck-client.crt " \
    "--key /etc/kubernetes/pki/etcd/healthcheck-client.key " "https://127.0.0.1:2379/"; do
  [[ " $*" == *" $need"* ]] || { echo "etcd asked otherwise: $*" >> "$W/events"; exit 2; }
done
if [ -e "$W/state/etcd-down" ]; then echo "etcd $path: no answer" >> "$W/events"; exit 7; fi
runs=$(cat "$W/state/running"); wanted=$(tag); wanted=${wanted%-*}
if [ "$wanted" != "$runs" ]; then
  # its manifest changed. The kubelet has not seen it at the first asks (/version, /health): the old etcd still
  # answers, healthy. Then it restarts the pod: that ask finds etcd down, and the API server lost it
  if [ ! -e "$W/state/seen" ]; then
    [ "$path" = /version ] || touch "$W/state/seen"
  else
    rm "$W/state/seen"; echo "$wanted" > "$W/state/running"; touch "$W/state/apiserver-down"
    echo "etcd $path: restarting on $wanted" >> "$W/events"; exit 7
  fi
fi
case $path in
  /version) echo "etcd /version: ${ETCD_ANSWER:-$runs}" >> "$W/events"
            if [ -n "${ETCD_ANSWER+x}" ]; then printf '%s\n' "$ETCD_ANSWER"
            else printf '{"etcdserver":"%s","etcdcluster":"%s.0","storage":"%s.0"}\n' "$runs" "${runs%.*}" "${runs%.*}"; fi ;;
  /health) echo "etcd /health: true" >> "$W/events"; echo '{"health":"true","reason":""}' ;;
  *) exit 22 ;;
esac
STUB
cat > "$W/bin/ctr" <<'STUB'
#!/bin/bash
echo "ctr $* (the manifest's image: $(tag))" >> "$W/events"
[ -z "${PULL_FAILS:-}" ] || { echo "ctr: failed to resolve reference" >&2; exit 1; }
STUB
cat > "$W/bin/kubectl" <<'STUB'
#!/bin/bash
case "$*" in
  "get --raw /readyz")
    if [ -e "$W/state/apiserver-down" ]; then
      rm "$W/state/apiserver-down"; echo "kubectl /readyz: refused" >> "$W/events"; echo "connection refused" >&2; exit 1
    fi
    echo "kubectl /readyz: ok" >> "$W/events"; echo ok ;;
  "-n kube-system get pod -l component="*) date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ ;;
  "auth can-i * *") echo yes ;;
  *) echo "kubectl asked otherwise: $*" >> "$W/events"; exit 2 ;;
esac
STUB
cat > "$W/bin/systemctl" <<'STUB'
#!/bin/bash
[ "$*" = "show kubelet -p ActiveEnterTimestamp --value" ] && date -u -d '1 day ago' '+%a %Y-%m-%d %H:%M:%S UTC'
STUB
chmod +x "$W"/bin/*

node() {  # node <etcd's image tag>: a node whose etcd runs it - its manifest as kubeadm writes one, nothing else there
  rm -rf "$W/kubernetes" "$W/state"/* "$W/events"
  mkdir -p "$W/kubernetes/manifests"; : > "$W/events"
  cat > "$W/kubernetes/manifests/etcd.yaml" <<MANIFEST
apiVersion: v1
kind: Pod
metadata:
  annotations:
    kubeadm.kubernetes.io/etcd.advertise-client-urls: https://192.168.11.2:2379
  labels:
    component: etcd
    tier: control-plane
  name: etcd
  namespace: kube-system
spec:
  containers:
  - command:
    - etcd
    - --data-dir=/var/lib/etcd
    - --listen-client-urls=https://127.0.0.1:2379,https://192.168.11.2:2379
    image: registry.k8s.io/etcd:$1
    imagePullPolicy: IfNotPresent
    name: etcd
  hostNetwork: true
  priorityClassName: system-node-critical
MANIFEST
  cp "$W/kubernetes/manifests/etcd.yaml" "$W/before.yaml"
  echo "${1%-*}" > "$W/state/running"
}
run() {  # run <the target's minor> [ansible-playbook arguments]: out, rc
  local minor=$1; shift
  out=$(PATH="$W/bin:$PATH" ANSIBLE_NOCOLOR=1 "$AP" -c local -i localhost, "$W/play.yml" -e "minor=$minor" "$@" 2>&1); rc=$?
}
# what a run left: its end (the step's last line, or failed), every call in order, the manifest's image, whether the
# rest of the manifest is as it was, and the files of /etc/kubernetes
left() {
  local over
  over=$(grep -oE 'STEP OVER, moved to \[[^]]*\]' <<< "$out" || echo "FAILED")
  [ "$rc" = 0 ] || over="FAILED"
  printf '%s | %s| image %s, the rest %s | %s' "$over" "$(tr '\n' ';' < "$W/events")" "$(tag)" \
    "$(diff <(grep -v ' image: ' "$W/before.yaml") <(grep -v ' image: ' "$W/kubernetes/manifests/etcd.yaml") > /dev/null && echo as it was || echo CHANGED)" \
    "$(cd "$W/kubernetes" && find . -type f | sort | tr '\n' ' ')"
}
ASKED="etcd /version: "
UNTOUCHED="./manifests/etcd.yaml "

# ── skipped ──
node 3.6.8-0; run 1.36
check "a patch inside 1.36 (no floor for that minor): etcd not asked, nothing moved" "$(left)" \
  "STEP OVER, moved to [] | | image 3.6.8-0, the rest as it was | $UNTOUCHED"
node 3.7.0-0; run 1.37 -e proofs_only=true
check "only the proofs left (the cluster at the target): etcd not asked" "$(left)" \
  "STEP OVER, moved to [] | | image 3.7.0-0, the rest as it was | $UNTOUCHED"
for at in 3.6.11 3.6.18 3.7.0; do
  node $at-0; run 1.37
  check "1.37 with etcd $at ($([ $at = 3.7.0 ] && echo "a patch inside 1.37" || echo "at the floor or above")): asked, nothing moved" \
    "$(left)" "STEP OVER, moved to [] | ${ASKED}$at;| image $at-0, the rest as it was | $UNTOUCHED"
done
# a floor only before an etcd minor: a kubeadm that brings a patch of the minor etcd runs has none to reach, whatever
# the table's floor says (the harness's own row - the playbook's 1.37 always brings 3.7)
node 3.6.8-0; run 1.37 -e '{"minor_etcd": {"1.37": {"brings": "3.6.20", "floor": "3.6.11", "image": "registry.k8s.io/etcd:3.6.18-0"}}}'
check "the target's kubeadm brings no etcd minor above the running one: nothing moved, below the floor or not" "$(left)" \
  "STEP OVER, moved to [] | ${ASKED}3.6.8;| image 3.6.8-0, the rest as it was | $UNTOUCHED"

# ── taken ──
node 3.6.8-0; run 1.37
check "1.36 -> 1.37 with etcd 3.6.8: the image pulled while the manifest still holds the old one, the manifest kept beside the manifests' directory, its image moved and nothing else, etcd waited for - past the old one's healthy answer and its restart - until it answers healthy on 3.6.18, then the API server until it is ready" \
  "$(left)" "STEP OVER, moved to [registry.k8s.io/etcd:3.6.18-0] | ${ASKED}3.6.8;ctr -n k8s.io images pull registry.k8s.io/etcd:3.6.18-0 (the manifest's image: 3.6.8-0);etcd /version: 3.6.8;etcd /health: true;etcd /version: restarting on 3.6.18;etcd /version: 3.6.18;etcd /health: true;kubectl /readyz: refused;kubectl /readyz: ok;| image 3.6.18-0, the rest as it was | ./etcd-3.6.8.yaml ./manifests/etcd.yaml "
check "  the kept copy is the manifest as it was - the way back is one cp" \
  "$(cmp "$W/before.yaml" "$W/kubernetes/etcd-3.6.8.yaml" 2>&1 && echo same)" "same"
# the same node again: etcd at the floor's image now
: > "$W/events"; cp "$W/kubernetes/manifests/etcd.yaml" "$W/before.yaml"; run 1.37
check "  a second run: etcd asked, nothing pulled, nothing changed" \
  "$(left) | $(grep -oE 'changed=[0-9]+' <<< "$out")" \
  "STEP OVER, moved to [] | ${ASKED}3.6.18;| image 3.6.18-0, the rest as it was | ./etcd-3.6.8.yaml ./manifests/etcd.yaml  | changed=0"

# ── stopped, the node as it was ──
node 3.6.8-0; PULL_FAILS=1 run 1.37
check "the pull fails: the play stops - the manifest untouched, etcd never restarted" "$(left)" \
  "FAILED | ${ASKED}3.6.8;ctr -n k8s.io images pull registry.k8s.io/etcd:3.6.18-0 (the manifest's image: 3.6.8-0);| image 3.6.8-0, the rest as it was | $UNTOUCHED"
node 3.6.8-0; touch "$W/state/etcd-down"; run 1.37
check "etcd does not answer: the play stops before anything is pulled or changed" "$(left)" \
  "FAILED | etcd /version: no answer;| image 3.6.8-0, the rest as it was | $UNTOUCHED"
for answer in '{"etcdserver":"3.6"}' '{"etcdserver":"3.6.8-rc.1"}' '{"etcdserver":""}'; do
  node 3.6.8-0; ETCD_ANSWER=$answer run 1.37
  check "etcd's answer $answer is no version: refused, saying so, before anything is pulled or changed" \
    "$(left) | $(grep -oE "REFUSED: etcd's version not read" <<< "$out" | head -1)" \
    "FAILED | ${ASKED}$answer;| image 3.6.8-0, the rest as it was | $UNTOUCHED | REFUSED: etcd's version not read"
done
echo "etcd-floor: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
