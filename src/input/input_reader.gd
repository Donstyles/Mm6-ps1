## The only `_input` in game code (ADR-0009 Decision 2): copies every event into a buffer and
## marks it handled, so no other node sees a key and the engine's `ui_*` actions never act. Focus
## out and in are noted in the same buffer, in arrival order. App adds it at Boot stage 6, after
## `setup`. The one exception (Text entry, story 026): while `set_key_passthrough(true, ...)` holds,
## a key event whose code is not in the taken set is buffered and left unhandled for the kit's field.
class_name InputReader
extends Node

## For scenes that own a native text field and need synchronous gesture handling.
var direct_receiver: Callable
var _logger: Log
var _buffer: RawBatch = RawBatch.new()
var _text_entry_live: bool = false
var _taken_keys: Array[int] = []


## Takes the logger; call before `add_child`.
func setup(logger: Log) -> void:
	_logger = logger


## Buffers one event. The engine's path (`_input`) and a test's.
func push_event(event: InputEvent) -> void:
	_buffer.notes.append(RawBatch.Note.EVENT)
	_buffer.events.append(event)


## Buffers a window focus note: `gained` true for focus in.
func push_focus(gained: bool) -> void:
	_buffer.notes.append(RawBatch.Note.FOCUS_IN if gained else RawBatch.Note.FOCUS_OUT)
	_buffer.events.append(null)


## Fills `out` with everything buffered, in arrival order, and empties the buffer.
func take(out: RawBatch) -> void:
	out.reset()
	out.notes.append_array(_buffer.notes)
	out.events.append_array(_buffer.events)
	_buffer.reset()


## Called by `begin_text_entry` and `end_text_entry`, and by `read_input` when bindings change.
## While `text_entry_live`, a key whose code is not in `taken_keys` is left unhandled (Decision 2).
func set_key_passthrough(text_entry_live: bool, taken_keys: Array[int]) -> void:
	_text_entry_live = text_entry_live
	_taken_keys.assign(taken_keys)


## True when `_input` marks `event` handled: always, except a key not in the taken set while Text
## entry is live. Mouse, wheel and pad events stay handled.
func takes(event: InputEvent) -> bool:
	if not _text_entry_live or not (event is InputEventKey):
		return true
	var key_event: InputEventKey = event
	return _taken_keys.has(InputCode.key(key_event.physical_keycode, key_event.location))


func _input(event: InputEvent) -> void:
	if direct_receiver.is_valid():
		direct_receiver.call(event)
		return
	push_event(event)
	if takes(event):
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if direct_receiver.is_valid(): return
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		push_focus(false)
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		push_focus(true)
