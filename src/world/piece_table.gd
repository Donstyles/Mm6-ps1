## The read-only view of the held place's pieces (ADR-0020 Decision 1 and Key Interfaces; place
## pipeline story 068). A piece is one room's share of one cell, numbered by the bake in the
## manifest's `pieces` and `piece_lookup`. Made once at Boot stage 7 with the ledger and refilled for
## every place, never replaced (ADR-0008), so a holder keeps one object for the whole game.
##
## `piece_at(point)` is the cell whose square holds `point` in plan (`Rect2.has_point`: left and top
## edges in) and `RoomAt.in_cell` there (ADR-0002 Decision 12), mapped to the piece by the cell's run
## of pieces. It allocates nothing. Refilling allocates: call `refill` inside a place task only.
## Main thread only.
##
## The visibility table (story 021), the route graph (story 069) and the far forms (story 070) add
## their queries here; until the manifest carries far forms `far_form_count()` is 0.
##
## Usage:
## [codeblock]
## var table: PieceTable = PieceTable.new()   # Boot stage 7
## table.refill(manifest)                     # a place is held
## var piece: int = table.piece_at(feet)      # -1: keep the last piece
## table.refill(null)                         # the place is freed
## [/codeblock]
class_name PieceTable
extends RefCounted

# Two ints a piece (cell index, room index) and each cell's first piece, the manifest's own arrays.
var _pieces: PackedInt32Array = PackedInt32Array()
var _lookup: PackedInt32Array = PackedInt32Array()
# Each cell's rooms, in manifest order; a null cell's entry is null and answers -1.
var _rooms: Array[CellRooms] = []
# Each cell's square, in manifest order.
var _squares: Array[Rect2] = []
# Each cell's grid key (its square's corner over its side) to its index.
var _cell_of: Dictionary[Vector2i, int] = {}
# The side of a cell's square; 0 with no place held.
var _cell_size: float = 0.0
var _far_forms: int = 0


## Holds `manifest`'s pieces, replacing the last place's; null holds none. The same object
## answers for the new place. Allocates.
func refill(manifest: PlaceManifest) -> void:
	_pieces = PackedInt32Array()
	_lookup = PackedInt32Array()
	_rooms.clear()
	_squares.clear()
	_cell_of.clear()
	_cell_size = 0.0
	_far_forms = 0
	if manifest == null:
		return
	_pieces = manifest.pieces.duplicate()
	_lookup = manifest.piece_lookup.duplicate()
	for cell: PlaceCell in manifest.cells:
		_rooms.append(cell.rooms if cell != null else null)
		_squares.append(cell.square if cell != null else Rect2())
		if cell == null or cell.square.size.x <= 0.0:
			continue
		if _cell_size <= 0.0:
			_cell_size = cell.square.size.x
		_cell_of[_key(cell.square.position + cell.square.size * 0.5)] = _squares.size() - 1


## The piece at `point`: its cell and `RoomAt.in_cell` there, mapped by the cell's run of pieces;
## -1 in no room box, outside every cell, in a room with no piece in that cell, or with no place
## held. Allocates nothing.
func piece_at(point: Vector3) -> int:
	if _cell_size <= 0.0:
		return -1
	var cell: int = _cell_of.get(_key(Vector2(point.x, point.z)), -1)
	if cell < 0 or cell >= _lookup.size() or not _squares[cell].has_point(Vector2(point.x, point.z)):
		return -1
	var room: int = RoomAt.in_cell(_rooms[cell], point)
	if room < 0:
		return -1
	var last: int = _lookup[cell + 1] if cell + 1 < _lookup.size() else piece_count()
	for piece: int in range(_lookup[cell], last):
		if _pieces[piece * 2 + 1] == room:
			return piece
	return -1


## How many pieces the held place has; 0 with none held.
func piece_count() -> int:
	return _pieces.size() / 2


## How many far forms the held place has; 0 until the manifest carries them (story 070).
func far_form_count() -> int:
	return _far_forms


## The cell index of `piece`, or -1 when there is no such piece in the held place.
func cell_of_piece(piece: int) -> int:
	return _pieces[piece * 2] if piece >= 0 and piece < piece_count() else -1


## The room number of `piece`, or -1 when there is no such piece in the held place.
func room_of_piece(piece: int) -> int:
	return _pieces[piece * 2 + 1] if piece >= 0 and piece < piece_count() else -1


## True when `piece` is a piece of the held place.
func has_piece(piece: int) -> bool:
	return piece >= 0 and piece < piece_count()


func _key(plan: Vector2) -> Vector2i:
	return Vector2i(floori(plan.x / _cell_size), floori(plan.y / _cell_size))
