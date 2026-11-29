#!/usr/bin/env python3
"""The mesh refuses what its policies forbid - asked from the refused side, in schnappy-production.

The mesh's other checks see it serve: k6, the data checks and mesh-policy-audit pass as well when a new Istio stops
enforcing anything, all traffic flowing (the istio-1.32 review, 2026-11-29). Four requests to chat's port, each from a
throwaway pod of its own in the namespace (every pod there reaches chat's 8080 by its NetworkPolicies - the default-deny
admits the namespace's own pods - so a refusal here is Istio's):

  plain      no sidecar, plain text            refused - no HTTP answer at all (the namespace's STRICT mTLS)
  outsider   a sidecar, monitor's account      403 (chat's ALLOW policy names no monitor)
  allowed    a sidecar, hyperfoil's account    200 (named by chat's ALLOW policy: the mesh serves it)
  internal   the same, /api/internal/...       403 (chat's DENY policy: /api/internal/* for admin's account alone)

Each pod runs the image the cluster runs already for busybox (an init container's - no pull) and wget, prints the HTTP
status it got (000 for none), and is removed. A pod that does not finish in POD_WAIT seconds fails the check, named.

usage: KUBECTL="kubectl ..." mesh-enforced.py
env:  NAMESPACE (default schnappy-production), POD_WAIT (default 180), POLL (default 3)
exit 0 every request answered as it must be, 3 one was not, 1 the cluster not read or a pod not run
"""
import json
import os
import shlex
import subprocess
import sys
import time

NS = os.environ.get("NAMESPACE", "schnappy-production")
CHAT = "http://schnappy-production-chat:8080"
WAIT = float(os.environ.get("POD_WAIT", "180"))
POLL = float(os.environ.get("POLL", "3"))
READY = "/api/actuator/health/readiness"
# wget's -S prints the server's status line; none (refused, reset, timed out) is 000
PROBE = ('out=$(wget -S -O /dev/null -T 15 "$0" 2>&1); '
         'code=$(echo "$out" | sed -n "s/^ *HTTP\\/[0-9.]* \\([0-9][0-9][0-9]\\).*/\\1/p" | tail -1); '
         'echo "code=${code:-000}"')
CASES = [  # name, service account, sidecar, path, the status it must get
    ("plain", "default", False, READY, "000"),
    ("outsider", NS + "-monitor", True, READY, "403"),
    ("allowed", NS + "-hyperfoil", True, READY, "200"),
    ("internal", NS + "-hyperfoil", True, "/api/internal/mesh-check", "403"),
]


def kubectl(*args, stdin=None):
    cmd = shlex.split(os.environ.get("KUBECTL", "kubectl")) + list(args)
    return subprocess.run(cmd, input=stdin, capture_output=True, text=True)


def busybox():
    """The busybox image a running pod of the cluster has (an init container's): pulled already."""
    r = kubectl("get", "pods", "-A", "-o", "json")
    if r.returncode != 0:
        return None
    for p in json.loads(r.stdout)["items"]:
        spec = p["spec"]
        for c in spec.get("initContainers", []) + spec.get("containers", []):
            image = c["image"]
            if image.split("@")[0].rsplit("/", 1)[-1].startswith("busybox:"):
                return image
    return None


def manifest(name, account, sidecar, url, image):
    return json.dumps({
        "apiVersion": "v1", "kind": "Pod",
        "metadata": {"name": name, "namespace": NS, "labels": {"app.kubernetes.io/name": "mesh-check"},
                     "annotations": {"sidecar.istio.io/inject": "true" if sidecar else "false"}},
        "spec": {"serviceAccountName": account, "restartPolicy": "Never",
                 "containers": [{"name": "probe", "image": image, "command": ["sh", "-c", PROBE, url],
                                 "securityContext": {"runAsNonRoot": True, "runAsUser": 65534,
                                                     "allowPrivilegeEscalation": False,
                                                     "capabilities": {"drop": ["ALL"]},
                                                     "seccompProfile": {"type": "RuntimeDefault"}}}]}})


def ask(case, image, stamp):
    """The HTTP status the case's pod got, or None (said) when its pod did not run or finish."""
    name, account, sidecar, path, _ = case
    pod = f"mesh-check-{name}-{stamp}"
    r = kubectl("apply", "-f", "-", stdin=manifest(pod, account, sidecar, CHAT + path, image))
    if r.returncode != 0:
        print(f"{name}: its pod not made - {r.stderr.strip()}")
        return None
    try:
        end = time.monotonic() + WAIT
        while True:
            r = kubectl("get", "pod", pod, "-o", "jsonpath={.status.phase}")
            if r.returncode == 0 and r.stdout in ("Succeeded", "Failed"):
                break
            if time.monotonic() >= end:
                print(f"{name}: its pod not finished in {WAIT:g} s ({r.stdout or 'not read'})")
                return None
            time.sleep(POLL)
        r = kubectl("logs", pod, "-c", "probe")
        codes = [line[5:] for line in r.stdout.splitlines() if line.startswith("code=")]
        if r.returncode != 0 or not codes:
            print(f"{name}: its answer not read - {(r.stderr or r.stdout).strip()}")
            return None
        return codes[-1]
    finally:
        kubectl("delete", "pod", pod, "--wait=false")


def main():
    image = busybox()
    if not image:
        print("NOT READ: no running pod with a busybox image (the probe's, pulled already)")
        return 1
    stamp = time.strftime("%Y%m%d%H%M%S")
    bad, lost = [], []
    for case in CASES:
        got = ask(case, image, stamp)
        if got is None:
            lost.append(case[0])
            continue
        print(f"{case[0]}: {got} (must be {case[4]})")
        if got != case[4]:
            bad.append(case[0])
    if lost:
        print("NOT READ: " + ", ".join(lost))
        return 1
    if bad:
        print("THE MESH LET THROUGH OR REFUSED WRONGLY: " + ", ".join(bad))
        return 3
    print("the mesh refuses what its policies forbid: plain text refused, an account chat's ALLOW names not 403, "
          "/api/internal/* 403 for all but admin's, a named account served")
    return 0


if __name__ == "__main__":
    sys.exit(main())
