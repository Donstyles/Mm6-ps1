## Base class of every test suite: holds the assertions and the failures they collect.
##
## A suite is a file named `[system]_[feature]_test.gd` under `tests/unit/` or
## `tests/integration/` that extends this class. Each method named `test_[scenario]_[expected]`
## is one test. `before_each()` and `after_each()` are optional and run around every test.
## The names follow `.claude/rules/test-standards.md`, so a suite can move to gdUnit4 later
## by changing its base class and its assertion calls.
##
## Assertions never stop a test: they record a failure and return false, so one run shows
## every failure in a test, not only the first.
##
## The runner makes a new instance of the suite for every test, so members start fresh in each.
## Any test or hook may `await`: the runner lets frames pass until it returns, up to
## `frame_limit` frames. `scene_root`, `frames()` and `physics_frames()` work only while the
## runner is running a test.
extends RefCounted

const FrameClock = preload("res://tests/support/frame_clock.gd")

## What went wrong in the test now running, one line each.
var failures: Array[String] = []

## Process frames that each of `before_each()`, the test and `after_each()` may take before it
## fails with "did not finish within N frames" and is abandoned. Set it in `_init()` for a whole
## suite, or in a test or hook before its first `await` for that test alone.
var frame_limit: int = 600

## A node inside the tree for the length of one test, empty when the test starts and freed with
## everything under it when the test ends, failed or not. Made on first use. Null outside a test.
var scene_root: Node:
	get = _get_scene_root

var _tree: SceneTree = null
var _scene_root: Node = null
var _clock: FrameClock = null
var _limbo: Signal


## Runs before every test. Override it; it may `await`.
func before_each() -> void:
	pass


## Runs after every test, also one that failed or ran out of frames. Override it; it may `await`.
func after_each() -> void:
	pass


## Waits until `n` process frames have run every node's `_process`. Returns at once for n <= 0.
func frames(n: int) -> void:
	if n <= 0:
		return
	var clock: FrameClock = _get_clock()
	if clock == null:
		await _limbo
		return
	for i: int in n:
		await clock.processed


## Waits until `n` physics ticks have run every node's `_physics_process`. Returns at once for
## n <= 0.
func physics_frames(n: int) -> void:
	if n <= 0:
		return
	var clock: FrameClock = _get_clock()
	if clock == null:
		await _limbo
		return
	for i: int in n:
		await clock.physics_processed


## Records a failure unless `condition` holds.
func assert_true(condition: bool, message: String = "expected true") -> bool:
	if not condition:
		_fail(message)
	return condition


## Records a failure unless `condition` is false.
func assert_false(condition: bool, message: String = "expected false") -> bool:
	if condition:
		_fail(message)
	return not condition


## Records a failure unless `actual == expected`. Both values are shown in the failure.
func assert_eq(actual: Variant, expected: Variant, message: String = "") -> bool:
	var same: bool = typeof(actual) == typeof(expected) and actual == expected
	if not same:
		_fail("%s expected %s, got %s" % [message, var_to_str(expected), var_to_str(actual)])
	return same


## Records a failure unless `actual != unexpected`.
func assert_ne(actual: Variant, unexpected: Variant, message: String = "") -> bool:
	var same: bool = typeof(actual) == typeof(unexpected) and actual == unexpected
	if same:
		_fail("%s expected anything but %s" % [message, var_to_str(unexpected)])
	return not same


## Records a failure unless `actual` is within `tolerance` of `expected` (both numbers).
func assert_almost_eq(actual: float, expected: float, tolerance: float, message: String = "") -> bool:
	var near: bool = absf(actual - expected) <= tolerance
	if not near:
		_fail("%s expected %s within %s, got %s" % [message, expected, tolerance, actual])
	return near


## Records a failure unless `actual` is null.
func assert_null(actual: Variant, message: String = "expected null") -> bool:
	if actual != null:
		_fail("%s (got %s)" % [message, var_to_str(actual)])
	return actual == null


## Records a failure when `actual` is null.
func assert_not_null(actual: Variant, message: String = "expected a value, got null") -> bool:
	if actual == null:
		_fail(message)
	return actual != null


## Records a failure unless `actual` is at least `floor_value`.
func assert_ge(actual: float, floor_value: float, message: String = "") -> bool:
	if actual < floor_value:
		_fail("%s expected at least %s, got %s" % [message, floor_value, actual])
	return actual >= floor_value


## Records a failure unless `actual` is at most `ceiling_value`.
func assert_le(actual: float, ceiling_value: float, message: String = "") -> bool:
	if actual > ceiling_value:
		_fail("%s expected at most %s, got %s" % [message, ceiling_value, actual])
	return actual <= ceiling_value


## Records a failure unconditionally: for a branch that must never be reached.
func fail(message: String) -> void:
	_fail(message)


## Called by the runner before the test: `tree` is the running tree, `limbo` a signal that never
## fires, where a test that was abandoned and woke later is parked if it waits again.
func _open(tree: SceneTree, limbo: Signal) -> void:
	_tree = tree
	_limbo = limbo


## Called by the runner after the test: frees `scene_root` and the frame clock. A coroutine
## still waiting on the clock is dropped with it and never resumes.
func _close() -> void:
	_tree = null
	if is_instance_valid(_clock):
		_clock.free()
	if is_instance_valid(_scene_root):
		_scene_root.free()
	_clock = null
	_scene_root = null


func _get_scene_root() -> Node:
	if _scene_root == null and _tree != null:
		_scene_root = Node.new()
		_scene_root.name = "TestSceneRoot"
		_tree.root.add_child(_scene_root)
	return _scene_root


func _get_clock() -> FrameClock:
	if _clock == null and _tree != null:
		_clock = FrameClock.new()
		_tree.root.add_child(_clock)
	return _clock


func _fail(message: String) -> void:
	var where: String = ""
	var stack: Array = get_stack()
	# stack[0] is this function, stack[1] the assertion, stack[2] the test that called it.
	if stack.size() > 2:
		where = "line %d: " % int(stack[2]["line"])
	failures.append(where + message.strip_edges())
