## Frame-loop story 025: a mode's next phase changes its context in one announcement, and
## `plates_wanted` follows the phase (GDD rules 2a, 20, AC-35; ADR-0004 Decisions 3 and 9).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Records what the three announcements say.
class Listener extends RefCounted:
	var changes: Array[ModeChange] = []
	var levels: int = 0
	var tops: Array[TopState] = []

	func _init(watched: GameFlow) -> void:
		watched.mode_changed.connect(_on_mode_changed)
		watched.level_changed.connect(_on_level_changed)
		watched.top_changed.connect(_on_top_changed)

	func _on_mode_changed(change: ModeChange) -> void:
		changes.append(change)

	func _on_level_changed(_level: ClockView.Level) -> void:
		levels += 1

	func _on_top_changed(top: TopState) -> void:
		tops.append(top)


var _flow: GameFlow
var _loop: FrameLoop
var _listener: Listener
var _owner: ModeAsker = ModeAsker.new(&"defeat_owner")
var _other: ModeAsker = ModeAsker.new(&"other")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows([&"defeat", &"pause", &"conversation"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_listener = Listener.new(_flow)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)


func _enter_defeat() -> void:
	_listener.changes.clear()
	_listener.tops.clear()
	assert_eq(_flow.request(&"defeat", _owner).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)


func test_entering_defeat_announces_watching_with_the_plates_wanted() -> void:
	_build()

	_enter_defeat()

	if assert_eq(_listener.tops.size(), 1):
		assert_eq(_listener.tops[0].phase, &"watching")
		assert_eq(_listener.tops[0].context, &"watching")
		assert_true(_listener.tops[0].plates_wanted)
	assert_true(_flow.top().plates_wanted)


func test_pause_over_defeat_is_refused_not_from_this_mode() -> void:
	_build()
	_enter_defeat()

	var answer: RequestAnswer = _flow.request(&"pause", _other)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not from this mode")


func test_the_next_phase_applies_next_frame_with_one_announcement_and_no_level_change() -> void:
	_build()
	_enter_defeat()
	_listener.changes.clear()
	var levels_before: int = _listener.levels

	var answer: RequestAnswer = _flow.next_phase(&"defeat", _owner)
	assert_eq(_flow.top().phase, &"watching", "not yet, this frame")
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	if assert_eq(_listener.changes.size(), 1):
		assert_eq(_listener.changes[0].kind, ModeChange.Kind.PHASE_CHANGED)
	if assert_eq(_listener.tops.size(), 2):
		assert_eq(_listener.tops[1].phase, &"menu")
		assert_eq(_listener.tops[1].context, &"menu")
		assert_false(_listener.tops[1].plates_wanted)
	assert_eq(_flow.top().mode_id, &"defeat")
	assert_eq(_flow.top().base_mode_id, &"exploring")
	assert_eq(_listener.levels, levels_before, "no level_changed")
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_listener.changes.size(), 1, "announced once")


func test_next_phase_is_refused_for_a_stranger_a_mode_not_on_top_and_the_last_phase() -> void:
	_build()
	_enter_defeat()

	var stranger: RequestAnswer = _flow.next_phase(&"defeat", _other)
	var not_top: RequestAnswer = _flow.next_phase(&"exploring", _owner)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(stranger.why, &"not its owner")
	assert_eq(not_top.why, &"not on top")
	assert_eq(_flow.top().phase, &"watching")
	_flow.next_phase(&"defeat", _owner)
	_loop.run_frames(1, FRAME_TIME)
	var last: RequestAnswer = _flow.next_phase(&"defeat", _owner)
	assert_eq(last.answer, RequestAnswer.Answer.NO)
	assert_eq(last.why, &"no next phase")


func test_a_mode_without_phases_has_no_next_phase() -> void:
	_build()
	assert_eq(_flow.request(&"conversation", _owner).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)

	var answer: RequestAnswer = _flow.next_phase(&"conversation", _owner)

	assert_eq(answer.why, &"no next phase")


func test_a_stack_change_in_the_same_frame_keeps_the_phase_change_from_applying() -> void:
	_build()
	_enter_defeat()
	var leave_owner: ModeAsker = _owner

	_flow.next_phase(&"defeat", _owner)
	var leave: RequestAnswer = _flow.leave(&"defeat", leave_owner)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(leave.answer, RequestAnswer.Answer.YES)
	assert_eq(_flow.top().mode_id, &"exploring")
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"exploring")
