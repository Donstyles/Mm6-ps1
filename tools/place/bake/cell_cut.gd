## Step 3 of the bake, and step 9's rule for which cell a triangle goes to (ADR-0001 Decision 6).
## A cell is a square of the place's grid, `cell_size` on a side, counted from the place's
## origin, half-open: [k x size, (k+1) x size) on x and on z, holding every height.
##
## **Cut.** Every triangle that crosses a border line is cut along it: the planes x = k x size
## first, lowest first, then z = k x size. In each plane's pass every edge that crosses it is cut
## once, for every triangle on it, at a new vertex worked from the edge's two ends taken in the
## order of their ids in the vertex table, and set exactly on the plane. The crossing edges are
## cut in id order, so the new ids do not depend on the order the triangles came in; a border
## edge is cut at the same point for the cells on both sides, and no cut leaves a vertex on
## another triangle's edge. A corner lying on the plane is never moved.
##
## **Which cell.** After the cut each triangle lies in one closed square; it goes to the cell
## that holds its middle, so a triangle lying in a border plane (a wall on x = 64 m) goes to
## one cell only.
##
## Example: `PlaceCellCut.cut(mesh, knobs.cell_size)`, then `PlaceCellCut.cells(mesh, size)`.
class_name PlaceCellCut
extends RefCounted

## The axes cut along, in order: x, then z.
const AXES: Array[int] = [Vector3.AXIS_X, Vector3.AXIS_Z]


## Cuts every triangle of `mesh` that crosses a border of a `cell_size` square; the new vertices
## are counted in `mesh.cut_vertices`.
static func cut(mesh: BakeMesh, cell_size: float) -> void:
	if mesh.positions.is_empty():
		return
	for axis: int in AXES:
		var low: float = INF
		var high: float = -INF
		for p: Vector3 in mesh.positions:
			low = minf(low, p[axis])
			high = maxf(high, p[axis])
		for k: int in range(int(ceil(low / cell_size)), int(floor(high / cell_size)) + 1):
			_cut_plane(mesh, axis, k * cell_size)


## Returns the cell (x, z) that holds triangle `t`'s middle.
static func cell_of(mesh: BakeMesh, t: int, cell_size: float) -> Vector2i:
	var mid: Vector3 = mesh.middle(t)
	return Vector2i(int(floor(mid.x / cell_size)), int(floor(mid.z / cell_size)))


## Returns each cell's triangles, cells sorted by x then z, triangles in
## mesh order.
static func cells(mesh: BakeMesh, cell_size: float) -> Dictionary[Vector2i, PackedInt32Array]:
	var found: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.triangle_count():
		var cell: Vector2i = cell_of(mesh, t, cell_size)
		if not found.has(cell):
			found[cell] = PackedInt32Array()
		found[cell].append(t)
	var keys: Array[Vector2i] = []
	for cell: Vector2i in found:
		keys.append(cell)
	keys.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	var out: Dictionary[Vector2i, PackedInt32Array] = {}
	for cell: Vector2i in keys:
		out[cell] = found[cell]
	return out


static func _cut_plane(mesh: BakeMesh, axis: int, at: float) -> void:
	var side: PackedInt32Array = PackedInt32Array()
	side.resize(mesh.positions.size())
	var any_low: bool = false
	var any_high: bool = false
	for v: int in mesh.positions.size():
		var value: float = mesh.positions[v][axis]
		side[v] = -1 if value < at else (1 if value > at else 0)
		any_low = any_low or side[v] < 0
		any_high = any_high or side[v] > 0
	if not (any_low and any_high):
		return
	var crossing: Dictionary[Vector2i, int] = {}
	for t: int in mesh.triangle_count():
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			if side[i] * side[j] < 0:
				crossing[Vector2i(mini(i, j), maxi(i, j))] = -1
	if crossing.is_empty():
		return
	var edges: Array[Vector2i] = []
	for edge: Vector2i in crossing:
		edges.append(edge)
	edges.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	for edge: Vector2i in edges:
		crossing[edge] = mesh.positions.size()
		mesh.positions.append(_cut_point(mesh.positions[edge.x], mesh.positions[edge.y], axis, at))
		mesh.cut_vertices += 1
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	for t: int in mesh.triangle_count():
		var tri: PackedInt32Array = mesh.corners.slice(t * 3, t * 3 + 3)
		for piece: PackedInt32Array in _pieces(tri, side, crossing):
			corners.append_array(piece)
			sources.append(mesh.sources[t])
	mesh.corners = corners
	mesh.sources = sources


## The pieces of `tri` on either side of the plane, keeping its corner order's facing.
static func _pieces(tri: PackedInt32Array, side: PackedInt32Array,
		crossing: Dictionary[Vector2i, int]) -> Array[PackedInt32Array]:
	for k: int in 3:
		var a: int = tri[k]
		var b: int = tri[(k + 1) % 3]
		var c: int = tri[(k + 2) % 3]
		if side[a] == 0 and side[b] * side[c] < 0:
			var r: int = crossing[Vector2i(mini(b, c), maxi(b, c))]
			return [PackedInt32Array([a, b, r]), PackedInt32Array([a, r, c])] as Array[PackedInt32Array]
		if side[a] != 0 and side[a] * side[b] < 0 and side[a] * side[c] < 0:
			var p: int = crossing[Vector2i(mini(a, b), maxi(a, b))]
			var q: int = crossing[Vector2i(mini(a, c), maxi(a, c))]
			return [PackedInt32Array([a, p, q]), PackedInt32Array([p, b, c]),
					PackedInt32Array([p, c, q])] as Array[PackedInt32Array]
	return [tri] as Array[PackedInt32Array]


## The point where edge `lo`-`hi` (in vertex-table order) meets the plane, worked in 64-bit
## floats and set exactly on it.
static func _cut_point(lo: Vector3, hi: Vector3, axis: int, at: float) -> Vector3:
	var t: float = (at - float(lo[axis])) / (float(hi[axis]) - float(lo[axis]))
	var out: Vector3 = Vector3(float(lo.x) + (float(hi.x) - lo.x) * t, float(lo.y) + (float(hi.y) - lo.y) * t,
			float(lo.z) + (float(hi.z) - lo.z) * t)
	out[axis] = at
	return out
