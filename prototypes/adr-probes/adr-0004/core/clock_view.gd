# PROTOTYPE - NOT FOR PRODUCTION
class_name ClockView extends RefCounted
## Read-only view of the three clocks for this frame (prototype of ADR-0004 Key Interfaces).
enum Level { RUNNING = 0, STAGED = 1, STOPPED = 2 }
var _world_step := 0.0
var _stage_step := 0.0
var _interface_step := 0.0
var _world_time := 0.0
var _stage_time := 0.0
var _interface_time := 0.0
var _world_speed := 1.0
var _level := Level.STOPPED
var _frame_index := 0
func world_step() -> float: return _world_step
func stage_step() -> float: return _stage_step
func interface_step() -> float: return _interface_step
func world_time() -> float: return _world_time
func stage_time() -> float: return _stage_time
func interface_time() -> float: return _interface_time
func world_speed() -> float: return _world_speed
func level_in_force() -> int: return _level
func frame_index() -> int: return _frame_index
