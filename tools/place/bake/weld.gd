## Step 2 of the bake (ADR-0001 Decision 6): every builder triangle's corners go into one vertex
## table, corners closer than the weld tolerance are one vertex, and a vertex closer than it to
## another triangle's edge, and not one of its ends, splits that edge there.
##
## **The tolerance** is relative: the larger of 1e-5 m and four float32 steps at the largest
## coordinate involved (the largest absolute coordinate of the two points compared, or of the
## point and the edge's ends).
##
## **Order.** Corners are welded in position order (x, then y, then z), each joining the vertex
## with the lowest id within the tolerance, so the vertex table does not depend on the order the
## triangles came in. A split makes no new vertex: the edge is cut at the vertex that lies on it,
## for every triangle on that edge, and the triangle is split from its opposite corner, at the
## nearest such vertex first.
##
## **Sprites** (story 006b). A triangle the builder marks as a sprite (`BuilderTriangle.is_sprite`)
## has every corner at its centre and no area; the weld keeps it whatever its area, never counts
## it collapsed and never splits it, so it reaches the cell holding its centre. Any other triangle
## left with two equal corners is dropped and counted in `BakeMesh.collapsed`.
##
## **Walked-only triangles** (ADR-0001 Amendment 2026-12-14 (e)) weld among themselves after the
## drawn ones: no vertex is shared between the two, and neither splits the other's edges, so the
## drawn mesh is what it would be without them.
##
## Example: `var mesh := PlaceWeld.weld(builder.triangles())`, then `PlaceCellCut.cut(mesh, size)`.
class_name PlaceWeld
extends RefCounted

## The least tolerance, in metres.
const LEAST: float = 1e-5
## How many float32 steps at the largest coordinate make the tolerance.
const STEPS: float = 4.0
## The side of the coarse grid used to find vertices near an edge, in metres.
const EDGE_GRID: float = 0.25
## The weld buckets' integer key: x times `WELD_X`, plus y times `WELD_Y`, plus z (cells far apart
## may share a key, which only adds candidates to compare).
const WELD_X: int = 1 << 40
const WELD_Y: int = 1 << 20
## An edge's key: its lower vertex id times this, plus the higher.
const EDGE_KEY: int = 1 << 31


## The vertices in cells of `EDGE_GRID` (larger when the place is too wide for the key), each cell
## under a key no other cell shares, with the largest weld tolerance of any vertex.
class EdgeGrid:
	extends RefCounted

	## Cell indices are offset by this, so each axis's index fits in its 21 bits of the key.
	const OFFSET: int = 1 << 20
	const SPAN_Y: int = 1 << 21
	const SPAN_X: int = 1 << 42

	## Side of a cell, in metres.
	var side: float = EDGE_GRID
	## The largest weld tolerance of any vertex, and the margin an edge's box is grown by.
	var tolerance: float = LEAST
	var reach: float = LEAST
	## Each cell's vertex ids, ascending.
	var cells: Dictionary[int, PackedInt32Array] = {}

	func _init(positions: PackedVector3Array) -> void:
		var top: float = 0.0
		for p: Vector3 in positions:
			top = maxf(top, PlaceWeld.largest(p))
		tolerance = PlaceWeld.tolerance_at(top)
		reach = tolerance * 2.0
		side = maxf(EDGE_GRID, (top + 1.0) * 4.0 / float(OFFSET))
		for v: int in positions.size():
			var p: Vector3 = positions[v]
			var key: int = (int(floor(p.x / side)) + OFFSET) * SPAN_X + (int(floor(p.y / side)) + OFFSET) * SPAN_Y \
					+ int(floor(p.z / side)) + OFFSET
			if cells.has(key):
				cells[key].append(v)
			else:
				cells[key] = PackedInt32Array([v])


## Returns the weld tolerance for points whose largest absolute coordinate is `largest`.
static func tolerance_at(largest: float) -> float:
	var size: float = absf(largest)
	if size == 0.0:
		return LEAST
	var exponent: int = int(floor(log(size) / log(2.0)))
	while pow(2.0, exponent) > size:
		exponent -= 1
	while pow(2.0, exponent + 1) <= size:
		exponent += 1
	return maxf(LEAST, STEPS * pow(2.0, exponent - 23))


