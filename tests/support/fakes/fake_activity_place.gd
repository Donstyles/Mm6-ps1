## Test double for `ActivityPlace` (creature behaviour story 102): a place of numbered pieces, each
## one or more boxes, with route edges a size class set by hand, visibility rows set by hand and
## gates opened and closed by hand, with `RouteGates`' serial (story 103: it rises by one on every
## open or close and never otherwise, as place pipeline story 069's `FakeRouteGates`). No file, no
## engine call. Counts the searches, gate reads and serial reads it answered.
##
## Example:
## [codeblock]
## var place: FakeActivityPlace = FakeActivityPlace.new(2)
## place.add_box(0, AABB(Vector3(-5, 10, -5), Vector3(10, 4, 10)))
## place.join(0, 0, 1, 40.0)
## [/codeblock]
class_name FakeActivityPlace
extends ActivityPlace

## How many times `edges_into` was asked since the last `clear_counts`.
var edge_asks: int = 0
## How many times `row_of` was asked since the last `clear_counts`.
var row_asks: int = 0
## How many times `gate_open` was asked since the last `clear_counts`.
var gate_asks: int = 0
## How many times `gate_serial` was asked since the last `clear_counts`.
var serial_asks: int = 0
## While `logging`, `row_of` appends "row" to it (the activity's recompute, in frame order).
var log: Array[String] = []
## Off by default, so a counting test's place grows nothing.
var logging: bool = false

var _count: int = 0
var _boxes: Array[AABB] = []
var _box_piece: PackedInt32Array = PackedInt32Array()
# One edge an entry of each array: class, from piece, to piece, cost, gate.
var _edge_class: PackedInt32Array = PackedInt32Array()
var _edge_from: PackedInt32Array = PackedInt32Array()
var _edge_to: PackedInt32Array = PackedInt32Array()
var _edge_cost: PackedFloat32Array = PackedFloat32Array()
var _edge_gate: PackedInt32Array = PackedInt32Array()
# Row bits, row-major, `_row_bytes` a row.
var _rows: PackedByteArray = PackedByteArray()
var _row_bytes: int = 0
var _open: Dictionary[int, bool] = {}
var _serial: int = 0
# Edge indices arriving at each (class, piece), keyed `nav_class * piece_count + piece`.
var _into: Dictionary[int, PackedInt32Array] = {}


## A place of `piece_count` pieces, no box, no edge, every piece seeing only itself.
func _init(piece_count: int) -> void:
	_count = piece_count
	_row_bytes = (piece_count + 7) / 8
	_rows.resize(_row_bytes * piece_count)
	for piece: int in piece_count:
		see(piece, piece)


## Adds `box` to `piece`; `piece_at` gives the first box holding the point.
func add_box(piece: int, box: AABB) -> void:
	_boxes.append(box)
	_box_piece.append(piece)


## One route edge of `nav_class` from `from_piece` to `to_piece`; `gate` -1 for none.
func add_edge(nav_class: int, from_piece: int, to_piece: int, cost: float, gate: int = -1) -> void:
	_edge_class.append(nav_class)
	_edge_from.append(from_piece)
	_edge_to.append(to_piece)
	_edge_cost.append(cost)
	_edge_gate.append(gate)
	var key: int = nav_class * _count + to_piece
	var list: PackedInt32Array = _into.get(key, PackedInt32Array())
	list.append(_edge_class.size() - 1)
	_into[key] = list


## A route edge each way between `a` and `b`, as the bake writes one (place pipeline story 069).
func join(nav_class: int, a: int, b: int, cost: float, gate: int = -1) -> void:
	add_edge(nav_class, a, b, cost, gate)
	add_edge(nav_class, b, a, cost, gate)


## Marks `to_piece` as seen from `from_piece` (a grating, an opening).
func see(from_piece: int, to_piece: int) -> void:
	var at: int = from_piece * _row_bytes + (to_piece >> 3)
	_rows[at] = _rows[at] | (1 << (to_piece & 7))


## Opens or closes `gate`. A gate never set is closed. The serial rises by one when the gate's
## way changes, and not when it is set to what it already was.
func set_gate(gate: int, open: bool) -> void:
	if _open.get(gate, false) != open:
		_serial += 1
	_open[gate] = open


## Zeroes `edge_asks`, `row_asks`, `gate_asks` and `serial_asks`.
func clear_counts() -> void:
	edge_asks = 0
	row_asks = 0
	gate_asks = 0
	serial_asks = 0


func piece_at(point: Vector3) -> int:
	for index: int in _boxes.size():
		if _boxes[index].has_point(point):
			return _box_piece[index]
	return -1


func piece_count() -> int:
	return _count


func row_of(from_piece: int, out: PackedByteArray) -> void:
	row_asks += 1
	if logging:
		log.append("row")
	if out.size() != _row_bytes:
		out.resize(_row_bytes)
	for index: int in _row_bytes:
		out[index] = _rows[from_piece * _row_bytes + index]


func edges_into(nav_class: int, piece: int, from_out: PackedInt32Array,
		cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int:
	edge_asks += 1
	var count: int = 0
	var key: int = nav_class * _count + piece
	if not _into.has(key):
		return 0
	for index: int in _into[key]:
		if count == from_out.size():
			from_out.resize(count + 1)
			cost_out.resize(count + 1)
			gate_out.resize(count + 1)
		from_out[count] = _edge_from[index]
		cost_out[count] = _edge_cost[index]
		gate_out[count] = _edge_gate[index]
		count += 1
	return count


func gate_open(gate: int) -> bool:
	gate_asks += 1
	return _open.get(gate, false)


func gate_serial() -> int:
	serial_asks += 1
	return _serial
