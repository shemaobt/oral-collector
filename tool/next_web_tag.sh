#!/usr/bin/env bash
set -euo pipefail

day="$1"
last="$(git tag -l "web-$day.*" | sed -n "s/^web-$day\.\([0-9][0-9]*\)$/\1/p" | sort -n | tail -1)"
echo "web-$day.$((${last:-0} + 1))"
