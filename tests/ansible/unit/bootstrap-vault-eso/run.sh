#!/bin/bash
# bootstrap.sh vault-eso against stubs - kubectl (the cluster: its CA), ssh (the Pi: `sudo cat` of Vault's CA, and the
# remote script run here with its root files moved) and vault (its arguments, its environment and the files it reads
# recorded): the cluster trusts the CA read from the Pi now; no reviewer token - Vault reviews External Secrets'
# short-lived token with that token itself (its account bound to system:auth-delegator), so no non-expiring token of
# that account is made, read or kept in Vault's config; Vault verified against its CA, not skipped; a failure on the
# Pi fails the step. Only on the cluster that Vault serves: a kube
# context on another refuses before any write. Then External Secrets' login on that config proven - one ExternalSecret,
# Ready before the switch (picked before any write), refreshed after it, Ready. Not proven: the step fails, Vault's
# config left as written, the one read before the write said with how to put it back by hand. None Ready before (a
# rebuilt cluster, DR step 5: Vault's config names the old cluster's CA, every ExternalSecret fails): nothing logs in
# to lose - switched all the same, proven by any ExternalSecret. Every read checked: a failed one is never "nothing
# there".
# tests/ansible/copy/isolate-cluster.yml writes the same configuration to the Vagrant Vault.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/bin" "$W/infra/clusters/production" "$W/pi/etc/vault-unseal" "$W/pi/etc/vault.d/tls"
echo "THE-ROOT-TOKEN" > "$W/pi/etc/vault-unseal/root-token"
echo "THE PI'S VAULT CA" > "$W/pi/etc/vault.d/tls/ca-cert.pem"
cat > "$W/bin/kubectl" <<STUB
#!/bin/bash
echo "kubectl \$*" >> "$W/kubectl-calls"
case "\$*" in
  "apply -f -") n=\$(( \$(cat "$W/applies" 2> /dev/null || echo 0) + 1 )); echo \$n > "$W/applies"
    if [ -n "\${APPLY_FAILS:-}" ] || [ "\${APPLY_FAILS_AT:-0}" = "\$n" ]; then
      echo "error: the server is currently unable to handle the request" >&2; exit 1
    fi
    doc=\$(cat)
    # a new cluster's: Argo CD's namespace comes after this step (setup-argocd.yml)
    if [ -n "\${NO_ARGOCD_NS:-}" ] && [ ! -e "$W/argocd-ns" ] && grep -q '^  namespace: argocd$' <<< "\$doc"; then
      echo 'Error from server (NotFound): namespaces "argocd" not found' >&2; exit 1
    fi
    { echo "\$doc"; echo ---; } >> "$W/applied" ;;
  "get namespace argocd") [ -z "\${NO_ARGOCD_NS:-}" ] || [ -e "$W/argocd-ns" ] \
      || { echo 'Error from server (NotFound): namespaces "argocd" not found' >&2; exit 1; } ;;
  "create namespace argocd") [ -z "\${NS_CREATE_FAILS:-}" ] || { echo "error: etcdserver: request timed out" >&2; exit 1; }
    touch "$W/argocd-ns" ;;
  *" namespace "*) echo "unexpected namespace call: \$*" >&2; exit 1 ;;
  "get externalsecret -A -o jsonpath="*) [ -z "\${ES_LIST_FAILS:-}" ] || { echo "error: etcdserver: request timed out" >&2; exit 1; }
    [ -n "\${ES_NONE:-}" ] || printf 'cert-manager/porkbun-secret-es %s\nargocd/x %s\n' "\${ES_FIRST:-True}" "\${ES_SECOND:-True}" ;;
  # the proof's read: answered for the exact path the proof needs alone (any other read is a defect - one that read the
  # refresh time, or a space for the separator, passed on an answer meant for another)
  "-n "*" get externalsecret "*' -o jsonpath={.status.syncedResourceVersion}|{.status.conditions[?(@.type=="Ready")].status}')
    n=\$(( \$(cat "$W/es-reads" 2> /dev/null || echo 0) + 1 )); echo \$n > "$W/es-reads"
    [ "\${ES_READ_FAILS_AT:-0}" != "\$n" ] || { echo "error: the server is currently unable to handle the request" >&2; exit 1; }
    # "<syncedResourceVersion>|<Ready>": the version changes once a reconcile saw the force-sync annotation (Inflight:
    # one already running refreshes with the version from before the annotation). NEVER_SYNCED: a rebuilt cluster's -
    # ESO sets the version on a successful sync alone, none before the switch: "|False"
    if [ ! -e "$W/annotated" ] && [ -n "\${NEVER_SYNCED:-}" ]; then echo "|False"
    elif [ ! -e "$W/annotated" ] || [ "\${ES_READY:-True}" = Stale ]; then echo "1-aaa|True"
    elif [ "\${ES_READY:-True}" = True ]; then echo "1-bbb|True"
    elif [ "\${ES_READY:-True}" = Inflight ]; then echo "1-aaa|True"
    elif [ "\${ES_READY:-True}" = Moved ]; then echo "1-bbb|False"
    elif [ -n "\${NEVER_SYNCED:-}" ]; then echo "|False"
    else echo "1-aaa|False"; fi ;;
  "-n "*" get externalsecret "*" -o jsonpath="*) echo "unexpected read: \$*" >&2; exit 1 ;;
  "-n "*" annotate externalsecret "*" force-sync="*" --overwrite")
    touch "$W/annotated"; echo "\$2/\$5" >> "$W/annotated-es" ;;
  *certificate-authority-data*) if [ -n "\${CA_RAW:-}" ]; then printf '%s' "\$CA_RAW"
    else printf '%s' "\$(printf 'THE CLUSTER CA' | base64 -w0)"; fi ;;
  *cluster.server*) printf '%s' "\${SERVER:-https://192.168.11.2:6443}" ;;
