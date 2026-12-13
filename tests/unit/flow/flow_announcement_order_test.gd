## Frame-loop story 011: a mode change is announced in rule 20's order, each announcement once
## (GDD AC-22; ADR-0004 Decision 9; ADR-0006 Decisions 6 and 11).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Hears Game flow's three announcements and notes what each looked like when it came.
class Listener extends RefCounted:
	var flow: GameFlow
	var heard: Array[String] = []
	var announcing_inside: Array[bool] = []
	var changes: Array[ModeChange] = []
	var tops: Array[TopState] = []
	var levels: Array[ClockView.Level] = []
	var refused: RequestAnswer = null

	func _init(watched: GameFlow) -> void:
		flow = watched
		flow.mode_changed.connect(_on_mode_changed)
		flow.level_changed.connect(_on_level_changed)
		flow.top_changed.connect(_on_top_changed)

	func _on_mode_changed(change: ModeChange) -> void:
		heard.append("mode_changed")
		announcing_inside.append(flow.is_announcing())
		changes.append(change)
		# A request from inside a handler is refused with one fault (ADR-0006 Decision 6).
		refused = flow.request(&"notice", ModeAsker.new(&"handler"))

	func _on_level_changed(level: ClockView.Level) -> void:
		heard.append("level_changed")
		announcing_inside.append(flow.is_announcing())
		levels.append(level)

	func _on_top_changed(top: TopState) -> void:
		heard.append("top_changed")
		announcing_inside.append(flow.is_announcing())
		tops.append(top)


var _flow: GameFlow
var _loop: FrameLoop
var _deferrer: Deferrer
var _logger: Log


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	_logger = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	_deferrer = Deferrer.new(1000, _logger)
	var modes: Array[ModeRow] = [
		FlowFactory.row(&"exploring", {"entered_from": [&"launch"] as Array[StringName]}),
		FlowFactory.row(&"pause"),
		FlowFactory.row(&"notice"),
	]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), _deferrer, _logger)
	_loop = FrameLoop.new()
	_loop.setup(_deferrer, _flow.clock_source(), view, _logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")


func test_entering_pause_announces_mode_level_top_once_each_in_order() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	var listener: Listener = Listener.new(_flow)

	_deferrer.enter_phase(&"f2_input")  # a press is heard in F2; F7 refuses deferring
	_flow._on_system_menu_pressed()
	_deferrer.drain()
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(listener.heard, ["mode_changed", "level_changed", "top_changed"] as Array[String])
	assert_eq(listener.changes[0].kind, ModeChange.Kind.ENTERED)
	assert_eq(listener.changes[0].mode_entered, &"pause")
	assert_eq(listener.levels[0], ClockView.Level.STOPPED)
	var top: TopState = listener.tops[0]
	assert_eq(top.mode_id, &"pause")
	assert_eq(top.context, &"menu")
	assert_eq(top.reasons, [&"asked by the player"] as Array[StringName])
	assert_eq(top.base_mode_id, &"exploring")


func test_is_announcing_is_true_in_each_handler_and_false_around_the_burst() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	var listener: Listener = Listener.new(_flow)
	assert_false(_flow.is_announcing())

	_deferrer.enter_phase(&"f2_input")  # a press is heard in F2; F7 refuses deferring
	_flow._on_system_menu_pressed()
	_deferrer.drain()
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(listener.announcing_inside, [true, true, true] as Array[bool])
	assert_false(_flow.is_announcing())


func test_a_request_from_inside_a_handler_is_refused_with_one_fault_and_changes_nothing() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	var listener: Listener = Listener.new(_flow)
	var faults_before: int = _logger.fault_count()

	_deferrer.enter_phase(&"f2_input")  # a press is heard in F2; F7 refuses deferring
	_flow._on_system_menu_pressed()
	_deferrer.drain()
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(listener.refused.answer, RequestAnswer.Answer.NO)
	assert_eq(_logger.fault_count() - faults_before, 1)
	assert_eq(_flow.top().mode_id, &"pause")
	assert_eq(listener.heard.size(), 3)


func test_launch_announces_the_base_entry_by_itself() -> void:
	_build()
	var listener: Listener = Listener.new(_flow)

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(listener.heard, ["mode_changed", "level_changed", "top_changed"] as Array[String])
	assert_eq(listener.tops[0].reasons, [&"by itself"] as Array[StringName])
	assert_eq(listener.tops[0].base_mode_id, &"exploring")
