## Test double for `PlaceRenderView` (ADR-0008 Key Interfaces): no place held, or rooms given as
## boxes. `room_at` answers the first box holding the point, else -1.
class_name FakePlaceRenderView
extends PlaceRenderView

## Room boxes, checked in order; `rooms[i]` is the room number of `boxes[i]`.
var boxes: Array[AABB] = []
var rooms: Array[int] = []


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
