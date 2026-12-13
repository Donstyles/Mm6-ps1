## One rule-21 sound, emitted in Sound's burst (ADR-0012 Decision 5, Key Interfaces); never changed
## after the emit.
class_name SoundAnnouncement
extends RefCounted

## The sound's name.
var sound_name: StringName = &""
## Its caption key; `&""` when none.
var caption_key: StringName = &""
## Its importance, Tell and above.
var importance: SoundKinds.Importance = SoundKinds.Importance.TELL
## Its group.
var group: SoundKinds.Group = SoundKinds.Group.EFFECTS
## Its placement.
var placement: SoundKinds.Placement = SoundKinds.Placement.FLAT
## Whose sound it is.
var source_key: StringName = &""
## Its angle seen from above, Placed only, else 0.
var angle_deg: float = 0.0
## Its slot, Slot only, else 0.
var slot: int = 0
## Formula 5's loudness at the ear, linear.
var ear_gain: float = 0.0
## False at step 0, Master 0, no device, in the background, or displaced in its frame.
var heard: bool = false
