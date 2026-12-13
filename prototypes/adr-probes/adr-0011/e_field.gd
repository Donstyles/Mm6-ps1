# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## A guarded LineEdit: a reader node first in the tree handles Enter, Escape, Tab, Up, Down; the rest reach the field.
class Guard extends Node:
	var typing := true
	var seen: Array[String] = []
	func _input(e: InputEvent) -> void:
		if e is InputEventKey:
			var k := e as InputEventKey
			if e.pressed: seen.append(OS.get_keycode_string(k.keycode))
			if not typing or k.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB, KEY_UP, KEY_DOWN]:
				get_viewport().set_input_as_handled()
var submitted := 0
func _initialize() -> void:
	_run.call_deferred()
func _key(code: Key, uni: int = 0, shift := false) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code; e.physical_keycode = code; e.unicode = uni if p else 0; e.pressed = p; e.shift_pressed = shift
		root.push_input(e)
func _on_sub(_t: String) -> void:
	submitted += 1
func _run() -> void:
	var g := Guard.new(); root.add_child(g)
	var f := LineEdit.new()
	f.focus_mode = Control.FOCUS_CLICK
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.max_length = 14
	f.text_submitted.connect(_on_sub)
	root.add_child(f)
	await process_frame
	print("before: editing ", f.is_editing(), " focus ", f.has_focus())
	f.edit()
	await process_frame
	print("after edit(): editing ", f.is_editing(), " focus ", f.has_focus(), " owner ", root.gui_get_focus_owner())
	for c in "Aéda":
		_key(KEY_A if c == "A" else KEY_NONE, c.unicode_at(0))
	_key(KEY_BACKSPACE)
	_key(KEY_LEFT)
	_key(KEY_HOME, 0, true)
	await process_frame
	print("text '", f.text, "' caret ", f.caret_column, " selected '", f.get_selected_text(), "'")
	_key(KEY_ENTER); _key(KEY_ESCAPE); _key(KEY_TAB); _key(KEY_DOWN)
	await process_frame
	print("after Enter/Esc/Tab/Down guarded: text '", f.text, "' editing ", f.is_editing(), " submitted ", submitted, " focus ", f.has_focus())
	g.typing = false
	_key(KEY_NONE, "z".unicode_at(0))
	await process_frame
	print("typing off: text '", f.text, "'")
	g.typing = true
	f.unedit()
	await process_frame
	print("unedit(): editing ", f.is_editing(), " focus ", f.has_focus())
	f.release_focus()
	await process_frame
	print("released: focus owner ", root.gui_get_focus_owner())
	# Enter NOT guarded: what does the field do
	f.edit(); await process_frame
	g.typing = true
	var e := InputEventKey.new(); e.keycode = KEY_ENTER; e.physical_keycode = KEY_ENTER; e.pressed = true
	f.gui_input.emit(e) # not used
	quit()
