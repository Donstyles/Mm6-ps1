## One row of `Sound.levels()`, refilled in place (ADR-0012 Decision 16): what one voice is doing.
class_name VoiceLevel
extends RefCounted

## The voice id.
var voice: int = 0
## The sound on it; `&""` when free.
var sound_name: StringName = &""
## Its gain as pushed, linear.
var gain: float = 0.0
## Its lean, -1 to 1.
var lean: float = 0.0
## True when sent to the Room bus.
var to_room: bool = false
## Its pitch.
var pitch: float = 1.0
## Its reckoned place in its take, in seconds (approximate, Decision 8).
var place_s: float = 0.0
## True when behind a wall (rule 12).
var blocked: bool = false
## True when held.
var paused: bool = false
## Where its sound is; ENDED when the voice is free.
var state: SoundHandle.State = SoundHandle.State.ENDED
