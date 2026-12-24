## `InputHost` over the engine's `Input`, `DisplayServer` and `OS` (ADR-0009 Key Interfaces).
## The only place those input calls are made.
class_name EngineInputHost
extends InputHost


func connected_pads(out: Array[int]) -> void:
	out.clear()
	for pad: int in Input.get_connected_joypads():
		out.append(pad)


func pad_button_down(pad: int, button: JoyButton) -> bool:
	return Input.is_joy_button_pressed(pad, button)


## The engine has no query for it; a connected pad is taken to vibrate (unverified).
func pad_can_vibrate(pad: int) -> bool:
	return Input.get_connected_joypads().has(pad)


func pad_name(pad: int) -> String:
	return Input.get_joy_name(pad)


func start_vibration(pad: int, weak: float, strong: float) -> void:
	Input.start_joy_vibration(pad, weak, strong, 0.0)


func stop_vibration(pad: int) -> void:
	Input.stop_joy_vibration(pad)


func set_pointer_mode(mode: Input.MouseMode) -> void:
	Input.mouse_mode = mode


func warp_pointer(position: Vector2) -> void:
	Input.warp_mouse(position)


func window_centre() -> Vector2:
	return Vector2(DisplayServer.window_get_size()) * 0.5


func window_fills_screen() -> bool:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


## Headless: the argument, without the label call (ADR-0009 Decision 9).
func printed_key(physical: Key) -> Key:
	if DisplayServer.get_name() == "headless":
		return physical
	return DisplayServer.keyboard_get_label_from_physical(physical)


func types_character(physical: Key) -> bool:
	if DisplayServer.get_name() == "headless":
		return OS.is_keycode_unicode(physical)
	return OS.is_keycode_unicode(DisplayServer.keyboard_get_label_from_physical(physical))


func stick(pad: int, x: JoyAxis, y: JoyAxis) -> Vector2:
	return Vector2(Input.get_joy_axis(pad, x), Input.get_joy_axis(pad, y))


func key_down(key: Key, physical: bool = false) -> bool:
	return Input.is_physical_key_pressed(key) if physical else Input.is_key_pressed(key)


func pointer_mode() -> Input.MouseMode:
	return Input.mouse_mode


func connection_changes() -> Signal:
	return Input.joy_connection_changed


func trigger(pad: int, right: bool) -> float:
	return clampf(Input.get_joy_axis(pad, JOY_AXIS_TRIGGER_RIGHT if right else JOY_AXIS_TRIGGER_LEFT), 0., 1.)
