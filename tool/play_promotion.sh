#!/usr/bin/env bash
set -uo pipefail

build="$1"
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
  [ "$status" -lt 300 ] || fail "$2 answered HTTP $status (a 403 means the service account lacks the right to manage releases; the owner grants it in the Play Console): $(head -c 300 "$work/body")"
}

holds() {
  ask GET "$api/$edit/tracks/$1"
  jq -e --arg build "$build" --arg statuses "$2" \
    '[.releases[]? | select(.status as $status | $statuses | split(" ") | index($status)) | .versionCodes[]?] | index($build)' "$work/body" > /dev/null
}

ask POST "$api"
edit="$(jq -er '.id' "$work/body")" || fail "no edit id came back."

if holds production "draft inProgress halted completed"; then
  promoted=true
elif holds alpha "inProgress completed"; then
  promoted=false
else
  fail "the closed test no longer serves build $build, and Play promotes only the build it serves: promote the newest rc, or cut a new one."
fi

ask GET "$api/$edit/listings"
languages="$(jq -r '[.listings[]?.language] | join(" ")' "$work/body")"
[ -n "$languages" ] || fail "the app has no store listing, so no language can take the notes."

curl -sS --connect-timeout 10 --max-time 60 -X DELETE -H "Authorization: Bearer $token" "$api/$edit" > /dev/null \
  || echo "::warning::Google Play: the read edit $edit could not be deleted; it expires by itself." >&2
printf 'promoted=%s\nlanguages=%s\n' "$promoted" "$languages"
