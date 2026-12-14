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
const EDGE_GRID: float = 1.0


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
			if triangles[t].walked_only == walked:
				points.append_array(PackedVector3Array([triangles[t].a, triangles[t].b, triangles[t].c]))
				at.append(t)
		var welded: PackedInt32Array = _weld_points(points, mesh)
		for n: int in at.size():
			for k: int in 3:
				ids[at[n] * 3 + k] = welded[n * 3 + k]
	for t: int in triangles.size():
		var a: int = ids[t * 3]
		var b: int = ids[t * 3 + 1]
		var c: int = ids[t * 3 + 2]
		if not triangles[t].is_sprite() and (a == b or b == c or c == a):
			mesh.collapsed += 1
			continue
		mesh.corners.append_array(PackedInt32Array([a, b, c]))
		mesh.sources.append(t)
	mesh.weld_vertex_count = mesh.positions.size()
	var sprites: Dictionary[int, bool] = {}
	for t: int in triangles.size():
		if triangles[t].is_sprite():
			sprites[t] = true
	var walked_vertex: PackedByteArray = PackedByteArray()
	walked_vertex.resize(mesh.positions.size())
	for t: int in mesh.triangle_count():
		if triangles[mesh.sources[t]].walked_only:
			for k: int in 3:
				walked_vertex[mesh.corners[t * 3 + k]] = 1
	_split_t_junctions(mesh, sprites, walked_vertex)
	return mesh


## The largest absolute coordinate of `p`.
static func largest(p: Vector3) -> float:
	return maxf(absf(p.x), maxf(absf(p.y), absf(p.z)))


static func _weld_points(points: PackedVector3Array, mesh: BakeMesh) -> PackedInt32Array:
	var order: Array[int] = []
	var top: float = 0.0
	for i: int in points.size():
		order.append(i)
		top = maxf(top, largest(points[i]))
	order.sort_custom(func(i: int, j: int) -> bool: return _before(points[i], points[j], i, j))
	var grid: float = tolerance_at(top)
	var buckets: Dictionary[Vector3i, PackedInt32Array] = {}
	var ids: PackedInt32Array = PackedInt32Array()
	ids.resize(points.size())
	for i: int in order:
		var p: Vector3 = points[i]
		var key: Vector3i = _key(p, grid)
		var found: int = -1
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				for dz: int in [-1, 0, 1]:
					var near: Vector3i = key + Vector3i(dx, dy, dz)
					if not buckets.has(near):
						continue
					for v: int in buckets[near]:
						var q: Vector3 = mesh.positions[v]
						if (found < 0 or v < found) and _distance(p, q) < tolerance_at(maxf(largest(p), largest(q))):
							found = v
		if found >= 0:
			ids[i] = found
			mesh.welded += 1
			continue
		found = mesh.positions.size()
		mesh.positions.append(p)
		if not buckets.has(key):
			buckets[key] = PackedInt32Array()
		buckets[key].append(found)
		ids[i] = found
	return ids


# Splits every edge at the vertices lying on it; a triangle whose source is in `sprites` passes
# through whole.
static func _split_t_junctions(mesh: BakeMesh, sprites: Dictionary[int, bool],
		walked_vertex: PackedByteArray = PackedByteArray()) -> void:
	var buckets: Dictionary[Vector3i, PackedInt32Array] = {}
	for v: int in mesh.positions.size():
		var key: Vector3i = _key(mesh.positions[v], EDGE_GRID)
		if not buckets.has(key):
			buckets[key] = PackedInt32Array()
		buckets[key].append(v)
	var on_edge: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.triangle_count():
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			var edge: Vector2i = Vector2i(mini(i, j), maxi(i, j))
			if not on_edge.has(edge):
				on_edge[edge] = _vertices_on(mesh, edge, buckets, walked_vertex)
				mesh.t_splits += on_edge[edge].size()
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	for t: int in mesh.triangle_count():
		if sprites.has(mesh.sources[t]):
			corners.append_array(mesh.corners.slice(t * 3, t * 3 + 3))
			sources.append(mesh.sources[t])
			continue
		# A piece is [x, y, z] and, for each edge x-y, y-z, z-x, the vertices inside it in that
		# direction. Split at the vertex on the first such edge nearest its start.
		var first: PackedInt32Array = PackedInt32Array([mesh.corners[t * 3], mesh.corners[t * 3 + 1],
				mesh.corners[t * 3 + 2]])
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
				sources.append(mesh.sources[t])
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


## The vertices inside edge `from`-`to`, in that direction.
static func _along(on_edge: Dictionary[Vector2i, PackedInt32Array], from: int, to: int) -> PackedInt32Array:
	var list: PackedInt32Array = on_edge.get(Vector2i(mini(from, to), maxi(from, to)), PackedInt32Array())
	if from < to:
		return list.duplicate()
	var reversed: PackedInt32Array = list.duplicate()
	reversed.reverse()
	return reversed


## The vertices strictly inside `edge` within the tolerance, sorted along it from its lower id.
static func _vertices_on(mesh: BakeMesh, edge: Vector2i,
		buckets: Dictionary[Vector3i, PackedInt32Array], walked_vertex: PackedByteArray = PackedByteArray()) -> PackedInt32Array:
	var kind: int = walked_vertex[edge.x] if edge.x < walked_vertex.size() else 0
	var a: Vector3 = mesh.positions[edge.x]
	var b: Vector3 = mesh.positions[edge.y]
	var span: float = _distance(a, b)
	var keys: Dictionary[Vector3i, bool] = {}
	var steps: int = int(ceil(span / (EDGE_GRID * 0.5))) + 1
	for s: int in steps + 1:
		var at: Vector3 = a.lerp(b, float(s) / float(steps))
		var key: Vector3i = _key(at, EDGE_GRID)
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				for dz: int in [-1, 0, 1]:
					keys[key + Vector3i(dx, dy, dz)] = true
	var found: Array[Vector2] = []
	var length_sq: float = _dot(b - a, b - a)
	if length_sq == 0.0:
		return PackedInt32Array()
	for key: Vector3i in keys:
		if not buckets.has(key):
			continue
		for v: int in buckets[key]:
			if v == edge.x or v == edge.y or (v < walked_vertex.size() and walked_vertex[v] != kind):
				continue
			var p: Vector3 = mesh.positions[v]
			var t: float = _dot(p - a, b - a) / length_sq
			if t <= 0.0 or t >= 1.0:
				continue
			var foot: Vector3 = Vector3(a.x + (float(b.x) - a.x) * t, a.y + (float(b.y) - a.y) * t,
					a.z + (float(b.z) - a.z) * t)
			var tolerance: float = tolerance_at(maxf(largest(p), maxf(largest(a), largest(b))))
			if _distance(p, foot) < tolerance:
				found.append(Vector2(t, v))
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
