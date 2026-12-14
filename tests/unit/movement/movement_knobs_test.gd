## Party movement story 001: Movement's view knobs (`movement_view.json`, sealed `ViewKnobs`), its
## own tuning with the party's `BodyKnobs` (`movement_tuning.json`, sealed `MovementKnobs`), the
## `party_walk_speed` stat row (`movement_stats.json`) and the two option rows
## (`movement_options.json`, read as `ViewOptions`) are data checked at Boot (ADR-0017 Decision 9;
## ADR-0010 Decision 14; ADR-0007; ADR-0015 Decision 8). A value outside its GDD safe range, a
## missing knob, or a failed cross check refuses the file. Driven through `MemoryDataSource`,
## except the one test that reads the shipped files.
extends "res://tests/support/test_case.gd"

const VIEW_PATH: String = DataFixtures.ROOT + "/movement/movement_view.json"
const TUNING_PATH: String = DataFixtures.ROOT + "/movement/movement_tuning.json"
const STATS_PATH: String = DataFixtures.ROOT + "/movement/movement_stats.json"
const OPTIONS_PATH: String = DataFixtures.ROOT + "/movement/movement_options.json"
const SETTINGS_OPTIONS_PATH: String = DataFixtures.ROOT + "/settings/settings_options.json"
const SETTINGS_KNOBS_PATH: String = DataFixtures.ROOT + "/settings/settings_knobs.json"
const NEAR_TOLERANCE: float = 0.0000001


# ---- fixtures ---------------------------------------------------------------------------------

func _view(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"eye_height": 1.6, "pitch_limit_deg": 75.0, "view_return_time": 0.3,
		"step_smooth_time": 0.08, "bob_height": 0.03, "step_length": 1.5, "land_dip_max": 0.12,
		"land_dip_time": 0.2, "dip_start_speed": 4.0, "view_near": 0.1, "view_far": 1000.0,
		"view_aspect_max": 4.0,
	}
	values.merge(overrides, true)
	return values


func _tuning(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"turn_speed_yaw": 180.0, "turn_speed_pitch": 110.0, "mouse_degrees": 0.06,
		"back_factor": 0.75, "speed_floor": 0.3, "careful_factor": 0.4, "accel_time": 0.12,
		"stop_time": 0.08, "wade_depth": 0.5, "wade_factor": 0.6, "shove_delay": 0.25,
		"shove_factor": 0.35, "push_speed_max": 8.0, "push_decay_time": 0.3,
		"platform_speed_max": 6.0, "safe_ground_time": 1.0, "stuck_return_time": 2.0,
		"place_search": 2.0, "return_fade": 0.15,
		"body_radius": 0.4, "body_height": 1.8, "step_height": 0.4, "max_slope": 40.0,
		"ground_probe_step": 0.1, "slide_speed": 4.0, "air_control": 0.3, "fall_accel": 22.0,
		"fall_speed_max": 30.0, "steer_in_air": true, "pieces_max": 20,
	}
	values.merge(overrides, true)
	return values


func _stat_rows() -> Array:
	return [{"name": "party_walk_speed", "bearer": "party", "base": "constant", "base_value": 5.0,
			"lowest": 1.5, "highest": 9.0, "step": "hundredths", "tier": 3, "owner": "movement"}]


func _option_rows() -> Array:
	return [
		{"id": "movement.view_fov", "kind": "whole", "lo": 50, "hi": 75, "default_number": 60},
		{"id": "movement.view_bob", "kind": "flag", "default_flag": true},
	]


func _files(view: Dictionary, tuning: Dictionary) -> Dictionary:
	return {
		VIEW_PATH: DataHarness.knobs_text(view),
		TUNING_PATH: DataHarness.knobs_text(tuning),
		STATS_PATH: DataHarness.rows_text(_stat_rows()),
		OPTIONS_PATH: DataHarness.rows_text(_option_rows()),
		SETTINGS_OPTIONS_PATH: DataHarness.rows_text([]),
		SETTINGS_KNOBS_PATH: DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
	}


func _run(view_overrides: Dictionary = {}, tuning_overrides: Dictionary = {}) -> DataHarness:
	var schemas: Array[Schema] = [MovementSchema.new(), SettingsSchema.new()]
	return DataHarness.run(_files(_view(view_overrides), _tuning(tuning_overrides)), schemas)


