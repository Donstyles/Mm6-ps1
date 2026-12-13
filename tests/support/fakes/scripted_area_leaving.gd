## Test double for World structure's one announcement Hits hears on leaving a place (ADR-0006
## catalogue, `WorldStructure` row `area_left(place_name)`, announced in F0 by `LeavePlaceTask`
## slice 2 between the collect and the free; ADR-0008 Decisions 4 and 8), until the
## world-structure-and-loading epic builds the real one. A test connects it to Hits'
## `_on_area_left` as App's `wire_hits` does, says when the party left, then drains the deferrer
## as FrameLoop does after `step_loading` (Hits answers D).
class_name ScriptedAreaLeaving
extends RefCounted

## The party left the played place `place_name` (ADR-0008 Decision 8).
signal area_left(place_name: StringName)


## Announces that the party left `place_name`, as `LeavePlaceTask` slice 2 does: for a crossing,
## and for a load or "Try again" (`leave_place_task(&"")`) when the place held was played.
func leave(place_name: StringName) -> void:
	area_left.emit(place_name)


## Hands the announcement to `hits`, as App's `wire_hits` does.
func wire(hits: Hits) -> void:
	area_left.connect(hits._on_area_left)
