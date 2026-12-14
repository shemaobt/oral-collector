#!/usr/bin/env bash
set -euo pipefail

build="$1"
play="$2"

is_number() {
  [[ "$1" =~ ^[0-9]+$ ]]
}

if ! is_number "$build"; then
  echo "::error::The build number from the tag is not a number: «${build}»." >&2
  exit 1
fi
if ! is_number "$play"; then
  echo "::error::Google Play answered «${play}», which is not a build number. The gate does not pass on a number it could not read." >&2
  exit 1
fi
if [ "$((10#$build))" -le "$((10#$play))" ]; then
  echo "::error::Build ${build} is already taken: Google Play holds $((10#$play)). The lowest that will pass is $((10#$play + 1))." >&2
  exit 1
fi
