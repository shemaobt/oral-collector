#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/build_number.sh"
failures=0

gives() {
  local tag="$1" expected="$2" output
  output="$(bash "$script" "$tag" 2>&1)"
  if [ "$output" != "$expected" ]; then
    echo "FAIL: ${tag} gives ${expected}, got:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

refuses() {
  local tag="$1" output errors status
  output="$(bash "$script" "$tag" 2>/dev/null)"
  status=$?
  errors="$(bash "$script" "$tag" 2>&1 >/dev/null)"
  if [ "$status" -eq 0 ] || [ -n "$output" ] || ! grep -qF "«${tag}»" <<< "$errors"; then
    echo "FAIL: ${tag} is refused with a message naming it, got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

gives v2.0.0-rc.1 2000001
gives v2.3.4-rc.12 2030412
gives v1.6.0-rc.1 1060001
gives v2.99.99-rc.99 2999999
refuses v2.100.0-rc.1
refuses v2.0.100-rc.1
refuses v2.0.0-rc.100
refuses v2.0.0-rc.0
refuses v2.0.0
refuses 2.0.0-rc.1
refuses v2.0.0-rc.x
refuses v2.0.0+5-rc.1
refuses ""

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
