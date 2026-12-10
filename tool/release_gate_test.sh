#!/usr/bin/env bash
set -u

gate="$(cd "$(dirname "$0")" && pwd)/release_gate.sh"
failures=0
pt=fastlane/metadata/pt-BR/release_notes.txt
en=fastlane/metadata/en-US/release_notes.txt

repo_at() {
  local dir
  dir="$(mktemp -d)"
  git -C "$dir" init -q
  mkdir -p "$dir/fastlane/metadata/pt-BR" "$dir/fastlane/metadata/en-US"
  printf 'name: oral_collector\nversion: %s\n' "$1" > "$dir/pubspec.yaml"
  : > "$dir/$pt"
  : > "$dir/$en"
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

expect_output() {
  local name="$1" output="$2" expected="$3"
  if [ "$output" != "$expected" ]; then
    echo "FAIL: $name: expected «${expected}», got:"
    echo "$output"
    failures=$((failures + 1))
  fi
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
  (cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)
}

refuses() {
  local name="$1" output="$2" words
  shift 2
  for words in "$@"; do
    if grep -q '^release=' <<< "$output" || ! grep -qF "$words" <<< "$output"; then
      echo "FAIL: $name: expected a refusal saying «${words}», got:"
      echo "$output"
      failures=$((failures + 1))
      return
    fi
  done
}

expect_output "a raised version with both notes is a release" \
  "$(gate_on_raise 1.6.0 2.0.0 'Novidades.' "What's new.")" "release=true"
expect_output "dropping the +N keeps the version: no release" \
  "$(gate_on_raise 1.6.0+240 1.6.0 'Novidades.' "What's new.")" "release=false"
expect_output "500 characters, accented ones counted once, are a release" \
  "$(gate_on_raise 1.6.0 2.0.0 "$(notes_of 500 é)" "$(notes_of 500 a)")" "release=true"
refuses "a raised version without notes names both" "$(gate_on_raise 1.6.0 2.0.0 - -)" "$pt" "$en"
refuses "a raised version with one note names the other" "$(gate_on_raise 1.6.0 2.0.0 'Novidades.' -)" "$en"
refuses "notes of 501 characters are refused" "$(gate_on_raise 1.6.0 2.0.0 "$(notes_of 501 a)" "What's new.")" "$pt has 501 characters"
refuses "an emptied note is refused" "$(gate_on_raise 1.6.0 2.0.0 'Novidades.' '')" "$en has 0 characters"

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

for base in 0000000000000000000000000000000000000000 deadbeef; do
  refuses "an unreadable base ${base} stops the gate" "$(cd "$repo" && bash "$gate" "$base" HEAD 2>&1)" "«${base}» is not a commit"
done

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
