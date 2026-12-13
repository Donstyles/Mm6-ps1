## Read-only clocks for this frame (ADR-0004 Key Interfaces). Fields are set only by
## `ClockWriter`; there is no setter.
class_name ClockView
extends RefCounted

## How much of the game is stopped.
enum Level { RUNNING = 0, STAGED = 1, STOPPED = 2 }

var _world_step: float = 0.0
var _stage_step: float = 0.0
var _interface_step: float = 0.0
var _world_time: float = 0.0
var _stage_time: float = 0.0
var _interface_time: float = 0.0
var _world_speed: float = 1.0
var _world_running: bool = false
var _level: Level = Level.STOPPED
var _frame_index: int = 0


## World seconds this frame: 0 when stopped, waiting to resume, or at speed 0.
func world_step() -> float:
	return _world_step


## Stage seconds this frame.
func stage_step() -> float:
	return _stage_step


## The frame's time, at most 1.0 s; never stopped.
func interface_step() -> float:
	return _interface_step


## World seconds so far.
func world_time() -> float:
	return _world_time


## Stage seconds so far.
func stage_time() -> float:
	return _stage_time


## Interface seconds so far.
func interface_time() -> float:
	return _interface_time


## The world's speed this frame.
func world_speed() -> float:
	return _world_speed


## Formula 2's `world_running`: level Running and the resume delay passed.
func world_running() -> bool:
	return _world_running


## The level in force this frame.
func level_in_force() -> ClockView.Level:
	return _level


## Frames advanced so far.
func frame_index() -> int:
	return _frame_index
