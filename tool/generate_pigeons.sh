#!/usr/bin/env bash
#
# Regenerates every Pigeon API in the repository.
#
# floaty_chatheads_platform_interface/pigeons/floaty_overlay_api.dart is the
# single overlay schema: it writes the Dart API into the platform interface,
# the Kotlin API into floaty_chatheads_android and the Swift API into
# floaty_chatheads_ios. Each platform package also has its own host schema.
# The generated Dart is run through `dart format`, as the checked-in files
# are.
#
# Usage: tool/generate_pigeons.sh

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

generate() {
  local package="$1"
  local schema="$2"
  echo "Generating ${package}/${schema}"
  (
    cd "${root}/${package}"
    flutter pub get > /dev/null
    dart run pigeon --input "${schema}"
    dart format lib/src/generated > /dev/null
  )
}

generate floaty_chatheads_platform_interface pigeons/floaty_overlay_api.dart
generate floaty_chatheads_android pigeons/floaty_chatheads_api.dart
generate floaty_chatheads_ios pigeons/floaty_chatheads_api.dart
