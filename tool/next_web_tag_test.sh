#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/next_web_tag.sh"
source "$(dirname "$0")/test_helpers.sh"

next_after() {
  local dir tag
  dir="$(mktemp -d)"
  git -C "$dir" init -q -b main
  git -C "$dir" -c user.name=web -c user.email=web@test commit -q --allow-empty -m publish
  for tag in "$@"; do
    git -C "$dir" tag "$tag"
  done
  (cd "$dir" && bash "$script" 2026-12-12)
}

expect_output "the first publish of a day is .1" "$(next_after)" "web-2026-12-12.1"
expect_output "one more than the day's highest" "$(next_after web-2026-12-12.1 web-2026-12-12.3)" "web-2026-12-12.4"
expect_output "numbers count, not sort as text" "$(next_after web-2026-12-12.9 web-2026-12-12.10)" "web-2026-12-12.11"
expect_output "other days and other tags do not count" "$(next_after web-2026-12-11.5 web-2026-12-13.7 v2.0.0-rc.8 web-2026-12-12.2 web-2026-12-12.x web-2026-12-12.6b)" "web-2026-12-12.3"

report
