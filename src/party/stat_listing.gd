## Rule 17's listing of one stat on one bearer (ADR-0018 Decision 3, Key Interfaces): base, every
## modifier (counted or ignored) and the final value. Filled by `PartyStats.list_stat`;
## caller-owned and reused as `out`, cleared by the callee before filling (Guideline 4).
class_name StatListing
extends RefCounted

## The bearer listed.
var bearer: BearerId = null
## The stat listed.
var stat_name: StringName = &""
## The stat's base before modifiers.
var base: float = 0.0
## The catalogue's lowest value.
var stat_min: float = 0.0
## The catalogue's highest value.
var stat_max: float = 0.0
## The catalogue's step.
var step: float = 0.0
## Formula 1's final value.
var final_value: float = 0.0
## Every modifier on the stat, in the order added.
var entries: Array[ModifierEntry] = []


## Resets every field; `entries` is emptied in place, never replaced or left null.
func clear() -> void:
	bearer = null
	stat_name = &""
	base = 0.0
	stat_min = 0.0
	stat_max = 0.0
	step = 0.0
	final_value = 0.0
	entries.clear()
