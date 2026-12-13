## Story 001: the engine's JSON facts the loader rests on (ADR-0007 Validation 1 to 5).
## Re-run on every engine upgrade. The three refused-write cases (Validation 6) are expected
## failures in `tests/support/selfcheck.sh`, because an engine error makes `run.sh` exit 3.
extends "res://tests/support/test_case.gd"


# Parses `text` with the engine's parser and returns the JSON object, or null on a parse error.
func _parse(text: String) -> Variant:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return null
	return json.data


func test_numbers_arrive_as_float_array_elements_too() -> void:
	var data: Dictionary = _parse('{"a": 3, "b": -0, "c": 1e2, "d": [1, 2, 4]}')

	assert_eq(typeof(data["a"]), TYPE_FLOAT)
	assert_eq(typeof(data["b"]), TYPE_FLOAT)
	assert_eq(typeof(data["c"]), TYPE_FLOAT)
	var elements: Array = data["d"]
	for element: Variant in elements:
		assert_eq(typeof(element), TYPE_FLOAT)


func test_repeated_key_keeps_the_last_value() -> void:
	var data: Dictionary = _parse('{"a": 1, "a": 2}')

	assert_eq(data["a"], 2.0)


func test_trailing_comma_is_accepted() -> void:
	assert_not_null(_parse('{"a": [1, 2,],}'))


func test_comment_is_refused() -> void:
	assert_null(_parse('{"a": 1 // note\n}'))
	assert_null(_parse('{"a": 1 /* note */}'))


func test_error_on_line_five_gives_error_line_four() -> void:
	var json: JSON = JSON.new()

	var status: int = json.parse('{\n"a": 1,\n"b": 2,\n"c": 3,\n"d" 4\n}')

	assert_ne(status, OK)
	assert_eq(json.get_error_line(), 4)


func test_two_to_the_53_plus_one_reads_as_two_to_the_53() -> void:
	var data: Dictionary = _parse('{"a": 9007199254740993}')

	assert_eq(data["a"], 9007199254740992.0)


func test_int_of_1e400_is_the_most_negative_64_bit_number() -> void:
	var data: Dictionary = _parse('{"a": 1e400}')
	var huge: float = data["a"]

	assert_eq(int(huge), -9223372036854775808)


func test_decimals_equal_their_literals() -> void:
	var data: Dictionary = _parse('{"a": 0.4, "b": 0.05, "c": 3.75}')

	assert_true(data["a"] == 0.4)
	assert_true(data["b"] == 0.05)
	assert_true(data["c"] == 3.75)


func test_has_on_a_whole_float_misses_an_int_array() -> void:
	var whole_values: Array = [1, 2, 4]
	var parsed: Array = _parse("[4]") as Array

	assert_false(whole_values.has(4.0))
	assert_false(whole_values.has(parsed[0]))
	assert_true(parsed[0] == 4)
