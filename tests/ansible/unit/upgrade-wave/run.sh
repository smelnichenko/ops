#!/bin/bash
# scripts/upgrade-wave.py - one wave in one fixed order - against a stand-in forge that keeps state (pull requests, their
# builds, the dashboards; a merge closes its pull request and gives its commit) and stand-in commands that write what
# they were asked into ONE list beside the forge's own writes, so the ORDER of everything is what is judged:
#   - the test environment first: its twin approved on the dashboard, Renovate run, its build green, merged, verified
#     on its commit - before the unit's own builds are even read;
#   - the local mains brought to production's and the unit's branches judged (the CURRENT stand-in, wave-current.sh's
#     place) after the test environment and before any build is read; a branch behind: its rebase ticked where a
#     dashboard offers it, Renovate run, asked again - still behind, or no dashboard offering it: stopped there;
#     wave-current.sh itself against real repositories: a local main behind fast-forwarded, a unit's branch cut from
#     an older main exit 3, the same branch rebased exit 0, a repository not on main exit 1;
#   - the unit's builds green, the plan read and judged WHOLE before the proof (an unknown line, a merge
#     of no pull request: refused there, the copy not started), the copy ready, the proof;
#   - a head moved since its proof: refused, nothing merged;
#   - production line by line in the plan's order: merges at the heads read, the verify on those commits, the builds'
#     end waited for (read again until none runs), each task; then the ops unit, a last verify, the inventory;
#   - a red build, a failed proof, a failed task: the wave stops there, said, nothing after it; no token: refused;
#   - a build that errored before it ran (no status of it on the commit; the CI's own record read - the PIPELINE
#     stand-in): restarted through the CI's API as its token when the forge did not answer the CI, then waited for as
#     any build; errored for another reason, or no CI token: stopped, said, nothing restarted; a build merely not
#     started: waited for, nothing restarted;
#   - every step's time printed at the end.
# NOT COVERED: the forge's real answers, Renovate itself, the copy, production's tasks - the wave's first real run.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
W=$(mktemp -d)
trap 'kill "$(cat "$W/pid" 2> /dev/null)" 2> /dev/null; rm -rf "$W"' EXIT
cat > "$W/server.py" <<'SERVER'
import http.server, json, os, re, sys, urllib.parse
W = sys.argv[1]
def state():
    return json.load(open(os.path.join(W, "state.json")))
def save(s):
    json.dump(s, open(os.path.join(W, "state.json.tmp"), "w")); os.replace(os.path.join(W, "state.json.tmp"), os.path.join(W, "state.json"))
def ran(line):
    with open(os.path.join(W, "ran"), "a") as f:
        f.write(line + "\n")
