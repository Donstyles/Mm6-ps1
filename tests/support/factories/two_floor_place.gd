## The two-floor fixture place of creature behaviour story 106 (ADR-0020 Validation 9): two floors
## of `GRID` by `GRID` rooms, `ROOM` metres square, `FLOOR_GAP_Y` metres apart, each room one piece;
## and its placements, spread over both floors. An `ActivityPlace` held in the shapes ADR-0020's Key
## Interfaces give the bake's output: `piece_at` by arithmetic on the cell grid (no search), the
## visibility rows row-major in one byte array, and each size class's route graph reversed in CSR
## arrays (offsets, from, cost, gate). Its gates behave as place pipeline story 069's
## `FakeRouteGates`: closed until set, the serial rising by one on every open or close and never
## otherwise. Hand-built, not baked: place pipeline stories 068 (pieces), 069 (the route graph) and
## 021 (the table) are not yet built, so the bake writes none of these (story 106's Builder notes).
##
## The place, by rule:
## - Piece `floor * GRID * GRID + row * GRID + col`; a room's box runs from `col * ROOM` in x and
##   `row * ROOM` in z, from 1 m under its floor to 4 m over it.
## - Route edges join each room to its four neighbours on its floor, `ROOM` metres of path, both
##   classes; a `LARGE` creature does not pass the narrow doors between columns `NARROW_COL` and
##   `NARROW_COL + 1` on odd rows.
## - The open stair joins the two floors' (0, 0) rooms, `STAIR` metres, `SMALL` only; the gated
##   stair joins their (`GRID - 1`, `GRID - 1`) rooms, `STAIR` metres, both classes, behind gate
##   `STAIR_GATE` (a portcullis, shut until opened).
## - Each room sees every room of its floor in its row and its column (long halls), and the two
##   `GRATING` rooms see each other through a grating in the upper floor.
## - Placement `n` (from 1) stands on floor `(n - 1) % 2`, in room `((n - 1) / 2) % (GRID * GRID)`,
##   at the room's `(n - 1) / (2 * GRID * GRID)`th spot; every fifth is `LARGE`, every seventh an
##   archer with the longer `ARCHER_REACH`.
##
## Example:
## [codeblock]
## var place: TwoFloorPlace = TwoFloorPlace.new(200)
## activity.add_creature(id, number, place.class_of(index), place.reach_of(index),
##         place.radius_of(index), place.height_of(index))
## place.set_gate(TwoFloorPlace.STAIR_GATE, true)
## [/codeblock]
class_name TwoFloorPlace
extends ActivityPlace

## Rooms a side of each floor.
const GRID: int = 8
## A room's side, m; also the route cost between two neighbouring rooms.
const ROOM: float = 8.0
## The floors' heights (lower, upper), m; 10 m apart, far past `floor_gap` (2.5 m).
const LOWER_Y: float = 0.0
const UPPER_Y: float = 10.0
const LOWER: int = 0
const UPPER: int = 1
## A room's box from under its floor to over it, m.
const BOX_BELOW: float = 1.0
const BOX_ABOVE: float = 4.0
## Size classes: a man-sized creature and a large one.
const SMALL: int = 0
const LARGE: int = 1
const CLASSES: int = 2
## The narrow doors a `LARGE` creature cannot pass: between this column and the next, odd rows.
const NARROW_COL: int = 3
## Each stair's metres of path (ADR-0020 Validation 4's stair).
const STAIR: float = 40.0
## The gated stair's gate.
const STAIR_GATE: int = 0
## The grating's room (row, column), on both floors.
const GRATING_ROW: int = 3
const GRATING_COL: int = 4
## Each placement's kind: `sense_reach`, and the archers' longer one, m.
const REACH: float = 20.0
const ARCHER_REACH: float = 40.0
const LARGE_EVERY: int = 5
const ARCHER_EVERY: int = 7
## Body sizes by class, m.
const SMALL_RADIUS: float = 0.4
const SMALL_HEIGHT: float = 1.8
const LARGE_RADIUS: float = 0.9
const LARGE_HEIGHT: float = 2.6
## The spots a room holds, in order, as offsets from its corner, m.
const SPOTS: Array[Vector2] = [Vector2(2.0, 2.0), Vector2(6.0, 6.0), Vector2(2.0, 6.0),
		Vector2(6.0, 2.0)]

