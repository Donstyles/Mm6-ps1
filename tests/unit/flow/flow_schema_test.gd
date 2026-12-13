## Frame-loop story 009: Game flow's schema reads its knobs and its mode table from data (GDD
## AC-31; ADR-0007 Decisions 2, 5 and 7). Uses `MemoryDataSource` through `DataHarness`.
extends "res://tests/support/test_case.gd"

const TUNING_PATH: String = "res://assets/data/flow/flow_tuning.json"
const MODES_PATH: String = "res://assets/data/flow/flow_modes.json"


func _load(files: Dictionary) -> DataHarness:
	var schemas: Array[Schema] = [SettingsSchema.new(), FlowSchema.new()]
	var with_settings: Dictionary = files.duplicate()
	with_settings["res://assets/data/settings/settings_options.json"] = DataHarness.rows_text([])
	with_settings["res://assets/data/settings/settings_knobs.json"] = DataHarness.knobs_text(
			{"write_delay": 0.5, "retry_delay": 5.0})
	return DataHarness.run(with_settings, schemas)


func test_the_factory_files_load_clean_into_sealed_records() -> void:
	var harness: DataHarness = _load(FlowFactory.files())
	var tuning: FlowTuning = harness.catalog.knobs(&"flow_tuning") as FlowTuning
	var rows: Array[ModeRow] = harness.catalog.records(&"flow_modes")

	assert_eq(harness.report.entries().size(), 0)
	assert_not_null(tuning)
	assert_true(tuning._sealed)
	assert_eq(rows.size(), 6)
	assert_true(rows[0]._sealed)
	assert_true(rows.is_read_only())


func test_the_loaded_rows_equal_the_factorys() -> void:
	var rows: Array[ModeRow] = _load(FlowFactory.files()).catalog.records(&"flow_modes")
	var expected: Array[ModeRow] = FlowFactory.combat_room()

	for i: int in expected.size():
		var got: ModeRow = rows[i]
		var want: ModeRow = expected[i]
		assert_eq(got.mode_id, want.mode_id)
		assert_eq(got.kind, want.kind)
		assert_eq(got.level, want.level)
		assert_eq(got.context, want.context)
		assert_eq(got.phases, want.phases)
		assert_eq(got.phase_contexts, want.phase_contexts)
		assert_eq(got.phase_plates, want.phase_plates)
		assert_eq(got.entered_from, want.entered_from)
		assert_eq(got.pause_menu, want.pause_menu)
		assert_eq(got.priority, want.priority)
		assert_eq(got.choices, want.choices)


func test_the_knobs_record_has_the_gdds_values() -> void:
	var tuning: FlowTuning = _load(FlowFactory.files()).catalog.knobs(&"flow_tuning") as FlowTuning

	assert_almost_eq(tuning.max_world_step, 0.10, 0.00001)
	assert_almost_eq(tuning.slow_max_duration, 1.0, 0.00001)
	assert_almost_eq(tuning.resume_delay, 0.0, 0.00001)
	assert_eq(tuning.max_stack_depth, 6)
	assert_almost_eq(tuning.loading_stall_time, 30.0, 0.00001)
	assert_almost_eq(tuning.party_down_hold, 1.5, 0.00001)


func test_game_flow_built_from_loaded_records_gives_a_world_step_of_the_files_cap() -> void:
	var launch_exploring: Dictionary = FlowFactory.row_json(&"exploring")
	launch_exploring["entered_from"] = ["launch"]
	var files: Dictionary = {
		TUNING_PATH: FlowFactory.tuning_json({"max_world_step": 0.05}),
		MODES_PATH: FlowFactory.modes_json([launch_exploring]),
	}
	var harness: DataHarness = _load(files)
	var rows: Array[ModeRow] = harness.catalog.records(&"flow_modes")
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, harness.logger)
	var flow: GameFlow = GameFlow.new(rows, harness.catalog.knobs(&"flow_tuning") as FlowTuning,
			ClockWriter.new(view), view, RecordingAppExit.new(), deferrer, harness.logger)
	var loop: FrameLoop = FrameLoop.new()
	loop.setup(deferrer, flow.clock_source(), view, harness.logger, false)
	loop.add_step(&"f0_modes", flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	flow.start(&"exploring", no_tasks, &"")

	loop.run_frames(1, 0.75)
	loop.free()

	assert_almost_eq(view.world_step(), 0.05, 0.00001)


func test_each_knob_outside_its_range_is_clamped_and_named() -> void:
	var cases: Array[Array] = [
		["max_world_step", 0.04, 0.05], ["max_world_step", 0.5, 0.20],
		["slow_max_duration", 0.05, 0.1], ["slow_max_duration", 5.0, 3.0],
		["resume_delay", -0.5, 0.0], ["resume_delay", 2.0, 1.0],
		["max_stack_depth", 3, 4], ["max_stack_depth", 11, 10],
		["loading_stall_time", 5.0, 10.0], ["loading_stall_time", 500.0, 120.0],
		["party_down_hold", 0.1, 0.5], ["party_down_hold", 9.0, 4.0],
	]
	for case: Array in cases:
		var harness: DataHarness = _load(FlowFactory.files([], {case[0]: case[1]}))
		var tuning: FlowTuning = harness.catalog.knobs(&"flow_tuning") as FlowTuning
		var clamped: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.CLAMPED)

		assert_false(harness.report.stops_boot(), str(case))
		assert_eq(clamped.size(), 1, str(case))
		assert_true(clamped.size() == 1 and clamped[0].key_path.contains(case[0]), str(case))
		assert_almost_eq(float(tuning.get(case[0])), float(case[2]), 0.00001, str(case))


