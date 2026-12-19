## The route graph of each size class (ADR-0020 Decision 6; ADR-0010 Decision 12; place pipeline
## story 069): nodes are pieces, edges the ways a class can walk from one piece into another, gated
## where a part's swept volume crosses the way. Pure: meshes, parts, joins and a piece lookup in;
## `RouteGraph`s, the gates' parts and report lines out. Story 020's `PlaceRouteGraph` (layers and
## joins over the rule-25 mesh's areas) is a different graph and stays as it is.
##
## **Shared edges.** Two navigation polygons of a class share an edge when they hold the same two
## corners of one cell's mesh, or when their edges lie on one cell border line from either side
## (ends within `BORDER_ON` of it), overlapping along it by more than `BORDER_OVERLAP`, at heights
## that differ by at most the class's `agent_max_climb`. Each polygon belongs to the
## piece at its centre raised `LIFT` (as the pieces' own samples are); one in no piece is counted
## and left out.
##
## **Edges.** Where a polygon of piece A shares an edge with one of piece B, A and B are joined both
## ways. The shared edges of one pair are grouped by gate: the first part, in the manifest's order,
## whose swept volume (`PlacePart.swept_box`, grown by `GATE_SLACK`) touches the shared edge gates
## it; one edge each way per pair and gate. Its cost is the shortest walk from A's anchor to B's
## anchor over the class's polygons of A and B, crossing only at that group's shared edges: a
## Dijkstra over points on the shared edges (each edge's middle and points `PORTAL_STEP` apart
## either side of it), straight lines inside each convex polygon. A piece's anchor is the
## area-weighted middle of its polygons in plan, in the polygon holding it, else the middle of the
## polygon whose middle is nearest. When no walk joins the anchors (a piece in two islands), the
## walk may also start from any point of A's polygons and end at any point of B's, the straight way
## from and to the anchors added (read for drops as every leg is), and the edge is counted.
##
## **A drop is never crossed.** The engine's voxels (0.125 m) round a 0.45 m riser to a climbable
## 0.375 m, and its polygons then run over the riser. So every leg of the walk is read on the
## walkable collision faces handed to `build`, every `DROP_STEP` along it (the face nearest the
## leg's height): two readings differing by more than `DROP_MAX`, rule 25's `step_height`, block the
## leg. A pair whose every walk is blocked has no edge, so no creature edge crosses a riser the
## rule-25 report lists; those pairs are counted.
##
## **Joins.** A `lift` is an edge each way between its ends' pieces, gated by its part; a `ladder` is
## one while `ladders_traversable` is true (story 069 criterion 4, "lead ruling 7"); both cost the
## straight distance between the ends. `stairs` and `shortcut` add nothing the meshes lack; `drop`
## and `shaft` are never creature edges (ADR-0020 Decision 6); a `far_side_gate`'s way is the walked
## edge its part's swept volume gates.
##
## Example:
## [codeblock]
## var routes := PlaceClassRoutes.new(builder.parts(), joins, knobs.ladders_traversable)
## routes.build(names, climbs, class_meshes, knobs.cell_size, piece_table)
## manifest.route_classes = routes.graphs
## [/codeblock]
class_name PlaceClassRoutes
extends RefCounted

## How far above a polygon's middle its piece is looked up (`PlaceRule25Report.LIFT`, the height
## the pieces' own samples take).
const LIFT: float = 0.05
## Two edges on one cell border line count as shared when their ends lie within `BORDER_ON` of the
## line and they overlap along it by more than `BORDER_OVERLAP` (story 020's figures).
const BORDER_ON: float = 0.01
const BORDER_OVERLAP: float = 0.05
## The spacing of the walk's points along a shared edge, in metres.
const PORTAL_STEP: float = 1.0
## A part's swept volume is grown this much before it is tested against a shared edge, in metres,
## so an edge on the volume's face counts.
const GATE_SLACK: float = 0.05
## Rule 25's `step_height` (`PlaceRule25Report.STEP_HEIGHT`): floor either side of a shared edge
## differing by more than this is a drop, never joined.
const DROP_MAX: float = 0.4
## How far apart a walk's leg is read for drops, in metres: the steepest walkable face (normal y
## 0.5, 1.73 m a metre) rises 0.35 m over it, under `DROP_MAX`.
const DROP_STEP: float = 0.2
## The plan index's square for the walkable faces, in metres. 4.0 until story 058: over the town's
## ground, split to half-metre faces by the sun split, a 4 m square held hundreds of faces a query;
## the square only groups the faces `height_near` reads, so the graphs are the same at any size.
const GROUND_SQUARE: float = 1.0
## Decision 6's walkable ground: a face whose normal's y is above this.
const WALKABLE_Y: float = 0.5
## The party's class's name in the graphs.
const RULE_25: StringName = &"rule_25"

