## Frame-loop story 024: a swap replaces the top in one change, and only one change is applied a
## frame (GDD rule 8, AC-32, AC-38; ADR-0004 Decision 9).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Records what `mode_changed` and `level_changed` say.
class Listener extends RefCounted:
	var changes: Array[ModeChange] = []
	var levels: int = 0
	var tops: int = 0
	var told: Array[String] = []

	func _init(watched: GameFlow) -> void:
		watched.mode_changed.connect(_on_mode_changed)
		watched.level_changed.connect(_on_level_changed)
		watched.top_changed.connect(_on_top_changed)
		watched.asker_told.connect(_on_asker_told)

	func _on_mode_changed(change: ModeChange) -> void:
		changes.append(change)

	func _on_level_changed(_level: ClockView.Level) -> void:
		levels += 1

	func _on_top_changed(_top: TopState) -> void:
		tops += 1

	func _on_asker_told(_asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
		told.append("%s:%s" % [mode_id, event])


var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _listener: Listener
var _a_owner: ModeAsker = ModeAsker.new(&"a_owner")
var _other: ModeAsker = ModeAsker.new(&"other")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _overlay(mode_id: StringName, priority: int, from: Array[StringName]) -> ModeRow:
	return FlowFactory.row(&"conversation", {"mode_id": mode_id, "priority": priority,
			"entered_from": from})


# Exploring with Stopped overlay A on top (priority 50); B (40) enterable from Exploring, C (30) from Exploring or A; D enterable only from Title; E (60) enterable from A.
func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var from_exploring: Array[StringName] = [&"exploring"]
	var from_title: Array[StringName] = [&"title"]
	var from_either: Array[StringName] = [&"exploring", &"a"]
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]}),
			_overlay(&"a", 50, from_exploring), _overlay(&"b", 40, from_exploring),
			_overlay(&"c", 30, from_either), _overlay(&"d", 40, from_title),
			_overlay(&"e", 60, [&"a"] as Array[StringName])]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_listener = Listener.new(_flow)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_flow.request(&"a", _a_owner).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"a")


func test_a_swap_replaces_the_top_in_one_change_with_the_level_stopped_throughout() -> void:
	_build()
	var world_before: float = _view.world_time()
	_listener.changes.clear()
	var levels_before: int = _listener.levels
	var tops_before: int = _listener.tops

	var answer: RequestAnswer = _flow.swap(&"a", &"b", _a_owner)
	var stopped_frames: int = 0
	for i: int in 3:
		_loop.run_frames(1, FRAME_TIME)
		if _flow.level_in_force() == ClockView.Level.STOPPED:
			stopped_frames += 1

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(stopped_frames, 3, "the level was Stopped every frame")
	assert_eq(_view.world_time(), world_before, "the world clock moved 0")
	assert_eq(_flow.top().mode_id, &"b")
	assert_eq(_flow.top().base_mode_id, &"exploring")
	assert_eq(_listener.levels, levels_before, "no level_changed")
	assert_eq(_listener.tops, tops_before + 1)
	if assert_eq(_listener.changes.size(), 1, "one REPLACED"):
		assert_eq(_listener.changes[0].kind, ModeChange.Kind.REPLACED)
		assert_eq(_listener.changes[0].mode_left, &"a")
		assert_eq(_listener.changes[0].mode_entered, &"b")


func test_the_swapped_in_mode_is_owned_by_the_swapper_and_a_is_gone() -> void:
	_build()
	_flow.swap(&"a", &"b", _a_owner)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_flow.leave(&"b", _other).why, &"not its owner")
	assert_eq(_flow.leave(&"a", _a_owner).why, &"not on top")
	assert_eq(_flow.leave(&"b", _a_owner).answer, RequestAnswer.Answer.YES)


func test_a_swap_to_a_mode_enterable_only_from_another_is_refused() -> void:
	_build()

	var answer: RequestAnswer = _flow.swap(&"a", &"d", _a_owner)
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not from this mode")
	assert_eq(_flow.top().mode_id, &"a")


func test_a_swap_by_another_asker_or_of_a_mode_not_on_top_is_refused() -> void:
	_build()

	var stranger: RequestAnswer = _flow.swap(&"a", &"b", _other)
	var not_top: RequestAnswer = _flow.swap(&"c", &"b", _a_owner)
	var unknown: RequestAnswer = _flow.swap(&"a", &"nowhere", _a_owner)
	var onto_itself: RequestAnswer = _flow.swap(&"a", &"a", _a_owner)
	var base: RequestAnswer = _flow.swap(&"exploring", &"b", _a_owner)
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(stranger.why, &"not its owner")
	assert_eq(not_top.why, &"not on top")
	assert_eq(unknown.why, &"unknown mode")
	assert_eq(onto_itself.why, &"already on the stack")
	assert_eq(base.why, &"not on top")
	assert_eq(_flow.top().mode_id, &"a")


func test_a_swap_and_a_lower_request_in_one_frame_apply_one_change() -> void:
	_build()
	_listener.changes.clear()

	var swap: RequestAnswer = _flow.swap(&"a", &"b", _a_owner)
	var lower: RequestAnswer = _flow.request(&"c", _other)
	_loop.run_frames(3, FRAME_TIME)

	assert_eq(swap.answer, RequestAnswer.Answer.YES)
	assert_eq(lower.answer, RequestAnswer.Answer.NO)
	assert_eq(lower.why, &"lower priority")
	assert_eq(_flow.top().mode_id, &"b")
	assert_eq(_listener.changes.size(), 1)
	assert_eq(_listener.told.size(), 0)


func test_a_swap_is_displaced_by_a_higher_request_asked_later_in_the_frame() -> void:
	_build()
	_listener.changes.clear()

	var swap: RequestAnswer = _flow.swap(&"a", &"c", _a_owner)
	var higher: RequestAnswer = _flow.request(&"e", _other)
	_loop.run_frames(3, FRAME_TIME)

	assert_eq(swap.answer, RequestAnswer.Answer.YES)
	assert_eq(higher.answer, RequestAnswer.Answer.YES)
	assert_eq(_listener.told, ["c:displaced"] as Array[String])
	assert_eq(_flow.top().mode_id, &"e", "E is entered over A, as A was never left")
	assert_eq(_listener.changes.size(), 1)


func test_a_swap_asked_after_a_pending_request_is_settled_by_priority() -> void:
	_build()
	_flow.request(&"c", _other)

	var higher: RequestAnswer = _flow.swap(&"a", &"b", _a_owner)
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(higher.answer, RequestAnswer.Answer.YES, "40 displaces the 30")
	assert_eq(_listener.told, ["c:displaced"] as Array[String])
	assert_eq(_flow.top().mode_id, &"b")


func test_a_swap_asked_after_a_higher_pending_request_is_refused() -> void:
	_build()
	_flow.request(&"e", _other)

	var lower: RequestAnswer = _flow.swap(&"a", &"b", _a_owner)

	assert_eq(lower.answer, RequestAnswer.Answer.NO)
	assert_eq(lower.why, &"lower priority")
