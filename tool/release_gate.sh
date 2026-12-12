#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8

base="$1"
head="$2"

for commit in "$base" "$head"; do
  if ! git rev-parse --quiet --verify "$commit^{commit}" > /dev/null; then
    echo "::error::«${commit}» is not a commit here, so the gate cannot tell whether the version was raised." >&2
    exit 1
  fi
done

version_at() {
  git show "$1:pubspec.yaml" | sed -n 's/^version:[[:space:]]*\([^+[:space:]]*\).*/\1/p'
}

if [ "$(version_at "$base")" = "$(version_at "$head")" ]; then
  echo "release=false"
  exit 0
fi
notes="$(
  printf '%s\n' fastlane/metadata/{pt-BR,en-US}/release_notes.txt
  git ls-tree -r --name-only "$head" -- fastlane/metadata | grep '^fastlane/metadata/[^/]*/release_notes\.txt$' || true
)"
for note in $(awk '!seen[$0]++' <<< "$notes"); do
  if git diff --quiet "$base" "$head" -- "$note"; then
    echo "::error::The version changed, but ${note} did not. A release rewrites the notes of every language under fastlane/metadata/." >&2
    exit 1
  fi
  text="$(git show "$head:$note")"
  if [ "${#text}" -eq 0 ] || [ "${#text}" -gt 500 ]; then
    echo "::error::${note} has ${#text} characters. The stores take from 1 to 500." >&2
    exit 1
  fi
done
echo "release=true"
