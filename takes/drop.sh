#!/usr/bin/env bash
# drop.sh: the drop-down coming down over another app with Shift + Esc and going up again, on the built-in screen.
# Run through scripts/run.sh after setup.sh, so screencapture and the key presses use Demo Recorder's grants.
set -euo pipefail
# setup.sh wrote where Herdr and the screen-recording tools are.
source /tmp/herdr-demo/env
export HERDR_APP_HOME=/tmp/herdr-demo/home
out=/tmp/herdr-demo/drop.mov
pid=$(pgrep -fx "$bin")
down() { "$sr/bin/win" "$pid" | grep -q "layer=3 onscreen=true"; }
# A stray key press lands in the focused terminal; Ctrl-U empties both prompts.
"$bin" ls | python3 -c 'import json,sys; [print(t["terminal"]) for s in json.load(sys.stdin)["spaces"] for tab in s["tabs"] for t in tab["terminals"]]' |
  while read -r t; do "$bin" do terminal.send_key "{\"keys\":\"ctrl-u\",\"terminal\":\"$t\"}" >/dev/null; done
# Level 2 covers the person's windows; the panel settles at the floating level (3) above it.
"$sr/bin/backdrop" 0 2 & backdrop=$!
trap 'kill $backdrop 2>/dev/null' EXIT
"$sr/bin/warp" 1500 970
for _ in 1 2 3; do down || break; "$sr/bin/key" 35 shift; sleep 0.6; done
sleep 0.5
/usr/sbin/screencapture -x -v -V 6 -R0,0,1512,982 "$out" & cap=$!
sleep 1.2
"$sr/bin/warp" 1500 970; "$sr/bin/key" 35 shift
sleep 2.6
"$sr/bin/warp" 1500 970; "$sr/bin/key" 35 shift
wait $cap
down && echo "still down" || echo "up"
