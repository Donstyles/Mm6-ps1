## Frame-loop story 038: party down puts the stand-in Defeat on top next frame, in Watching; after
## `party_down_hold` of stage clock it moves to Menu, and a Stopped overlay holds the count (GDD
## rules 11b, 2a, AC-40 Game flow's part; ADR-0004 Decision 9). Frames are 0.1 s, the hold 1.5 s.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 0.1


## Records the announcements.
class Listener extends RefCounted:
	var kinds: Array[ModeChange.Kind] = []
	var tops: Array[TopState] = []

	func _init(watched: GameFlow) -> void:
		watched.mode_changed.connect(_on_mode_changed)
		watched.top_changed.connect(_on_top_changed)

	func _on_mode_changed(change: ModeChange) -> void:
		kinds.append(change.kind)

	func _on_top_changed(top: TopState) -> void:
		tops.append(top)

	func phase_changes() -> int:
		return kinds.count(ModeChange.Kind.PHASE_CHANGED)


var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _party: FakePartyStats
var _listener: Listener
var _armed: bool = false
var _entry_stage: float = 0.0
var _asker: ModeAsker = ModeAsker.new(&"overlay")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]}), FlowFactory.row(&"defeat"),
			FlowFactory.row(&"service", {"entered_from": [&"defeat"] as Array[StringName]})]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_listener = Listener.new(_flow)
	_party = FakePartyStats.new()
	_party.party_down.connect(_flow._on_party_down)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f4_stage", _flow.count_stage)
	_loop.add_step(&"f5_end_frame", _down_when_armed)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)


func _down_when_armed(_clocks: ClockView) -> void:
	if _armed:
		_armed = false
		_party.go_down()


# Frame N: party_down at its end. Returns after frame N + 1, Defeat's first.
func _go_down_and_enter() -> void:
	_armed = true
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"exploring", "frame N: Defeat is not on top yet")
	_loop.run_frames(1, FRAME_TIME)
	_entry_stage = _view.stage_time()


func test_party_down_puts_defeat_on_top_next_frame_in_watching_staged_and_asked_by_its_owner() -> void:
	_build()

	_go_down_and_enter()

	assert_eq(_flow.top().mode_id, &"defeat")
	assert_eq(_flow.top().phase, &"watching")
	assert_eq(_flow.level_in_force(), ClockView.Level.STAGED)
	assert_eq(_flow.top().reasons, [&"asked by its owner"] as Array[StringName])
	assert_eq(_view.world_step(), 0.0)
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_view.world_step(), 0.0, "0 from N + 1 on")


func test_watching_lasts_the_hold_of_stage_clock_then_menu_is_announced_once() -> void:
	_build()
	_go_down_and_enter()

	_loop.run_frames(13, FRAME_TIME)
	assert_almost_eq(_view.stage_time() - _entry_stage, 1.3, 0.0001, "1.4 s in with N + 1's 0.1")
	assert_eq(_flow.top().phase, &"watching", "at 1.4 s")
	assert_eq(_listener.phase_changes(), 0)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_listener.phase_changes(), 0, "the count reaches 1.5 s; the change applies next F0")
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_flow.top().phase, &"menu")
	assert_eq(_flow.top().mode_id, &"defeat")
	_loop.run_frames(10, FRAME_TIME)
	assert_eq(_listener.phase_changes(), 1, "announced once")


func test_a_stopped_overlay_holds_the_count() -> void:
	_build()
	_go_down_and_enter()
	_loop.run_frames(4, FRAME_TIME)
	assert_eq(_flow.top().phase, &"watching")
	assert_eq(_flow.request(&"service", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.level_in_force(), ClockView.Level.STOPPED)

	_loop.run_frames(20, FRAME_TIME)
	assert_eq(_listener.phase_changes(), 0, "2 s under the overlay count nothing")
	assert_eq(_flow.leave(&"service", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(9, FRAME_TIME)
	assert_eq(_listener.phase_changes(), 0, "0.9 s after leaving: still Watching")
	assert_eq(_flow.top().phase, &"watching")
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_flow.top().phase, &"menu", "1.0 s of stage clock after the overlay was left")
	assert_eq(_listener.phase_changes(), 1)


func test_a_second_party_down_while_defeat_is_on_the_stack_changes_nothing() -> void:
	_build()
	_go_down_and_enter()

	_armed = true
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"defeat")
	assert_eq(_flow.top().phase, &"watching")

