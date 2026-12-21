#!/bin/sh
# Renders every screen in manifest.txt to png/<name>-<theme>.png (390x844 @2x) with headless Chrome.
# When the content scrolls (measured with ?full), also renders png/<name>-<theme>-full.png at the real height.
D=$(cd "$(dirname "$0")/.." && pwd)
C="/usr/bin/google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars --virtual-time-budget=3000"
rm -f "$D"/png/*-full.png
while read -r name theme; do
  $C --window-size=390,844 --force-device-scale-factor=2 --screenshot="$D/png/$name-$theme.png" "file://$D/$name.html?theme=$theme" >/dev/null 2>&1
  H=$($C --window-size=390,844 --dump-dom "file://$D/$name.html?theme=$theme&full" 2>/dev/null | grep -o 'data-h="[0-9]*"' | head -1 | tr -dc 0-9)
  if [ -n "$H" ] && [ "$H" -gt 850 ]; then
    $C --window-size=390,$H --force-device-scale-factor=2 --screenshot="$D/png/$name-$theme-full.png" "file://$D/$name.html?theme=$theme&full" >/dev/null 2>&1
  fi
done < "$D/_build/manifest.txt"
