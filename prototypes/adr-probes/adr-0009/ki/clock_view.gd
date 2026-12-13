# PROTOTYPE - NOT FOR PRODUCTION
class_name ClockView extends RefCounted
enum Level { RUNNING = 0, STAGED = 1, STOPPED = 2 }
var _t := 0.0
func interface_time() -> float: return _t
func interface_step() -> float: return 0.0
func world_running() -> bool: return true
