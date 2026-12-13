## Frame-loop story 013: the launch announces Boot on frame 1, then leaves it for Title, or for
## Loading with the launch tasks (GDD rules 11, 11a, 18; ADR-0004 Decisions 4 and 5, Validations
## 13 and 5e). Driven by hand through a `FrameLoop`.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Notes each `top_changed` with the frame it came in.
class Listener extends RefCounted:
	var view: ClockView
	var tops: Array[TopState] = []
	var frames: Array[int] = []

	func _init(watched: GameFlow, clocks: ClockView) -> void:
		view = clocks
		watched.top_changed.connect(_on_top_changed)

	func _on_top_changed(top: TopState) -> void:
		tops.append(top)
		frames.append(view.frame_index() + 1)  # F0 still sees the last frame's index


var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _log: Array[String] = []
var _tops: Array[StringName] = []
var _world_steps: Array[float] = []
var _stage_steps: Array[float] = []
var _interface_steps: Array[float] = []


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build(with_title: bool) -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var ids: Array[StringName] = [&"boot", &"loading", &"exploring"]
	if with_title:
		ids.append(&"title")
	_flow = GameFlow.new(FlowFactory.rows(ids), FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f0_modes", _flow.step_loading)
	_loop.add_step(&"f7_between", _record)


func _record(clocks: ClockView) -> void:
	_tops.append(_flow.top().mode_id)
	_world_steps.append(clocks.world_step())
	_stage_steps.append(clocks.stage_step())
	_interface_steps.append(clocks.interface_step())


func _tasks() -> Array[LoadingTask]:
	return [RecordingLoadingTask.new(&"a", _log), RecordingLoadingTask.new(&"b", _log)] \
			as Array[LoadingTask]


func test_without_a_title_boot_leaves_for_loading_runs_the_launch_tasks_then_the_base_mode() -> void:
	_build(false)
	var listener: Listener = Listener.new(_flow, _view)
	_flow.start(&"boot", _tasks(), &"exploring")

	_loop.run_frames(5, FRAME_TIME)

	assert_eq(listener.tops[0].mode_id, &"boot")
	assert_eq(listener.tops[0].base_mode_id, &"boot")
	assert_eq(listener.tops[0].reasons, [&"by itself"] as Array[StringName])
	assert_eq(listener.frames[0], 1)
	assert_eq(_tops, [&"boot", &"loading", &"loading", &"exploring", &"exploring"] as Array[StringName])
	assert_eq(_log, ["a:begin", "a:run_slice", "b:begin", "b:run_slice"] as Array[String])
	assert_eq(_flow.top().reasons, [&"by itself"] as Array[StringName])
	assert_eq(_flow.top().base_mode_id, &"exploring")


func test_frame_one_has_world_and_stage_steps_of_zero_and_the_interface_step_of_the_frame() -> void:
	_build(false)
	_flow.start(&"boot", _tasks(), &"exploring")

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_world_steps[0], 0.0)
	assert_eq(_stage_steps[0], 0.0)
	assert_almost_eq(_interface_steps[0], FRAME_TIME, 0.0000001)
	assert_eq(_view.frame_index(), 1)


func test_with_a_title_row_boot_leaves_for_title_and_no_task_begins() -> void:
	_build(true)
	var listener: Listener = Listener.new(_flow, _view)
	_flow.start(&"boot", _tasks(), &"exploring")

	_loop.run_frames(4, FRAME_TIME)

	assert_eq(_tops, [&"boot", &"title", &"title", &"title"] as Array[StringName])
	assert_eq(_log, [] as Array[String])
	assert_eq(listener.tops.size(), 2)
	assert_eq(listener.tops[1].mode_id, &"title")
	assert_eq(listener.tops[1].base_mode_id, &"title")


func test_start_itself_announces_nothing() -> void:
	_build(false)
	var listener: Listener = Listener.new(_flow, _view)

	_flow.start(&"boot", _tasks(), &"exploring")

	assert_eq(listener.tops.size(), 0)
	assert_eq(_flow.top().mode_id, &"")
