#!/usr/bin/env bash
set -euo pipefail

commit="$1"
build="$2"
staged="$3"
shift 3

play_code() {
  case "$1" in
    es-MX) echo es-419 ;;
    hi) echo hi-IN ;;
    *) echo "$1" ;;
  esac
}

folder_for() {
  local language
  for language in $(git ls-tree --name-only "$commit" fastlane/metadata/ | sed 's|^fastlane/metadata/||'); do
    [ "$(play_code "$language")" != "$1" ] || echo "$language"
  done
}

missing=()
for play_language in "$@"; do
  language="$(folder_for "$play_language")"
  if [ -z "$language" ] || ! text="$(git show "$commit:fastlane/metadata/$language/release_notes.txt" 2>/dev/null)"; then
    missing+=("$play_language")
    continue
  fi
  mkdir -p "$staged/$play_language/changelogs"
  printf '%s' "$text" > "$staged/$play_language/changelogs/$build.txt"
done

if [ "${#missing[@]}" -eq "$#" ]; then
  echo "::error::Google Play: none of Google Play's languages ($*) has notes at $commit." >&2
  exit 1
fi
[ "${#missing[@]}" -eq 0 ] || echo "Google Play languages without notes: ${missing[*]}"
