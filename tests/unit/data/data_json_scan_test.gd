## Story 002: JsonScan finds each repeated key and trailing comma with its line.
extends "res://tests/support/test_case.gd"


func test_repeated_key_at_top_level_is_found_with_its_line() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{\n"a": 1,\n"b": 2,\n"a": 3\n}')

	assert_eq(found.size(), 1)
	assert_eq(found[0]["what"], &"repeated_key")
	assert_eq(found[0]["key"], "a")
	assert_eq(found[0]["line"], 4)


func test_repeated_key_nested_is_found() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{"o": {"x": 1,\n "x": 2}}')

	assert_eq(found.size(), 1)
	assert_eq(found[0]["key"], "x")
	assert_eq(found[0]["line"], 2)


func test_each_repeat_is_one_problem() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{"a": 1, "a": 2, "a": 3}')

	assert_eq(found.size(), 2)


func test_trailing_comma_before_brace_and_bracket() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{"a": [1, 2,\n],\n"b": 1,\n}')

	assert_eq(found.size(), 2)
	assert_eq(found[0]["what"], &"trailing_comma")
	assert_eq(found[0]["line"], 1)
	assert_eq(found[1]["line"], 3)


func test_same_key_in_two_objects_is_not_a_repeat() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{"rows": [{"id": 1}, {"id": 2}], "o": {"id": 3}}')

	assert_eq(found.size(), 0)


func test_text_inside_strings_is_ignored() -> void:
	var text: String = '{"a": "x\\", \\"a\\": 1,}", "b": "{\\"b\\": 1, \\"b\\": 2}", "c": [","]}'
	var found: Array[Dictionary] = JsonScan.problems(text)

	assert_eq(found.size(), 0)


func test_escaped_backslash_before_closing_quote_ends_the_string() -> void:
	var found: Array[Dictionary] = JsonScan.problems('{"a": "\\\\", "a": 1}')

	assert_eq(found.size(), 1)


func test_clean_text_has_no_problems() -> void:
	assert_eq(JsonScan.problems('{"schema": 1, "knobs": {"a": [1, 2], "b": {}}}').size(), 0)
