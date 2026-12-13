## Story 009: a limit read from another knob is applied after that knob is held, across files.
## TR-flow-017 (`think_interval >= max_world_step`) is proved here with test schemas.
extends "res://tests/support/test_case.gd"

const FLOW: String = "res://assets/data/flow/flow_knobs.json"
const BEHAVIOUR: String = "res://assets/data/behaviour/behaviour_knobs.json"
const RENDER: String = "res://assets/data/render/render_knobs.json"


class FlowTestSchema:
	extends Schema

	func _init() -> void:
		super(&"flow")
		var knobs: RowSpec = RowSpec.new()
		knobs.number(&"max_world_step", 0.0, 0.25, &"s").on_bad(Bad.CLAMP)
		knobs_file(&"flow_knobs", 1, true, knobs, Callable())


class BehaviourSchema:
	extends Schema

	func _init() -> void:
		super(&"behaviour")
		var knobs: RowSpec = RowSpec.new()
		knobs.number(&"think_interval", 0.1, 0.5, &"s").lo_from_knob(&"flow_knobs", &"max_world_step").on_bad(Bad.CLAMP)
		knobs_file(&"behaviour_knobs", 1, true, knobs, Callable())


class HazeLikeSchema:
	extends Schema

	func _init() -> void:
		super(&"render")
		var knobs: RowSpec = RowSpec.new()
		# Declared side first: it reads haze_blend, which is held first.
		knobs.number(&"haze_blend_side", 0.5, 8.0, &"m").hi_from_knob(&"render_knobs", &"haze_blend").on_bad(Bad.CLAMP)
		knobs.number(&"haze_blend", 1.0, 8.0, &"m").on_bad(Bad.CLAMP)
		knobs_file(&"render_knobs", 1, true, knobs, Callable())


func _flow_and_behaviour(step: float, interval: float) -> DataHarness:
	# The behaviour schema is listed first.
	var schemas: Array[Schema] = [BehaviourSchema.new(), FlowTestSchema.new()]
	return DataHarness.run({
		FLOW: DataHarness.knobs_text({"max_world_step": step}),
		BEHAVIOUR: DataHarness.knobs_text({"think_interval": interval}),
	}, schemas)


func _only_clamped(harness: DataHarness) -> Array[ReportEntry]:
	return harness.entries_of(ValidationReport.Outcome.CLAMPED)


func test_think_interval_below_max_world_step_is_held_to_it() -> void:
	var harness: DataHarness = _flow_and_behaviour(0.2, 0.15)

	assert_eq(harness.report.entries().size(), 1)
	assert_eq(_only_clamped(harness).size(), 1)
	assert_true(_only_clamped(harness)[0].consequence.contains("0.2"), _only_clamped(harness)[0].consequence)


func test_the_knob_is_held_before_it_is_read() -> void:
	var harness: DataHarness = _flow_and_behaviour(0.9, 0.2)

	var clamped: Array[ReportEntry] = _only_clamped(harness)
	assert_eq(clamped.size(), 2)
	assert_true(clamped[0].key_path.contains("max_world_step"), clamped[0].key_path)
	assert_true(clamped[1].consequence.contains("0.25"), clamped[1].consequence)


func test_a_think_interval_at_or_above_the_knob_is_kept() -> void:
	assert_eq(_flow_and_behaviour(0.2, 0.3).report.entries().size(), 0)


func test_same_file_side_knob_is_held_to_the_blend_knob() -> void:
	var schemas: Array[Schema] = [HazeLikeSchema.new()]
	var harness: DataHarness = DataHarness.run({RENDER: DataHarness.knobs_text({"haze_blend_side": 6.0, "haze_blend": 4.0})}, schemas)

	assert_eq(_only_clamped(harness).size(), 1)
	assert_true(_only_clamped(harness)[0].key_path.contains("haze_blend_side"))
	assert_true(_only_clamped(harness)[0].consequence.contains("4"))


func test_same_file_blend_is_held_to_8_before_the_side_reads_it() -> void:
	var schemas: Array[Schema] = [HazeLikeSchema.new()]
	var harness: DataHarness = DataHarness.run({RENDER: DataHarness.knobs_text({"haze_blend_side": 8.0, "haze_blend": 9.0})}, schemas)

	var clamped: Array[ReportEntry] = _only_clamped(harness)
	assert_eq(clamped.size(), 1)
	assert_true(clamped[0].key_path.contains("haze_blend"), clamped[0].key_path)
	assert_false(clamped[0].key_path.contains("side"), clamped[0].key_path)
