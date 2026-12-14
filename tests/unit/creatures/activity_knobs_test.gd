## Creature behaviour story 101: the activity knobs (ADR-0020 Decision 11) are one sealed record,
## `ActivityKnobs`, read at Boot from `creatures_activity_knobs.json` against `CreaturesSchema`
## (ADR-0007). A value out of range is held to it and reported; a wrong kind refuses the file;
## `activity_interval` is held at or above Game flow's `max_world_step`. Driven through
## `MemoryDataSource`; no file is read.
extends "res://tests/support/test_case.gd"

const FILE_ID: String = "creatures_activity_knobs"
const PATH: String = DataFixtures.ROOT + "/creatures/creatures_activity_knobs.json"
const FLOW_PATH: String = DataFixtures.ROOT + "/flow/flow_tuning.json"
## A `max_world_step` inside Game flow's range (0.05 to 0.2 s) and above the floor of 0.1.
const WORLD_STEP: float = 0.15
## `activity_settle_max` as shipped: story 110's measurement (its Builder notes, the PERF line;
## story 107 shipped 48).
const SHIPPED_SETTLE: int = 32


func _values(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"activity_interval": 0.25,
		"activity_margin": 8.0,
		"route_reach_max": 150.0,
		"demote_delay": 2.0,
		"floor_gap": 2.5,
		"activity_settle_max": 32,
	}
	values.merge(overrides, true)
	return values


func _run(overrides: Dictionary = {}) -> DataHarness:
	var schemas: Array[Schema] = [CreaturesSchema.new()]
	return DataHarness.run({PATH: DataHarness.knobs_text(_values(overrides))}, schemas)


# The file with `field` left out.
func _run_without(field: String) -> DataHarness:
	var values: Dictionary = _values()
	values.erase(field)
	var schemas: Array[Schema] = [CreaturesSchema.new()]
	return DataHarness.run({PATH: DataHarness.knobs_text(values)}, schemas)


# Report entries that stop Boot or refuse the file and name `field`.
func _stops_naming(harness: DataHarness, field: String) -> int:
	var count: int = 0
	for outcome: ValidationReport.Outcome in [ValidationReport.Outcome.STOP,
			ValidationReport.Outcome.REFUSED]:
		for entry: ReportEntry in harness.entries_of(outcome):
			if entry.key_path.contains(field) or entry.as_line().contains(field):
				count += 1
	return count


func _record(harness: DataHarness) -> ActivityKnobs:
	return harness.catalog.knobs(StringName(FILE_ID)) as ActivityKnobs


func _clamped(harness: DataHarness, field: String) -> int:
	var count: int = 0
	for entry: ReportEntry in harness.entries_of(ValidationReport.Outcome.CLAMPED):
		if entry.key_path.contains(field):
			count += 1
	return count


func test_the_schema_declares_no_fault() -> void:
	# Arrange
	var schema: CreaturesSchema = CreaturesSchema.new()
	# Act
	var faults: PackedStringArray = schema.faults([FlowSchema.new()] as Array[Schema])
	# Assert
	assert_eq(faults.size(), 0, str(faults))
	assert_eq(schema.slug, &"creatures")


func test_the_starting_values_load_clean_into_a_sealed_record() -> void:
	# Arrange
	var expected: Dictionary = _values()
	# Act
	var harness: DataHarness = _run()
	var knobs: ActivityKnobs = _record(harness)
	# Assert
	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_not_null(knobs)
	if knobs == null:
		return
	for field: String in expected:
		assert_almost_eq(float(knobs.get(field)), float(expected[field]), 0.0000001, field)
	assert_true(knobs._sealed)


