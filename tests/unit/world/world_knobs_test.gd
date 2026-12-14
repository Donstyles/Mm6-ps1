## World structure story 007: `assets/data/world/world_knobs.json` read through `WorldSchema` into
## a sealed `WorldTuning` (ADR-0008 Key Interfaces `WorldTuning`; ADR-0007's form):
## `load_steps_per_slice` whole, 1 to 64, 1 as shipped (ADR-0013 Decision 6).
extends "res://tests/support/test_case.gd"

const LOWEST: int = 1
const HIGHEST: int = 64


## Every knob but the one a case varies, at a value inside its range (world story 013 added the
## launch place and the bake's cell figures).
const OTHER_KNOBS: Dictionary = {"launch_place": "gate_court",
		"launch_arrival": "gate_court/arrival/road", "cell_size": 64.0,
		"nav_cell_size": 0.125, "nav_cell_height": 0.125}


func _load(knobs: Dictionary) -> DataHarness:
	var path: String = DataFixtures.path_of(&"world", WorldSchema.KNOBS_FILE_ID)
	var all: Dictionary = OTHER_KNOBS.duplicate()
	all.merge(knobs, true)
	return DataHarness.run({path: DataHarness.knobs_text(all)}, [WorldSchema.new()] as Array[Schema])


func test_the_shipped_file_loads_clean_with_one_step_a_slice() -> void:
	# Arrange
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	# Act
	var report: ValidationReport = catalog.load_all(DataFixtures.ROOT, [WorldSchema.new()] as Array[Schema])
	# Assert: other modules' files are unclaimed here and only warned about
	for outcome: ValidationReport.Outcome in [ValidationReport.Outcome.STOP,
			ValidationReport.Outcome.REFUSED, ValidationReport.Outcome.CLAMPED]:
		assert_eq(report.count_of(outcome), 0, str(report.as_lines()))
	var tuning: WorldTuning = catalog.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
	if assert_not_null(tuning):
		assert_eq(tuning.load_steps_per_slice, 1, "starts at 1")
		assert_eq(tuning.launch_place, &"gate_court", "the launch place is the gate court")
		assert_true(tuning.launch_place is StringName, "a StringName, as load_place_task takes")
		assert_eq(tuning.launch_arrival, "gate_court/arrival/road",
				"the launch arrival is the court's road arrival (world story 013c)")


func test_the_ends_of_the_range_are_held() -> void:
	for value: int in [LOWEST, HIGHEST]:
		# Act
		var harness: DataHarness = _load({"load_steps_per_slice": value})
		# Assert
		var tuning: WorldTuning = harness.catalog.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
		assert_eq(harness.report.count_of(ValidationReport.Outcome.STOP), 0, "%d held" % value)
		if assert_not_null(tuning, "%d gives a record" % value):
			assert_eq(tuning.load_steps_per_slice, value)


func test_a_value_outside_one_to_sixty_four_or_not_whole_stops_boot() -> void:
	for value: Variant in [LOWEST - 1, HIGHEST + 1, 1.5]:
		# Act
		var harness: DataHarness = _load({"load_steps_per_slice": value})
		# Assert
		var bad: int = harness.report.count_of(ValidationReport.Outcome.STOP) \
				+ harness.report.count_of(ValidationReport.Outcome.REFUSED)
		assert_true(bad > 0, "%s refused: %s" % [value, harness.report.as_lines()])


func test_the_record_is_sealed() -> void:
	# Arrange
	var tuning: WorldTuning = WorldTuning.from_row({"load_steps_per_slice": 2})
	# Assert
	assert_true(tuning.is_sealed())
	assert_eq(tuning.load_steps_per_slice, 2)


func test_a_launch_place_that_is_not_an_identifier_is_refused() -> void:
	# Act
	var harness: DataHarness = _load({"launch_place": "Gate Court"})
	# Assert
	var bad: int = harness.report.count_of(ValidationReport.Outcome.STOP) \
			+ harness.report.count_of(ValidationReport.Outcome.REFUSED)
	assert_true(bad > 0, "refused: %s" % [harness.report.as_lines()])


func test_a_row_with_only_the_slice_budget_leaves_the_other_knobs_empty() -> void:
	# Arrange: the place harness builds its record this way
	var tuning: WorldTuning = WorldTuning.from_row({"load_steps_per_slice": 1})
	# Assert
	assert_eq(tuning.launch_place, &"")
	assert_eq(tuning.cell_size, 0.0)
	assert_eq(tuning.nav_cell_size, 0.0)
