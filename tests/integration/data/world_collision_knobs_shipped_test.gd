## World queries story 001, AC 1: the shipped `world_collision_knobs.json` loads at stage 2 with the
## collision schema and no report entry for it, and the record reads Key Interfaces' eleven values
## and ADR-0020 Decision 5's two caps (ADR-0010 Decision 14; ADR-0013 Decision 8: `paths_per_frame_max`
## 1; `creatures_still_max` 24 and `creatures_active_ceiling` 32, creature behaviour story 104). Here because this folder
## is the one allowed to read `res://assets/`.
extends "res://tests/support/test_case.gd"


func test_the_shipped_file_loads_clean_with_the_records_values() -> void:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var report: ValidationReport = catalog.load_all("res://assets/data", RealSchemas.all())

	for entry: ReportEntry in report.entries():
		assert_false(entry.file.contains("world_collision_knobs"), entry.as_line())
	var knobs: CollisionKnobs = catalog.knobs(&"world_collision_knobs") as CollisionKnobs
	assert_not_null(knobs)
	if knobs == null:
		return
	var expected: Dictionary = CollisionData.knobs()
	for field: String in expected:
		assert_almost_eq(float(knobs.get(field)), float(expected[field]), 0.0000001, field)
	assert_eq(knobs.paths_per_frame_max, 1)
