#!/usr/bin/env bash
# Checks the paths of the test runner that a passing suite cannot show: a test past its frame
# limit, a runtime script error after an await, a signal emitted to a handler that does not fit,
# objects leaked at exit, a file that is not a test case, a filter that matches nothing, and the
# README's filter forms. Each case runs `tests/run.sh` and checks its
# exit code and the lines it printed. The fixtures live in tests/support/fixtures/ and do not
# end in `_test.gd`, so the normal run never picks them up.
#
# Usage: bash tests/support/selfcheck.sh     (exits 0 when every check holds, 1 otherwise)
set -u
cd "$(dirname "$0")/../.."
fixtures="res://tests/support/fixtures"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT
problems=0

# run_case NAME EXPECTED_EXIT ARGS...: runs tests/run.sh with ARGS and checks its exit code.
run_case() {
  local name="$1" expected="$2"
  shift 2
  bash tests/run.sh "$@" >"$out" 2>&1
  local status=$?
  if [ "$status" -eq "$expected" ]; then
    echo "ok      $name: exit $status"
  else
    echo "WRONG   $name: exit $status, expected $expected"
    sed 's/^/          | /' "$out"
    problems=$((problems + 1))
  fi
}

# expect_line NAME PATTERN [COUNT]: the last run printed PATTERN (an ERE) COUNT times (default:
# at least once). COUNT 0 means it must not appear.
expect_line() {
  local name="$1" pattern="$2" count="${3:-}"
  local seen
  seen="$(grep -E -c -- "$pattern" "$out")"
  if { [ -z "$count" ] && [ "$seen" -gt 0 ]; } || { [ -n "$count" ] && [ "$seen" -eq "$count" ]; }; then
    echo "ok      $name"
  else
    echo "WRONG   $name: \"$pattern\" printed $seen times, expected ${count:-at least 1}"
    problems=$((problems + 1))
  fi
}

run_case "a test past its frame limit fails the run" 1 "--suite=$fixtures/frame_limit_fixture.gd"
expect_line "the timed-out test names its limit" \
  "test_a_waits_past_its_frame_limit_fails did not finish within 5 frames" 1
expect_line "a test awaiting the tree directly times out too" \
  "test_b_waits_on_the_tree_past_its_frame_limit_fails did not finish within 3 frames" 1
expect_line "after_each runs after passed, failed and timed-out tests" "SELFCHECK after_each ran" 4
expect_line "the run goes on after an abandoned test" \
  "^PASS .*test_d_runs_after_the_abandoned_tests_passes" 1
expect_line "an abandoned test waiting on the tree wakes" "SELFCHECK woke after it was abandoned" 1
expect_line "an abandoned test never runs on past its next wait" "SELFCHECK LATE" 0

run_case "a script error after an await is caught" 3 "--suite=$fixtures/script_error_fixture.gd"
expect_line "the scan names the script error" "TEST RUN FAILED: the engine reported a script error" 1

run_case "a signal emitted to a handler that does not fit is caught" 3 "--suite=$fixtures/signal_mismatch_fixture.gd"
expect_line "the engine names the broken signal call" "Error calling from signal" 1
expect_line "the test itself still passed" "^PASS .*test_signal_with_wrong_argument_count_is_caught" 1
expect_line "the scan names the fault" "TEST RUN FAILED: the engine reported a broken signal call" 1

run_case "objects leaked at exit are caught" 3 "--suite=$fixtures/leak_fixture.gd"
expect_line "the engine names the leak" "ObjectDB instances were leaked" 1
expect_line "the scan names the fault" "TEST RUN FAILED: the engine reported a broken signal call" 1

run_case "RIDs leaked at exit are caught" 3 "--suite=res://tests/smoke/planted_rid_leak_fixture.gd"
expect_line "the engine names the RID leak" "RID allocations of type" 1

run_case "a refused write to a read-only array or a sealed record is caught" 3 "--suite=$fixtures/refused_writes_fixture.gd"
expect_line "the read-only array refuses the write" "ERROR: Array is in read-only state" 1
expect_line "the sealed record refuses the write" "ERROR: SealedRecordFixture is read-only: tell" 1
expect_line "the seal cannot be reopened" "ERROR: SealedRecordFixture: a sealed record cannot be reopened" 1
expect_line "every test itself still passed" "^PASS .*refused_writes_fixture" 3
expect_line "the scan names the fault" "TEST RUN FAILED: the engine wrote an error" 1

run_case "reading an unset nullable value is caught" 3 "--suite=$fixtures/unset_nullable_fixture.gd"
expect_line "the record writes the error" "ERROR: KnobsDef: reach_max read while unset" 1
expect_line "the test itself still passed" "^PASS .*unset_nullable_fixture" 1

run_case "reading the render knobs' unset room_light_reach_max is caught" 3 "--suite=$fixtures/render_unset_reach_fixture.gd"
expect_line "the render knobs write the error" "ERROR: RenderKnobs: room_light_reach_max read while unset" 1
expect_line "the test itself still passed" "^PASS .*render_unset_reach_fixture" 1

run_case "a file that is not a test case is broken" 1 "--suite=$fixtures/not_a_test_case_fixture.gd"
expect_line "the runner reports it as broken" "^BROKEN .*does not extend tests/support/test_case.gd" 1

run_case "a filter that matches nothing" 2 "no-suite-path-contains-this"
expect_line "the runner says no test ran" "NO TESTS RAN" 1

run_case "the path filter" 0 "unit/runner"
expect_line "it runs the runner suites" "^PASS +tests/unit/runner/"

run_case "the suite::test filter" 0 "runner_assertions_test.gd::test_assert_eq"
expect_line "it runs the three assert_eq tests" "^PASS +tests/unit/runner/runner_assertions_test.gd::test_assert_eq" 3
expect_line "it runs nothing else" "^PASS" 3

echo ""
if [ "$problems" -gt 0 ]; then
  echo "SELF-CHECK FAILED: $problems checks did not hold"
  exit 1
fi
echo "self-check passed"
