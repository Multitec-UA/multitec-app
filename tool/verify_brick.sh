#!/usr/bin/env bash
# Proves the mason `feature` brick still generates code that compiles, passes
# analysis and passes its own tests. Run it after changing anything under
# bricks/. It works on a temporary copy, so the repository is never touched.
#
#   tool/verify_brick.sh            # keeps nothing
#   KEEP=1 tool/verify_brick.sh     # prints and keeps the temporary copy
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
cleanup() { [[ "${KEEP:-}" == 1 ]] && echo "kept: $work" || rm -rf "$work"; }
trap cleanup EXIT

flutter_cmd=(flutter)
command -v fvm >/dev/null 2>&1 && flutter_cmd=(fvm flutter)
dart_cmd=(dart)
command -v fvm >/dev/null 2>&1 && dart_cmd=(fvm dart)

rsync -a --exclude build --exclude .dart_tool --exclude environment \
  "$repo/" "$work/app/"
cd "$work/app"

mason get
mason make feature --name sample_feature --on-conflict overwrite
"${flutter_cmd[@]}" pub get
"${dart_cmd[@]}" run build_runner build --delete-conflicting-outputs
"${dart_cmd[@]}" format lib/features/sample_feature test/features/sample_feature
"${flutter_cmd[@]}" analyze lib/features/sample_feature test/features/sample_feature
"${flutter_cmd[@]}" test test/features/sample_feature
echo "brick OK"
