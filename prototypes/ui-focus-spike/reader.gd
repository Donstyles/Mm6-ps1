# PROTOTYPE - NOT FOR PRODUCTION
# A stand-in for the game's InputReader: raw events to our own actions (navigate, confirm, back) and pointer calls.
class_name SpikeReader
extends Node

## How the engine's own ui_* handling is kept quiet:
##  "none"     - not at all (events reach the GUI as they come).
##  "handled"  - every key and joypad event we read is marked handled in _input.
##  "inputmap" - the ui_* actions' events are erased from InputMap at start.
##  "gui_off"  - Viewport.gui_disable_input = true (no GUI input at all).
var silence: String = "handled"
## Mouse events marked handled too (way b: nothing in the GUI needs them).
var swallow_mouse: bool = false
var way: FocusWay
var pointer_pos := Vector2.ZERO
var stick_armed := {0: true, 1: true}
var log_actions: Array[String] = []
## Demo only: called with keys we do not map (M, H, U in demo.gd).
var extra_key: Callable


func start(p_way: FocusWay) -> void:
	way = p_way
	match silence:
		"inputmap":
			for a in InputMap.get_actions():
				if str(a).begins_with("ui_"):
					InputMap.action_erase_events(a)
		"gui_off":
			get_viewport().gui_disable_input = true


func _input(e: InputEvent) -> void:
	if way == null:
		return
	var mine := false
	if e is InputEventKey and e.pressed:
		if way.typing() and not (e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]):
			return   # Text entry: the LineEdit types it.
		mine = true
		match e.keycode:
			KEY_UP: _nav(Vector2.UP)
			KEY_DOWN: _nav(Vector2.DOWN)
			KEY_LEFT: _nav(Vector2.LEFT)
			KEY_RIGHT: _nav(Vector2.RIGHT)
			KEY_ENTER, KEY_KP_ENTER: _act("confirm")
			KEY_ESCAPE: _act("back")
			_:
				if extra_key.is_valid():
					extra_key.call(e.keycode)
	elif e is InputEventKey:
		mine = not way.typing()
	elif e is InputEventJoypadButton:
		mine = true
		if e.pressed:
			match e.button_index:
				JOY_BUTTON_DPAD_UP: _nav(Vector2.UP)
				JOY_BUTTON_DPAD_DOWN: _nav(Vector2.DOWN)
				JOY_BUTTON_DPAD_LEFT: _nav(Vector2.LEFT)
				JOY_BUTTON_DPAD_RIGHT: _nav(Vector2.RIGHT)
				JOY_BUTTON_A: _act("confirm")
				JOY_BUTTON_B: _act("back")
	elif e is InputEventJoypadMotion:
		mine = true
		var ax: int = e.axis
		if ax <= 1:
			if abs(e.axis_value) > 0.5 and stick_armed[ax]:
				stick_armed[ax] = false
				var s := signf(e.axis_value)
				_nav(Vector2(s, 0) if ax == 0 else Vector2(0, s))
			elif abs(e.axis_value) < 0.3:
				stick_armed[ax] = true
	elif e is InputEventMouseMotion:
		pointer_pos = e.position
		way.pointer_moved(e.position)
		mine = swallow_mouse
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pointer_pos = e.position
		way.pointer_button(e.position, e.pressed)
		mine = swallow_mouse
	if mine and silence == "handled":
		get_viewport().set_input_as_handled()


func _nav(d: Vector2) -> void:
	log_actions.append("nav%s" % d)
	way.navigate(d)


func _act(a: String) -> void:
	log_actions.append(a)
	if a == "confirm":
		way.confirm()
	elif a == "back" and way.modal_open:
		way.close_modal()
