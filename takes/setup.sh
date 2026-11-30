#!/usr/bin/env bash
# setup.sh <herdr-app binary> <screen-recording repo>: see README.md.
# Nothing in the frame names the account: the shells start with env -i and a bare prompt.
set -euo pipefail
bin="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
sr="$(cd "$2" && pwd)"
demo=/tmp/herdr-demo
export HERDR_APP_HOME="$demo/home"
# The takes run as Demo Recorder, launched with open, so they read these paths from a file instead of the environment.
mkdir -p "$demo"
printf 'bin=%q\nsr=%q\n' "$bin" "$sr" > "$demo/env"
up() { for _ in $(seq 50); do "$bin" status >/dev/null 2>&1 && return; sleep 0.2; done; echo "herdr did not start" >&2; exit 1; }
rm -rf "$HERDR_APP_HOME" "$demo/quick-terminal"
mkdir -p "$HERDR_APP_HOME" "$demo/quick-terminal/src"
echo "# quick terminal" > "$demo/quick-terminal/README.md"
echo "fn main() {}" > "$demo/quick-terminal/src/main.rs"
cat > "$HERDR_APP_HOME/settings.json" <<'JSON'
{ "quick_terminal": { "key": "shift-escape", "height": 0.8, "slide": true, "auto_hide": false } }
JSON
echo '{"layout":"dropdown","workspace.panels":[],"frame.welcomed":"finished"}' > "$HERDR_APP_HOME/shared.json"
# The first launch writes the shipped layouts; the window kind is read at start, so the drop-down needs a second launch.
"$bin" > "$demo/app.log" 2>&1 &
up
"$bin" do app.quit >/dev/null 2>&1 || true
for _ in $(seq 50); do "$bin" status >/dev/null 2>&1 || break; sleep 0.2; done
"$bin" > "$demo/app.log" 2>&1 &
up
# The core outlives the app, so spaces from earlier runs are still there.
"$bin" ls | python3 -c 'import json,sys; [print(s["id"]) for s in json.load(sys.stdin)["spaces"]]' |
  while read -r id; do "$bin" do space.close "{\"id\":\"$id\",\"confirmed\":true}" >/dev/null; done
# A plain bash that runs its first command, then stays interactive; the env var drops macOS's "default shell is now zsh" banner.
# bash -c unsets PS1, so the interactive bash gets it again.
shell() { printf '["env","-i","HOME=/tmp/herdr-demo","TERM=xterm-256color","BASH_SILENCE_DEPRECATION_WARNING=1","bash","--norc","--noprofile","-c","%s; exec env PS1=\\"\\\\\\\\W $ \\" bash --norc --noprofile -i"]' "$1"; }
"$bin" do space.new "{\"name\":\"demo\",\"folder\":\"$demo/quick-terminal\",\"tab\":\"shell\",\"argv\":$(shell 'ls; cat README.md')}" >/dev/null
"$bin" do pane.split "{\"direction\":\"right\",\"argv\":$(shell 'cat src/main.rs')}" >/dev/null
"$bin" status
