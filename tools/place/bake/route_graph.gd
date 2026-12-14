## The route graph of a place's layers and joins (place pipeline story 020; ADR-0001 Amendment
## 2026-12-14 (b), "Layers and joins"), built from the party's rule-25 navigation meshes
## (`PlaceRule25Report.meshes`, ADR-0001 Decision 15), with the checks the bake fails on.
## Pure: meshes, declarations and figures in; faults and report lines out. ADR-0020's per-piece,
## per-class graph is story 069's and is not this.
##
## **Areas** (the graph's nodes). Every polygon of every cell's mesh gets a layer
## (`PlaceLayers.layer_at` of its centre's height). Polygons sharing an edge (two corners of one
## mesh, or edges lying on one cell border line from either side, overlapping by more than
## `BORDER_OVERLAP` and within `BORDER_RISE` in height) are one **stretch** of walkable floor;
## those of one stretch and one layer are one **area**. Areas are numbered by their first polygon,
## cells in x then z order, so the same meshes give the same numbers.
##
## **Edges.** Each join is an edge from the area under its `a` end to the area under its `b` end
## (an end must have walkable floor within `END_REACH`; the nearest polygon is taken):
## - `stairs`, `shortcut`: two way; both ends must lie on one stretch, since a join adds no edge the
##   meshes lack.
## - `lift`: two way (the party calls it from either floor).
## - `drop`, `shaft`: one way, `a` to `b`; `b` must be lower and the fall at most `safe_fall`.
## - `ladder`: two way while `ladders_traversable` is true, else no edge (lead ruling 1).
## - `far_side_gate`: one way from the far side `a` to the near side `b`; the way back is open only
##   when its part is among the open parts handed to `reach` (lead ruling 2).
## Areas of different layers that touch on the meshes with no walked join between them get one
## undeclared **walked contact** each, two way, so a ramp nobody declared still joins its floors.
##
## **Loops** (lead ruling 5). `loops` is the cycle count of the graph with every edge taken
## undirected, one-way joins and far-side gates included (edges less areas plus components), an
## edge from an area to itself left out: a stair, a lift and a drop back to the first floor make one
## loop. `two_way_loops` is the same count over the two-way edges alone. The one-way joins (drop,
## shaft, far-side gate) are listed apart (`one_way_joins`).
##
## **Reach** (`check_reach`). From the areas of the arrivals, with every far-side gate shut, each
## layer must have an area reached; a sealed layer must be reached once its part is open instead.
##
## **Clearance** (`clearance`, static). Where walkable floor of a higher layer stands over walkable
## floor of a lower one, the nearest collision face above the lower floor must be at least rule
## 25's `HEAD_ROOM` up and face down (a bridge's own underside); else the bake fails naming the
## lower floor's builder call and the one above.
##
## Example:
## [codeblock]
## var graph := PlaceRouteGraph.new(builder.layers(), knobs.ladders_traversable, safe_fall)
## graph.build(rule25.meshes, knobs.cell_size)
## graph.check_reach(arrivals)
## [/codeblock]
class_name PlaceRouteGraph
extends RefCounted

## A join's end must have walkable floor within this, in metres (the story's 0.5 m).
const END_REACH: float = 0.5
## Two edges on a cell border line count as shared when they overlap along it by more than this,
## their ends lie within `BORDER_ON` of the line, and their heights differ by at most `BORDER_RISE`.
const BORDER_ON: float = 0.01
const BORDER_OVERLAP: float = 0.05
const BORDER_RISE: float = 0.5
## Rule 25's head room (party-movement-and-camera.md; `PlaceRule25Report.PASSAGE_HEIGHT`).
const HEAD_ROOM: float = 2.0
## Decision 6's walkable ground: a face whose normal's y is above this.
const WALKABLE_Y: float = 0.5
## The clearance check's sampling step and its plan index's square, in metres.
const CLEAR_STEP: float = 0.25
const CLEAR_SQUARE: float = 2.0
## How near an upper face's boundary a lower floor's sample may lie and not count as covered by
## it (story 090, ruling 20), and in how many directions round the sample that is read.
const EDGE_SLACK: float = 0.02
const EDGE_DIRECTIONS: int = 8
## How far a walkable face may rise or fall over `EDGE_SLACK` and still be the same floor running
## on: twice the slack, above the 1.73 rise per metre of the steepest walkable face (`WALKABLE_Y`).
const EDGE_RISE: float = 0.04
## The kind of an undeclared walked contact in the report.
const WALK: StringName = &"walk"

