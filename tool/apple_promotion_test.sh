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
  *"/apps?filter"*) printf '%s' '{"data":[{"id":"6740000000","attributes":{"bundleId":"com.shema.oralCollector"}}]}' > "$body" ;;
  */apps/6740000000/appStoreVersions?*) printf '%s' "$VERSIONS" > "$body" ;;
  */appStoreVersions/"$NEWEST"/appStoreVersionLocalizations"?"*) printf '%s' "$LOCALES" > "$body" ;;
  */appStoreVersionLocalizations"?"*) printf '%s' '{"data":[{"attributes":{"locale":"ja"}}]}' > "$body" ;;
  *) printf '{"data":[]}' > "$body" ;;
esac
printf '%s' "${STATUS:-200}"
STUB
chmod +x "$dir/bin/curl"

repo="$(mktemp -d)"
git -C "$repo" init -q -b main
for language in pt-BR en-US es-MX; do
  mkdir -p "$repo/fastlane/metadata/$language"
  echo "Notes." > "$repo/fastlane/metadata/$language/release_notes.txt"
done
git -C "$repo" add -A
git -C "$repo" -c user.name=asc -c user.email=asc@test commit -q -m notes

version() {
  printf '{"id":"%s","attributes":{"versionString":"%s","appVersionState":"%s","createdDate":"%s"},"relationships":{"build":{"data":%s}}}' "$@"
}

versions() {
  local IFS=,
  printf '{"data":[%s],"included":[{"type":"builds","id":"b3","attributes":{"version":"2000003"}},{"type":"builds","id":"b9","attributes":{"version":"1060009"}}]}' "$*"
}

locales() {
  local IFS=, items=() locale
  for locale in "$@"; do items+=("{\"attributes\":{\"locale\":\"$locale\"}}"); done
  printf '{"data":[%s]}' "${items[*]}"
}

promotion() {
  (cd "$repo" && VERSIONS="$1" NEWEST="$2" LOCALES="$3" PATH="$dir/bin:$PATH" APPSTORE_API_KEY_ID=KID APPSTORE_ISSUER_ID=ISSUER \
    APPSTORE_API_PRIVATE_KEY="$(cat "$dir/key.p8")" bash "$tool/apple_promotion.sh" 2.0.0 2000003 HEAD)
}

live="$(version v16 1.6.0 READY_FOR_DISTRIBUTION 2026-10-01T10:00:00Z '{"type":"builds","id":"b9"}')"
older="$(version v15 1.5.0 REPLACED_WITH_NEW_VERSION 2026-08-01T10:00:00Z null)"

expect_output "a new version whose listing languages all have notes is submitted" \
  "$(promotion "$(versions "$older" "$live")" v16 "$(locales pt-BR en-US es-MX)" 2>/dev/null)" "$(printf 'submitted=false\nlanguages=pt-BR en-US es-MX')"
misdated="$(version v15 1.5.0 REPLACED_WITH_NEW_VERSION 2026-11-01T10:00:00-08:00 null)"
expect_output "the newest version is the highest, whatever its date says" \
  "$(promotion "$(versions "$misdated" "$live")" v16 "$(locales pt-BR)" 2>/dev/null)" "$(printf 'submitted=false\nlanguages=pt-BR')"
expect_output "the languages come from the newest version, not the first listed" \
  "$(promotion "$(versions "$live" "$older")" v16 "$(locales pt-BR en-US)" 2>/dev/null)" "$(printf 'submitted=false\nlanguages=pt-BR en-US')"
refuses "listing languages without notes are refused, named" "languages without notes: hi, ja" \
  promotion "$(versions "$live")" v16 "$(locales pt-BR hi en-US ja)"

editable="$(version v20 2.0.0 PREPARE_FOR_SUBMISSION 2026-12-12T10:00:00Z null)"
refuses "an editable 2.0.0 is the version whose languages count" "languages without notes: hi." \
  promotion "$(versions "$live" "$editable")" v20 "$(locales pt-BR hi)"

waiting="$(version v20 2.0.0 WAITING_FOR_REVIEW 2026-12-12T10:00:00Z '{"type":"builds","id":"b3"}')"
expect_output "2.0.0 already sent with this build needs nothing more" \
  "$(promotion "$(versions "$live" "$waiting")" v20 "$(locales ja)" 2>/dev/null)" "submitted=true"
reviewing="$(version v20 2.0.0 IN_REVIEW 2026-12-12T10:00:00Z '{"type":"builds","id":"b3"}')"
expect_output "2.0.0 in review with this build needs nothing more" \
  "$(promotion "$(versions "$live" "$reviewing")" v20 "$(locales ja)" 2>/dev/null)" "submitted=true"
released="$(version v20 2.0.0 READY_FOR_DISTRIBUTION 2026-12-12T10:00:00Z '{"type":"builds","id":"b3"}')"
expect_output "2.0.0 already released with this build needs nothing more" \
  "$(promotion "$(versions "$live" "$released")" v20 "$(locales ja)" 2>/dev/null)" "submitted=true"
unsent="$(version v19 1.9.0 READY_FOR_REVIEW 2026-12-01T10:00:00Z '{"type":"builds","id":"b9"}')"
refuses "a review submission left unsent is refused before anything is sent" "1.9.0 is READY_FOR_REVIEW: remove the unsent review submission" \
  promotion "$(versions "$live" "$unsent")" v19 "$(locales pt-BR)"
own_unsent="$(version v20 2.0.0 READY_FOR_REVIEW 2026-12-12T10:00:00Z '{"type":"builds","id":"b3"}')"
refuses "this version's own unsent submission is refused too" "2.0.0 is READY_FOR_REVIEW: remove the unsent review submission" \
  promotion "$(versions "$live" "$own_unsent")" v20 "$(locales pt-BR)"
in_flight="$(version v19 1.9.0 PENDING_DEVELOPER_RELEASE 2026-12-01T10:00:00Z '{"type":"builds","id":"b9"}')"
refuses "another version still with Apple is refused before anything is sent" "1.9.0 is PENDING_DEVELOPER_RELEASE" \
  promotion "$(versions "$live" "$in_flight")" v19 "$(locales pt-BR)"
pending="$(version v20 2.0.0 PENDING_DEVELOPER_RELEASE 2026-12-12T10:00:00Z '{"type":"builds","id":"b9"}')"
refuses "2.0.0 sent with another build is refused" "2.0.0 is already PENDING_DEVELOPER_RELEASE with build 1060009" \
  promotion "$(versions "$live" "$pending")" v20 "$(locales pt-BR)"

STATUS=401 refuses "an error answer is refused" "answered HTTP 401" promotion "$(versions "$live")" v16 "$(locales pt-BR)"
report
