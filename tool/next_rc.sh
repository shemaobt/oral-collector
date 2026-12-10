#!/usr/bin/env bash
set -euo pipefail

version="$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml)"

if ! [[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  echo "::error::The version in pubspec.yaml is «${version}»: it must read X.Y.Z, with no +N and no leading zero." >&2
  exit 1
fi

if [ -n "$(git tag -l "v$version")" ]; then
  echo "::error::v$version is already released: raise the version in pubspec.yaml for a new test release." >&2
  exit 1
fi
last="$(git tag -l "v$version-rc.*" | sed -n "s/^v${version//./\\.}-rc\.\([0-9][0-9]*\)$/\1/p" | sort -n | tail -1)"
echo "v$version-rc.$((${last:-0} + 1))"
