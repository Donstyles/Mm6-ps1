## World queries story 001: the collision knobs are one sealed record read at Boot stage 2, and a
## value outside its range refuses the file (ADR-0010 Decision 14, Key Interfaces; ADR-0013
## Decision 8; ADR-0007). Driven through `MemoryDataSource`; the shipped file is read by
## `tests/integration/data/world_collision_knobs_shipped_test.gd`.
extends "res://tests/support/test_case.gd"

const FILE_ID: String = "world_collision_knobs"


func _assert_refused_naming(harness: DataHarness, field: String) -> void:
	assert_true(harness.report.stops_boot(), "a required knobs file refused stops Boot")
	var named: bool = false
	for entry: ReportEntry in harness.report.entries():
		if entry.file.contains(FILE_ID) and entry.key_path.contains(field):
			named = true
	assert_true(named, "the report names the file and %s: %s" % [field, str(harness.report.as_lines())])
	assert_null(harness.catalog.knobs(StringName(FILE_ID)), "no record is made from a refused file")


func test_the_starting_values_load_clean_into_a_sealed_record() -> void:
	var harness: DataHarness = CollisionData.run()

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: CollisionKnobs = harness.catalog.knobs(StringName(FILE_ID)) as CollisionKnobs
	assert_not_null(knobs)
	if knobs == null:
		return
	assert_almost_eq(knobs.skin, 0.001, 0.000001)
	assert_almost_eq(knobs.rest_margin, 0.02, 0.000001)
	assert_almost_eq(knobs.ray_start_skin, 0.001, 0.000001)
	assert_almost_eq(knobs.ray_recast_offset, 0.002, 0.000001)
	assert_almost_eq(knobs.progress_min, 0.0001, 0.0000001)
	assert_almost_eq(knobs.registry_grid, 4.0, 0.000001)
	assert_eq(knobs.nav_window, 1)
	assert_almost_eq(knobs.path_goal_tolerance, 0.5, 0.000001)
	assert_eq(knobs.creatures_awake_max, 24)
	assert_eq(knobs.paths_per_frame_max, 1)
	assert_eq(knobs.probe_rays_max, 12)
	assert_eq(knobs.creatures_still_max, 24)
	assert_eq(knobs.creatures_active_ceiling, 32)
	assert_true(knobs._sealed)


func test_paths_per_frame_max_four_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"paths_per_frame_max": 4}), "paths_per_frame_max")


func test_paths_per_frame_max_zero_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"paths_per_frame_max": 0}), "paths_per_frame_max")


func test_paths_per_frame_max_three_is_the_top_of_its_range() -> void:
	var harness: DataHarness = CollisionData.run({"paths_per_frame_max": 3})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: CollisionKnobs = harness.catalog.knobs(StringName(FILE_ID)) as CollisionKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.paths_per_frame_max, 3)


# --- ADR-0020 Decision 5 (creature behaviour story 104): the Still cap and the wake ceiling ---------

func test_creatures_still_max_twenty_five_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"creatures_still_max": 25}), "creatures_still_max")


func test_creatures_still_max_zero_loads_as_the_rollback() -> void:
	var harness: DataHarness = CollisionData.run({"creatures_still_max": 0})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: CollisionKnobs = harness.catalog.knobs(StringName(FILE_ID)) as CollisionKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.creatures_still_max, 0, "ADR-0020's rollback plan: no Still tier")


func test_creatures_active_ceiling_thirty_three_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"creatures_active_ceiling": 33}), "creatures_active_ceiling")


func test_a_ceiling_under_creatures_awake_max_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"creatures_awake_max": 24, "creatures_active_ceiling": 23}),
			"creatures_active_ceiling")


func test_a_ceiling_equal_to_creatures_awake_max_loads() -> void:
	var harness: DataHarness = CollisionData.run({"creatures_awake_max": 20, "creatures_active_ceiling": 20})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: CollisionKnobs = harness.catalog.knobs(StringName(FILE_ID)) as CollisionKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.creatures_active_ceiling, 20, "no wake past the cap")


func test_registry_grid_zero_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"registry_grid": 0.0}), "registry_grid")


func test_a_recast_offset_inside_the_start_skin_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"ray_start_skin": 0.003, "ray_recast_offset": 0.002}),
			"ray_recast_offset")


func test_a_skin_not_below_the_rest_margin_refuses_the_file() -> void:
	_assert_refused_naming(CollisionData.run({"skin": 0.005, "rest_margin": 0.005}), "skin")


func test_a_missing_file_stops_boot() -> void:
	var schemas: Array[Schema] = [CollisionSchema.new()]

	assert_true(DataHarness.run({}, schemas).report.stops_boot())


func test_the_record_shape_matches_the_schema() -> void:
	var schema: CollisionSchema = CollisionSchema.new()
	var harness: DataHarness = CollisionData.run()

	assert_eq(schema.slug, &"world")
	assert_eq(schema.faults(), PackedStringArray())
	assert_eq(DataAsserts.record_shape_problems(harness.catalog.knobs(StringName(FILE_ID)), schema.files[0].rows),
			PackedStringArray())
