#!/usr/bin/env bash
set -euo pipefail

build="$1"
apple="$2"
play="$3"

is_number() {
  [[ "$1" =~ ^[0-9]+$ ]]
}

if ! is_number "$build"; then
  echo "::error::The build number from the tag is not a number: «${build}»." >&2
  exit 1
fi
if ! is_number "$apple"; then
  echo "::error::App Store Connect answered «${apple}», which is not a build number. The gate does not pass on a number it could not read." >&2
  exit 1
fi
if ! is_number "$play"; then
  echo "::error::Google Play answered «${play}», which is not a build number. The gate does not pass on a number it could not read." >&2
  exit 1
fi

highest=$(( 10#$apple > 10#$play ? 10#$apple : 10#$play ))
if [ "$((10#$build))" -le "$highest" ]; then
  echo "::error::Build ${build} is already taken: the highest build number held is ${highest} (App Store Connect $((10#$apple)), Google Play $((10#$play))). Both stores share one number; the lowest that will pass is $((highest + 1))." >&2
  exit 1
fi
