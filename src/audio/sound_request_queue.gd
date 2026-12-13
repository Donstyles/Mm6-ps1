## The game's `SoundRequests` (ADR-0012 Key Interfaces). Made and owned by Sound in `setup`; handed
## out by `Sound.requests()`. Holds only lists; every `play` is decided by `Sound._answer`. Sound's
## step reads and clears `pending` and calls `emit_burst`, the only place `sound_requested` is
## emitted. It holds Sound's three deciders as Callables, not Sound itself: a `Sound` typed field
## made the two scripts refer to each other, and the scripts leaked at exit (story 005 notes).
class_name SoundRequestQueue
extends SoundRequests

## This frame's pending starts, in call order.
var pending: Array[SoundHandle] = []
## This frame's announcements, in request order.
var announcements: Array[SoundAnnouncement] = []

var _answer: Callable
var _stop: Callable
var _place: Callable
var _announcing: bool = false


## A queue deciding through Sound's `_answer(name, request)`, `_stop(handle, source_gone)` and
## `_place(handle, position)`.
func _init(answer: Callable, stop_one: Callable, place_one: Callable) -> void:
	_answer = answer
	_stop = stop_one
	_place = place_one


## Answered at once by Sound (rules 1, 1a, 18).
func play(sound_name: StringName, request: SoundRequest) -> SoundHandle:
	return _answer.call(sound_name, request) as SoundHandle


## Stops `handle` through Sound.
func stop(handle: SoundHandle, source_gone: bool = false) -> void:
	_stop.call(handle, source_gone)


## Moves `handle`'s source through Sound.
func place(handle: SoundHandle, position: Vector3) -> void:
	_place.call(handle, position)


## True only inside `emit_burst`.
func is_announcing() -> bool:
	return _announcing


## Emits this frame's announcements in order, then clears them. Called only by Sound's step.
func emit_burst() -> void:
	_announcing = true
	for announced: SoundAnnouncement in announcements:
		sound_requested.emit(announced)
	announcements.clear()
	_announcing = false
