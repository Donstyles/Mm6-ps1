## Frame-loop story 033: a mode row with no pause level, or with an input context Input does not
## have, is refused and named in the report (GDD AC-02; ADR-0007 Decision 6).
extends "res://tests/support/test_case.gd"

const MODES_PATH: String = "res://assets/data/flow/flow_modes.json"


func _modes_file(rows_in: Array) -> Dictionary:
	var files: Dictionary = FlowFactory.files()
	files[MODES_PATH] = FlowFactory.modes_json(rows_in)
	return files


func _input_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	rows.append({"contexts": [&"exploring", &"menu"]})
	rows.append({"contexts": [&"watching", &"conversation"]})
	return rows


# Runs the across check on `modes` (row dictionaries) as the catalog does, with Input's rows.
func _across(modes: Array[Dictionary], input_rows: Array[Dictionary]) -> ValidationReport:
	var report: ValidationReport = ValidationReport.new()
	var view: DataView = DataView.new({}, {&"flow_modes": modes, &"input_actions": input_rows})
	var sink: CheckSink = CheckSink.new(report, Log.new(RecordingLogSink.new()), "flow (across files)",
			ValidationReport.Outcome.STOP, false)
	var schema: FlowSchema = FlowSchema.new()
	for check: Callable in schema.across:
		check.call(view, sink)
	return report


func _mode(id: String, context: String, phases: Array = []) -> Dictionary:
	return {"mode_id": StringName(id), "context": StringName(context), "phases": phases,
			"phase_contexts": phases}


func test_a_row_missing_its_pause_level_is_not_in_the_records_and_is_named() -> void:
	var broken: Dictionary = FlowFactory.row_json(&"pause")
	broken.erase("level")
	var harness: DataHarness = DataHarness.run(_modes_file([FlowFactory.row_json(&"exploring"), broken]),
			[FlowSchema.new()] as Array[Schema])
	var rows: Array[ModeRow] = harness.catalog.records(&"flow_modes")

	assert_eq(rows.size(), 1)
	assert_eq(rows[0].mode_id, &"exploring")
	var named: bool = false
	for entry: ReportEntry in harness.report.entries():
		named = named or (entry.key_path.contains("level") and entry.consequence.contains("refused"))
	assert_true(named, "the report names the row's level")


func test_a_mode_with_a_context_input_does_not_have_is_named_in_the_report() -> void:
	var report: ValidationReport = _across([_mode("flier", "flying")], _input_rows())

	assert_eq(report.entries().size(), 1)
	assert_true(report.entries()[0].key_path.contains("flier"))
	assert_true(report.entries()[0].found.contains("flying"))


func test_a_phase_context_input_does_not_have_is_named_too() -> void:
	var report: ValidationReport = _across([_mode("defeat", "", ["watching", "flying"])], _input_rows())

	assert_eq(report.entries().size(), 1)
	assert_true(report.entries()[0].found.contains("flying"))


func test_contexts_input_has_and_blocked_pass() -> void:
	var report: ValidationReport = _across([_mode("a", "menu"), _mode("b", "blocked"),
			_mode("c", "", ["watching", "menu"])], _input_rows())

	assert_eq(report.entries().size(), 0)


func test_nothing_is_checked_when_input_has_no_rows() -> void:
	var none: Array[Dictionary] = []

	assert_eq(_across([_mode("flier", "flying")], none).entries().size(), 0)
