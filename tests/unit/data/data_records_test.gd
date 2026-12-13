## Story 006: records() gives typed read-only arrays of sealed records.
extends "res://tests/support/test_case.gd"

const ROWS: String = "res://assets/data/rec/rec_rows.json"
const KNOBS: String = "res://assets/data/rec/rec_knobs.json"


class RecSchema:
	extends Schema
	var rows_spec: RowSpec
	var knobs_spec: RowSpec

	func _init() -> void:
		super(&"rec")
		rows_spec = RowSpec.new()
		rows_spec.ident(&"id")
		rows_spec.whole(&"power", 0, 9)
		rows_spec.list_of(&"tags", RowSpec.new().word(&"t", [&"a", &"b"] as Array[StringName]), 0, 4)
		var shape: RowSpec = RowSpec.new()
		shape.number(&"width", 0.0, 5.0)
		rows_spec.object(&"shape", shape, DataTestRecords.ShapeDef.from_row)
		var part: RowSpec = RowSpec.new()
		part.ident(&"label")
		rows_spec.rows_of(&"parts", part, 0, 3, DataTestRecords.PartDef.from_row)
		table_file(&"rec_rows", 1, true, rows_spec, DataTestRecords.RowDef.from_row)
		knobs_spec = RowSpec.new()
		knobs_spec.number(&"speed", 0.0, 10.0)
		knobs_file(&"rec_knobs", 1, true, knobs_spec, func(row: Dictionary) -> RefCounted: return DataTestRecords.KnobsDef.from_row(row))
		knobs_spec.number(&"reach_max", 0.0, 10.0).nullable()


func _load() -> DataHarness:
	var schemas: Array[Schema] = [RecSchema.new()]
	return DataHarness.run({
		ROWS: DataHarness.rows_text([
			{"id": "one", "power": 3, "tags": ["a", "b"], "shape": {"width": 1.5}, "parts": [{"label": "x"}, {"label": "y"}]},
			{"id": "two", "power": 4.0, "tags": [], "shape": {"width": 2}, "parts": []},
		]),
		KNOBS: DataHarness.knobs_text({"speed": 2.5}),
	}, schemas)


func test_records_is_typed_with_the_records_script_and_read_only() -> void:
	var records: Array = _load().catalog.records(&"rec_rows")

	assert_eq(records.size(), 2)
	assert_true(records.is_typed())
	assert_eq(records.get_typed_script(), DataTestRecords.RowDef)
	assert_true(records.is_read_only())


func test_assigning_to_a_typed_array_keeps_the_same_read_only_array() -> void:
	var records: Array[DataTestRecords.RowDef] = _load().catalog.records(&"rec_rows")

	assert_true(records.is_read_only())
	assert_eq(records[0].id, &"one")
	assert_eq(records[1].power, 4)


func test_record_properties_match_the_schema_in_name_and_type() -> void:
	var schema: RecSchema = RecSchema.new()
	var harness: DataHarness = _load()
	var records: Array = harness.catalog.records(&"rec_rows")

	assert_eq(DataAsserts.record_shape_problems(records[0], schema.rows_spec), PackedStringArray())
	var knobs: RefCounted = harness.catalog.knobs(&"rec_knobs")
	assert_eq(DataAsserts.record_shape_problems(knobs, schema.knobs_spec), PackedStringArray())


func test_a_list_field_is_a_typed_read_only_array() -> void:
	var record: DataTestRecords.RowDef = _load().catalog.records(&"rec_rows")[0]

	assert_true(record.tags.is_read_only())
	assert_true(record.tags.is_typed())
	assert_eq(record.tags.get_typed_builtin(), TYPE_STRING_NAME)
	assert_eq(record.tags, [&"a", &"b"])


func test_nested_values_are_sealed_records_in_a_typed_array() -> void:
	var record: DataTestRecords.RowDef = _load().catalog.records(&"rec_rows")[0]

	assert_eq(record.shape.width, 1.5)
	assert_eq(record.parts.size(), 2)
	assert_true(record.parts.is_read_only())
	assert_eq(record.parts.get_typed_script(), DataTestRecords.PartDef)


func test_knobs_gives_the_knobs_record() -> void:
	var knobs: DataTestRecords.KnobsDef = _load().catalog.knobs(&"rec_knobs") as DataTestRecords.KnobsDef

	assert_not_null(knobs)
	assert_eq(knobs.speed, 2.5)


func test_knobs_of_an_unknown_id_is_null_and_one_fault() -> void:
	var harness: DataHarness = _load()

	assert_null(harness.catalog.knobs(&"rec_nope"))
	assert_eq(harness.logger.fault_count(), 1)


func test_the_parsed_dictionaries_are_dropped_once_the_catalog_closes() -> void:
	var harness: DataHarness = _load()

	assert_true(harness.catalog.is_closed())
	assert_false(harness.catalog.holds_parsed_data())