func test_a_fraction_in_a_whole_knob_is_not_rounded() -> void:
	var harness: DataHarness = _load(FlowFactory.files([], {"max_stack_depth": 6.5}))

	assert_true(harness.report.stops_boot())
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 0)


func test_a_missing_knob_or_file_stops_boot() -> void:
	var files: Dictionary = FlowFactory.files()
	files.erase(TUNING_PATH)
	assert_true(_load(files).report.stops_boot())
	files = FlowFactory.files()
	files.erase(MODES_PATH)
	assert_true(_load(files).report.stops_boot())
	assert_true(_load({TUNING_PATH: DataHarness.knobs_text({"max_world_step": 0.1})}).report.stops_boot())


func test_a_row_missing_a_field_is_refused_alone() -> void:
	var broken: Dictionary = FlowFactory.row_json(&"exploring")
	broken.erase("priority")
	var good: Dictionary = FlowFactory.row_json(&"boot")
	var harness: DataHarness = _load({TUNING_PATH: FlowFactory.tuning_json(), MODES_PATH: FlowFactory.modes_json([broken, good])})

	assert_eq(harness.catalog.records(&"flow_modes").size(), 1)
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1)


func test_a_bad_kind_or_level_word_refuses_the_row() -> void:
	for field: String in ["kind", "level"]:
		var broken: Dictionary = FlowFactory.row_json(&"boot")
		broken[field] = "sideways"
		var harness: DataHarness = _load({TUNING_PATH: FlowFactory.tuning_json(), MODES_PATH: FlowFactory.modes_json([broken])})

		assert_eq(harness.catalog.records(&"flow_modes").size(), 0, field)
		assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1, field)


func test_a_mode_without_phases_needs_a_context() -> void:
	var broken: Dictionary = FlowFactory.row_json(&"boot")
	broken.erase("context")
	var harness: DataHarness = _load({TUNING_PATH: FlowFactory.tuning_json(), MODES_PATH: FlowFactory.modes_json([broken])})

	assert_eq(harness.catalog.records(&"flow_modes").size(), 0)
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1)


func test_phases_need_a_context_each_and_plates_are_all_or_none() -> void:
	var short_contexts: Dictionary = FlowFactory.row_json(&"defeat")
	short_contexts["phase_contexts"] = ["watching"]
	var odd_plates: Dictionary = FlowFactory.row_json(&"defeat")
	odd_plates["mode_id"] = "defeat_b"
	odd_plates["phase_plates"] = [true]
	var no_plates: Dictionary = FlowFactory.row_json(&"defeat")
	no_plates["mode_id"] = "defeat_c"
	no_plates.erase("phase_plates")
	var harness: DataHarness = _load({TUNING_PATH: FlowFactory.tuning_json(),
			MODES_PATH: FlowFactory.modes_json([short_contexts, odd_plates, no_plates])})
	var rows: Array[ModeRow] = harness.catalog.records(&"flow_modes")

	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 2)
	assert_eq(rows.size(), 1)
	assert_eq(rows[0].phase_plates, [false, false] as Array[bool])


func test_a_repeated_mode_id_is_refused() -> void:
	var rows_in: Array = [FlowFactory.row_json(&"boot"), FlowFactory.row_json(&"boot")]
	var harness: DataHarness = _load({TUNING_PATH: FlowFactory.tuning_json(), MODES_PATH: FlowFactory.modes_json(rows_in)})

	assert_eq(harness.catalog.records(&"flow_modes").size(), 1)
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1)


func test_an_entry_naming_a_mode_that_is_not_present_is_kept() -> void:
	# Rule 12: Game flow's own rows name modes other systems add; story 033 checks the rest.
	var harness: DataHarness = _load(FlowFactory.files([&"loading"]))

	assert_eq(harness.report.entries().size(), 0)
	assert_eq(harness.catalog.records(&"flow_modes").size(), 1)


func test_the_schema_is_sound_and_the_records_match_it() -> void:
	var schema: FlowSchema = FlowSchema.new()

	assert_eq(schema.faults(), PackedStringArray())
	assert_eq(DataAsserts.record_shape_problems(FlowFactory.tuning(), schema.files[0].rows), PackedStringArray())