func test_each_knob_out_of_range_is_held_to_its_limit() -> void:
	# field, bad value, held value (ADR-0020 Decision 11; the GDD's floor_gap 1.7 to 3.0)
	var cases: Array = [
		["activity_interval", 0.05, 0.1],
		["activity_interval", 2.0, 1.0],
		["route_reach_max", 20.0, 50.0],
		["route_reach_max", 500.0, 400.0],
		["floor_gap", 1.0, 1.7],
		["floor_gap", 4.0, 3.0],
		["activity_margin", -1.0, 0.0],
		["demote_delay", 0.0, 0.5],
	]
	for case: Array in cases:
		# Act
		var harness: DataHarness = _run({case[0]: case[1]})
		var knobs: ActivityKnobs = _record(harness)
		# Assert
		assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))
		assert_eq(_clamped(harness, case[0]), 1, "%s %s reported: %s" % [case[0], case[1], str(harness.report.as_lines())])
		if knobs != null:
			assert_almost_eq(float(knobs.get(case[0])), float(case[2]), 0.0000001, "%s %s held" % [case[0], case[1]])


func test_activity_interval_is_held_at_or_above_max_world_step() -> void:
	# Arrange: Game flow's knobs beside ours, max_world_step 0.15 above the interval's 0.1.
	var flow_knobs: Dictionary = {"max_world_step": WORLD_STEP, "slow_max_duration": 1.0,
			"resume_delay": 0.0, "max_stack_depth": 6, "loading_stall_time": 30.0, "party_down_hold": 1.5}
	var files: Dictionary = {
		PATH: DataHarness.knobs_text(_values({"activity_interval": 0.1})),
		FLOW_PATH: DataHarness.knobs_text(flow_knobs),
	}
	var schemas: Array[Schema] = [CreaturesSchema.new(), FlowSchema.new()]
	# Act
	var harness: DataHarness = DataHarness.run(files, schemas)
	var knobs: ActivityKnobs = _record(harness)
	# Assert
	assert_eq(_clamped(harness, "activity_interval"), 1, str(harness.report.as_lines()))
	assert_not_null(knobs)
	if knobs != null:
		assert_almost_eq(knobs.activity_interval, WORLD_STEP, 0.0000001)


func test_a_word_in_a_number_knob_refuses_the_file() -> void:
	# Act
	var harness: DataHarness = _run({"route_reach_max": "far"})
	# Assert
	assert_true(harness.report.stops_boot(), "a required knobs file refused stops Boot")
	assert_null(_record(harness), "no record from a refused file")


# --- activity_settle_max (story 107) ------------------------------------------------------------

func test_the_shipped_file_holds_the_measured_settle_max() -> void:
	# Arrange
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	# Act
	var report: ValidationReport = catalog.load_all(DataFixtures.ROOT,
			[CreaturesSchema.new()] as Array[Schema])
	var knobs: ActivityKnobs = catalog.knobs(StringName(FILE_ID)) as ActivityKnobs
	# Assert: other modules' files are unclaimed here and only warned about
	for outcome: ValidationReport.Outcome in [ValidationReport.Outcome.STOP,
			ValidationReport.Outcome.REFUSED, ValidationReport.Outcome.CLAMPED]:
		assert_eq(report.count_of(outcome), 0, str(report.as_lines()))
	if assert_not_null(knobs, "the shipped activity knobs load"):
		assert_eq(knobs.activity_settle_max, SHIPPED_SETTLE,
				"the value story 107's measurement set")


func test_a_settle_max_of_0_a_fraction_or_missing_stops_boot_naming_the_field() -> void:
	var field: String = "activity_settle_max"
	for value: Variant in [0, 1.5, null]:
		# Act
		var harness: DataHarness = _run_without(field) if value == null else _run({field: value})
		# Assert
		var what: String = "missing" if value == null else str(value)
		assert_true(harness.report.stops_boot(), "%s stops Boot: %s" % [what, harness.report.as_lines()])
		assert_true(_stops_naming(harness, field) > 0,
				"%s named in the report: %s" % [what, harness.report.as_lines()])
		assert_null(_record(harness), "%s: no record" % what)


func test_a_settle_max_of_1_and_of_place_pieces_max_load_clean() -> void:
	for value: int in [1, CreaturesSchema.PLACE_PIECES_MAX]:
		# Act
		var harness: DataHarness = _run({"activity_settle_max": value})
		var knobs: ActivityKnobs = _record(harness)
		# Assert
		assert_eq(harness.report.entries().size(), 0, "%d: %s" % [value, harness.report.as_lines()])
		if assert_not_null(knobs, "%d gives a record" % value):
			assert_eq(knobs.activity_settle_max, value)
