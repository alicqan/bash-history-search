#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/history_format.sh
source "$ROOT/lib/history_format.sh"

failures=0

check() {
  local label=$1 actual=$2 expected=$3
  if [[ $actual != "$expected" ]]; then
    printf 'FAIL %s\n expected: %s\n actual: %s\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  else
    printf 'ok %s\n' "$label"
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/history" <<'HIST'
#1700000000
ls -la
#1700000100
git status
#1700000200
ls -la
#1700000300
git status
#1700000400
echo hello
HIST

collected=$(history_collect "$tmp/history")
check "collect line count" "$(printf '%s\n' "$collected" | wc -l | tr -d ' ')" "5"
check "first timestamp" "$(printf '%s\n' "$collected" | head -n 1 | cut -f1)" "1700000000"

if history_match "git status" "GIT"; then
  check "case insensitive match" "yes" "yes"
else
  check "case insensitive match" "no" "yes"
fi

plain=$("$ROOT/bash_history_search.sh" --file "$tmp/history" --query git --limit 5)
check "query collapses repeated command" "$plain" "git status"

deduped=$("$ROOT/bash_history_search.sh" --file "$tmp/history" --limit 10)
check "dedupe count" "$(printf '%s\n' "$deduped" | wc -l | tr -d ' ')" "3"

stamped=$("$ROOT/bash_history_search.sh" --file "$tmp/history" --query hello --timestamps)
check "timestamped row contains command" "$(printf '%s\n' "$stamped" | grep -c 'echo hello')" "1"

empty="$tmp/empty-history"
: > "$empty"
empty_out=$("$ROOT/bash_history_search.sh" --file "$empty" --limit 3)
check "empty history prints nothing" "$empty_out" ""

if ((failures > 0)); then
  printf '%d test(s) failed\n' "$failures"
  exit 1
fi

printf 'all tests passed\n'
