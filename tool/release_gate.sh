#!/usr/bin/env bash
set -euo pipefail

base="$1"
head="$2"
notes=(fastlane/metadata/pt-BR/release_notes.txt fastlane/metadata/en-US/release_notes.txt)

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
for note in "${notes[@]}"; do
  if git diff --quiet "$base" "$head" -- "$note"; then
    echo "::error::The version changed, but ${note} did not. A release rewrites both ${notes[0]} and ${notes[1]}." >&2
    exit 1
  fi
done
echo "release=true"
