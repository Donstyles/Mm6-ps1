## World queries story 013, its Implementation Notes: `world_ground_kinds.json` holds sealed
## `GroundKind` rows (ADR-0010 Decision 7; ADR-0007's row: `id` an `ident`, `footfall` a `ref` to
## the sound table's `dotted_key`, `wade` and `cannot_stand` `flag`s), with at least one `wade`
## kind and `deep_water` marked `cannot_stand`, or the file is refused and Boot stops. Driven
## through `MemoryDataSource`; the shipped file is read by
## `tests/integration/data/world_ground_kinds_shipped_test.gd`.
extends "res://tests/support/test_case.gd"

const TABLE: StringName = &"world_ground_kinds"


func _rows_with(id: String, changes: Dictionary) -> Array:
	var rows: Array = CollisionData.ground_kind_rows()
	for row: Dictionary in rows:
		if row["id"] == id:
			row.merge(changes, true)
	return rows


func _rows_without(id: String) -> Array:
	var rows: Array = []
	for row: Dictionary in CollisionData.ground_kind_rows():
		if row["id"] != id:
			rows.append(row)
	return rows


func _assert_file_refused_naming(harness: DataHarness, words: String) -> void:
	assert_true(harness.report.stops_boot(), "a required file refused stops Boot")
	var named: bool = false
	for entry: ReportEntry in harness.report.entries():
		if entry.as_line().contains(words):
			named = true
	assert_true(named, "the report names %s: %s" % [words, str(harness.report.as_lines())])


func _record(harness: DataHarness, id: StringName) -> Object:
	for record: Object in harness.catalog.records(TABLE):
		if record.get("id") == id:
			return record
	return null


func test_the_starting_rows_load_clean_into_sealed_records() -> void:
	var harness: DataHarness = CollisionData.run()

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var ids: Array[StringName] = []
	for record: Object in harness.catalog.records(TABLE):
		ids.append(record.get("id"))
		assert_true(record.get("_sealed"), "sealed: %s" % record.get("id"))
	assert_eq(ids, [&"stone", &"earth", &"grass", &"wood", &"wade", &"deep_water", &"rock", &"dirt_road",
			&"flagstone_path"] as Array[StringName])


func test_wade_and_deep_water_carry_their_flags() -> void:
	var harness: DataHarness = CollisionData.run()

	var wade: Object = _record(harness, &"wade")
	var deep: Object = _record(harness, &"deep_water")
	var stone: Object = _record(harness, &"stone")
	assert_not_null(wade)
	assert_not_null(deep)
	assert_not_null(stone)
	if wade == null or deep == null or stone == null:
		return
	assert_eq([wade.get("wade"), wade.get("cannot_stand")], [true, false])
	assert_eq([deep.get("wade"), deep.get("cannot_stand")], [false, true])
	assert_eq([stone.get("wade"), stone.get("cannot_stand")], [false, false])
	assert_eq(stone.get("footfall"), &"", "no footfall named reads &\"\"")
	assert_eq(stone.get("footfall_set"), false)


# Place pipeline story 024, lead ruling 6: a steep terrain face's `rock` is ground stood on at full
# pace, neither waded nor refused, and names no footfall until Sound has them, as every kind does.
func test_rock_is_stood_on_unwaded_and_names_no_footfall() -> void:
	var harness: DataHarness = CollisionData.run()

	var rock: Object = _record(harness, &"rock")

	assert_not_null(rock)
	if rock == null:
		return
	assert_eq([rock.get("wade"), rock.get("cannot_stand")], [false, false])
	assert_eq(rock.get("footfall_set"), false, "no footfall named, as for every kind until Sound has them")


func test_no_wade_kind_refuses_the_file() -> void:
	_assert_file_refused_naming(CollisionData.run({}, _rows_without("wade")), "wade")


func test_no_deep_water_refuses_the_file() -> void:
	_assert_file_refused_naming(CollisionData.run({}, _rows_without("deep_water")), "deep_water")


func test_deep_water_that_can_be_stood_on_refuses_the_file() -> void:
	_assert_file_refused_naming(CollisionData.run({}, _rows_with("deep_water", {"cannot_stand": false})),
			"deep_water")


func test_a_footfall_naming_no_sound_definition_refuses_its_row() -> void:
	var harness: DataHarness = CollisionData.run({}, _rows_with("stone", {"footfall": "step.nowhere"}))

	assert_null(_record(harness, &"stone"), "the row is refused")
	var named: bool = false
	for entry: ReportEntry in harness.report.entries():
		if entry.key_path.contains("footfall") and entry.as_line().contains("sound_defs"):
			named = true
	assert_true(named, str(harness.report.as_lines()))


func test_an_id_that_is_not_an_ident_refuses_its_row() -> void:
	var harness: DataHarness = CollisionData.run({}, _rows_with("earth", {"id": "Earth"}))

	assert_null(_record(harness, &"earth"))
	assert_null(_record(harness, &"Earth"))
	assert_false(harness.report.stops_boot(), "one bad row is not a bad file")


func test_a_missing_ground_kinds_file_stops_boot() -> void:
	var files: Dictionary = CollisionData.files()
	files.erase(CollisionData.ROOT + "world_ground_kinds.json")

	assert_true(DataHarness.run(files, [CollisionSchema.new()] as Array[Schema]).report.stops_boot())


func test_the_record_shape_matches_the_schema_and_its_ref_names_the_sound_table() -> void:
	var schema: CollisionSchema = CollisionSchema.new()
	var harness: DataHarness = CollisionData.run()
	var spec: FileSpec = null
	for file: FileSpec in schema.files:
		if file.file_id == TABLE:
			spec = file
	assert_not_null(spec, "the schema declares %s" % TABLE)
	if spec == null:
		return

	assert_eq(schema.faults([SoundSchema.new()] as Array[Schema]), PackedStringArray())
	assert_eq(DataAsserts.record_shape_problems(_record(harness, &"stone"), spec.rows), PackedStringArray())
