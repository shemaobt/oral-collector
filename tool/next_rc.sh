#!/usr/bin/env bash
set -euo pipefail

version="$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml)"

if [ -n "$(git tag -l "v$version")" ]; then
  echo "::error::v$version is already released: raise the version in pubspec.yaml for a new test release." >&2
  exit 1
fi
last="$(git tag -l "v$version-rc.*" | sed -n "s/^v${version//./\\.}-rc\.\([0-9][0-9]*\)$/\1/p" | sort -n | tail -1)"
echo "v$version-rc.$((${last:-0} + 1))"