esac
exit 0
STUB
# the Pi: its argv recorded; `sudo cat` answers its CA; `sudo bash -s` runs the script here, its root files moved
cat > "$W/bin/ssh" <<STUB
#!/bin/bash
echo "ssh \$*" >> "$W/ssh-argv"
case "\${@: -1}" in
  # a Pi asked whether its Vault serves: one named down.* does not answer (ssh's own exit), one named sealed.* answers
  # with its Vault sealed (vault status's 2)
  "sudo VAULT_ADDR=https://127.0.0.1:8200 VAULT_CACERT=/etc/vault.d/tls/ca-cert.pem vault status")
    case "\$*" in *sm@down.*|*"sm@\${PROBE_DOWN:-none} "*) exit 255 ;; *sm@sealed.*) exit 2 ;; *) exit 0 ;; esac ;;
  "sudo cat /etc/vault.d/tls/ca-cert.pem") cat "$W/pi/etc/vault.d/tls/ca-cert.pem" ;;
  "sudo bash -s") sed "s|/etc/vault|$W/pi/etc/vault|g" | bash -s ;;
  *) echo "unexpected: \$*" >&2; exit 9 ;;
esac
STUB
cat > "$W/bin/vault" <<STUB
#!/bin/bash
echo "vault \$*" >> "$W/vault-argv"
env | grep '^VAULT_' >> "$W/vault-env"
for a; do case "\$a" in *=@*) echo "\${a%%=@*} \$(cat "\${a#*=@}")" >> "$W/vault-files" ;; esac; done
if [ "\$*" = "read -format=json auth/kubernetes/config" ]; then
  case "\${OLD_CONFIG:-there}" in
    there) echo '{"data": {"kubernetes_host": "https://192.168.11.2:6443", "kubernetes_ca_cert": "THE CLUSTER CA",'
      echo '  "disable_local_ca_jwt": true, "issuer": "", "pem_keys": [], "token_reviewer_jwt_set": false}}' ;;
    none) echo "No value found at auth/kubernetes/config" >&2; exit 2 ;;
    error) echo "Error reading auth/kubernetes/config: 403 permission denied" >&2; exit 2 ;;
  esac
  exit 0
fi
[ -z "\${VAULT_FAIL:-}" ] || { echo "Error writing data: 403" >&2; exit 2; }
# ROLE_FAIL: the role's write alone refused
case "\$*" in "write auth/kubernetes/role/"*)
  [ -z "\${ROLE_FAIL:-}" ] || { echo "Error writing data to auth/kubernetes/role/eso-role: 403" >&2; exit 2; } ;; esac
