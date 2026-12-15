## One size class's route graph, as the bake writes it in the manifest (ADR-0020 Decision 6 and Key
## Interfaces; place pipeline story 069). Nodes are pieces; an edge runs from piece A to piece B when
## the class can walk from A into B, with the metres of that walk and, when a part's swept volume
## crosses the way, that part's gate. Build output: never edited by hand (ADR-0001 Decision 10).
##
## **The arrays.** CSR, edges leaving each piece: piece `p`'s edges are `offsets[p]` to
## `offsets[p + 1]` of `to` (the piece reached), `cost` (metres of path) and `gate` (one byte an
## edge: 0 for none, else the gate index plus 1, a gate index naming `PlaceManifest.gate_parts`).
## Edges leave a piece in order of the piece reached, then the gate. **Reversed** (story 069 lead
## ruling, from creature-behaviour story 102): `into_offsets` and `into_edge` list, for each piece,
## the edges arriving at it as indices into the arrays above, in order of the piece they leave, so a
## one-way route is never read both ways and the reversed read keeps one copy of each cost and gate.
##
## Both reads (`edges_from`, `edges_into`) return a count and grow their output arrays only when
## they are too short, so a reader that keeps its arrays allocates nothing after its first call.
##
## Example:
## [codeblock]
## var count: int = graph.edges_into(piece, from_out, cost_out, gate_out)
## for i: int in count:
##     if gate_out[i] < 0 or gates.is_open(manifest.gate_parts[gate_out[i]]): pass
## [/codeblock]
class_name RouteGraph
extends Resource

## No gate on an edge, as `edges_from` and `edges_into` give it.
const NO_GATE: int = -1
## The most gates a place may have: a gate is one byte an edge, 0 meaning none.
const GATES_MAX: int = 255

## The size class's name (a `NavClass.name`, or `&"rule_25"` for the party's class).
@export var nav_class: StringName = &""
## Per piece, the first of its edges; one more entry than pieces, the last the edge count.
@export var offsets: PackedInt32Array = PackedInt32Array()
## Per edge, the piece it reaches.
@export var to: PackedInt32Array = PackedInt32Array()
## Per edge, its metres of path.
@export var cost: PackedFloat32Array = PackedFloat32Array()
## Per edge, 0 for no gate, else the gate index plus 1.
@export var gate: PackedByteArray = PackedByteArray()
## Per piece, the first of the edges arriving at it in `into_edge`; one more entry than pieces.
@export var into_offsets: PackedInt32Array = PackedInt32Array()
## The edges arriving at each piece, as indices into `to`, `cost` and `gate`.
@export var into_edge: PackedInt32Array = PackedInt32Array()


## Returns a graph of class `class_name_value` over `pieces` pieces from the parallel edge lists
## `from_list`, `to_list`, `cost_list` and `gate_list` (`NO_GATE` for none), in any order. Edges
## are sorted by the piece they leave, then the piece they reach, then the gate, so the same edges
## give the same bytes. An edge naming a piece outside the place, or a gate past `GATES_MAX`, is
## left out.
static func make(class_name_value: StringName, pieces: int, from_list: PackedInt32Array, to_list: PackedInt32Array,
		cost_list: PackedFloat32Array, gate_list: PackedInt32Array) -> RouteGraph:
	var graph: RouteGraph = new()
	graph.nav_class = class_name_value
	var keys: Array[Vector3i] = []
	var kept: PackedFloat32Array = PackedFloat32Array()
	for e: int in from_list.size():
		var a: int = from_list[e]
		var b: int = to_list[e]
		var g: int = gate_list[e]
		if a < 0 or a >= pieces or b < 0 or b >= pieces or g < NO_GATE or g >= GATES_MAX:
			continue
		keys.append(Vector3i(a, b, g))
		kept.append(cost_list[e])
	var order: Array[int] = []
	for e: int in keys.size():
		order.append(e)
	order.sort_custom(func(i: int, j: int) -> bool:
		var p: Vector3i = keys[i]
		var q: Vector3i = keys[j]
		if p != q:
			return p.x < q.x or (p.x == q.x and (p.y < q.y or (p.y == q.y and p.z < q.z)))
		return kept[i] < kept[j] or (kept[i] == kept[j] and i < j))
	graph.offsets.resize(pieces + 1)
	graph.offsets.fill(0)
	graph.into_offsets.resize(pieces + 1)
	graph.into_offsets.fill(0)
	for i: int in order:
		graph.to.append(keys[i].y)
		graph.cost.append(kept[i])
		graph.gate.append(keys[i].z + 1)
		graph.offsets[keys[i].x + 1] += 1
		graph.into_offsets[keys[i].y + 1] += 1
	for p: int in pieces:
		graph.offsets[p + 1] += graph.offsets[p]
		graph.into_offsets[p + 1] += graph.into_offsets[p]
	var fill: PackedInt32Array = graph.into_offsets.duplicate()
	graph.into_edge.resize(order.size())
	for e: int in order.size():
		var b: int = graph.to[e]
		graph.into_edge[fill[b]] = e
		fill[b] += 1
	return graph


## How many pieces the graph covers.
func piece_count() -> int:
	return maxi(offsets.size() - 1, 0)


## How many edges the graph has.
func edge_count() -> int:
	return to.size()


## The bytes of the graph's arrays: what the report gives and the budget counts.
func byte_count() -> int:
	return (offsets.size() + to.size() + into_offsets.size() + into_edge.size()) * 4 + cost.size() * 4 + gate.size()


## The bytes of the forward graph alone (`offsets`, `to`, `cost`, `gate`).
func forward_byte_count() -> int:
	return (offsets.size() + to.size() + cost.size()) * 4 + gate.size()


## The edges leaving `piece`: fills the first `count` entries of `to_out` (the piece reached),
## `cost_out` (metres) and `gate_out` (gate index, or `NO_GATE`), growing them only when too
## short, and returns `count`; 0 for a piece outside the graph. Allocates nothing once the arrays
## have held the most edges a piece has.
func edges_from(piece: int, to_out: PackedInt32Array, cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int:
	if piece < 0 or piece >= piece_count():
		return 0
	var first: int = offsets[piece]
	var count: int = offsets[piece + 1] - first
	_grow(count, to_out, cost_out, gate_out)
	for i: int in count:
		to_out[i] = to[first + i]
		cost_out[i] = cost[first + i]
		gate_out[i] = gate[first + i] - 1
	return count


## The edges arriving at `piece` (the graph reversed): fills the first `count` entries of
## `from_out` (the piece each edge leaves), `cost_out` and `gate_out` as `edges_from` does, and
## returns `count`. Allocates nothing once the arrays have held the most edges a piece has.
func edges_into(piece: int, from_out: PackedInt32Array, cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> int:
	if piece < 0 or piece >= piece_count():
		return 0
	var first: int = into_offsets[piece]
	var count: int = into_offsets[piece + 1] - first
	_grow(count, from_out, cost_out, gate_out)
	for i: int in count:
		var e: int = into_edge[first + i]
		from_out[i] = offsets.bsearch(e, false) - 1
		cost_out[i] = cost[e]
		gate_out[i] = gate[e] - 1
	return count


static func _grow(count: int, a: PackedInt32Array, b: PackedFloat32Array, c: PackedInt32Array) -> void:
	if a.size() < count:
		a.resize(count)
	if b.size() < count:
		b.resize(count)
	if c.size() < count:
		c.resize(count)
