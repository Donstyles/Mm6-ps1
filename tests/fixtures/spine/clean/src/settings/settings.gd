extends RefCounted
func f() -> void:
	var size: Vector2i = get_window().size  # OK
	DisplayServer.window_set_size(size)  # OK
	var e: OptionsEditor = null  # OK
