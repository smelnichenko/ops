#!/bin/bash
# The Argo CD setup-argocd.yml installs by default is production's (tests/ansible/copy/prod-inventory.txt, read from
# production): its chart, and the image it puts on that chart - its argocd_image_pins entry, else the chart's own
# version (production's helm line's) - so a rebuild (DR, the Vagrant copy) runs what production runs.
# A branch's push that moves the chart AHEAD of production (an upgrade unit's: Renovate moves the default, the cycle's
# apply then upgrades production) passes the two equalities, said - main's push judges them against production after
# the apply, as defaults-follow-production does; a pin it puts on the new chart is still at least production's image.
# A chart moved back, main's push and a run without CI: equal, or fail.
# Self-tested by tests/ansible/unit/branch-defaults-self.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PYTHONDONTWRITEBYTECODE=1 python3 - <<'PY'
import os, re, sys
import yaml
fails = 0
BRANCH = (os.environ.get("CI_COMMIT_BRANCH") if os.environ.get("CI_PIPELINE_EVENT") == "push"
          and os.environ.get("CI_COMMIT_BRANCH") != "main" else None)


def check(name, got, want):
    global fails
    fails += got != want
    print(f"{'PASS' if got == want else 'FAIL'} {name}" + ("" if got == want else f"\n  got  {got}\n  want {want}"))


play = yaml.safe_load(open("deploy/ansible/playbooks/setup-argocd.yml"))[0]
pins = play["vars"]["argocd_image_pins"]
check("the chart's version: an override, else its default (argocd_chart_default - Renovate's annotated value)",
      play["vars"]["argocd_chart_version"], "{{ argocd_version | default(argocd_chart_default) }}")
default = str(play["vars"]["argocd_chart_default"])
inventory = open("tests/ansible/copy/prod-inventory.txt").read()
helm = re.search(r"(?m)^helm argocd/argocd argo-cd-(\S+) (v\S+)$", inventory)
image = re.search(r"(?m)^image quay\.io/argoproj/argocd (v\S+)$", inventory)
check("production's Argo CD read from its inventory (helm and image lines)", bool(helm and image), True)
numbers = lambda v: tuple(int(x) for x in re.findall(r"\d+", str(v)))
if helm and image and BRANCH and numbers(default) > numbers(helm[1]):
    print(f"PASS setup-argocd's default chart {default}, production's {helm[1]}: branch {BRANCH}'s push moves it ahead (an "
          "upgrade unit) - main's push judges it and its image against production after the apply")
    if default in pins:
        check(f"the image pinned on the moved chart {default} ({pins[default]}) at least production's {image[1]}",
              numbers(pins[default]) >= numbers(image[1]), True)
elif helm and image:
    check("setup-argocd's default chart is production's", default, helm[1])
    check(f"the image setup-argocd puts on chart {default} is production's", pins.get(default) or helm[2], image[1])
# its chart's own NetworkPolicies off (chart 10 creates them by default, argocd-server's ingress [{}] - every pod of
# every namespace, the metrics ports too): ten's own policies for argocd stand alone, as before chart 10 (rendered:
# 9.5.11 none, 10.2.2 and 10.9.x four)
deploy = next(t for t in play["tasks"] if t.get("name") == "Deploy Argo CD")
values = deploy["kubernetes.core.helm"]["values"]
check("the chart's own NetworkPolicies off", ((values.get("global") or {}).get("networkPolicy") or {}).get("create"),
      False)
print("argocd-versions: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PY