## The class names, in graph order.
var class_names: PackedStringArray = PackedStringArray()
## One graph a class, in `class_names` order.
var graphs: Array[RouteGraph] = []
## The parts whose volume or join gates an edge, in the parts' order; a gate index names one here.
var gate_parts: Array[StringName] = []
## Per class: the edges costed by the straight way (no walk joined the anchors).
var straight_costs: PackedInt32Array = PackedInt32Array()
## Per class: the pairs of pieces left unjoined because every walk crossed a drop.
var drops: PackedInt32Array = PackedInt32Array()
## Per class: the polygons left out as in no piece.
var unplaced: PackedInt32Array = PackedInt32Array()
## The faults; any fails the bake.
var errors: PackedStringArray = PackedStringArray()
## The report's lines.
var lines: PackedStringArray = PackedStringArray()

var _parts: Array[PlacePart] = []
var _joins: Array[JoinInfo] = []
var _ladders: bool = false
var _boxes: Array[AABB] = []
var _ground: Ground = null


## A builder over the place's `parts` (boxes set by the part shapes step), its `joins` and the bake
## knob `ladders`.
func _init(parts: Array[PlacePart], joins: Array[JoinInfo], ladders: bool) -> void:
	_parts = parts
	_joins = joins
	_ladders = ladders
	for part: PlacePart in parts:
		_boxes.append(part.swept_box().grow(GATE_SLACK) if part.local_box.size != Vector3.ZERO else AABB())


## Builds one graph a class: class `k` is named `names[k]`, climbs `climbs[k]` metres and has the
## meshes `class_meshes[k]` (per cell of side `place_cell_size`, a mesh or null). `pieces` gives a
## point's piece and the piece count. `ground_faces` (corners a, b, c a triangle, as
## `PlaceNavBake.ground_faces` gives them) are read for drops; with none, no drop is read.
func build(names: PackedStringArray, climbs: PackedFloat64Array, class_meshes: Array[Dictionary],
		place_cell_size: float, pieces: PieceView, ground_faces: PackedVector3Array = PackedVector3Array()) -> void:
	class_names = names
	_ground = Ground.new(ground_faces)
	var count: int = pieces.piece_count()
	var froms: Array[PackedInt32Array] = []
	var tos: Array[PackedInt32Array] = []
	var costs: Array[PackedFloat32Array] = []
	var gate_of: Array[PackedInt32Array] = []
	var used: Dictionary[int, bool] = {}
	for k: int in names.size():
		var from_list: PackedInt32Array = PackedInt32Array()
		var to_list: PackedInt32Array = PackedInt32Array()
		var cost_list: PackedFloat32Array = PackedFloat32Array()
		var part_list: PackedInt32Array = PackedInt32Array()
		var walked: Walked = Walked.new()
		walked.read(class_meshes[k] if k < class_meshes.size() else {}, place_cell_size, climbs[k], pieces, _ground)
		unplaced.append(walked.unplaced)
		drops.append(walked.drops)
		straight_costs.append(walked.edges(_boxes, from_list, to_list, cost_list, part_list))
		_join_edges(pieces, from_list, to_list, cost_list, part_list)
		for g: int in part_list:
			if g >= 0:
				used[g] = true
		froms.append(from_list)
		tos.append(to_list)
		costs.append(cost_list)
		gate_of.append(part_list)
	var order: Array = used.keys()
	order.sort()
	var index_of: Dictionary[int, int] = {}
	for g: int in order:
		index_of[g] = gate_parts.size()
		gate_parts.append(_parts[g].id)
	if gate_parts.size() > RouteGraph.GATES_MAX:
		errors.append("route graphs: %d gated parts, over the %d a place may have" % [gate_parts.size(), RouteGraph.GATES_MAX])
		return
	for k: int in names.size():
		var gates: PackedInt32Array = PackedInt32Array()
		for g: int in gate_of[k]:
			gates.append(index_of[g] if g >= 0 else RouteGraph.NO_GATE)
		graphs.append(RouteGraph.make(StringName(names[k]), count, froms[k], tos[k], costs[k], gates))
	_report(count)


