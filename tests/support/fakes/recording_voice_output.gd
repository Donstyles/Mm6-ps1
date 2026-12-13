## Test double for `VoiceOutput`, the GDD's stand-in device (ADR-0012 Decision 4): records every
## call with the frame it came in. Sound's own tests only.
class_name RecordingVoiceOutput
extends VoiceOutput

## The node `attach` was given; null before.
var attached_to: Node = null
## How many times `teardown` ran.
var teardowns: int = 0

var _voices: int = 0
var _device: bool = true
var _clocks: ClockView = null
var _calls: Array[VoiceCall] = []


## A device of `voices` voices; `clocks`, when given, stamps each call with its frame index.
func _init(voices: int, device: bool = true, clocks: ClockView = null) -> void:
	_voices = voices
	_device = device
	_clocks = clocks


## Moves the calls since the last take into `out`, in order.
func take_calls(out: Array[VoiceCall]) -> void:
	out.append_array(_calls)
	_calls.clear()


## Returns the voice count it was made with.
func voice_count() -> int:
	return _voices


## Makes `has_device` answer `present` from now on (a stand-in device appearing or going).
func set_device(present: bool) -> void:
	_device = present


## Returns whether a device is present: the `device` it was made with, or the last `set_device`.
func has_device() -> bool:
	return _device


## Records the parent.
func attach(parent: Node) -> void:
	attached_to = parent


## Records a START with `from`, `pitch`, `gain`, `lean`, `to_room`.
func start(voice: int, stream: AudioStream, from: float, pitch: float, gain: float, lean: float,
		to_room: bool) -> void:
	var call: VoiceCall = _record(VoiceCall.Kind.START, voice, [from, pitch, gain, lean, 1.0 if to_room else 0.0])
	call.stream = stream


## Records a HALT.
func halt(voice: int) -> void:
	_record(VoiceCall.Kind.HALT, voice, [])


## Records a GAIN.
func set_gain(voice: int, gain: float) -> void:
	_record(VoiceCall.Kind.GAIN, voice, [gain])


## Records a LEAN.
func set_lean(voice: int, lean: float) -> void:
	_record(VoiceCall.Kind.LEAN, voice, [lean])


## Records a TO_ROOM.
func set_to_room(voice: int, to_room: bool) -> void:
	_record(VoiceCall.Kind.TO_ROOM, voice, [1.0 if to_room else 0.0])


## Records a PITCH.
func set_pitch(voice: int, pitch: float) -> void:
	_record(VoiceCall.Kind.PITCH, voice, [pitch])


## Records a PAUSED.
func set_paused(voice: int, paused: bool) -> void:
	_record(VoiceCall.Kind.PAUSED, voice, [1.0 if paused else 0.0])


## Records a ROOM.
func set_room(wet: float, room_size: float, damping: float, predelay_ms: float) -> void:
	_record(VoiceCall.Kind.ROOM, -1, [wet, room_size, damping, predelay_ms])


## Records a ROOM_GAIN.
func set_room_gain(gain: float) -> void:
	_record(VoiceCall.Kind.ROOM_GAIN, -1, [gain])


## Records a DROP_TAIL.
func drop_room_tail() -> void:
	_record(VoiceCall.Kind.DROP_TAIL, -1, [])


## Records a MONO.
func set_mono(on: bool) -> void:
	_record(VoiceCall.Kind.MONO, -1, [1.0 if on else 0.0])


## Counts the teardown.
func teardown() -> void:
	teardowns += 1


func _record(kind: VoiceCall.Kind, voice: int, values: Array[float]) -> VoiceCall:
	var call: VoiceCall = VoiceCall.new()
	call.frame = _clocks.frame_index() if _clocks != null else 0
	call.kind = kind
	call.voice = voice
	call.values = PackedFloat32Array(values)
	_calls.append(call)
	return call
