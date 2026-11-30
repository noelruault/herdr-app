#!/usr/bin/env bash
# resize.sh: dragging the drop-down's bottom edge on the built-in screen; the new height is saved when the drag ends.
# Run through scripts/run.sh after setup.sh.
set -euo pipefail
# setup.sh wrote where Herdr and the screen-recording tools are.
source /tmp/herdr-demo/env
export HERDR_APP_HOME=/tmp/herdr-demo/home
out=/tmp/herdr-demo/resize.mov
pid=$(pgrep -fx "$bin")
down() { "$sr/bin/win" "$pid" | grep -q "layer=3 onscreen=true"; }
"$bin" ls | python3 -c 'import json,sys; [print(t["terminal"]) for s in json.load(sys.stdin)["spaces"] for tab in s["tabs"] for t in tab["terminals"]]' |
  while read -r t; do "$bin" do terminal.send_key "{\"keys\":\"ctrl-u\",\"terminal\":\"$t\"}" >/dev/null; done
"$sr/bin/backdrop" 0 2 & backdrop=$!
trap 'kill $backdrop 2>/dev/null' EXIT
"$sr/bin/warp" 756 600
down || "$sr/bin/key" 35 shift
sleep 1
# The panel's bottom edge, in points from the top of the main screen; a drag that starts off it misses.
bottom() { "$sr/bin/win" "$pid" | awk '/layer=3 onscreen=true/ { split($5, b, ","); split($6, s, "x"); print b[2] + s[2] - 2 }'; }
"$sr/bin/warp" 756 "$(bottom)"
/usr/sbin/screencapture -x -v -V 7 -R0,0,1512,982 "$out" & cap=$!
sleep 1
"$sr/bin/drag" 756 "$(bottom)" 756 520 1.6
sleep 0.8
"$sr/bin/drag" 756 "$(bottom)" 756 680 1.0
sleep 1.2
"$sr/bin/warp" 1500 970
wait $cap
grep -o '"height": [0-9.]*' "$HERDR_APP_HOME/settings.json"
