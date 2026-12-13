# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# A: headless. Where synthetic events land against _process; accumulation; flush; fields;
# device ids; engine GUI acting on ui_* actions; vibration and joypads with no controller.
var frame := 0
var log_lines: Array[String] = []
var in_process := false
class Reader extends Node:
	var t
	var mark_handled := false
	func _input(e: InputEvent) -> void:
		t.note("_input", e)
		if mark_handled: get_viewport().set_input_as_handled()
	func _shortcut_input(e: InputEvent) -> void: t.note("_shortcut_input", e)
	func _unhandled_key_input(e: InputEvent) -> void: t.note("_unhandled_key_input", e)
	func _unhandled_input(e: InputEvent) -> void: t.note("_unhandled_input", e)
class Proc extends Node:
	var t
	func _process(_d: float) -> void: t.on_process()
	func _physics_process(_d: float) -> void: t.on_physics()
var reader: Reader
var button: Button
var pressed_count := 0
func ev_text(e: InputEvent) -> String:
	var s := "%s dev=%d" % [e.get_class(), e.device]
	if e is InputEventKey:
		s += " keycode=%d phys=%d label=%d loc=%d echo=%s pressed=%s unicode=%d" % [e.keycode, e.physical_keycode, e.key_label, e.location, e.echo, e.pressed, e.unicode]
	elif e is InputEventMouseMotion:
		s += " rel=%s" % e.relative
	elif e is InputEventMouseButton:
		s += " button=%d pressed=%s factor=%s" % [e.button_index, e.pressed, e.factor]
	elif e is InputEventJoypadButton:
		s += " jb=%d pressed=%s" % [e.button_index, e.pressed]
	elif e is InputEventJoypadMotion:
		s += " axis=%d v=%s" % [e.axis, e.axis_value]
	elif e is InputEventAction:
		s += " action=%s pressed=%s" % [e.action, e.pressed]
	s += " canceled=%s" % e.is_canceled()
	return s
func note(where: String, e: InputEvent) -> void:
	print("  frame %d %s (inside _process: %s): %s" % [frame, where, in_process, ev_text(e)])
func key(phys: int, pressed: bool, echo := false) -> InputEventKey:
	var k := InputEventKey.new(); k.physical_keycode = phys; k.pressed = pressed; k.echo = echo; return k
func motion(x: float) -> InputEventMouseMotion:
	var m := InputEventMouseMotion.new(); m.relative = Vector2(x, 0); return m
func _initialize() -> void:
	print("use_accumulated_input default: %s" % Input.use_accumulated_input)
	print("agile_event_flushing: %s" % ProjectSettings.get_setting("input_devices/buffering/agile_event_flushing"))
	print("mouse_mode headless: %d" % Input.mouse_mode)
	var ui := InputMap.get_actions().filter(func(a): return String(a).begins_with("ui_"))
	print("InputMap actions at start: %d, of which ui_*: %d" % [InputMap.get_actions().size(), ui.size()])
	print("default device: InputEvent %d, Key %d, MouseButton %d, MouseMotion %d, JoypadButton %d, JoypadMotion %d, Action %d" % [InputEventAction.new().device, InputEventKey.new().device, InputEventMouseButton.new().device, InputEventMouseMotion.new().device, InputEventJoypadButton.new().device, InputEventJoypadMotion.new().device, InputEventAction.new().device])
	print("DEVICE_ID_KEYBOARD=%d DEVICE_ID_MOUSE=%d DEVICE_ID_EMULATION=%d" % [InputEvent.DEVICE_ID_KEYBOARD, InputEvent.DEVICE_ID_MOUSE, InputEvent.DEVICE_ID_EMULATION])
	print("DisplayServer %s; layouts %d; label_from_physical(W)=%d (%s); keycode_from_physical(W)=%d; label_from_physical(Y)=%d" % [DisplayServer.get_name(), DisplayServer.keyboard_get_layout_count(), DisplayServer.keyboard_get_label_from_physical(KEY_W), OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(KEY_W)), DisplayServer.keyboard_get_keycode_from_physical(KEY_W), DisplayServer.keyboard_get_label_from_physical(KEY_Y)])
	print("joypads %s; has_vibration(0) %s; name(0) '%s'; known(0) %s; info(0) %s" % [Input.get_connected_joypads(), Input.has_joy_vibration(0), Input.get_joy_name(0), Input.is_joy_known(0), Input.get_joy_info(0)])
	Input.start_joy_vibration(0, 0.5, 0.5, 0.2)
	print("after start_joy_vibration(0): vibrating %s, strength %s, duration %s, remaining %s" % [Input.is_joy_vibrating(0), Input.get_joy_vibration_strength(0), Input.get_joy_vibration_duration(0), Input.get_joy_vibration_remaining_duration(0)])
	Input.stop_joy_vibration(0)
	Input.joy_connection_changed.connect(func(d, c): print("joy_connection_changed %d %s" % [d, c]))
	reader = Reader.new(); reader.t = self; root.add_child(reader)
	var p := Proc.new(); p.t = self; root.add_child(p)
	button = Button.new(); button.text = "b"; root.add_child(button)
	button.pressed.connect(func(): pressed_count += 1; print("  frame %d Button.pressed (inside _process %s)" % [frame, in_process]))
