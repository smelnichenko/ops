#!/usr/bin/env bash
# Integration test of the factory's onboarding (ops plan 139: setup-factory.yml, the role factory_project) on a
# throw-away VM with a Forgejo and a Paca of its own (compose.yml): a test project is put onto the factory - every object
# on both made, its keys written into a .env of the test's -, a second run changes nothing, each manual change is
# corrected, a key missing from .env is issued again, check mode on a new project changes nothing, a second project is
# set up beside it, and both, marked absent, are taken off by the same run, nothing of them left on either. The board
# has, before the first run, a project of its own whose agent holds the handle builder, as the trial's did. The boxes are agent-box's test
# (tests/agent-box, task test:agent-box); here the plays run with --tags factory. On success the VM is destroyed; on
# failure it is kept for inspection (`vagrant destroy -f` in this directory removes it).
set -euo pipefail
cd "$(dirname "$0")"
ops=$(cd ../../.. && pwd)
out=$(mktemp)
ctl=$(mktemp -d)
trap 'rm -rf "$out" "$ctl"' EXIT

say() { printf '== %s\n' "$*"; }
die() { printf 'FAILED: %s\n' "$*" >&2; [ -s "$out" ] && grep -vE '^[[:space:]]+from /' "$out" | tail -30 >&2; exit 1; }
guest() { ssh -F vm.ssh -o LogLevel=ERROR factory-test "$@"; }
# A JSON answer's value at a Python expression over `d` (the parsed answer), from stdin.
jget() { python3 -I -c "import json,sys; d=json.load(sys.stdin); print($1)"; }

# The test's keys: the Forgejo admin and the four accounts' tokens come from the test's Forgejo; the Claude account's
# and the memory's are stand-ins (the boxes are not set up here).
admin_user=factory-admin
admin_password=factory-test-admin-password
export AGENT_BOX_CLAUDE_OAUTH_TOKEN=stand-in AGENT_BOX_AGENTMEMORY_SECRET=stand-in
export FORGEJO_ADMIN_USER=$admin_user FORGEJO_ADMIN_PASSWORD=$admin_password

say "start the VM, with Docker"
vagrant up --provider libvirt >"$out" 2>&1 || die "vagrant up"
vagrant ssh-config >vm.ssh
guest 'sudo sh -s' <machine-docker.sh >"$out" 2>&1 || die "installing Docker on the VM"
ip=$(guest "hostname -I | cut -d' ' -f1")
forgejo="http://$ip:3000"
paca="http://$ip:8080"

say "the test's Forgejo and Paca: git.test over HTTPS with a CA of the test's, which Paca trusts"
mkdir "$ctl/certs"
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -subj /CN=factory-test-ca -keyout "$ctl/certs/ca.key" \
  -out "$ctl/certs/ca.crt" >"$out" 2>&1 || die "the test CA"
openssl req -newkey rsa:2048 -nodes -subj /CN=git.test -addext subjectAltName=DNS:git.test -keyout "$ctl/certs/git.key" \
  -out "$ctl/certs/git.csr" >"$out" 2>&1 || die "git.test's key"
printf 'subjectAltName=DNS:git.test\n' >"$ctl/certs/ext"
openssl x509 -req -in "$ctl/certs/git.csr" -CA "$ctl/certs/ca.crt" -CAkey "$ctl/certs/ca.key" -CAcreateserial -days 2 \
  -extfile "$ctl/certs/ext" -out "$ctl/certs/git.crt" >"$out" 2>&1 || die "git.test's certificate"
