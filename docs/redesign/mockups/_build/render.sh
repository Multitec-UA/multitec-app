#!/bin/sh
# Renders every screen in manifest.txt to png/<name>-<theme>.png (390x844 @2x) with headless Chrome.
D=$(cd "$(dirname "$0")/.." && pwd)
while read -r name theme; do
  /usr/bin/google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
    --window-size=390,844 --force-device-scale-factor=2 --virtual-time-budget=3000 \
    --screenshot="$D/png/$name-$theme.png" "file://$D/$name.html?theme=$theme" >/dev/null 2>&1
done < "$D/_build/manifest.txt"
