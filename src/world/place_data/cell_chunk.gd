## One collision chunk of a cell, at most 2,500 triangles (ADR-0001 Decision 14). Its faces' ground
## kinds are runs: `ground_kinds[k]` holds from the end of run k - 1 up to one before
## `ground_face_ends[k]`.
##
## Example: with kinds `[stone, wade]` and ends `[10, 25]`, `kind_of_face(9)` is `&"stone"` and
## `kind_of_face(12)` is `&"wade"`.
class_name CellChunk
extends Resource

## The chunk's file, `<cell>/collision_<n>.res`.
@export var path: String = ""
## How many triangles the chunk holds.
@export var triangle_count: int = 0
## The ground kind of each run of faces, in face order.
@export var ground_kinds: Array[StringName] = []
## One past each run's last face, within this chunk.
@export var ground_face_ends: PackedInt32Array = PackedInt32Array()
## 12 bytes a face of baked light; empty when `body_only`.
@export var face_light: PackedByteArray = PackedByteArray()
## True for a chunk only bodies meet (layer 3), false for the world's (layer 1).
@export var body_only: bool = false


## Returns the ground kind of face `face`, or `&""` when the face is below 0 or past the last run.
func kind_of_face(face: int) -> StringName:
	if face < 0:
		return &""
	var runs: int = mini(ground_kinds.size(), ground_face_ends.size())
	for k: int in runs:
		if face < ground_face_ends[k]:
			return ground_kinds[k]
	return &""
