## Period rendering story 003, AC 1: the shipped `render_knobs.json` loads with `RenderSchema` and
## no report entry for it, and `RenderKnobs` reads every start value of ADR-0002's knob table (with
## the amendment's `haze_fade_edge` 0.25 m and lead ruling 7's `warm_up_batch` 8) and the three
## `shadow_looks`, with `room_light_reach_max` 12 m (the lead's value of 2026-12-14, standing in for
## 11 Spells and schools). Here because the integration folder is
## the one allowed to read `res://assets/`. Every real schema is loaded, so the file is also seen
## beside the others; App's `BootStages.shipped_schemas()` gains `RenderSchema` by the lead's line.
extends "res://tests/support/test_case.gd"


func test_the_shipped_file_loads_clean_with_the_records_start_values() -> void:
	# Arrange
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var expected: Dictionary = RenderDataFactory.knobs()
	# Act
	var report: ValidationReport = catalog.load_all("res://assets/data", RealSchemas.all())
	# Assert
	for entry: ReportEntry in report.entries():
		assert_false(entry.file.contains("render") or entry.key_path.contains("render_knobs"), entry.as_line())
	var knobs: RenderKnobs = catalog.knobs(RenderSchema.FILE_ID) as RenderKnobs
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
	# Lead value 2026-12-14 (period-rendering EPIC decision 12): the torch and spell lights' bound.
	assert_true(knobs.room_light_reach_max_set)
	if knobs.room_light_reach_max_set:
		assert_almost_eq(knobs.room_light_reach_max, 12.0, 0.0000001, "room_light_reach_max")
	var shares: Dictionary = expected["instance_slot_shares"]
	assert_eq(knobs.instance_slot_shares.figures, shares["figures"])
	assert_eq(knobs.instance_slot_shares.parts, shares["parts"])
	assert_eq(knobs.instance_slot_shares.cards, shares["cards"])
	var looks: Dictionary = expected["shadow_looks"]
	for look_name: String in looks:
		var look: ShadowLook = knobs.shadow_looks.look(StringName(look_name))
		assert_not_null(look, look_name)
		if look != null:
			assert_eq(look.map_size, looks[look_name]["map_size"], look_name)
			assert_eq(look.filter, StringName(looks[look_name]["filter"]), look_name)
