failures=0
errors="$(mktemp)"

expect_output() {
  if [ "$2" != "$3" ]; then
    echo "FAIL: $1: expected «$3», got:"
    echo "$2"
    failures=$((failures + 1))
  fi
}

refuses() {
  local name="$1" words="$2" output status
  shift 2
  output="$("$@" 2>"$errors")"
  status=$?
  if [ "$status" -eq 0 ] || [ -n "$output" ] || ! grep -F "::error::" "$errors" | grep -qF "$words"; then
    echo "FAIL: $name: expected a refusal saying «${words}» and nothing on stdout, got status ${status}:"
    echo "$output"
    cat "$errors"
    failures=$((failures + 1))
  fi
}

report() {
  if [ "$failures" -gt 0 ]; then
    echo "$failures failed"
    exit 1
  fi
  echo "all passed"
}