class H(http.server.BaseHTTPRequestHandler):
    def answer(self, data, code=200):
        body = json.dumps(data).encode(); self.send_response(code); self.end_headers(); self.wfile.write(body)
    def body(self):
        return json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"null")
    def do_GET(self):
        s, p = state(), urllib.parse.urlparse(self.path).path.removeprefix("/api/v1")
        with open(os.path.join(W, "auth"), "a") as f:
            f.write((self.headers.get("Authorization") or "") + "\n")
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/pulls", p)
        if m:
            return self.answer([pr for pr in s["prs"] if pr["repo"] == m.group(1) and not pr.get("merged")])
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/pulls/(\d+)", p)
        if m:
            return self.answer(next(pr for pr in s["prs"] if pr["repo"] == m.group(1) and pr["number"] == int(m.group(2))))
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/commits/([0-9a-f]+)/statuses", p)
        if m:
            # a status that is not the build's (Renovate's own) fails here: read as the build, every wave would stop
            st = s["builds"].get(m.group(2), "success")  # "none": the commit carries no status of its build
            return self.answer(([] if st == "none" else [{"context": "ci/woodpecker/push/ci", "status": st}])
                               + [{"context": "renovate/stability-days", "status": "failure"}])
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/issues", p)
        if m:
            return self.answer([{"number": 56, "body": s["dash"].get(m.group(1), "")}])
        self.answer({"message": "not found"}, 404)
    def do_POST(self):
        s, p, b = state(), urllib.parse.urlparse(self.path).path.removeprefix("/api/v1"), self.body()
        m = re.fullmatch(r"/ci/api/repos/(\d+)/pipelines/(\d+)", p)
        if m:  # the CI's restart: the build runs after all - its status on the commit from now on
            ran(f"RESTART {m.group(1)}/{m.group(2)} as {self.headers.get('Authorization')}")
            s["builds"] = {k: v for k, v in s["builds"].items() if v != "none"}
            save(s)
            return self.answer({})
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/pulls/(\d+)/merge", p)
        pr = next(pr for pr in s["prs"] if pr["repo"] == m.group(1) and pr["number"] == int(m.group(2)))
        if b.get("head_commit_id") != pr["head"]["sha"] or s.get("refuse_merge") == f"{m.group(1)}#{m.group(2)}":
            return self.answer({"message": "head moved"}, 409)
        pr["merged"], pr["merge_commit_sha"] = True, f"merge-{m.group(1)}-{m.group(2)}"
        save(s); ran(f"MERGE {m.group(1)}#{m.group(2)} at {b['head_commit_id']}" + (f" as {b['MergeTitleField']}" if b.get("MergeTitleField") else ""))
        self.answer({})
    def do_PATCH(self):
        s, p, b = state(), urllib.parse.urlparse(self.path).path.removeprefix("/api/v1"), self.body()
        m = re.fullmatch(r"/repos/schnappy/([^/]+)/issues/(\d+)", p)
        s["dash"][m.group(1)] = b["body"]
        save(s); ran(f"TICK {m.group(1)}#{m.group(2)} {'[x]' in b['body']}")
        self.answer({})
    def log_message(self, *a): pass
srv = http.server.HTTPServer(("127.0.0.1", 0), H)
open(os.path.join(W, "port.tmp"), "w").write(str(srv.server_port)); os.rename(os.path.join(W, "port.tmp"), os.path.join(W, "port"))
srv.serve_forever()
SERVER
python3 "$W/server.py" "$W" & echo $! > "$W/pid"
for _ in $(seq 50); do [ -e "$W/port" ] && break; sleep 0.1; done
[ -e "$W/port" ] || { echo "upgrade-wave: the stand-in forge did not start"; exit 1; }
mkdir "$W/bin"
# the stand-in commands: each says what it was asked (and the revisions it was handed), then does what the case tells it
cat > "$W/bin/cmd" <<'CMD'
#!/bin/bash
name=$1; shift
echo "$name $*${UPGRADE_VERIFY_REVISIONS:+ [$UPGRADE_VERIFY_REVISIONS]}" >> "$W/ran"
case $name in
  RENOVATE) python3 - <<'P'
import json, os
W = os.environ["W"]; s = json.load(open(W + "/state.json"))
s["prs"] += s.pop("renovate_opens", [])
json.dump(s, open(W + "/state.json", "w"))
P
    ;;
  PLAN) cat "$W/plan" ;;
  PIPELINE) cat "$W/pipeline" ;;
  CURRENT) n=$(cat "$W/behind" 2> /dev/null || echo 0); if [ "$n" -gt 0 ]; then echo $((n - 1)) > "$W/behind"; exit 3; fi ;;
  QUEUE) n=$(cat "$W/queue" 2> /dev/null || echo 0); [ "$n" -gt 0 ] && echo $((n - 1)) > "$W/queue"; echo "$n"; exit 0 ;;
  task)
    case "$*" in *"test:copy:unit"*) [ -z "${PROOF_MOVES:-}" ] || python3 - <<'P'
import json, os
W = os.environ["W"]; s = json.load(open(W + "/state.json"))
for pr in s["prs"]:
    if f"{pr['repo']}#{pr['number']}" == os.environ["PROOF_MOVES"]: pr["head"]["sha"] = "f" * 40
json.dump(s, open(W + "/state.json", "w"))
P
    ;; esac ;;
