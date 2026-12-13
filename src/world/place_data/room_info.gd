## One room a place script declared (ADR-0001 Decision 12). Its index in `PlaceManifest.rooms` is
## its room number.
##
## Example: `room.boxes[0].has_point(p)` is true for a point in the room's first box.
class_name RoomInfo
extends Resource

## The name the script gave the room.
@export var name: StringName = &""
## Its light layer, 2 to 19, given by the bake (ADR-0002 Decision 12); 0 until given.
@export var layer: int = 0
## Its axis-aligned boxes, ending at the inner faces of its walls.
@export var boxes: Array[AABB] = []
## True for the open air, at most one a place.
@export var open_air: bool = false
## True when the room has its own haze colour; false takes the place's.
@export var own_haze: bool = false
## The room's own haze colour, meaningful only when `own_haze` is true.
@export var haze_colour: Color = Color(0, 0, 0, 0)
## A room-sound id for system 3, `&""` when none.
@export var sound: StringName = &""
