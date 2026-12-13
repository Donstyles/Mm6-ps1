## Story 008: a bad value gets its declared outcome; the loader never guesses cases a to c.
extends "res://tests/support/test_case.gd"

const KNOBS: String = "res://assets/data/bad/bad_knobs.json"
const ROWS: String = "res://assets/data/bad/bad_rows.json"
const OPT_ROWS: String = "res://assets/data/bad/bad_opt_rows.json"
const OPT_KNOBS: String = "res://assets/data/bad/bad_opt_knobs.json"


class BadSchema:
	extends Schema

	func _init() -> void:
		super(&"bad")
		var knobs: RowSpec = RowSpec.new()
		knobs.whole(&"world_lines", 360, 1080, &"lines").on_bad(Bad.CLAMP)
		knobs.number(&"haze", 0.0, 8.0).on_bad(Bad.CLAMP)
		knobs.number(&"soft", 0.0, 1.0).on_bad(Bad.REPORT)
		knobs.whole(&"wide", 0, Schema.WHOLE_LIMIT)
		knobs_file(&"bad_knobs", 1, true, knobs, Callable())
		var rows: RowSpec = RowSpec.new()
		rows.ident(&"id")
		rows.number(&"power", 0.0, 1.0).on_bad(Bad.CLAMP)
		table_file(&"bad_rows", 1, true, rows, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var opt_rows: RowSpec = RowSpec.new()
		opt_rows.ident(&"id")
		table_file(&"bad_opt_rows", 1, false, opt_rows, func(row: Dictionary) -> RefCounted: return RefCounted.new())
		var opt_knobs: RowSpec = RowSpec.new()
		opt_knobs.whole(&"n", 0, 9).optional(5)
		knobs_file(&"bad_opt_knobs", 1, false, opt_knobs, func(row: Dictionary) -> RefCounted: return DataTestRecords.ShapeDef.new())


func _good() -> Dictionary:
	return {
		KNOBS: DataHarness.knobs_text({"world_lines": 720, "haze": 1.0, "soft": 0.5, "wide": 4}),
		ROWS: DataHarness.rows_text([{"id": "a", "power": 0.5}]),
		OPT_ROWS: DataHarness.rows_text([]),
		OPT_KNOBS: DataHarness.knobs_text({"n": 2}),
	}


func _run(files: Dictionary, ship_build: bool = false) -> DataHarness:
	var schemas: Array[Schema] = [BadSchema.new()]
	return DataHarness.run(files, schemas, ship_build)


func test_good_files_give_no_entries() -> void:
	assert_eq(_run(_good()).report.entries().size(), 0)


func test_case_a_optional_table_that_is_not_json_is_empty_with_one_refused() -> void:
	var files: Dictionary = _good()
	files[OPT_ROWS] = "not json"

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_false(harness.report.stops_boot())
	assert_eq(harness.catalog.records(&"bad_opt_rows").size(), 0)


func test_case_a_optional_knobs_file_that_is_malformed_takes_its_defaults() -> void:
	var files: Dictionary = _good()
	files[OPT_KNOBS] = '{"schema": 9, "knobs": {}}'

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_false(harness.report.stops_boot())
	assert_not_null(harness.catalog.knobs(&"bad_opt_knobs"))


func test_case_a_missing_optional_knobs_file_also_takes_its_defaults() -> void:
	var files: Dictionary = _good()
	files.erase(OPT_KNOBS)

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.WARNING), 1)
	assert_not_null(harness.catalog.knobs(&"bad_opt_knobs"))


func test_case_b_a_fraction_in_a_clamped_required_whole_refuses_the_file() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = DataHarness.knobs_text({"world_lines": 540.5, "haze": 1.0, "soft": 0.5, "wide": 4})

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.STOP), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 0)
	assert_true(harness.report.stops_boot())


func test_case_b_a_word_in_a_clamped_number_of_a_table_refuses_only_the_row() -> void:
	var files: Dictionary = _good()
	files[ROWS] = DataHarness.rows_text([{"id": "a", "power": "high"}, {"id": "b", "power": 0.5}])

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 0)
	assert_eq(harness.catalog.records(&"bad_rows").size(), 1)


func test_case_c_whole_limit_as_hi_refuses_2_to_the_53() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = '{"schema": 1, "knobs": {"world_lines": 720, "haze": 1.0, "soft": 0.5, "wide": 9007199254740992}}'

	assert_true(_run(files).report.stops_boot())

	files[KNOBS] = '{"schema": 1, "knobs": {"world_lines": 720, "haze": 1.0, "soft": 0.5, "wide": 9007199254740991}}'
	assert_false(_run(files).report.stops_boot())


func test_a_right_kind_value_out_of_range_under_clamp_is_held_with_one_clamped() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = DataHarness.knobs_text({"world_lines": 5000, "haze": -3.0, "soft": 0.5, "wide": 4})

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 2)
	assert_false(harness.report.stops_boot())
	assert_true(harness.report.entries()[0].consequence.contains("1080"), harness.report.entries()[0].consequence)


func test_a_clamped_row_value_is_held_and_the_row_kept() -> void:
	var files: Dictionary = _good()
	files[ROWS] = DataHarness.rows_text([{"id": "a", "power": 7.0}])

	var harness: DataHarness = _run(files)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 1)
	assert_eq(harness.catalog.records(&"bad_rows").size(), 1)


func test_a_report_value_is_kept_with_one_reported_in_a_development_build() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = DataHarness.knobs_text({"world_lines": 720, "haze": 1.0, "soft": 3.0, "wide": 4})

	var harness: DataHarness = _run(files, false)

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REPORTED), 1)
	assert_false(harness.report.stops_boot())


func test_a_report_value_gives_no_entry_in_a_ship_build() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = DataHarness.knobs_text({"world_lines": 720, "haze": 1.0, "soft": 3.0, "wide": 4})

	assert_eq(_run(files, true).report.entries().size(), 0)


func test_a_knob_missing_with_no_default_refuses_the_file() -> void:
	var files: Dictionary = _good()
	files[KNOBS] = DataHarness.knobs_text({"world_lines": 720})

	assert_true(_run(files).report.stops_boot())