## The joins and the layers as declared.
var layers: PlaceLayers = null
## Whether a ladder is a route edge (`place_bake_knobs.json` `ladders_traversable`).
var ladders_traversable: bool = false
## The data's safe fall, in metres (`hits_tuning.json` `safe_fall`).
var safe_fall: float = 0.0

## The number of areas and each area's layer (-1 when the place declares none).
var area_count: int = 0
var area_layer: PackedInt32Array = PackedInt32Array()
## The edges: from, to, two way (1) or one way (0), the part that opens the way back (`&""`
## none), and the join each is (-1 for a walked contact).
var edge_from: PackedInt32Array = PackedInt32Array()
var edge_to: PackedInt32Array = PackedInt32Array()
var edge_two_way: PackedByteArray = PackedByteArray()
var edge_gate: Array[StringName] = []
var edge_join: PackedInt32Array = PackedInt32Array()
## The cycle counts (see the class notes) and the joins that are one way, by index.
var loops: int = 0
var two_way_loops: int = 0
var one_way_joins: PackedInt32Array = PackedInt32Array()
## One line a fault; the bake fails on any.
var errors: PackedStringArray = PackedStringArray()
## The report's lines.
var lines: PackedStringArray = PackedStringArray()

# Every polygon: its corners (`_corners` from `_starts[p]` to `_starts[p + 1]`), its plan box
# grown by `END_REACH`, its stretch and its area.
var _corners: PackedVector3Array = PackedVector3Array()
var _starts: PackedInt32Array = PackedInt32Array([0])
var _boxes: Array[Rect2] = []
var _polygon_area: PackedInt32Array = PackedInt32Array()
var _area_stretch: PackedInt32Array = PackedInt32Array()
var _reached: PackedByteArray = PackedByteArray()


## A graph of `place_layers`' layers and joins, with the ladder knob and the safe fall in metres.
func _init(place_layers: PlaceLayers, ladders: bool, fall_max: float) -> void:
	layers = place_layers
	ladders_traversable = ladders
	safe_fall = fall_max


## Builds the areas from `meshes` (per cell of side `place_cell_size`, the rule-25 mesh or null),
## the joins' edges and walked contacts, and the loops; faults go to `errors`, lines to `lines`.
func build(meshes: Dictionary[Vector2i, NavigationMesh], place_cell_size: float) -> void:
	var stretch: PackedInt32Array = PackedInt32Array()
	var same_layer: PackedInt32Array = PackedInt32Array()
	var poly_layer: PackedInt32Array = PackedInt32Array()
	var pairs: PackedInt32Array = PackedInt32Array()
	_read_polygons(meshes, place_cell_size, poly_layer, pairs)
	var count: int = _starts.size() - 1
	stretch.resize(count)
	same_layer.resize(count)
	for p: int in count:
		stretch[p] = p
		same_layer[p] = p
	for i: int in range(0, pairs.size(), 2):
		_union(stretch, pairs[i], pairs[i + 1])
		if poly_layer[pairs[i]] == poly_layer[pairs[i + 1]]:
			_union(same_layer, pairs[i], pairs[i + 1])
	_polygon_area.resize(count)
	var area_of_root: Dictionary[int, int] = {}
	for p: int in count:
		var root: int = _find(same_layer, p)
		if not area_of_root.has(root):
			area_of_root[root] = area_count
			area_count += 1
			area_layer.append(poly_layer[p])
			_area_stretch.append(_find(stretch, p))
		_polygon_area[p] = area_of_root[root]
	_join_edges()
	_walk_contacts(pairs)
	_count_loops()
	_report_graph()


## Returns the area whose walkable floor is nearest `point` within `END_REACH`, or -1.
func area_at(point: Vector3) -> int:
	var polygon: int = _polygon_near(point)
	return _polygon_area[polygon] if polygon >= 0 else -1


