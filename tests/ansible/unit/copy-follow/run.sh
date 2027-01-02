#!/bin/bash
# scripts/copy-follow.sh (the Vagrant copy follows production instead of being built anew) in a scratch ops tree - a git
# repo of its own with the base's files, a Taskfile, scratch infra and platform repos, the real copy-snapshot.sh and
# copy-refs.sh beside it - against a stub virsh:
#   proven / unproven   the unit and the commits the copy ran, kept; dropped
#   check   followed (exit 0, said) only when ALL hold - a unit proven on the copy as it stands, the copy not halted
#           after a run, every machine running, each commit the proof ran in production's main (a unit not landed:
#           refused, named), and what builds the base moved by Renovate's commits alone: refused, each named - a base
#           file changed by another author's commit, one changed outside a commit, a new untracked one, the Taskfile's
#           base steps, no record of what built the base
# and the wiring, read from the real files: test:copy:ready asks the follow before any revert or build and builds when
# it fails; test:copy:follow mirrors main, judges the copy's inventory against production's and drops the record;
# copy-unit.sh drops the record before its first step and writes it after its last (its own harness runs that).
# NOT COVERED: the follow itself on a real copy (test:copy:change with main, Argo settling, the inventories) - the
# first real run after a unit landed.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
OPS=$PWD
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fails=0
check() { if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1: got '$2', want '$3'"; fails=$((fails + 1)); fi; }
g() { git -c user.name="${AUTHOR:-A Person}" -c user.email=t@example.com -c commit.gpgsign=false "$@"; }
W=$T/ops; mkdir -p "$W/scripts" "$W/tests/ansible/copy" "$W/deploy/ansible/playbooks" "$T/bin" "$T/dom" "$T/pool"
cp "$OPS/scripts/copy-follow.sh" "$OPS/scripts/copy-snapshot.sh" "$OPS/scripts/copy-refs.sh" "$W/scripts/"
printf '#!/bin/sh\nexit 0\n' > "$W/scripts/copy-lock.sh"; chmod +x "$W/scripts/copy-lock.sh"
printf '#!/bin/sh\necho pin\n' > "$W/scripts/pi-apt-pin.sh"
for f in tests/ansible/copy/pi-apt-versions.yml tests/ansible/vagrant-only.yml tests/ansible/vagrant-only-play.yml \
    tests/ansible/isolate-pis.yml scripts/copy-host-guard.sh; do echo "# $f" > "$W/$f"; done
printf 'Vagrant.configure("2") do |config|\n  config.vm.define "pi1" do |pi1|\n  end\n  config.vm.define "kubeadm" do |k|\n  end\nend\n' > "$W/Vagrantfile"
printf 'tasks:\n  _copy:base:\n    cmds: [echo base]\n  test:copy:build:\n    cmds: [echo build]\n  other:\n    cmds: [echo other]\n' > "$W/Taskfile.yml"
echo 'patroni_version: "4.1.6"' > "$W/deploy/ansible/playbooks/pins.yml"
echo '- hosts: all' > "$W/deploy/ansible/playbooks/setup.yml"
printf 'os debian 13\nimage x 1\n' > "$W/tests/ansible/copy/prod-inventory.txt"
echo 'pi: {}' > "$W/tests/ansible/copy/pi-versions.yml"
printf '.copy/\n.vagrant/\n' > "$W/.gitignore"
# the tree the base is built from, committed two hours ago: before the base was saved (an hour ago, below)
OLD="$(($(date +%s) - 7200)) +0000"
(cd "$W" && git init -q -b main && g add -A && GIT_AUTHOR_DATE="$OLD" GIT_COMMITTER_DATE="$OLD" g commit -qm base)
for r in infra platform; do
  mkdir "$T/$r"; (cd "$T/$r" && git init -q -b main && echo one > f && g add f && g commit -qm one)
done
for m in pi1 kubeadm; do mkdir -p "$W/.vagrant/machines/$m/libvirt"; echo "uuid-$m" > "$W/.vagrant/machines/$m/libvirt/id"; echo running > "$T/dom/uuid-$m"; done
# the stub virsh: a domain's state from its file
printf '#!/bin/sh\nwhile [ $# -gt 0 ]; do case "$1" in domstate) cat "%s/dom/$2"; exit 0 ;; esac; shift; done\nexit 0\n' "$T" > "$T/bin/virsh"
chmod +x "$T/bin/virsh"
run() { (cd "$W" && VIRSH="$T/bin/virsh" COPY_INFRA_DIR="$T/infra" COPY_PLATFORM_DIR="$T/platform" COPY_POOL_PATH="$T/pool" \
  COPY_DISK_NEED_GB=0 "$@" 2>&1); }
follow() { run scripts/copy-follow.sh "$@"; }
# the proven base's record, as a build leaves it: what built it hashed at its begin, saved a while ago
run scripts/copy-snapshot.sh begin > /dev/null
mv "$W/.copy/snapshot/pending.tree" "$W/.copy/snapshot/tree.list"
printf 'created %s\n' "$(($(date +%s) - 3600))" > "$W/.copy/snapshot/meta"
rm -f "$W/.copy/snapshot/pending"

out=$(follow check); rc=$?
check "no unit proven on the copy as it stands: not followed, said" "$rc $(grep -c 'no unit proven on the copy as it stands' <<< "$out")" "3 1"
# a unit's proof: the copy ran its branches' commits
for r in infra platform; do (cd "$T/$r" && git checkout -q -b renovate/u1 && echo two > f && g commit -qam two && git checkout -q main); done
run scripts/copy-refs.sh set renovate/u1 renovate/u1
out=$(follow proven u1); rc=$?
check "proven: the unit and the commits the copy ran, kept" \
  "$rc $(cat "$W/.copy/copy-proof")" "0 u1 $(git -C "$T/infra" rev-parse renovate/u1) $(git -C "$T/platform" rev-parse renovate/u1)"
out=$(follow check); rc=$?
check "the unit proven but not landed (its commits not in production's main): not followed, each repository named" \
  "$rc $(grep -c "is not in production's main - u1 has not landed" <<< "$out")" "3 2"
for r in infra platform; do (cd "$T/$r" && g merge -q --no-ff -m "Merge pull request 'u1'" renovate/u1); done
out=$(follow check); rc=$?
check "the unit landed, the copy running, what builds the base untouched: followed, said" \
  "$rc $(grep -c 'the copy follows production: u1 proven on it' <<< "$out")" "0 1"
echo "shut off" > "$T/dom/uuid-kubeadm"
out=$(follow check); rc=$?
check "a machine not running: not followed, named" "$rc $(grep -c "kubeadm is 'shut off', not running" <<< "$out")" "3 1"
echo running > "$T/dom/uuid-kubeadm"
date > "$W/.copy/copy-used"
out=$(follow check); rc=$?
check "the copy halted after a run: not followed" "$rc $(grep -c 'the copy was halted after a run' <<< "$out")" "3 1"
rm -f "$W/.copy/copy-used"
# what builds the base moved since the base was saved
(cd "$W" && sed -i 's/4.1.6/5.0.0/' deploy/ansible/playbooks/pins.yml && AUTHOR="Renovate Bot" g commit -qam "Update patroni")
out=$(follow check); rc=$?
check "a base file moved by Renovate's commit (a unit's pin, which the proof applied): followed" "$rc" "0"
(cd "$W" && echo '# a new task' >> deploy/ansible/playbooks/setup.yml && g commit -qam "a change of ours")
out=$(follow check); rc=$?
check "a base file changed by another author's commit: not followed, the file and the author named" \
  "$rc $(grep -c 'deploy/ansible/playbooks/setup.yml changed since the base was built by A Person' <<< "$out")" "3 1"
(cd "$W" && g revert --no-edit HEAD > /dev/null)
out=$(follow check); rc=$?
check "  that change taken back (the file as the base was built from): followed again" "$rc" "0"
(cd "$W" && echo '# edited' >> deploy/ansible/playbooks/pins.yml)
out=$(follow check); rc=$?
check "a base file changed outside a commit: not followed, named" \
  "$rc $(grep -c 'deploy/ansible/playbooks/pins.yml differs from its last commit' <<< "$out")" "3 1"
(cd "$W" && git checkout -q -- deploy/ansible/playbooks/pins.yml && echo '- hosts: pis' > deploy/ansible/playbooks/new.yml)
out=$(follow check); rc=$?
check "a new untracked base file: not followed, named" \
  "$rc $(grep -c 'deploy/ansible/playbooks/new.yml differs from its last commit' <<< "$out")" "3 1"
rm -f "$W/deploy/ansible/playbooks/new.yml"
(cd "$W" && sed -i 's/echo base/echo base2/' Taskfile.yml && AUTHOR="Renovate Bot" g commit -qam "base steps")
out=$(follow check); rc=$?
check "the Taskfile's base steps changed (whoever committed it): not followed" \
  "$rc $(grep -c "the Taskfile's base steps changed since the base was built" <<< "$out")" "3 1"
(cd "$W" && sed -i 's/echo base2/echo base/' Taskfile.yml && sed -i 's/echo other/echo other2/' Taskfile.yml && g commit -qam "back, and another task")
out=$(follow check); rc=$?
check "  a Taskfile task that builds no base changed: followed" "$rc" "0"
mv "$W/.copy/snapshot/tree.list" "$T/tree.list"
out=$(follow check); rc=$?
check "no record of what built the base: not followed" "$rc $(grep -c "no proven base's record of what built it" <<< "$out")" "3 1"
mv "$T/tree.list" "$W/.copy/snapshot/tree.list"
follow unproven > /dev/null
out=$(follow check); rc=$?
check "unproven: the record dropped - not followed" "$rc $([ -e "$W/.copy/copy-proof" ] && echo kept || echo dropped)" "3 dropped"
out=$(follow nonsense); rc=$?
check "another word: usage" "$rc" "2"

# the wiring, from the real files
PY=python3; "$PY" -c 'import yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
wiring=$("$PY" - << 'PYWIRE'
import yaml
t = yaml.safe_load(open("Taskfile.yml"))["tasks"]
ready = next(c["cmd"] for c in t["test:copy:ready"]["cmds"] if isinstance(c, dict) and "scripts/copy-follow.sh check" in str(c.get("cmd")))
order = [ready.index(s) for s in ("scripts/copy-follow.sh check", "task test:copy:follow", "scripts/copy-follow.sh unproven",
                                  "scripts/copy-snapshot.sh revert", "task test:copy:build")]
print("ready-order", order == sorted(order))
follow = t["test:copy:follow"]["cmds"]
first = follow[1]
print("follow-first", follow[0]["cmd"], first.get("task"), first["vars"]["INFRA_REF"], first["vars"]["PLATFORM_REF"], first["vars"]["CHECK"], first["vars"]["APPS_CHANGED"])
cmds = [c["cmd"] for c in follow[2:]]
judge = [i for i, c in enumerate(cmds) if c.startswith('scripts/inventory-diff.sh "$(scripts/copy-set-inventory.sh)" .copy/vagrant-inventory.txt')]
print("follow-judge", len(judge), all("vagrant-inventory-build" not in c and "copy-built" not in c for c in cmds[:judge[0]]) if judge else None)
print("follow-last", cmds[-1])
PYWIRE
)
check "test:copy:ready: the follow asked first, run when allowed; one refused or failed drops the record, then the revert, then a build" \
  "$(grep '^ready-order' <<< "$wiring")" "ready-order True"
check "test:copy:follow: production's main onto the copy (test:copy:change with main, no check there, the apps recorded anew)" \
  "$(grep '^follow-first' <<< "$wiring")" "follow-first scripts/copy-lock.sh test:copy:change main main no true"
check "  judged once by the copy's inventory against production's, before any of a build's records is written from it; the record dropped last" \
  "$(grep -E '^follow-(judge|last)' <<< "$wiring" | tr '\n' '|')" "follow-judge 1 True|follow-last scripts/copy-follow.sh unproven|"
u=scripts/copy-unit.sh
line() { grep -n -F -x -- "$1" "$u" | cut -d: -f1 | tr '\n' ' '; }
dropped=$(line '"$follow" unproven'); stepped=$(line '  eval "task $s"'); written=$(line '"$follow" proven "$unit"')
check "copy-unit.sh: the record dropped before its steps run, written after them (each once; its harness runs both)" \
  "$(echo "$dropped$stepped$written" | awk 'NF == 3 && $1 < $2 && $2 < $3 { print "in order"; next } { print "not: " $0 }')" "in order"
[ "$fails" = 0 ] && echo "copy-follow: ALL-PASS" || { echo "copy-follow: $fails FAILED"; exit 1; }
