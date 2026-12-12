#!/usr/bin/env bash
set -euo pipefail

commit="$1"
build="$2"
staged="$3"
shift 3
tool="$(cd "$(dirname "$0")" && pwd)"

play_code() {
  case "$1" in
    es-MX) echo es-419 ;;
    hi) echo hi-IN ;;
    *) echo "$1" ;;
  esac
}

languages="$(bash "$tool/notes_languages.sh" "$commit")"

folder_for() {
  local language folders=()
  for language in $languages; do
    [ "$(play_code "$language")" != "$1" ] || folders+=("$language")
  done
  if [ "${#folders[@]}" -gt 1 ]; then
    echo "::error::Google Play: ${folders[0]} and ${folders[1]} both go to Google Play's $1: keep one folder." >&2
    return 1
  fi
  echo "${folders[@]:-}"
}

missing=()
for play_language in "$@"; do
  language="$(folder_for "$play_language")" || exit 1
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