## The bytes of every class's graph, reversed graphs included.
func byte_count() -> int:
	var total: int = 0
	for graph: RouteGraph in graphs:
		total += graph.byte_count()
	return total


## The bytes of every class's forward graph (`offsets`, `to`, `cost`, `gate`).
func forward_byte_count() -> int:
	var total: int = 0
	for graph: RouteGraph in graphs:
		total += graph.forward_byte_count()
	return total


# Adds the lift and ladder joins' edges, each way, between their ends' pieces.
func _join_edges(pieces: PieceView, from_list: PackedInt32Array, to_list: PackedInt32Array,
		cost_list: PackedFloat32Array, part_list: PackedInt32Array) -> void:
	var up: Vector3 = Vector3(0.0, LIFT, 0.0)
	for join: JoinInfo in _joins:
		var gate: int = -1
		if join.kind == &"lift":
			for i: int in _parts.size():
				if _parts[i].id == join.part:
					gate = i
					break
		elif join.kind != &"ladder" or not _ladders:
			continue
		var a: int = pieces.piece_at(join.a + up)
		var b: int = pieces.piece_at(join.b + up)
		if a < 0 or b < 0 or a == b:
			continue
		var cost: float = join.a.distance_to(join.b)
		for pair: Vector2i in [Vector2i(a, b), Vector2i(b, a)]:
			from_list.append(pair.x)
			to_list.append(pair.y)
			cost_list.append(cost)
			part_list.append(gate)


func _report(count: int) -> void:
	var parts: PackedStringArray = PackedStringArray()
	for k: int in graphs.size():
		var gated: int = 0
		for g: int in graphs[k].gate:
			if g > 0:
				gated += 1
		parts.append("%s %d edges (%d gated), %d bytes" % [class_names[k], graphs[k].edge_count(), gated, graphs[k].byte_count()])
	lines.append("route graphs: %d pieces; %s" % [count, "; ".join(parts)])
	lines.append("route graphs: %d bytes in all (%d forward, %d reversed); gates: %s"
			% [byte_count(), forward_byte_count(), byte_count() - forward_byte_count(),
			"none" if gate_parts.is_empty() else ", ".join(PackedStringArray(gate_parts))])
	var straight: int = 0
	var left: int = 0
	var dropped: int = 0
	for k: int in graphs.size():
		straight += straight_costs[k]
		left += unplaced[k]
		dropped += drops[k]
	lines.append("route graphs: %d pairs of pieces left unjoined, every walk crossing a drop deeper than step_height %s m (every class)" % [dropped, DROP_MAX])
	if straight > 0 or left > 0:
		lines.append("route graphs: %d edges costed by the straight way (no walk joined the anchors); %d navigation polygons in no piece, left out"
				% [straight, left])


