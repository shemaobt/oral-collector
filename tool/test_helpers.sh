failures=0

expect_output() {
  if [ "$2" != "$3" ]; then
    echo "FAIL: $1: expected «$3», got:"
    echo "$2"
    failures=$((failures + 1))
  fi
}

refuses() {
  local name="$1" output="$2" words
  shift 2
  for words in "::error::" "$@"; do
    if ! grep -qF "$words" <<< "$output"; then
      echo "FAIL: $name: expected a refusal saying «${words}», got:"
      echo "$output"
      failures=$((failures + 1))
      return
    fi
  done
}

report() {
  if [ "$failures" -gt 0 ]; then
    echo "$failures failed"
    exit 1
  fi
  echo "all passed"
}
