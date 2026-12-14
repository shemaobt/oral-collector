#!/usr/bin/env bash
set -euo pipefail

build="$1"
notes="$2"

fastlane supply \
  --package_name com.shema.oralCollector \
  --track alpha \
  --track_promote_to production \
  --version_code "$build" \
  --track_promote_release_status completed \
  --rescue_changes_not_sent_for_review false \
  --metadata_path "$notes" \
  --skip_upload_apk true \
  --skip_upload_aab true \
  --skip_upload_metadata true \
  --skip_upload_images true \
  --skip_upload_screenshots true

echo "Google Play: build $build is in review for production, for all users. With Managed publishing on, once Google approves it waits for your «Publish» in the Play Console's Publishing overview; with it off, it goes live as soon as Google approves." >> "$GITHUB_STEP_SUMMARY"
