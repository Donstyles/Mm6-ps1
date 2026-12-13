## Test double for `PlaceRenderView` (ADR-0008 Key Interfaces): no place held, or rooms given as
## boxes. `room_at` answers the first box holding the point, else -1.
class_name FakePlaceRenderView
extends PlaceRenderView

## Room boxes, checked in order; `rooms[i]` is the room number of `boxes[i]`.
var boxes: Array[AABB] = []
var rooms: Array[int] = []
## The manifest `manifest()` answers; null holds no place.
var held_manifest: PlaceManifest = null
## The suns `suns()` answers; a test sets none, one or two.
var held_suns: Array[DirectionalLight3D] = []
## Door ids that are shut: `door_shut(id)` answers true for a key set to true.
var shut_doors: Dictionary = {}


## Adds a room box.
func add_room(room: int, box: AABB) -> void:
	boxes.append(box)
	rooms.append(room)


## The first box's room holding `point`, or -1.
func room_at(point: Vector3) -> int:
	for i: int in boxes.size():
		if boxes[i].has_point(point):
			return rooms[i]
	return -1


## The held manifest, or null.
func manifest() -> PlaceManifest:
	return held_manifest


## The held suns.
func suns() -> Array[DirectionalLight3D]:
	return held_suns


## True when `door` is a shut door.
func door_shut(door: String) -> bool:
	return shut_doors.get(door, false)
