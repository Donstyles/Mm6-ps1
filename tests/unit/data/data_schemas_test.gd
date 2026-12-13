## Story 011: every real Schema builds and has no fault; planted faults are found.
extends "res://tests/support/test_case.gd"


# Returns a new instance of every Schema subclass declared under res://src/, found from the
# engine's class list, so a schema added later is tested without editing this file.
func _real_schemas() -> Array[Schema]:
	var found: Array[Schema] = []
	var by_name: Dictionary = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		by_name[entry["class"]] = entry
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if not String(entry["path"]).begins_with("res://src/"):
			continue
		var cursor: Dictionary = entry
		var is_schema: bool = false
		while true:
			if cursor["base"] == "Schema":
				is_schema = true
				break
			if not by_name.has(cursor["base"]):
				break
			cursor = by_name[cursor["base"]]
		if is_schema:
			var script: GDScript = load(entry["path"])
			found.append(script.new())
	return found


func test_every_real_schema_builds_with_no_arguments_and_has_no_fault() -> void:
	var schemas: Array[Schema] = _real_schemas()

	assert_ge(schemas.size(), 1, "at least CoreSchema is found")
	for schema: Schema in schemas:
		assert_eq(schema.faults(schemas), PackedStringArray(), String(schema.slug))


func test_a_mixed_one_of_is_reported() -> void:
	var faults: PackedStringArray = FaultySchemas.MixedOneOf.new().faults()

	assert_eq(faults.size(), 1)
	assert_true(faults[0].contains("one_of"), faults[0])


func test_a_nullable_list_object_or_rows_field_is_reported() -> void:
	var faults: PackedStringArray = FaultySchemas.NullableList.new().faults()

	assert_eq(faults.size(), 1)
	assert_true(faults[0].contains("nullable"), faults[0])


func test_an_optional_knob_without_a_default_is_reported() -> void:
	var faults: PackedStringArray = FaultySchemas.NoDefault.new().faults()

	assert_eq(faults.size(), 1)
	assert_true(faults[0].contains("no default"), faults[0])


func test_a_two_knob_limit_cycle_is_reported() -> void:
	var faults: PackedStringArray = FaultySchemas.Cycle.new().faults()

	assert_gt_zero(faults.size())
	assert_true(faults[0].contains("cycle"), faults[0])


func test_a_ref_to_a_number_key_is_reported() -> void:
	var faults: PackedStringArray = FaultySchemas.RefToNumber.new().faults()

	assert_eq(faults.size(), 1)
	assert_true(faults[0].contains("ref"), faults[0])


func test_a_sound_schema_has_no_fault() -> void:
	var schema: Schema = Schema.new(&"ok")
	var knobs: RowSpec = RowSpec.new()
	knobs.whole(&"n", 0, 9)
	schema.knobs_file(&"ok_knobs", 1, true, knobs, Callable())

	assert_eq(schema.faults(), PackedStringArray())


func assert_gt_zero(n: int) -> void:
	assert_true(n > 0, "expected at least one fault")
