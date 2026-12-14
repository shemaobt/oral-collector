#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8

tag="$1"
previous="${2:-}"
limit=120000

list="$(cat; echo x)"
list="${list%x}"

if [ "${#list}" -le "$limit" ]; then
  printf '%s' "$list"
  exit 0
fi

notice="This list was cut: it is too long for GitHub."
[ -z "$previous" ] || notice="$notice Full comparison: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/compare/$previous...$tag"

kept="${list:0:limit-${#notice}-2}"
printf '%s\n\n%s\n' "${kept%$'\n'*}" "$notice"
