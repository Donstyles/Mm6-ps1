class_name FrameOk
extends Node

func _step(deferrer: Object) -> void:
	deferrer.drain()  # OK
	deferrer.enter_phase(&"f0_modes")  # OK
