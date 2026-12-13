## Events story 012: an overflowing drain reaches Game flow through App's wire, and play ends at the
## next F0 (ADR-0006 Decisions 3 and 8 rule 5; ADR-0004 Decision 4; Validation 18).
##
## Game flow and a `FrameLoop` wired by `Wiring.wire_game_flow` with a `Deferrer` of cap 10; a
## planted pair of answers defer each other in a `w1_heroes` drain.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 0.5
const CAP: int = 10

var _sink: RecordingLogSink
var _deferrer: Deferrer
var _flow: GameFlow
var _loop: FrameLoop
var _input: ScriptedInputActions
var _wiring: Wiring
var _cycle: Cycle
var _overflows: Array[Array] = []
var _tops_at_f7: Array[TopState] = []
var _f7_runs: int = 0
var _planted: bool = false


## The planted pair: each answer defers the other.
class Cycle extends RefCounted:
	var deferrer: Deferrer
	var ran: int = 0

	func _init(into: Deferrer) -> void:
		deferrer = into

	func start(_clocks: ClockView) -> void:
		deferrer.defer(ping)

	func ping() -> void:
		ran += 1
		deferrer.defer(pong)

	func pong() -> void:
		ran += 1
		deferrer.defer(ping)


func after_each() -> void:
	super()
	if _flow != null:
		_flow.teardown()
	if _loop != null:
		_loop.free()


func _build(with_title: bool) -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var view: ClockView = ClockView.new()
	_deferrer = Deferrer.new(CAP, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice")]
	if with_title:
		modes.append(FlowFactory.row(&"title"))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), _deferrer, logger)
	_input = ScriptedInputActions.new()
	_wiring = Wiring.new()
	_wiring.wire_game_flow(_flow, _input, _deferrer)
	_deferrer.overflowed.connect(_on_overflowed)
	_cycle = Cycle.new(_deferrer)
	_loop = FrameLoop.new()
	_loop.setup(_deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f0_modes", _flow.step_loading)
	_loop.add_step(&"w1_heroes", _plant)
	_loop.add_step(&"f7_between", _at_f7)
	var none: Array[LoadingTask] = []
	_flow.start(&"exploring", none, &"")
	_loop.run_frames(2, FRAME_TIME)


func _plant(clocks: ClockView) -> void:
	if _planted:
		_cycle.start(clocks)
		_planted = false


func _at_f7(_clocks: ClockView) -> void:
	_f7_runs += 1
	_tops_at_f7.append(_flow.top())


func _on_overflowed(last_method: StringName, dropped: int) -> void:
	_overflows.append([last_method, dropped])


func _overflow_frame() -> void:
	_planted = true
	_tops_at_f7.clear()
	_f7_runs = 0
	_loop.run_frames(1, FRAME_TIME)


func test_the_wire_connects_overflowed_to_game_flow() -> void:
	_build(false)

	var found: bool = false
	for connection: Dictionary in _deferrer.overflowed.get_connections():
		var callable: Callable = connection["callable"]
		if is_same(callable.get_object(), _flow) and callable.get_method() == &"_on_overflowed":
			found = true

	assert_true(found, "Deferrer.overflowed is not wired to GameFlow._on_overflowed")
	assert_eq(WireCheck.check(_wiring, &"wire_game_flow"), [] as Array[String])


func test_a_planted_cycle_logs_one_fault_emits_once_and_changes_nothing_that_frame() -> void:
	_build(false)
	var before: TopState = _flow.top()

	_overflow_frame()

	assert_eq(_sink.fault_count(), 1)
	assert_eq(_overflows.size(), 1)
	assert_eq(_cycle.ran, CAP)
	assert_eq(_f7_runs, 1, "the frame ran through f7_between")
	assert_true(_tops_at_f7[0] == before, "_on_overflowed only records")
	assert_eq(_deferrer.pending(), 0)


func test_with_no_title_the_quit_only_notice_is_on_top_at_the_next_f0() -> void:
	_build(false)

	_overflow_frame()
	_loop.run_frames(1, FRAME_TIME)

	# Lead ruling 2026-12-13 (frame-loop story 030): accepted in F0 of the next frame, on top the
	# frame after, following ADR-0004's "next F0 treats it as a failed leave task".
	assert_ne(_flow.top().notice_kind, &"quit_only", "not yet on top in the frame after")
	_loop.run_frames(1, FRAME_TIME)
	var top: TopState = _flow.top()
	assert_eq(top.notice_kind, &"quit_only")
	assert_eq(top.choices, [&"quit"] as Array[StringName])
	assert_eq(top.message_key, &"sys.flow.play_unsound")
	assert_eq(_sink.fault_count(), 1, "no other fault")


func test_with_a_title_row_title_is_on_top_after_the_next_f0() -> void:
	_build(true)

	_overflow_frame()
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"title")
	assert_eq(_flow.top().message_key, &"sys.flow.play_unsound")
	assert_eq(_sink.fault_count(), 1, "no other fault")
