## Title-screen story 001: the shipped mode table holds a Title row, so the real game leaves Boot
## for Title (game-flow.md mode table; ADR-0004 Decision 4, Launch).
extends "res://tests/support/test_case.gd"

var _rows: Array[ModeRow]
var _report: ValidationReport


func before_each() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var schemas: Array[Schema] = [CoreSchema.new(), SettingsSchema.new(), InputSchema.new(), FlowSchema.new()]
	_report = catalog.load_all("res://assets/data", schemas)
	_rows = catalog.records(&"flow_modes")


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func _title() -> ModeRow:
	for row: ModeRow in _rows:
		if row.mode_id == &"title":
			return row
	return null


func test_the_title_row_loads_with_no_report_entry() -> void:
	var flow_entries: int = 0
	for entry: ReportEntry in _report.entries():
		if entry.file.contains("/flow/"):
			flow_entries += 1
	assert_eq(flow_entries, 0)
	assert_not_null(_title())


func test_the_title_row_has_the_mode_tables_values() -> void:
	var row: ModeRow = _title()
	assert_not_null(row)
	if row == null:
		return
	assert_eq(row.kind, ModeRow.Kind.BASE)
	assert_eq(row.level, ClockView.Level.STOPPED)
	assert_eq(row.context, &"menu")
	assert_eq(row.entered_from, [&"boot", &"loading", &"pause", &"defeat"] as Array[StringName])
	assert_false(row.pause_menu)
	assert_eq(row.priority, 100)
	assert_eq(row.choices.size(), 0)


func test_the_real_game_leaves_boot_for_title_and_runs_no_launch_task() -> void:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = ResDataSource.new()
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	var services: Services = app.services()

	await frames(3)

	assert_eq(services.game_flow.top().mode_id, &"title")
	assert_eq(services.game_flow.top().base_mode_id, &"title")
	assert_eq(services.game_flow.top().reasons, [&"by itself"] as Array[StringName])
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)
