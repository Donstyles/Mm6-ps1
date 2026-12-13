## Story 010: a nullable field keeps its type and carries a sealed set flag.
## Reading an unset value writes an engine error: that case is a selfcheck fixture.
extends "res://tests/support/test_case.gd"

const KNOBS: String = "res://assets/data/nul/nul_knobs.json"


class NullSchema:
	extends Schema

	func _init() -> void:
		super(&"nul")
		var knobs: RowSpec = RowSpec.new()
		knobs.number(&"speed", 0.0, 10.0)
		knobs.number(&"reach_max", 0.0, Schema.WHOLE_LIMIT, &"m").nullable().on_bad(Bad.CLAMP)
		knobs_file(&"nul_knobs", 1, true, knobs, DataTestRecords.KnobsDef.from_row)


func _load(knobs: Dictionary) -> DataHarness:
	var schemas: Array[Schema] = [NullSchema.new()]
	return DataHarness.run({KNOBS: DataHarness.knobs_text(knobs)}, schemas)


func test_null_gives_set_false() -> void:
	var harness: DataHarness = _load({"speed": 1.0, "reach_max": null})
	var record: DataTestRecords.KnobsDef = harness.catalog.knobs(&"nul_knobs") as DataTestRecords.KnobsDef

	assert_eq(harness.report.entries().size(), 0)
	assert_false(record.reach_max_set)


func test_absent_gives_set_false() -> void:
	var record: DataTestRecords.KnobsDef = _load({"speed": 1.0}).catalog.knobs(&"nul_knobs") as DataTestRecords.KnobsDef

	assert_false(record.reach_max_set)


func test_a_value_gives_set_true_and_the_value() -> void:
	var record: DataTestRecords.KnobsDef = _load({"speed": 1.0, "reach_max": 2.5}).catalog.knobs(&"nul_knobs") as DataTestRecords.KnobsDef

	assert_true(record.reach_max_set)
	assert_eq(record.reach_max, 2.5)


func test_the_flag_is_sealed_like_any_field() -> void:
	var record: DataTestRecords.KnobsDef = _load({"speed": 1.0, "reach_max": 2.5}).catalog.knobs(&"nul_knobs") as DataTestRecords.KnobsDef

	assert_true(record._sealed)


func test_a_set_value_out_of_range_is_still_held() -> void:
	var harness: DataHarness = _load({"speed": 1.0, "reach_max": -4.0})

	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 1)
	assert_eq((harness.catalog.knobs(&"nul_knobs") as DataTestRecords.KnobsDef).reach_max, 0.0)


func test_the_record_shape_has_one_set_flag_for_the_nullable_field() -> void:
	var schema: NullSchema = NullSchema.new()
	var record: RefCounted = _load({"speed": 1.0}).catalog.knobs(&"nul_knobs")

	assert_eq(DataAsserts.record_shape_problems(record, schema.files[0].rows), PackedStringArray())