## One class's polygons read from its meshes: each polygon's corners, piece and plan area, the
## shared edges, and each piece's anchor. Names no other bake class.
class Walked:
	extends RefCounted

	## Polygons in no piece.
	var unplaced: int = 0
	## Pairs of pieces left unjoined as every walk crosses a drop.
	var drops: int = 0

	var _ground: Ground = null
	# Per polygon: 0 not yet read, 1 no drop crosses it, 2 one does (`_rough`).
	var _rough_known: PackedByteArray = PackedByteArray()
	var _corners: PackedVector3Array = PackedVector3Array()
	var _starts: PackedInt32Array = PackedInt32Array([0])
	var _piece: PackedInt32Array = PackedInt32Array()
	# Shared edges: the two polygons and the segment's ends.
	var _adj_p: PackedInt32Array = PackedInt32Array()
	var _adj_q: PackedInt32Array = PackedInt32Array()
	var _seg_a: PackedVector3Array = PackedVector3Array()
	var _seg_b: PackedVector3Array = PackedVector3Array()
	# Per piece: its polygons, its shared edges within it, its anchor point and polygon.
	var _piece_polys: Array[PackedInt32Array] = []
	var _piece_adj: Array[PackedInt32Array] = []
	var _anchor: PackedVector3Array = PackedVector3Array()
	var _anchor_poly: PackedInt32Array = PackedInt32Array()

	## Reads `meshes` (per cell of side `size`) with the climb `climb`, the lookup `pieces` and the
	## walkable faces `ground` (for drops).
	func read(meshes: Dictionary, size: float, climb: float, pieces: PieceView, ground: Ground) -> void:
		_ground = ground
		var count: int = pieces.piece_count()
		for p: int in count:
			_piece_polys.append(PackedInt32Array())
			_piece_adj.append(PackedInt32Array())
		var cells: Array = meshes.keys()
		cells.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
		var borders: Dictionary[String, Array] = {}
		var up: Vector3 = Vector3(0.0, LIFT, 0.0)
		for cell: Vector2i in cells:
			var mesh: NavigationMesh = meshes[cell]
			if mesh == null:
				continue
			var vertices: PackedVector3Array = mesh.get_vertices()
			var edges: Dictionary[Vector2i, int] = {}
			for i: int in mesh.get_polygon_count():
				var polygon: PackedInt32Array = mesh.get_polygon(i)
				if polygon.size() < 3:
					continue
				var p: int = _piece.size()
				var centre: Vector3 = Vector3.ZERO
				for v: int in polygon:
					_corners.append(vertices[v])
					centre += vertices[v]
				_starts.append(_corners.size())
				var piece: int = pieces.piece_at(centre / float(polygon.size()) + up)
				_piece.append(piece)
				if piece < 0 or piece >= count:
					unplaced += 1
					continue
				_piece_polys[piece].append(p)
				for n: int in polygon.size():
					var u: int = polygon[n]
					var v: int = polygon[(n + 1) % polygon.size()]
					var key: Vector2i = Vector2i(mini(u, v), maxi(u, v))
					if edges.has(key):
						_add_adj(edges[key], p, vertices[u], vertices[v])
					else:
						edges[key] = p
					_border_row(borders, cell, size, p, vertices[u], vertices[v])
		var keys: Array[String] = borders.keys()
		keys.sort()
		for key: String in keys:
			var rows: Array = borders[key]
			for i: int in rows.size():
				for j: int in range(i + 1, rows.size()):
					var r: Array = rows[i]
					var s: Array = rows[j]
					if r[1] == s[1]:
						continue
					var lo: float = maxf(float(r[2]), float(s[2]))
					var hi: float = minf(float(r[3]), float(s[3]))
					if hi - lo <= BORDER_OVERLAP or absf(float(r[4]) - float(s[4])) > climb + 1e-4:
						continue
					var y: float = (float(r[4]) + float(s[4])) * 0.5
					var line: float = float(r[5])
					var a: Vector3 = Vector3(line, y, lo) if int(r[6]) == 0 else Vector3(lo, y, line)
					var b: Vector3 = Vector3(line, y, hi) if int(r[6]) == 0 else Vector3(hi, y, line)
					_add_adj(int(r[0]), int(s[0]), a, b)
		for piece: int in count:
			_place_anchor(piece)

	## Appends the class's edges between pieces (each way) to the lists, `part_list` holding the
	## gating part's index or -1, from the parts' grown swept boxes `boxes`. Returns how many pairs
	## were costed from and to their anchors' polygons rather than the anchors.
	func edges(boxes: Array[AABB], from_list: PackedInt32Array, to_list: PackedInt32Array,
			cost_list: PackedFloat32Array, part_list: PackedInt32Array) -> int:
		var groups: Dictionary[Vector3i, PackedInt32Array] = {}
		for i: int in _adj_p.size():
			var a: int = _piece[_adj_p[i]]
			var b: int = _piece[_adj_q[i]]
			if a < 0 or b < 0 or a == b:
				continue
			var key: Vector3i = Vector3i(mini(a, b), maxi(a, b), _gate_of(boxes, _seg_a[i], _seg_b[i]))
			if not groups.has(key):
				groups[key] = PackedInt32Array()
			groups[key].append(i)
		var straight: int = 0
		for key: Vector3i in groups:
			var cost: float = _walk(key.x, key.y, groups[key], false)
			if is_inf(cost):
				cost = _walk(key.x, key.y, groups[key], true)
				if is_inf(cost):
					drops += 1
					continue
				straight += 1
			for pair: Vector2i in [Vector2i(key.x, key.y), Vector2i(key.y, key.x)]:
				from_list.append(pair.x)
				to_list.append(pair.y)
				cost_list.append(cost)
				part_list.append(key.z)
		return straight

	# The first part whose grown swept box touches the segment a to b, or -1.
	static func _gate_of(boxes: Array[AABB], a: Vector3, b: Vector3) -> int:
		for g: int in boxes.size():
			var box: AABB = boxes[g]
			if box.size == Vector3.ZERO:
				continue
			if box.has_point(a) or box.has_point(b) or box.intersects_segment(a, b):
				return g
		return -1

	func _add_adj(p: int, q: int, a: Vector3, b: Vector3) -> void:
		var i: int = _adj_p.size()
		_adj_p.append(p)
		_adj_q.append(q)
		_seg_a.append(a)
		_seg_b.append(b)
		var pa: int = _piece[p]
		if pa >= 0 and pa == _piece[q]:
			_piece_adj[pa].append(i)

	# True when a drop crosses polygon `p`: its outline (which any ledge cutting a convex polygon
	# crosses twice) read as legs are. A leg inside a polygon that is not rough is never blocked.
	func _rough(p: int) -> bool:
		if _rough_known.size() <= p:
			var was: int = _rough_known.size()
			_rough_known.resize(p + 1)
			for i: int in range(was, p + 1):
				_rough_known[i] = 0
		if _rough_known[p] == 0:
			_rough_known[p] = 1
			var n: int = _starts[p + 1] - _starts[p]
			for i: int in n:
				if _blocked(_corners[_starts[p] + i], _corners[_starts[p] + (i + 1) % n]):
					_rough_known[p] = 2
					break
		return _rough_known[p] == 2

	# True when the floor along the leg `from` to `to` (read every `DROP_STEP` on the walkable faces,
	# the face nearest the leg's height) steps by more than `DROP_MAX`.
	func _blocked(from: Vector3, to: Vector3) -> bool:
		if _ground == null or _ground.is_empty():
			return false
		var steps: int = maxi(1, ceili(Vector2(to.x - from.x, to.z - from.z).length() / DROP_STEP))
		var last: float = NAN
		for i: int in steps + 1:
			var at: Vector3 = from.lerp(to, float(i) / float(steps))
			var h: float = _ground.height_near(Vector2(at.x, at.z), at.y)
			if is_nan(h):
				continue
			if not is_nan(last) and absf(h - last) > DROP_MAX + 1e-4:
				return true
			last = h
		return false

	# Records the edge u to v of polygon `p` when it lies on one of `cell`'s border lines: the
	# polygon, the side of the line, the span along it, the height, the line and its axis.
	static func _border_row(borders: Dictionary[String, Array], cell: Vector2i, size: float, p: int, u: Vector3, v: Vector3) -> void:
		for axis: int in 2:
			var cu: float = u.x if axis == 0 else u.z
			var cv: float = v.x if axis == 0 else v.z
			var lo: float = float(cell.x if axis == 0 else cell.y) * size
			for line: float in [lo, lo + size]:
				if absf(cu - line) > BORDER_ON or absf(cv - line) > BORDER_ON:
					continue
				var au: float = u.z if axis == 0 else u.x
				var av: float = v.z if axis == 0 else v.x
				var key: String = "%d:%d" % [axis, roundi(line / size)]
				if not borders.has(key):
					borders[key] = []
				borders[key].append([p, 0 if line > lo else 1, minf(au, av), maxf(au, av), (u.y + v.y) * 0.5, line, axis])

	# Sets the anchor of `piece`: the area-weighted middle of its polygons in plan, in the polygon
	# holding it, else the middle of the polygon whose middle is nearest it.
	func _place_anchor(piece: int) -> void:
		var polys: PackedInt32Array = _piece_polys[piece]
		if polys.is_empty():
			_anchor.append(Vector3.ZERO)
			_anchor_poly.append(-1)
			return
		var sum: Vector2 = Vector2.ZERO
		var weight: float = 0.0
		for p: int in polys:
			var area: float = absf(_plan_area(p))
			sum += _plan_middle(p) * area
			weight += area
		var middle: Vector2 = sum / weight if weight > 0.0 else _plan_middle(polys[0])
		var best: int = polys[0]
		var best_d: float = INF
		for p: int in polys:
			if Geometry2D.is_point_in_polygon(middle, _outline(p)):
				_anchor.append(Vector3(middle.x, _mean_y(p), middle.y))
				_anchor_poly.append(p)
				return
			var d: float = _plan_middle(p).distance_squared_to(middle)
			if d < best_d:
				best_d = d
				best = p
		var at: Vector2 = _plan_middle(best)
		_anchor.append(Vector3(at.x, _mean_y(best), at.y))
		_anchor_poly.append(best)

	# The shortest walk from `a`'s anchor to `b`'s over their polygons, crossing between them only at
	# the shared edges `crossings`, no leg over a drop; INF when none joins them. `loose`: the walk
	# may start at any point of `a`'s polygons and end at any of `b`'s, the straight way from and to
	# the anchors added.
	func _walk(a: int, b: int, crossings: PackedInt32Array, loose: bool) -> float:
		if _anchor_poly[a] < 0 or _anchor_poly[b] < 0:
			return INF
		var points: PackedVector3Array = PackedVector3Array([_anchor[a], _anchor[b]])
		var by_poly: Dictionary[int, PackedInt32Array] = {}
		_attach(by_poly, _anchor_poly[a], 0)
		_attach(by_poly, _anchor_poly[b], 1)
		var shared: PackedInt32Array = PackedInt32Array()
		shared.append_array(_piece_adj[a])
		shared.append_array(_piece_adj[b])
		shared.append_array(crossings)
		for i: int in shared:
			var length: float = _seg_a[i].distance_to(_seg_b[i])
			var ts: PackedFloat64Array = PackedFloat64Array([0.5])
			var k: int = 1
			while length > 0.0 and 0.5 - float(k) * PORTAL_STEP / length > 0.0:
				ts.append(0.5 - float(k) * PORTAL_STEP / length)
				ts.append(0.5 + float(k) * PORTAL_STEP / length)
				k += 1
			for t: float in ts:
				var node: int = points.size()
				points.append(_seg_a[i].lerp(_seg_b[i], t))
				_attach(by_poly, _adj_p[i], node)
				_attach(by_poly, _adj_q[i], node)
		var node_polys: Array[PackedInt32Array] = []
		node_polys.resize(points.size())
		for poly: int in by_poly:
			for node: int in by_poly[poly]:
				node_polys[node].append(poly)
		var dist: PackedFloat64Array = PackedFloat64Array()
		dist.resize(points.size())
		dist.fill(INF)
		var done: PackedByteArray = PackedByteArray()
		done.resize(points.size())
		done.fill(0)
		var heap_d: PackedFloat64Array = PackedFloat64Array()
		var heap_n: PackedInt32Array = PackedInt32Array()
		dist[0] = 0.0
		_push(heap_d, heap_n, 0.0, 0)
		while not heap_n.is_empty():
			var best: float = heap_d[0]
			var u: int = heap_n[0]
			_pop(heap_d, heap_n)
			if done[u] == 1 or best > dist[u]:
				continue
			if u == 1:
				break
			done[u] = 1
			for poly: int in node_polys[u]:
				if loose and _piece[poly] == b and best + points[u].distance_to(points[1]) < dist[1] \
						and not _blocked(points[u], points[1]):
					dist[1] = best + points[u].distance_to(points[1])
					_push(heap_d, heap_n, dist[1], 1)
				for v: int in by_poly[poly]:
					if done[v] == 0:
						var d: float = best + points[u].distance_to(points[v])
						if d < dist[v] and not (_rough(poly) and _blocked(points[u], points[v])):
							dist[v] = d
							_push(heap_d, heap_n, d, v)
			if loose and u == 0:
				for v: int in range(2, points.size()):
					for poly: int in node_polys[v]:
						if _piece[poly] == a and points[0].distance_to(points[v]) < dist[v] \
								and not _blocked(points[0], points[v]):
							dist[v] = points[0].distance_to(points[v])
							_push(heap_d, heap_n, dist[v], v)
		return dist[1]

	# A binary heap of (distance, node) in two arrays, least distance first.
	static func _push(keys: PackedFloat64Array, nodes: PackedInt32Array, key: float, node: int) -> void:
		var i: int = keys.size()
		keys.append(key)
		nodes.append(node)
		while i > 0:
			var up: int = (i - 1) / 2
			if keys[up] <= keys[i]:
				break
			_swap(keys, nodes, i, up)
			i = up

	static func _pop(keys: PackedFloat64Array, nodes: PackedInt32Array) -> void:
		var last: int = keys.size() - 1
		_swap(keys, nodes, 0, last)
		keys.resize(last)
		nodes.resize(last)
		var i: int = 0
		while true:
			var least: int = i
			for child: int in [2 * i + 1, 2 * i + 2]:
				if child < last and keys[child] < keys[least]:
					least = child
			if least == i:
				break
			_swap(keys, nodes, i, least)
			i = least

	static func _swap(keys: PackedFloat64Array, nodes: PackedInt32Array, i: int, j: int) -> void:
		var k: float = keys[i]
		keys[i] = keys[j]
		keys[j] = k
		var n: int = nodes[i]
		nodes[i] = nodes[j]
		nodes[j] = n

	static func _attach(by_poly: Dictionary[int, PackedInt32Array], poly: int, node: int) -> void:
		if not by_poly.has(poly):
			by_poly[poly] = PackedInt32Array()
		by_poly[poly].append(node)

	func _outline(p: int) -> PackedVector2Array:
		var out: PackedVector2Array = PackedVector2Array()
		for c: int in range(_starts[p], _starts[p + 1]):
			out.append(Vector2(_corners[c].x, _corners[c].z))
		return out

	func _plan_middle(p: int) -> Vector2:
		var sum: Vector2 = Vector2.ZERO
		for c: int in range(_starts[p], _starts[p + 1]):
			sum += Vector2(_corners[c].x, _corners[c].z)
		return sum / float(_starts[p + 1] - _starts[p])

	func _mean_y(p: int) -> float:
		var sum: float = 0.0
		for c: int in range(_starts[p], _starts[p + 1]):
			sum += _corners[c].y
		return sum / float(_starts[p + 1] - _starts[p])

	func _plan_area(p: int) -> float:
		var area: float = 0.0
		var first: int = _starts[p]
		var n: int = _starts[p + 1] - first
		for i: int in n:
			var c: Vector3 = _corners[first + i]
			var d: Vector3 = _corners[first + (i + 1) % n]
			area += c.x * d.z - d.x * c.z
		return area * 0.5