guest 'sudo mkdir -p /srv/factory/certs'
for f in compose.yml Caddyfile; do guest "sudo tee /srv/factory/$f >/dev/null" <"$f"; done
for f in git.crt git.key ca.crt; do guest "sudo tee /srv/factory/certs/$f >/dev/null" <"$ctl/certs/$f"; done
# Paca's trust: the system's CAs (it fetches the plugin from GitHub) and the test's
guest 'sudo sh -c "cat /etc/ssl/certs/ca-certificates.crt /srv/factory/certs/ca.crt >/srv/factory/certs/bundle.crt && chmod 644 /srv/factory/certs/*"'
guest 'cd /srv/factory && sudo docker compose up -d --wait' >"$out" 2>&1 || die "the containers"

say "Forgejo: its admin, the factory's four accounts with their tokens, the project's repository"
fj() { guest "cd /srv/factory && sudo docker compose exec -T -u git forgejo forgejo $*"; }
fj admin user create --admin --username "$admin_user" --password "$admin_password" --email a@t.test \
  --must-change-password=false >"$out" 2>&1 || die "Forgejo's admin"
api() { curl -sS -u "$admin_user:$admin_password" -H 'Content-Type: application/json' "$@"; }
for u in factory-bot factory-review factory-spec factory-intake; do
  api -o /dev/null -X POST "$forgejo/api/v1/admin/users" \
    -d "{\"username\":\"$u\",\"email\":\"$u@t.test\",\"password\":\"p-$u-pw1\",\"must_change_password\":false}" || die "the account $u"
  t=$(curl -sS -u "$u:p-$u-pw1" -H 'Content-Type: application/json' -X POST "$forgejo/api/v1/users/$u/tokens" \
    -d '{"name":"factory","scopes":["write:repository","write:issue","read:user"]}' | jget "d['sha1']") || die "the token of $u"
  v=$(printf '%s' "$u" | sed 's/factory-//; s/bot/BOT/; s/review/REVIEW/; s/spec/SPEC/; s/intake/INTAKE/')
  export "FACTORY_${v}_TOKEN=$t"
done
api -o /dev/null -X POST "$forgejo/api/v1/orgs" -d '{"username":"schnappy"}' || die "the organisation"
for repo in demo demo2; do
  api -o /dev/null -X POST "$forgejo/api/v1/orgs/schnappy/repos" -d "{\"name\":\"$repo\",\"auto_init\":true,\"default_branch\":\"main\"}" \
    || die "the repository $repo"
done

# Paca: signed in as its admin, for the checks (the test's Paca has no plugin: the run installs it)
jar="$ctl/paca.jar"
curl -sS -c "$jar" -o /dev/null -H 'Content-Type: application/json' -X POST "$paca/api/v1/auth/login" \
  -d '{"username":"admin","password":"factory-test-admin"}' || die "signing in to the test's Paca"
pc() { curl -sS -b "$jar" -H 'Content-Type: application/json' "$@"; }
# A board project set up by hand before the mechanism, as the trial was: its agent holds the handle builder, which
# Paca keeps unique across the board.
old=$(pc -X POST "$paca/api/v1/projects" -d '{"name":"old-trial","task_id_prefix":"OLD"}' | jget "d['data']['id']") || die "the old project"
pc -o /dev/null -X POST "$paca/api/v1/projects/$old/agents/" -d '{"name":"Builder","handle":"builder","agent_type":"acp","acp_provider":"claude-code"}' \
  || die "the old project's agent"

# The plays, from this machine: the board and the git server over HTTP at the VM's address; the plugin reaches
# git.test, and Forgejo reaches the board at the API's name. The project is the test's; .env is the test's.
env="$ctl/env"
printf 'OTHER=keep\n' >"$env"
chmod 600 "$env"
cat >"$ctl/vars.json" <<EOF
{"factory_paca_url": "$paca", "factory_forgejo_url": "$forgejo", "factory_forgejo_host": "git.test",
 "factory_paca_webhook_url": "http://api:8080", "factory_paca_admin_password": "factory-test-admin",
 "factory_env_file": "$env",
 "factory_projects": [{"name": "demo", "repository": "schnappy/demo", "board": "demo", "prefix": "DEMO",
   "description": "The factory's test project.", "intake_authors": ["renovate-bot", "sm"]}]}
