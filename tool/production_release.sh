#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8

rc="${1:-}"
tool="$(cd "$(dirname "$0")" && pwd)"

refuse() {
  echo "::error::$1" >&2
  exit 1
}

build_number="$(bash "$tool/build_number.sh" "$rc")"
tag="${rc%-rc.*}"
commit="$(git rev-parse -q --verify "refs/tags/$rc^{commit}")" \
  || refuse "$rc does not exist: the button promotes only a test release the CI tagged."

tagged=false
if released="$(git rev-parse -q --verify "refs/tags/$tag^{commit}")"; then
  [ "$released" = "$commit" ] \
    || refuse "$tag already exists on another commit: a released version is never released again."
  tagged=true
fi

for language in pt-BR en-US; do
  note="fastlane/metadata/$language/release_notes.txt"
  text="$(git show "$commit:$note" 2>/dev/null)" || refuse "$rc has no $note: both stores need notes in pt-BR and en-US."
  [ "${#text}" -ge 1 ] && [ "${#text}" -le 500 ] \
    || refuse "$note has ${#text} characters at $rc. The stores take from 1 to 500."
done

previous="$( { git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' || true; echo "$tag"; } | sort -uV | awk -v tag="$tag" '$0 == tag { print last; exit } { last = $0 }')"

web_published=false
[ -z "$(git tag -l 'web-*' --points-at "$commit")" ] || web_published=true

printf 'tag=%s\nbuild_number=%s\ncommit=%s\ntagged=%s\nprevious=%s\nweb_published=%s\n' "$tag" "$build_number" "$commit" "$tagged" "$previous" "$web_published"