## Returns one byte an area, 1 for each reached from `starts` over the edges, a far-side gate's way
## back open only when its part is in `open_parts`.
func reach(starts: PackedInt32Array, open_parts: Array[StringName]) -> PackedByteArray:
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(area_count)
	seen.fill(0)
	var queue: PackedInt32Array = PackedInt32Array()
	for s: int in starts:
		if s >= 0 and s < area_count and seen[s] == 0:
			seen[s] = 1
			queue.append(s)
	var head: int = 0
	while head < queue.size():
		var at: int = queue[head]
		head += 1
		for e: int in edge_from.size():
			var to: int = -1
			if edge_from[e] == at:
				to = edge_to[e]
			elif edge_to[e] == at and (edge_two_way[e] == 1 or (edge_gate[e] != &"" and open_parts.has(edge_gate[e]))):
				to = edge_from[e]
			if to >= 0 and seen[to] == 0:
				seen[to] = 1
				queue.append(to)
	return seen


## Checks every layer is reached from the arrivals among `placements` (a sealed layer once its part
## is open), adding a fault for each that is not and the reach's report line.
func check_reach(placements: Array[PlacementInfo]) -> void:
	var starts: PackedInt32Array = PackedInt32Array()
	var ids: PackedStringArray = PackedStringArray()
	for info: PlacementInfo in placements:
		if not info.arrival:
			continue
		ids.append("'%s'" % info.id)
		var area: int = area_at(info.transform.origin)
		if area < 0:
			errors.append("reach: arrival '%s' at %s has no walkable floor within %s m on the rule-25 navigation"
					% [info.id, PlaceBuilder.point_text(info.transform.origin), END_REACH])
		starts.append(area)
	_reached = PackedByteArray()
	_reached.resize(layers.count())
	_reached.fill(0)
	if ids.is_empty():
		lines.append("reach: no arrival, so no layer's reach is checked")
		return
	var shut: Array[StringName] = []
	var seen: PackedByteArray = reach(starts, shut)
	for area: int in area_count:
		if seen[area] == 1 and area_layer[area] >= 0:
			_reached[area_layer[area]] = 1
	var parts: PackedStringArray = PackedStringArray()
	for i: int in layers.count():
		var sealed: StringName = layers.opens_from[i]
		if _reached[i] == 1:
			parts.append("%s reached" % layers.names[i])
			continue
		if sealed == &"":
			errors.append("reach: layer '%s' (floor %.2f m) has no route from arrival %s (declare it sealed with opens_from if a part opens it)"
					% [layers.names[i], layers.floors[i], ", ".join(ids)])
			continue
		var open: Array[StringName] = [sealed]
		var opened: PackedByteArray = reach(starts, open)
		var found: bool = false
		for area: int in area_count:
			found = found or (opened[area] == 1 and area_layer[area] == i)
		if found:
			parts.append("%s sealed, reached once '%s' is open" % [layers.names[i], sealed])
		else:
			errors.append("reach: sealed layer '%s' (floor %.2f m) has no route from arrival %s even with its part '%s' open"
					% [layers.names[i], layers.floors[i], ", ".join(ids), sealed])
	lines.append("reach: from arrival %s, far-side gates shut: %s" % [", ".join(ids),
			"no layers declared" if parts.is_empty() and layers.count() == 0 else "; ".join(parts)])


## Returns one byte a layer, 1 for each `check_reach` found reached with every gate shut.
func layers_reached() -> PackedByteArray:
	return _reached


## Returns the joins, their layers, way and fall filled by `build`.
func joins() -> Array[JoinInfo]:
	return layers.joins


## Returns how many edges are joins.
func join_edges() -> int:
	var count: int = 0
	for j: int in edge_join:
		count += 1 if j >= 0 else 0
	return count


## Returns how many edges are undeclared walked contacts.
func walk_contacts() -> int:
	return edge_join.size() - join_edges()


