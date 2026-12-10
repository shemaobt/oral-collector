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

repo="$(repo_at 1.6.0)"
raise_to "$repo" 2.0.0
echo 'Novidades.' > "$repo/$pt"
echo "What's new." > "$repo/$en"
commit "$repo" bump
expect_output "a raised version with both notes is a release" \
  "$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)" "release=true"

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

repo="$(repo_at 1.6.0+240)"
raise_to "$repo" 1.6.0
echo 'Novidades.' > "$repo/$pt"
echo "What's new." > "$repo/$en"
commit "$repo" "the build number leaves the pubspec"
expect_output "dropping the +N keeps the version: no release" \
  "$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)" "release=false"

repo="$(repo_at 1.6.0)"
raise_to "$repo" 2.0.0
commit "$repo" "a bump with no note"
output="$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)"
status=$?
if [ "$status" -eq 0 ] || grep -q '^release=' <<< "$output"; then
  echo "FAIL: a raised version without notes fails the gate, got status ${status}:"
  echo "$output"
  failures=$((failures + 1))
fi
for note in "$pt" "$en"; do
  if ! grep -qF "$note" <<< "$output"; then
    echo "FAIL: a raised version without notes names ${note}, got:"
    echo "$output"
    failures=$((failures + 1))
  fi
done

repo="$(repo_at 1.6.0)"
raise_to "$repo" 2.0.0
echo 'Novidades.' > "$repo/$pt"
commit "$repo" "a bump with one note"
output="$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)"
status=$?
if [ "$status" -eq 0 ] || grep -q '^release=' <<< "$output" || ! grep -qF "$en" <<< "$output"; then
  echo "FAIL: a raised version with one note fails naming the other, got status ${status}:"
  echo "$output"
  failures=$((failures + 1))
fi

notes_of() {
  local text=""
  for _ in $(seq "$1"); do text+="$2"; done
  printf '%s' "$text"
}

refuses_notes() {
  local name="$1" pt_text="$2" en_text="$3" file="$4" length="$5" repo output status
  repo="$(repo_at 1.6.0)"
  raise_to "$repo" 2.0.0
  printf '%s\n' "$pt_text" > "$repo/$pt"
  printf '%s\n' "$en_text" > "$repo/$en"
  commit "$repo" "$name"
  output="$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || grep -q '^release=' <<< "$output" || ! grep -qF "$file" <<< "$output" || ! grep -qF "${length} characters" <<< "$output"; then
    echo "FAIL: $name: expected a refusal naming ${file} and ${length} characters, got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

refuses_notes "notes of 501 characters are refused" "$(notes_of 501 a)" "What's new." "$pt" 501
refuses_notes "an emptied note is refused" "Novidades." "" "$en" 0

repo="$(repo_at 1.6.0)"
raise_to "$repo" 2.0.0
notes_of 500 é > "$repo/$pt"
notes_of 500 a > "$repo/$en"
commit "$repo" "notes of exactly 500 characters"
expect_output "500 characters, accented ones counted once, are a release" \
  "$(cd "$repo" && bash "$gate" HEAD~1 HEAD 2>&1)" "release=true"

repo="$(repo_at 1.6.0)"
for base in 0000000000000000000000000000000000000000 deadbeef; do
  output="$(cd "$repo" && bash "$gate" "$base" HEAD 2>&1)"
  status=$?
  if [ "$status" -eq 0 ] || grep -q '^release=' <<< "$output"; then
    echo "FAIL: an unreadable base ${base} fails the gate instead of deciding, got status ${status}:"
    echo "$output"
    failures=$((failures + 1))
  fi
done

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
