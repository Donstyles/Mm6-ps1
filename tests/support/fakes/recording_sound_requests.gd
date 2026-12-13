## Test double for `SoundRequests`, for askers' tests (ADR-0012 Key Interfaces): records every call
## in order; a name given to `refuse_name` is answered REFUSED (`unknown_name`), any other PLAYING.
class_name RecordingSoundRequests
extends SoundRequests

## Every call in order: `[&"play", name, request copy]`, `[&"stop", handle, source_gone]`,
## `[&"place", handle, position]`.
var calls: Array = []

var _refused: Array[StringName] = []
var _announcing: bool = false


## Answers every later request for `sound_name` REFUSED.
func refuse_name(sound_name: StringName) -> void:
	_refused.append(sound_name)


## Emits `sound_requested` with `announced`, as Sound's burst would, for listener tests.
func announce(announced: SoundAnnouncement) -> void:
	_announcing = true
	sound_requested.emit(announced)
	_announcing = false


## Records the call (with a copy of `request`) and answers at once.
func play(sound_name: StringName, request: SoundRequest) -> SoundHandle:
	var copy: SoundRequest = SoundRequest.new()
	copy.position = request.position
	copy.has_position = request.has_position
	copy.slot = request.slot
	copy.source_key = request.source_key
	copy.pitch = request.pitch
	copy.from = request.from
	copy.performer = request.performer
	calls.append([&"play", sound_name, copy])
	if _refused.has(sound_name):
		return SoundHandle.new(SoundHandle.State.REFUSED, &"unknown_name")
	return SoundHandle.new(SoundHandle.State.PLAYING)


## Records the call.
func stop(handle: SoundHandle, source_gone: bool = false) -> void:
	calls.append([&"stop", handle, source_gone])


## Records the call.
func place(handle: SoundHandle, position: Vector3) -> void:
	calls.append([&"place", handle, position])


## True only inside `announce`.
func is_announcing() -> bool:
	return _announcing
