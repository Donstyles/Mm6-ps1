# PROTOTYPE - NOT FOR PRODUCTION
class_name ClockWriter extends RefCounted
var _view: ClockView
func _init(view: ClockView) -> void: _view = view
## Sets the steps, adds each to its time, sets speed and level, increments frame_index.
func write(world_step: float, stage_step: float, interface_step: float, world_speed: float, level: int) -> void:
	_view._world_step = world_step; _view._stage_step = stage_step; _view._interface_step = interface_step
	_view._world_time += world_step; _view._stage_time += stage_step; _view._interface_time += interface_step
	_view._world_speed = world_speed; _view._level = level; _view._frame_index += 1
