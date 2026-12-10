#!/usr/bin/env bash
set -uo pipefail

api=https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.shema.oralCollector/edits
work="$(mktemp -d)"

fail() {
  echo "::error::Google Play: $1" >&2
  exit 1
}

printf '%s' "$PLAY_SERVICE_ACCOUNT_JSON" > "$work/account.json"
gcloud auth activate-service-account --key-file="$work/account.json" --quiet >&2 \
  || fail "the service account could not sign in."
token="$(gcloud auth print-access-token --scopes=https://www.googleapis.com/auth/androidpublisher)" \
  || fail "no access token for the androidpublisher scope."

ask() {
  local status
  status="$(curl -sS --connect-timeout 10 --max-time 60 -o "$work/body" -w '%{http_code}' -X "$1" -H "Authorization: Bearer $token" -H 'Content-Length: 0' "$2")" \
    || fail "no answer from $2."
  [ "$status" -lt 300 ] || fail "$2 answered HTTP $status (a 403 means the service account lacks the right to read the app; Henok grants it in the Play Console): $(head -c 300 "$work/body")"
}

ask POST "$api"
edit="$(jq -er '.id' "$work/body")" || fail "no edit id came back."

ask GET "$api/$edit/bundles"
highest="$(jq -er '[.bundles[]?.versionCode] | max // 0' "$work/body")" \
  || fail "the bundles answer carries a version code that is not a number."

curl -sS --connect-timeout 10 --max-time 60 -X DELETE -H "Authorization: Bearer $token" "$api/$edit" > /dev/null \
  || echo "::warning::Google Play: the read edit $edit could not be deleted; it expires by itself." >&2
echo "$highest"
