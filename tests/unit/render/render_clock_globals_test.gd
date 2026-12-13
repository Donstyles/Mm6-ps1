## Period rendering story 009 (ADR-0002 Key Interfaces, "Time in shaders"; ADR-0004 Decision 5):
## each `present` writes `world_time`, `stage_time` and `interface_time` from the `ClockView` it is
## handed, each wrapped at `RenderBridge.SHADER_CLOCK_PERIOD` (lead ruling 2, 3600 s). The values
## are read from a recording writer: the headless renderer keeps no global values (probed on
## 4.7.2: `global_shader_parameter_get` answers null).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0
const HELD_FRAMES: int = 30
const WORLD_AT: float = 10.0
const STAGE_AT: float = 7.25
const PAST_THE_PERIOD: float = 3.5
## Lead ruling 2 and story 009's note: every cycle a shader may read, in seconds.
const CYCLES: Array[float] = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0, 12.0, 15.0, 20.0, 30.0, 60.0]

var _view: ClockView
var _source: ManualClockSource
var _globals: RecordingShaderGlobalWriter
var _bridge: RenderBridge
var _loop: FrameLoop


func before_each() -> void:
	_view = ClockView.new()
	_source = ManualClockSource.new(ClockWriter.new(_view))
	_globals = RecordingShaderGlobalWriter.new()
	_bridge = RenderBridge.new(_globals)


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()
	if _bridge != null:
		_bridge.free()


func test_present_writes_the_three_clocks_and_wraps_the_one_past_the_period() -> void:
	# Arrange
	_source.set_next(WORLD_AT, STAGE_AT)
	_source.advance(RenderBridge.SHADER_CLOCK_PERIOD + PAST_THE_PERIOD)
	# Act
	_bridge.present(_view)
	# Assert
	assert_eq(_globals.values_of(RenderBridge.WORLD_TIME), [WORLD_AT] as Array[float])
	assert_eq(_globals.values_of(RenderBridge.STAGE_TIME), [STAGE_AT] as Array[float])
	assert_eq(_globals.values_of(RenderBridge.INTERFACE_TIME), [PAST_THE_PERIOD] as Array[float])


func test_a_held_world_writes_one_world_time_while_the_interface_clock_runs() -> void:
	# Arrange: the world runs one frame of WORLD_AT, then is held (world step 0) for 30 frames.
	var logger: Log = Log.new(RecordingLogSink.new())
	_loop = FrameLoop.new()
	_loop.setup(Deferrer.new(1000, logger), _source, _view, logger, false)
	_loop.add_step(&"f6_present", _bridge.present)
	_source.set_next(WORLD_AT, 0.0)
	_loop.run_frames(1, FRAME_TIME)
	_source.set_next(0.0, 0.0)
	_globals.calls.clear()
	# Act
	_loop.run_frames(HELD_FRAMES, FRAME_TIME)
	# Assert
	var world: Array[float] = _globals.values_of(RenderBridge.WORLD_TIME)
	var interface: Array[float] = _globals.values_of(RenderBridge.INTERFACE_TIME)
	assert_eq(world.size(), HELD_FRAMES, "one world_time a frame")
	assert_eq(interface.size(), HELD_FRAMES, "one interface_time a frame")
	for n: int in world.size():
		assert_eq(world[n], WORLD_AT, "world_time in held frame %d" % n)
	for n: int in range(1, interface.size()):
		assert_true(interface[n] > interface[n - 1], "interface_time did not advance at frame %d" % n)


func test_each_present_reads_the_view_it_is_handed() -> void:
	# Arrange: two views at different times.
	var other_view: ClockView = ClockView.new()
	var other_source: ManualClockSource = ManualClockSource.new(ClockWriter.new(other_view))
	_source.set_next(WORLD_AT, STAGE_AT)
	_source.advance(FRAME_TIME)
	other_source.set_next(WORLD_AT * 2.0, STAGE_AT * 2.0)
	other_source.advance(FRAME_TIME * 2.0)
	# Act
	_bridge.present(_view)
	_bridge.present(other_view)
	# Assert
	assert_eq(_globals.values_of(RenderBridge.WORLD_TIME), [WORLD_AT, WORLD_AT * 2.0] as Array[float])
	assert_eq(_globals.values_of(RenderBridge.STAGE_TIME), [STAGE_AT, STAGE_AT * 2.0] as Array[float])
	assert_eq(_globals.values_of(RenderBridge.INTERFACE_TIME), [FRAME_TIME, FRAME_TIME * 2.0] as Array[float])


func test_a_clock_several_periods_on_wraps_to_its_remainder() -> void:
	# Arrange
	_source.set_next(RenderBridge.SHADER_CLOCK_PERIOD * 3.0 + WORLD_AT, RenderBridge.SHADER_CLOCK_PERIOD)
	_source.advance(FRAME_TIME)
	# Act
	_bridge.present(_view)
	# Assert
	assert_eq(_globals.values_of(RenderBridge.WORLD_TIME), [WORLD_AT] as Array[float])
	assert_eq(_globals.values_of(RenderBridge.STAGE_TIME), [0.0] as Array[float])


func test_the_period_is_3600_and_a_whole_multiple_of_every_cycle() -> void:
	assert_eq(RenderBridge.SHADER_CLOCK_PERIOD, 3600.0)
	for cycle: float in CYCLES:
		assert_eq(fmod(RenderBridge.SHADER_CLOCK_PERIOD, cycle), 0.0, "cycle %s" % cycle)
