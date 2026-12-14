## A `PieceTable` a test fills by hand (place pipeline story 068): a set count of pieces and far
## forms, and boxes in order, each answering one piece; a point in no box answers -1, and a piece
## past the count has no cell or room. Like the real table it is refilled, never replaced, and
## `piece_at` allocates nothing.
##
## Example:
## [codeblock]
## var table: FakePieceTable = FakePieceTable.new()
## table.hold(3, 0)
## table.add_box(AABB(Vector3.ZERO, Vector3(4, 4, 4)), 2)
## table.piece_at(Vector3(1, 1, 1))   # 2
## [/codeblock]
class_name FakePieceTable
extends PieceTable

var _count: int = 0
var _far: int = 0
var _boxes: Array[AABB] = []
var _box_pieces: PackedInt32Array = PackedInt32Array()


## Holds a place of `pieces` pieces and `far_forms` far forms, with no boxes.
func hold(pieces: int, far_forms: int) -> void:
	_count = pieces
	_far = far_forms
	_boxes.clear()
	_box_pieces.clear()


## Adds `box`, answering `piece` for a point in it; the first box added wins.
func add_box(box: AABB, piece: int) -> void:
	_boxes.append(box)
	_box_pieces.append(piece)


## Holds nothing, whatever `manifest` is: a fake is filled by `hold` and `add_box`.
func refill(_manifest: PlaceManifest) -> void:
	hold(0, 0)


## The piece of the first box holding `point`, or -1.
func piece_at(point: Vector3) -> int:
	for b: int in _boxes.size():
		if _boxes[b].has_point(point):
			return _box_pieces[b]
	return -1


## The count `hold` set.
func piece_count() -> int:
	return _count


## The far forms `hold` set.
func far_form_count() -> int:
	return _far


## -1: the fake has no cells.
func cell_of_piece(_piece: int) -> int:
	return -1


## -1: the fake has no rooms.
func room_of_piece(_piece: int) -> int:
	return -1
