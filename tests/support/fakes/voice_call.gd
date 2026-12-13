## One call `RecordingVoiceOutput` recorded (ADR-0012 Key Interfaces).
class_name VoiceCall
extends RefCounted

## Which `VoiceOutput` call it was.
enum Kind { START, HALT, GAIN, LEAN, TO_ROOM, PITCH, PAUSED, ROOM, ROOM_GAIN, DROP_TAIL, MONO }

## The clocks' frame index at the call; 0 when the output has no clocks.
var frame: int = 0
## The call.
var kind: VoiceCall.Kind = VoiceCall.Kind.START
## The voice; -1 for room and mono calls.
var voice: int = -1
## The stream, START only.
var stream: AudioStream = null
## The call's numbers in parameter order after the voice; bools as 0 or 1.
var values: PackedFloat32Array = PackedFloat32Array()
