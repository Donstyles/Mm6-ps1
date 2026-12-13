## The one node with `_process` in game code (ADR-0004 Decision 1). Every drawn frame it runs
## the phases in `PHASES` order, whatever the pause level.
class_name FrameLoop
extends Node

## Every phase that has steps, in run order. F1 (the clock advance) has no steps and is not here.
const PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes",
		&"w2_creatures", &"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings",
		&"f4_stage", &"f5_end_frame", &"f6_present", &"f7_between"]

# PHASES indices: f0_modes drains after each step; the last two never drain.
const _F0: int = 0
const _FIRST_UNDRAINED: int = 10

var _deferrer: Deferrer
var _clock_source: ClockSource
var _clocks: ClockView
var _logger: Log
var _timer: FrameTimer
var _steps: Array[Array] = []
var _driven_by_engine: bool = true
var _set_up: bool = false
var _started: bool = false
var _in_frame: bool = false


## Stores the loop's parts; call before `add_child`. `timer` is null in play.
func setup(deferrer: Deferrer, clock_source: ClockSource, clocks: ClockView, logger: Log,
		driven_by_engine: bool = true, timer: FrameTimer = null) -> void:
	_deferrer = deferrer
	_clock_source = clock_source
	_clocks = clocks
	_logger = logger
	_timer = timer
	_driven_by_engine = driven_by_engine
	_set_up = true
	_steps.clear()
	for phase: StringName in PHASES:
		var list: Array[Callable] = []
		_steps.append(list)


## Adds `step` (`func(clocks: ClockView) -> void`) to `phase`; steps run in the order added. An
## unknown phase, or a call after the first frame began, is one fault and adds nothing.
func add_step(phase: StringName, step: Callable) -> void:
	if not step.is_valid():
		_logger.fault(&"frame_loop", "add_step: phase '%s', the step is null or its target is gone"
				% phase)
		return
	if not PHASES.has(phase):
		_logger.fault(&"frame_loop", "add_step: unknown phase '%s' (step '%s')" % [phase, step.get_method()])
		return
	if _started:
		_logger.fault(&"frame_loop", "add_step: frames already began; phase '%s', step '%s' refused"
				% [phase, step.get_method()])
		return
	_steps[PHASES.find(phase)].append(step)


## Needs `setup` first. `process_mode` is ALWAYS so a stray `paused = true` cannot stop the loop;
## processing follows `driven_by_engine`, applied here because the engine turns it on at `_ready`
## (probe P8).
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(_set_up and _driven_by_engine)


## One frame per engine frame, when driven by the engine.
func _process(delta: float) -> void:
	if not _driven_by_engine or not _set_up:
		return
	_run_frame(delta)


## Every step's label, "Script.method", in run order (phase order, then the order added); for
## `FrameTimer.set_step_labels`, once after the steps are added.
func step_labels() -> PackedStringArray:
	var labels: PackedStringArray = PackedStringArray()
	for list: Array in _steps:
		for step: Callable in list:
			labels.append(FrameTimer.label_of(step))
	return labels


## The one Deferrer, read-only, for the wiring test.
func deferrer() -> Deferrer:
	return _deferrer


## Runs `n` frames at once, each with `frame_time` seconds, as `_process` would. A call during a
## frame is one fault and runs nothing.
func run_frames(n: int, frame_time: float) -> void:
	if _in_frame:
		_logger.fault(&"frame_loop", "run_frames called during a frame; ignored")
		return
	for i: int in n:
		_run_frame(frame_time)


func _run_frame(frame_time: float) -> void:
	_started = true
	_in_frame = true
	var timer: FrameTimer = _timer
	var step_index: int = 0
	for index: int in PHASES.size():
		if timer != null:
			timer.phase_started(index)
		_deferrer.enter_phase(PHASES[index])
		var steps: Array = _steps[index]
		for step: Callable in steps:
			if not step.is_valid():
				_logger.fault(&"frame_loop", "phase '%s': step '%s' skipped, its target is gone"
						% [PHASES[index], step.get_method()])
				step_index += 1
				continue
			if timer != null:
				timer.step_started(step_index)
			step.call(_clocks)
			if index == _F0:
				_deferrer.drain()
			if timer != null:
				timer.step_ended(step_index)
			step_index += 1
		if index != _F0 and index < _FIRST_UNDRAINED:
			_deferrer.drain()
		if index == _F0:
			_clock_source.advance(frame_time)
		if timer != null:
			timer.phase_ended(index)
	if timer != null:
		timer.frame_ended()
	_in_frame = false
