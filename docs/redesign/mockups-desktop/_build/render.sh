#!/bin/sh
# Renders every screen in manifest.txt with headless Chrome:
# png/<name>-<theme>-<width>.png at 1280x800 or 1920x1080 @1x, plus -full.png at the real content height.
D=$(cd "$(dirname "$0")/.." && pwd)
C="/usr/bin/google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars --virtual-time-budget=3000"
mkdir -p "$D/png"; rm -f "$D"/png/*.png
while read -r name theme W; do
  case "$W" in 1920) H0=1080;; *) H0=800;; esac
  $C --window-size=$W,$H0 --force-device-scale-factor=1 --screenshot="$D/png/$name-$theme-$W.png" "file://$D/$name.html?theme=$theme" >/dev/null 2>&1
  H=$($C --window-size=$W,$H0 --dump-dom "file://$D/$name.html?theme=$theme&full" 2>/dev/null | grep -o 'data-h="[0-9]*"' | head -1 | tr -dc 0-9)
  if [ -n "$H" ] && [ "$H" -gt $((H0+6)) ]; then
    $C --window-size=$W,$H --force-device-scale-factor=1 --screenshot="$D/png/$name-$theme-$W-full.png" "file://$D/$name.html?theme=$theme&full" >/dev/null 2>&1
  fi
  echo "$name $theme $W ${H:-?}"
done < "$D/_build/manifest.txt"
