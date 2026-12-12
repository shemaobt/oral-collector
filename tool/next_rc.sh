#!/usr/bin/env bash
set -euo pipefail

version_in() {
  sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p'
}

refuse() {
  echo "::error::$1" >&2
  exit 1
}

version="$(version_in < pubspec.yaml)"
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] \
  || refuse "The version in pubspec.yaml is «${version}»: it must read X.Y.Z, with no +N and no leading zero."
[ -z "$(git tag -l "v$version")" ] \
  || refuse "v$version is already released: raise the version in pubspec.yaml for a new test release."
last="$(git tag -l "v$version-rc.*" | sed -n "s/^v${version//./\\.}-rc\.\([0-9][0-9]*\)$/\1/p" | sort -n | tail -1)"

if [ "${1:-}" = "--by-hand" ]; then
  [ -n "$last" ] \
    || refuse "No rc of $version exists: the merge of the release PR makes rc.1. If that run failed before tagging, re-run it."
  [ "$(git rev-list -n 1 "v$version-rc.$last")" != "$(git rev-parse HEAD)" ] \
    || refuse "v$version-rc.$last is already this commit: merge a correction to main first."
else
  main="$1"
  git merge-base --is-ancestor HEAD "$main" \
    || refuse "This commit is not on $main: only a merge to it makes rc.1."
  [ -z "$last" ] \
    || refuse "v$version-rc.$last already exists: the merge makes only rc.1. After a correction, use the manual run."
  [ "$(git show "$main:pubspec.yaml" | version_in)" = "$version" ] \
    || refuse "$main now holds $(git show "$main:pubspec.yaml" | version_in), not $version: a later commit raised the version."
fi
echo "v$version-rc.$((${last:-0} + 1))"
