# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# B: a real X11 window under Xvfb with real XTest input (xhelper/xkeys). What a key held across a
# focus loss does; the fields of a real key event; the printed label of a physical key on the
# current layout; mouse capture and relative motion; when focus notifications arrive.
var frame := 0
var in_process := false
var w_down_engine := false
class Reader extends Node:
	var t
	func _input(e: InputEvent) -> void: t.on_event(e)
	func _notification(what: int) -> void:
		var names := {NOTIFICATION_APPLICATION_FOCUS_OUT: "APPLICATION_FOCUS_OUT", NOTIFICATION_APPLICATION_FOCUS_IN: "APPLICATION_FOCUS_IN", NOTIFICATION_WM_WINDOW_FOCUS_OUT: "WM_WINDOW_FOCUS_OUT", NOTIFICATION_WM_WINDOW_FOCUS_IN: "WM_WINDOW_FOCUS_IN", NOTIFICATION_WM_MOUSE_EXIT: "WM_MOUSE_EXIT", NOTIFICATION_WM_MOUSE_ENTER: "WM_MOUSE_ENTER"}
		if names.has(what):
			print("frame %d notification %s; engine says W pressed %s, D pressed %s; mouse_mode %d" % [t.frame, names[what], Input.is_physical_key_pressed(KEY_W), Input.is_physical_key_pressed(KEY_D), Input.mouse_mode])
class Proc extends Node:
	var t
	func _process(_d: float) -> void: t.on_process()
func on_event(e: InputEvent) -> void:
	var s := "frame %d (in _process %s) %s dev=%d" % [frame, in_process, e.get_class(), e.device]
	if e is InputEventKey:
		s += " pressed=%s echo=%s keycode=%s phys=%s label=%s loc=%d unicode=%d" % [e.pressed, e.echo, OS.get_keycode_string(e.keycode), OS.get_keycode_string(e.physical_keycode), OS.get_keycode_string(e.key_label), e.location, e.unicode]
	elif e is InputEventMouseMotion:
		s += " rel=%s screen_rel=%s pos=%s" % [e.relative, e.screen_relative, e.position]
	elif e is InputEventMouseButton:
		s += " button=%d pressed=%s pos=%s" % [e.button_index, e.pressed, e.position]
	print(s)
func on_process() -> void:
	in_process = true
	frame += 1
	if frame == 2:
		print("DisplayServer %s; layouts %d current %d (%s, %s)" % [DisplayServer.get_name(), DisplayServer.keyboard_get_layout_count(), DisplayServer.keyboard_get_current_layout(), DisplayServer.keyboard_get_layout_name(maxi(0, DisplayServer.keyboard_get_current_layout())), DisplayServer.keyboard_get_layout_language(maxi(0, DisplayServer.keyboard_get_current_layout()))])
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_Y, KEY_Z, KEY_Q, KEY_M, KEY_1, KEY_SEMICOLON]:
			print("  physical %s -> label %s, keycode %s" % [OS.get_keycode_string(k), OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(k)), OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(k))])
		print("use_accumulated_input %s" % Input.use_accumulated_input)
	if frame == 200:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		print("frame 200: set MOUSE_MODE_CAPTURED -> reads %d" % Input.mouse_mode)
	var w := Input.is_physical_key_pressed(KEY_W)
	if w != w_down_engine:
		print("frame %d engine W pressed -> %s" % [frame, w]); w_down_engine = w
	if frame >= 600:
		print("end"); quit()
	in_process = false
func _initialize() -> void:
	var r := Reader.new(); r.t = self; root.add_child(r)
	var p := Proc.new(); p.t = self; root.add_child(p)
	Engine.max_fps = 60
