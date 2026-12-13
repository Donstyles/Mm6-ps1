## One cell of a baked place: a square of the place's grid holding every height (ADR-0001
## Decisions 6, 7 and 14), the unit of output, loading, collision and navigation.
##
## Example: `cell.cell_id` is `"<x>_<z>"`; `cell.probe` is null when the cell has no collision.
class_name PlaceCell
extends Resource

## `"<x>_<z>"`, counted from the place's origin.
@export var cell_id: String = ""
## The square in x and z.
@export var square: Rect2 = Rect2()
## The square with the heights it holds.
@export var bounds: AABB = AABB()
## The cell's scene of meshes.
@export var scene_path: String = ""
## The cell's collision chunks; empty when it has no collision.
@export var chunks: Array[CellChunk] = []
## One navigation file a class of `PlaceManifest.nav_classes`, in the same order.
@export var nav_paths: PackedStringArray = PackedStringArray()
## The rooms within the cell, for `room_at()`.
@export var rooms: CellRooms = null
## The ray that proves the cell's collision; null when there is none.
@export var probe: CellProbe = null
