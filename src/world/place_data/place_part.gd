## One part of a place: what moves or changes, baked where it stands as its own scene and shape
## (ADR-0001 Decision 8). Its ground kinds are runs read as `CellChunk.kind_of_face` reads them.
##
## Example: `part.style == PlacePart.Style.MOVER` casts the engine's shadow.
class_name PlacePart
extends Resource

## A part's one style (ADR-0002 Decision 6).
enum Style {
	MOVER, ## Its own baked light, left out of the rays, casting the engine's shadow.
	BAKED, ## Shades the bake like a wall and casts no engine shadow.
}

## The part's placement id.
@export var id: StringName = &""
## The lasting-thing kind listed for the id in `ids.txt`.
@export var kind: StringName = &""
## Mover or baked.
@export var style: Style = Style.MOVER
## True when the part moves between rooms.
@export var travels: bool = false
## Where the part stands at rest.
@export var rest_transform: Transform3D = Transform3D.IDENTITY
## The room number the part starts in.
@export var start_room: int = -1
## The part's scene.
@export var scene_path: String = ""
## The part's collision shape.
@export var shape_path: String = ""
## The ground kind of each run of faces, in face order.
@export var ground_kinds: Array[StringName] = []
## One past each run's last face.
@export var ground_face_ends: PackedInt32Array = PackedInt32Array()
