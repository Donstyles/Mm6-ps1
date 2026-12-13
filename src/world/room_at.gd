## The game's `room_at(point)` over one cell's rooms (ADR-0001 Decision 12, room extents per cell;
## ADR-0002 Decision 12, "Finding the room a point is in"). The bake runs this same code for its
## room check (place pipeline story 009), so a mover and the floor under it take one room.
##
## A cell inside one room answers that room everywhere. A shared cell looks only at the boxes its
## 8 m column lists, in the order the bake wrote them: other rooms in declared order, the open air
## last, so the first box holding the point gives its room. A point in no box gives -1, and the
## game keeps the mover's last room.
##
## Example: `var room: int = RoomAt.in_cell(cell.rooms, feet)`.
class_name RoomAt
extends RefCounted

## The side of a column of the index, in metres (ADR-0001 Decision 12).
const COLUMN: float = 8.0


## Returns the room number holding `point` in the cell whose rooms are `rooms`, or -1.
static func in_cell(rooms: CellRooms, point: Vector3) -> int:
	if rooms == null:
		return -1
	if rooms.single_room >= 0:
		return rooms.single_room
	if rooms.column_count.x <= 0 or rooms.column_count.y <= 0:
		for b: int in rooms.boxes.size():
			if rooms.boxes[b].has_point(point):
				return rooms.box_rooms[b]
		return -1
	var cx: int = clampi(floori((point.x - rooms.column_origin.x) / COLUMN), 0, rooms.column_count.x - 1)
	var cz: int = clampi(floori((point.z - rooms.column_origin.y) / COLUMN), 0, rooms.column_count.y - 1)
	var column: int = cz * rooms.column_count.x + cx
	for at: int in range(rooms.column_starts[column], rooms.column_starts[column + 1]):
		var b: int = rooms.column_boxes[at]
		if rooms.boxes[b].has_point(point):
			return rooms.box_rooms[b]
	return -1