STUB
chmod +x "$W/bin"/*
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; return; fi
  echo "FAIL $1: got '$2', want '$3'"; fails=$((fails + 1))
}
# the config before said (its marker, its host, the hand command)
# how to put it back: the JSON on vault's stdin (-), never a file written on the Pi
said_before() { echo "$(grep -c "Vault's config before this run" <<< "$out") $(grep -c '"kubernetes_host": "https://192.168.11.2:6443"' <<< "$out") $(grep -c 'vault write auth/kubernetes/config - ' <<< "$out")$(grep -c 'config @' <<< "$out")"; }
run() {  # run <env...>: bootstrap.sh vault-eso, its exit in $rc; its temp files under $W/tmp
  rm -rf "$W"/{kubectl-calls,applied,applies,argocd-ns,annotated,annotated-es,es-reads,ssh-argv} \
    "$W"/{vault-argv,vault-env,vault-files,tmp} "$W"/pwned-*
  mkdir "$W/tmp"
  out=$(env "$@" PATH="$W/bin:$PATH" INFRA_DIR="$W/infra" VAULT_PI="${RUN_VAULT_PI-pi.test}" TMPDIR="$W/tmp" ESO_PROOF_SECONDS=1 ESO_SETTLE_SECONDS=0 \
    bash bootstrap.sh vault-eso 2>&1); rc=$?
}
# first, and without running it otherwise: a step that keeps anything in /tmp would write the real one here
check "nothing of it kept in /tmp (the CA a cache any local user plants)" \
  "$(sed -n '/^setup_vault_eso()/,/^}/p' bootstrap.sh | grep -c '/tmp')" 0
[ "$fails" = 0 ] || { echo "bootstrap-vault-eso: $fails FAILED (not run: it would write /tmp)"; exit 1; }
run
check "the step passes" "$rc" 0
check "... proven: the config before not said" "$(said_before)" "0 0 00"
check "the cluster trusts the CA read from the Pi now (External Secrets', the sweeper's in argocd)" \
  "$(grep -c "ca.crt: $(base64 -w0 < "$W/pi/etc/vault.d/tls/ca-cert.pem")" "$W/applied")" 2
check "no non-expiring token of External Secrets' account made, none read" \
  "$(grep -c 'kubernetes.io/service-account-token' "$W/applied") $(grep -c 'get secret' "$W/kubectl-calls")" "0 0"
check "its account may review tokens (system:auth-delegator) - Vault reviews its token with that token" \
  "$(sed -n '/kind: ClusterRoleBinding/,/^---$/p' "$W/applied" | tr -d ' ' | grep -cE '^name:(system:auth-delegator|external-secrets)$|^namespace:external-secrets$')" 3
check "Vault's config: no reviewer token, the client's own used (disable_local_ca_jwt), the cluster's CA from a file" \
  "$(grep -c token_reviewer_jwt "$W/vault-argv" "$W/vault-files" | awk -F: '{s += $2} END {print s}') \
$(grep -c 'auth/kubernetes/config .*disable_local_ca_jwt=true' "$W/vault-argv") \
$(grep -c '^kubernetes_ca_cert THE CLUSTER CA$' "$W/vault-files")" "0 1 1"
check "Vault verified against its CA by every call, never skipped" \
  "$(grep -c '^VAULT_SKIP_VERIFY' "$W/vault-env") $(grep -c "^VAULT_CACERT=$W/pi/etc/vault.d/tls/ca-cert.pem$" "$W/vault-env")" \
  "0 $(wc -l < "$W/vault-argv")"
check "the role written" "$(grep -c 'auth/kubernetes/role/eso-role' "$W/vault-argv")" 1
check "its work directory gone when it ends" "$(ls -A "$W/tmp" | wc -l)" 0
# the switch: External Secrets' login on the new config proven - one ExternalSecret refreshed after Vault's write
check "after Vault's write: one ExternalSecret refreshed now (force-sync), its login said" \
  "$(grep -c 'annotate externalsecret' "$W/kubectl-calls") $(cat "$W/annotated-es" 2> /dev/null) \
$(grep -c 'logged in on the new config' <<< "$out")" "1 cert-manager/porkbun-secret-es 1"
check "the new config written after the one before read (to say, were the login not proven)" \
  "$(grep -nE '^vault (read -format=json|write) auth/kubernetes/config' "$W/vault-argv" | cut -d' ' -f2 | tr '\n' ,)" "read,write,"
run ES_READY=False
check "External Secrets not logging in on the new config: the step fails, said so" \
  "$rc $(grep -c 'NOT proven' <<< "$out")" "1 1"
# what this step leaves as written, said with how to put it back by hand: the config before (none of it secret - Vault
# reads back no token) - its file was this run's, removed as the step ended
check "... Vault's config left as written (no second write), the config before said with how to put it back by hand" \
  "$(grep -c '^vault write auth/kubernetes/config' "$W/vault-argv") $(said_before)" "1 1 1 10"
run OLD_CONFIG=error
check "the config before not read (an error, not 'none'): the step fails before any write" \
  "$rc $(cat "$W/vault-argv" 2> /dev/null | grep -c '^vault write')" "1 0"
# the ExternalSecret proving it: one Ready before the switch, picked before any write
run ES_FIRST=False
check "the first ExternalSecret not Ready before the switch: the next Ready one proves it" \
  "$rc $(cat "$W/annotated-es" 2> /dev/null)" "0 argocd/x"
# none Ready before the switch - a rebuilt cluster (DR step 5): none ever synced (no version at all - ESO writes it on
# a successful sync alone): switched all the same, proven by one of them synced since and Ready
run ES_FIRST=False ES_SECOND=False NEVER_SYNCED=1
check "none Ready, none ever synced (a rebuilt cluster): switched, proven by one of them synced since and Ready; passes" \
  "$rc $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s') $(grep -c '^vault write auth/kubernetes/config' "$W/vault-argv") \
$(cat "$W/annotated-es" 2> /dev/null | head -1)" "0 1 1 cert-manager/porkbun-secret-es"
run ES_FIRST=False ES_SECOND=False NEVER_SYNCED=1 ES_READY=False
check "none Ready, none synced, not proven after: the step fails, said - the config before said, Vault's left as written" \
  "$rc $(grep -c 'NOT proven' <<< "$out") $(grep -c '^vault write auth/kubernetes/config' "$W/vault-argv") $(said_before)" \
  "1 1 1 1 1 10"
# none Ready and no config there before (a fresh Vault): said so - none to put back
run ES_FIRST=False ES_SECOND=False ES_READY=False OLD_CONFIG=none
check "none Ready, no config before (a fresh Vault), not proven: the step fails, said there was none - none to put back" \
  "$rc $(grep -c 'no config there before' <<< "$out") $(said_before)" "1 1 0 0 00"
run ES_LIST_FAILS=1
check "the ExternalSecrets not listed (an error, not 'none'): the step fails before any write - never a fresh cluster" \
  "$rc $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s') $(grep -c 'fresh cluster' <<< "$out")" "1 0 0"
run ES_READ_FAILS_AT=1
check "its synced version before not read: the step fails, never 'refreshed'" \
  "$rc $(grep -c 'logged in on the new config' <<< "$out")" "1 0"
run ES_READY=Stale
check "not refreshed (Ready from before, its synced version unchanged): the step fails" \
  "$rc $(grep -c 'logged in on the new config' <<< "$out")" "1 0"
run ES_READY=Moved
check "refreshed but not Ready: the step fails" "$rc $(grep -c 'logged in on the new config' <<< "$out")" "1 0"
run ES_READY=Inflight
check "a sync already running at the write refreshing (the version before the annotation): no proof, fails" \
  "$rc $(grep -c 'logged in on the new config' <<< "$out")" "1 0"
run ES_NONE=1
check "no ExternalSecret yet (a fresh cluster): passes, said - Vault's config written" \
  "$rc $(grep -c 'no ExternalSecret' <<< "$out") $(grep -c '^vault write auth/kubernetes/config' "$W/vault-argv")" "0 1 1"
# only on the cluster Vault serves: a kube context left on another wrote that one into production's Vault
run SERVER=https://10.9.9.9:6443
check "a kube context on another cluster: refused before any write - nothing applied, nothing sent to the Pi" \
  "$rc $(cat "$W/applies" 2> /dev/null || echo 0) $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s') $(grep -c 'REFUSED' <<< "$out")" \
  "1 0 0 1"
run SERVER=https://10.9.9.9:6443 K8S_EXPECTED=https://10.9.9.9:6443
check "another pairing named (K8S_EXPECTED): passes" "$rc" 0
run APPLY_FAILS_AT=2
check "only the argocd CA's apply failing: the step fails, said so, nothing sent to the Pi" \
  "$rc $(grep -c "argocd/vault-pi-ca" <<< "$out") $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s')" "1 1 0"
# a new cluster (deploy:full, a rebuild): no argocd namespace yet - made bare (setup-argocd.yml labels it later; an
# apply would own its labels, and the next one drop setup-argocd's), the CA in it
run NO_ARGOCD_NS=1
check "a new cluster without Argo CD's namespace: the step passes, the namespace created (not applied), the CA in it" \
  "$rc $(grep -c '^kubectl create namespace argocd$' "$W/kubectl-calls" 2> /dev/null) $(grep -c '^kind: Namespace' "$W/applied") \
$(grep -c '^  namespace: argocd$' "$W/applied")" "0 1 0 1"
run
check "argocd there already: not created again" "$rc $(grep -c 'create namespace' "$W/kubectl-calls")" "0 0"
run NO_ARGOCD_NS=1 NS_CREATE_FAILS=1
check "the namespace not made: the step fails, said so, goes no further (no apply into it), nothing sent to the Pi" \
  "$rc $(grep -c 'namespace argocd' <<< "$out") $(cat "$W/applies") $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s')" \
  "1 1 1 0"
run APPLY_FAILS_AT=3
check "only the ClusterRoleBinding's apply failing: the step fails, said so, nothing sent to the Pi" \
  "$rc $(grep -c "ClusterRoleBinding" <<< "$out") $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s')" "1 1 0"
# what goes into the script run as root on the Pi, checked first: the cluster CA as base64 alone (a line of its own
# ended the script's heredoc, the rest ran as root), the server a plain https URL
run CA_RAW=$'QUJD\nB64\n'"touch $W/pwned-by-ca"$'\n'
check "a cluster CA that is not base64: the step fails, nothing sent to the Pi, nothing run" \
  "$rc $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s') $(ls "$W"/pwned-* 2> /dev/null | wc -l)" "1 0 0"
# a step that fails says so and goes no further: bootstrap.sh runs without set -e, and a failed apply went by
# unnoticed - the step went on
run APPLY_FAILS=1
check "the cluster's apply failing: the step fails, said so, nothing sent to the Pi" \
  "$rc $(grep -c "vault-pi-ca\|vault-eso failed" <<< "$out") $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s')" "1 2 0"
run SERVER="https://192.168.11.2:6443' ; touch $W/pwned-by-server ; '"
check "a server that is not a plain https URL: the step fails, nothing sent to the Pi, nothing run" \
  "$rc $(cat "$W/ssh-argv" 2> /dev/null | grep -c 'bash -s') $(ls "$W"/pwned-* 2> /dev/null | wc -l)" "1 0 0"
run VAULT_FAIL=1
check "a failure on the Pi: the step fails, said so" "$rc $(grep -c "Kubernetes auth on the Pi failed" <<< "$out")" "1 1"
check "... the config before said, with how to put it back by hand (the write's fate unknown here)" "$(said_before)" "1 1 10"
# the role written before the config: its write refused, the config never written - left as it was (the step ends
# before its proof)
run ROLE_FAIL=1
check "the role's write refused: the step fails, said so - the config never written" \
  "$rc $(grep -c "Kubernetes auth on the Pi failed" <<< "$out") $(grep -c '^vault write auth/kubernetes/role/' "$W/vault-argv") \
$(grep -c '^vault write auth/kubernetes/config' "$W/vault-argv")" "1 1 1 0"
# the Vagrant Vault configured as ten's: the same keys in the same write, the same account bound, no token Secret
keys() { grep -oE '(kubernetes_host|kubernetes_ca_cert|token_reviewer_jwt|disable_local_ca_jwt|issuer|pem_keys)=' | sort -u | tr -d '\n'; }
iso=tests/ansible/copy/isolate-cluster.yml
check "isolate-cluster.yml writes Vault's Kubernetes auth with bootstrap.sh's keys" \
  "$(sed -n '/vault write auth\/kubernetes\/config/,/> \/dev\/null/p' "$iso" | keys)" \
  "$(sed -n '/^vault write auth\/kubernetes\/config/,/> \/dev\/null/p' bootstrap.sh | keys)"
check "isolate-cluster.yml: no non-expiring token Secret; External Secrets' account bound to system:auth-delegator" \
  "$(grep -c 'service-account-token' "$iso") $(python3 -c '
import sys, yaml
crbs = [t["kubernetes.core.k8s"]["definition"] for p in yaml.safe_load(open(sys.argv[1])) for t in p.get("tasks") or []
        if (t.get("kubernetes.core.k8s") or {}).get("definition", {}).get("kind") == "ClusterRoleBinding"]
print(sorted((c["roleRef"]["name"], s["kind"], s.get("namespace"), s["name"]) for c in crbs for s in c["subjects"]))' "$iso")" \
  "0 [('system:auth-delegator', 'ServiceAccount', 'external-secrets', 'external-secrets')]"
check "isolate-cluster.yml: the Vagrant Vault verified against its CA, as ten's; the cluster CA in no fixed /tmp file" \
  "$(grep -c 'VAULT_SKIP_VERIFY' "$iso") $(grep -c 'VAULT_CACERT=/etc/vault.d/tls/ca-cert.pem' "$iso") \
$(sed -n '/Configure Kubernetes auth in the Vagrant Vault/,$p' "$iso" | grep -c '/tmp/')" "0 1 0"
# the task that runs it on production: said so, asked first (it switches every ExternalSecret's login)
check "deploy:vault-eso: says PRODUCTION, asks first, runs this step" "$(python3 -c '
import yaml
t = yaml.safe_load(open("Taskfile.yml"))["tasks"]["deploy:vault-eso"]
print(str(t.get("desc", "")).startswith("PRODUCTION"), "PRODUCTION" in str(t.get("prompt", "")),
      [str(c) for c in t.get("cmds", [])] == ["./bootstrap.sh vault-eso"])')" "True True True"
# vault-eso is all bootstrap.sh does: its other components (cert-manager 1.20.0, External Secrets 2.2.0 by Helm with
# its CRDs, Istio 1.25.2, Velero 12.0.0, Gateway API v1.2.1 applied with its errors dropped, a cilium-config patch the
# Cilium playbook's guard refuses) are setup-kubeadm.yml's or Argo CD's - `bootstrap.sh all` after the upgrade steps
# took each back, and installed External Secrets' Helm release again (one helm uninstall deletes every ExternalSecret)
check "bootstrap.sh: vault-eso its only component, nothing else installed" \
  "$(sed -n '/^main()/,/^}/p' bootstrap.sh | grep -oE '^    [a-z-]+\)' | tr -d ' )' | paste -sd' ') \
$(grep -cE 'helm (upgrade|install)|kubectl apply -f https|kubectl patch configmap cilium' bootstrap.sh)" "vault-eso 0"
check "every call of bootstrap.sh is vault-eso's" \
  "$(grep -ho 'bootstrap\.sh [a-z-]*' Taskfile.yml | sort -u | paste -sd' ')" "bootstrap.sh vault-eso"
check "deploy:full: vault-eso after the Pi Vault is set up and seeded, before Argo CD" "$(python3 -c '
import yaml
c = [str(x) for x in yaml.safe_load(open("Taskfile.yml"))["tasks"]["deploy:full"]["cmds"]]
at = lambda s: next((i for i, x in enumerate(c) if s in x), -1)
print(at("seed-vault-secrets.yml") < at("bootstrap.sh vault-eso") < at("setup-argocd.yml"), at("setup-vault-pi.yml") >= 0)')" \
  "True True"
# Vault's CA in argocd too (the stale preview environments' sweeper reads Vault verified, not with curl -k): the same
# certificate, read from the Pi, in both namespaces - here and on the copy (isolate-cluster.yml)
check "vault-eso: Vault's CA applied in external-secrets and in argocd, the same certificate" \
  "$(sed -n '/name: vault-pi-ca/,/^---$/p' "$W/applied" | grep -c '^  namespace: argocd$') \
$(sed -n '/namespace: argocd/,/^---$/p' "$W/applied" | grep -c "ca.crt: $(base64 -w0 < "$W/pi/etc/vault.d/tls/ca-cert.pem")")" "1 1"
check "isolate-cluster.yml: the copy's Vault CA in argocd too" "$(python3 -c '
import yaml
t = [x for p in yaml.safe_load(open("tests/ansible/copy/isolate-cluster.yml")) for x in p.get("tasks") or []]
print(sorted(((x.get("kubernetes.core.k8s") or {}).get("definition") or {}).get("metadata", {}).get("namespace", "")
             for x in t if "vault-pi-ca" in str(x.get("kubernetes.core.k8s", ""))))')" "['argocd', 'external-secrets']"
# the build runs isolate-cluster before setup-argocd (test:copy:argo): Argo CD's namespace is made first, bare
check "isolate-cluster.yml: argocd's namespace made before its CA (a first build has none yet), as setup-argocd runs after" \
  "$(python3 -c '
import yaml
t = [x for p in yaml.safe_load(open("tests/ansible/copy/isolate-cluster.yml")) for x in p.get("tasks") or []]
d = lambda x: ((x.get("kubernetes.core.k8s") or {}).get("definition") or {})
ns = next((i for i, x in enumerate(t) if d(x).get("kind") == "Namespace" and d(x).get("metadata", {}).get("name") == "argocd"), None)
ca = next((i for i, x in enumerate(t) if d(x).get("kind") == "Secret" and d(x).get("metadata", {}).get("namespace") == "argocd"), None)
cmds = [str(c) for c in yaml.safe_load(open("Taskfile.yml"))["tasks"]["test:copy:argo"]["cmds"]]
iso = next(i for i, c in enumerate(cmds) if "isolate-cluster.yml" in c)
argo = next(i for i, c in enumerate(cmds) if "setup-argocd.yml" in c)
print(ns is not None and ca is not None and ns < ca, iso < argo)')" "True True"
# no Pi named: the first whose Vault serves - pi1 down, pi2 (pinned to pi1, the step failed while pi2 served); pi1 up
# with its Vault sealed, pi2 too; none: refused
RUN_VAULT_PI= run VAULT_PIS="up.pi1 up.pi2"
check "no Pi named, both serving: the first used, the second never asked" \
  "$rc $(grep -c 'sm@up.pi1 sudo bash -s' "$W/ssh-argv") $(grep -c 'sm@up.pi2' "$W/ssh-argv")" "0 1 0"
RUN_VAULT_PI= run VAULT_PIS="down.pi1 up.pi2"
check "  the first down: the next whose Vault serves used, its Vault configured" \
  "$rc $(grep -c 'sm@up.pi2 sudo bash -s' "$W/ssh-argv") $(grep -c 'sm@down.pi1 sudo bash\|sm@down.pi1 sudo cat' "$W/ssh-argv")" "0 1 0"
RUN_VAULT_PI= run VAULT_PIS="sealed.pi1 up.pi2"
check "  the first answering, its Vault sealed: passed over, the next used" \
  "$rc $(grep -c 'sm@up.pi2 sudo bash -s' "$W/ssh-argv") $(grep -c 'sm@sealed.pi1 sudo bash\|sm@sealed.pi1 sudo cat' "$W/ssh-argv")" "0 1 0"
RUN_VAULT_PI= run VAULT_PIS="down.pi1 sealed.pi2"
check "  none serving: refused, nothing sent" \
  "$rc $(grep -c 'sudo bash\|sudo cat' "$W/ssh-argv") $(grep -c "No Pi's Vault serves" <<< "$out")" "1 0 1"
# no list given: production's two Pis, pi1 then pi2 (cut to one, pi2 down took the step with it)
unset VAULT_PIS
RUN_VAULT_PI= run
check "  no list given: production's Pis, pi1 first, its Vault configured" \
  "$rc $(grep -o 'sm@192\.168\.11\.[0-9]* sudo VAULT_ADDR' "$W/ssh-argv" | cut -d' ' -f1 | paste -sd,) $(grep -c 'sm@192.168.11.4 sudo bash -s' "$W/ssh-argv")" \
  "0 sm@192.168.11.4 1"
RUN_VAULT_PI= run PROBE_DOWN=192.168.11.4
check "  no list given, pi1 down: pi2 next, its Vault configured" \
  "$rc $(grep -c 'sm@192.168.11.6 sudo bash -s' "$W/ssh-argv")" "0 1"
echo "bootstrap-vault-eso: $([ $fails = 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ $fails = 0 ]
