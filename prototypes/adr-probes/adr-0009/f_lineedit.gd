# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Probe F: a reader in _input that leaves key events unhandled except Enter and Escape;
# a focused engine LineEdit under the root. Does the field type, and does it see Enter?
class Reader extends Node:
	var seen := []
	func _input(e: InputEvent) -> void:
		if e is InputEventKey:
			seen.append(OS.get_keycode_string(e.physical_keycode) + ("" if e.pressed else "^"))
			if e.physical_keycode in [KEY_ENTER, KEY_ESCAPE]:
				get_viewport().set_input_as_handled()
		else:
			get_viewport().set_input_as_handled()
var r: Reader
var le: LineEdit
var submitted := 0
var f := 0
func _initialize() -> void:
	r = Reader.new(); root.add_child(r)
	le = LineEdit.new(); root.add_child(le)
	le.text_submitted.connect(func(_t): submitted += 1)
func key(k: Key, u: int, p: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.unicode = u if p else 0; e.pressed = p
	Input.parse_input_event(e)
func _process(_d: float) -> bool:
	f += 1
	if f == 2: le.grab_focus()
	if f == 3:
		for k in [[KEY_W, 119], [KEY_SPACE, 32], [KEY_A, 97]]:
			key(k[0], k[1], true); key(k[0], 0, false)
		key(KEY_LEFT, 0, true); key(KEY_LEFT, 0, false)
		key(KEY_BACKSPACE, 0, true); key(KEY_BACKSPACE, 0, false)
		key(KEY_ENTER, 0, true); key(KEY_ENTER, 0, false)
		key(KEY_ESCAPE, 0, true); key(KEY_ESCAPE, 0, false)
	if f == 6:
		print("text=[", le.text, "] caret=", le.caret_column, " submitted=", submitted, " focus=", le.has_focus())
		print("reader saw: ", r.seen)
		return true
	return false