func _view_knobs(harness: DataHarness) -> ViewKnobs:
	return harness.catalog.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs


func _movement_knobs(harness: DataHarness) -> MovementKnobs:
	return harness.catalog.knobs(MovementSchema.TUNING_FILE_ID) as MovementKnobs


# True when some STOP entry's key path names `what`.
func _stopped_naming(harness: DataHarness, what: String) -> bool:
	for entry: ReportEntry in harness.entries_of(ValidationReport.Outcome.STOP):
		if entry.key_path.contains(what):
			return true
	return false


# Runs a row check or cross check alone on a fresh sink; true when it refused the file.
func _refuses(check: Callable, argument: Variant) -> bool:
	var report: ValidationReport = ValidationReport.new()
	var sink: CheckSink = CheckSink.new(report, Log.new(RecordingLogSink.new()), "test",
			ValidationReport.Outcome.STOP, false)
	check.call(argument, sink)
	return sink.file_refused()


func _across_view(view: Dictionary, tuning: Dictionary, fov_hi: float) -> DataView:
	var option_rows: Array = [{"id": &"movement.view_fov", "hi": fov_hi}]
	return DataView.new({MovementSchema.VIEW_FILE_ID: view, MovementSchema.TUNING_FILE_ID: tuning},
			{&"settings_options": option_rows})


# ---- criterion 1: the view knobs --------------------------------------------------------------

func test_the_schema_declares_no_fault() -> void:
	# Arrange
	var schema: MovementSchema = MovementSchema.new()
	# Act
	var faults: PackedStringArray = schema.faults([SettingsSchema.new()] as Array[Schema])
	# Assert
	assert_eq(faults.size(), 0, str(faults))
	assert_eq(schema.slug, &"movement")


func test_the_starting_view_knobs_load_clean_into_a_sealed_record() -> void:
	# Arrange
	var expected: Dictionary = _view()
	# Act
	var harness: DataHarness = _run()
	var knobs: ViewKnobs = _view_knobs(harness)
	# Assert
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	if not assert_not_null(knobs):
		return
	for field: String in expected:
		assert_almost_eq(float(knobs.get(field)), float(expected[field]), NEAR_TOLERANCE, field)
	assert_true(knobs._sealed)
	var spec: RowSpec = MovementSchema.new().files[0].rows
	assert_eq(DataAsserts.record_shape_problems(knobs, spec), PackedStringArray())


func test_view_near_zero_refuses_the_file_naming_view_near() -> void:
	# Act
	var harness: DataHarness = _run({"view_near": 0.0})
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "view_near"), str(harness.report.as_lines()))
	assert_null(_view_knobs(harness))


func test_view_return_time_zero_refuses_the_file_naming_it() -> void:
	# Act
	var harness: DataHarness = _run({"view_return_time": 0.0})
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "view_return_time"), str(harness.report.as_lines()))


func test_view_far_fifty_refuses_the_file_naming_it() -> void:
	# Act
	var harness: DataHarness = _run({"view_far": 50.0})
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "view_far"), str(harness.report.as_lines()))


func test_each_view_row_check_fails_alone() -> void:
	# Each of ADR-0017 D9's three single-file checks, with every other value good. The ranges
	# already refuse these values, so the checks are run alone here (QA: "each cross check failed
	# alone").
	var check: Callable = MovementSchema.refuse_view_planes_and_return
	assert_false(_refuses(check, _view()), "the starting values pass")
	assert_true(_refuses(check, _view({"view_near": 0.0})), "view_near > 0")
	assert_true(_refuses(check, _view({"view_return_time": 0.0})), "view_return_time > 0")
	assert_true(_refuses(check, _view({"view_far": 100.0})), "view_far > view_near x 1000")
	assert_false(_refuses(check, _view({"view_far": 100.1})), "just above view_near x 1000 passes")


