## World queries story 029: the size classes are read from `world_nav_classes.json` as ADR-0001's
## `NavClass` records (ADR-0010 Decision 12; ADR-0007's `NavClass` row). Radius, height and climb
## are whole numbers of 0.125 m, names are not repeated, the list is not empty and rises strictly
## in radius and height, or the file is refused whole and Boot stops. `NavClasses.class_for` gives
## the first class (the smallest) at least the body's radius and height, -1 when none fits
## (Validation 13). Story 029b: the table is declared `whole_file()`, so an unknown field or a word
## for a figure refuses the file too, and the catalog's records assign to an `Array[NavClass]`.
## Driven through `MemoryDataSource`; the shipped file is read by
## `tests/integration/data/world_nav_classes_shipped_test.gd`.
extends "res://tests/support/test_case.gd"

const TABLE: StringName = &"world_nav_classes"


func _rows_with(name: String, changes: Dictionary) -> Array:
	var rows: Array = CollisionData.nav_class_rows()
	for row: Dictionary in rows:
		if row["name"] == name:
			row.merge(changes, true)
	return rows


func _rows_without_field(name: String, field: String) -> Array:
	var rows: Array = CollisionData.nav_class_rows()
	for row: Dictionary in rows:
		if row["name"] == name:
			row.erase(field)
	return rows


func _shipped() -> NavClasses:
	return NavClasses.new(CollisionData.run().catalog.records(TABLE))


# Asserts Boot stops on exactly one entry, and that it names every word in `words`.
func _assert_refused_whole_naming(harness: DataHarness, words: Array[String]) -> void:
	assert_true(harness.report.stops_boot(), "a required file refused stops Boot: %s" % str(harness.report.as_lines()))
	assert_eq(harness.report.entries().size(), 1, "one fault: %s" % str(harness.report.as_lines()))
	if harness.report.entries().is_empty():
		return
	var entry: ReportEntry = harness.report.entries()[0]
	assert_eq(entry.outcome, ValidationReport.Outcome.STOP, entry.as_line())
	for word: String in words:
		assert_true(entry.as_line().contains(word), "the fault names %s: %s" % [word, entry.as_line()])


# --- the rows -----------------------------------------------------------------------------------

func test_the_starting_rows_load_clean_as_nav_class_records_in_file_order() -> void:
	var harness: DataHarness = CollisionData.run()

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var found: Array = []
	for record: Object in harness.catalog.records(TABLE):
		assert_true(record is NavClass, "a NavClass record: %s" % record)
		var c: NavClass = record as NavClass
		if c != null:
			found.append([String(c.name), c.agent_radius, c.agent_height, c.agent_max_climb, c.agent_max_slope])
	assert_eq(found, [["small", 0.375, 2.0, 0.375, 40.0], ["medium", 0.625, 2.5, 0.375, 40.0],
			["large", 1.0, 3.5, 0.375, 40.0], ["huge", 1.5, 4.5, 0.375, 40.0]])


func test_the_catalogs_records_go_into_nav_classes_whole_and_in_order() -> void:
	var records: Array = CollisionData.run().catalog.records(TABLE)

	var classes: NavClasses = NavClasses.new(records)

	assert_eq(classes.count(), 4)
	for i: int in classes.count():
		assert_true(classes.classes()[i] == records[i], "record %d held as given" % i)


func test_the_catalogs_records_assign_to_a_typed_nav_class_list() -> void:
	var records: Array[NavClass] = CollisionData.run().catalog.records(TABLE)

	assert_eq(records.size(), 4)
	assert_eq(records.get_typed_class_name(), &"Resource")
	assert_true(records.get_typed_script() == NavClass, "typed with NavClass's script")


func test_a_list_holding_a_null_holds_no_class() -> void:
	var records: Array[NavClass] = []
	records.append_array(CollisionData.run().catalog.records(TABLE))
	records.append(null)

	var classes: NavClasses = NavClasses.new(records)

	assert_eq(classes.count(), 0)
	assert_eq(classes.class_for(0.1, 0.1), -1)


