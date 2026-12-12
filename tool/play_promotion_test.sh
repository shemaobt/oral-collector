#!/usr/bin/env bash
set -u

tool="$(cd "$(dirname "$0")" && pwd)"
. "$tool/test_helpers.sh"
dir="$(mktemp -d)"
mkdir "$dir/bin"

cat > "$dir/bin/gcloud" <<'STUB'
#!/usr/bin/env bash
[ "$2" = "activate-service-account" ] && echo "Activated service account" || echo "token"
STUB

cat > "$dir/bin/curl" <<'STUB'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do
  case "$1" in
    -o) body="$2"; shift ;;
    -X) method="$2"; shift ;;
    -w|-H|--connect-timeout|--max-time) shift ;;
    -*) ;;
    *) url="$1" ;;
  esac
  shift
done
case "$method $url" in
  "POST "*) echo '{"id":"e1"}' > "${body:-/dev/null}" ;;
  "GET "*/tracks/production) printf '%s' "$PRODUCTION" > "$body" ;;
  "GET "*/listings) printf '%s' "$LISTINGS" > "$body" ;;
  "GET "*/tracks/alpha) printf '%s' "$ALPHA" > "$body"; STATUS="${ALPHA_STATUS:-${STATUS:-}}" ;;
esac
printf '%s' "${STATUS:-200}"
STUB
chmod +x "$dir/bin/gcloud" "$dir/bin/curl"

promotion() {
  LISTINGS="${LISTINGS:-$(printf '{"listings":[{"language":"%s"},{"language":"%s"}]}' pt-BR hi-IN)}" PRODUCTION="$1" ALPHA="$2" PATH="$dir/bin:$PATH" PLAY_SERVICE_ACCOUNT_JSON='{}' bash "$tool/play_promotion.sh" 2000003
}

serving() {
  printf '{"track":"%s","releases":[{"status":"%s","versionCodes":["%s"]}]}' "$1" "$2" "$3"
}

expect_output "production already holding the build needs no promotion" \
  "$(promotion "$(serving production draft 2000003)" "$(serving alpha completed 2000004)" 2>/dev/null)" "$(printf 'promoted=true\nlanguages=pt-BR hi-IN')"
expect_output "the build the closed test serves is promoted" \
  "$(promotion "$(serving production completed 1060001)" "$(serving alpha completed 2000003)" 2>/dev/null)" "$(printf 'promoted=false\nlanguages=pt-BR hi-IN')"
expect_output "a production track with no release yet takes the promotion" \
  "$(promotion '{"track":"production"}' "$(serving alpha completed 2000003)" 2>/dev/null)" "$(printf 'promoted=false\nlanguages=pt-BR hi-IN')"
LISTINGS='{}' refuses "a Play app with no listing is refused" "no store listing" \
  promotion "$(serving production draft 2000003)" '{}'
refuses "a build the closed test no longer serves is refused" "promote the newest rc, or cut a new one" \
  promotion "$(serving production completed 1060001)" "$(serving alpha completed 2000004)"
refuses "a build the closed test holds but halted is refused" "promote the newest rc, or cut a new one" \
  promotion "$(serving production completed 1060001)" "$(serving alpha halted 2000003)"
ALPHA_STATUS=500 refuses "an error answer on the closed test is refused" "answered HTTP 500" \
  promotion "$(serving production completed 1060001)" "$(serving alpha completed 2000003)"
STATUS=403 refuses "an error answer is refused" "answered HTTP 403" promotion '{}' '{}'
report