esac
case " $name $* ${UPGRADE_VERIFY_REVISIONS:+[$UPGRADE_VERIFY_REVISIONS]}" in *"${FAILS:-no such thing}"*) exit 1 ;; esac
exit 0
CMD
printf '#!/bin/bash\nexec "%s/bin/cmd" task "$@"\n' "$W" > "$W/bin/task"
chmod +x "$W/bin/cmd" "$W/bin/task"
W=$W PORT=$(cat "$W/port") python3 - <<'PYCHECK'
import json, os, subprocess, sys
W, PORT = os.environ["W"], os.environ["PORT"]
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f"\n    got:  {got!r}\n    want: {want!r}"))
def pr(repo, n, branch, sha):
    return {"repo": repo, "number": n, "title": f"unit {n}", "head": {"ref": branch, "sha": sha, "repo": {"full_name": "schnappy/" + repo}}}
BOX = "- [ ] <!-- approve-branch=renovate/test-wave -->update wave"
REBASE = "- [ ] <!-- rebase-branch=renovate/wave -->update wave"
PLAN = ["merge infra renovate/wave", "merge platform renovate/wave", "verify", "task --yes deploy:patroni:upgrade -- -e @/x/patroni.yml",
        "builds-ended", "task --yes deploy:mesh:restart -- -e istio_version=1.32.2"]
def fixture(plan=PLAN, builds=None, dash=True, twin=True, prs=None, queue=0, behind=0, rebase=False, pipeline="", **more):
    s = {"prs": prs if prs is not None else [pr("infra", 137, "renovate/wave", "a" * 40), pr("platform", 152, "renovate/wave", "b" * 40),
                                             pr("ops", 213, "renovate/wave", "c" * 40)],
         "builds": builds or {}, "dash": {"infra": ("intro\n" + BOX + "\nrest") if dash else "", "platform": ("open\n" + REBASE + "\nrest") if rebase else ""},
         "renovate_opens": [pr("infra", 138, "renovate/test-wave", "d" * 40)] if twin else [], **more}
    json.dump(s, open(os.path.join(W, "state.json"), "w"))
    open(os.path.join(W, "plan"), "w").write("\n".join(plan) + "\n")
    open(os.path.join(W, "queue"), "w").write(str(queue))
    open(os.path.join(W, "behind"), "w").write(str(behind))
    open(os.path.join(W, "pipeline"), "w").write(pipeline)
    for name in ("ran", "auth"):
        if os.path.exists(os.path.join(W, name)):
            os.remove(os.path.join(W, name))
def run(unit="wave", token="BOT", ci_token="CI", **env):
    e = {**os.environ, "W": W, "PATH": os.path.join(W, "bin") + ":" + os.environ["PATH"], "WAVE_API": f"http://127.0.0.1:{PORT}/api/v1",
         "WAVE_POLL": "0", "WAVE_BUILD_WAIT": "3", "RENOVATE_TOKEN": token, "WOODPECKER_API_TOKEN": ci_token,
         "WAVE_CI": f"http://127.0.0.1:{PORT}/ci", "WAVE_RUN_PIPELINE": f"{W}/bin/cmd PIPELINE {{repo}} {{sha}}",
         **{"WAVE_RUN_" + n: f"{W}/bin/cmd {n}" + (" {unit}" if n in ("PLAN", "CURRENT") else "") for n in ("RENOVATE", "VERIFY", "PLAN", "QUEUE", "CURRENT")}, **env}
    r = subprocess.run([sys.executable, "scripts/upgrade-wave.py", unit], capture_output=True, text=True, env=e, timeout=120)
    return r.returncode, r.stdout + r.stderr
def ran():
    try:
        return [l for l in raw() if not l.startswith(("CURRENT", "PIPELINE", "RESTART"))]
    except FileNotFoundError:
        return []
def raw():
    """everything asked, the mains' check too (ran() leaves it out: every wave asks it once, in one place)"""
    return [l.rstrip("\n") for l in open(os.path.join(W, "ran")) if not l.startswith("QUEUE")]
