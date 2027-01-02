#!/usr/bin/env bash
# version-inventory.sh — print every versioned component of a kubeadm node, one sorted line each:
#   <kind> <name> <version>
# Read-only. Runs ON the node (production `ten` or the Vagrant kubeadm VM) with kubectl access, so the same output
# from both can be diffed: the Vagrant copy is production's only when the two inventories are identical.
#
#   ssh ten 'bash -s' < scripts/version-inventory.sh > prod.txt
#   vagrant ssh kubeadm -c 'sudo bash -s' < scripts/version-inventory.sh > vagrant.txt
#   diff prod.txt vagrant.txt
#
# INVENTORY_EXCLUDE_NAMESPACES="<ns> ...": the Helm releases and images of those namespaces left out - production's
# test environment (schnappy-test), which the Vagrant copy does not have and whose own steps move it apart from
# production. INVENTORY_ONLY_NAMESPACES="<ns> ...": only those namespaces' Helm releases and images (the part left
# out, listed apart). INVENTORY_EXCLUDE_APPS="<app> ...": those Argo Applications and ApplicationSets left out with
# their tree - what they track (argocd.argoproj.io/tracking-id), what the sets among them generate: their charts, the
# images only they list (status.summary.images, none a kept Application's), and the namespaces only they deploy into
# (left out as INVENTORY_EXCLUDE_NAMESPACES leaves them).
set -euo pipefail
export INVENTORY_EXCLUDE_NAMESPACES="${INVENTORY_EXCLUDE_NAMESPACES:-}"
export INVENTORY_ONLY_NAMESPACES="${INVENTORY_ONLY_NAMESPACES:-}"
export INVENTORY_EXCLUDE_APPS="${INVENTORY_EXCLUDE_APPS:-}"

# the Applications and ApplicationSets (one List on stdin): "charts" prints the kept ones' argo-chart lines, "images"
# the images only the left-out tree lists, "namespaces" the namespaces only it deploys into - one a line
tree_py='import json,os,sys
items=json.load(sys.stdin)["items"]
out=set(os.environ["INVENTORY_EXCLUDE_APPS"].split())
parent=lambda o:((o["metadata"].get("annotations") or {}).get("argocd.argoproj.io/tracking-id") or ":").split(":")[0]
sets=lambda o:[r["name"] for r in o["metadata"].get("ownerReferences") or [] if r.get("kind")=="ApplicationSet"]
while True:
    more={o["metadata"]["name"] for o in items if o["metadata"]["name"] not in out
          and (parent(o) in out or any(s in out for s in sets(o)))}
    if not more: break
    out|=more
apps=[o for o in items if o["kind"]=="Application"]
gone=lambda a:a["metadata"]["name"] in out
of=lambda keep,f:{x for a in apps if gone(a)!=keep for x in f(a)}
if sys.argv[1]=="charts":
    for a in apps:
        if gone(a): continue
        for s in a["spec"].get("sources") or [a["spec"].get("source",{})]:
            if s.get("chart"): print("argo-chart", a["metadata"]["name"], s["chart"]+"@"+str(s.get("targetRevision")))
elif sys.argv[1]=="images":
    f=lambda a:((a.get("status") or {}).get("summary") or {}).get("images") or []
    print("\n".join(sorted(of(False,f)-of(True,f))))
else:
    f=lambda a:[(a["spec"].get("destination") or {}).get("namespace")] if (a["spec"].get("destination") or {}).get("namespace") else []
    print("\n".join(sorted(of(False,f)-of(True,f))))'

export KUBECONFIG="${KUBECONFIG:-/etc/kubernetes/admin.conf}"
[ -r "$KUBECONFIG" ] || KUBECONFIG="$HOME/.kube/config"

# the left-out tree read first: every section below leaves its namespaces out; the Argo section its charts, the image
# section its images
export INVENTORY_EXCLUDED_IMAGES=""
argo_items='{"items": []}'
if kubectl get crd applications.argoproj.io >/dev/null 2>&1; then
  argo_items=$(kubectl get applications.argoproj.io,applicationsets.argoproj.io -A -o json)
  if [ -n "$INVENTORY_EXCLUDE_APPS" ]; then
    INVENTORY_EXCLUDED_IMAGES=$(python3 -c "$tree_py" images <<< "$argo_items")
    INVENTORY_EXCLUDE_NAMESPACES="$INVENTORY_EXCLUDE_NAMESPACES $(python3 -c "$tree_py" namespaces <<< "$argo_items" | tr '\n' ' ')"
  fi
fi

