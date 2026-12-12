#!/usr/bin/env bash
set -uo pipefail

version="$1"
build="$2"
commit="$3"
tool="$(cd "$(dirname "$0")" && pwd)"
api=https://api.appstoreconnect.apple.com/v1
work="$(mktemp -d)"
with_apple='["WAITING_FOR_REVIEW","IN_REVIEW","ACCEPTED","PENDING_DEVELOPER_RELEASE","PENDING_APPLE_RELEASE"]'
sent='["WAITING_FOR_REVIEW","IN_REVIEW","ACCEPTED","PENDING_DEVELOPER_RELEASE","PENDING_APPLE_RELEASE","PROCESSING_FOR_DISTRIBUTION","READY_FOR_DISTRIBUTION","REPLACED_WITH_NEW_VERSION"]'

fail() {
  echo "::error::App Store Connect: $1" >&2
  exit 1
}

token="$(ruby "$tool/appstore_token.rb" "$APPSTORE_API_KEY_ID" "$APPSTORE_ISSUER_ID")" \
  || fail "the API token could not be signed from the key."

ask() {
  local status
  status="$(curl -sS -g --connect-timeout 10 --max-time 60 -o "$work/body" -w '%{http_code}' -H "Authorization: Bearer $token" "$1")" \
    || fail "no answer from $1."
  [ "$status" -lt 300 ] || fail "$1 answered HTTP $status: $(head -c 300 "$work/body")"
}

ask "$api/apps?filter[bundleId]=com.shema.oralCollector"
app_id="$(jq -er '[.data[] | select(.attributes.bundleId == "com.shema.oralCollector")][0].id' "$work/body")" \
  || fail "no app with bundle id com.shema.oralCollector is visible to this key."

ask "$api/apps/$app_id/appStoreVersions?filter[platform]=IOS&limit=200&include=build&fields[appStoreVersions]=versionString,appVersionState,createdDate,build&fields[builds]=version"
held="$(jq -r --arg version "$version" --argjson sent "$sent" '
  (.included // [] | map({key: .id, value: .attributes.version}) | from_entries) as $builds
  | .data[] | select(.attributes.versionString == $version and (.attributes.appVersionState as $state | $sent | index($state)))
  | "\(.attributes.appVersionState) \($builds[.relationships.build.data.id? // ""] // "none")"' "$work/body")"
if [ -n "$held" ]; then
  [ "${held#* }" = "$build" ] || fail "$version is already ${held% *} with build ${held#* }, not $build."
  echo "submitted=true"
  exit 0
fi

unsent="$(jq -r '.data[] | select(.attributes.appVersionState == "READY_FOR_REVIEW") | .attributes.versionString' "$work/body" | head -1)"
[ -z "$unsent" ] || fail "$unsent is READY_FOR_REVIEW: remove the unsent review submission in App Store Connect, then press again."

other="$(jq -r --arg version "$version" --argjson with_apple "$with_apple" '
  .data[] | select(.attributes.versionString != $version and (.attributes.appVersionState as $state | $with_apple | index($state)))
  | "\(.attributes.versionString) is \(.attributes.appVersionState)"' "$work/body" | head -1)"
[ -z "$other" ] || fail "$other: release or withdraw it in App Store Connect before sending $version."

newest="$(jq -er '.data | sort_by(.attributes.versionString | split(".") | map(tonumber? // 0)) | last | .id' "$work/body")" \
  || fail "the app has no App Store version to read its languages from."
ask "$api/appStoreVersions/$newest/appStoreVersionLocalizations?limit=200&fields[appStoreVersionLocalizations]=locale"
languages="$(jq -r '.data[].attributes.locale' "$work/body")"
notes="$(bash "$tool/notes_languages.sh" "$commit")"
missing="$(comm -23 <(sort <<< "$languages") <(sort <<< "$notes") | paste -sd, - | sed 's/,/, /g')"
[ -z "$missing" ] || fail "the listing holds languages without notes: $missing. Add fastlane/metadata/<language>/release_notes.txt for each, then cut a new rc."
printf 'submitted=false\nlanguages=%s\n' "$(paste -sd' ' - <<< "$languages")"