FULL = ["TICK infra#56 True", "RENOVATE ", "MERGE infra#138 at " + "d" * 40, "VERIFY  [infra=merge-infra-138]", "PLAN wave",
        "task --yes test:copy:ready", "task --yes test:copy:unit UNIT=wave", "MERGE infra#137 at " + "a" * 40, "MERGE platform#152 at " + "b" * 40,
        "VERIFY  [infra=merge-infra-137 platform=merge-platform-152]", "task --yes deploy:patroni:upgrade -- -e @/x/patroni.yml",
        "task --yes deploy:mesh:restart -- -e istio_version=1.32.2", "MERGE ops#213 at " + "c" * 40 + " as Merge pull request 'unit 213' (#213) from renovate/wave into main [CI SKIP]",
        "VERIFY  [infra=merge-infra-137 platform=merge-platform-152]", "task test:copy:inventory"]
fixture(queue=2)
rc, out = run()
check("a whole wave, in order: the test twin approved, Renovate, its merge and verify on its commit - then the plan, the copy, "
      "the proof - then production's merges at the heads read, the verify on them, each task, the ops unit, the verify, the inventory",
      (rc, ran()), (0, FULL))
check("  the builds' end waited for before the sidecars' restart: read until none runs (2 running, then 1, then none)",
      ([l.rstrip("\n") for l in open(os.path.join(W, "ran"))].count("QUEUE "), open(os.path.join(W, "queue")).read().strip()), (3, "0"))
check("  said: in production, and every step's time", ("=== WAVE wave IN PRODUCTION" in out, "WAVE times (measured here)" in out,
                                                        sum(1 for l in out.splitlines() if " min " in l and " s  " in l) >= 10), (True, True, True))
check("  the ops half merged with [CI SKIP] in its merge commit's title (the record after it is what CI judges - merged plain, "
      "main was red until the record landed), the infra and platform halves plain",
      [l.split(" as ")[1] if " as " in l else "plain" for l in ran() if l.startswith("MERGE ") and "#138" not in l],
      ["plain", "plain", "Merge pull request 'unit 213' (#213) from renovate/wave into main [CI SKIP]"])
check("  as the bot: its token on every request", set(open(os.path.join(W, "auth")).read().split("\n")) - {""}, {"token BOT"})
check("  the mains and the unit's branches judged once: after the test environment, before the plan and any build of the unit",
      ([i for i, l in enumerate(raw()) if l == "CURRENT wave"], raw()[3][:6], raw()[5]), ([4], "VERIFY", "PLAN wave"))
fixture(dash=False, twin=False, behind=1, rebase=True)
rc, out = run()
check("a unit's branch behind production's main: its rebase ticked where a dashboard offers it, Renovate run, asked again - then the wave",
      (rc, raw()[:4], ran()[2:]), (0, ["CURRENT wave", "TICK platform#56 True", "RENOVATE ", "CURRENT wave"], FULL[4:]))
fixture(dash=False, twin=False, behind=2, rebase=True)
rc, out = run()
check("  still behind after Renovate's run: stopped there, said - no build read, no plan, no copy",
      (rc, "still behind production's main after Renovate's run" in out, raw()),
      (1, True, ["CURRENT wave", "TICK platform#56 True", "RENOVATE ", "CURRENT wave"]))
fixture(dash=False, twin=False, behind=1)
rc, out = run()
check("  behind and no dashboard offers the rebase: stopped, said - Renovate not run",
      (rc, "no dashboard offers its rebase" in out, raw()), (1, True, ["CURRENT wave"]))
fixture(dash=False, twin=False)
rc, out = run(FAILS="CURRENT")
check("  a main that cannot be brought to production's: stopped, said", (rc, "holding it failed (exit 1)" in out, raw()), (1, True, ["CURRENT wave"]))
fixture(dash=False, twin=False)
rc, out = run()
check("a wave with no test twin: said, production as before", (rc, "nothing for the test environment" in out, ran()), (0, True, FULL[4:]))
fixture(dash=False, twin=False, prs=[pr("infra", 138, "renovate/test-wave", "d" * 40), pr("infra", 137, "renovate/wave", "a" * 40)],
        plan=["merge infra renovate/wave", "verify"])
