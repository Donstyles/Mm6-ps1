#!/usr/bin/env bash
# Runs the whole test suite headless and exits non-zero on a failed test, a suite that does not
# load, no test found, a script error or parse error anywhere in the output, or a hang.
# A script error inside a test does not stop the engine, and a parse error makes it sit
# without quitting, which is why the output is read and the run has a time limit.
#
# Usage: bash tests/run.sh [filter]     (filter: part of a suite path, or suite::test_name)
# Environment: GODOT (the engine binary, default `godot`), TEST_TIME_LIMIT (seconds, default 300)
set -u
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
limit="${TEST_TIME_LIMIT:-300}"
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

timeout "$limit" "$godot_bin" --headless --path . -s tests/run_tests.gd -- "$@" >"$log" 2>&1
status=$?
cat "$log"

if [ "$status" -eq 124 ]; then
  echo "TEST RUN FAILED: no end after ${limit} s (a parse error in the runner or a suite hangs the engine)"
  exit 124
fi
if grep -E -q "SCRIPT ERROR|Parse Error|Failed to load script|Compile Error" "$log"; then
  echo "TEST RUN FAILED: the engine reported a script error (see the lines above)"
  exit 3
fi
exit "$status"