## Welds `triangles` into a new mesh and splits its T-junctions; the counts are on the mesh.
static func weld(triangles: Array[BuilderTriangle]) -> BakeMesh:
	var mesh: BakeMesh = BakeMesh.new()
	# Drawn triangles weld first, then walked-only ones among themselves (ADR-0001 Amendment
	# 2026-12-14 (e)): the two never share a vertex, so neither splits the other's edges.
	var ids: PackedInt32Array = PackedInt32Array()
	ids.resize(triangles.size() * 3)
	for walked: bool in [false, true]:
		var points: PackedVector3Array = PackedVector3Array()
		var at: PackedInt32Array = PackedInt32Array()
		for t: int in triangles.size():
			var tri: BuilderTriangle = triangles[t]
			if tri.walked_only == walked:
				points.append(tri.a)
				points.append(tri.b)
				points.append(tri.c)
				at.append(t)
		var welded: PackedInt32Array = _weld_points(points, mesh)
		for n: int in at.size():
			var base: int = at[n] * 3
			ids[base] = welded[n * 3]
			ids[base + 1] = welded[n * 3 + 1]
			ids[base + 2] = welded[n * 3 + 2]
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	var sprites: Dictionary[int, bool] = {}
	for t: int in triangles.size():
		var a: int = ids[t * 3]
		var b: int = ids[t * 3 + 1]
		var c: int = ids[t * 3 + 2]
		var sprite: bool = triangles[t].is_sprite()
		if sprite:
			sprites[t] = true
		elif a == b or b == c or c == a:
			mesh.collapsed += 1
			continue
		corners.append(a)
		corners.append(b)
		corners.append(c)
		sources.append(t)
	mesh.corners = corners
	mesh.sources = sources
	mesh.weld_vertex_count = mesh.positions.size()
	var walked_vertex: PackedByteArray = PackedByteArray()
	walked_vertex.resize(mesh.positions.size())
	for t: int in sources.size():
		if triangles[sources[t]].walked_only:
			walked_vertex[corners[t * 3]] = 1
			walked_vertex[corners[t * 3 + 1]] = 1
			walked_vertex[corners[t * 3 + 2]] = 1
	_split_t_junctions(mesh, sprites, walked_vertex)
	return mesh


## The largest absolute coordinate of `p`.
static func largest(p: Vector3) -> float:
	return maxf(absf(p.x), maxf(absf(p.y), absf(p.z)))


# Joins each point to the lowest vertex id within the tolerance, in position order (`_before`).
# The order is a native sort of (x, y, z, index), the order `_before` gives; the buckets are the
# tolerance grid's cells under an integer key, and every vertex in the 27 cells round a point is
# compared, so a key shared by two cells only adds candidates.
static func _weld_points(points: PackedVector3Array, mesh: BakeMesh) -> PackedInt32Array:
	var count: int = points.size()
	var keyed: PackedVector4Array = PackedVector4Array()
	keyed.resize(count)
	var top: float = 0.0
	for i: int in count:
		var p: Vector3 = points[i]
		keyed[i] = Vector4(p.x, p.y, p.z, i)
		top = maxf(top, largest(p))
	keyed.sort()
	var grid: float = tolerance_at(top)
	var offsets: PackedInt64Array = PackedInt64Array()
	for dx: int in [-1, 0, 1]:
		for dy: int in [-1, 0, 1]:
			for dz: int in [-1, 0, 1]:
				offsets.append(dx * WELD_X + dy * WELD_Y + dz)
	var buckets: Dictionary[int, PackedInt32Array] = {}
	var positions: PackedVector3Array = mesh.positions
	var welded: int = 0
	var ids: PackedInt32Array = PackedInt32Array()
	ids.resize(count)
	for n: int in count:
		var i: int = int(keyed[n].w)
		var p: Vector3 = points[i]
		var key: int = int(floor(p.x / grid)) * WELD_X + int(floor(p.y / grid)) * WELD_Y + int(floor(p.z / grid))
		var found: int = -1
		for offset: int in offsets:
			var list: PackedInt32Array = buckets.get(key + offset, PackedInt32Array())
			for v: int in list:
				if found >= 0 and v >= found:
					continue
				var q: Vector3 = positions[v]
				var dx: float = float(p.x) - q.x
				var dy: float = float(p.y) - q.y
				var dz: float = float(p.z) - q.z
				var d: float = sqrt(dx * dx + dy * dy + dz * dz)
				if d < grid and d < tolerance_at(maxf(largest(p), largest(q))):
					found = v
		if found >= 0:
			ids[i] = found
			welded += 1
			continue
		found = positions.size()
		positions.append(p)
		if buckets.has(key):
			buckets[key].append(found)
		else:
			buckets[key] = PackedInt32Array([found])
		ids[i] = found
	mesh.positions = positions
	mesh.welded += welded
	return ids