rc, out = run()
check("a test twin already open (approved before): no tick, no Renovate - merged and verified first; a repo the unit does not touch: none",
      (rc, ran()), (0, ["MERGE infra#138 at " + "d" * 40, "VERIFY  [infra=merge-infra-138]", "PLAN wave", "task --yes test:copy:ready",
                        "task --yes test:copy:unit UNIT=wave", "MERGE infra#137 at " + "a" * 40, "VERIFY  [infra=merge-infra-137]",
                        "VERIFY  [infra=merge-infra-137]", "task test:copy:inventory"]))
fixture(builds={"d" * 40: "failure"})
rc, out = run()
check("the test twin's build red: stopped there, said - nothing of production read or run", (rc, "STOPPED: the build of infra#138 (renovate/test-wave) is red at" in out, ran()),
      (1, True, ["TICK infra#56 True", "RENOVATE "]))
fixture(builds={"b" * 40: "failure"})
rc, out = run()
check("a build of the unit red: stopped before the plan and the copy - only the test environment moved",
      (rc, "STOPPED: the build of platform#152 (renovate/wave) is red at" in out, ran()), (1, True, FULL[:4]))
fixture(builds={"a" * 40: "pending"})
rc, out = run()
check("a build that never ends: stopped when its wait is up, said", (rc, "did not end (pending" in out, ran()), (1, True, FULL[:4]))
SILENT = '5|7|error|[{"type":"generic","message":"could not load config from forge: forge did not answer within 30s (tried 3 times)"}]'
ci = lambda: [l for l in raw() if l.startswith(("PIPELINE", "RESTART"))]
fixture(dash=False, twin=False, builds={"a" * 40: "none"}, pipeline=SILENT)
rc, out = run()
check("a build that errored before it ran, the forge not answering the CI: the CI's record of that commit read, the build restarted"
      " through the CI's API as its token - once - then waited for like any build; the wave as ever",
      (rc, ci(), ran()), (0, ["PIPELINE infra " + "a" * 40, "RESTART 5/7 as Bearer CI"], FULL[4:]))
fixture(dash=False, twin=False, builds={"a" * 40: "none"}, pipeline='5|7|error|[{"type":"linter","message":"steps: a step needs an image"}]')
rc, out = run()
check("  errored for another reason (its own configuration): stopped, said with the CI's words - nothing restarted",
      (rc, "errored before it ran (build 7)" in out and "a step needs an image" in out, [l for l in ci() if l.startswith("RESTART")]), (1, True, []))
fixture(dash=False, twin=False, builds={"a" * 40: "none"}, pipeline=SILENT)
rc, out = run(ci_token="")
check("  no CI token: stopped, said - nothing requested of the CI", (rc, "WOODPECKER_API_TOKEN is empty" in out, [l for l in ci() if l.startswith("RESTART")]), (1, True, []))
fixture(dash=False, twin=False, builds={"a" * 40: "none"}, pipeline="5|7|pending|")
rc, out = run()
check("  a build merely not started yet (the CI has it pending): waited for, nothing restarted",
      (rc, "did not end (none" in out, [l for l in ci() if l.startswith("RESTART")]), (1, True, []))
KUBEADM = "task --yes deploy:kubeadm:upgrade -- -e k8s_upgrade_to=1.38.0"
fixture(dash=False, twin=False, plan=PLAN[:3] + [KUBEADM])
rc, out = run()
check("Kubernetes' own upgrade in the plan: run in its place like any task - no unit set aside for a run by hand",
      (rc, ran()), (0, FULL[4:10] + [KUBEADM] + FULL[12:]))
for bad, why in ((PLAN[:3] + ["echo a-step-nobody-knows"], "a plan line this does not know"),
                 (["REFUSED: no production twin known for the proof step: x"], "REFUSED: no production twin"),
                 (["merge infra renovate/other", "verify"], "merges what no open pull request holds"), ([], "plan is empty")):
    fixture(plan=bad)
    rc, out = run()
    check(f"the plan judged whole before the proof - {why}: refused, the copy not started, nothing of production merged",
          (rc, why in out, ran()), (1, True, FULL[:5]))
