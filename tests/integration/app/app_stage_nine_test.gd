## World queries story 007: Boot stage 9 builds the `MoverRegistry` on the collision knobs, and App
## alone holds its `PartMover` (ADR-0010 Decision 8, amendment 2026-12-13 second; ADR-0005).
extends "res://tests/support/test_case.gd"


# True when a fault entry's text contains `words`.
func _has_fault(sink: RecordingLogSink, words: String) -> bool:
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT and (entry[2] as String).contains(words):
			return true
	return false


# Services through stage 2 on the shipped data, with `schemas` as the schema list.
func _services_through_stage_2(sink: RecordingLogSink, schemas: Array[Schema] = []) -> Services:
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	services.clock_view = ClockView.new()
	services.data = DataCatalog.new(ResDataSource.new(), services.logger, false)
	var list: Array[Schema] = schemas if not schemas.is_empty() else BootStages.shipped_schemas()
	services.data.load_all(BootStages.DATA_ROOT, list)
	return services


func test_stage_9_builds_the_registry_on_the_knobs_grid_and_hands_back_the_one_part_mover() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink)
	var knobs: CollisionKnobs = services.data.knobs(&"world_collision_knobs") as CollisionKnobs
	var stages: BootStages = BootStages.new()

	var mover: PartMover = stages.stage_9(services)

	assert_not_null(services.mover_registry)
	assert_not_null(mover)
	assert_eq(services.mover_registry.grid_size(), knobs.registry_grid)
	assert_eq(sink.fault_count(), 0)
	assert_null(services.mover_registry.take_part_mover())
	assert_eq(sink.fault_count(), 1, "a second take_part_mover logs exactly one fault through App's logger")


func test_stage_9_keeps_a_prefilled_registry() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink)
	var kept: MoverRegistry = MoverRegistry.new(services.clock_view, 4.0)
	services.mover_registry = kept

	var mover: PartMover = BootStages.new().stage_9(services)

	assert_true(services.mover_registry == kept)
	assert_null(mover, "a prefilled registry's mover is the test's to take")


func test_stage_9_with_no_collision_knobs_logs_its_fault_and_builds_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var without: Array[Schema] = []
	for schema: Schema in BootStages.shipped_schemas():
		if not schema is CollisionSchema:
			without.append(schema)
	var services: Services = _services_through_stage_2(sink, without)
	var before: int = sink.fault_count()

	var mover: PartMover = BootStages.new().stage_9(services)

	assert_null(services.mover_registry)
	assert_null(mover)
	assert_true(_has_fault(sink, "stage 9: the collision knobs record is missing"),
			"stage 9 names its own refusal")
	assert_eq(sink.fault_count() - before, 2,
			"the catalog's own 'no such knobs file' and stage 9's one fault, nothing more")
