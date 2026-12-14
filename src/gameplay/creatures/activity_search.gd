## A Dijkstra over a size class's route graph reversed (creature to party), open edges only, that
## may stop after any piece and go on in a later frame (ADR-0020 Decision 6 step 1 and amendment
## 2026-12-14 (b): the recompute is a job of at most `activity_settle_max` pieces a frame; story
## 107). `CreatureActivity` holds two: the job's, and the cry's across a floor (story 105), so a cry
## searched in the middle of a job never touches the job's heap or costs.
##
## A round holds one search a class, each begun in turn: every cost written in a round carries the
## round's stamp, so a cost read is valid only for the round under way or just ended, and nothing
## is cleared between rounds (no pass over every piece). The pieces settled in the round are kept
## in the order settled, with their class, for the job's listing. Gates are read as they stand in
## the frame each piece is settled. Allocates nothing once its arrays have held their largest size.
## Design: design/gdd/creature-behaviour.md rules 3 and 40.
##
## Example (the job, one frame's slice):
## [codeblock]
## search.new_round()
## search.begin(nav_class, party_piece, knobs.route_reach_max)
## var settled: int = search.settle(knobs.activity_settle_max)
## var done: bool = search.is_done()
## [/codeblock]
class_name ActivitySearch
extends RefCounted

var _place: ActivityPlace
var _pieces: int = 0
var _classes: int = 0
# Per class and piece, at `nav_class * _pieces + piece`: the path cost and the round that wrote it.
var _cost: PackedFloat32Array = PackedFloat32Array()
var _cost_stamp: PackedInt32Array = PackedInt32Array()
var _stamp: int = 0
var _heap_piece: PackedInt32Array = PackedInt32Array()
var _heap_cost: PackedFloat32Array = PackedFloat32Array()
var _heap_count: int = 0
var _edge_from: PackedInt32Array = PackedInt32Array()
var _edge_cost: PackedFloat32Array = PackedFloat32Array()
var _edge_gate: PackedInt32Array = PackedInt32Array()
# The search under way: its class, the base of its costs and its bound in metres.
var _class: int = -1
var _base: int = 0
var _bound: float = 0.0
# The pieces settled this round, in order, with their class.
var _settled_piece: PackedInt32Array = PackedInt32Array()
var _settled_class: PackedInt32Array = PackedInt32Array()
var _settled_count: int = 0


## `place`: the held place whose route graphs and gates the searches read.
func _init(place: ActivityPlace) -> void:
	_place = place


## Sizes the costs to `classes` size classes over `pieces` pieces. A change of the piece count
## makes every cost stale; more classes keep the costs already written.
func size_to(classes: int, pieces: int) -> void:
	pieces = maxi(pieces, 0)
	if pieces != _pieces:
		_pieces = pieces
		_classes = classes
		_cost.resize(_classes * _pieces)
		_cost_stamp.resize(_classes * _pieces)
		_cost_stamp.fill(0)
		_heap_count = 0
		_class = -1
		return
	if classes > _classes:
		_classes = classes
		_cost.resize(_classes * _pieces)
		_cost_stamp.resize(_classes * _pieces)


## Begins a round: every cost of the last round is stale from here, and no piece is settled.
func new_round() -> void:
	_stamp += 1
	_settled_count = 0
	_heap_count = 0
	_class = -1


## Begins class `nav_class`'s search in this round from `start`, no piece past `bound` metres of
## path. Nothing to settle when `start` or the class is outside the place.
func begin(nav_class: int, start: int, bound: float) -> void:
	_heap_count = 0
	_class = nav_class
	_bound = bound
	if nav_class < 0 or nav_class >= _classes or start < 0 or start >= _pieces:
		_class = -1
		return
	_base = nav_class * _pieces
	_cost[_base + start] = 0.0
	_cost_stamp[_base + start] = _stamp
	_push(start, 0.0)