fixture()
rc, out = run(FAILS="test:copy:unit")
check("the proof fails: stopped, nothing merged", (rc, "the unit proven on the copy failed" in out, ran()), (1, True, FULL[:7]))
fixture()
rc, out = run(PROOF_MOVES="platform#152")
check("a head moved since its proof: refused, nothing merged", (rc, "platform#152 (renovate/wave) moved since its proof" in out, ran()), (1, True, FULL[:7]))
fixture()
rc, out = run(FAILS="deploy:patroni:upgrade")
check("a production task fails: stopped there - nothing after it, its times still printed",
      (rc, "deploy:patroni:upgrade failed" in out, "WAVE times" in out, ran()), (1, True, True, FULL[:11]))
fixture()
rc, out = run(FAILS="[infra=merge-infra-137")
check("the verify of production's merges fails: no task run", (rc, ran()), (1, FULL[:10]))
fixture(refuse_merge="platform#152")
rc, out = run()
check("a merge the forge refuses: stopped, said", (rc, "the merge of platform#152 (renovate/wave) was refused (HTTP 409)" in out, ran()), (1, True, FULL[:8]))
fixture()
rc, out = run(token="")
check("no bot token: refused, nothing requested", (rc, "RENOVATE_TOKEN is empty" in out, ran(), os.path.exists(os.path.join(W, "auth"))), (2, True, [], False))
rc, out = run(unit="test-wave")
check("a test unit named: usage - the twin is run by the wave itself", (rc, ran()), (2, []))
fixture(prs=[], dash=False, twin=False)
rc, out = run()
check("no pull request of the unit anywhere: stopped, said", (rc, "no open pull request from renovate/wave" in out), (1, True))
# wave-current.sh against real repositories: an origin, its clone as the local checkout, a unit's branch
G = os.path.join(W, "git"); os.makedirs(G)
def git(where, *a):
    return subprocess.run(["git", "-C", where, "-c", "user.name=t", "-c", "user.email=t@example.com", *a], capture_output=True, text=True, check=True).stdout.strip()
def commit(where, name):
    open(os.path.join(where, name), "w").write(name); git(where, "add", name); git(where, "commit", "-q", "-m", name)
def wave_current():
    r = subprocess.run(["bash", "scripts/wave-current.sh", "wave"], capture_output=True, text=True,
                       env={**os.environ, "WAVE_REPOS": os.path.join(G, "infra"), "COPY_BUILT_FILE": os.path.join(G, "none"), "COPY_CD_FILE": os.path.join(G, "none")})
    return r.returncode, r.stdout + r.stderr
subprocess.run(["git", "init", "-q", "-b", "main", os.path.join(G, "up")], check=True)
up, local = os.path.join(G, "up"), os.path.join(G, "infra")
commit(up, "one")
subprocess.run(["git", "clone", "-q", up, local], check=True)
commit(up, "two")
rc, out = wave_current()
check("wave-current.sh: a local main behind production's fast-forwarded, no branch of the unit: 0", (rc, git(local, "rev-parse", "main")), (0, git(up, "rev-parse", "main")))
git(up, "checkout", "-q", "-b", "renovate/wave"); commit(up, "unit"); git(up, "checkout", "-q", "main"); commit(up, "three")
rc, out = wave_current()
check("wave-current.sh: the unit's branch cut from an older main: 3, said", (rc, "rebase it on origin/main first" in out), (3, True))
git(up, "checkout", "-q", "renovate/wave"); git(up, "rebase", "-q", "main"); git(up, "checkout", "-q", "main")
rc, out = wave_current()
check("wave-current.sh: the same branch rebased on production's main: 0", (rc, "contains origin/main" in out), (0, True))
git(local, "checkout", "-q", "-b", "other")
rc, out = wave_current()
check("wave-current.sh: a repository not on main: 1, said - no other branch brought forward", (rc, "main is not checked out" in out), (1, True))
print("upgrade-wave: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYCHECK
