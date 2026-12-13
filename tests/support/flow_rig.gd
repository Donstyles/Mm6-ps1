## Test rig for Game flow's Loading stories: a real `GameFlow` in a real `FrameLoop` with a
## `Deferrer`, steps `apply_pending` and `step_loading` in F0, and a record of every frame's top.
## Frames are half a second long, so a 30 s stall takes 60 frames.
class_name FlowRig
extends RefCounted

const FRAME_TIME: float = 0.5

var flow: GameFlow
var loop: FrameLoop
var view: ClockView
var sink: RecordingLogSink
var deferrer: Deferrer
## Shared log of the fake tasks.
var log: Array[String] = []
## The top and the interface time at the end of every frame (F7).
var tops: Array[TopState] = []
var times: Array[float] = []
## Every `top_changed`, and the interface time it came at.
var announced: Array[TopState] = []
## Every `mode_changed` kind.
var kinds: Array[ModeChange.Kind] = []
## Interface time when Loading came on top first; -1 before.
var loading_began_at: float = -1.0
var asker: ModeAsker = ModeAsker.new(&"rig")
## Launch tasks `start` is given, and the mode they end into; set before `build`.
var launch_tasks: Array[LoadingTask] = []
var launch_then: StringName = &""
## Extra rows added to the flow's, set before `build`.
var extra_rows: Array[ModeRow] = []
## The scripted Input, wired to the flow by `Wiring.wire_game_flow` when `build` is given
## `with_input`; its announcements are emitted in the `f2_input` step. Null otherwise.
var input: ScriptedInputActions
var wiring: Wiring
## An extra `f2_input` step (a real `InputSystem.read_input`), added by `build` before the first
## frame when valid; set before `build`. Input's integration tests use it.
var input_step: Callable


## Builds the rig; `with_title` adds the Title row and `extra_modes` the rows of those ids (`pause`,
## `defeat`). The flow starts in Exploring.
func build(with_title: bool, extra_modes: Array[StringName] = [], with_input: bool = false) -> void:
	sink = RecordingLogSink.new()
	var logger: Log = Log.new(sink)
	view = ClockView.new()
	deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"loading", {"entered_from": [&"exploring", &"title", &"pause", &"defeat"] as Array[StringName]})]
	if with_title:
		modes.append(FlowFactory.row(&"title"))
	for id: StringName in extra_modes:
		modes.append(FlowFactory.row(id))
	modes.append_array(extra_rows)
	flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	flow.top_changed.connect(_on_top_changed)
	flow.mode_changed.connect(_on_mode_changed)
	loop = FrameLoop.new()
	loop.setup(deferrer, flow.clock_source(), view, logger, false)
	loop.add_step(&"f0_modes", flow.apply_pending)
	loop.add_step(&"f0_modes", flow.step_loading)
	if with_input:
		input = ScriptedInputActions.new()
		wiring = Wiring.new()
		wiring.wire_game_flow(flow, input)
		loop.add_step(&"f2_input", input.read_input)
	if input_step.is_valid():
		loop.add_step(&"f2_input", input_step)
	loop.add_step(&"f7_between", _record)
	flow.start(&"exploring", launch_tasks, launch_then)
	run(1)


## Frees the loop.
func free_all() -> void:
	if flow != null:
		flow.teardown()
	if loop != null:
		loop.free()


## Queues an Input announcement to be emitted in the next frame's `f2_input`.
func emit(announcement: StringName) -> void:
	input.queue(announcement)


## Runs `n` frames.
func run(n: int) -> void:
	loop.run_frames(n, FRAME_TIME)


## Asks for Loading with the rig's asker.
func ask_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode: StringName) -> RequestAnswer:
	return flow.request_loading(leave_tasks, tasks, then_mode, asker)


## Runs frames, at most `limit`, until the top's mode is `mode_id`; true when it got there.
func run_until_top(mode_id: StringName, limit: int) -> bool:
	for i: int in limit:
		if flow.top().mode_id == mode_id and i > 0:
			return true
		run(1)
	return flow.top().mode_id == mode_id


## Runs frames, at most `limit`, until the top is a Game flow notice of `kind`.
func run_until_kind(kind: StringName, limit: int) -> bool:
	for i: int in limit:
		if flow.top().notice_kind == kind:
			return true
		run(1)
	return flow.top().notice_kind == kind


## Chooses on the top mode through the adapter.
func choose(mode_id: StringName, choice: StringName) -> RequestAnswer:
	return flow.mode_choices().choose(mode_id, choice)


## The ids of the tops at each frame's end, consecutive repeats dropped.
func top_path() -> Array[StringName]:
	var path: Array[StringName] = []
	for top: TopState in tops:
		if path.is_empty() or path[path.size() - 1] != top.mode_id:
			path.append(top.mode_id)
	return path


## How many log lines equal `line`.
func count(line: String) -> int:
	return log.count(line)


func _record(clocks: ClockView) -> void:
	tops.append(flow.top())
	times.append(clocks.interface_time())


func _on_top_changed(top: TopState) -> void:
	announced.append(top)
	if top.mode_id == &"loading" and loading_began_at < 0.0:
		loading_began_at = view.interface_time()


func _on_mode_changed(change: ModeChange) -> void:
	kinds.append(change.kind)
