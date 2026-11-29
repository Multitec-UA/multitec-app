#!/bin/sh
# Renders every screen in manifest.txt with headless Chrome.
# phone: png/<name>-<theme>.png at 390x844 @2x, plus <name>-<theme>-full.png at the real content height.
# desk: 1280x800 @1x (+ -full); desk1024: png/<name>-<theme>-1024.png at 1024x800 @1x (+ -1024-full).
D=$(cd "$(dirname "$0")/.." && pwd)
C="/usr/bin/google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars --virtual-time-budget=3000"
mkdir -p "$D/png"; rm -f "$D"/png/*.png
while read -r name theme kind; do
  suf=""
  case "$kind" in desk) W=1280; H0=800; S=1;; desk1024) W=1024; H0=800; S=1; suf="-1024";; *) W=390; H0=844; S=2;; esac
  $C --window-size=$W,$H0 --force-device-scale-factor=$S --screenshot="$D/png/$name-$theme$suf.png" "file://$D/$name.html?theme=$theme" >/dev/null 2>&1
  H=$($C --window-size=$W,$H0 --dump-dom "file://$D/$name.html?theme=$theme&full" 2>/dev/null | grep -o 'data-h="[0-9]*"' | head -1 | tr -dc 0-9)
  if [ -n "$H" ] && [ "$H" -gt $((H0+6)) ]; then
    $C --window-size=$W,$H --force-device-scale-factor=$S --screenshot="$D/png/$name-$theme$suf-full.png" "file://$D/$name.html?theme=$theme&full" >/dev/null 2>&1
  fi
  echo "$name $theme $kind ${H:-?}"
done < "$D/_build/manifest.txt"