# Splits every edge at the vertices lying on it; a triangle whose source is in `sprites` passes
# through whole.
static func _split_t_junctions(mesh: BakeMesh, sprites: Dictionary[int, bool],
		walked_vertex: PackedByteArray = PackedByteArray()) -> void:
	var positions: PackedVector3Array = mesh.positions
	var grid: EdgeGrid = EdgeGrid.new(positions)
	var on_edge: Dictionary[int, PackedInt32Array] = {}
	var mesh_corners: PackedInt32Array = mesh.corners
	var mesh_sources: PackedInt32Array = mesh.sources
	var splits: int = 0
	for n: int in mesh_corners.size():
		var i: int = mesh_corners[n]
		var j: int = mesh_corners[n + 1 if n % 3 != 2 else n - 2]
		var edge: int = _edge_key(i, j)
		if not on_edge.has(edge):
			var list: PackedInt32Array = _vertices_on(positions, mini(i, j), maxi(i, j), grid, walked_vertex)
			on_edge[edge] = list
			splits += list.size()
	mesh.t_splits += splits
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	for t: int in mesh_sources.size():
		var x0: int = mesh_corners[t * 3]
		var x1: int = mesh_corners[t * 3 + 1]
		var x2: int = mesh_corners[t * 3 + 2]
		if sprites.has(mesh_sources[t]) or (on_edge[_edge_key(x0, x1)].is_empty()
				and on_edge[_edge_key(x1, x2)].is_empty() and on_edge[_edge_key(x2, x0)].is_empty()):
			# A sprite passes whole, and so does a triangle with nothing on its edges (welded
			# triangles have three different corners, so it is not collapsed).
			corners.append(x0)
			corners.append(x1)
			corners.append(x2)
			sources.append(mesh_sources[t])
			continue
		# A piece is [x, y, z] and, for each edge x-y, y-z, z-x, the vertices inside it in that
		# direction. Split at the vertex on the first such edge nearest its start.
		var first: PackedInt32Array = PackedInt32Array([x0, x1, x2])
		var stack: Array[Array] = [[first, _along(on_edge, first[0], first[1]),
				_along(on_edge, first[1], first[2]), _along(on_edge, first[2], first[0])]]
		while not stack.is_empty():
			var piece: Array = stack.pop_back()
			var tri: PackedInt32Array = piece[0]
			if tri[0] == tri[1] or tri[1] == tri[2] or tri[2] == tri[0]:
				mesh.collapsed += 1
				continue
			var k: int = 0
			while k < 3 and (piece[k + 1] as PackedInt32Array).is_empty():
				k += 1
			if k == 3:
				corners.append_array(tri)
				sources.append(mesh_sources[t])
				continue
			var x: int = tri[k]
			var y: int = tri[(k + 1) % 3]
			var z: int = tri[(k + 2) % 3]
			var on_xy: PackedInt32Array = piece[k + 1]
			var on_yz: PackedInt32Array = piece[(k + 1) % 3 + 1]
			var on_zx: PackedInt32Array = piece[(k + 2) % 3 + 1]
			var v: int = on_xy[0]
			stack.append([PackedInt32Array([v, y, z]), on_xy.slice(1), on_yz, PackedInt32Array()])
			stack.append([PackedInt32Array([x, v, z]), PackedInt32Array(), PackedInt32Array(), on_zx])
	mesh.corners = corners
	mesh.sources = sources


# The key of the edge between vertices `i` and `j`, either way round.
static func _edge_key(i: int, j: int) -> int:
	return mini(i, j) * EDGE_KEY + maxi(i, j)


