## Period-rendering story 011: Boot stage 9 builds `InstanceSlots` from the render knobs
## (ADR-0005 Decision 9; ADR-0002 Key Interfaces), and a missing knobs record is one fault.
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


# How many slots `taker` gets before its first refusal.
func _takes_before_refusal(slots: InstanceSlots, taker: StringName, most: int) -> int:
	var taken: int = 0
	while taken < most and slots.take(taker):
		taken += 1
	return taken


func test_stage_9_builds_instance_slots_from_the_render_knobs() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink)
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs

	BootStages.new().stage_9(services)

	assert_true(services.instance_slots is InstanceSlots)
	assert_eq(services.instance_slots.total(), knobs.instance_uniform_max)
	assert_eq(_takes_before_refusal(services.instance_slots, InstanceSlots.FIGURES, 1000),
			knobs.instance_slot_shares.figures, "figures get exactly the knobs' share")
	assert_eq(_takes_before_refusal(services.instance_slots, InstanceSlots.CARDS, 1000),
			knobs.instance_slot_shares.cards, "cards get exactly the knobs' share")
	assert_eq(sink.fault_count(), 0)


func test_stage_9_keeps_prefilled_instance_slots() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink)
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	var kept: InstanceSlots = InstanceSlots.new(3, knobs.instance_slot_shares, services.logger)
	services.instance_slots = kept

	BootStages.new().stage_9(services)

	assert_true(services.instance_slots == kept)


func test_stage_9_builds_instance_slots_even_with_a_prefilled_registry() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink)
	services.mover_registry = MoverRegistry.new(services.clock_view, 4.0)

	BootStages.new().stage_9(services)

	assert_true(services.instance_slots is InstanceSlots,
			"each stage 9 field is built only if it is null, independently of the others")


func test_stage_9_with_no_render_knobs_logs_one_fault_and_builds_no_slots() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var without: Array[Schema] = []
	for schema: Schema in BootStages.shipped_schemas():
		if not schema is RenderSchema:
			without.append(schema)
	var services: Services = _services_through_stage_2(sink, without)
	var before: int = sink.fault_count()

	BootStages.new().stage_9(services)

	assert_null(services.instance_slots)
	assert_not_null(services.mover_registry, "the registry does not wait on the render knobs")
	assert_true(_has_fault(sink, "stage 9: the render knobs record is missing"),
			"stage 9 names its own refusal")
	assert_eq(sink.fault_count() - before, 2,
			"the catalog's own 'no such knobs file' and stage 9's one fault, nothing more")
