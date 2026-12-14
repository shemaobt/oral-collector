#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/production_release.sh"
source "$(dirname "$0")/test_helpers.sh"

commit_on() {
  git -C "$1" add -A
  git -C "$1" -c user.name=prod -c user.email=prod@test commit -q --allow-empty -m "$2"
}

write_notes() {
  mkdir -p "$1/fastlane/metadata/pt-BR" "$1/fastlane/metadata/en-US"
  printf '%s' "$2" > "$1/fastlane/metadata/pt-BR/release_notes.txt"
  printf '%s' "$3" > "$1/fastlane/metadata/en-US/release_notes.txt"
}

repo_with_rc() {
  local dir
  dir="$(mktemp -d)"
  git -C "$dir" init -q -b main
  write_notes "$dir" "Novidades." "What's new."
  commit_on "$dir" "1.6.0"
  git -C "$dir" tag v1.6.0
  git -C "$dir" tag v1.6.0-rc.2
  commit_on "$dir" "2.0.0"
  git -C "$dir" tag v2.0.0-rc.3
  echo "$dir"
}

release_in() {
  (cd "$1" && bash "$script" "$2" main)
}

repo="$(repo_with_rc)"
rc_commit="$(git -C "$repo" rev-parse HEAD)"
expect_output "rc.3 of 2.0.0 is released as v2.0.0 with its own build number" "$(release_in "$repo" v2.0.0-rc.3)" \
  "$(printf 'tag=v2.0.0\nbuild_number=2000003\ncommit=%s\ntagged=false\nprevious=v1.6.0\nweb_published=false' "$rc_commit")"

git -C "$repo" tag v2.0.0
expect_output "v2.0.0 already on the rc's commit resumes the release" "$(release_in "$repo" v2.0.0-rc.3)" \
  "$(printf 'tag=v2.0.0\nbuild_number=2000003\ncommit=%s\ntagged=true\nprevious=v1.6.0\nweb_published=false' "$rc_commit")"

git -C "$repo" tag web-2026-12-12.1 "$rc_commit"
expect_output "a web tag on the rc's commit means its web is already published" \
  "$(release_in "$repo" v2.0.0-rc.3 | sed -n 's/^web_published=//p')" "true"

repo="$(repo_with_rc)"
git -C "$repo" tag v2.0.0 HEAD~1
refuses "v2.0.0 on another commit is refused" "v2.0.0 already exists on another commit" release_in "$repo" v2.0.0-rc.3

refuses "an input that is not an rc tag is refused" "«v2.0.0» is not a test release tag" release_in "$(repo_with_rc)" v2.0.0
refuses "an rc tag that does not exist is refused" "v2.0.0-rc.4 does not exist" release_in "$(repo_with_rc)" v2.0.0-rc.4

repo="$(repo_with_rc)"
git -C "$repo" tag v3.0.0 HEAD~1
git -C "$repo" tag v1.9.0-rc.1 HEAD~1
git -C "$repo" tag web-2026-12-12.1 HEAD~1
expect_output "a web tag on another commit does not count as this web" \
  "$(release_in "$repo" v2.0.0-rc.3 | sed -n 's/^web_published=//p')" "false"
expect_output "the previous release is the highest vX.Y.Z below this one" \
  "$(release_in "$repo" v2.0.0-rc.3 | sed -n 's/^previous=//p')" "v1.6.0"

repo="$(mktemp -d)"
git -C "$repo" init -q -b main
write_notes "$repo" "Novidades." "What's new."
commit_on "$repo" first
git -C "$repo" tag v1.0.0-rc.1
expect_output "the first release has no previous one" \
  "$(release_in "$repo" v1.0.0-rc.1 | grep -c '^previous=$')" "1"

notes_at_rc() {
  local repo
  repo="$(repo_with_rc)"
  git -C "$repo" tag -d v2.0.0-rc.3 > /dev/null
  write_notes "$repo" "$1" "$2"
  [ "$3" = keep ] || mv "$repo/fastlane/metadata/$3/release_notes.txt" "$repo/fastlane/metadata/$3/keywords.txt"
  [ -z "${5:-}" ] || { mkdir -p "$repo/fastlane/metadata/$5"; printf '%s' "${6-}" > "$repo/fastlane/metadata/$5/release_notes.txt"; }
  commit_on "$repo" "rc notes"
  git -C "$repo" tag v2.0.0-rc.3
  write_notes "$repo" "${4-Novidades.}" "What's new."
  commit_on "$repo" "after the rc"
  release_in "$repo" v2.0.0-rc.3
}

long="$(printf 'a%.0s' $(seq 501))"
refuses "a language folder without notes at the rc is refused" "pt-BR has no release_notes.txt" notes_at_rc "Novidades." "What's new." pt-BR
refuses "the en-US folder without notes is refused too" "en-US has no release_notes.txt" notes_at_rc "Novidades." "What's new." en-US
refuses "empty notes at the rc are refused" "en-US/release_notes.txt has 0 characters" notes_at_rc "Novidades." "" keep
refuses "notes over 500 at the rc are refused" "pt-BR/release_notes.txt has 501 characters" notes_at_rc "$long" "What's new." keep
expect_output "500 accented characters pass" \
  "$(notes_at_rc "$(printf 'é%.0s' $(seq 500))" "What's new." keep | sed -n 's/^tag=//p')" "v2.0.0"
