## Frame-loop story 027: in F0 the answers to a change run before Loading's slice, which sees
## Loading in force (GDD rules 8, 18; ADR-0004 Decision 3, Validation 9; ADR-0006 Validation 16).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

## A task that notes what Game flow says is on top when its slice runs.
class SeeingTask extends LoadingTask:
	var seen: Array[String]
	var flow: GameFlow

	func _init(watched: GameFlow, into: Array[String]) -> void:
		flow = watched
		seen = into

	func begin() -> void:
		seen.append("begin")

	func run_slice(_clocks: ClockView) -> LoadingTask.Status:
		seen.append("slice:%s:%d" % [flow.top().mode_id, flow.level_in_force()])
		return LoadingTask.Status.DONE

	func abandon() -> void:
		pass

	func failure_text_key() -> StringName:
		return &""

	func task_id() -> StringName:
		return &"seeing"


var _flow: GameFlow
var _loop: FrameLoop
var _deferrer: Deferrer
var _sink: RecordingLogSink
var _log: Array[String] = []
var _world_steps: Array[float] = []
var _plant_at_frame: int = -1
var _frame: int = 0
var _task: SeeingTask


func after_each() -> void:
	super()
	if _flow != null:
		_flow.teardown()
	if _task != null:
		_task.flow = null
	if _loop != null:
		_loop.free()


func _build() -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	var view: ClockView = ClockView.new()
	_deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring"),
			FlowFactory.row(&"loading", {"entered_from": [&"exploring"] as Array[StringName]})]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), _deferrer, logger)
	_flow.mode_changed.connect(_on_mode_changed)
	_loop = FrameLoop.new()
	_loop.setup(_deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _count_frame)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	# The test's step stands between Game flow's two: on the planted frame it queues a call and
	# runs Game flow's step itself, so no drain comes between the call and the step.
	_loop.add_step(&"f0_modes", _plant_then_step)
	_loop.add_step(&"f7_between", _record_world)
	var none: Array[LoadingTask] = []
	_flow.start(&"exploring", none, &"")


func _count_frame(_clocks: ClockView) -> void:
	_frame += 1


func _plant_then_step(clocks: ClockView) -> void:
	if _frame == _plant_at_frame:
		_deferrer.defer(_planted)
	_flow.step_loading(clocks)


func _planted() -> void:
	_log.append("planted")


func _on_mode_changed(_change: ModeChange) -> void:
	_deferrer.defer(_answer)


func _answer() -> void:
	_log.append("answer:%s" % _flow.top().mode_id)


func _record_world(clocks: ClockView) -> void:
	_world_steps.append(clocks.world_step())


func test_the_answer_runs_before_the_first_slice_which_sees_loading_in_force() -> void:
	_build()
	_loop.run_frames(1, FRAME_TIME)
	var none: Array[LoadingTask] = []
	_task = SeeingTask.new(_flow, _log)
	var tasks: Array[LoadingTask] = [_task]
	var answer: RequestAnswer = _flow.request_loading(none, tasks, &"exploring", ModeAsker.new(&"t"))
	assert_eq(answer.answer, RequestAnswer.Answer.YES)

	_loop.run_frames(1, FRAME_TIME)

	var stopped: int = ClockView.Level.STOPPED
	assert_eq(_log, ["answer:exploring", "answer:loading", "begin", "slice:loading:%d" % stopped])
	assert_eq(_world_steps[1], 0.0)
	assert_eq(_sink.fault_count(), 0)


func test_a_call_pending_when_the_slice_begins_is_one_fault() -> void:
	_build()
	_plant_at_frame = 3
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_sink.fault_count(), 0)

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_sink.fault_count(), 1)
	assert_true(_log.has("planted"))