func test_each_view_knob_at_both_ends_of_its_range_passes_and_past_them_refuses() -> void:
	# knob, lowest, highest (GDD Tuning Knobs; ADR-0017 D9 for the three it adds)
	var cases: Array = [
		["eye_height", 1.4, 1.65], ["pitch_limit_deg", 60.0, 89.0], ["view_return_time", 0.1, 0.8],
		["step_smooth_time", 0.0, 0.2], ["bob_height", 0.0, 0.08], ["step_length", 0.8, 2.5],
		["land_dip_max", 0.0, 0.3], ["land_dip_time", 0.1, 0.5], ["dip_start_speed", 2.0, 10.0],
		["view_near", 0.05, 0.12], ["view_far", 300.0, 4000.0], ["view_aspect_max", 3.56, 5.0],
	]
	for case: Array in cases:
		# bob_height's top would fail the roof check at body_height 1.8: lift the body for it.
		var tall: Dictionary = {"body_height": 2.0}
		# view_aspect_max's top at view_near 0.1 fails the corner check (ADR-0017 D9): near 0.08.
		var near_low: Dictionary = {"view_near": 0.08} if case[0] == "view_aspect_max" else {}
		# view_near 0.12 at the corner check: passes by the record (refuses only above 0.120).
		for end: int in [1, 2]:
			var view: Dictionary = near_low.duplicate()
			view[case[0]] = case[end]
			var harness: DataHarness = _run(view, tall)
			assert_false(harness.report.stops_boot(), "%s %s: %s" % [case[0], case[end], str(harness.report.as_lines())])
		var low: float = float(case[1]) - 0.01 if float(case[1]) > 0.0 else -0.01
		var below: DataHarness = _run({case[0]: low}, tall)
		var above: DataHarness = _run({case[0]: float(case[2]) * 1.01 + 0.01}, tall)
		assert_true(_stopped_naming(below, case[0]), "%s below its range" % case[0])
		assert_true(_stopped_naming(above, case[0]), "%s above its range" % case[0])


func test_a_missing_view_knob_is_refused_not_defaulted() -> void:
	# Arrange
	var view: Dictionary = _view()
	view.erase("bob_height")
	var schemas: Array[Schema] = [MovementSchema.new(), SettingsSchema.new()]
	# Act
	var harness: DataHarness = DataHarness.run(_files(view, _tuning()), schemas)
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "bob_height"), str(harness.report.as_lines()))
	assert_null(_view_knobs(harness))


# ---- criterion 2: Movement's own knobs and the body -------------------------------------------

func test_the_starting_tuning_loads_clean_into_sealed_movement_and_body_knobs() -> void:
	# Arrange
	var expected: Dictionary = _tuning()
	# Act
	var harness: DataHarness = _run()
	var knobs: MovementKnobs = _movement_knobs(harness)
	# Assert
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	if not assert_not_null(knobs):
		return
	for field: String in ["turn_speed_yaw", "turn_speed_pitch", "mouse_degrees", "back_factor",
			"speed_floor", "careful_factor", "accel_time", "stop_time", "wade_depth", "wade_factor",
			"shove_delay", "shove_factor", "push_speed_max", "push_decay_time", "platform_speed_max",
			"safe_ground_time", "stuck_return_time", "place_search", "return_fade"]:
		assert_almost_eq(float(knobs.get(field)), float(expected[field]), NEAR_TOLERANCE, field)
	assert_true(knobs._sealed)
	var body: BodyKnobs = knobs.body
	if not assert_not_null(body):
		return
	assert_almost_eq(body.radius, 0.4, NEAR_TOLERANCE)
	assert_almost_eq(body.height, 1.8, NEAR_TOLERANCE)
	assert_almost_eq(body.step_height, 0.4, NEAR_TOLERANCE)
	assert_almost_eq(body.max_slope_deg, 40.0, NEAR_TOLERANCE)
	assert_almost_eq(body.ground_probe_step, 0.1, NEAR_TOLERANCE)
	assert_almost_eq(body.slide_speed, 4.0, NEAR_TOLERANCE)
	assert_almost_eq(body.air_control, 0.3, NEAR_TOLERANCE)
	assert_almost_eq(body.fall_accel, 22.0, NEAR_TOLERANCE)
	assert_almost_eq(body.fall_speed_max, 30.0, NEAR_TOLERANCE)
	assert_eq(body.steer_in_air, true)
	assert_eq(body.pieces_max, 20)
	assert_true(body._sealed)


