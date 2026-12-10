#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/next_rc.sh"
failures=0

repo_with_tags() {
  local dir tag
  dir="$(mktemp -d)"
  git -C "$dir" init -q
  printf 'name: oral_collector\nversion: %s\n' "${VERSION-2.0.0}" > "$dir/pubspec.yaml"
  git -C "$dir" add pubspec.yaml
  git -C "$dir" -c user.name=rc -c user.email=rc@test commit -q -m first
  for tag in "$@"; do
    git -C "$dir" tag "$tag"
  done
  echo "$dir"
}

expect_output() {
  local name="$1" output="$2" expected="$3"
  if [ "$output" != "$expected" ]; then
    echo "FAIL: $name: expected «${expected}», got:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

repo="$(repo_with_tags v2.0.0-rc.1 v2.0.0-rc.2)"
expect_output "after rc.1 and rc.2 comes rc.3" "$(cd "$repo" && bash "$script" 2>&1)" "v2.0.0-rc.3"

repo="$(repo_with_tags)"
expect_output "with no tag the first is rc.1" "$(cd "$repo" && bash "$script" 2>&1)" "v2.0.0-rc.1"

repo="$(repo_with_tags v2.0.0-rc.9 v2.0.0-rc.10)"
expect_output "rc numbers count, not sort as text" "$(cd "$repo" && bash "$script" 2>&1)" "v2.0.0-rc.11"

repo="$(repo_with_tags v1.6.0-rc.4 v2.0.1-rc.2 v12.0.0-rc.7)"
expect_output "tags of other versions do not count" "$(cd "$repo" && bash "$script" 2>&1)" "v2.0.0-rc.1"

repo="$(repo_with_tags v2.0.0-rc.2 v2.0.0-rc.x v2.0.0-rc.5b web-2026-12-10)"
expect_output "tags that are not an rc do not count" "$(cd "$repo" && bash "$script" 2>&1)" "v2.0.0-rc.3"

repo="$(repo_with_tags v2.0.0-rc.1 v2.0.0)"
output="$(cd "$repo" && bash "$script" 2>&1)"
status=$?
if [ "$status" -eq 0 ] || grep -q '^v2' <<< "$output" || ! grep -qF "v2.0.0" <<< "$output"; then
  echo "FAIL: a released version makes no further rc and says why, got status ${status}:"
  echo "$output"
  failures=$((failures + 1))
fi

after_a_correction() {
  echo 'class Fix {}' > "$1/fix.dart"
  git -C "$1" add fix.dart
  git -C "$1" -c user.name=rc -c user.email=rc@test commit -q -m correction
}

refuses_by_hand() {
  local name="$1" repo="$2" words="$3" output status
  output="$(cd "$repo" && bash "$script" --by-hand 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || grep -q '^v' <<< "$output" || ! grep -qF "$words" <<< "$output"; then
    echo "FAIL: $name: expected a refusal saying «${words}», got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

repo="$(repo_with_tags v2.0.0-rc.1)"
after_a_correction "$repo"
expect_output "by hand after a correction, the next rc" "$(cd "$repo" && bash "$script" --by-hand 2>&1)" "v2.0.0-rc.2"

repo="$(repo_with_tags v1.6.0-rc.3)"
after_a_correction "$repo"
refuses_by_hand "by hand never makes rc.1" "$repo" "release PR makes rc.1"

repo="$(repo_with_tags v2.0.0-rc.1)"
after_a_correction "$repo"
git -C "$repo" tag v2.0.0-rc.2
refuses_by_hand "by hand on the commit the last rc holds" "$repo" "v2.0.0-rc.2 is already this commit"

for version in 1.6.0+240 "" 1.09.0 2.0 v2.0.0; do
  repo="$(VERSION="$version" repo_with_tags)"
  output="$(cd "$repo" && bash "$script" 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || grep -q '^v' <<< "$output" || ! grep -qF "«${version}»" <<< "$output"; then
    echo "FAIL: a pubspec version «${version}» that is not X.Y.Z is refused, got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
done

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