var _piece_total: int = 0
var _row_bytes: int = 0
var _seen: PackedByteArray = PackedByteArray()
# Per class, the reversed graph: `_offsets[c][p]` to `_offsets[c][p + 1]` index the edges into `p`.
var _offsets: Array[PackedInt32Array] = []
var _from: Array[PackedInt32Array] = []
var _cost: Array[PackedFloat32Array] = []
var _gate: Array[PackedInt32Array] = []
var _open: PackedByteArray = PackedByteArray()
var _serial: int = 0
var _feet: PackedVector3Array = PackedVector3Array()
var _class: PackedInt32Array = PackedInt32Array()
var _reach: PackedFloat32Array = PackedFloat32Array()


## The place with `placements` placements (at most `2 * GRID * GRID * SPOTS.size()`).
func _init(placements: int) -> void:
	_piece_total = 2 * GRID * GRID
	_row_bytes = (_piece_total + 7) / 8
	_seen.resize(_row_bytes * _piece_total)
	_open.resize(STAIR_GATE + 1)
	_build_rows()
	_build_graphs()
	for index: int in placements:
		var floor_index: int = index % 2
		var slot: int = index / 2
		var room: int = slot % (GRID * GRID)
		var spot: Vector2 = SPOTS[slot / (GRID * GRID)]
		var row: int = room / GRID
		var col: int = room % GRID
		_feet.append(Vector3(float(col) * ROOM + spot.x, _floor_y(floor_index),
				float(row) * ROOM + spot.y))
		_class.append(LARGE if index % LARGE_EVERY == LARGE_EVERY - 1 else SMALL)
		_reach.append(ARCHER_REACH if index % ARCHER_EVERY == ARCHER_EVERY - 1 else REACH)


## The piece of room (`row`, `col`) on `floor_index` (`LOWER` or `UPPER`).
static func piece_of_room(floor_index: int, row: int, col: int) -> int:
	return floor_index * GRID * GRID + row * GRID + col


## The middle of room (`row`, `col`)'s floor on `floor_index`.
static func room_middle(floor_index: int, row: int, col: int) -> Vector3:
	return Vector3((float(col) + 0.5) * ROOM, _floor_y(floor_index), (float(row) + 0.5) * ROOM)


## The floor a piece is on.
static func floor_of_piece(piece: int) -> int:
	return piece / (GRID * GRID)


## A box holding the whole place, for listing every body in it.
static func whole_box() -> AABB:
	var side: float = float(GRID) * ROOM
	return AABB(Vector3(0.0, LOWER_Y - BOX_BELOW, 0.0),
			Vector3(side, UPPER_Y + BOX_ABOVE - LOWER_Y + BOX_BELOW, side))


## How many placements the place holds.
func placement_count() -> int:
	return _feet.size()


## Placement `index`'s feet (from 0; its placement number is `index + 1`).
func feet_of_placement(index: int) -> Vector3:
	return _feet[index]


## Placement `index`'s size class.
func class_of(index: int) -> int:
	return _class[index]


## Placement `index`'s kind's `sense_reach`.
func reach_of(index: int) -> float:
	return _reach[index]


## Placement `index`'s body radius.
func radius_of(index: int) -> float:
	return LARGE_RADIUS if _class[index] == LARGE else SMALL_RADIUS


## Placement `index`'s body height.
func height_of(index: int) -> float:
	return LARGE_HEIGHT if _class[index] == LARGE else SMALL_HEIGHT


## Opens or closes `gate`, as the parts' owner through `RouteGates`; the serial rises only when
## the gate's way changes.
func set_gate(gate: int, open: bool) -> void:
	var value: int = 1 if open else 0
	if _open[gate] != value:
		_serial += 1
	_open[gate] = value


func piece_at(point: Vector3) -> int:
	var floor_index: int = -1
	if point.y >= LOWER_Y - BOX_BELOW and point.y < LOWER_Y + BOX_ABOVE:
		floor_index = LOWER
	elif point.y >= UPPER_Y - BOX_BELOW and point.y < UPPER_Y + BOX_ABOVE:
		floor_index = UPPER
	if floor_index < 0 or point.x < 0.0 or point.z < 0.0:
		return -1
	var col: int = int(point.x / ROOM)
	var row: int = int(point.z / ROOM)
	if col >= GRID or row >= GRID:
		return -1
	return piece_of_room(floor_index, row, col)


func piece_count() -> int:
	return _piece_total


func row_of(from_piece: int, out: PackedByteArray) -> void:
	if out.size() != _row_bytes:
		out.resize(_row_bytes)
	var base: int = from_piece * _row_bytes
	for index: int in _row_bytes:
		out[index] = _seen[base + index]