func test_each_tuning_knob_at_both_ends_of_its_range_passes_and_past_them_refuses() -> void:
	# knob, lowest, highest (the GDD's Tuning Knobs safe ranges; pieces_max ADR-0010's 20)
	var cases: Array = [
		["turn_speed_yaw", 90.0, 360.0], ["turn_speed_pitch", 60.0, 240.0],
		["mouse_degrees", 0.02, 0.15], ["back_factor", 0.5, 1.0], ["speed_floor", 0.1, 0.6],
		["careful_factor", 0.2, 0.8], ["accel_time", 0.02, 0.5], ["stop_time", 0.02, 0.5],
		["wade_depth", 0.3, 0.8], ["wade_factor", 0.3, 1.0], ["shove_delay", 0.1, 0.6],
		["shove_factor", 0.2, 0.6], ["push_speed_max", 2.0, 15.0], ["push_decay_time", 0.1, 1.0],
		["platform_speed_max", 3.0, 10.0], ["safe_ground_time", 0.3, 3.0],
		["stuck_return_time", 0.5, 5.0], ["place_search", 1.0, 5.0], ["return_fade", 0.0, 0.5],
		["body_radius", 0.35, 0.5], ["body_height", 1.8, 2.0], ["step_height", 0.25, 0.5],
		["max_slope", 30.0, 50.0], ["ground_probe_step", 0.05, 0.2], ["slide_speed", 2.0, 8.0],
		["air_control", 0.0, 1.0], ["fall_accel", 10.0, 40.0], ["fall_speed_max", 15.0, 60.0],
	]
	for case: Array in cases:
		for end: int in [1, 2]:
			var harness: DataHarness = _run({}, {case[0]: case[end]})
			assert_false(harness.report.stops_boot(), "%s %s: %s" % [case[0], case[end], str(harness.report.as_lines())])
		# body_radius's GDD floor is 0.3, but at view_near 0.1 the corner check refuses under
		# 0.332 (ADR-0017 D9); the range end is checked with the view's own floor below.
		var lowest: float = 0.3 if case[0] == "body_radius" else float(case[1])
		var low: float = lowest - 0.01 if lowest > 0.0 else -0.01
		assert_true(_stopped_naming(_run({}, {case[0]: low}), case[0]), "%s below its range" % case[0])
		assert_true(_stopped_naming(_run({}, {case[0]: float(case[2]) * 1.01 + 0.01}), case[0]),
				"%s above its range" % case[0])


func test_body_radius_at_the_gdd_floor_passes_with_a_nearer_view() -> void:
	# Act: 0.3 m with view_near 0.05 (0.166 m corner reach) is inside both checks.
	var harness: DataHarness = _run({"view_near": 0.05}, {"body_radius": 0.3})
	# Assert
	assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))


func test_pieces_max_other_than_twenty_and_a_missing_knob_are_refused() -> void:
	# Arrange
	var missing: Dictionary = _tuning()
	missing.erase("shove_delay")
	var schemas: Array[Schema] = [MovementSchema.new(), SettingsSchema.new()]
	# Act
	var nineteen: DataHarness = _run({}, {"pieces_max": 19})
	var absent: DataHarness = DataHarness.run(_files(_view(), missing), schemas)
	# Assert
	assert_true(_stopped_naming(nineteen, "pieces_max"), str(nineteen.report.as_lines()))
	assert_true(_stopped_naming(absent, "shove_delay"), str(absent.report.as_lines()))
	assert_null(_movement_knobs(absent))


# ---- criterion 3: the probe check and the two body checks -------------------------------------

func test_probe_step_point_two_at_forty_degrees_passes() -> void:
	# Act: 0.2 x tan(40 deg) = 0.168 m, under step_height 0.4.
	var harness: DataHarness = _run({}, {"ground_probe_step": 0.2, "max_slope": 40.0})
	# Assert
	assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))
	assert_false(_refuses(MovementSchema.refuse_probe_past_step_height,
			_tuning({"ground_probe_step": 0.2, "max_slope": 40.0})))


func test_a_probe_step_reaching_step_height_refuses_the_file() -> void:
	# The ranges keep it under (0.238 m at 0.2 and 50 deg, under 0.25), so the check runs alone:
	# 0.2 x tan(50 deg) = 0.238 m is not under a step_height of 0.2 (rule 9, ruling R50).
	var check: Callable = MovementSchema.refuse_probe_past_step_height
	assert_true(_refuses(check, _tuning({"ground_probe_step": 0.2, "max_slope": 50.0, "step_height": 0.2})))
	assert_true(_refuses(check, _tuning({"ground_probe_step": 0.2, "max_slope": 46.0, "step_height": 0.2})),
			"0.2 x tan(46) = 0.207 is not under 0.2")
	assert_false(_refuses(check, _tuning({"ground_probe_step": 0.2, "max_slope": 50.0, "step_height": 0.25})))


