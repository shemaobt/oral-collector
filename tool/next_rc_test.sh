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

next_in() {
  local repo="$1"
  shift
  (cd "$repo" && bash "$script" "$@" 2>&1)
}

refuses() {
  local name="$1" output="$2" words="$3"
  if grep -q '^v' <<< "$output" || ! grep -qF "$words" <<< "$output"; then
    echo "FAIL: $name: expected a refusal saying «${words}», got:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

after_a_correction() {
  git -C "$1" -c user.name=rc -c user.email=rc@test commit -q --allow-empty -m correction
}

expect_output "after rc.1 and rc.2 comes rc.3" "$(next_in "$(repo_with_tags v2.0.0-rc.1 v2.0.0-rc.2)")" "v2.0.0-rc.3"
expect_output "with no tag the first is rc.1" "$(next_in "$(repo_with_tags)")" "v2.0.0-rc.1"
expect_output "rc numbers count, not sort as text" "$(next_in "$(repo_with_tags v2.0.0-rc.9 v2.0.0-rc.10)")" "v2.0.0-rc.11"
expect_output "tags of other versions do not count" "$(next_in "$(repo_with_tags v1.6.0-rc.4 v2.0.1-rc.2 v12.0.0-rc.7)")" "v2.0.0-rc.1"
expect_output "tags that are not an rc do not count" "$(next_in "$(repo_with_tags v2.0.0-rc.2 v2.0.0-rc.x v2.0.0-rc.5b web-2026-12-10)")" "v2.0.0-rc.3"
refuses "a released version makes no further rc" "$(next_in "$(repo_with_tags v2.0.0-rc.1 v2.0.0)")" "v2.0.0 is already released"

repo="$(repo_with_tags v2.0.0-rc.1)"
after_a_correction "$repo"
expect_output "by hand after a correction, the next rc" "$(next_in "$repo" --by-hand)" "v2.0.0-rc.2"
git -C "$repo" tag v2.0.0-rc.2
refuses "by hand on the commit the last rc holds" "$(next_in "$repo" --by-hand)" "v2.0.0-rc.2 is already this commit"

repo="$(repo_with_tags v1.6.0-rc.3)"
after_a_correction "$repo"
refuses "by hand never makes rc.1" "$(next_in "$repo" --by-hand)" "release PR makes rc.1"

for version in 1.6.0+240 "" 1.09.0 2.0 v2.0.0; do
  refuses "a pubspec version «${version}» that is not X.Y.Z" "$(next_in "$(VERSION="$version" repo_with_tags)")" "«${version}»"
done

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
