#!/bin/sh
# Copies the Google Maps iOS key into the built Info.plist.
#
# Flutter exposes --dart-define / --dart-define-from-file values to Xcode as
# DART_DEFINES, a comma separated list of base64 encoded KEY=VALUE pairs. The key
# is written into the built plist only, so no key is ever committed.
set -e

key=""
OLD_IFS="$IFS"
IFS=','
for entry in $DART_DEFINES; do
  decoded=$(printf '%s' "$entry" | base64 --decode 2>/dev/null || true)
  case "$decoded" in
    MAPS_API_KEY_IOS=*) key="${decoded#MAPS_API_KEY_IOS=}" ;;
  esac
done
IFS="$OLD_IFS"

if [ -z "$key" ]; then
  # No screen draws a map yet, so a build without the key only warns. When the
  # map feature lands, turn this into `exit 1`: a missing key ships a blank map.
  echo "warning: MAPS_API_KEY_IOS is missing: Google Maps will not load. Add it to environment/<flavor>_key.json and build with --dart-define-from-file."
  exit 0
fi

plist="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"
# PlistBuddy parses the command string itself, so the value is wrapped in
# double quotes to survive spaces. Backslashes and quotes are escaped first.
escaped=$(printf '%s' "$key" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
/usr/libexec/PlistBuddy -c "Set :GMSApiKey \"${escaped}\"" "$plist"
