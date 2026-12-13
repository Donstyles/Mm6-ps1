## One of a place's numbers that a person may want to change (how high, how wide, how ruined),
## listed on the layout root and shown in the inspector (ADR-0001 Decision 2 and Key Interfaces).
## The place script reads it with `PlaceLayout.knob(name)`, which fails the bake by the knob's
## name when `value` is outside `min_value` to `max_value`.
##
## Example: a knob `wall_height` of 4 between 2 and 8.
@tool
class_name PlaceKnob
extends Resource

## The name `PlaceLayout.knob()` takes.
@export var name: StringName = &""
## The value the place script reads.
@export var value: float = 0.0
## The least value allowed.
@export var min_value: float = 0.0
## The most value allowed.
@export var max_value: float = 1.0