EOF
play() { ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" ANSIBLE_FORCE_COLOR=0 "$ops/deploy/ansible/venv/bin/ansible-playbook" \
  -i localhost, -e "@$ctl/vars.json" "$@" >"$out" 2>&1; }
setup() { play "$ops/deploy/ansible/playbooks/setup-factory.yml" --tags factory "$@"; }
board() { curl -sS -b "$jar" "$paca/api/v1/$1"; }
envval() { sed -n "s/^$1=//p" "$env"; }

say "the project onto the factory: every object made, its keys written into .env"
setup || die "the run"
[ "$(board plugins | jget "[(p['enabled'], 'git.test' in p['manifest']['backend']['allowedOutboundDomains']) for p in d['data']['plugins'] if p['name']=='com.paca.gitea']")" = \
  "[(True, True)]" ] || die "the plugin is not installed from the marketplace, enabled, with git.test among its hosts"
pid=$(board "projects?page_size=100" | jget "[p['id'] for p in d['data']['items'] if p['name']=='demo'][0]") || die "no board project demo"
[ "$(board "projects/$pid/" | jget "d['data']['task_id_prefix']")" = DEMO ] || die "the card prefix"
[ "$(board "projects/$pid/task-statuses/" | jget "[s['name'] for s in d['data']['items']]")" = \
  "['Refinement', 'Backlog', 'Todo', 'In Progress', 'Done']" ] || die "the statuses"
[ "$(board "projects/$pid/agents/" | jget "sorted((a['handle'],a['acp_model'],a['acp_effort'],a['timeout_minutes']) for a in d['data']['items'])")" = \
  "[('demo-builder', 'claude-opus-5-5', 'high', 120), ('demo-intake', 'claude-opus-5-5', 'high', 120), ('demo-reviewer', 'claude-opus-5-5', 'high', 120), ('demo-spec', 'claude-opus-5-5', 'high', 120)]" ] \
  || die "the agents and their settings"
[ "$(board "projects/$pid/members/" | jget "sorted((m['username'],[r['name'] for r in m['roles']]) for m in d['data']['items'] if m['member_type']=='agent')")" = \
  "[('demo-builder', ['Editor']), ('demo-intake', ['Editor']), ('demo-reviewer', ['Editor']), ('demo-spec', ['Editor'])]" ] || die "the agents as Editors"
[ "$(board "projects/$pid/git/repositories/" | jget "[(r['full_path'], r['identity_handle']) for r in d['data']]")" = \
  "[('schnappy/demo', 'factory-bot')]" ] || die "the repository linked through factory-bot"
[ "$(board "projects/$pid/git/settings" | jget "d['data']['min_actor_permission']")" = write ] || die "the git settings"
intake=$(envval FACTORY_DEMO_INTAKE_AGENT_ID)
[ "$(board "projects/$pid/agents/$intake/git/triggers" | jget "[(t['enabled'],t['config']) for t in d['data'] if t['kind']=='auto_review'][0]")" = \
  "(True, {'authors': ['renovate-bot', 'sm'], 'branches': []})" ] || die "Intake's trigger"
[ "$(board "projects/$pid/automations/" | jget "sorted((a['name'][:24],a['status']) for a in d['data']['items'])" | grep -o active | wc -l)" = 5 ] \
  || die "five active automations"
done_id=$(board "projects/$pid/task-statuses/" | jget "[s['id'] for s in d['data']['items'] if s['name']=='Done'][0]")
spec_member=$(board "projects/$pid/agents/" | jget "[a['member_id'] for a in d['data']['items'] if a['handle']=='demo-spec'][0]")
chain=$(board "projects/$pid/automations/" | jget "[a['id'] for a in d['data']['items'] if a['name'].startswith('A finished card')][0]")
board "projects/$pid/automations/$chain" | grep -qF "$done_id" || die "the chain's trigger does not name the project's Done"
board "projects/$pid/automations/$chain" | grep -qF "$spec_member" || die "the chain does not hand the card to the project's Spec"
perms=$(for u in factory-bot factory-review factory-spec factory-intake; do api "$forgejo/api/v1/repos/schnappy/demo/collaborators/$u/permission" | jget "d['permission']"; done | tr '\n' ' ')
[ "$perms" = "admin read write write " ] || die "the accounts' rights on the repository: $perms"
api "$forgejo/api/v1/repos/schnappy/demo/labels" | jget "[l['name'] for l in d]" | grep -qF "paca:intake" || die "the label"
api "$forgejo/api/v1/repos/schnappy/demo/hooks" | jget "[h['config']['url'] for h in d]" | grep -qF "http://api:8080/api/v1/git/webhooks/" \
  || die "Paca's webhook on the repository"
for r in BUILDER REVIEWER SPEC INTAKE; do
  for k in AGENT_ID PACA_KEY BRIDGE_TOKEN; do [ -n "$(envval "FACTORY_DEMO_${r}_$k")" ] || die ".env lacks FACTORY_DEMO_${r}_$k"; done
done
[ "$(envval FACTORY_DEMO_PROJECT_ID)" = "$pid" ] || die ".env lacks the project's id"
[ "$(envval OTHER)" = keep ] || die "the run changed another line of .env"
[ "$(stat -c %a "$env")" = 600 ] || die ".env is not 0600 after the run"
grep -qF "$(envval FACTORY_DEMO_BUILDER_PACA_KEY)" "$out" && die "a key is in the run's output"
[ "$(curl -s -o /dev/null -w '%{http_code}' -H "X-API-Key: $(envval FACTORY_DEMO_BUILDER_PACA_KEY)" "$paca/api/v1/agents/me/projects")" = 200 ] \
  || die "the Builder's key is not taken by the board"

say "a second run: no change"
setup || die "the second run"
grep -q "changed=0 " "$out" || die "the second run changed something"

say "a manual change on each side: corrected, the rest left as it is"
builder=$(envval FACTORY_DEMO_BUILDER_AGENT_ID)
pc -o /dev/null -X PATCH "$paca/api/v1/projects/$pid/agents/$builder" -d '{"timeout_minutes":30}'
review=$(board "projects/$pid/automations/" | jget "[a['id'] for a in d['data']['items'] if a['name'].startswith('A review decides')][0]")
node=$(board "projects/$pid/automations/$review" | jget "[n['id'] for n in d['data']['nodes'] if n['type']=='git.merge_pr'][0]")
pc -o /dev/null -X PATCH "$paca/api/v1/projects/$pid/automations/$review/nodes/$node" -d '{"config":{"merge_method":"squash"}}'
api -o /dev/null -X DELETE "$forgejo/api/v1/repos/schnappy/demo/collaborators/factory-review"
key_before=$(envval FACTORY_DEMO_BUILDER_PACA_KEY)
setup || die "the run after the changes"
[ "$(board "projects/$pid/agents/$builder" | jget "d['data']['timeout_minutes']")" = 120 ] || die "the agent's session limit is not corrected"
[ "$(board "projects/$pid/automations/" | jget "[a['id'] for a in d['data']['items'] if a['name'].startswith('A review decides')][0]")" != "$review" ] \
  || die "the changed automation was not made again"
board "projects/$pid/automations/" | jget "[a['id'] for a in d['data']['items'] if a['name'].startswith('A review decides')][0]" \
  | { read -r id; board "projects/$pid/automations/$id" | grep -qF '"merge_method":"merge"'; } || die "the merge method is not corrected"
[ "$(api "$forgejo/api/v1/repos/schnappy/demo/collaborators/factory-review/permission" | jget "d['permission']")" = read ] \
  || die "the Reviewer's right is not restored"
[ "$(envval FACTORY_DEMO_BUILDER_PACA_KEY)" = "$key_before" ] || die "a key was issued again without a reason"
setup || die "the run after the corrections"
grep -q "changed=0 " "$out" || die "the run after the corrections changed something"

say "a key missing from .env: issued again, the one before it ended"
old_key=$(envval FACTORY_DEMO_SPEC_PACA_KEY)
sed -i '/^FACTORY_DEMO_SPEC_PACA_KEY=/d' "$env"
setup || die "the run without the key"
new_key=$(envval FACTORY_DEMO_SPEC_PACA_KEY)
[ -n "$new_key" ] && [ "$new_key" != "$old_key" ] || die "the key was not issued again"
[ "$(curl -s -o /dev/null -w '%{http_code}' -H "X-API-Key: $new_key" "$paca/api/v1/agents/me/projects")" = 200 ] || die "the new key is not taken"
[ "$(curl -s -o /dev/null -w '%{http_code}' -H "X-API-Key: $old_key" "$paca/api/v1/agents/me/projects")" = 401 ] || die "the old key still works"

say "the factory's pause on the board: the switch on, a second pause changes nothing, then off"
pause() { play "$ops/deploy/ansible/playbooks/factory-pause.yml" -e "factory_pause=$1"; }
switch() { board "projects/$pid/git/settings" | jget "d['data']['paused']"; }
pause true || die "the pause"
[ "$(switch)" = True ] || die "the pause did not turn the board's switch on"
pause true || die "a second pause"
grep -q "changed=0 " "$out" || die "a second pause changed something"
pause false || die "the resume"
[ "$(switch)" = False ] || die "the resume did not turn the board's switch off"

say "check mode on a second project: reports what it would make, makes nothing"
python3 -I - "$ctl/vars.json" <<'PY'
import json, sys
p = sys.argv[1]; v = json.load(open(p))
v['factory_projects'].append({'name': 'demo2', 'repository': 'schnappy/demo', 'board': 'demo2', 'prefix': 'DEMOB',
                              'description': 'A second test project.', 'intake_authors': ['sm']})
json.dump(v, open(p + '.2', 'w'))
PY
cp "$env" "$ctl/env.before"
ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" ANSIBLE_FORCE_COLOR=0 "$ops/deploy/ansible/venv/bin/ansible-playbook" -i localhost, \
  -e "@$ctl/vars.json.2" "$ops/deploy/ansible/playbooks/setup-factory.yml" --tags factory --check >"$out" 2>&1 || die "check mode"
grep -q "demo2: the board project demo2 would be made" "$out" || die "check mode does not say what it would make"
board "projects?page_size=100" | jget "[p['name'] for p in d['data']['items']]" | grep -q demo2 && die "check mode made the project"
cmp -s "$env" "$ctl/env.before" || die "check mode changed .env"

say "a second project on the factory beside the first: agents, keys and repository of its own"
python3 -I - "$ctl/vars.json" <<'PY'
import json, sys
p = sys.argv[1]; v = json.load(open(p))
v['factory_projects'].append({'name': 'demo2', 'repository': 'schnappy/demo2', 'board': 'demo2', 'prefix': 'DEMOB',
                              'description': 'A second test project.', 'intake_authors': ['sm']})
json.dump(v, open(p + '.two', 'w'))
PY
two() { ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" ANSIBLE_FORCE_COLOR=0 "$ops/deploy/ansible/venv/bin/ansible-playbook" -i localhost, \
  -e "@$ctl/vars.json.two" "$ops/deploy/ansible/playbooks/setup-factory.yml" --tags factory >"$out" 2>&1; }
two || die "the run with two projects"
pid2=$(board "projects?page_size=100" | jget "[p['id'] for p in d['data']['items'] if p['name']=='demo2'][0]") || die "no board project demo2"
[ "$(board "projects/$pid2/agents/" | jget "sorted(a['handle'] for a in d['data']['items'])")" = \
  "['demo2-builder', 'demo2-intake', 'demo2-reviewer', 'demo2-spec']" ] || die "the second project's agents"
[ "$(board "projects/$pid2/git/repositories/" | jget "[r['full_path'] for r in d['data']]")" = "['schnappy/demo2']" ] \
  || die "the second project's repository"
[ -n "$(envval FACTORY_DEMO2_BUILDER_PACA_KEY)" ] && [ "$(envval FACTORY_DEMO2_PROJECT_ID)" = "$pid2" ] || die ".env lacks the second project's keys"
[ "$(board "projects/$pid/agents/" | jget "len(d['data']['items'])")" = 4 ] || die "the first project's agents changed"
two || die "the second run with two projects"
grep -q "changed=0 " "$out" || die "the second run with two projects changed something"

say "the project marked absent: the same run takes it off - nothing of it left on either, its repository archived"
# and a second entry marked absent, set up before the mechanism as the trial was: a key of its own name in .env
printf 'LEGACY_KEY=gone\n' >>"$env"
python3 -I - "$ctl/vars.json" <<'PY'
import json, sys
p = sys.argv[1]; v = json.load(open(p))
demo = v['factory_projects'][0]
demo.update({'state': 'absent', 'archive_repository': True})
v['factory_projects'] = [demo, {'name': 'demo2', 'state': 'absent', 'repository': 'schnappy/demo2', 'board': 'demo2'},
                         {'name': 'legacy', 'state': 'absent', 'repository': 'schnappy/demo', 'board': 'old-trial',
                          'env_names': ['LEGACY_KEY'], 'boxes': ['old-agent']}]
json.dump(v, open(p + '.absent', 'w'))
PY
takeoff() { ANSIBLE_CONFIG="$ops/deploy/ansible/ansible.cfg" ANSIBLE_FORCE_COLOR=0 "$ops/deploy/ansible/venv/bin/ansible-playbook" -i localhost, \
  -e "@$ctl/vars.json.absent" "$ops/deploy/ansible/playbooks/setup-factory.yml" --tags factory >"$out" 2>&1; }
takeoff || die "the run that takes the project off"
board "projects?page_size=100" | jget "[p['name'] for p in d['data']['items']]" | grep -q -E "'(demo|demo2|old-trial)'" \
  && die "a board project is left"
grep -q '^FACTORY_DEMO2_' "$env" && die ".env keeps the second project's keys"
[ "$(api "$forgejo/api/v1/repos/schnappy/demo2/collaborators" | jget "[c['login'] for c in d]")" = "[]" ] || die "an account's right on demo2 is left"
[ "$(api "$forgejo/api/v1/repos/schnappy/demo2" | jget "d['archived']")" = False ] || die "demo2 was archived without its entry saying so"
api "$forgejo/api/v1/repos/schnappy/demo/hooks" | jget "[h['config']['url'] for h in d]" | grep -q webhooks && die "Paca's webhook is left"
[ "$(api "$forgejo/api/v1/repos/schnappy/demo/collaborators" | jget "[c['login'] for c in d]")" = "[]" ] || die "an account's right is left"
grep -q '^FACTORY_DEMO_' "$env" && die ".env keeps the project's keys"
grep -q '^LEGACY_KEY=' "$env" && die ".env keeps the key the absent entry names"
[ "$(envval OTHER)" = keep ] || die "the run changed another line of .env"
[ "$(api "$forgejo/api/v1/repos/schnappy/demo" | jget "(d['full_name'], d['archived'])")" = "('schnappy/demo', True)" ] \
  || die "the repository is not there, archived"
takeoff || die "a second run with the project absent"
grep -q "changed=0 " "$out" || die "a second run with the project absent changed something"

say "passed: destroying the VM"
vagrant destroy -f >/dev/null 2>&1
rm -f vm.ssh
