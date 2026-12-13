## Events story 013: a re-ask chain through `asker_told` ends in one frame, bounded by request
## priority (ADR-0006 Decision 8, the self-edge exemption; ADR-0004 Decision 9; Validation 17).
##
## Two test askers, low (priority 30) and high (priority 90), each hear `asker_told` and defer a
## re-ask of their own mode when told `displaced`; the real `Deferrer` drains them.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 0.5
const CAP: int = 10

var _sink: RecordingLogSink
var _deferrer: Deferrer
var _flow: GameFlow
var _loop: FrameLoop
var _low: Asker
var _high: Asker
var _told: Array[String] = []
var _overflows: int = 0


## A fixture listener: filters `asker_told` by `is_same` on its own token and, when told
## `displaced`, defers a named method that asks again (never asks inside the handler).
class Asker extends RefCounted:
	var token: ModeAsker
	var mode_id: StringName
	var flow: GameFlow
	var deferrer: Deferrer
	var first: RequestAnswer
	var again: Array[RequestAnswer] = []
	var armed: bool = false

	func _init(own_flow: GameFlow, own_deferrer: Deferrer, mode: StringName) -> void:
		flow = own_flow
		deferrer = own_deferrer
		mode_id = mode
		token = ModeAsker.new(mode)
		flow.asker_told.connect(_on_asker_told)

	func ask(_clocks: ClockView = null) -> void:
		if armed and first == null:
			first = flow.request(mode_id, token)

	func _on_asker_told(asker: ModeAsker, _mode_id: StringName, event: StringName) -> void:
		if is_same(asker, token) and event == &"displaced":
			deferrer.defer(_re_ask)

	func _re_ask() -> void:
		again.append(flow.request(mode_id, token))


func after_each() -> void:
	super()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()


func _build() -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var view: ClockView = ClockView.new()
	_deferrer = Deferrer.new(CAP, logger)
	_deferrer.overflowed.connect(_on_overflowed)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append(FlowFactory.row(&"conversation", {"mode_id": &"p90", "priority": 90}))
	modes.append(FlowFactory.row(&"conversation", {"mode_id": &"p30", "priority": 30}))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), _deferrer, logger)
	_flow.asker_told.connect(_on_asker_told)
	_low = Asker.new(_flow, _deferrer, &"p30")
	_high = Asker.new(_flow, _deferrer, &"p90")
	_loop = FrameLoop.new()
	_loop.setup(_deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"w1_heroes", _low.ask)
	_loop.add_step(&"w1_heroes", _high.ask)
	var none: Array[LoadingTask] = []
	_flow.start(&"exploring", none, &"")
	_loop.run_frames(1, FRAME_TIME)
	_low.armed = true
	_high.armed = true


func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
	_told.append("%s:%s:%s" % [asker.label(), mode_id, event])


func _on_overflowed(_last_method: StringName, _dropped: int) -> void:
	_overflows += 1


func test_the_chain_ends_under_the_cap_with_no_fault() -> void:
	_build()

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_sink.fault_count(), 0)
	assert_eq(_overflows, 0)
	assert_eq(_deferrer.pending(), 0)


func test_low_is_told_displaced_exactly_once_and_nothing_else_is_told() -> void:
	_build()

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_told, ["p30:p30:displaced"] as Array[String])


func test_lows_re_ask_is_refused_lower_priority_in_its_answer() -> void:
	_build()

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_low.first.answer, RequestAnswer.Answer.YES)
	assert_eq(_high.first.answer, RequestAnswer.Answer.YES)
	assert_eq(_low.again.size(), 1)
	assert_eq(_low.again[0].answer, RequestAnswer.Answer.NO)
	assert_eq(_low.again[0].why, &"lower priority")
	assert_eq(_high.again.size(), 0)


func test_highs_mode_is_on_top_next_frame() -> void:
	_build()

	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"p90")
