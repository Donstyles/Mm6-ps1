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
## Which of its definition's takes it plays, from 0 (rule 15); 0 when free.
var take: int = 0
## Its level spread as drawn, in dB (rule 15); 0 when free.
var take_db: float = 0.0
## Its pitch.
var pitch: float = 1.0
## Its reckoned place in its take, in seconds (approximate, Decision 8).
var place_s: float = 0.0
## True when behind a wall (rule 12).
var blocked: bool = false
## True when its sound is Held by a stopped clock (rule 6).
var is_held: bool = false
## Where its sound is; ENDED when the voice is free.
var state: SoundHandle.State = SoundHandle.State.ENDED
