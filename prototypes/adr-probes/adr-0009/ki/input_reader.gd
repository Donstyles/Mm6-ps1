# PROTOTYPE - NOT FOR PRODUCTION
## The only _input in game code (architecture § 6.9). Buffers; decides nothing.
class_name InputReader extends Node
var _batch := RawBatch.new()
var _logger: Log
func setup(logger: Log) -> void: _logger = logger
## The engine's path and the stepped test's: appends one event.
func push_event(event: InputEvent) -> void:
	_batch.notes.append(RawBatch.Note.EVENT); _batch.events.append(event)
## The window's focus notification, or a stepped test: appends a focus change.
func push_focus(gained: bool) -> void:
	_batch.notes.append(RawBatch.Note.FOCUS_IN if gained else RawBatch.Note.FOCUS_OUT); _batch.events.append(null)
## Moves everything buffered into out, in arrival order; the buffer is left empty.
func take(out: RawBatch) -> void:
	out.reset(); var t := out; out = _batch; _batch = t
var _text_entry := false
var _taken: Dictionary = {}
## Set by InputSystem at the end of read_input: while Text entry is live, key events not in
## taken_keys are left unhandled so the kit's field gets them.
func set_key_passthrough(text_entry_live: bool, taken_keys: Array[int]) -> void:
	_text_entry = text_entry_live
func _input(event: InputEvent) -> void:
	push_event(event)
	if not (_text_entry and event is InputEventKey):
		get_viewport().set_input_as_handled()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT: push_focus(false)
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN: push_focus(true)
