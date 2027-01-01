# Claude Code's user settings (~/.claude/settings.json) with agentmemory's hooks for the box: read on stdin of jq as its
# input, written by tasks/tools.yml when the result differs.
#
#   $dir       where the hooks are installed in the container (the copy of agentmemory's plugin/: hooks/hooks.json, the
#              manifest of its Claude Code hooks, and scripts/)
#   $url       the box's agentmemory server; empty: the box has none, and its hooks are taken out
#   $agent     the box's agent name
#   $manifest  the manifest, slurped (--slurpfile); not read when $url is empty
#
# A hook of ours is one whose command names a path under agent-box/agentmemory-hooks/: those are replaced, every other
# hook and every other setting is kept as it is. Each hook of the manifest becomes one command line with the server's
# address and the agent's name in its own environment, so that no other program of the session sees them:
#   AGENTMEMORY_URL='https://...' AGENT_ID='builder' node '<dir>/scripts/session-start.mjs'
def ours: (.command // "") | contains("agent-box/agentmemory-hooks/");

# An event's list without our hooks; an entry left with no hook is dropped.
def strip:
  if type != "array" then .
  else map(
    if type == "object" and ((.hooks | type) == "array") then
      (.hooks | map(select(ours | not))) as $kept
      | if ($kept | length) == (.hooks | length) then .
        elif ($kept | length) == 0 then empty
        else .hooks = $kept end
    else . end)
  end;

# The events as they are without ours; an event that held nothing but ours is dropped.
def kept:
  (.hooks // {})
  | with_entries(
      (.value | strip) as $now
      | if (.value | type) == "array" and (.value | length) > 0 and ($now | length) == 0 then empty
        else .value = $now end);

# The manifest's script of a hook: the path it gives node, under ${CLAUDE_PLUGIN_ROOT}.
def script:
  ((.args // []) + [.command // ""])
  | map(select(test("\\$\\{CLAUDE_PLUGIN_ROOT\\}")))
  | first
  | capture("\\$\\{CLAUDE_PLUGIN_ROOT\\}(?<path>/[A-Za-z0-9_./-]+\\.mjs)")
  | .path;

def wanted:
  if $url == "" then {}
  else
    ($manifest[0].hooks // {})
    | with_entries(.value |= map(.hooks |= map(
        (script) as $path
        | del(.args)
        | .type = "command"
        | .command = "AGENTMEMORY_URL=\($url | @sh) AGENT_ID=\($agent | @sh) node \($dir + $path | @sh)")))
  end;

kept as $kept
| (reduce (wanted | to_entries[]) as $event ($kept; .[$event.key] = ((.[$event.key] // []) + $event.value))) as $hooks
| if ($hooks | length) == 0 then del(.hooks) else .hooks = $hooks end
