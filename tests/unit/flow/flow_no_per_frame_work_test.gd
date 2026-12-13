## Frame-loop story 026: Game flow announces only on a change and keeps nothing new per frame
## (GDD rule 20, AC-30; ADR-0004 Decision 9; ADR-0013 Decisions 3 and 10). Counts work done, never
## time taken.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0
const FRAMES: int = 1000
const CHANGE_EVERY: int = 10


## Counts announcements; keeps no record of them.
class Counter extends RefCounted:
	var modes: int = 0
	var levels: int = 0
	var tops: int = 0
	var in_burst: int = 0

	func _init(watched: GameFlow) -> void:
		watched.mode_changed.connect(_on_mode_changed)
		watched.level_changed.connect(_on_level_changed)
		watched.top_changed.connect(_on_top_changed)

	func _on_mode_changed(_change: ModeChange) -> void:
		modes += 1

	func _on_level_changed(_level: ClockView.Level) -> void:
		levels += 1

	func _on_top_changed(_top: TopState) -> void:
		tops += 1


var _flow: GameFlow
var _loop: FrameLoop
var _counter: Counter
var _owner: ModeAsker = ModeAsker.new(&"owner")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func test_a_thousand_frames_announce_only_after_a_change_and_keep_no_new_objects() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]}), FlowFactory.row(&"conversation")]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_counter = Counter.new(_flow)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(1, FRAME_TIME)
	var base_modes: int = _counter.modes
	var objects_at_twenty: int = 0
	var entering: bool = true
	var quiet_frames_with_news: int = 0
	var frames_after_change: int = 0

	for frame: int in range(2, FRAMES + 1):
		var before: int = _counter.modes + _counter.levels + _counter.tops
		_loop.run_frames(1, FRAME_TIME)
		var heard: int = _counter.modes + _counter.levels + _counter.tops - before
		# A change asked after frame f - 1 (f - 1 a multiple of CHANGE_EVERY, less 1) lands in f.
		if (frame % CHANGE_EVERY) == 0:
			frames_after_change += 1
			assert_eq(heard, 3, "frame %d: one set of three announcements" % frame)
		elif heard != 0:
			quiet_frames_with_news += 1
		if (frame % CHANGE_EVERY) == CHANGE_EVERY - 1:
			if entering:
				_flow.request(&"conversation", _owner)
			else:
				_flow.leave(&"conversation", _owner)
			entering = not entering
		if frame == 20:
			objects_at_twenty = int(Performance.get_monitor(Performance.OBJECT_COUNT))

	assert_eq(frames_after_change, 100)
	assert_eq(quiet_frames_with_news, 0, "no announcement in the other frames")
	assert_eq(_counter.modes - base_modes, 100, "one mode_changed per change")
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects_at_twenty,
			"the engine's object count is the same after frame 1,000 as after frame 20")
