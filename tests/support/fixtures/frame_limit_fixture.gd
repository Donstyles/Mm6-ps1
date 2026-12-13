## Fixture for `tests/support/selfcheck.sh`, not a suite: its name does not end in `_test.gd`,
## so the normal run skips it. Two tests run past their frame limit and must fail; the tests
## after them must pass, see an empty `scene_root`, and never see a late report.
##
## An abandoned coroutine dies with its suite instance once the runner lets go of it, so the
## two slow tests keep their instance alive here on purpose: that is the case where the runner's
## freeing of the frame clock, and its parking of a woken test, have to hold.
extends "res://tests/support/test_case.gd"

# Keeps the instances of the abandoned tests alive until the last test lets them go.
static var _kept_alive: Array[RefCounted] = []


func after_each() -> void:
	print("SELFCHECK after_each ran")


func test_a_waits_past_its_frame_limit_fails() -> void:
	_kept_alive.append(self)
	frame_limit = 5
	scene_root.add_child(Node.new())
	await frames(15)
	print("SELFCHECK LATE: a test resumed after it was abandoned")


func test_b_waits_on_the_tree_past_its_frame_limit_fails() -> void:
	_kept_alive.append(self)
	frame_limit = 3
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in 10:
		await tree.process_frame
	print("SELFCHECK woke after it was abandoned")
	await frames(1)
	print("SELFCHECK LATE: an abandoned test was not parked")


func test_c_records_a_failure_fails() -> void:
	fail("expected failure")


func test_d_runs_after_the_abandoned_tests_passes() -> void:
	assert_eq(scene_root.get_child_count(), 0)
	await frames(20)
	assert_true(failures.is_empty())
	_kept_alive.clear()
