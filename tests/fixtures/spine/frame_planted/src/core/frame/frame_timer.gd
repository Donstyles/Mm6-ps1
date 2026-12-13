extends RefCounted
func f() -> int:
	return Time.get_ticks_usec() + Engine.get_physics_frames()  # OK the one reader
