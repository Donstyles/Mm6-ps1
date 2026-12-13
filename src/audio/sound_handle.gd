## One asked-for sound (ADR-0012 Key Interfaces). Written only by Sound (the `_` fields are Sound's
## bookkeeping); read by its asker through `state()` and `refusal()`.
class_name SoundHandle
extends RefCounted

## Where the sound is (GDD States and Transitions).
enum State { REFUSED, PLAYING, HELD, SLEEPING, FADING, ENDED }

var _state: State = State.PLAYING
var _refusal: StringName = &""
var _def: SoundDef = null
var _stream: AudioStream = null
var _take: int = 0
var _length_s: float = 0.0
var _from: float = 0.0
var _pitch: float = 1.0
## The pitch last pushed to the voice: `_pitch` x world speed for a following voice (rule 8).
var _pitch_out: float = 1.0
var _take_db: float = 0.0
var _lean: float = 0.0
var _loudness: float = 0.0
var _gain: float = 0.0
var _order: int = 0
var _voice: int = -1
var _place_s: float = 0.0
var _fade_left: float = 0.0
var _fade_total: float = 0.0
var _after_fade: State = State.ENDED
var _wake_left: float = 0.0
var _wake_total: float = 0.0
var _hold_gain: float = 1.0
var _paused: bool = false
var _source_key: StringName = &""
var _slot: int = 0
var _position: Vector3 = Vector3.ZERO
var _blocked: bool = false
var _blocked_db: float = 0.0
var _to_room: bool = false
var _next_wall: float = 0.0
## The request's `performer`: a world-clock sound that is on the stage clock while the level in
## force is not Running (rule 6; `Sound._clock_of`).
var _performer: bool = false


## A handle in `state`; `refusal` names the reason when REFUSED.
func _init(state_now: State = State.PLAYING, refusal_now: StringName = &"") -> void:
	_state = state_now
	_refusal = refusal_now


## Where the sound is now.
func state() -> SoundHandle.State:
	return _state


## `&""` unless REFUSED: unknown_name, bad_request, clock_stopped, past_end, beyond_far,
## volume_zero, min_gap, line_taken, no_voice.
func refusal() -> StringName:
	return _refusal
