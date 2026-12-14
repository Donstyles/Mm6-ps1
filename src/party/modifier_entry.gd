## One modifier as kept (GDD rule 13's fields), and whether rule 15 counts it (ADR-0018 Key
## Interfaces). An element of `StatListing.entries`.
class_name ModifierEntry
extends RefCounted

## Which stat it is on.
var stat_name: StringName = &""
## Flat or percent.
var kind: ModifierChange.Kind = ModifierChange.Kind.FLAT
## Flat: in the stat's step; percent: whole.
var value: float = 0.0
## The system it comes from.
var source_system: StringName = &""
## Which of that system's things.
var source_item: StringName = &""
## &"" none (rule 15).
var stack_key: StringName = &""
## A text key.
var label: StringName = &""
## False when rule 15 ignores it.
var counted: bool = false


## Resets every field to its starting value.
func clear() -> void:
	stat_name = &""
	kind = ModifierChange.Kind.FLAT
	value = 0.0
	source_system = &""
	source_item = &""
	stack_key = &""
	label = &""
	counted = false
