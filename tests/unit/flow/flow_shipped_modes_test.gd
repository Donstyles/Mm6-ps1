## Frame-loop story 010: the shipped mode table holds the combat room's six modes with rule 11's
## values (GDD AC-12). Reads the real files under `assets/data/flow/` through `FlowSchema`.
extends "res://tests/support/test_case.gd"

var _report: ValidationReport
var _rows: Array[ModeRow]
var _tuning: FlowTuning


func before_each() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	# Every module's schema, so no shipped file is left unclaimed.
	var schemas: Array[Schema] = [CoreSchema.new(), SettingsSchema.new(), InputSchema.new(), FlowSchema.new(),
			KitLookSchema.new(), SoundSchema.new()]
	_report = catalog.load_all("res://assets/data", schemas)
	_rows = catalog.records(&"flow_modes")
	_tuning = catalog.knobs(&"flow_tuning") as FlowTuning


func _row(id: StringName) -> ModeRow:
	for row: ModeRow in _rows:
		if row.mode_id == id:
			return row
	return null


func test_the_files_load_with_no_entry() -> void:
	assert_eq(_report.entries().size(), 0)


func test_exactly_the_combat_rooms_six_modes_and_title_are_listed() -> void:
	var ids: Array[String] = []
	for row: ModeRow in _rows:
		ids.append(String(row.mode_id))
	ids.sort()

	assert_eq(ids, ["boot", "defeat", "exploring", "loading", "notice", "pause", "title"] as Array[String])


func test_each_row_has_rule_11s_values() -> void:
	var want: Array[ModeRow] = FlowFactory.combat_room()
	for expected: ModeRow in want:
		var got: ModeRow = _row(expected.mode_id)
		assert_not_null(got, str(expected.mode_id))
		if got == null:
			continue
		assert_eq(got.kind, expected.kind, str(expected.mode_id))
		assert_eq(got.level, expected.level, str(expected.mode_id))
		assert_eq(got.context, expected.context, str(expected.mode_id))
		assert_eq(got.entered_from, expected.entered_from, str(expected.mode_id))
		assert_eq(got.pause_menu, expected.pause_menu, str(expected.mode_id))
		assert_eq(got.priority, expected.priority, str(expected.mode_id))
		assert_eq(got.phases, expected.phases, str(expected.mode_id))
		assert_eq(got.phase_contexts, expected.phase_contexts, str(expected.mode_id))
		assert_eq(got.phase_plates, expected.phase_plates, str(expected.mode_id))
		assert_eq(got.choices, expected.choices, str(expected.mode_id))


func test_defeat_and_notice_have_the_stated_phases_and_priorities() -> void:
	var defeat: ModeRow = _row(&"defeat")

	assert_eq(defeat.phases, [&"watching", &"menu"] as Array[StringName])
	assert_eq(defeat.phase_contexts, [&"watching", &"menu"] as Array[StringName])
	assert_eq(defeat.phase_plates, [true, false] as Array[bool])
	assert_eq(defeat.priority, 90)
	assert_eq(_row(&"notice").priority, 95)
	assert_eq(_row(&"pause").choices, [&"resume", &"quit"] as Array[StringName])
	assert_eq(defeat.choices, [&"try_again", &"quit"] as Array[StringName])


func test_the_knobs_hold_the_tuning_knobs_tables_values() -> void:
	assert_almost_eq(_tuning.max_world_step, 0.10, 0.00001)
	assert_almost_eq(_tuning.slow_max_duration, 1.0, 0.00001)
	assert_almost_eq(_tuning.resume_delay, 0.0, 0.00001)
	assert_eq(_tuning.max_stack_depth, 6)
	assert_almost_eq(_tuning.loading_stall_time, 30.0, 0.00001)
	assert_almost_eq(_tuning.party_down_hold, 1.5, 0.00001)
