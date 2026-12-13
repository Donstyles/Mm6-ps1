## Test double for `InputHost`: pads and answers set by hand; calls recorded.
class_name FakeInputHost
extends InputHost

## Connected pad indices.
var pads: Array[int] = []
## Keys that type a character (default: letters and digits).
var typing_keys: Array[int] = []
## Pads that cannot vibrate.
var no_vibration: Array[int] = []
## Every start call as [pad, weak, strong].
var started: Array = []
## Every mouse mode set.
var modes: Array[int] = []
## Every pointer warp.
var warps: Array[Vector2] = []
## What `window_fills_screen` answers.
var fills_screen: bool = false
## Buttons reported down: pad index -> Array of JoyButton values.
var buttons_down: Dictionary = {}
## The printed key of a physical key (Key value -> Key value); a key not listed prints as itself.
var layout: Dictionary = {}
## How many times `connected_pads` was called.
var polls: int = 0


## Sets `layout` to AZERTY's letters where they differ from QWERTY on W, A, Q and Z.
func use_azerty() -> void:
	layout = {KEY_W: KEY_Z, KEY_A: KEY_Q, KEY_Q: KEY_A, KEY_Z: KEY_W}


## Sets `layout` to QWERTZ's letters where they differ from QWERTY (Y and Z).
func use_qwertz() -> void:
	layout = {KEY_Y: KEY_Z, KEY_Z: KEY_Y}


func connected_pads(out: Array[int]) -> void:
	polls += 1
	out.clear()
	out.append_array(pads)


func pad_button_down(pad: int, button: JoyButton) -> bool:
	var down: Array = buttons_down.get(pad, [])
	return down.has(int(button))


func pad_can_vibrate(pad: int) -> bool:
	return pads.has(pad) and not no_vibration.has(pad)


func pad_name(pad: int) -> String:
	return "pad %d" % pad


func start_vibration(pad: int, weak: float, strong: float) -> void:
	started.append([pad, weak, strong])


func stop_vibration(_pad: int) -> void:
	pass


func set_pointer_mode(mode: Input.MouseMode) -> void:
	modes.append(mode)


func warp_pointer(position: Vector2) -> void:
	warps.append(position)


func window_centre() -> Vector2:
	return Vector2(640.0, 360.0)


func window_fills_screen() -> bool:
	return fills_screen


func printed_key(physical: Key) -> Key:
	return layout.get(int(physical), physical) as Key


func types_character(physical: Key) -> bool:
	return typing_keys.has(int(physical))
