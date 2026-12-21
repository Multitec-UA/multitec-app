#!/usr/bin/env bash
# Regenerates the golden baselines on Linux, the platform CI runs the suite
# on, from any machine with Docker (Colima on macOS). The image carries the
# Flutter version from .fvmrc. Only the committed tree plus uncommitted
# changes to tracked files are sent: no build output, no macOS metadata.
#
#   tool/goldens/update.sh                 # every golden test
#   tool/goldens/update.sh test/features/events   # only these paths
#
# Check the new images before committing them: a baseline is a decision.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"
version="$(jq -er '.flutter' .fvmrc)"
image="multitec-goldens:${version}"

if ! docker image inspect "$image" >/dev/null 2>&1; then
  docker build --platform linux/amd64 -t "$image" \
    --build-arg FLUTTER_VERSION="$version" tool/goldens
fi

targets=("$@")
[ ${#targets[@]} -eq 0 ] && targets=(test)

# Tracked and new (not ignored) files only, as git sees them.
git ls-files -z --cached --others --exclude-standard \
  | COPYFILE_DISABLE=1 tar --null -T - -cf - \
  | docker run --rm -i --platform linux/amd64 "$image" bash -c '
      set -euo pipefail
      mkdir /app && cd /app && tar -xf -
      flutter pub get >/dev/null
      flutter test --tags golden --update-goldens "$@" >&2
      find test -path "*/goldens/*.png" -print0 | tar --null -T - -cf -
    ' _ "${targets[@]}" \
  | tar -xf -

git status --short -- '*.png'
