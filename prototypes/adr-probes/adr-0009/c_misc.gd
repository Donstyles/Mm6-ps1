# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# C: headless. _input order with a SubViewportContainer sibling; set_input_as_handled against a
# focused Button and the container; root.gui_disable_input; key name round trip; poll cost.
var frame := 0
var order: Array[String] = []
var pressed := 0
class Tap extends Node:
	var tag := ""
	var t
	var handle := false
	func _input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed: t.order.append(tag)
		if handle: get_viewport().set_input_as_handled()
class Proc extends Node:
	var t
	func _process(_d: float) -> void: t.step()
var reader: Tap
var inner: Tap
var button: Button
func _initialize() -> void:
	var app := Node.new(); app.name = "App"; root.add_child(app)
	var loop := Proc.new(); loop.t = self; app.add_child(loop)
	reader = Tap.new(); reader.tag = "InputReader"; reader.t = self; app.add_child(reader)
	var svc := SubViewportContainer.new(); app.add_child(svc)
	var sv := SubViewport.new(); svc.add_child(sv)
	inner = Tap.new(); inner.tag = "node inside SubViewport"; inner.t = self; sv.add_child(inner)
	var b := Button.new(); app.add_child(b); button = b; b.pressed.connect(func(): pressed += 1)
	for s in ["W", "Shift", "Alt", "Escape", "Enter", "Space", "Tab", "Backspace", "Delete", "PageUp", "PageDown", "1", "Up", "Left", "Kp 1"]:
		var code := OS.find_keycode_from_string(s)
		print("find_keycode_from_string('%s') = %d -> get_keycode_string = '%s'" % [s, code, OS.get_keycode_string(code)])
	var t0 := Time.get_ticks_usec()
	var n := 0
	for i in 10000: n += Input.get_connected_joypads().size()
	print("get_connected_joypads x10000: %d us (%d)" % [Time.get_ticks_usec() - t0, n])
func enter() -> void:
	var k := InputEventKey.new(); k.keycode = KEY_ENTER; k.physical_keycode = KEY_ENTER; k.pressed = true
	Input.parse_input_event(k); var k2 := k.duplicate(); k2.pressed = false; Input.parse_input_event(k2)
func step() -> void:
	frame += 1
	match frame:
		2: button.grab_focus()
		3: enter()
		4:
			print("no handling: _input order %s; Button.pressed %d" % [order, pressed]); order.clear()
			reader.handle = true; enter()
		5:
			print("InputReader handles: _input order %s; Button.pressed %d" % [order, pressed]); order.clear()
			reader.handle = false; root.gui_disable_input = true; enter()
		6:
			print("root.gui_disable_input: _input order %s; Button.pressed %d" % [order, pressed]); quit()
