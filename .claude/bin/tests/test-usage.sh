#!/usr/bin/env bash
# Tests for the usage alert (usage-watch, the status line command, and usage-telegram, its sender). No network: Telegram
# is a stand-in on loopback that logs each request and answers as its mode file says; the state, the settings file and
# the home directory are scratch ones.
#
#   .claude/bin/tests/test-usage.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
scratch=$(mktemp -d "${TMPDIR:-/home/sm/scratch}/usage.XXXXXX")
pids=()
cleanup() {
    for p in "${pids[@]}"; do kill "$p" 2>/dev/null; done
    rm -rf "$scratch"
}
trap cleanup EXIT
fails=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1: $2"; fails=$((fails + 1)); }
check() { local name=$1; shift; if "$@"; then pass "$name"; else fail "$name" "${why:-}"; fi; }

# --- the stand-in for Telegram's Bot API ------------------------------------------------------------------------------
mkdir -p "$scratch/tg" "$scratch/home"
cat > "$scratch/tg/serve.py" <<'EOF'
import http.server, json, pathlib, sys
root = pathlib.Path(sys.argv[1])
answers = {'ok': (200, '{"ok":true,"result":{"message_id":1}}'),
           'refuse': (400, '{"ok":false,"error_code":400,"description":"Bad Request: chat not found"}'),
           'garbage': (502, '<html>bad gateway</html>')}
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get('Content-Length', 0))).decode()
        with (root / 'requests').open('a') as f:
            f.write(json.dumps({'path': self.path, 'type': self.headers.get('Content-Type'), 'body': json.loads(body)}) + '\n')
        code, out = answers[(root / 'mode').read_text().strip()]
        self.send_response(code); self.send_header('Content-Type', 'application/json'); self.end_headers(); self.wfile.write(out.encode())
    def log_message(self, *a):
        pass
s = http.server.HTTPServer(('127.0.0.1', 0), H)
(root / 'port').write_text(str(s.server_port))
s.serve_forever()
EOF
mode() { printf '%s\n' "$1" > "$scratch/tg/mode"; }
mode ok
: > "$scratch/tg/requests"
python3 -I "$scratch/tg/serve.py" "$scratch/tg" & pids+=($!)
for _ in $(seq 50); do [[ -s $scratch/tg/port ]] && break; sleep 0.1; done
export USAGE_TELEGRAM_API="http://127.0.0.1:$(cat "$scratch/tg/port")"
export USAGE_TELEGRAM_CONF="$scratch/telegram.env"
token='1234567:AAfake_token-for-the-test'
conf() { printf 'TELEGRAM_BOT_TOKEN=%s\nTELEGRAM_CHAT=%s\n' "$token" "${1:-4242}" > "$USAGE_TELEGRAM_CONF"; }
conf
requests() { wc -l < "$scratch/tg/requests"; }
last() { tail -n 1 "$scratch/tg/requests" | jq -r "$1"; }

# --- usage-telegram ---------------------------------------------------------------------------------------------------
tg() { HOME="$scratch/home" "$here/usage-telegram" "$@"; }

out=$(tg "hello there" 2>&1); rc=$?
why="rc=$rc: $out; $(tail -n 1 "$scratch/tg/requests")"
check "a message is posted to the bot's sendMessage with the chat and the text" \
    eval '[[ $rc == 0 && $out == sent && $(requests) == 1 && $(last .path) == "/bot$token/sendMessage" && $(last .body.chat_id) == 4242 && $(last .body.text) == "hello there" && $(last .type) == application/json ]]'

# quotes, a newline and a percent sign in the text arrive as they were written (the body is JSON, never a shell string)
text=$'a "quoted" line\nand 95% of \'it\''
out=$(tg "$text" 2>&1); rc=$?
why="rc=$rc: $out"
check "a text with quotes, a newline and a percent sign arrives whole" eval '[[ $rc == 0 && $(last .body.text) == "$text" ]]'

# a channel is named by @name, a chat by its id: both go as chat_id; quotes around a value in the file are not part of it
printf 'TELEGRAM_BOT_TOKEN="%s"\n  TELEGRAM_CHAT = "@some_channel"  \n' "$token" > "$USAGE_TELEGRAM_CONF"
out=$(tg "to a channel" 2>&1); rc=$?
why="rc=$rc: $out"
check "a quoted value and a channel's @name are read from the file" eval '[[ $rc == 0 && $(last .body.chat_id) == "@some_channel" && $(last .path) == "/bot$token/sendMessage" ]]'
conf

# Telegram's refusal is said in Telegram's own words, and is not a sent message
mode refuse
out=$(tg "refused" 2>&1); rc=$?
why="rc=$rc: $out"
check "a refusal is exit 1 with Telegram's own words" eval '[[ $rc == 1 && $out == "not sent: Bad Request: chat not found" ]]'