refuses "every language folder is checked, not a fixed list" "es-MX/release_notes.txt has 0 characters" \
  notes_at_rc "Novidades." "What's new." keep "Novidades." es-MX ""
refuses "every language without notes is named at once" "hi/release_notes.txt has 0 characters; fastlane/metadata/pt-BR/release_notes.txt has 501 characters" \
  notes_at_rc "$long" "What's new." keep "Novidades." hi ""
expect_output "a third language with notes passes" \
  "$(notes_at_rc "Novidades." "What's new." keep "Novidades." es-MX "Nuevo." | sed -n 's/^tag=//p')" "v2.0.0"

repo="$(repo_with_rc)"
git -C "$repo" tag -d v2.0.0-rc.3 > /dev/null
echo "© Shema" > "$repo/fastlane/metadata/copyright.txt"
commit_on "$repo" "a file beside the languages"
git -C "$repo" tag v2.0.0-rc.3
expect_output "a file beside the language folders is not a language" \
  "$(release_in "$repo" v2.0.0-rc.3 | sed -n 's/^tag=//p')" "v2.0.0"

repo="$(mktemp -d)"
git -C "$repo" init -q -b main
commit_on "$repo" "no notes"
git -C "$repo" tag v1.0.0-rc.1
refuses "an rc without any notes folder is refused" "no fastlane/metadata/<language>/release_notes.txt" release_in "$repo" v1.0.0-rc.1

expect_output "notes broken after the rc do not matter" \
  "$(notes_at_rc "Novidades." "What's new." keep "" | sed -n 's/^tag=//p')" "v2.0.0"

repo_with_workflow() {
  local repo
  repo="$(repo_with_rc)"
  git -C "$repo" tag -d v2.0.0-rc.3 > /dev/null
  mkdir -p "$repo/.github/workflows"
  echo "one" > "$repo/.github/workflows/deploy-web.yml"
  commit_on "$repo" "workflows of the rc"
  git -C "$repo" tag v2.0.0-rc.3
  echo "$repo"
}

new_rc="Cut a new rc from main with the Release workflow's button, test it, promote it."

repo="$(repo_with_workflow)"
echo "two" > "$repo/.github/workflows/deploy-web.yml"
commit_on "$repo" "a workflow changed"
refuses "a workflow changed on main after the rc is refused by name" ".github/workflows/deploy-web.yml. $new_rc" release_in "$repo" v2.0.0-rc.3

repo="$(repo_with_workflow)"
echo "new" > "$repo/.github/workflows/extra.yml"
commit_on "$repo" "a workflow added"
refuses "a workflow added on main after the rc is refused" ".github/workflows/extra.yml. $new_rc" release_in "$repo" v2.0.0-rc.3

repo="$(repo_with_workflow)"
git -C "$repo" mv .github/workflows/deploy-web.yml .github/workflows/web.yml
commit_on "$repo" "a workflow renamed"
refuses "a workflow removed by a rename counts too" ".github/workflows/deploy-web.yml .github/workflows/web.yml. $new_rc" release_in "$repo" v2.0.0-rc.3

repo="$(repo_with_workflow)"
rc_commit="$(git -C "$repo" rev-parse HEAD)"
mkdir -p "$repo/.github/actions/setup" "$repo/lib"
echo "action" > "$repo/.github/actions/setup/action.yml"
echo "code" > "$repo/lib/main.dart"
commit_on "$repo" "outside the workflows"
expect_output "a difference outside the workflows changes nothing" "$(release_in "$repo" v2.0.0-rc.3)" \
  "$(printf 'tag=v2.0.0\nbuild_number=2000003\ncommit=%s\ntagged=false\nprevious=v1.6.0\nweb_published=false' "$rc_commit")"

repo="$(repo_with_workflow)"
git -C "$repo" tag v2.0.0
git -C "$repo" tag web-2026-12-14.1
echo "two" > "$repo/.github/workflows/deploy-web.yml"
commit_on "$repo" "a workflow changed"
expect_output "with both tags already on the rc's commit nothing is left to tag" \
  "$(release_in "$repo" v2.0.0-rc.3 | grep -E '^(tagged|web_published)=')" "$(printf 'tagged=true\nweb_published=true')"

git -C "$repo" tag -d web-2026-12-14.1 > /dev/null
refuses "the web still to tag is refused even with v2.0.0 in place" ".github/workflows/deploy-web.yml. $new_rc" release_in "$repo" v2.0.0-rc.3

repo="$(repo_with_workflow)"
git -C "$repo" tag web-2026-12-14.1
echo "two" > "$repo/.github/workflows/deploy-web.yml"
commit_on "$repo" "a workflow changed"
refuses "v2.0.0 still to tag is refused even with the web published" ".github/workflows/deploy-web.yml. $new_rc" release_in "$repo" v2.0.0-rc.3

report
