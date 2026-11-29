#!/bin/sh
# Renders every screen in manifest.txt with headless Chrome.
# Phone: png/<name>-<theme>.png at 390x844 @2x, plus <name>-<theme>-full.png at the real content height.
# Desktop: 1280x800 @1x, plus -full.
D=$(cd "$(dirname "$0")/.." && pwd)
C="/usr/bin/google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars --virtual-time-budget=3000"
mkdir -p "$D/png"; rm -f "$D"/png/*.png
while read -r name theme kind; do
  if [ "$kind" = desk ]; then W=1280; H0=800; S=1; else W=390; H0=844; S=2; fi
  $C --window-size=$W,$H0 --force-device-scale-factor=$S --screenshot="$D/png/$name-$theme.png" "file://$D/$name.html?theme=$theme" >/dev/null 2>&1
  H=$($C --window-size=$W,$H0 --dump-dom "file://$D/$name.html?theme=$theme&full" 2>/dev/null | grep -o 'data-h="[0-9]*"' | head -1 | tr -dc 0-9)
  if [ -n "$H" ] && [ "$H" -gt $((H0+6)) ]; then
    $C --window-size=$W,$H --force-device-scale-factor=$S --screenshot="$D/png/$name-$theme-full.png" "file://$D/$name.html?theme=$theme&full" >/dev/null 2>&1
  fi
  echo "$name $theme ${H:-?}"
done < "$D/_build/manifest.txt"