## Checks the head room where walkable floor of a higher layer (by `floors`, the layers' floor
## heights) stands over walkable floor of a lower one, among the collision faces of `triangles`
## (`PlaceCollisionBake.collides`). For each pair of builder calls, lower floor and face above,
## whose least head room is under `HEAD_ROOM`, or whose face above faces up (no underside of its
## own, so the floor under it is left out of navigation as sealed), adds a fault to `errors`; adds
## one line to `lines`. Nothing is checked with fewer than two layers.
static func clearance(triangles: Array[BuilderTriangle], floors: PackedFloat64Array, errors: PackedStringArray,
		lines: PackedStringArray) -> void:
	if floors.size() < 2:
		lines.append("clearance: fewer than two layers, so no floor stands over another")
		return
	var sorted: PackedFloat64Array = floors.duplicate()
	sorted.sort()
	var solid: Array[BuilderTriangle] = []
	var index: PlaceFlatIndex = PlaceFlatIndex.new(CLEAR_SQUARE)
	var walkable: Array[int] = []
	var level: PackedInt32Array = PackedInt32Array()
	for tri: BuilderTriangle in triangles:
		if not PlaceCollisionBake.collides(tri) or absf(tri.facing().y) < 1e-3:
			continue
		index.add(solid.size(), PlaceFlatIndex.plan_rect(PackedVector3Array([tri.a, tri.b, tri.c])))
		if tri.facing().y > WALKABLE_Y:
			walkable.append(solid.size())
		level.append(_level_of(sorted, tri.middle().y))
		solid.append(tri)
	# The walkable faces above the lowest layer, indexed in plan, so a lower floor reads only those
	# whose squares it touches.
	var high: PlaceFlatIndex = PlaceFlatIndex.new(CLEAR_SQUARE)
	var high_squares: Dictionary[Vector2i, bool] = {}
	for i: int in walkable:
		if level[i] == 0:
			continue
		var up_rect: Rect2 = PlaceFlatIndex.plan_rect(PackedVector3Array([solid[i].a, solid[i].b, solid[i].c]))
		high.add(i, up_rect)
		for sq: Vector2i in _squares_of(up_rect):
			high_squares[sq] = true
	var worst: Dictionary[String, Array] = {}
	var samples: int = 0
	var least: float = INF
	for lower: int in walkable:
		var low: BuilderTriangle = solid[lower]
		var rect: Rect2 = PlaceFlatIndex.plan_rect(PackedVector3Array([low.a, low.b, low.c]))
		var uppers: Array[int] = []
		var near: Dictionary[int, bool] = {}
		for sq: Vector2i in _squares_of(rect):
			if not high_squares.has(sq):
				continue
			for upper: int in high.at((Vector2(sq) + Vector2(0.5, 0.5)) * CLEAR_SQUARE):
				if level[upper] > level[lower] and not near.has(upper):
					near[upper] = true
					uppers.append(upper)
		if uppers.is_empty():
			continue
		uppers.sort()
		var upper_set: PackedInt32Array = PackedInt32Array(uppers)
		var x0: float = ceilf(rect.position.x / CLEAR_STEP) * CLEAR_STEP
		var z0: float = ceilf(rect.position.y / CLEAR_STEP) * CLEAR_STEP
		var x: float = x0
		while x <= rect.end.x:
			var z: float = z0
			while z <= rect.end.y:
				var plan: Vector2 = Vector2(x, z)
				z += CLEAR_STEP
				var y: float = _height_at(low, plan)
				if is_nan(y) or not _covered(solid, upper_set, plan, y):
					continue
				var above: int = _nearest_above(solid, _near(index, plan), plan, y)
				if above < 0:
					continue
				samples += 1
				var room: float = _height_at(solid[above], plan) - y
				least = minf(least, room)
				var faces_up: bool = solid[above].facing().y > 0.0
				if room >= HEAD_ROOM and not faces_up:
					continue
				var key: String = "%s|%s" % [low.call_label(), solid[above].call_label()]
				if not worst.has(key) or room < float(worst[key][0]):
					worst[key] = [room, Vector3(plan.x, y, plan.y), faces_up, low.call_label(), solid[above].call_label()]
			x += CLEAR_STEP
	var keys: Array[String] = worst.keys()
	keys.sort()
	for key: String in keys:
		var row: Array = worst[key]
		if bool(row[2]):
			errors.append("clearance: %s at %s passes under %s, which has no underside of its own (its face above the floor faces up, so the floor's navigation under it is dropped as sealed); give it a downward face"
					% [row[3], PlaceBuilder.point_text(row[1]), row[4]])
		else:
			errors.append("clearance: %s at %s passes %.2f m under %s, under rule 25's %.2f m head room"
					% [row[3], PlaceBuilder.point_text(row[1]), float(row[0]), row[4], HEAD_ROOM])
	if samples == 0:
		lines.append("clearance: no walkable floor stands over another layer's")
	else:
		lines.append("clearance: %d samples where a higher layer's floor stands over a lower one's; least %.2f m (rule 25: %.2f m); %d faults"
				% [samples, least, HEAD_ROOM, worst.size()])


