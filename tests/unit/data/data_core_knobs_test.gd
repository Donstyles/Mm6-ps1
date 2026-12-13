## Story 012: the core knobs file loads and gives the Deferrer its cap.
extends "res://tests/support/test_case.gd"

const PATH: String = "res://assets/data/core/core_knobs.json"


func _load(files: Dictionary) -> DataHarness:
	var schemas: Array[Schema] = [CoreSchema.new()]
	return DataHarness.run(files, schemas)


func test_the_minimal_file_loads_clean_into_a_sealed_record() -> void:
	var harness: DataHarness = _load(DataFixtures.minimal_files(&"core"))
	var knobs: CoreKnobs = harness.catalog.knobs(&"core_knobs") as CoreKnobs

	assert_eq(harness.report.entries().size(), 0)
	assert_not_null(knobs)
	assert_eq(knobs.deferred_calls_max, 1000)
	assert_true(knobs._sealed)


func test_a_missing_file_stops_boot() -> void:
	assert_true(_load({}).report.stops_boot())


func test_zero_refuses_the_file() -> void:
	var harness: DataHarness = _load({PATH: DataHarness.knobs_text({"deferred_calls_max": 0})})

	assert_true(harness.report.stops_boot())
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 0)


func test_over_the_range_refuses_the_file() -> void:
	assert_true(_load({PATH: DataHarness.knobs_text({"deferred_calls_max": 100001})}).report.stops_boot())
	assert_false(_load({PATH: DataHarness.knobs_text({"deferred_calls_max": 100000})}).report.stops_boot())


func test_the_factory_gives_the_same_values() -> void:
	var from_file: CoreKnobs = _load(DataFixtures.minimal_files(&"core")).catalog.knobs(&"core_knobs") as CoreKnobs

	assert_eq(CoreKnobsFactory.defaults().deferred_calls_max, from_file.deferred_calls_max)


func test_the_record_shape_matches_the_schema() -> void:
	var schema: CoreSchema = CoreSchema.new()

	assert_eq(DataAsserts.record_shape_problems(CoreKnobsFactory.defaults(), schema.files[0].rows), PackedStringArray())