## The vertices inside edge `from`-`to`, in that direction.
static func _along(on_edge: Dictionary[int, PackedInt32Array], from: int, to: int) -> PackedInt32Array:
	var list: PackedInt32Array = on_edge.get(_edge_key(from, to), PackedInt32Array())
	if from < to:
		return list.duplicate()
	var reversed: PackedInt32Array = list.duplicate()
	reversed.reverse()
	return reversed


## The vertices strictly inside edge `lo`-`hi` (`lo` the lower id) within the tolerance, sorted
## along it from `lo`. Candidates are the vertices of every `EdgeGrid` cell the edge's box, grown
## by twice the largest tolerance, touches; a vertex within the tolerance of the edge is in one.
static func _vertices_on(positions: PackedVector3Array, lo: int, hi: int, grid: EdgeGrid,
		walked_vertex: PackedByteArray = PackedByteArray()) -> PackedInt32Array:
	var kind: int = walked_vertex[lo] if lo < walked_vertex.size() else 0
	var a: Vector3 = positions[lo]
	var b: Vector3 = positions[hi]
	var ba: Vector3 = b - a
	var length_sq: float = _dot(ba, ba)
	if length_sq == 0.0:
		return PackedInt32Array()
	var a_size: float = largest(a)
	var b_size: float = largest(b)
	var found: Array[Vector2] = []
	var grow: float = grid.reach
	var side: float = grid.side
	var x0: int = int(floor((minf(a.x, b.x) - grow) / side))
	var x1: int = int(floor((maxf(a.x, b.x) + grow) / side))
	var y0: int = int(floor((minf(a.y, b.y) - grow) / side))
	var y1: int = int(floor((maxf(a.y, b.y) + grow) / side))
	var z0: int = int(floor((minf(a.z, b.z) - grow) / side))
	var z1: int = int(floor((maxf(a.z, b.z) + grow) / side))
	var cells: Dictionary[int, PackedInt32Array] = grid.cells
	var walked_size: int = walked_vertex.size()
	for kx: int in range(x0, x1 + 1):
		for ky: int in range(y0, y1 + 1):
			var row: int = (kx + EdgeGrid.OFFSET) * EdgeGrid.SPAN_X + (ky + EdgeGrid.OFFSET) * EdgeGrid.SPAN_Y + EdgeGrid.OFFSET
			for kz: int in range(z0, z1 + 1):
				var list: PackedInt32Array = cells.get(row + kz, PackedInt32Array())
				for v: int in list:
					if v == lo or v == hi or (v < walked_size and walked_vertex[v] != kind):
						continue
					var p: Vector3 = positions[v]
					var t: float = _dot(p - a, ba) / length_sq
					if t <= 0.0 or t >= 1.0:
						continue
					var foot: Vector3 = Vector3(a.x + (float(b.x) - a.x) * t, a.y + (float(b.y) - a.y) * t,
							a.z + (float(b.z) - a.z) * t)
					var d: float = _distance(p, foot)
					if d < grid.tolerance and d < tolerance_at(maxf(largest(p), maxf(a_size, b_size))):
						found.append(Vector2(t, v))
	if found.is_empty():
		return PackedInt32Array()
	found.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	var out: PackedInt32Array = PackedInt32Array()
	for item: Vector2 in found:
		out.append(int(item.y))
	return out


static func _key(p: Vector3, side: float) -> Vector3i:
	return Vector3i(int(floor(p.x / side)), int(floor(p.y / side)), int(floor(p.z / side)))


static func _distance(p: Vector3, q: Vector3) -> float:
	var dx: float = float(p.x) - q.x
	var dy: float = float(p.y) - q.y
	var dz: float = float(p.z) - q.z
	return sqrt(dx * dx + dy * dy + dz * dz)


static func _dot(p: Vector3, q: Vector3) -> float:
	return float(p.x) * q.x + float(p.y) * q.y + float(p.z) * q.z


## Position order: x, then y, then z, then the corner's index.
static func _before(p: Vector3, q: Vector3, i: int, j: int) -> bool:
	if p.x != q.x:
		return p.x < q.x
	if p.y != q.y:
		return p.y < q.y
	if p.z != q.z:
		return p.z < q.z
	return i < j
