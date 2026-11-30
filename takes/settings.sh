#!/usr/bin/env bash
# settings.sh: Settings → Quick terminal and Settings → Keyboard, from Herdr's own renderer (only its window, nothing of the desktop).
# Run directly after setup.sh, with the drop-down down; no grants needed.
set -euo pipefail
source /tmp/herdr-demo/env
export HERDR_APP_HOME=/tmp/herdr-demo/home
out=/tmp/herdr-demo
python3 - "$HERDR_APP_HOME/settings.json" <<'PY'
import json, sys
p = sys.argv[1]
s = json.load(open(p))
s["quick_terminal"].update({"key": "shift-shift", "height": 0.8})
json.dump(s, open(p, "w"), indent=2)
PY
sleep 1
shot() {
  "$bin" do app.settings "{\"section\":\"$1\"}" >/dev/null
  sleep 1
  # app.settings can close an open Settings instead of switching; check it is up before the shot.
  "$bin" status | grep -q frame-settings || { "$bin" do app.settings "{\"section\":\"$1\"}" >/dev/null; sleep 1; }
  "$bin" shot "$out/raw-$2.png" >/dev/null
  sips -Z 1800 "$out/raw-$2.png" --out "$out/$2.png" >/dev/null
}
shot quick settings-quick-terminal
shot keyboard settings-keyboard
"$bin" status | grep -A3 '"errors"'
