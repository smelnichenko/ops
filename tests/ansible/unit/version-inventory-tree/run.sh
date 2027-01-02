#!/bin/bash
# scripts/version-inventory.sh's INVENTORY_EXCLUDE_APPS: the named Argo objects left out with their tree - what they
# track (argocd.argoproj.io/tracking-id), the Applications the sets among them generate - their charts, the images only
# they list, the namespaces only they deploy into; what a kept Application lists too stays. kubectl, helm, dpkg-query
# and systemctl stubbed.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/stubs" "$W/bin"
app() {  # app <name> <parent> <namespace> <chart or -> <images, comma-separated> [<owning set>]
  local imgs owner=""
  imgs=$(tr ',' '\n' <<< "$5" | sed '/^$/d; s/.*/"&"/' | paste -sd,)
  [ -z "${6:-}" ] || owner=", \"ownerReferences\": [{\"kind\": \"ApplicationSet\", \"name\": \"$6\"}]"
  local src='{"path": "x"}'
  [ "$4" = - ] || src="{\"chart\": \"$4\", \"targetRevision\": \"1.0\"}"
  printf '{"kind": "Application", "metadata": {"name": "%s", "annotations": {"argocd.argoproj.io/tracking-id": "%s:argoproj.io/Application:argocd/%s"}%s},
    "spec": {"source": %s, "destination": {"namespace": "%s"}}, "status": {"summary": {"images": [%s]}}}' \
    "$1" "$2" "$1" "$owner" "$src" "$3" "$imgs"
}
{
  echo '{"items": ['
  app root root argocd - ""; echo ,
  app cert-manager root cert-manager cert-manager "quay.io/jetstack/cert-manager-controller:v1"; echo ,
  app production-apps root schnappy-production - "git.pmon.dev/schnappy/monitor:aaa,valkey/valkey:8-alpine"; echo ,
  app development root argocd - ""; echo ,
  app paca development paca paca "ghcr.io/paca-ai/paca-api:0.24.0,valkey/valkey:8-alpine"; echo ,
  app agentmemory development schnappy-production - "git.pmon.dev/schnappy/agentmemory:1c7e43c@sha256:85a141b1aaaa"; echo ,
  echo '{"kind": "ApplicationSet", "metadata": {"name": "pr-envs", "annotations": {"argocd.argoproj.io/tracking-id": "development:argoproj.io/ApplicationSet:argocd/pr-envs"}}, "spec": {}},'
  app pr-12-site root schnappy-pr-12 - "git.pmon.dev/schnappy/site:pr12" pr-envs; echo ,
  app test-apps root schnappy-test - "git.pmon.dev/schnappy/monitor:bbb"
  echo ']}'
} > "$W/argo.json"
pod() {  # pod <namespace> <name> <image>
  printf '{"kind": "Pod", "metadata": {"namespace": "%s", "name": "%s"}, "spec": {"containers": [{"image": "%s"}]}, "status": {"phase": "Running"}}' "$1" "$2" "$3"
}
{
  echo '{"items": ['
  pod cert-manager cm quay.io/jetstack/cert-manager-controller:v1; echo ,
  pod schnappy-production monitor git.pmon.dev/schnappy/monitor:aaa; echo ,
  pod schnappy-production valkey valkey/valkey:8-alpine; echo ,
  pod schnappy-production agentmemory git.pmon.dev/schnappy/agentmemory:1c7e43c@sha256:85a141b1aaaa; echo ,
  pod paca paca-api ghcr.io/paca-ai/paca-api:0.24.0; echo ,
  pod paca paca-valkey valkey/valkey:8-alpine; echo ,
  pod paca paca-postgres-1 ghcr.io/cloudnative-pg/postgresql:17.6; echo ,
  pod schnappy-pr-12 site git.pmon.dev/schnappy/site:pr12; echo ,
  pod schnappy-test monitor git.pmon.dev/schnappy/monitor:bbb
  echo ']}'
} > "$W/pods.json"
cat > "$W/stubs/kubectl" <<STUB_KUBECTL
#!/bin/sh
case "\$*" in
  "get crd applications.argoproj.io") exit 0 ;;
  "get applications.argoproj.io,applicationsets.argoproj.io -A -o json") cat "$W/argo.json" ;;
  "get pods,cronjobs,jobs -A -o json") cat "$W/pods.json" ;;
  *"-o json"*) echo '{"items": [], "serverVersion": {"gitVersion": "v0"}}' ;;
  *) exit 1 ;;
esac
STUB_KUBECTL
printf '#!/bin/sh\ncase "$*" in "list -A -o json") echo "[]";; *) exit 1;; esac\n' > "$W/stubs/helm"
printf '#!/bin/sh\nexit 0\n' > "$W/stubs/dpkg-query"
printf '#!/bin/sh\necho /lib/systemd/system/containerd.service\n' > "$W/stubs/systemctl"
chmod +x "$W/stubs/"*
fails=0
check() {  # name, got, want
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1: got '$2', want '$3'"; fails=$((fails + 1)); fi
}
inv() { PATH="$W/stubs:$PATH" INVENTORY_BIN_DIR="$W/bin" KUBECONFIG=/dev/null "$@" bash scripts/version-inventory.sh 2>&1; }
lines() { grep -E '^(argo-chart|image|image-digest) ' <<< "$1" | LC_ALL=C sort | paste -sd,; }
sorted() { tr ',' '\n' <<< "$1" | LC_ALL=C sort | paste -sd,; }
all=$(inv env)
check "nothing named: every chart and image listed" "$(lines "$all")" \
  "$(sorted "argo-chart cert-manager cert-manager@1.0,argo-chart paca paca@1.0,image quay.io/jetstack/cert-manager-controller v1,image git.pmon.dev/schnappy/monitor aaa,image valkey/valkey 8-alpine,image git.pmon.dev/schnappy/agentmemory 1c7e43c,image-digest git.pmon.dev/schnappy/agentmemory 1c7e43c 85a141b,image ghcr.io/paca-ai/paca-api 0.24.0,image ghcr.io/cloudnative-pg/postgresql 17.6,image git.pmon.dev/schnappy/site pr12,image git.pmon.dev/schnappy/monitor bbb")"
part=$(inv env INVENTORY_EXCLUDE_APPS="development test-apps")
check "development's tree and the test environment left out: their charts, the images only they list (the digest too), the pods of the namespaces only they deploy into - a generated preview, one a set in the tree owns, with them; an image a kept app lists too (valkey) kept, a shared namespace's other pods kept" \
  "$(lines "$part")" \
  "$(sorted "argo-chart cert-manager cert-manager@1.0,image quay.io/jetstack/cert-manager-controller v1,image git.pmon.dev/schnappy/monitor aaa,image valkey/valkey 8-alpine")"
part=$(inv env INVENTORY_EXCLUDE_APPS="pr-envs")
check "a set named alone: the Applications it generates and their namespace left out, nothing else" \
  "$(lines "$part" | tr ',' '\n' | grep -c 'site')|$(lines "$part" | tr ',' '\n' | grep -c 'paca-api')" "0|1"
echo "version-inventory-tree: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
