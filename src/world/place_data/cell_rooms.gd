## The rooms within one cell (ADR-0001 Decision 12, room extents per cell), read by the game's
## `room_at()`. A cell inside one room holds only `single_room`; a shared cell holds the room boxes
## clipped to its square and an index of columns listing the boxes that touch each column.
##
## Example: the boxes touching column k are
## `column_boxes.slice(column_starts[k], column_starts[k + 1])`.
class_name CellRooms
extends Resource

## The one room the cell lies in, or -1 when rooms share the cell.
@export var single_room: int = -1
## The room boxes clipped to the cell's square.
@export var boxes: Array[AABB] = []
## The room number of each box in `boxes`.
@export var box_rooms: PackedInt32Array = PackedInt32Array()
## Where each column's run in `column_boxes` starts, one entry a column and one past the last.
@export var column_starts: PackedInt32Array = PackedInt32Array()
## Indices into `boxes`, column by column.
@export var column_boxes: PackedInt32Array = PackedInt32Array()
## The x and z of the columns' first corner.
@export var column_origin: Vector2 = Vector2.ZERO
## How many columns along x and z.
@export var column_count: Vector2i = Vector2i.ZERO
