extends RefCounted
func f() -> void:
	var u: int = Time.get_ticks_usec()  # F25
	call_deferred("f")  # OK exempt folder, with a reason: App-side frame plumbing
	var c: int = Time.get_unix_time_from_system()  # OK exempt folder, reason: save stamp
