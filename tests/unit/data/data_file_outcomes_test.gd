## Story 003: load_all gives one STOP or WARNING per file-level problem, in the report's form.
extends "res://tests/support/test_case.gd"

const FLOW_KNOBS: String = "res://assets/data/flow/flow_knobs.json"
const FLOW_MODES: String = "res://assets/data/flow/flow_modes.json"
const FLOW_EXTRA: String = "res://assets/data/flow/flow_extra.json"


# A test schema `flow`: a required knobs file, a required table, an optional table.
class FlowTestSchema:
	extends Schema

	func _init() -> void:
		super(&"flow")
		var knobs: RowSpec = RowSpec.new()
		knobs.number(&"max_step", 0.0, 1.0)
		knobs_file(&"flow_knobs", 1, true, knobs, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var modes: RowSpec = RowSpec.new()
		modes.ident(&"id")
		table_file(&"flow_modes", 1, true, modes, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var extra: RowSpec = RowSpec.new()
		extra.ident(&"id")
		table_file(&"flow_extra", 1, false, extra, func(row: Dictionary) -> RefCounted: return RefCounted.new())


func _good_files() -> Dictionary:
	return {
		FLOW_KNOBS: '{"schema": 1, "knobs": {"max_step": 0.25}}',
		FLOW_MODES: '{"schema": 1, "rows": [{"id": "title"}]}',
		FLOW_EXTRA: '{"schema": 1, "rows": [{"id": "more"}]}',
	}


func _run(files: Dictionary) -> DataHarness:
	var schemas: Array[Schema] = [FlowTestSchema.new()]
	return DataHarness.run(files, schemas)


func test_clean_files_give_an_empty_report() -> void:
	var harness: DataHarness = _run(_good_files())

	assert_eq(harness.report.entries().size(), 0)
	assert_false(harness.report.stops_boot())


func test_missing_required_file_gives_one_stop() -> void:
	var files: Dictionary = _good_files()
	files.erase(FLOW_MODES)

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.STOP), 1)
	assert_true(harness.report.stops_boot())


func test_unread_version_gives_one_stop() -> void:
	var files: Dictionary = _good_files()
	files[FLOW_MODES] = '{"schema": 2, "rows": []}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.STOP), 1)


func test_repeated_key_gives_one_stop_naming_the_line() -> void:
	var files: Dictionary = _good_files()
	files[FLOW_KNOBS] = '{"schema": 1,\n"knobs": {"max_step": 0.25,\n"max_step": 0.5}}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	var entry: ReportEntry = harness.report.entries()[0]
	assert_eq(entry.outcome, ValidationReport.Outcome.STOP)
	assert_true(entry.key_path.contains("line 3"), entry.key_path)


func test_unparseable_text_gives_one_stop_naming_the_line() -> void:
	var files: Dictionary = _good_files()
	files[FLOW_MODES] = '{"schema": 1,\n"rows": [\n{"id" "x"}]}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	var entry: ReportEntry = harness.report.entries()[0]
	assert_eq(entry.outcome, ValidationReport.Outcome.STOP)
	assert_true(entry.key_path.contains("line 3"), entry.key_path)
	assert_true(entry.found.contains("not valid JSON"), entry.found)


func test_missing_optional_file_gives_one_warning() -> void:
	var files: Dictionary = _good_files()
	files.erase(FLOW_EXTRA)

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.WARNING), 1)
	assert_false(harness.report.stops_boot())


func test_file_no_schema_claims_gives_one_warning() -> void:
	var files: Dictionary = _good_files()
	files["res://assets/data/flow/flow_stray.json"] = "{}"

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.WARNING), 1)
	assert_true(harness.report.entries()[0].file.ends_with("flow_stray.json"))


func test_unknown_key_gives_one_warning_naming_the_nearest_key() -> void:
	var files: Dictionary = _good_files()
	files[FLOW_KNOBS] = '{"schema": 1, "knobs": {"max_step": 0.25, "max_stpe": 1}}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	var entry: ReportEntry = harness.report.entries()[0]
	assert_eq(entry.outcome, ValidationReport.Outcome.WARNING)
	assert_true(entry.expected.contains("max_step"), entry.expected)


func test_trailing_comma_gives_one_warning() -> void:
	var files: Dictionary = _good_files()
	files[FLOW_MODES] = '{"schema": 1, "rows": [{"id": "title"},]}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.WARNING), 1)
	assert_false(harness.report.stops_boot())


func test_file_claimed_by_two_schemas_stops_boot() -> void:
	var schemas: Array[Schema] = [FlowTestSchema.new(), FlowTestSchema.new()]

	var harness: DataHarness = DataHarness.run(_good_files(), schemas)

	assert_true(harness.report.stops_boot())


func test_every_line_reads_in_the_reports_form() -> void:
	var files: Dictionary = _good_files()
	files.erase(FLOW_MODES)
	files[FLOW_KNOBS] = '{"schema": 1, "knobs": {"max_step": 0.25, "zzz": 1}}'
	files["res://assets/data/flow/flow_stray.json"] = "{}"

	var lines: PackedStringArray = _run(files).report.as_lines()

	assert_eq(lines.size(), 3)
	var form: RegEx = RegEx.create_from_string("\\A\\S.*: .+: expected .+, found .+; .+\\z")
	for line: String in lines:
		assert_not_null(form.search(line), line)
	assert_true(lines[0].begins_with("res://assets/data/flow/"), lines[0])


func test_entries_are_also_logged_as_warnings_with_tag_data() -> void:
	var files: Dictionary = _good_files()
	files.erase(FLOW_MODES)

	var harness: DataHarness = _run(files)

	assert_eq(harness.sink.entries.size(), 1)
	assert_eq(harness.sink.entries[0][0], Log.Level.WARN)
	assert_eq(harness.sink.entries[0][1], &"data")


func test_a_second_load_all_is_a_fault() -> void:
	var harness: DataHarness = _run(_good_files())
	var schemas: Array[Schema] = [FlowTestSchema.new()]

	harness.catalog.load_all(DataFixtures.ROOT, schemas)

	assert_eq(harness.logger.fault_count(), 1)
