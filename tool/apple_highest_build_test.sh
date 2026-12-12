#!/usr/bin/env bash
set -u

tool="$(cd "$(dirname "$0")" && pwd)"
. "$tool/test_helpers.sh"
dir="$(mktemp -d)"
mkdir "$dir/bin"
openssl ecparam -name prime256v1 -genkey -noout 2>/dev/null | openssl pkcs8 -topk8 -nocrypt -out "$dir/key.p8"

cat > "$dir/bin/curl" <<'STUB'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do
  case "$1" in
    -o) body="$2"; shift ;;
    -w|-H|--connect-timeout|--max-time) shift ;;
    -*) ;;
    *) url="$1" ;;
  esac
  shift
done
case "$url" in
  */apps?*) printf '%s' "$APPS" > "$body" ;;
  *"filter[app]=6740000000"*) printf '%s' "$BUILDS" > "$body" ;;
esac
printf '%s' "${STATUS:-200}"
STUB
chmod +x "$dir/bin/curl"

highest() {
  APPS="$1" BUILDS="$2" PATH="$dir/bin:$PATH" APPSTORE_API_KEY_ID=KID APPSTORE_ISSUER_ID=ISSUER \
    APPSTORE_API_PRIVATE_KEY="$(cat "$dir/key.p8")" bash "$tool/apple_highest_build.sh"
}

app='{"data":[{"id":"6740000001","attributes":{"bundleId":"com.shema.oralCollector.RecordingLiveActivityWidget"}},{"id":"6740000000","attributes":{"bundleId":"com.shema.oralCollector"}}]}'
expect_output "the highest build is the only thing on stdout" \
  "$(highest "$app" '{"data":[{"attributes":{"version":"53"}},{"attributes":{"version":"2000001"}},{"attributes":{"version":"240"}}]}' 2>/dev/null)" 2000001
expect_output "an app with no build holds 0" "$(highest "$app" '{"data":[]}' 2>/dev/null)" 0
refuses "a build that is not a number is refused" "not a number" \
  highest "$app" '{"data":[{"attributes":{"version":"1.4.0"}}]}'
refuses "an app the key cannot see is refused" "com.shema.oralCollector" highest '{"data":[]}' '{"data":[]}'
STATUS=401 refuses "an error answer is refused" "answered HTTP 401" highest "$app" '{"data":[]}'
report
