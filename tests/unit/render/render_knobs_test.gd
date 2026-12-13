## Period rendering story 003: the render knobs are one sealed record read at Boot from
## `render_knobs.json`; a value out of range is clamped as ADR-0007's `RenderSchema` lines say, a
## missing or wrong switch refuses the file, and the two cross checks report a `haze_fade_edge`
## above its bound and shares above `instance_uniform_max` (ADR-0002 Key Interfaces, Data, and
## Validation 23; ADR-0007). Driven through `MemoryDataSource` with `RenderSchema` directly; the
## shipped file is read by `tests/integration/render/render_knobs_shipped_test.gd`. Reading the
## unset `room_light_reach_max` writes an engine error, so that case is a selfcheck fixture
## (`tests/support/fixtures/render_unset_reach_fixture.gd`).
extends "res://tests/support/test_case.gd"

const FILE_ID: String = "render_knobs"
## The bound at `haze_blend` 4 m and `haze_blend_side` 1 m is 0.2549 m (story 002); 0.5 is above it.
const EDGE_ABOVE_THE_BOUND: float = 0.5


func _entries_naming(harness: DataHarness, field: String) -> Array[ReportEntry]:
	var found: Array[ReportEntry] = []
	for entry: ReportEntry in harness.report.entries():
		if entry.key_path.contains(field) and (entry.file.contains(FILE_ID) or entry.key_path.contains(FILE_ID)):
			found.append(entry)
	return found


func _assert_refused_naming(harness: DataHarness, field: String) -> void:
	assert_true(harness.report.stops_boot(), "a required knobs file refused stops Boot")
	assert_false(_entries_naming(harness, field).is_empty(),
			"the report names the file and %s: %s" % [field, str(harness.report.as_lines())])
	assert_null(harness.catalog.knobs(StringName(FILE_ID)), "no record is made from a refused file")


func _assert_clamped(harness: DataHarness, field: String) -> void:
	assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))
	var named: Array[ReportEntry] = _entries_naming(harness, field)
	assert_eq(named.size(), 1, str(harness.report.as_lines()))
	if named.size() == 1:
		assert_eq(named[0].outcome, ValidationReport.Outcome.CLAMPED, named[0].as_line())


func _assert_cross_check_reports(harness: DataHarness, field: String) -> void:
	var named: Array[ReportEntry] = _entries_naming(harness, field)
	assert_eq(named.size(), 1, str(harness.report.as_lines()))
	if named.size() == 1:
		assert_eq(named[0].outcome, ValidationReport.Outcome.STOP, named[0].as_line())
		assert_true(named[0].file.contains("across"), "a cross check's entry: " + named[0].as_line())
	assert_true(harness.report.stops_boot(), "a shipped file breaking a cross check stops Boot")


func test_the_schema_declares_no_fault() -> void:
	# Arrange
	var schema: RenderSchema = RenderSchema.new()
	# Act
	var faults: PackedStringArray = schema.faults()
	# Assert
	assert_eq(faults.size(), 0, str(faults))
	assert_eq(schema.slug, &"render")


func test_the_starting_values_load_clean_into_a_sealed_record() -> void:
	# Arrange
	var expected: Dictionary = RenderDataFactory.knobs()
	# Act
	var harness: DataHarness = RenderDataFactory.run()
	# Assert
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: RenderKnobs = harness.catalog.knobs(StringName(FILE_ID)) as RenderKnobs
	assert_not_null(knobs)
	if knobs == null:
		return
	assert_eq(knobs.world_lines, expected["world_lines"])
	assert_eq(knobs.msaa, expected["msaa"])
	assert_eq(knobs.shadow_look, StringName(expected["shadow_look"]))
	assert_eq(knobs.shade_patch, expected["shade_patch"])
	assert_eq(knobs.shadow_skirt, expected["shadow_skirt"])
	for field: String in ["patch_reach_h", "haze_blend", "haze_blend_side", "light_stand_off",
			"haze_fade_edge", "room_overlap_warn"]:
		assert_almost_eq(float(knobs.get(field)), float(expected[field]), 0.0000001, field)
	assert_eq(knobs.instance_uniform_max, expected["instance_uniform_max"])
	assert_eq(knobs.warm_up_batch, expected["warm_up_batch"])
	assert_false(knobs.room_light_reach_max_set, "room_light_reach_max is null until 11 Spells sets it")
	var shares: Dictionary = expected["instance_slot_shares"]
	assert_eq(knobs.instance_slot_shares.figures, shares["figures"])
	assert_eq(knobs.instance_slot_shares.parts, shares["parts"])
	assert_eq(knobs.instance_slot_shares.cards, shares["cards"])
	assert_eq(knobs.instance_slot_shares.total(), 136)
	assert_true(knobs._sealed)


func test_the_three_shadow_looks_read_as_the_record_lists_them() -> void:
	# Arrange
	var looks: Dictionary = RenderDataFactory.knobs()["shadow_looks"]
	# Act
	var knobs: RenderKnobs = RenderDataFactory.record()
	# Assert
	assert_not_null(knobs)
	if knobs == null:
		return
	for look_name: String in ["c", "d", "e"]:
		var look: ShadowLook = knobs.shadow_looks.look(StringName(look_name))
		assert_not_null(look, look_name)
		if look != null:
			assert_eq(look.map_size, looks[look_name]["map_size"], look_name)
			assert_eq(look.filter, StringName(looks[look_name]["filter"]), look_name)
			assert_true(look._sealed, look_name)
	assert_eq(knobs.shadow_look_now().map_size, 2048, "look c is the start look")
	assert_null(knobs.shadow_looks.look(&"f"), "no look f")


