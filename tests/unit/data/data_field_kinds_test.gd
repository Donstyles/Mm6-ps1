## Story 004: each field kind takes its good values and refuses its bad ones.
extends "res://tests/support/test_case.gd"

const PATH: String = "res://assets/data/kind/kind_rows.json"


# A table `kind_rows` with one field of each kind.
class KindSchema:
	extends Schema

	func _init() -> void:
		super(&"kind")
		var rows: RowSpec = RowSpec.new()
		rows.ident(&"id")
		rows.whole(&"w", 0, 100).optional(0)
		rows.one_of(&"msaa", [1, 2, 4]).optional(1)
		rows.one_of(&"map_size", [1024, 2048, 4096]).optional(1024)
		rows.number(&"n", 0.0, 10.0).optional(0.0)
		rows.flag(&"f").optional(false)
		rows.word(&"kind_word", [&"Fire", &"ice"] as Array[StringName]).optional(&"ice")
		rows.one_of(&"mode", ["a", "b"]).optional("a")
		var item: FieldSpec = RowSpec.new().whole(&"item", 1, 9)
		rows.list_of(&"l", item, 1, 3).optional([1])
		table_file(&"kind_rows", 1, true, rows, func(row: Dictionary) -> RefCounted: return RefCounted.new())


# Loads one row (id "r", plus `extra`) and returns the harness.
func _load_row(extra: Dictionary) -> DataHarness:
	var row: Dictionary = {"id": "r"}
	row.merge(extra)
	var schemas: Array[Schema] = [KindSchema.new()]
	return DataHarness.run({PATH: DataHarness.rows_text([row])}, schemas)


func _accepted(extra: Dictionary) -> bool:
	var harness: DataHarness = _load_row(extra)
	return harness.report.entries().is_empty() and harness.catalog.records(&"kind_rows").size() == 1


func _refused_once(extra: Dictionary) -> bool:
	var harness: DataHarness = _load_row(extra)
	return harness.report.entries().size() == 1 and harness.report.count_of(ValidationReport.Outcome.REFUSED) == 1 and harness.catalog.records(&"kind_rows").is_empty()


func test_whole_takes_3_and_3_point_0() -> void:
	assert_true(_accepted({"w": 3}))
	assert_true(_accepted({"w": 3.0}))


func test_whole_refuses_a_fraction_a_string_a_bool_and_2_to_the_53() -> void:
	assert_true(_refused_once({"w": 3.5}))
	assert_true(_refused_once({"w": "3"}))
	assert_true(_refused_once({"w": true}))
	assert_true(_refused_once({"w": 9007199254740992.0}))


func test_msaa_takes_4_and_4_point_0_as_int_4() -> void:
	var schema: KindSchema = KindSchema.new()
	var conv_ok: bool = _accepted({"msaa": 4}) and _accepted({"msaa": 4.0})
	assert_true(conv_ok)
	assert_eq(schema.files[0].rows.field_named(&"msaa").value_type(), TYPE_INT)


func test_msaa_refuses_3_4_point_5_a_string_and_true() -> void:
	assert_true(_refused_once({"msaa": 3}))
	assert_true(_refused_once({"msaa": 4.5}))
	assert_true(_refused_once({"msaa": "4"}))
	assert_true(_refused_once({"msaa": true}))


func test_map_size_2048_passes() -> void:
	assert_true(_accepted({"map_size": 2048}))
	assert_true(_refused_once({"map_size": 2000}))


func test_number_takes_0_point_4_and_refuses_a_string_and_true() -> void:
	assert_true(_accepted({"n": 0.4}))
	assert_true(_refused_once({"n": "0.4"}))
	assert_true(_refused_once({"n": true}))


func test_flag_takes_only_true_and_false() -> void:
	assert_true(_accepted({"f": true}))
	assert_true(_accepted({"f": false}))
	assert_true(_refused_once({"f": 1}))
	assert_true(_refused_once({"f": "true"}))


func test_word_matches_in_exact_case() -> void:
	assert_true(_accepted({"kind_word": "Fire"}))
	assert_true(_refused_once({"kind_word": "fire"}))
	assert_true(_refused_once({"kind_word": 3}))


func test_non_numeric_one_of_compares_same_type() -> void:
	assert_true(_accepted({"mode": "b"}))
	assert_true(_refused_once({"mode": "c"}))
	assert_true(_refused_once({"mode": 1}))


func test_ident_rule() -> void:
	var good: Array[String] = ["a", "a_1", "z" + "9".repeat(31)]
	for text: String in good:
		var row: Dictionary = {"id": text}
		var schemas: Array[Schema] = [KindSchema.new()]
		var harness: DataHarness = DataHarness.run({PATH: DataHarness.rows_text([row])}, schemas)
		assert_eq(harness.report.entries().size(), 0, text)
	var bad: Array[String] = ["", "1a", "A", "a-b", "a.b", "z" + "9".repeat(32), "a\n"]
	for text: String in bad:
		var row: Dictionary = {"id": text}
		var schemas: Array[Schema] = [KindSchema.new()]
		var harness: DataHarness = DataHarness.run({PATH: DataHarness.rows_text([row])}, schemas)
		assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1, text)


func test_list_of_holds_each_item_and_the_count() -> void:
	assert_true(_accepted({"l": [1, 2, 3]}))
	assert_true(_refused_once({"l": []}))
	assert_true(_refused_once({"l": [1, 2, 3, 4]}))
	assert_true(_refused_once({"l": [1, 10]}))
	assert_true(_refused_once({"l": [1.5]}))
	assert_true(_refused_once({"l": "x"}))


func test_each_refusal_names_the_file_key_path_expected_and_found() -> void:
	var entry: ReportEntry = _load_row({"w": 3.5}).report.entries()[0]

	assert_eq(entry.file, PATH)
	assert_true(entry.key_path.ends_with(".w"), entry.key_path)
	assert_true(entry.expected.contains("whole"), entry.expected)
	assert_true(entry.found.contains("3.5"), entry.found)


func test_out_of_range_whole_is_refused_by_default() -> void:
	assert_true(_refused_once({"w": 101}))
	assert_true(_refused_once({"w": -1}))
