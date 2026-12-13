## Settings story 002 (TR-settings-002): `OptionsReader` drops, clamps or unsets each stored
## option value by its row (ADR-0015 Decision 3, Validation 1).
extends "res://tests/support/test_case.gd"

var _report: ValidationReport = ValidationReport.new()


func _reader() -> OptionsReader:
	var defs: Array[OptionDef] = [
		OptionDefs.whole(&"t.volume", 0, 10, 5),
		OptionDefs.number(&"t.speed", 0.5, 2.0, 1.0),
		OptionDefs.flag(&"t.shake", true),
		OptionDefs.word(&"t.size", [&"standard", &"large"] as Array[StringName], &"standard"),
		OptionDefs.idents(&"t.toggled", 3),
	]
	return OptionsReader.new(defs)


func _read(knobs: Dictionary) -> Dictionary:
	var out_set: Dictionary = {}
	var shaped: bool = _reader().read_options({"schema": 1, "knobs": knobs}, out_set, _report)
	assert_true(shaped)
	return out_set


func _count(outcome: ValidationReport.Outcome) -> int:
	return _report.count_of(outcome)


func test_good_values_come_out_converted() -> void:
	var out_set: Dictionary = _read({"t.volume": 7, "t.speed": 1, "t.shake": false, "t.size": "large", "t.toggled": ["a", "b"]})

	assert_eq(out_set["t.volume"], 7)
	assert_eq(typeof(out_set["t.volume"]), TYPE_INT)
	assert_eq(typeof(out_set["t.speed"]), TYPE_FLOAT)
	assert_eq(out_set["t.shake"], false)
	assert_eq(out_set["t.size"], &"large")
	assert_eq(out_set["t.toggled"], [&"a", &"b"] as Array[StringName])
	assert_eq(_report.entries().size(), 0)


func test_an_unknown_name_is_dropped_with_one_warning() -> void:
	var out_set: Dictionary = _read({"t.nothing": 1})

	assert_true(out_set.is_empty())
	assert_eq(_count(ValidationReport.Outcome.WARNING), 1)
	assert_eq(_report.entries().size(), 1)


func test_a_number_out_of_range_is_clamped_with_one_entry() -> void:
	var out_set: Dictionary = _read({"t.speed": 9.0})

	assert_almost_eq(out_set["t.speed"], 2.0, 0.0001)
	assert_eq(_count(ValidationReport.Outcome.CLAMPED), 1)
	assert_eq(_report.entries().size(), 1)


func test_a_whole_out_of_range_is_clamped_with_one_entry() -> void:
	var out_set: Dictionary = _read({"t.volume": -4})

	assert_eq(out_set["t.volume"], 0)
	assert_eq(_count(ValidationReport.Outcome.CLAMPED), 1)


func test_a_fraction_in_a_whole_leaves_only_that_option_unset() -> void:
	var out_set: Dictionary = _read({"t.volume": 2.5, "t.shake": true})

	assert_false(out_set.has("t.volume"))
	assert_true(out_set.has("t.shake"))
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 1)


func test_an_infinite_number_leaves_the_option_unset() -> void:
	var out_set: Dictionary = {}
	var parsed: Variant = JSON.parse_string('{"schema": 1, "knobs": {"t.speed": 1e400}}')

	_reader().read_options(parsed, out_set, _report)

	assert_true(out_set.is_empty())
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 1)


func test_a_string_for_a_flag_leaves_the_option_unset() -> void:
	var out_set: Dictionary = _read({"t.shake": "yes"})

	assert_true(out_set.is_empty())
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 1)


func test_an_unlisted_or_wrongly_cased_word_leaves_the_option_unset() -> void:
	var out_set: Dictionary = _read({"t.size": "Large"})
	assert_true(out_set.is_empty())
	out_set = _read({"t.size": "huge"})
	assert_true(out_set.is_empty())

	assert_eq(_count(ValidationReport.Outcome.REFUSED), 2)


func test_an_idents_list_with_one_bad_item_keeps_the_others() -> void:
	var out_set: Dictionary = _read({"t.toggled": ["a", "Bad Item", 4, "b"]})

	assert_eq(out_set["t.toggled"], [&"a", &"b"] as Array[StringName])
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 2)


func test_a_repeated_item_is_kept_once_before_the_limit_counts() -> void:
	var out_set: Dictionary = _read({"t.toggled": ["a", "a", "b", "a", "c"]})

	assert_eq(out_set["t.toggled"], [&"a", &"b", &"c"] as Array[StringName])


func test_items_past_max_items_are_cut() -> void:
	var out_set: Dictionary = _read({"t.toggled": ["a", "b", "c", "d", "e"]})

	assert_eq(out_set["t.toggled"], [&"a", &"b", &"c"] as Array[StringName])
	assert_eq(_count(ValidationReport.Outcome.CLAMPED), 1)


func test_idents_that_is_not_a_list_leaves_the_option_unset() -> void:
	var out_set: Dictionary = _read({"t.toggled": "a"})

	assert_true(out_set.is_empty())
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 1)


func test_check_value_accepts_seven_and_seven_point_zero_for_a_whole() -> void:
	var reader: OptionsReader = _reader()

	assert_eq(reader.check_value(&"t.volume", 7, _report), 7)
	assert_eq(reader.check_value(&"t.volume", 7.0, _report), 7)
	assert_eq(typeof(reader.check_value(&"t.volume", 7.0, _report)), TYPE_INT)
	assert_eq(_report.entries().size(), 0)


func test_check_value_refuses_nan_inf_and_true_for_a_number() -> void:
	var reader: OptionsReader = _reader()

	assert_null(reader.check_value(&"t.speed", NAN, _report))
	assert_null(reader.check_value(&"t.speed", INF, _report))
	assert_null(reader.check_value(&"t.speed", true, _report))
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 3)


func test_check_value_holds_a_number_to_range_and_reports_it() -> void:
	var held: Variant = _reader().check_value(&"t.speed", 0.1, _report)

	assert_almost_eq(held, 0.5, 0.0001)
	assert_eq(_count(ValidationReport.Outcome.CLAMPED), 1)


func test_check_value_refuses_an_unknown_name() -> void:
	assert_null(_reader().check_value(&"t.none", 1, _report))
	assert_eq(_count(ValidationReport.Outcome.REFUSED), 1)


func test_read_options_says_false_when_the_shape_is_wrong() -> void:
	var out_set: Dictionary = {}

	assert_false(_reader().read_options([], out_set, _report))
	assert_false(_reader().read_options({"schema": 1}, out_set, _report))
	assert_false(_reader().read_options({"schema": 1, "knobs": []}, out_set, _report))