# an answer that is not the Bot API's (a proxy's error page) is not a sent message either
mode garbage
out=$(tg "garbage" 2>&1); rc=$?
why="rc=$rc: $out"
check "an answer that is not the Bot API's is exit 1" eval '[[ $rc == 1 && $out == "not sent: not the Bot API'"'"'s answer" ]]'
mode ok

# nobody listens at the address: not sent, and said so
out=$(USAGE_TELEGRAM_API=http://127.0.0.1:1 tg "nobody there" 2>&1); rc=$?
why="rc=$rc: $out"
check "an address that does not answer is exit 1" eval '[[ $rc == 1 && $out == "not sent: Telegram was not reached" ]]'

# nothing to send with: exit 3, and no request is made
before=$(requests)
out=$(tg 2>&1); rc1=$?
out2=$(USAGE_TELEGRAM_CONF="$scratch/none.env" tg "no file" 2>&1); rc2=$?
printf 'TELEGRAM_BOT_TOKEN=not-a-token\nTELEGRAM_CHAT=4242\n' > "$USAGE_TELEGRAM_CONF"
out3=$(tg "bad token" 2>&1); rc3=$?
printf 'TELEGRAM_BOT_TOKEN=%s\n' "$token" > "$USAGE_TELEGRAM_CONF"
out4=$(tg "no chat" 2>&1); rc4=$?
conf
why="rc=$rc1/$rc2/$rc3/$rc4: $out | $out2 | $out3 | $out4"
check "no text, no file, no token or no chat is exit 3 without a request" \
    eval '[[ $rc1 == 3 && $rc2 == 3 && $rc3 == 3 && $rc4 == 3 && $(requests) == "$before" && $out2 == "not sent: no "* && $out3 == *"no bot token"* && $out4 == *"names no chat"* ]]'

# the token is never printed, whatever the outcome (its output lands in a marker's .answer file and in a session's log)
all=$(tg "one" 2>&1; mode refuse; tg "two" 2>&1; mode garbage; tg "three" 2>&1; mode ok; USAGE_TELEGRAM_API=http://127.0.0.1:1 tg "four" 2>&1)
why="$all"
check "the token is in no output" eval '[[ $all != *"$token"* && $all != *"${token#*:}"* ]]'

# --- usage-watch ------------------------------------------------------------------------------------------------------
state="$scratch/state"
export USAGE_STATE_DIR="$state"
now=$(date +%s)
end=$((now + 86400))
line() {   # line <weekly %> [<5-hour %>] [<window end>] - the status line's JSON as Claude Code gives it
    jq -cn --argjson w "$1" --argjson f "${2:-null}" --argjson end "${3:-$end}" \
        '{model: {display_name: "x"}, rate_limits: {seven_day: {used_percentage: $w, resets_at: $end}, five_hour: (if $f == null then null else {used_percentage: $f, resets_at: $end} end)}}'
}
watch() { HOME="$scratch/home" "$here/usage-watch"; }
fresh() { rm -rf "$state"; : > "$scratch/tg/requests"; mode ok; conf; }
settle() {   # the sender runs apart from the status line's run: wait until it has ended (its lock is free again)
    for _ in $(seq 100); do
        if flock -n "$state/usage-telegram.lock" true 2>/dev/null || [[ ! -e $state/usage-telegram.lock ]]; then sleep 0.2; return; fi
        sleep 0.1
    done
}

# a status line without rate limits (an API key's session, or before the first answer): nothing printed, nothing written
fresh
out=$(printf '{"model":{"display_name":"x"}}' | watch 2>&1); rc=$?
why="rc=$rc: [$out] $(ls "$state" 2>&1)"
check "without rate limits it prints nothing and writes nothing" eval '[[ $rc == 0 && -z $out && ! -e $state ]]'
out=$(printf 'not json at all' | watch 2>&1); rc=$?
why="rc=$rc: [$out]"
check "an input that is no JSON breaks nothing" eval '[[ $rc == 0 && -z $out && ! -e $state ]]'

# a reading below every level: shown, kept, no marker, no message
fresh
out=$(line 42.4 7 | watch 2>&1); rc=$?; settle
why="rc=$rc: [$out] $(ls "$state" 2>&1 | tr '\n' ' ')"
check "a reading is shown as whole percents of the week and of the five hours" eval '[[ $rc == 0 && $out == "week 42% · 5h 7%" ]]'
check "the reading is kept with its time" eval '[[ $(jq -r ".seven_day.used_percentage" "$state/usage.json") == 42.4 && $(jq -r ".at" "$state/usage.json") -ge $now ]]'
check "below the levels there is no marker and no message" eval '[[ -z $(ls "$state" | grep usage-alert) && $(requests) == 0 ]]'
out=$(line 42.4 | watch 2>&1)
why="[$out]"
check "a reading without the five hours shows the week alone" eval '[[ $out == "week 42%" ]]'

# usage.log gets a line when the weekly figure is another one, not at each run
line 42.4 9 | watch > /dev/null; line 43 9 | watch > /dev/null; line 43 9 | watch > /dev/null
why="$(cat "$state/usage.log")"
check "the log has one line for each change of the weekly figure" eval '[[ $(wc -l < "$state/usage.log") == 2 && $(tail -n 1 "$state/usage.log") == *"week 43%" ]]'

# the first reading at 90 %: a marker named by the level and the window's end, one message, said once
fresh
line 90 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests) $(cat "$state/usage-alert-90-$end.answer" 2>&1)"
check "at 90 % a marker is left and one message goes out" \
    eval '[[ -s $state/usage-alert-90-$end && -e $state/usage-alert-90-$end.sent && $(requests) == 1 && $(last .body.text) == "Claude weekly limit: 90% used. The window ends "* && $(last .body.chat_id) == 4242 ]]'
check "the message names the window's end as the local day and time" eval '[[ $(last .body.text) == *"The window ends $(date -d "@$end" "+%a %d %b %H:%M")." ]]'
line 91 | watch > /dev/null; settle; line 93.9 | watch > /dev/null; settle
why="requests=$(requests)"
check "later readings at the same level send nothing more" eval '[[ $(requests) == 1 ]]'

# 95 % is the second level: its own marker and its own message
line 95 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "at 95 % a second message goes out" eval '[[ -e $state/usage-alert-95-$end.sent && $(requests) == 2 && $(last .body.text) == "Claude weekly limit: 95% used."* ]]'
line 99 | watch > /dev/null; settle
why="requests=$(requests)"
check "past both levels nothing more is sent in the same window" eval '[[ $(requests) == 2 ]]'

# the next window (another end) starts anew
line 90 "" $((end + 604800)) | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "a new window alerts again" eval '[[ -e $state/usage-alert-90-$((end + 604800)).sent && $(requests) == 3 ]]'

# a first reading already past both levels: one message alone (the higher level's), both levels marked as said
fresh
line 96 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests) $(cat "$scratch/tg/requests")"
check "a reading past both levels sends one message, not two" \
    eval '[[ $(requests) == 1 && $(last .body.text) == "Claude weekly limit: 96% used."* && -e $state/usage-alert-95-$end.sent && -e $state/usage-alert-90-$end.sent ]]'
