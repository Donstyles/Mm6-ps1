## A mark in a layout: an anchor, a placement or a note (ADR-0001 Decision 2 and Key Interfaces).
## Its node name is the name `PlaceLayout.anchor()` and `mark_id()` take.
##
## `snap` is set when the mark is made, by `make()`: on for placements, off for anchors and notes
## (ADR-0001 Decision 3). A later write to `role` leaves `snap` alone, so a scene that loads its
## role after its snap keeps the owner's choice.
##
## Example: `var mark := PlaceMark.make(&"old_well", PlaceMark.Role.PLACEMENT)`.
@tool
class_name PlaceMark
extends Marker3D

## What the mark is for: a named landmark, a thing placed by hand, or words.
enum Role { ANCHOR, PLACEMENT, NOTE }

## What the mark is for.
@export var role: Role = Role.PLACEMENT
## Its placement id, `<place_name>/<kind>/<name>`: required for placements and for anchors used by
## `mark_id()`; `""` for notes and plain anchors.
@export var id: String = ""
## The kind of thing placed.
@export var kind: StringName = &""
## The kind's own settings, plain values only.
@export var settings: Dictionary = {}
## Words for the bake's report: what should happen here.
@export_multiline var note: String = ""
## True when the bake sets the mark on the ground (ADR-0001 Decision 3).
@export var snap: bool = true


## Returns a new mark named `mark_name` with `mark_role`, and `snap` on only for a placement.
static func make(mark_name: StringName, mark_role: Role) -> PlaceMark:
	var mark: PlaceMark = PlaceMark.new()
	mark.name = mark_name
	mark.role = mark_role
	mark.snap = mark_role == Role.PLACEMENT
	return mark
