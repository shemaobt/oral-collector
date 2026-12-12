#!/usr/bin/env bash
set -uo pipefail

tool="$(cd "$(dirname "$0")" && pwd)"
api=https://api.appstoreconnect.apple.com/v1
work="$(mktemp -d)"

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

ask "$api/builds?filter[app]=$app_id&sort=-uploadedDate&limit=200&fields[builds]=version"
jq -er '[.data[].attributes.version | tonumber] | max // 0' "$work/body" 2>/dev/null \
  || fail "the builds answer carries a version that is not a number."