line 97 | watch > /dev/null; settle
why="requests=$(requests)"
check "and nothing more at the next reading" eval '[[ $(requests) == 1 ]]'

# Telegram refuses: the marker is not marked as said, its answer is kept, and the next run tries again
fresh; mode refuse
line 90 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') $(cat "$state/usage-alert-90-$end.answer" 2>&1)"
check "a refused message is not marked as said and keeps Telegram's words" \
    eval '[[ -s $state/usage-alert-90-$end && ! -e $state/usage-alert-90-$end.sent && $(cat "$state/usage-alert-90-$end.answer") == "not sent: Bad Request: chat not found" && $(requests) == 1 ]]'
mode ok
line 90 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "the next run sends it" eval '[[ -e $state/usage-alert-90-$end.sent && $(requests) == 2 && $(cat "$state/usage-alert-90-$end.answer") == sent ]]'

# no settings file for Telegram: the marker is still left (a session's push needs it), nothing is sent
fresh; rm -f "$USAGE_TELEGRAM_CONF"
line 92 | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "without Telegram's file the marker is left and nothing is sent" eval '[[ -s $state/usage-alert-90-$end && ! -e $state/usage-alert-90-$end.sent && $(requests) == 0 ]]'

# a window whose end is already past (a stale reading shown after the reset): no alert
fresh
line 99 "" $((now - 60)) | watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "a window that has ended alerts nobody" eval '[[ -z $(ls "$state" | grep usage-alert) && $(requests) == 0 ]]'

# the levels are a setting: USAGE_ALERT_AT names them, and a word that is no number is passed over
fresh
line 55 | USAGE_ALERT_AT="50 nonsense 80" watch > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests)"
check "the levels come from USAGE_ALERT_AT" eval '[[ -e $state/usage-alert-50-$end.sent && ! -e $state/usage-alert-80-$end && $(requests) == 1 && $(last .body.text) == "Claude weekly limit: 55% used."* ]]'

# the status line's own output is the reading alone, whatever the sender says
fresh; mode refuse
out=$(line 97 3 | watch 2>&1); settle
why="[$out]"
check "the status line shows the reading alone when the sender fails" eval '[[ $out == "week 97% · 5h 3%" ]]'

# the sender is found beside the script through a link too (~/.claude/bin holds links to this directory)
fresh; mkdir -p "$scratch/links"; ln -sf "$here/usage-watch" "$here/usage-telegram" "$scratch/links/"
line 90 | HOME="$scratch/home" "$scratch/links/usage-watch" > /dev/null; settle
why="$(ls "$state" | tr '\n' ' ') requests=$(requests) $(cat "$state/usage-alert-90-$end.answer" 2>&1)"
check "run through a link it still finds its sender" eval '[[ -e $state/usage-alert-90-$end.sent && $(requests) == 1 ]]'

echo
if [[ $fails == 0 ]]; then echo "all passed"; else echo "$fails FAILED"; exit 1; fi