{
  echo "os debian $(cat /etc/debian_version)"

  # host packages that make up the node
  # installed only ("ii", or "hi" when held): dpkg also remembers removed packages ("rc"), which run nothing
  dpkg-query -W -f='${db:Status-Abbrev} ${Package} ${Version}\n' \
    containerd containerd.io runc cri-tools kubeadm kubelet kubectl kubernetes-cni unattended-upgrades 2>/dev/null \
    | awk '$1=="ii" {print "pkg", $2, $3} $1=="hi" {print "pkg", $2, $3, "(held)"}' || true
  # binaries outside the packages: a runc or containerd here runs instead of the package's (first on their PATH)
  bindir=${INVENTORY_BIN_DIR:-/usr/local/bin}  # (another only in its unit test)
  for bin in "$bindir/containerd" "$bindir/runc"; do
    [ -x "$bin" ] && echo "binary $bin $("$bin" --version 2>/dev/null | head -1 | awk '{print $NF}')"
  done
  echo "containerd-unit $(systemctl show containerd -p FragmentPath --value)"

  # Helm releases: chart and app version
  helm list -A -o json 2>/dev/null \
    | python3 -c 'import json,os,sys
ex,only=os.environ["INVENTORY_EXCLUDE_NAMESPACES"].split(),os.environ["INVENTORY_ONLY_NAMESPACES"].split()
for r in json.load(sys.stdin):
    if r["namespace"] in ex or (only and r["namespace"] not in only): continue
    print("helm", r["namespace"]+"/"+r["name"], r["chart"], r["app_version"])'

  # Argo CD Applications that render an upstream chart (they are not Helm releases)
  python3 -c "$tree_py" charts <<< "$argo_items"

  # every container image that runs or is set to run (the tag is the version): pods not finished,
  # each CronJob's template, each Job no CronJob owns. A finished pod runs nothing, like a removed package: a CronJob
  # keeps its last runs' pods for hours, with the image they ran - after its image moves too. A CI pipeline's pods are
  # not the node's: Woodpecker's own (wp-...) and the local-path provisioner's helper pods that make and remove each
  # pipeline's workspace volume (helper-pod-..., busybox, seconds each). Nor Velero's repository maintenance Jobs
  # (labelled velero.io/repo-name): they run Velero's own image, listed by its Deployment, and keep the version before
  # an upgrade for hours. Any other Job is listed finished or not: a hook's image is a version the steps move.
  # A pinned image's digest a line of its own (image-digest <name> <tag> <its first 7 hex digits>, as Renovate's
  # tables show it): Renovate moves a digest alone too (a rebuilt tag), and the copy's check then needs it named
  kubectl get pods,cronjobs,jobs -A -o json \
    | python3 -c 'import json,os,sys
ex,only=os.environ["INVENTORY_EXCLUDE_NAMESPACES"].split(),os.environ["INVENTORY_ONLY_NAMESPACES"].split()
xi=set(os.environ["INVENTORY_EXCLUDED_IMAGES"].split())
seen=set()
for o in json.load(sys.stdin)["items"]:
    meta=o["metadata"]
    if meta["namespace"]=="woodpecker" and meta["name"].startswith("wp-"): continue
    if meta["namespace"]=="local-path-storage" and meta["name"].startswith("helper-pod-"): continue
    if meta["namespace"] in ex or (only and meta["namespace"] not in only): continue
    if o["kind"]=="Pod":
        if o["status"].get("phase") in ("Succeeded","Failed"): continue
        spec=o["spec"]
    elif o["kind"]=="CronJob":
        spec=o["spec"]["jobTemplate"]["spec"]["template"]["spec"]
    else:
        if any(r["kind"]=="CronJob" for r in meta.get("ownerReferences",[])): continue
        if "velero.io/repo-name" in (meta.get("labels") or {}): continue
        spec=o["spec"]["template"]["spec"]
    for c in spec.get("containers",[])+spec.get("initContainers",[]):
        if c["image"] in xi: continue
        img,_,digest=c["image"].partition("@")
        name,tag=(img.rsplit(":",1) if ":" in img.split("/")[-1] else (img,"latest"))  # a registry port is no tag
        if img not in seen:
            seen.add(img)
            print("image", name, tag)
        if digest.startswith("sha256:") and c["image"] not in seen:
            seen.add(c["image"])
            print("image-digest", name, tag, digest[7:14])'

  # CRD groups that carry a bundle/operator version
  kubectl get crd gateways.gateway.networking.k8s.io \
    -o jsonpath='{"crd gateway-api "}{.metadata.annotations.gateway\.networking\.k8s\.io/bundle-version}{"\n"}' \
    2>/dev/null || true
  kubectl get crd prometheuses.monitoring.coreos.com \
    -o jsonpath='{"crd prometheus-operator "}{.metadata.annotations.operator\.prometheus\.io/version}{"\n"}' \
    2>/dev/null || true

  # each Kafka cluster's metadata version: Strimzi moves it after a Kafka upgrade, and from then the older Kafka cannot
  # come back (the step's abort turns on it)
  if kubectl get crd kafkas.kafka.strimzi.io > /dev/null 2>&1; then
    kubectl get kafkas.kafka.strimzi.io -A -o json | python3 -c 'import json,os,sys
ex,only=os.environ["INVENTORY_EXCLUDE_NAMESPACES"].split(),os.environ["INVENTORY_ONLY_NAMESPACES"].split()
for k in json.load(sys.stdin)["items"]:
    m=k["metadata"]
    if m["namespace"] in ex or (only and m["namespace"] not in only): continue
    status=k.get("status") or {}
    print("kafka-metadata", m["namespace"] + "/" + m["name"], status.get("kafkaMetadataVersion", "none"))'
  fi

  # every CRD by name - one gone takes every resource of its kind with it (scripts/inventory-diff.sh allows a CRD more,
  # never one missing); External Secrets' CRDs that carry Argo CD's Prune=false,Delete=false, of all of them
  kubectl get crd -o json | python3 -c 'import json,sys
items=json.load(sys.stdin)["items"]
for c in items: print("crd-name", c["metadata"]["name"])
eso=[c for c in items if c["spec"]["group"].endswith("external-secrets.io")]
opts=lambda c: (c["metadata"].get("annotations") or {}).get("argocd.argoproj.io/sync-options","").split(",")
kept=[c for c in eso if {"Prune=false","Delete=false"} <= set(opts(c))]
print("crd-protected external-secrets %d/%d" % (len(kept), len(eso)))'

  echo "k8s server $(kubectl version -o json \
    | python3 -c 'import json,sys;print(json.load(sys.stdin)["serverVersion"]["gitVersion"])')"
} | LC_ALL=C sort -u