# --- inside -------------------------------------------------------------------------------------

# The plan index squares (side `CLEAR_SQUARE`) that `rect` touches, its edges included.
static func _squares_of(rect: Rect2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var lo: Vector2i = Vector2i(floori(rect.position.x / CLEAR_SQUARE), floori(rect.position.y / CLEAR_SQUARE))
	var hi: Vector2i = Vector2i(floori(rect.end.x / CLEAR_SQUARE), floori(rect.end.y / CLEAR_SQUARE))
	for x: int in range(lo.x, hi.x + 1):
		for z: int in range(lo.y, hi.y + 1):
			out.append(Vector2i(x, z))
	return out


# Reads every cell's polygons (cells in x then z order) and the pairs of polygons that share an
# edge, within a mesh by its corner indices, across cells on a border line.
func _read_polygons(meshes: Dictionary[Vector2i, NavigationMesh], place_cell_size: float,
		poly_layer: PackedInt32Array, pairs: PackedInt32Array) -> void:
	var cells: Array[Vector2i] = meshes.keys()
	cells.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	# Per border line key "axis:k", rows of [polygon, cell side, along lo, along hi, height].
	var borders: Dictionary[String, Array] = {}
	for cell: Vector2i in cells:
		var mesh: NavigationMesh = meshes[cell]
		if mesh == null:
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		var edges: Dictionary[Vector2i, int] = {}
		for i: int in mesh.get_polygon_count():
			var polygon: PackedInt32Array = mesh.get_polygon(i)
			var p: int = _starts.size() - 1
			var centre: Vector3 = Vector3.ZERO
			var rect: Rect2 = Rect2(vertices[polygon[0]].x, vertices[polygon[0]].z, 0, 0)
			for k: int in polygon:
				_corners.append(vertices[k])
				centre += vertices[k]
				rect = rect.expand(Vector2(vertices[k].x, vertices[k].z))
			_starts.append(_corners.size())
			_boxes.append(rect.grow(END_REACH))
			poly_layer.append(layers.layer_at(centre.y / float(polygon.size())))
			for n: int in polygon.size():
				var u: int = polygon[n]
				var v: int = polygon[(n + 1) % polygon.size()]
				var key: Vector2i = Vector2i(mini(u, v), maxi(u, v))
				if edges.has(key):
					pairs.append(edges[key])
					pairs.append(p)
				else:
					edges[key] = p
				_border_row(borders, cell, place_cell_size, p, vertices[u], vertices[v])
	var lines_keys: Array[String] = borders.keys()
	lines_keys.sort()
	for key: String in lines_keys:
		var rows: Array = borders[key]
		for i: int in rows.size():
			for j: int in range(i + 1, rows.size()):
				var r: Array = rows[i]
				var s: Array = rows[j]
				if r[1] == s[1]:
					continue
				var overlap: float = minf(float(r[3]), float(s[3])) - maxf(float(r[2]), float(s[2]))
				if overlap > BORDER_OVERLAP and absf(float(r[4]) - float(s[4])) <= BORDER_RISE:
					pairs.append(int(r[0]))
					pairs.append(int(s[0]))


# Records the edge u to v of polygon `p` when it lies on one of `cell`'s border lines.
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
			# The side of the line the cell is on: 0 below it, 1 above it.
			borders[key].append([p, 0 if line > lo else 1, minf(au, av), maxf(au, av), (u.y + v.y) * 0.5])


# Adds each join's edge, filling its record, and its faults.
func _join_edges() -> void:
	for i: int in layers.joins.size():
		var join: JoinInfo = layers.joins[i]
		var label: String = "join #%d %s '%s' to '%s'" % [i + 1, join.kind, join.mark_a, join.mark_b]
		var a: int = area_at(join.a)
		var b: int = area_at(join.b)
		for end: Array in [[a, join.mark_a, join.a], [b, join.mark_b, join.b]]:
			if int(end[0]) < 0:
				errors.append("%s: mark '%s' at %s has no walkable floor within %s m on the rule-25 navigation (that mesh stops a body's radius short of every edge, so stand the mark at least a body's radius in from one)"
						% [label, end[1], PlaceBuilder.point_text(end[2]), END_REACH])
		if a < 0 or b < 0:
			continue
		join.layer_a = _layer_name(area_layer[a])
		join.layer_b = _layer_name(area_layer[b])
		join.one_way = PlaceLayers.FALL_KINDS.has(join.kind) or join.kind == &"far_side_gate"
		join.traversable = join.kind != &"ladder" or ladders_traversable
		join.fall = 0.0
		if PlaceLayers.WALKED_KINDS.has(join.kind) and _area_stretch[a] != _area_stretch[b]:
			errors.append("%s: no walkable floor joins its ends on the rule-25 navigation (a join adds no edge the meshes lack)" % label)
			continue
		if PlaceLayers.FALL_KINDS.has(join.kind):
			join.fall = join.a.y - join.b.y
			if join.fall <= 0.0:
				errors.append("%s: its end '%s' is not below '%s' (%.2f m to %.2f m); a %s runs down from mark_a"
						% [label, join.mark_b, join.mark_a, join.a.y, join.b.y, join.kind])
				continue
			if join.fall > safe_fall:
				errors.append("%s: falls %.2f m, past the data's safe_fall %.2f m (hits_tuning.json)" % [label, join.fall, safe_fall])
				continue
		if join.one_way:
			one_way_joins.append(i)
		if not join.traversable:
			continue
		_add_edge(a, b, not join.one_way, join.part if join.kind == &"far_side_gate" else &"", i)


# Adds one walked contact for each pair of areas of different layers that touch on the meshes with
# no walked join between them, in the order the pairs were found.
func _walk_contacts(pairs: PackedInt32Array) -> void:
	var joined: Dictionary[Vector2i, bool] = {}
	for e: int in edge_from.size():
		if edge_join[e] >= 0 and PlaceLayers.WALKED_KINDS.has(layers.joins[edge_join[e]].kind):
			joined[Vector2i(mini(edge_from[e], edge_to[e]), maxi(edge_from[e], edge_to[e]))] = true
	for i: int in range(0, pairs.size(), 2):
		var a: int = _polygon_area[pairs[i]]
		var b: int = _polygon_area[pairs[i + 1]]
		var key: Vector2i = Vector2i(mini(a, b), maxi(a, b))
		if a == b or joined.has(key):
			continue
		joined[key] = true
		_add_edge(key.x, key.y, true, &"", -1)


func _add_edge(from: int, to: int, two_way: bool, gate: StringName, join: int) -> void:
	edge_from.append(from)
	edge_to.append(to)
	edge_two_way.append(1 if two_way else 0)
	edge_gate.append(gate)
	edge_join.append(join)


# Ruling 5's cycle count over every edge taken undirected, and the same over the two-way edges.
func _count_loops() -> void:
	loops = _cycles(false)
	two_way_loops = _cycles(true)


# Edges less areas plus components over the edges (the two-way ones only when `two_way_only`),
# an edge from an area to itself left out.
func _cycles(two_way_only: bool) -> int:
	var parent: PackedInt32Array = PackedInt32Array()
	parent.resize(area_count)
	for a: int in area_count:
		parent[a] = a
	var edges: int = 0
	var components: int = area_count
	for e: int in edge_from.size():
		if (two_way_only and edge_two_way[e] == 0) or edge_from[e] == edge_to[e]:
			continue
		edges += 1
		if _union(parent, edge_from[e], edge_to[e]):
			components -= 1
	return edges - area_count + components


func _report_graph() -> void:
	var declared: PackedStringArray = PackedStringArray()
	for i: int in layers.count():
		declared.append("%s at %.2f m%s" % [layers.names[i], layers.floors[i],
				"" if layers.opens_from[i] == &"" else " (sealed, opens from '%s')" % layers.opens_from[i]])
	lines.append("layers: %d declared%s" % [layers.count(), "" if declared.is_empty() else ": " + ", ".join(declared)])
	lines.append("route graph: %d walkable areas from the rule-25 navigation; %d edges: %d joins, %d walked contacts"
			% [area_count, edge_from.size(), join_edges(), walk_contacts()])
	for i: int in layers.joins.size():
		var join: JoinInfo = layers.joins[i]
		var way: String = "one way" if join.one_way else "two way"
		if join.kind == &"far_side_gate":
			way = "one way until part '%s' is open" % join.part
		elif join.part != &"":
			way += ", part '%s'" % join.part
		if join.fall > 0.0:
			way += ", falls %.2f m of safe_fall %.2f m" % [join.fall, safe_fall]
		if not join.traversable:
			way += "; not a route edge: ladders_traversable is false"
		lines.append("join #%d %s '%s' to '%s': layer %s to %s; %s" % [i + 1, join.kind, join.mark_a, join.mark_b,
				_shown(join.layer_a), _shown(join.layer_b), way])
	lines.append("loops: %d, every join taken both ways (%d of two-way edges alone)" % [loops, two_way_loops])
	var listed: PackedStringArray = PackedStringArray()
	for i: int in one_way_joins:
		listed.append("#%d %s '%s' to '%s'" % [i + 1, layers.joins[i].kind, layers.joins[i].mark_a, layers.joins[i].mark_b])
	lines.append("one-way joins: %s" % ("none" if listed.is_empty() else ", ".join(listed)))


func _layer_name(layer: int) -> StringName:
	return layers.names[layer] if layer >= 0 else &""


static func _shown(layer_name: StringName) -> String:
	return "(none)" if layer_name == &"" else String(layer_name)


# The polygon nearest `point` within `END_REACH`, the first in order on a tie; -1 when none.
func _polygon_near(point: Vector3) -> int:
	var best: int = -1
	var best_d: float = END_REACH
	var plan: Vector2 = Vector2(point.x, point.z)
	for p: int in _boxes.size():
		if not _boxes[p].has_point(plan):
			continue
		var d: float = _distance_to(p, point)
		if d <= best_d and (best < 0 or d < best_d):
			best = p
			best_d = d
	return best


# The distance from `point` to polygon `p` (its fan of triangles).
func _distance_to(p: int, point: Vector3) -> float:
	var first: int = _starts[p]
	var last: int = _starts[p + 1]
	var plan: Vector2 = Vector2(point.x, point.z)
	var best: float = INF
	for k: int in range(first + 1, last - 1):
		var a: Vector3 = _corners[first]
		var b: Vector3 = _corners[k]
		var c: Vector3 = _corners[k + 1]
		var w: Vector3 = _bary(plan, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z))
		if w.x >= -1e-6 and w.y >= -1e-6 and w.z >= -1e-6:
			best = minf(best, absf(a.y * w.x + b.y * w.y + c.y * w.z - point.y))
	for k: int in range(first, last):
		var u: Vector3 = _corners[k]
		var v: Vector3 = _corners[first + (k - first + 1) % (last - first)]
		best = minf(best, point.distance_to(Geometry3D.get_closest_point_to_segment(point, u, v)))
	return best


