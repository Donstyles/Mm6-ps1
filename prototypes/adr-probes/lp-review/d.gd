# PROTOTYPE - NOT FOR PRODUCTION
class_name Deferrer extends RefCounted
func defer(call: Callable) -> void:
	call.call()
