## World queries story 029: the shipped `world_nav_classes.json` loads at stage 2 with the
## collision schema and no report entry for it, holds ADR-0010 Decision 12's four classes in order
## as `NavClass` records, and equals the place bake's stand-in list (`NavClass.same_list`). Here
## because this folder is the one allowed to read `res://assets/`. Read with the world schema
## alone (the other modules' files are then unclaimed and only warned of, never checked here):
## after a load with every real schema, `place_bake_nav_step_test.gd` run in the same process
## leaves scripts leaked at exit (seen 2026-12-14 with `world_ground_kinds_shipped_test.gd` too).
extends "res://tests/support/test_case.gd"


func _load(catalog: DataCatalog) -> ValidationReport:
	return catalog.load_all("res://assets/data", [CollisionSchema.new()] as Array[Schema])


func test_the_shipped_file_loads_clean_with_the_four_classes_in_order() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var report: ValidationReport = _load(catalog)

	for entry: ReportEntry in report.entries():
		assert_false(entry.file.contains("world_nav_classes") or entry.key_path.contains("world_nav_classes"),
				entry.as_line())
	var found: Array = []
	for record: Object in catalog.records(CollisionSchema.NAV_CLASSES):
		var c: NavClass = record as NavClass
		assert_not_null(c, "a NavClass record: %s" % record)
		if c != null:
			found.append([String(c.name), c.agent_radius, c.agent_height, c.agent_max_climb, c.agent_max_slope])
	var expected: Array = []
	for row: Dictionary in CollisionData.nav_class_rows():
		expected.append([row["name"], float(row["agent_radius"]), float(row["agent_height"]),
				float(row["agent_max_climb"]), float(row["agent_max_slope"])])
	assert_eq(found, expected)


func test_the_shipped_classes_equal_the_bakes_stand_in_list() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	_load(catalog)
	var shipped: Array[NavClass] = NavClasses.new(catalog.records(CollisionSchema.NAV_CLASSES)).classes()
	var problems: PackedStringArray = PackedStringArray()

	var stand_in: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, problems)

	assert_eq(problems, PackedStringArray(), "the stand-in reads")
	assert_not_null(stand_in)
	if stand_in == null:
		return
	assert_eq(shipped.size(), 4)
	assert_true(NavClass.same_list(shipped, stand_in.classes), "same names, figures and order as the stand-in")
