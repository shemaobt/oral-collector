#!/usr/bin/env bash
set -u

floor="$(cd "$(dirname "$0")" && pwd)/store_build_floor.sh"
failures=0

passes() {
  local name="$1"
  shift
  if ! bash "$floor" "$@" > /dev/null 2>&1; then
    echo "FAIL: $name: expected the gate to pass for build, Apple, Play: $*"
    failures=$((failures + 1))
  fi
}

refuses_saying() {
  local name="$1" words="$2" output status
  shift 2
  output="$(bash "$floor" "$@" 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || ! grep -qF "$words" <<< "$output"; then
    echo "FAIL: $name: expected a refusal saying «${words}», got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

passes "a build above both stores passes" 2000001 1060001 240
passes "stores with no build count as 0" 2000001 0 0
passes "one above the higher store is the lowest that passes" 2000004 2000003 2000001
refuses_saying "a build App Store Connect holds is refused" "lowest that will pass is 2000004." 2000002 2000003 2000001
refuses_saying "a build equal to Apple's is refused" "lowest that will pass is 2000004." 2000003 2000003 0
refuses_saying "a build Google Play holds is refused" "lowest that will pass is 2000002." 2000001 240 2000001
refuses_saying "a build below Play's is refused" "Google Play 2000003" 1060001 0 2000003
refuses_saying "an unreadable Apple answer is refused" "App Store Connect answered «»" 2000001 "" 240
refuses_saying "a partly numeric Apple answer is refused" "App Store Connect answered «4x»" 2000001 "4x" 240
refuses_saying "an unreadable Play answer is refused" "Google Play answered «null»" 2000001 240 "null"
refuses_saying "a partly numeric Play answer is refused" "Google Play answered «4x»" 2000001 240 "4x"
refuses_saying "an empty Play answer is refused" "Google Play answered «»" 2000001 240 ""
refuses_saying "an unreadable build number is refused" "build number from the tag" "" 240 240

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
