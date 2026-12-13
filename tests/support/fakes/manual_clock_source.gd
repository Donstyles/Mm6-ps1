## Test double for `ClockSource`: writes the values a test set, with `interface_step` the
## `frame_time` it is given.
class_name ManualClockSource
extends ClockSource

var _writer: ClockWriter
var _world_step: float = 0.0
var _stage_step: float = 0.0
var _world_speed: float = 1.0
var _level: ClockView.Level = ClockView.Level.RUNNING
var _world_running: bool = true


## Writes through `writer`, which the test makes over its `ClockView`.
func _init(writer: ClockWriter) -> void:
	_writer = writer


## Sets what the next `advance` writes besides the interface step.
func set_next(world_step: float, stage_step: float, world_speed: float = 1.0,
		level: ClockView.Level = ClockView.Level.RUNNING, world_running: bool = true) -> void:
	_world_step = world_step
	_stage_step = stage_step
	_world_speed = world_speed
	_level = level
	_world_running = world_running


## Writes the clocks for one frame.
func advance(frame_time: float) -> void:
	_writer.write(_world_step, _stage_step, frame_time, _world_speed, _level, _world_running)
