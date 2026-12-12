## Checks that `before_each()` and `after_each()` run around every test, as coroutines too.
extends "res://tests/support/test_case.gd"

# Counted across the suite's instances: the runner makes one instance per test.
static var _before_runs: int = 0
static var _after_runs: int = 0

var _prepared: bool = false


func before_each() -> void:
	await frames(1)
	_before_runs += 1
	_prepared = true


func after_each() -> void:
	await frames(1)
	_after_runs += 1


func test_before_each_has_run_for_this_test_sets_member() -> void:
	assert_true(_prepared, "before_each must run, and finish, before the test")


func test_after_each_has_run_for_every_earlier_test_counts_match() -> void:
	assert_eq(_before_runs, _after_runs + 1, "after_each missed an earlier test")


func test_hooks_run_again_for_another_test_counts_match() -> void:
	assert_true(_prepared)
	assert_eq(_before_runs, _after_runs + 1, "after_each missed an earlier test")
