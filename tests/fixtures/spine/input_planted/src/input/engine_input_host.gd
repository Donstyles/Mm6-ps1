extends RefCounted

func set_pointer_mode(mode: Input.MouseMode) -> void:  # OK
	Input.mouse_mode = mode  # OK
	var pads: Array[int] = Input.get_connected_joypads()  # OK