func test_a_low_roof_over_the_eyes_stops_boot() -> void:
	# Act: 1.8 - 1.65 - 0.08 = 0.07 m, under 0.1 / cos(37.5 deg) = 0.126 m.
	var harness: DataHarness = _run({"eye_height": 1.65, "bob_height": 0.08})
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "body_height"), str(harness.report.as_lines()))


func test_a_body_narrower_than_the_near_planes_corners_stops_boot() -> void:
	# Act: 0.33 m is not above 0.1 x sqrt(1 + 17 x tan^2(37.5 deg)) = 0.3318 m.
	var harness: DataHarness = _run({}, {"body_radius": 0.33})
	# Assert
	assert_true(harness.report.stops_boot())
	assert_true(_stopped_naming(harness, "body_radius"), str(harness.report.as_lines()))


func test_each_body_check_fails_alone_and_reads_the_fov_top_from_the_option_row() -> void:
	var check: Callable = MovementSchema.refuse_view_cutting_the_body
	# Arrange / Act / Assert: the starting values pass at the row's top of 75 deg.
	assert_false(_refuses(check, _across_view(_view(), _tuning(), 75.0)))
	# The roof check alone: 0.13 m clears 0.126 (passes); 0.12 does not.
	assert_false(_refuses(check, _across_view(_view({"eye_height": 1.64, "bob_height": 0.03}), _tuning(), 75.0)))
	assert_true(_refuses(check, _across_view(_view({"eye_height": 1.65, "bob_height": 0.03}), _tuning(), 75.0)))
	# The corner check alone (0.3318 m at the starting values): 0.332 passes, 0.331 does not.
	assert_false(_refuses(check, _across_view(_view(), _tuning({"body_radius": 0.332}), 75.0)))
	assert_true(_refuses(check, _across_view(_view(), _tuning({"body_radius": 0.331}), 75.0)))
	# The row's top is read, not coded: at 60 deg the 0.331 m body passes.
	assert_false(_refuses(check, _across_view(_view(), _tuning({"body_radius": 0.331}), 60.0)))
	# No view_fov row: refused, not guessed.
	var no_row: DataView = DataView.new({MovementSchema.VIEW_FILE_ID: _view(),
			MovementSchema.TUNING_FILE_ID: _tuning()}, {&"settings_options": []})
	assert_true(_refuses(check, no_row))


# ---- criterion 4: the stat row and the options ------------------------------------------------

func test_the_stat_row_gives_party_walk_speed_for_the_party() -> void:
	# Act
	var harness: DataHarness = _run()
	var rows: Array = harness.catalog.records(MovementSchema.STATS_FILE_ID)
	# Assert
	assert_eq(rows.size(), 1, str(harness.report.as_lines()))
	if rows.size() != 1:
		return
	var row: StatDef = rows[0] as StatDef
	assert_not_null(row, "the row is sealed as Heroes and party's StatDef (H&P story 004)")
	if row == null:
		return
	assert_eq(row.stat_name, &"party_walk_speed")
	assert_eq(row.bearer, &"party")
	assert_eq(row.tier, 3)
	assert_eq(row.base, &"constant")
	assert_almost_eq(row.base_value, 5.0, NEAR_TOLERANCE)
	assert_almost_eq(row.lowest, 1.5, NEAR_TOLERANCE)
	assert_almost_eq(row.highest, 9.0, NEAR_TOLERANCE)
	assert_eq(row.step, &"hundredths")
	assert_almost_eq(row.step_size(), 0.01, NEAR_TOLERANCE)
	assert_eq(row.base_steps, 500)
	assert_eq(row.owner, &"movement")
	assert_true(row.is_sealed())


func test_a_calling_base_is_refused_in_movements_stats_file() -> void:
	# Heroes and party story 001: a `calling` base is H&P's own (formulas 3 and 4).
	var good: Dictionary = _stat_rows()[0]
	var bad: Dictionary = good.duplicate()
	bad["name"] = "party_odd_speed"
	bad["base"] = "calling"
	var files: Dictionary = _files(_view(), _tuning())
	files[STATS_PATH] = DataHarness.rows_text([good, bad])
	# Act
	var harness: DataHarness = DataHarness.run(files, [MovementSchema.new(), SettingsSchema.new()] as Array[Schema])
	# Assert
	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].key_path.contains("base"), refused[0].as_line())
	assert_eq(harness.catalog.records(MovementSchema.STATS_FILE_ID).size(), 1)


