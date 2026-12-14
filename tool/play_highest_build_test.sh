#!/usr/bin/env bash
set -u

script="$(cd "$(dirname "$0")" && pwd)/play_highest_build.sh"
dir="$(mktemp -d)"
mkdir "$dir/bin"

cat > "$dir/bin/gcloud" <<'STUB'
#!/usr/bin/env bash
if [ "$2" = "activate-service-account" ]; then
  echo "Activated service account credentials for: [ci@project.iam.gserviceaccount.com]"
  echo "Activated service account credentials for: [ci@project.iam.gserviceaccount.com]" >&2
else
  echo "token"
fi
STUB

cat > "$dir/bin/curl" <<'STUB'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do
  case "$1" in
    -o) body="$2"; shift ;;
    -X) method="$2"; shift ;;
    -*) ;;
    *) url="$1" ;;
  esac
  shift
done
case "$method $url" in
  "POST "*) echo '{"id":"e1"}' > "$body" ;;
  "GET "*/bundles) printf '%s' "$BUNDLES" > "$body" ;;
  *) : > "$body" ;;
esac
printf 200
STUB
chmod +x "$dir/bin/gcloud" "$dir/bin/curl"

failures=0

expect_highest() {
  local name="$1" bundles="$2" expected="$3" output
  output="$(BUNDLES="$bundles" PATH="$dir/bin:$PATH" PLAY_SERVICE_ACCOUNT_JSON='{}' bash "$script" 2>/dev/null)"
  if [ "$output" != "$expected" ]; then
    echo "FAIL: $name: expected «${expected}» alone on stdout, got:"
    echo "$output"
    failures=$((failures + 1))
  fi
}

expect_highest "the highest version code is the only thing on stdout" '{"bundles":[{"versionCode":38},{"versionCode":41},{"versionCode":40}]}' 41
expect_highest "an app with no bundle holds 0" '{}' 0

if [ "$failures" -gt 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
