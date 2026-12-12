# Test Infrastructure

**Engine**: Godot 4.7.2 (GDScript)
**Test framework**: the project's own headless runner (`tests/run_tests.gd`, `tests/run.sh`).
It stands in for gdUnit4, which the project config first named: the agents' network does not
reach gdUnit4's repository (the proxy refused it with 403 on 2026-12-12). Test names follow
the gdUnit4 convention, so a suite can move over by changing its base class and its assertion
calls.
**CI**: `.github/workflows/tests.yml`
**Set up**: 2026-12-12

## Running the tests

```
bash tests/run.sh                     # everything
bash tests/run.sh unit/party          # suites whose path contains "unit/party"
bash tests/run.sh runner_assertions_test.gd::test_assert_eq   # one suite, tests whose name contains it
```

Exit codes: 0 all passed. 1 a test failed or a suite would not load. 2 no test was found.
3 the engine printed a script error (a runtime error inside a test does not stop the engine,
and the runner alone would print PASS for it). 124 the run did not end within `TEST_TIME_LIMIT`
seconds (default 300): a parse error in the runner itself makes the engine sit without
quitting.

## Directory layout

```
tests/
  run.sh             # the command to use; it reads the engine's output as well as its exit code
  run_tests.gd       # finds *_test.gd under tests/, runs test_* methods
  support/           # test_case.gd, the base class and the assertions
  unit/[system]/     # isolated tests: formulas, state machines, rules
  integration/[system]/   # tests across systems, save and load
  smoke/             # critical-path list read by /smoke-check
production/qa/evidence/   # retained screenshots and sign-offs for visual and UI stories
```

## Writing a test

A suite is `tests/unit/[system]/[system]_[feature]_test.gd` and starts with
`extends "res://tests/support/test_case.gd"`. A test is a method named
`test_[scenario]_[expected]`, written arrange, act, assert. Assertions record a failure and
carry on, so one run shows every failed check. `before_each()` and `after_each()` are optional.
Put test data in the test or in a fixture file, never in shared mutable state, and free every
node a test creates (`node.free()`), as an orphan node is a leak.

## What the runner was seen to catch

Watched on 2026-12-12 by breaking each case on purpose and restoring it: a failing assertion
(exit 1), a suite that does not parse (exit 3), a script error inside a test that still printed
PASS (exit 3), and a filter that matches nothing (exit 2).

## Story type to test evidence

| Story type | Required evidence | Location |
|---|---|---|
| Logic | Automated unit test, must pass | `tests/unit/[system]/` |
| Integration | Integration test or a playtest document | `tests/integration/[system]/` |
| Visual/Feel | Retained screenshot and sign-off | `production/qa/evidence/` |
| UI | Retained screenshot of each screen touched | `production/qa/evidence/` |
| Config/Data | Smoke check pass | `production/qa/smoke-*.md` |

A parse check is not a run: anything the player can see is launched and photographed before
its story closes (`.claude/docs/run-and-observe.md`).

## CI

The suite runs on every push and pull request. A failed suite blocks merging. The workflow
downloads the engine from the official release and checks its SHA-512 against the release's own
list before running it.