func test_a_walk_speed_outside_the_gdd_ranges_is_refused() -> void:
	# walk_speed_base 3.5 to 6.5, walk_speed_min 0.8 to 2.5, walk_speed_max 6 to 10.
	var check: Callable = MovementSchema.refuse_walk_speed_out_of_range
	var good: Dictionary = _stat_rows()[0]
	assert_false(_row_refuses(check, good))
	for bad: Array in [["base_value", 3.4], ["base_value", 6.6], ["lowest", 0.7], ["lowest", 2.6],
			["highest", 5.9], ["highest", 10.1]]:
		var row: Dictionary = good.duplicate()
		row[bad[0]] = bad[1]
		assert_true(_row_refuses(check, row), "%s %s" % bad)


func test_the_option_rows_give_view_fov_sixty_and_view_bob_on() -> void:
	# Arrange
	var harness: DataHarness = _run()
	var defs: Array[OptionDef] = []
	defs.assign(harness.catalog.records(&"settings_options"))
	# Act
	var options: ViewOptions = ViewOptions.from_options(FixedOptions.new(defs))
	# Assert
	assert_eq(defs.size(), 2, str(harness.report.as_lines()))
	assert_eq(options.view_fov, 60)
	assert_eq(options.view_bob, true)


func test_the_option_ids_are_spelled_only_in_view_options() -> void:
	# Arrange
	var found: Array[String] = []
	# Act
	_scan("res://src", found)
	# Assert
	assert_eq(found, ["res://src/gameplay/movement/view_options.gd"] as Array[String])


func test_the_shipped_files_load_clean_and_match_the_starting_values() -> void:
	# Arrange: the shipped files, read as the game reads them.
	var logger: Log = Log.new(RecordingLogSink.new())
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), logger, false)
	var schemas: Array[Schema] = [MovementSchema.new(), SettingsSchema.new()]
	# Act
	var report: ValidationReport = catalog.load_all(DataFixtures.ROOT, schemas)
	# Assert: nothing of Movement's or Settings' refused, held or stopped (other modules' files
	# are unclaimed here and only warned about).
	for outcome: ValidationReport.Outcome in [ValidationReport.Outcome.STOP,
			ValidationReport.Outcome.REFUSED, ValidationReport.Outcome.CLAMPED]:
		assert_eq(report.count_of(outcome), 0, str(report.as_lines()))
	var view: ViewKnobs = catalog.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs
	var tuning: MovementKnobs = catalog.knobs(MovementSchema.TUNING_FILE_ID) as MovementKnobs
	if not assert_not_null(view) or not assert_not_null(tuning):
		return
	for field: String in _view():
		assert_almost_eq(float(view.get(field)), float(_view()[field]), NEAR_TOLERANCE, field)
	for field: String in _tuning():
		if tuning.get(field) != null:
			assert_almost_eq(float(tuning.get(field)), float(_tuning()[field]), NEAR_TOLERANCE, field)
	assert_almost_eq(tuning.body.radius, 0.4, NEAR_TOLERANCE)
	assert_eq(catalog.records(MovementSchema.STATS_FILE_ID).size(), 1)


# ---- helpers ----------------------------------------------------------------------------------

func _row_refuses(check: Callable, row: Dictionary) -> bool:
	var report: ValidationReport = ValidationReport.new()
	var sink: CheckSink = CheckSink.new(report, Log.new(RecordingLogSink.new()), "test",
			ValidationReport.Outcome.STOP, false)
	check.call(row, sink)
	return sink.row_refused() or sink.file_refused()


func _scan(dir_path: String, found: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir_path):
		_scan(dir_path + "/" + sub, found)
	for file_name: String in DirAccess.get_files_at(dir_path):
		if not file_name.ends_with(".gd"):
			continue
		var path: String = dir_path + "/" + file_name
		var text: String = FileAccess.get_file_as_string(path)
		if text.contains("movement.view_fov") or text.contains("movement.view_bob"):
			found.append(path)
