## Checks the assertions the other suites rely on, so a broken assertion cannot pass them.
extends "res://tests/support/test_case.gd"


func test_assert_eq_equal_values_records_nothing() -> void:
	# Arrange / Act
	var held: bool = assert_eq(3, 3)
	# Assert
	assert_true(held)
	assert_true(failures.is_empty(), "an equal pair must not record a failure")


func test_assert_eq_different_values_records_a_failure() -> void:
	# Arrange
	var probe: RefCounted = load("res://tests/support/test_case.gd").new()
	# Act
	var held: bool = probe.assert_eq(3, 4)
	# Assert
	assert_false(held)
	assert_eq(probe.failures.size(), 1)


func test_assert_eq_same_number_of_different_type_records_a_failure() -> void:
	var probe: RefCounted = load("res://tests/support/test_case.gd").new()
	probe.assert_eq(1, 1.0)
	assert_eq(probe.failures.size(), 1, "an int is not a float here")


func test_assert_almost_eq_inside_tolerance_holds() -> void:
	assert_almost_eq(0.1 + 0.2, 0.3, 0.000001)


func test_assert_almost_eq_outside_tolerance_records_a_failure() -> void:
	var probe: RefCounted = load("res://tests/support/test_case.gd").new()
	probe.assert_almost_eq(1.0, 1.5, 0.1)
	assert_eq(probe.failures.size(), 1)


func test_assert_null_and_not_null_agree() -> void:
	var probe: RefCounted = load("res://tests/support/test_case.gd").new()
	probe.assert_null(null)
	probe.assert_not_null(RefCounted.new())
	assert_true(probe.failures.is_empty())
	probe.assert_null(5)
	probe.assert_not_null(null)
	assert_eq(probe.failures.size(), 2)