## Settles at most `most` pieces of the search begun last and returns how many it settled. Each
## settled piece is kept, with its class, for `settled_piece_at`.
func settle(most: int) -> int:
	var settled: int = 0
	while _heap_count > 0 and settled < most:
		var piece: int = _heap_piece[0]
		var cost: float = _heap_cost[0]
		_pop()
		if cost > _cost[_base + piece]:
			continue
		settled += 1
		_keep(piece)
		var edges: int = _place.edges_into(_class, piece, _edge_from, _edge_cost, _edge_gate)
		for index: int in edges:
			var gate: int = _edge_gate[index]
			if gate != ActivityPlace.NO_GATE and not _place.gate_open(gate):
				continue
			var next: int = _edge_from[index]
			var next_cost: float = cost + _edge_cost[index]
			if next < 0 or next >= _pieces or next_cost > _bound:
				continue
			if _cost_stamp[_base + next] == _stamp and next_cost >= _cost[_base + next]:
				continue
			_cost[_base + next] = next_cost
			_cost_stamp[_base + next] = _stamp
			_push(next, next_cost)
	return settled


## True when the search begun last has nothing left to settle.
func is_done() -> bool:
	return _heap_count == 0


## The metres of path from `piece` to the start in `nav_class`'s search of this round, or
## `ActivityRules.NO_ROUTE` when the round has not reached it.
func cost_of(nav_class: int, piece: int) -> float:
	if nav_class < 0 or nav_class >= _classes or piece < 0 or piece >= _pieces:
		return ActivityRules.NO_ROUTE
	var at: int = nav_class * _pieces + piece
	return _cost[at] if _cost_stamp[at] == _stamp else ActivityRules.NO_ROUTE


## Pieces settled this round, every class together.
func settled_count() -> int:
	return _settled_count


## The `index`th piece settled this round.
func settled_piece_at(index: int) -> int:
	return _settled_piece[index]


## The class of the `index`th piece settled this round.
func settled_class_at(index: int) -> int:
	return _settled_class[index]


func _keep(piece: int) -> void:
	if _settled_count == _settled_piece.size():
		_settled_piece.resize(_settled_count + 16)
		_settled_class.resize(_settled_count + 16)
	_settled_piece[_settled_count] = piece
	_settled_class[_settled_count] = _class
	_settled_count += 1


# The min-heap on cost (ties by piece, so the same on every run); grows only.
func _push(piece: int, cost: float) -> void:
	if _heap_count == _heap_piece.size():
		_heap_piece.resize(_heap_count + 16)
		_heap_cost.resize(_heap_count + 16)
	var at: int = _heap_count
	_heap_count += 1
	while at > 0:
		var parent: int = (at - 1) >> 1
		if not _lighter(piece, cost, _heap_piece[parent], _heap_cost[parent]):
			break
		_heap_piece[at] = _heap_piece[parent]
		_heap_cost[at] = _heap_cost[parent]
		at = parent
	_heap_piece[at] = piece
	_heap_cost[at] = cost


func _pop() -> void:
	_heap_count -= 1
	if _heap_count == 0:
		return
	var piece: int = _heap_piece[_heap_count]
	var cost: float = _heap_cost[_heap_count]
	var at: int = 0
	while true:
		var child: int = 2 * at + 1
		if child >= _heap_count:
			break
		if child + 1 < _heap_count and _lighter(_heap_piece[child + 1], _heap_cost[child + 1],
				_heap_piece[child], _heap_cost[child]):
			child += 1
		if not _lighter(_heap_piece[child], _heap_cost[child], piece, cost):
			break
		_heap_piece[at] = _heap_piece[child]
		_heap_cost[at] = _heap_cost[child]
		at = child
	_heap_piece[at] = piece
	_heap_cost[at] = cost


static func _lighter(piece_a: int, cost_a: float, piece_b: int, cost_b: float) -> bool:
	if cost_a != cost_b:
		return cost_a < cost_b
	return piece_a < piece_b