func edges_into(nav_class: int, piece: int, from_out: PackedInt32Array,
		cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int:
	if nav_class < 0 or nav_class >= CLASSES or piece < 0 or piece >= _piece_total:
		return 0
	var offsets: PackedInt32Array = _offsets[nav_class]
	var first: int = offsets[piece]
	var count: int = offsets[piece + 1] - first
	if from_out.size() < count:
		from_out.resize(count)
		cost_out.resize(count)
		gate_out.resize(count)
	var from: PackedInt32Array = _from[nav_class]
	var cost: PackedFloat32Array = _cost[nav_class]
	var gate: PackedInt32Array = _gate[nav_class]
	for index: int in count:
		from_out[index] = from[first + index]
		cost_out[index] = cost[first + index]
		gate_out[index] = gate[first + index]
	return count


func gate_open(gate: int) -> bool:
	return gate >= 0 and gate < _open.size() and _open[gate] == 1


func gate_serial() -> int:
	return _serial


static func _floor_y(floor_index: int) -> float:
	return UPPER_Y if floor_index == UPPER else LOWER_Y


func _see(from_piece: int, to_piece: int) -> void:
	var at: int = from_piece * _row_bytes + (to_piece >> 3)
	_seen[at] = _seen[at] | (1 << (to_piece & 7))


func _build_rows() -> void:
	for floor_index: int in 2:
		for row: int in GRID:
			for col: int in GRID:
				var piece: int = piece_of_room(floor_index, row, col)
				for other: int in GRID:
					_see(piece, piece_of_room(floor_index, row, other))
					_see(piece, piece_of_room(floor_index, other, col))
	var upper: int = piece_of_room(UPPER, GRATING_ROW, GRATING_COL)
	var lower: int = piece_of_room(LOWER, GRATING_ROW, GRATING_COL)
	_see(upper, lower)
	_see(lower, upper)


# Every edge of both classes, each way, then bucketed by the piece it arrives at (the reversed
# graph, creature to party, as the activity step reads it).
func _build_graphs() -> void:
	for nav_class: int in CLASSES:
		var to: PackedInt32Array = PackedInt32Array()
		var from: PackedInt32Array = PackedInt32Array()
		var cost: PackedFloat32Array = PackedFloat32Array()
		var gate: PackedInt32Array = PackedInt32Array()
		for floor_index: int in 2:
			for row: int in GRID:
				for col: int in GRID:
					var piece: int = piece_of_room(floor_index, row, col)
					if col + 1 < GRID and not (nav_class == LARGE and col == NARROW_COL and row % 2 == 1):
						_join(to, from, cost, gate, piece, piece_of_room(floor_index, row, col + 1),
								ROOM, NO_GATE)
					if row + 1 < GRID:
						_join(to, from, cost, gate, piece, piece_of_room(floor_index, row + 1, col),
								ROOM, NO_GATE)
		if nav_class == SMALL:
			_join(to, from, cost, gate, piece_of_room(UPPER, 0, 0), piece_of_room(LOWER, 0, 0),
					STAIR, NO_GATE)
		_join(to, from, cost, gate, piece_of_room(UPPER, GRID - 1, GRID - 1),
				piece_of_room(LOWER, GRID - 1, GRID - 1), STAIR, STAIR_GATE)
		var offsets: PackedInt32Array = PackedInt32Array()
		offsets.resize(_piece_total + 1)
		for edge: int in to.size():
			offsets[to[edge] + 1] += 1
		for piece: int in _piece_total:
			offsets[piece + 1] += offsets[piece]
		var fill: PackedInt32Array = offsets.duplicate()
		var sorted_from: PackedInt32Array = PackedInt32Array()
		var sorted_cost: PackedFloat32Array = PackedFloat32Array()
		var sorted_gate: PackedInt32Array = PackedInt32Array()
		sorted_from.resize(to.size())
		sorted_cost.resize(to.size())
		sorted_gate.resize(to.size())
		for edge: int in to.size():
			var at: int = fill[to[edge]]
			fill[to[edge]] = at + 1
			sorted_from[at] = from[edge]
			sorted_cost[at] = cost[edge]
			sorted_gate[at] = gate[edge]
		_offsets.append(offsets)
		_from.append(sorted_from)
		_cost.append(sorted_cost)
		_gate.append(sorted_gate)


static func _join(to: PackedInt32Array, from: PackedInt32Array, cost: PackedFloat32Array,
		gate: PackedInt32Array, a: int, b: int, metres: float, gate_id: int) -> void:
	to.append(b)
	from.append(a)
	cost.append(metres)
	gate.append(gate_id)
	to.append(a)
	from.append(b)
	cost.append(metres)
	gate.append(gate_id)
