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
extends RefCounted

## What went wrong in the test now running, one line each. The runner clears it between tests.
var failures: Array[String] = []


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


func _fail(message: String) -> void:
	var where: String = ""
	var stack: Array = get_stack()
	# stack[0] is this function, stack[1] the assertion, stack[2] the test that called it.
	if stack.size() > 2:
		where = "line %d: " % int(stack[2]["line"])
	failures.append(where + message.strip_edges())
