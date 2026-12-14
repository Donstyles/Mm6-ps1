## Steps 5 and 7 of the bake (ADR-0001 Decision 6): edges across which `s` changes are split until
## none is longer than `sun_share_edge`, on walkable ground first (normal y above 0.5), and later
## on every other grounded surface; light and `s` are baked at the new vertices.
##
## **A narrow soft edge** (story 018, second rework). Where the thing casting the shadow is near (an
## arch ring over its vault, a parapet over its walkway), the sun's soft edge is far narrower than
## `sun_share_edge`, so one edge jumps from sun to shade and the interpolated light draws the
## lattice's triangles: a staircase. So an edge across which `s` changes by more than
## `sun_share_step` is split on until it is no longer than `sun_share_least`. A wide soft edge (open
## ground, a far wall) changes `s` gently and is left at `sun_share_edge`. An edge with a buried end
## (ground run in under a wall, never seen; `PlaceLightBake.vertex_buried`) is left to the first
## rule alone.
##
## **How an edge is split.** Each round marks every target edge across a change and longer than
## the figure, then, for shape, the longest edge of every triangle with a marked edge, until no
## more are marked (longest-edge bisection). Each marked edge is split once, for every triangle
## on it, at its middle worked from its two ends in vertex-id order, the edges taken in id order,
## so no vertex is left on another triangle's edge and the new ids do not depend on triangle
## order. A triangle keeps its front-face order and its builder triangle. A split never leaves a
## cell's closed square, so cells keep their triangles' squares; their triangle lists from the cut
## are rebuilt by step 9.
##
## Example: `PlaceSunSplit.split(mesh, triangles, light, knobs.sun_share_edge, true)`.
class_name PlaceSunSplit
extends RefCounted

## Which triangles `longest_change_edge` looks at: walkable grounded ones.
const WALKABLE: int = 0
## Which triangles `longest_change_edge` looks at: every grounded one.
const ANY: int = 1
## The most rounds a split runs before it stops and says so.
const MAX_ROUNDS: int = 64



## Returns the longest edge of a `which` triangle (`WALKABLE` or `ANY`) whose two ends have
## different `s`, in metres; 0 when there is none.
static func longest_change_edge(mesh: BakeMesh, triangles: Array[BuilderTriangle], which: int) -> float:
	var longest: float = 0.0
	for t: int in mesh.triangle_count():
		if not _target(triangles[mesh.sources[t]], which == WALKABLE):
			continue
		for k: int in 3:
			if mesh.corner_share[t * 3 + k] != mesh.corner_share[t * 3 + (k + 1) % 3]:
				longest = maxf(longest, mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)))
	return longest


## Returns the largest change of `s` across an edge longer than `least` of a `which` triangle, leaving
## out edges with a buried end when `light` is given; 0 when there is none.
static func largest_jump(mesh: BakeMesh, triangles: Array[BuilderTriangle], which: int, least: float,
		light: PlaceLightBake = null) -> float:
	var largest: float = 0.0
	for t: int in mesh.triangle_count():
		if not _target(triangles[mesh.sources[t]], which == WALKABLE):
			continue
		for k: int in 3:
			var change: float = absf(mesh.corner_share[t * 3 + k] - mesh.corner_share[t * 3 + (k + 1) % 3])
			if change <= largest or mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)) <= least:
				continue
			if light != null and (light.vertex_buried(mesh.corners[t * 3 + k])
					or light.vertex_buried(mesh.corners[t * 3 + (k + 1) % 3])):
				continue
			largest = change
	return largest


