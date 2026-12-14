#!/usr/bin/env bash
set -u

gate="$(cd "$(dirname "$0")" && pwd)/release_gate.sh"
source "$(dirname "$0")/test_helpers.sh"
pt=fastlane/metadata/pt-BR/release_notes.txt
en=fastlane/metadata/en-US/release_notes.txt
es=fastlane/metadata/es-ES/release_notes.txt

repo_at() {
  local dir
  dir="$(mktemp -d)"
  git -C "$dir" init -q
  mkdir -p "$dir/fastlane/metadata/pt-BR" "$dir/fastlane/metadata/en-US"
  printf 'name: oral_collector\nversion: %s\n' "$1" > "$dir/pubspec.yaml"
  echo 'Da última versão.' > "$dir/$pt"
  echo 'From the last release.' > "$dir/$en"
  commit "$dir" first
  echo "$dir"
}

commit() {
  git -C "$1" add -A
  git -C "$1" -c user.name=gate -c user.email=gate@test commit -q --allow-empty -m "$2"
}

raise_to() {
  printf 'name: oral_collector\nversion: %s\n' "$2" > "$1/pubspec.yaml"
}

notes_of() {
  local text=""
  for _ in $(seq "$1"); do text+="$2"; done
  printf '%s' "$text"
}

gate_on_raise() {
  local from="$1" to="$2" pt_text="$3" en_text="$4" repo
  repo="$(repo_at "$from")"
  raise_to "$repo" "$to"
  [ "$pt_text" = "-" ] || printf '%s\n' "$pt_text" > "$repo/$pt"
  [ "$en_text" = "-" ] || printf '%s\n' "$en_text" > "$repo/$en"
  commit "$repo" raise
  (cd "$repo" && bash "$gate" HEAD~1 HEAD)
}

expect_output "a raised version with both notes is a release" \
  "$(gate_on_raise 1.6.0 2.0.0 'Novidades.' "What's new.")" "release=true"
expect_output "dropping the +N keeps the version: no release" \
  "$(gate_on_raise 1.6.0+240 1.6.0 'Novidades.' "What's new.")" "release=false"
expect_output "500 characters, accented ones counted once, are a release" \
  "$(gate_on_raise 1.6.0 2.0.0 "$(notes_of 500 é)" "$(notes_of 500 a)")" "release=true"
refuses "a raised version without notes names pt-BR" "$pt" gate_on_raise 1.6.0 2.0.0 - -
refuses "a raised version with only en-US rewritten" "but $pt did not" gate_on_raise 1.6.0 2.0.0 - "What's new."
refuses "a raised version with one note names the other" "$en" gate_on_raise 1.6.0 2.0.0 'Novidades.' -
refuses "notes of 501 characters are refused" "$pt has 501 characters" gate_on_raise 1.6.0 2.0.0 "$(notes_of 501 a)" "What's new."
refuses "an emptied note is refused" "$en has 0 characters" gate_on_raise 1.6.0 2.0.0 'Novidades.' ''

repo="$(repo_at 1.6.0)"
echo 'class Recorder {}' > "$repo/recorder.dart"
commit "$repo" "a change that is not a release"
expect_output "a kept version is no release" \
  "$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)" "release=false"

repo="$(repo_at 2.0.0)"
echo 'Correções.' > "$repo/$pt"
commit "$repo" "new notes on a kept version"
expect_output "notes without a raised version are no release" \
  "$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)" "release=false"

gate_with_spanish() {
  local es_text="$1" repo
  repo="$(repo_at 1.6.0)"
  mkdir -p "$repo/$(dirname "$es")"
  echo 'De la última versión.' > "$repo/$es"
  commit "$repo" spanish
  raise_to "$repo" 2.0.0
  echo 'Novidades.' > "$repo/$pt"
  echo "What's new." > "$repo/$en"
  [ "$es_text" = "-" ] || printf '%s\n' "$es_text" > "$repo/$es"
  commit "$repo" raise
  (cd "$repo" && bash "$gate" HEAD~1 HEAD)
}

refuses "a third language left as it was is named" "but $es did not" gate_with_spanish -
expect_output "every language rewritten is a release" \
  "$(gate_with_spanish 'Novedades.')" "release=true"
refuses "a third language emptied is refused" "$es has 0 characters" gate_with_spanish ''
refuses "a third language of 501 characters is refused" "$es has 501 characters" gate_with_spanish "$(notes_of 501 a)"

gate_without_english() {
  local repo
  repo="$(repo_at 1.6.0)"
  git -C "$repo" rm -q "$en"
  commit "$repo" "no english"
  raise_to "$repo" 2.0.0
  echo 'Novidades.' > "$repo/$pt"
  commit "$repo" raise
  (cd "$repo" && bash "$gate" HEAD~1 HEAD)
}

refuses "a release without the en-US folder is refused" "but $en did not" gate_without_english

for base in 0000000000000000000000000000000000000000 deadbeef; do
  refuses "an unreadable base ${base} stops the gate" "«${base}» is not a commit" bash -c 'cd "$1" && bash "$2" "$3" HEAD' _ "$repo" "$gate" "$base"
done

report
