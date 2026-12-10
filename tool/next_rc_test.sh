#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/next_rc.sh"
source "$(dirname "$0")/test_helpers.sh"

commit_on() {
  git -C "$1" add -A
  git -C "$1" -c user.name=rc -c user.email=rc@test commit -q --allow-empty -m "$2"
}

repo_with_tags() {
  local dir tag
  dir="$(mktemp -d)"
  git -C "$dir" init -q -b main
  printf 'name: oral_collector\nversion: %s\n' "${VERSION-2.0.0}" > "$dir/pubspec.yaml"
  commit_on "$dir" raise
  for tag in "$@"; do
    git -C "$dir" tag "$tag"
  done
  echo "$dir"
}

next_in() {
  local repo="$1"
  shift
  (cd "$repo" && bash "$script" "$@" 2>&1)
}

by_hand_after_a_correction() {
  local repo
  repo="$(repo_with_tags "$@")"
  commit_on "$repo" correction
  next_in "$repo" --by-hand
}

expect_output "the raising merge makes rc.1" "$(next_in "$(repo_with_tags v1.6.0-rc.4 v12.0.0-rc.7 web-2026-12-10)" main)" "v2.0.0-rc.1"
refuses "the merge makes nothing once an rc exists" "$(next_in "$(repo_with_tags v2.0.0-rc.1)" main)" "v2.0.0-rc.1 already exists"
refuses "a released version makes no further rc" "$(next_in "$(repo_with_tags v2.0.0-rc.1 v2.0.0)" main)" "v2.0.0 is already released"

repo="$(repo_with_tags)"
commit_on "$repo" "a fix merged before the release run"
git -C "$repo" checkout -q --detach HEAD~1
expect_output "the raising merge makes rc.1 when main has moved on" "$(next_in "$repo" main)" "v2.0.0-rc.1"
git -C "$repo" checkout -q main
printf 'name: oral_collector\nversion: 2.0.1\n' > "$repo/pubspec.yaml"
commit_on "$repo" "a later raise"
git -C "$repo" checkout -q --detach HEAD~2
refuses "a later raise on main stops an older merge" "$(next_in "$repo" main)" "main now holds 2.0.1"
git -C "$repo" checkout -q -b elsewhere
commit_on "$repo" "not on main"
refuses "a commit that is not on main makes nothing" "$(next_in "$repo" main)" "not on main"

expect_output "by hand after rc.1 and rc.2 comes rc.3" "$(by_hand_after_a_correction v2.0.0-rc.1 v2.0.0-rc.2)" "v2.0.0-rc.3"
expect_output "rc numbers count, not sort as text" "$(by_hand_after_a_correction v2.0.0-rc.9 v2.0.0-rc.10)" "v2.0.0-rc.11"
expect_output "tags that are not an rc do not count" "$(by_hand_after_a_correction v2.0.0-rc.2 v2.0.0-rc.x v2.0.0-rc.5b v2.0.1-rc.4)" "v2.0.0-rc.3"
refuses "by hand never makes rc.1" "$(by_hand_after_a_correction v1.6.0-rc.3)" "release PR makes rc.1"
refuses "by hand on the commit the last rc holds" "$(next_in "$(repo_with_tags v2.0.0-rc.2)" --by-hand)" "v2.0.0-rc.2 is already this commit"

for version in 1.6.0+240 "" 1.09.0 2.0 v2.0.0; do
  refuses "a pubspec version «${version}» that is not X.Y.Z" "$(next_in "$(VERSION="$version" repo_with_tags)" main)" "«${version}»"
done

report
