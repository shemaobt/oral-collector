#!/usr/bin/env bash
set -u
export LC_ALL=C.UTF-8
export GITHUB_SERVER_URL=https://github.com GITHUB_REPOSITORY=shema/app

script="$(cd "$(dirname "$0")" && pwd)/release_body.sh"
source "$(dirname "$0")/test_helpers.sh"

list_of() {
  awk -v size="$1" 'BEGIN {
    for (n = 1; total < size; n++) {
      line = sprintf("* correção %06d by @someone in https://github.com/shema/app/pull/%06d", n, n)
      if (total + length(line) + 1 > size) line = substr(line, 1, size - total - 1)
      print line
      total += length(line) + 1
    }
  }'
}

dir="$(mktemp -d)"
list_of 500 > "$dir/short"
list_of 200000 > "$dir/long"

bash "$script" v2.1.0 v2.0.0 < "$dir/short" > "$dir/body"
expect_output "a short list comes out unchanged" "$(cmp "$dir/short" "$dir/body" 2>&1)" ""

cut_as_expected() {
  local name="$1" notice="$2" size kept
  size="$(wc -m < "$dir/body" | tr -d ' ')"
  expect_output "$name: the body fits" "$([ "$size" -le 120000 ] && [ "$size" -gt 119000 ] && echo yes || echo "$size")" "yes"
  expect_output "$name: the last line says so" "$(tail -n 1 "$dir/body")" "$notice"
  sed '$d' "$dir/body" | sed '${/^$/d;}' > "$dir/kept"
  kept="$(wc -l < "$dir/kept" | tr -d ' ')"
  expect_output "$name: every kept line is whole" "$(head -n "$kept" "$dir/long" | cmp - "$dir/kept" 2>&1)" ""
}

bash "$script" v2.1.0 v2.0.0 < "$dir/long" > "$dir/body"
cut_as_expected "a long list after a release" \
  "This list was cut: it is too long for GitHub. Full comparison: https://github.com/shema/app/compare/v2.0.0...v2.1.0"

bash "$script" v2.0.0 "" < "$dir/long" > "$dir/body"
cut_as_expected "a long first list" "This list was cut: it is too long for GitHub."

report
