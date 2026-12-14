## Rule 2's record of one hero (ADR-0018 Key Interfaces; TR-party-001): a hero is this record and
## nothing more. Filled by `PartyStats.hero_of`; caller-owned and reused as `out`, cleared by the
## callee before filling (Guideline 4).
class_name HeroRecord
extends RefCounted

## The hero's slot, 0 to 3 (EPIC producer decision 4).
var slot: int = 0
## The player's words, not a text key.
var name_text: String = ""
## The calling's id.
var calling: StringName = &""
## The portrait set's id.
var portrait_set: StringName = &""
## The voice set's id.
var voice_set: StringName = &""


## Resets every field to its starting value.
func clear() -> void:
	slot = 0
	name_text = ""
	calling = &""
	portrait_set = &""
	voice_set = &""
