## Frame-loop story 007: Game flow answers a request in its frame and applies it at the start of
## the next (rule 8; GDD AC-09; ADR-0004 Decisions 3, 4, 5 and 9). Driven through a `FrameLoop`.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _sink: RecordingLogSink
var _asker: ModeAsker = ModeAsker.new(&"test")
## What each frame looked like at F7: top mode ids, world steps, levels.
var _tops: Array[StringName] = []
var _world_steps: Array[float] = []
## The answers a test's scheduled asks got, by frame.
var _answers: Dictionary = {}
## Frame number -> Array of [mode_id] to ask for at that frame's F2.
var _asks: Dictionary = {}


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build(modes: Array[ModeRow], tuning: FlowTuning = null, start_mode: StringName = &"exploring") -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	if tuning == null:
		tuning = FlowFactory.tuning()
	_flow = GameFlow.new(modes, tuning, ClockWriter.new(_view), _view, RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _ask)
	_loop.add_step(&"f7_between", _record)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(start_mode, no_tasks, &"")


func _ask(clocks: ClockView) -> void:
	for mode_id: StringName in _asks.get(clocks.frame_index(), []):
		_answers[clocks.frame_index()] = _flow.request(mode_id, _asker)


func _record(clocks: ClockView) -> void:
	_tops.append(_flow.top().mode_id)
	_world_steps.append(clocks.world_step())


# Rows whose start row is enterable from launch.
func _rows(ids: Array[StringName]) -> Array[ModeRow]:
	var made: Array[ModeRow] = []
	for id: StringName in ids:
		if id == &"exploring":
			made.append(FlowFactory.row(id, {"entered_from": [&"launch"] as Array[StringName]}))
		else:
			made.append(FlowFactory.row(id))
	return made


func test_a_request_is_answered_yes_now_and_applied_in_the_next_frame() -> void:
	_build(_rows([&"exploring", &"crossing", &"conversation"]))
	_asks = {2: [&"crossing"]}

	_loop.run_frames(3, FRAME_TIME)

	var answer: RequestAnswer = _answers[2]
	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(_tops, [&"exploring", &"exploring", &"crossing"] as Array[StringName])
	assert_almost_eq(_world_steps[1], FRAME_TIME, 0.0001)
	assert_eq(_world_steps[2], 0.0)
	assert_eq(_view.level_in_force(), ClockView.Level.STOPPED)


func test_an_overlay_not_enterable_from_the_top_is_refused_and_nothing_changes() -> void:
	_build(_rows([&"exploring", &"crossing", &"conversation"]))
	_asks = {2: [&"conversation"], 4: [&"crossing"]}

	_loop.run_frames(5, FRAME_TIME)

	var refused: RequestAnswer = _answers[4]
	assert_eq(refused.answer, RequestAnswer.Answer.NO)
	assert_eq(refused.why, &"not from this mode")
	assert_eq(_tops[4], &"conversation")
	assert_eq(_tops[3], &"conversation")


func test_start_applies_the_boot_entry_in_frame_one() -> void:
	_build(_rows([&"exploring"]))

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_tops, [&"exploring"] as Array[StringName])
	assert_eq(_flow.top().base_mode_id, &"exploring")
	assert_eq(_flow.level_in_force(), ClockView.Level.RUNNING)


func test_before_frame_one_the_stack_is_empty_and_reads_stopped() -> void:
	_build(_rows([&"exploring"]))

	assert_eq(_flow.level_in_force(), ClockView.Level.STOPPED)


func test_a_mode_already_on_the_stack_is_refused() -> void:
	_build(_rows([&"exploring", &"conversation", &"service"]))
	_asks = {2: [&"conversation"], 4: [&"conversation"]}

	_loop.run_frames(5, FRAME_TIME)

	assert_eq(_answers[4].why, &"already on the stack")


func test_a_full_stack_refuses() -> void:
	_build(_rows([&"exploring", &"conversation", &"service"]), FlowFactory.tuning({"max_stack_depth": 2}))
	_asks = {2: [&"conversation"], 4: [&"service"]}

	_loop.run_frames(5, FRAME_TIME)

	assert_eq(_answers[2].answer, RequestAnswer.Answer.YES)
	assert_eq(_answers[4].why, &"stack full")


func test_an_unknown_mode_is_refused() -> void:
	_build(_rows([&"exploring"]))
	_asks = {2: [&"nonesuch"]}

	_loop.run_frames(3, FRAME_TIME)

	assert_eq(_answers[2].why, &"unknown mode")


func test_the_clock_source_is_the_one_flow_adapter() -> void:
	_build(_rows([&"exploring"]))

	assert_not_null(_flow.clock_source())
	assert_true(is_same(_flow.clock_source(), _flow.clock_source()))
