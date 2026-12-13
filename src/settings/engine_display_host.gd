## `DisplayHost` over the engine's window (ADR-0015 Decision 9): the one place Settings' window
## mode and vsync reach `DisplayServer`. Called once after the stage 4 read and once per change,
## never each frame. Headless there is no window, so every call is skipped (R5).
class_name EngineDisplayHost
extends DisplayHost


## The `DisplayServer.WindowMode` of a mode word, or -1 for a word this host does not know.
## `fullscreen` is the borderless kind (UNVERIFIED on a real display, ADR-0015 Validation 19).
func mode_for(mode: StringName) -> int:
	match mode:
		&"windowed":
			return DisplayServer.WINDOW_MODE_WINDOWED
		&"fullscreen":
			return DisplayServer.WINDOW_MODE_FULLSCREEN
	return -1


func set_window_mode(mode: StringName) -> void:
	var engine_mode: int = mode_for(mode)
	if engine_mode < 0 or DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(engine_mode as DisplayServer.WindowMode)


func set_vsync(on: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)
