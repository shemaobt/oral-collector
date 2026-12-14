#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/play_notes.sh"
source "$(dirname "$0")/test_helpers.sh"

repo_with_notes() {
  local dir language
  dir="$(mktemp -d)"
  git -C "$dir" init -q -b main
  for language in "$@"; do
    mkdir -p "$dir/fastlane/metadata/$language"
    printf 'Notes in %s.\n' "$language" > "$dir/fastlane/metadata/$language/release_notes.txt"
  done
  git -C "$dir" add -A
  git -C "$dir" -c user.name=play -c user.email=play@test commit -q -m notes
  echo "$dir"
}

stage() {
  local repo="$1"
  shift
  (cd "$repo" && bash "$script" HEAD 2000003 "$repo/staged" "$@")
}

sent() {
  cat "$1/staged/$2/changelogs/2000003.txt"
}

repo="$(repo_with_notes pt-BR en-US es-MX hi)"
summary="$(stage "$repo" pt-BR en-US es-419 hi-IN)"
expect_output "same codes go as they are" "$(sent "$repo" pt-BR)" "Notes in pt-BR."
expect_output "es-MX goes to Play's Spanish of Latin America" "$(sent "$repo" es-419)" "Notes in es-MX."
expect_output "hi goes to Play's hi-IN" "$(sent "$repo" hi-IN)" "Notes in hi."
expect_output "the notes go without their trailing newline" "$(wc -c < "$repo/staged/en-US/changelogs/2000003.txt" | tr -d ' ')" "15"
expect_output "every Play language with notes says nothing" "$summary" ""

repo="$(repo_with_notes pt-BR en-US)"
expect_output "a Play language without notes is named" "$(stage "$repo" pt-BR en-US fr-FR)" \
  "Google Play languages without notes: fr-FR"
expect_output "and the others still go" "$(sent "$repo" en-US)" "Notes in en-US."

repo="$(repo_with_notes pt-BR en-US es-MX)"
stage "$repo" pt-BR en-US > /dev/null
expect_output "a language Play does not list is not sent" "$(ls "$repo/staged")" "$(printf 'en-US\npt-BR')"

repo="$(repo_with_notes pt-BR)"
printf 'Changed after the rc.\n' > "$repo/fastlane/metadata/pt-BR/release_notes.txt"
stage "$repo" pt-BR > /dev/null
expect_output "the notes are the commit's, not the working tree's" "$(sent "$repo" pt-BR)" "Notes in pt-BR."

refuses "two folders for one Play language are refused" "es-419 and es-MX both go to Google Play's es-419" \
  stage "$(repo_with_notes pt-BR es-MX es-419)" pt-BR es-419

refuses "no Play language with notes is refused" "none of Google Play's languages (fr-FR) has notes" \
  stage "$(repo_with_notes pt-BR)" fr-FR

report