## The walkable collision faces indexed in plan, for the drop test: the height, at a plan point, of
## the face over or under it nearest a given height.
class Ground:
	extends RefCounted

	var _faces: PackedVector3Array = PackedVector3Array()
	var _index: PlaceFlatIndex = PlaceFlatIndex.new(GROUND_SQUARE)

	## Keeps the walkable faces of `faces` (three corners a face).
	func _init(faces: PackedVector3Array) -> void:
		for f: int in faces.size() / 3:
			var a: Vector3 = faces[f * 3]
			var b: Vector3 = faces[f * 3 + 1]
			var c: Vector3 = faces[f * 3 + 2]
			var n: Vector3 = (b - a).cross(c - a).normalized()
			if absf(n.y) <= WALKABLE_Y:
				continue
			var k: int = _faces.size() / 3
			_faces.append_array(PackedVector3Array([a, b, c]))
			_index.add(k, PlaceFlatIndex.plan_rect(PackedVector3Array([a, b, c])).grow(0.001))

	## True when no walkable face was kept.
	func is_empty() -> bool:
		return _faces.is_empty()

	## The height at `plan` of the walkable face there nearest `y`; NAN when none is there.
	func height_near(plan: Vector2, y: float) -> float:
		var best: float = NAN
		for k: int in _index.at(plan):
			var a: Vector3 = _faces[k * 3]
			var b: Vector3 = _faces[k * 3 + 1]
			var c: Vector3 = _faces[k * 3 + 2]
			var v0: Vector2 = Vector2(b.x - a.x, b.z - a.z)
			var v1: Vector2 = Vector2(c.x - a.x, c.z - a.z)
			var v2: Vector2 = plan - Vector2(a.x, a.z)
			var den: float = v0.x * v1.y - v1.x * v0.y
			if absf(den) < 1e-9:
				continue
			var s: float = (v2.x * v1.y - v1.x * v2.y) / den
			var t: float = (v0.x * v2.y - v2.x * v0.y) / den
			if s < -1e-4 or t < -1e-4 or s + t > 1.0 + 1e-4:
				continue
			var h: float = a.y + s * (b.y - a.y) + t * (c.y - a.y)
			if is_nan(best) or absf(h - y) < absf(best - y):
				best = h
		return best
