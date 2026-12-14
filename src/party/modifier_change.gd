## One change to the modifier book, handed in a typed list to `PartyStats.apply` (ADR-0018
## Decisions 2 and 3, Key Interfaces; GDD rules 13 and 16). The caller makes it and builds the list
## typed (`var changes: Array[ModifierChange] = []`, Guideline 3).
class_name ModifierChange
extends RefCounted

## What the change does: add one modifier, remove one, or remove every one of a source.
enum Op { ADD = 0, REMOVE = 1, REMOVE_ALL_OF_SOURCE = 2 }
## Rule 13: a flat modifier or a percent one.
enum Kind { FLAT = 0, PERCENT = 1 }

## What the change does.
var op: ModifierChange.Op = ModifierChange.Op.ADD
## Whose stat it changes.
var bearer: BearerId = null
## Which stat.
var stat_name: StringName = &""
## Flat or percent.
var kind: ModifierChange.Kind = ModifierChange.Kind.FLAT
## Flat: in the stat's step; percent: whole. Never 0 on ADD.
var value: float = 0.0
## The system it comes from: &"conditions", &"actions", &"hits", ...
var source_system: StringName = &""
## Which of its things: &"hobbled@2", &"hand_1", &"starting_kit".
var source_item: StringName = &""
## &"" none (rule 15).
var stack_key: StringName = &""
## A text key; never empty on ADD (rule 17, Guideline 7).
var label: StringName = &""


## Resets every field to its starting value.
func clear() -> void:
	op = ModifierChange.Op.ADD
	bearer = null
	stat_name = &""
	kind = ModifierChange.Kind.FLAT
	value = 0.0
	source_system = &""
	source_item = &""
	stack_key = &""
	label = &""
