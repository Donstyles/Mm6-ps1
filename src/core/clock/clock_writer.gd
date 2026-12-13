## Writes a `ClockView`. Game flow holds the only one; App builds it at Boot stage 1
## (ADR-0004 Decision 5, ADR-0005 Guideline 1).
class_name ClockWriter
extends RefCounted

var _view: ClockView


## Builds a writer over `view`.
func _init(view: ClockView) -> void:
	_view = view


## Sets steps, speed, level and `world_running`; adds each step to its time; raises `frame_index`.
func write(world_step: float, stage_step: float, interface_step: float, world_speed: float,
		level: ClockView.Level, world_running: bool) -> void:
	_view._world_step = world_step
	_view._stage_step = stage_step
	_view._interface_step = interface_step
	_view._world_speed = world_speed
	_view._level = level
	_view._world_running = world_running
	_view._world_time += world_step
	_view._stage_time += stage_step
	_view._interface_time += interface_step
	_view._frame_index += 1