# Barycentric weights of `p` in the plan triangle a, b, c; NAN weights for one with no area.
static func _bary(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
	var v0: Vector2 = b - a
	var v1: Vector2 = c - a
	var v2: Vector2 = p - a
	var d: float = v0.x * v1.y - v1.x * v0.y
	if absf(d) < 1e-12:
		return Vector3(NAN, NAN, NAN)
	var v: float = (v2.x * v1.y - v1.x * v2.y) / d
	var w: float = (v0.x * v2.y - v2.x * v0.y) / d
	return Vector3(1.0 - v - w, v, w)


# The height of `tri` over plan point `plan`, or NAN when the point is outside it.
static func _height_at(tri: BuilderTriangle, plan: Vector2) -> float:
	var w: Vector3 = _bary(plan, Vector2(tri.a.x, tri.a.z), Vector2(tri.b.x, tri.b.z), Vector2(tri.c.x, tri.c.z))
	if is_nan(w.x) or w.x < -1e-6 or w.y < -1e-6 or w.z < -1e-6:
		return NAN
	return tri.a.y * w.x + tri.b.y * w.y + tri.c.y * w.z


# True when one face of `uppers` covers plan point `plan` above height `y` (`_whole`).
static func _covered(solid: Array[BuilderTriangle], uppers: PackedInt32Array, plan: Vector2, y: float) -> bool:
	for u: int in uppers:
		var h: float = _height_at(solid[u], plan)
		if not is_nan(h) and h > y and _whole(solid, uppers, plan, y, h):
			return true
	return false


# True when faces of `faces` stand at height `h` (above `y`) over every point round plan point
# `plan` at `EDGE_SLACK`, in eight directions (story 090, ruling 20): the face over `plan`, or faces
# running on from it without a step. A point on or within `EDGE_SLACK` of a face's boundary is not
# covered by it, so a higher floor meeting a lower one along one line (a step, a ramp's side) does
# not read as lying over it. The seam between two faces of one surface is covered, since the
# surface runs on across it; another face further up does not cover the first one's edge.
static func _whole(solid: Array[BuilderTriangle], faces: PackedInt32Array, plan: Vector2, y: float, h: float) -> bool:
	for k: int in EDGE_DIRECTIONS:
		var angle: float = TAU * float(k) / float(EDGE_DIRECTIONS)
		if not _runs_on(solid, faces, plan + Vector2(cos(angle), sin(angle)) * EDGE_SLACK, y, h):
			return false
	return true


# True when one of `faces` stands over plan point `plan` above height `y`, within `EDGE_RISE` of
# height `h`: the same surface running on, not another one over or under it.
static func _runs_on(solid: Array[BuilderTriangle], faces: PackedInt32Array, plan: Vector2, y: float, h: float) -> bool:
	for f: int in faces:
		var at: float = _height_at(solid[f], plan)
		if not is_nan(at) and at > y and absf(at - h) <= EDGE_RISE:
			return true
	return false


# The faces of `index` that could hold plan point `plan` or a point within `EDGE_SLACK` of it, so
# `_whole` reads the faces round a point on an index square's border too.
static func _near(index: PlaceFlatIndex, plan: Vector2) -> PackedInt32Array:
	var lo: Vector2i = Vector2i(floori((plan.x - EDGE_SLACK) / CLEAR_SQUARE), floori((plan.y - EDGE_SLACK) / CLEAR_SQUARE))
	var hi: Vector2i = Vector2i(floori((plan.x + EDGE_SLACK) / CLEAR_SQUARE), floori((plan.y + EDGE_SLACK) / CLEAR_SQUARE))
	if lo == hi:
		return index.at(plan)
	var seen: Dictionary[int, bool] = {}
	var out: PackedInt32Array = PackedInt32Array()
	for sx: int in range(lo.x, hi.x + 1):
		for sz: int in range(lo.y, hi.y + 1):
			for i: int in index.at((Vector2(sx, sz) + Vector2(0.5, 0.5)) * CLEAR_SQUARE):
				if not seen.has(i):
					seen[i] = true
					out.append(i)
	out.sort()
	return out


# The nearest of `near` over plan point `plan` above height `y` (by more than a millimetre); -1.
# A face that faces up counts only where it covers the point (`_whole`, ruling 20), so a floor
# whose edge meets the point is passed over; a face that faces down (an underside, a ceiling)
# counts to its edges, as it did before.
static func _nearest_above(solid: Array[BuilderTriangle], near: PackedInt32Array, plan: Vector2, y: float) -> int:
	var heights: Array[Vector2] = []
	for i: int in near:
		var h: float = _height_at(solid[i], plan)
		if not is_nan(h) and h > y + 1e-3:
			heights.append(Vector2(h, float(i)))
	heights.sort()
	for row: Vector2 in heights:
		if solid[int(row.y)].facing().y <= 0.0 or _whole(solid, near, plan, y, row.x):
			return int(row.y)
	return -1


# The index of the highest of `sorted` floors at most `PlaceLayers.LAYER_SLACK` above `y`; 0 below all.
static func _level_of(sorted: PackedFloat64Array, y: float) -> int:
	var out: int = 0
	for i: int in sorted.size():
		if sorted[i] <= y + PlaceLayers.LAYER_SLACK:
			out = i
	return out


# Union-find: the root of `i`, halving the path.
static func _find(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


# Joins the sets of `i` and `j` under the lower root; true when they were apart.
static func _union(parent: PackedInt32Array, i: int, j: int) -> bool:
	var a: int = _find(parent, i)
	var b: int = _find(parent, j)
	if a == b:
		return false
	parent[maxi(a, b)] = mini(a, b)
	return true