func on_physics() -> void:
	if frame == 30:
		print(" physics of frame-after-30: parse key in _physics_process")
		Input.parse_input_event(key(KEY_P, true))
func on_process() -> void:
	in_process = true
	frame += 1
	match frame:
		5:
			print("frame 5: parse in _process: W down, W up, 3 motions of 1, wheel down press+release, joy btn 0, joy axis")
			Input.parse_input_event(key(KEY_W, true)); Input.parse_input_event(key(KEY_W, false))
			for i in 3: Input.parse_input_event(motion(1))
			var w := InputEventMouseButton.new(); w.button_index = MOUSE_BUTTON_WHEEL_DOWN; w.pressed = true; w.factor = 1.0
			Input.parse_input_event(w)
			var w2 := w.duplicate(); w2.pressed = false; Input.parse_input_event(w2)
			var jb := InputEventJoypadButton.new(); jb.button_index = JOY_BUTTON_A; jb.pressed = true; Input.parse_input_event(jb)
			var jm := InputEventJoypadMotion.new(); jm.axis = JOY_AXIS_TRIGGER_RIGHT; jm.axis_value = 0.6; Input.parse_input_event(jm)
			print(" right after parse, Input.is_physical_key_pressed(W)=%s" % Input.is_physical_key_pressed(KEY_W))
		8:
			print("frame 8: use_accumulated_input=false, 3 motions")
			Input.use_accumulated_input = false
			for i in 3: Input.parse_input_event(motion(1))
		11:
			Input.use_accumulated_input = true
			print("frame 11: parse key K then Input.flush_buffered_events() inside _process")
			Input.parse_input_event(key(KEY_K, true))
			Input.flush_buffered_events()
			print(" after flush call")
			Input.parse_input_event(key(KEY_K, false))
		14:
			print("frame 14: echo key event")
			Input.parse_input_event(key(KEY_E, true, true))
			Input.parse_input_event(key(KEY_E, false))
		17:
			print("frame 17: Button default focus; grab_focus; Enter (ui_accept) as key, reader not handling")
			button.grab_focus()
			var k := InputEventKey.new(); k.keycode = KEY_ENTER; k.physical_keycode = KEY_ENTER; k.pressed = true
			Input.parse_input_event(k); var k2 := k.duplicate(); k2.pressed = false; Input.parse_input_event(k2)
		20:
			print("frame 20: same, reader marks every event handled in _input")
			reader.mark_handled = true
			var k := InputEventKey.new(); k.keycode = KEY_ENTER; k.physical_keycode = KEY_ENTER; k.pressed = true
			Input.parse_input_event(k); var k2 := k.duplicate(); k2.pressed = false; Input.parse_input_event(k2)
		23:
			reader.mark_handled = false
			print("frame 23: Button FOCUS_NONE + MOUSE_FILTER_IGNORE (kit rule), focus released; Enter and Tab")
			button.release_focus(); button.focus_mode = Control.FOCUS_NONE; button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for kc in [KEY_ENTER, KEY_TAB]:
				var k := InputEventKey.new(); k.keycode = kc; k.physical_keycode = kc; k.pressed = true
				Input.parse_input_event(k); var k2 := k.duplicate(); k2.pressed = false; Input.parse_input_event(k2)
			print(" focus owner: %s" % root.gui_get_focus_owner())
		26:
			print("frame 26: Input.mouse_mode = CAPTURED headless -> %d" % [_set_captured()])
		32:
			print("frame 32: end; Button.pressed count %d" % pressed_count)
			quit()
	in_process = false
func _set_captured() -> int:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return Input.mouse_mode
