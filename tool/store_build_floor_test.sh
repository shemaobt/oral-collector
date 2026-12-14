#!/usr/bin/env bash
set -u

floor="$(cd "$(dirname "$0")" && pwd)/store_build_floor.sh"
failures=0

passes() {
  if ! bash "$floor" "$2" "$3" > /dev/null 2>&1; then
    echo "FAIL: $1: expected the gate to pass for build $2 against Play $3"
    failures=$((failures + 1))
  fi
}

refuses_saying() {
  local name="$1" build="$2" play="$3" words="$4" output status
  output="$(bash "$floor" "$build" "$play" 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || ! grep -qF "$words" <<< "$output"; then
    echo "FAIL: $name: expected a refusal saying «${words}», got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

passes "a build above Play passes" 2000001 240
passes "a Play with no build counts as 0" 2000001 0
passes "one above Play is the lowest that passes" 2000002 2000001
refuses_saying "a build equal to Play's is refused" 2000001 2000001 "lowest that will pass is 2000002."
refuses_saying "a build below Play's is refused" 1060001 2000003 "Google Play holds 2000003"
refuses_saying "an unreadable Play answer is refused" 2000001 "null" "Google Play answered «null»"
refuses_saying "a partly numeric Play answer is refused" 2000001 "4x" "Google Play answered «4x»"
refuses_saying "an empty Play answer is refused" 2000001 "" "Google Play answered «»"
refuses_saying "an unreadable build number is refused" "" 240 "build number"

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
