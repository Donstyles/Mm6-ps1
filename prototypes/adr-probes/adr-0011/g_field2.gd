# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## P7: the final key list (taken: Enter, KP Enter, Esc, Tab, Up, Down, PgUp, PgDn), others pass;
## a cover mid-typing (unedit + release); controller delete via delete_text; offset_transform default.
class Guard extends Node:
	var live := true
	func _input(e: InputEvent) -> void:
		if e is InputEventKey:
			var k := e as InputEventKey
			if not live or k.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_TAB, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
				get_viewport().set_input_as_handled()
var submitted := 0
func _initialize() -> void:
	_run.call_deferred()
func _key(code: Key, uni: int = 0, shift := false, ctrl := false) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code; e.physical_keycode = code; e.unicode = uni if p else 0; e.pressed = p
		e.shift_pressed = shift; e.ctrl_pressed = ctrl
		root.push_input(e)
func _on_sub(_t: String) -> void:
	submitted += 1
func _run() -> void:
	var g := Guard.new(); root.add_child(g)
	var other := Control.new(); other.focus_mode = Control.FOCUS_ALL; root.add_child(other)  # a reader-on piece
	var f := LineEdit.new()
	f.focus_mode = Control.FOCUS_CLICK; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.max_length = 14
	f.text_submitted.connect(_on_sub)
	root.add_child(f)
	var other2 := Control.new(); other2.focus_mode = Control.FOCUS_ALL; root.add_child(other2)
	await process_frame
	f.edit(); await process_frame
	for c in "Abc": _key(KEY_NONE, c.unicode_at(0))
	_key(KEY_HOME); _key(KEY_DELETE); _key(KEY_END); _key(KEY_LEFT); _key(KEY_BACKSPACE)
	await process_frame
	print("P7a passed keys: text '", f.text, "' caret ", f.caret_column)
	_key(KEY_TAB); _key(KEY_TAB, 0, true); _key(KEY_UP); _key(KEY_DOWN); _key(KEY_PAGEUP); _key(KEY_PAGEDOWN); _key(KEY_ENTER); _key(KEY_KP_ENTER); _key(KEY_ESCAPE)
	await process_frame
	print("P7b taken keys: editing ", f.is_editing(), " focus ", f.has_focus(), " submitted ", submitted, " text '", f.text, "'")
	# unguarded Tab, to show why it is taken
	g.live = false
	var gl := g; root.remove_child(gl)
	_key(KEY_TAB); await process_frame
	print("P7c unguarded Tab: field focus ", f.has_focus(), " owner ", root.gui_get_focus_owner(), " editing ", f.is_editing())
	root.add_child(gl); root.move_child(gl, 0); g.live = true
	f.grab_focus(); f.edit(); await process_frame
	# controller delete: kit applies delete_text
	f.text = "Abcd"; f.caret_column = 4
	f.delete_text(f.caret_column - 1, f.caret_column)
	print("P7d delete_text at caret: '", f.text, "' caret ", f.caret_column)
	f.select(0, 2)
	if f.has_selection(): f.delete_text(f.get_selection_from_column(), f.get_selection_to_column())
	print("P7e delete selection: '", f.text, "' caret ", f.caret_column)
	# cover mid-typing: cancel_ime, unedit, release_focus; keys after go nowhere
	f.cancel_ime(); f.unedit(); f.release_focus(); g.live = false
	await process_frame
	_key(KEY_NONE, "z".unicode_at(0)); await process_frame
	print("P7f covered: editing ", f.is_editing(), " owner ", root.gui_get_focus_owner(), " text '", f.text, "'")
	print("P7g offset_transform_enabled default ", Control.new().offset_transform_enabled)
	quit()
