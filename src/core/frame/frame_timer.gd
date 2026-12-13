## Times steps, phases and frames (ADR-0013 Decision 7); the only file in `src/` that reads machine
## time (`Time.get_ticks_usec`, `Engine.get_physics_frames`). FrameLoop takes one as an optional
## collaborator, null in play. Off by default: while off every call but `mark` changes nothing, and
## the last figures stay 0. Arrays are sized once by `set_step_labels`; a frame allocates nothing.
class_name FrameTimer
extends RefCounted

var _enabled: bool = false
var _labels: PackedStringArray = PackedStringArray()
var _steps_now: PackedInt64Array = PackedInt64Array()
var _steps_last: PackedInt64Array = PackedInt64Array()
var _step_began: int = 0
var _phases_now: PackedInt64Array = PackedInt64Array()
var _phases_last: PackedInt64Array = PackedInt64Array()
var _phase_began: PackedInt64Array = PackedInt64Array()
var _frame_began: int = 0
var _frame_usec: int = 0
var _frame_ticks: int = 0
var _physics_at_last_frame: int = 0
var _marks: Dictionary[StringName, int] = {}


func _init() -> void:
	var phases: int = FrameLoop.PHASES.size()
	_phases_now.resize(phases)
	_phases_last.resize(phases)
	_phase_began.resize(phases)


## Turns timing on or off. Turning it on starts the tick count from now.
func set_enabled(on: bool) -> void:
	_enabled = on
	if on:
		_physics_at_last_frame = Engine.get_physics_frames()


## Whether timing is on.
func is_enabled() -> bool:
	return _enabled


## Once after Boot's `add_step` calls: every step's label ("Script.method"), in run order. Sizes
## the step arrays; call it whether the timer is on or off.
func set_step_labels(labels: PackedStringArray) -> void:
	_labels = labels
	_steps_now.resize(labels.size())
	_steps_last.resize(labels.size())


## The labels given to `set_step_labels`.
func step_labels() -> PackedStringArray:
	return _labels


## The label of `step`: its object's script global name (or its script's file name, or the class)
## and its method, "Script.method".
static func label_of(step: Callable) -> String:
	var target: Object = step.get_object()
	var script_name: String = "Object"
	if target != null:
		var script: Script = target.get_script()
		if script != null:
			script_name = script.get_global_name()
			if script_name.is_empty():
				script_name = script.resource_path.get_file().get_basename()
			if script_name.is_empty():
				script_name = "Script"
		else:
			script_name = target.get_class()
	return "%s.%s" % [script_name, step.get_method()]


## Around each phase (`phase_index` into `FrameLoop.PHASES`), its drain included. The first phase
## also opens the frame.
func phase_started(phase_index: int) -> void:
	if not _enabled:
		return
	var now: int = Time.get_ticks_usec()
	_phase_began[phase_index] = now
	if phase_index == 0:
		_frame_began = now


## Closes the phase `phase_started` opened.
func phase_ended(phase_index: int) -> void:
	if not _enabled:
		return
	_phases_now[phase_index] = Time.get_ticks_usec() - _phase_began[phase_index]


## Around each step (`step_index` into the labels).
func step_started(_step_index: int) -> void:
	if not _enabled:
		return
	_step_began = Time.get_ticks_usec()


## Closes the step `step_started` opened.
func step_ended(step_index: int) -> void:
	if not _enabled:
		return
	if step_index < _steps_now.size():
		_steps_now[step_index] = Time.get_ticks_usec() - _step_began


## After F7: closes the frame's record, with the physics ticks run since the last frame.
func frame_ended() -> void:
	if not _enabled:
		return
	_frame_usec = Time.get_ticks_usec() - _frame_began
	var physics: int = Engine.get_physics_frames()
	_frame_ticks = physics - _physics_at_last_frame
	_physics_at_last_frame = physics
	# Copy in place; no array is made.
	for i: int in _steps_now.size():
		_steps_last[i] = _steps_now[i]
	for i: int in _phases_now.size():
		_phases_last[i] = _phases_now[i]


## The last finished frame's step times in microseconds, into `out` (resized to the label count);
## all 0 while the timer is off.
func last_frame_steps_usec(out: PackedInt64Array) -> void:
	out.resize(_steps_last.size())
	for i: int in _steps_last.size():
		out[i] = _steps_last[i]


## The last finished frame's phase times in microseconds, into `out`, one per phase.
func last_frame_phases_usec(out: PackedInt64Array) -> void:
	out.resize(_phases_last.size())
	for i: int in _phases_last.size():
		out[i] = _phases_last[i]


## The last finished frame's time, F0 start to F7 end, in microseconds; 0 while off.
func last_frame_usec() -> int:
	return _frame_usec


## The physics ticks the last finished frame ran; 0 while off.
func last_frame_ticks() -> int:
	return _frame_ticks


## Records a named moment in microseconds since the engine started. Works while off.
func mark(label: StringName) -> void:
	_marks[label] = Time.get_ticks_usec()


## A mark's time in microseconds since the engine started, or -1 if never marked.
func mark_usec(label: StringName) -> int:
	return _marks.get(label, -1)