func test_a_room_light_reach_given_reads_set_and_its_value() -> void:
	# Act
	var harness: DataHarness = RenderDataFactory.run({"room_light_reach_max": 12.0})
	# Assert
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var knobs: RenderKnobs = harness.catalog.knobs(StringName(FILE_ID)) as RenderKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_true(knobs.room_light_reach_max_set)
		assert_eq(knobs.room_light_reach_max, 12.0)


func test_world_lines_2000_is_held_to_1080_and_reported() -> void:
	# Act
	var harness: DataHarness = RenderDataFactory.run({"world_lines": 2000})
	# Assert
	_assert_clamped(harness, "world_lines")
	var knobs: RenderKnobs = harness.catalog.knobs(StringName(FILE_ID)) as RenderKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.world_lines, 1080)


func test_haze_blend_side_6_beside_haze_blend_4_is_held_to_4_and_reported() -> void:
	# Act
	var harness: DataHarness = RenderDataFactory.run({"haze_blend": 4.0, "haze_blend_side": 6.0})
	# Assert
	_assert_clamped(harness, "haze_blend_side")
	var knobs: RenderKnobs = harness.catalog.knobs(StringName(FILE_ID)) as RenderKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.haze_blend_side, 4.0)


func test_instance_uniform_max_300_is_held_to_255_and_reported() -> void:
	# Act
	var harness: DataHarness = RenderDataFactory.run({"instance_uniform_max": 300})
	# Assert
	_assert_clamped(harness, "instance_uniform_max")
	var knobs: RenderKnobs = harness.catalog.knobs(StringName(FILE_ID)) as RenderKnobs
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.instance_uniform_max, 255)


func test_a_file_missing_any_of_the_five_switches_is_refused() -> void:
	for field: String in ["msaa", "shadow_look", "shadow_looks", "shade_patch", "shadow_skirt"]:
		# Act
		var harness: DataHarness = RenderDataFactory.run({field: RenderDataFactory.ABSENT})
		# Assert
		_assert_refused_naming(harness, field)


func test_msaa_3_refuses_the_file() -> void:
	_assert_refused_naming(RenderDataFactory.run({"msaa": 3}), "msaa")


func test_msaa_4_point_0_passes_as_a_whole_number() -> void:
	var harness: DataHarness = RenderDataFactory.run({"msaa": 4.0})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))


func test_a_shadow_look_naming_no_entry_of_shadow_looks_refuses_the_file() -> void:
	_assert_refused_naming(RenderDataFactory.run({"shadow_look": "f"}), "shadow_look")


func test_a_shadow_look_missing_from_shadow_looks_refuses_the_file() -> void:
	# Arrange
	var looks: Dictionary = RenderDataFactory.knobs()["shadow_looks"].duplicate(true)
	looks.erase("d")
	# Act
	var harness: DataHarness = RenderDataFactory.run({"shadow_looks": looks})
	# Assert
	_assert_refused_naming(harness, "shadow_looks.d")


func test_a_map_size_outside_1024_2048_4096_refuses_the_file() -> void:
	# Arrange
	var looks: Dictionary = RenderDataFactory.knobs()["shadow_looks"].duplicate(true)
	looks["c"]["map_size"] = 3000
	# Act
	var harness: DataHarness = RenderDataFactory.run({"shadow_looks": looks})
	# Assert
	_assert_refused_naming(harness, "map_size")


func test_shade_patch_as_a_word_refuses_the_file() -> void:
	_assert_refused_naming(RenderDataFactory.run({"shade_patch": "yes"}), "shade_patch")


func test_haze_fade_edge_above_its_bound_is_reported_by_the_cross_check() -> void:
	# Arrange: 0.5 m beside haze_blend_side 1.0 m (bound 0.255 m), inside its own 0.1 to 0.7 range.
	var overrides: Dictionary = {"haze_blend": 4.0, "haze_blend_side": 1.0, "haze_fade_edge": EDGE_ABOVE_THE_BOUND}
	# Act
	var harness: DataHarness = RenderDataFactory.run(overrides)
	# Assert
	_assert_cross_check_reports(harness, "haze_fade_edge")


func test_haze_fade_edge_0_7_passes_beside_haze_blend_side_4() -> void:
	# The record's own example: at 4 m by 4 m the bound is 0.76 m, so 0.7 m passes.
	var harness: DataHarness = RenderDataFactory.run({"haze_blend": 4.0, "haze_blend_side": 4.0, "haze_fade_edge": 0.7})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))


func test_the_edge_is_checked_against_the_held_side_not_the_written_one() -> void:
	# haze_blend_side 6 is held to haze_blend 4 first (case e); the edge 0.7 then passes at (4, 4).
	var harness: DataHarness = RenderDataFactory.run({"haze_blend": 4.0, "haze_blend_side": 6.0, "haze_fade_edge": 0.7})

	assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))
	assert_eq(_entries_naming(harness, "haze_fade_edge").size(), 0, str(harness.report.as_lines()))


func test_shares_above_instance_uniform_max_are_reported_by_the_cross_check() -> void:
	# Arrange: the shares' sum is 136; instance_uniform_max 100 is inside its 0 to 255 range.
	var overrides: Dictionary = {"instance_uniform_max": 100}
	# Act
	var harness: DataHarness = RenderDataFactory.run(overrides)
	# Assert
	_assert_cross_check_reports(harness, "instance_slot_shares")


func test_shares_equal_to_instance_uniform_max_pass() -> void:
	var harness: DataHarness = RenderDataFactory.run({"instance_uniform_max": 136})

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
