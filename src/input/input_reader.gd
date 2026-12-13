## The only `_input` in game code (ADR-0009 Decision 2): copies every event into a buffer and
## marks it handled, so no other node sees a key and the engine's `ui_*` actions never act. Focus
## out and in are noted in the same buffer, in arrival order. App adds it at Boot stage 6, after
## `setup`.
class_name InputReader
extends Node

var _logger: Log
var _buffer: RawBatch = RawBatch.new()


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


func _input(event: InputEvent) -> void:
	push_event(event)
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		push_focus(false)
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		push_focus(true)
