#!/usr/bin/env bash
#
# Regenerates every Pigeon API into the working tree and fails when the
# output differs from the generated files that were there before.
#
# The files as they are before regenerating are recorded in a temporary git
# index, and `git diff --exit-code` runs against that index, so the check
# behaves the same on a clean checkout (where it compares with the commit)
# and on a tree with uncommitted work, and it never touches the real index.
#
# Usage: tool/check_pigeons.sh

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${root}"

generated=(
  floaty_chatheads_platform_interface/lib/src/generated
  floaty_chatheads_android/lib/src/generated
  floaty_chatheads_android/android/src/main/kotlin/ni/devotion/floaty_chatheads/generated
  floaty_chatheads_ios/lib/src/generated
  ':(glob)floaty_chatheads_ios/ios/floaty_chatheads_ios/Sources/floaty_chatheads_ios/*.g.swift'
)

snapshot="$(mktemp)"
trap 'rm -f "${snapshot}"' EXIT
cp "$(git rev-parse --git-path index)" "${snapshot}"
GIT_INDEX_FILE="${snapshot}" git add --all -- "${generated[@]}"

"${root}/tool/generate_pigeons.sh"

status=0
if ! GIT_INDEX_FILE="${snapshot}" git diff --exit-code --stat -- "${generated[@]}"; then
  status=1
fi
added="$(GIT_INDEX_FILE="${snapshot}" git ls-files --others --exclude-standard -- "${generated[@]}")"
if [ -n "${added}" ]; then
  echo "New generated files:"
  echo "${added}"
  status=1
fi

if [ "${status}" -ne 0 ]; then
  echo "Pigeon output is out of date: the files above changed when regenerated." >&2
  echo "Keep the regenerated files (tool/generate_pigeons.sh) and commit them." >&2
  exit 1
fi
echo "Pigeon output is up to date."