func test_a_radius_not_a_whole_number_of_steps_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("small", {"agent_radius": 0.3})),
			["small", "agent_radius", "0.3"])


func test_a_height_not_a_whole_number_of_steps_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("medium", {"agent_height": 2.1})),
			["medium", "agent_height", "2.1"])


func test_a_climb_not_a_whole_number_of_steps_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("large", {"agent_max_climb": 0.4})),
			["large", "agent_max_climb", "0.4"])


func test_a_row_missing_a_field_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_without_field("medium", "agent_height")),
			["row 2", "agent_height", "missing"])


func test_a_row_with_no_name_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_without_field("large", "name")),
			["name", "missing"])


func test_a_repeated_name_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("large", {"name": "medium"})),
			["medium", "name", "repeated"])


func test_an_unknown_field_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("medium", {"agent_radious": 0.625})),
			["row 2", "agent_radious", "unknown key"])


func test_a_word_for_a_radius_refuses_the_file_naming_row_and_field() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("large", {"agent_radius": "wide"})),
			["row 3", "agent_radius", "wide"])


func test_the_table_refuses_its_file_on_any_row_fault_and_no_field_is_nullable() -> void:
	var spec: FileSpec = null
	for file: FileSpec in CollisionSchema.new().files:
		if file.file_id == TABLE:
			spec = file
	assert_not_null(spec, "the schema declares the table")
	if spec == null:
		return

	assert_true(spec.rows.refuse_file_on_row_fault, "declared with whole_file()")
	for field: FieldSpec in spec.rows.fields:
		assert_false(field.is_nullable, "%s is not nullable" % field.key)


func test_no_rows_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, []), [String(TABLE), "no rows"])


func test_a_radius_that_does_not_rise_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("medium", {"agent_radius": 0.375})),
			["medium", "agent_radius"])


func test_a_height_that_falls_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("large", {"agent_height": 2.5})),
			["large", "agent_height"])


func test_a_radius_of_zero_refuses_the_file() -> void:
	_assert_refused_whole_naming(CollisionData.run({}, null, _rows_with("small", {"agent_radius": 0.0})),
			["small", "agent_radius"])


func test_the_schema_has_no_faults() -> void:
	assert_eq(CollisionSchema.new().faults([SoundSchema.new()] as Array[Schema]), PackedStringArray())


# --- class_for ----------------------------------------------------------------------------------

func test_class_for_gives_the_smallest_class_at_least_the_bodys_radius_and_height() -> void:
	var classes: NavClasses = _shipped()
	var cases: Array = [
		[0.375, 2.0, 0], [0.4, 1.8, 1], [0.3, 2.01, 1], [0.625, 2.5, 1], [0.626, 2.5, 2],
		[1.5, 4.5, 3], [1.51, 1.0, -1], [0.2, 4.6, -1],
	]

	for c: Array in cases:
		assert_eq(classes.class_for(c[0], c[1]), c[2], "class_for(%s, %s)" % [c[0], c[1]])


func test_class_for_with_no_classes_is_minus_one() -> void:
	assert_eq(NavClasses.new([] as Array[NavClass]).class_for(0.1, 0.1), -1)


func test_the_held_classes_are_a_read_only_list_in_file_order() -> void:
	var classes: NavClasses = _shipped()

	assert_eq(classes.count(), 4)
	var names: Array[StringName] = []
	for c: NavClass in classes.classes():
		names.append(c.name)
	assert_eq(names, [&"small", &"medium", &"large", &"huge"] as Array[StringName])
	assert_true(classes.classes().is_read_only())


func test_a_record_changed_after_the_list_is_held_does_not_change_class_for() -> void:
	var records: Array[NavClass] = []
	for row: Dictionary in CollisionData.nav_class_rows():
		records.append(NavClasses.class_from_row(row))
	var classes: NavClasses = NavClasses.new(records)

	records[0].agent_radius = 0.5

	assert_eq(classes.class_for(0.45, 1.0), 1, "the held figures are the ones given")
