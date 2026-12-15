## The read-only view of the held place's pieces (ADR-0020 Decision 1 and Key Interfaces; place
## pipeline story 068). A piece is one room's share of one cell, numbered by the bake in the
## manifest's `pieces` and `piece_lookup`. Made once at Boot stage 7 with the ledger and refilled for
## every place, never replaced (ADR-0008), so a holder keeps one object for the whole game.
##
## `piece_at(point)` is the cell whose square holds `point` in plan (`Rect2.has_point`: left and top
## edges in) and `RoomAt.in_cell` there (ADR-0002 Decision 12), mapped to the piece by the cell's run
## of pieces. It allocates nothing. Refilling allocates: call `refill` inside a place task only.
## Main thread only. Readers hold it as its read-only base, `PieceView` (story 076).
##
## The visibility table (story 021) is the manifest's `seen_bits`: one row a piece of
## `row_byte_count()` bytes, piece `p` bit `p & 7` of byte `p >> 3`, far form `i` bit `pieces + i`.
## `sees`, `sees_far`, `row_of` and `row_byte_count` allocate nothing. With no table, or one of the
## wrong size (an older manifest), every valid piece sees every valid piece and far form, so nothing
## is hidden that the table cannot prove hidden (story 021 lead ruling 8); an invalid one sees nothing.
## The route graph (story 069): `edges_from` and `edges_into` read one size class's graph (the
## manifest's `route_classes`, in `nav_classes` order and then the party's rule-25 class), return a
## count and grow their output arrays only when too short, so they allocate nothing after the first
## call; `gate_part_id` names a gate's part. The far forms (story 070) add their queries here; until
## the manifest carries far forms `far_form_count()` is 0.
##
## Usage:
## [codeblock]
## var table: PieceTable = PieceTable.new()   # Boot stage 7
## table.refill(manifest)                     # a place is held
## var piece: int = table.piece_at(feet)      # -1: keep the last piece
## table.refill(null)                         # the place is freed
## [/codeblock]
class_name PieceTable
extends PieceView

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
# The manifest's `seen_bits`; empty with none.
var _seen: PackedByteArray = PackedByteArray()
# Rises by one with every `refill` (story 022).
var _fill_serial: int = 0
# The manifest's route graphs, one a size class, and its gates' parts (story 069).
var _routes: Array[RouteGraph] = []
var _gate_parts: Array[StringName] = []


## Holds `manifest`'s pieces, replacing the last place's; null holds none. The same object
## answers for the new place. Allocates.
func refill(manifest: PlaceManifest) -> void:
	_fill_serial += 1
	_pieces = PackedInt32Array()
	_lookup = PackedInt32Array()
	_rooms.clear()
	_squares.clear()
	_cell_of.clear()
	_cell_size = 0.0
	_far_forms = 0
	_seen = PackedByteArray()
	_routes.clear()
	_gate_parts.clear()
	if manifest == null:
		return
	_routes = manifest.route_classes.duplicate()
	_gate_parts = manifest.gate_parts.duplicate()
	_pieces = manifest.pieces.duplicate()
	_seen = manifest.seen_bits.duplicate()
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


## A count that rises by one with every `refill`, null or not. Allocates nothing.
func fill_serial() -> int:
	return _fill_serial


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


## The bytes of one row of the visibility table: `ceil((piece_count() + far_form_count()) / 8)`;
## 0 with no place held. Allocates nothing.
func row_byte_count() -> int:
	return (piece_count() + far_form_count() + 7) >> 3


## True when piece `b` may be seen from anywhere in piece `a`. True for any two valid pieces when the
## place has no table or one of the wrong size (lead ruling 8); false when either is not a piece.
## Allocates nothing.
func sees(a: int, b: int) -> bool:
	if not has_piece(a) or not has_piece(b):
		return false
	if not _has_table():
		return true
	return (_seen[a * row_byte_count() + (b >> 3)] & (1 << (b & 7))) != 0


## True when far form `i` may be seen from anywhere in piece `a`. True for a valid piece and far form
## when the place has no table or one of the wrong size (lead ruling 8); false when either is not
## one. Allocates nothing.
func sees_far(a: int, i: int) -> bool:
	if not has_piece(a) or i < 0 or i >= far_form_count():
		return false
	if not _has_table():
		return true
	var bit: int = piece_count() + i
	return (_seen[a * row_byte_count() + (bit >> 3)] & (1 << (bit & 7))) != 0


## Copies piece `a`'s row into `into`, which must be `row_byte_count()` bytes and not shared with
## another array (a shared one is copied on write, which allocates). With no table, or one of the
## wrong size, the row has every piece's and far form's bit set and none past them (lead ruling 8).
## Returns false, leaving `into` as it was, when `a` is not a piece or `into` is not one row long.
## Allocates nothing.
func row_of(a: int, into: PackedByteArray) -> bool:
	var row: int = row_byte_count()
	if not has_piece(a) or into.size() != row:
		return false
	if _has_table():
		var from: int = a * row
		for k: int in row:
			into[k] = _seen[from + k]
		return true
	var bits: int = piece_count() + far_form_count()
	for k: int in row:
		into[k] = 0xFF if (k + 1) * 8 <= bits else (1 << (bits - k * 8)) - 1
	return true


## How many size classes have a route graph in the held place; 0 with none held or none baked.
func route_class_count() -> int:
	return _routes.size()


## The route edges of size class `nav_class` leaving `piece`: fills the first `count` entries of
## `to_out` (the piece reached), `cost_out` (metres of path) and `gate_out` (a gate index for
## `gate_part_id`, or -1), growing them only when too short, and returns `count`; 0 for a class or
## piece the held place lacks. Allocates nothing once the arrays have held a piece's most edges.
func edges_from(nav_class: int, piece: int, to_out: PackedInt32Array, cost_out: PackedFloat32Array,
		gate_out: PackedInt32Array) -> int:
	if nav_class < 0 or nav_class >= _routes.size() or _routes[nav_class] == null:
		return 0
	return _routes[nav_class].edges_from(piece, to_out, cost_out, gate_out)


## The route edges of size class `nav_class` arriving at `piece` (the graph reversed, creature to
## party; story 069 lead ruling): fills `from_out` (the piece each edge leaves), `cost_out` and
## `gate_out` as `edges_from` does and returns the count. Allocates nothing after the first call.
func edges_into(nav_class: int, piece: int, from_out: PackedInt32Array, cost_out: PackedFloat32Array,
		gate_out: PackedInt32Array) -> int:
	if nav_class < 0 or nav_class >= _routes.size() or _routes[nav_class] == null:
		return 0
	return _routes[nav_class].edges_into(piece, from_out, cost_out, gate_out)


## The part id of gate `gate` (an edge's gate index), for `RouteGates.is_open`; `&""` for no such
## gate.
func gate_part_id(gate: int) -> StringName:
	return _gate_parts[gate] if gate >= 0 and gate < _gate_parts.size() else &""


# True when the held table is one row a piece.
func _has_table() -> bool:
	var row: int = row_byte_count()
	return row > 0 and _seen.size() == piece_count() * row


func _key(plan: Vector2) -> Vector2i:
	return Vector2i(floori(plan.x / _cell_size), floori(plan.y / _cell_size))
