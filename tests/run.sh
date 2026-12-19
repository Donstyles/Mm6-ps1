#!/usr/bin/env bash
# Runs the whole test suite headless and exits non-zero on a failed test, a suite that does not
# load, no test found, a script error or parse error anywhere in the output, a broken signal
# call, a call-stack fault, objects leaked at exit, or a hang.
# A script error inside a test does not stop the engine, and a parse error makes it sit
# without quitting, which is why the output is read and the run has a time limit.
# `--fixed-fps 60` gives every process frame a delta of 1/60 s and exactly one physics tick
# (measured in 4.7.2 headless; without it the ticks per frame vary), so frame-stepped tests
# see the same thing on every run.
#
# Usage: bash tests/run.sh [filter] [--suite=res://path.gd]
#   filter: part of a suite path, or suite::test_name
#   --suite: run that one file in place of the search (tests/support/selfcheck.sh uses it)
# Environment: GODOT (the engine binary, default `godot`), TEST_TIME_LIMIT (seconds, default 3600, a hang guard and never a judged time; a whole run took 353 s on 2026-12-14 with 3767 tests, over 900 s on a slow machine on 2026-12-17 with 4386, and over 1800 s on 2026-12-19 once hill_town_test.gd baked the town of story 058 inside it)
set -u
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
limit="${TEST_TIME_LIMIT:-3600}"
log="$(mktemp)"
# A throwaway user folder: `XDG_DATA_HOME` moves the engine's `user://` into it (probed on 4.7.2:
# `OS.get_user_data_dir()` follows it), so a test that boots App never reads or writes a real user
# file. Its path is exported as `TEST_USER_ROOT`; a Boot test fails when `user://` is outside it.
TEST_USER_ROOT="$(mktemp -d)"
export XDG_DATA_HOME="$TEST_USER_ROOT"
export TEST_USER_ROOT
trap 'rm -f "$log"; rm -rf "$TEST_USER_ROOT"' EXIT

timeout "$limit" "$godot_bin" --headless --fixed-fps 60 --path . -s tests/run_tests.gd -- "$@" >"$log" 2>&1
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
# Engine errors that are not script errors and do not fail a test by themselves (measured in
# 4.7.2): a signal emitted to a handler whose arguments do not fit is skipped with "Error calling
# from signal" (ADR-0006, Decision 10); a call stack past its limit prints "Stack underflow" or
# "Stack overflow" and the engine goes on; objects that hold each other are reported only at exit
# as "ObjectDB instances were leaked" (ADR-0005, Decision 11).
if grep -E -q "Error calling from signal|Stack underflow|Stack overflow|ObjectDB instances were leaked" "$log"; then
  echo "TEST RUN FAILED: the engine reported a broken signal call, a call-stack fault or leaked objects (see the lines above)"
  exit 3
fi
# An engine error that a script wrote on purpose or by misuse (`push_error`, a write to a
# read-only Array, a sealed record's refused write, ADR-0007 Decision 7) prints a line starting
# "ERROR:" and leaves every test passing. A suite that expects one is a selfcheck fixture.
if grep -E -q "^ERROR:" "$log"; then
  echo "TEST RUN FAILED: the engine wrote an error (see the ERROR lines above)"
  exit 3
fi
# Resources or RIDs left at exit are leaks the engine only warns about (code review, 2026-12-13).
if grep -E -q "^WARNING:.*(still in use at exit|leaked at exit)" "$log"; then
  echo "TEST RUN FAILED: the engine reported resources or RIDs left at exit (see the WARNING lines above)"
  exit 3
fi
exit "$status"