## Splits every edge of a target triangle (walkable when `walkable`, else every grounded one)
## across which `s` changes until none is longer than `edge`, and every edge across which `s` changes
## by more than `step` until none is longer than `least`, baking `light` at the new vertices. The
## defaults (`step` 1, so never) are story 008's split alone.
## Returns how many vertices it added; -1 when it stopped at `MAX_ROUNDS` with edges left.
static func split(mesh: BakeMesh, triangles: Array[BuilderTriangle], light: PlaceLightBake, edge: float,
		walkable: bool, step: float = 1.0, least: float = 0.0) -> int:
	var added: int = 0
	for round_number: int in MAX_ROUNDS:
		var marked: Dictionary[Vector2i, int] = {}
		for t: int in mesh.triangle_count():
			if not _target(triangles[mesh.sources[t]], walkable):
				continue
			for k: int in 3:
				var i: int = mesh.corners[t * 3 + k]
				var j: int = mesh.corners[t * 3 + (k + 1) % 3]
				var change: float = absf(mesh.corner_share[t * 3 + k] - mesh.corner_share[t * 3 + (k + 1) % 3])
				var length: float = mesh.positions[i].distance_to(mesh.positions[j])
				var steep: bool = change > step and length > least and not light.vertex_buried(i) \
						and not light.vertex_buried(j)
				if (change > 0.0 and length > edge) or steep:
					marked[_key(i, j)] = -1
		if marked.is_empty():
			return added
		close_longest(mesh, marked)
		var keys: Array[Vector2i] = []
		for key: Vector2i in marked:
			keys.append(key)
		keys.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
		for key: Vector2i in keys:
			marked[key] = mesh.positions.size()
			var lo: Vector3 = mesh.positions[key.x]
			var hi: Vector3 = mesh.positions[key.y]
			mesh.positions.append(Vector3((float(lo.x) + float(hi.x)) * 0.5, (float(lo.y) + float(hi.y)) * 0.5,
					(float(lo.z) + float(hi.z)) * 0.5))
			added += 1
		var corners: PackedInt32Array = PackedInt32Array()
		var sources: PackedInt32Array = PackedInt32Array()
		for t: int in mesh.triangle_count():
			var pieces: Array[PackedInt32Array] = []
			refine(mesh.corners.slice(t * 3, t * 3 + 3), marked, mesh.positions, pieces)
			for piece: PackedInt32Array in pieces:
				corners.append_array(piece)
				sources.append(mesh.sources[t])
		mesh.corners = corners
		mesh.sources = sources
		light.bake(mesh, triangles)
	return -1


# True for a grounded triangle, walkable (normal y above 0.5) when `walkable`.
static func _target(triangle: BuilderTriangle, walkable: bool) -> bool:
	if not PlaceShaderTable.is_grounded(triangle.shader) or not triangle.offsets.is_empty():
		return false
	return not walkable or triangle.facing().y > 0.5


static func _key(i: int, j: int) -> Vector2i:
	return Vector2i(mini(i, j), maxi(i, j))


## Marks the longest edge of every triangle of `mesh` with an edge in `marked` (as -1), until no edge
## is added, so a split keeps triangles well shaped (longest-edge bisection). The haze cuts use it too.
static func close_longest(mesh: BakeMesh, marked: Dictionary[Vector2i, int]) -> void:
	var on_edge: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.triangle_count():
		for k: int in 3:
			var key: Vector2i = _key(mesh.corners[t * 3 + k], mesh.corners[t * 3 + (k + 1) % 3])
			if not on_edge.has(key):
				on_edge[key] = PackedInt32Array()
			on_edge[key].append(t)
	var work: Array[int] = []
	for key: Vector2i in marked:
		for t: int in on_edge.get(key, PackedInt32Array()):
			work.append(t)
	while not work.is_empty():
		var t: int = work.pop_back()
		var longest: Vector2i = _longest(mesh.corners.slice(t * 3, t * 3 + 3), mesh.positions)
		if marked.has(longest):
			continue
		marked[longest] = -1
		for other: int in on_edge.get(longest, PackedInt32Array()):
			work.append(other)


# The longest edge of `tri` as a key; a tie goes to the lower key.
static func _longest(tri: PackedInt32Array, positions: PackedVector3Array) -> Vector2i:
	var best: Vector2i = Vector2i(-1, -1)
	var best_length: float = -1.0
	for k: int in 3:
		var key: Vector2i = _key(tri[k], tri[(k + 1) % 3])
		var length: float = positions[key.x].distance_squared_to(positions[key.y])
		if length > best_length or (length == best_length and (key.x < best.x or (key.x == best.x and key.y < best.y))):
			best = key
			best_length = length
	return best


## Splits `tri` at its edges in `marked` (each mapped to its new vertex id), the longest first,
## keeping its corner order, and appends the pieces to `out`. The haze cuts use it too.
static func refine(tri: PackedInt32Array, marked: Dictionary[Vector2i, int], positions: PackedVector3Array,
		out: Array[PackedInt32Array]) -> void:
	var best: int = -1
	var best_key: Vector2i = Vector2i(-1, -1)
	var best_length: float = -1.0
	for k: int in 3:
		var key: Vector2i = _key(tri[k], tri[(k + 1) % 3])
		if not marked.has(key):
			continue
		var length: float = positions[key.x].distance_squared_to(positions[key.y])
		if length > best_length or (length == best_length and (key.x < best_key.x or (key.x == best_key.x and key.y < best_key.y))):
			best = k
			best_key = key
			best_length = length
	if best < 0:
		out.append(tri)
		return
	var x: int = tri[best]
	var y: int = tri[(best + 1) % 3]
	var z: int = tri[(best + 2) % 3]
	var m: int = marked[best_key]
	refine(PackedInt32Array([x, m, z]), marked, positions, out)
	refine(PackedInt32Array([m, y, z]), marked, positions, out)
