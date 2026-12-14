#!/usr/bin/env bash
set -u

tool="$(cd "$(dirname "$0")" && pwd)"
. "$tool/test_helpers.sh"
dir="$(mktemp -d)"
mkdir "$dir/bin"

cat > "$dir/bin/fastlane" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$SENT"
exit "${FASTLANE_STATUS:-0}"
STUB
chmod +x "$dir/bin/fastlane"

production() {
  rm -f "$dir/sent"
  echo "Earlier step" > "$dir/summary"
  SENT="$dir/sent" GITHUB_STEP_SUMMARY="$dir/summary" PATH="$dir/bin:$PATH" bash "$tool/play_production.sh" 2000003 "$dir/notes"
}

sent() {
  awk -v flag="--$1" 'previous == flag { print; found = 1 } { previous = $0 } END { if (!found) print "unset" }' "$dir/sent"
}

managed_publishing="Google Play: build 2000003 is in review for production, for all users. With Managed publishing on, once Google approves it waits for your «Publish» in the Play Console's Publishing overview; with it off, it goes live as soon as Google approves."

production > /dev/null 2>&1
expect_output "the closed test's build is promoted to production as a complete release, sent for review or refused" \
  "$(printf '%s ' "$(sent track)" "$(sent track_promote_to)" "$(sent version_code)" "$(sent track_promote_release_status)" "$(sent rollout)" "$(sent changes_not_sent_for_review)" "$(sent rescue_changes_not_sent_for_review)")" \
  "alpha production 2000003 completed unset unset false "
expect_output "the summary says what happens next" "$(cat "$dir/summary")" "$(printf 'Earlier step\n%s' "$managed_publishing")"

expect_output "a failed promotion fails the step" "$(FASTLANE_STATUS=1 production > /dev/null 2>&1 || echo failed)" "failed"
expect_output "a failed promotion writes no summary" "$(cat "$dir/summary")" "Earlier step"
report
