#!/usr/bin/env sh
# Walks the main journey on the connected device in profile mode and writes
# build/journey_speed.json. Never against production: BACKEND_URL is required.
# Optional DEVICE picks the device (`flutter devices`).
# «Cortar» needs the newest recording's audio: on the hand-test stack it points
# to localhost:8046, so serve any .m4a there (`python3 -m http.server 8046` in a
# folder holding fake.m4a) and run `adb reverse tcp:8046 tcp:8046`.
# flutter drive reinstalls the app: never on a phone holding unsent recordings.
set -eu

if [ -z "${BACKEND_URL:-}" ]; then
  echo "BACKEND_URL is required: without it the build talks to production." >&2
  exit 1
fi
host=${BACKEND_URL#*://}
host=${host%%/*}
host=${host##*@}
host=${host%%:*}
case "$host" in
  localhost) ;;
  *[!0-9.]*) local_api=no ;;
  127.* | 10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) ;;
  *) local_api=no ;;
esac
if [ "${local_api:-yes}" = no ]; then
  echo "BACKEND_URL must be a local API (localhost, 127.x, 10.x, 172.16-31.x or 192.168.x): $BACKEND_URL is not." >&2
  exit 1
fi
if [ -z "${JOURNEY_EMAIL:-}" ] || [ -z "${JOURNEY_PASSWORD:-}" ]; then
  echo "JOURNEY_EMAIL and JOURNEY_PASSWORD are required: the test account signs in." >&2
  exit 1
fi

if [ -d .fvm ] && command -v fvm >/dev/null 2>&1; then
  flutter="fvm flutter"
else
  flutter="flutter"
fi

# Unquoted on purpose: $flutter is a command plus its optional prefix word.
# shellcheck disable=SC2086
$flutter drive --profile --no-dds \
  ${DEVICE:+-d "$DEVICE"} \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/main_journey_test.dart \
  --dart-define=BACKEND_URL="$BACKEND_URL" \
  --dart-define=JOURNEY_EMAIL="$JOURNEY_EMAIL" \
  --dart-define=JOURNEY_PASSWORD="$JOURNEY_PASSWORD"

echo "Summary: build/journey_speed.json"
