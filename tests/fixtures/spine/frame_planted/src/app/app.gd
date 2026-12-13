extends Node
func f() -> void:
	call_deferred("f")  # OK exempt folder, reason: quit after teardown
