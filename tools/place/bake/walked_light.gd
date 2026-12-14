## The light of walked-only collision (ADR-0001 Amendment 2026-12-14 (e) 2; place pipeline story 087
## ruling 16). A walked-only triangle has no picture and takes no light sample of its own, so after
## the sun splits each of its corners takes the light, sun part and `s` of the drawn grounded surface
## it stands for, interpolated in that drawn triangle, and collision's `face_light` reads what is
## drawn under a figure's feet.
##
## **Which drawn surface.** For a walkable walked triangle (normal y above 0.5): the drawn walkable
## triangle on the corner's vertical nearest it in height, within `reach` above or below, else (a
## walked tread's front edge on its riser's foot line) the nearest drawn walkable triangle within
## `reach` plus `face_back` (story 087 ruling 17). For an
## upright one (a riser, an open side): the nearest drawn grounded triangle facing within 60 degrees
## of it, within `reach` plus `face_back` (the most a drawn face stands back from its walked face).
## A corner with neither fails the bake, naming the call and the position. Drawn triangles of parts
## and sprites are never read. Deterministic: candidates are taken in mesh order, the first of equals.
##
## Example: `PlaceWalkedLight.fill(mesh, triangles, 0.10, 0.10, problems)` after the sun splits.
class_name PlaceWalkedLight
extends RefCounted

## A face whose normal's y is above this is walkable ground (Decision 6, step 5).
const WALKABLE_Y: float = 0.5
## An upright walked face reads drawn faces whose facing is within this of its own (cos 60 degrees).
const FACING_MIN: float = 0.5
## The side of the plan grid the drawn triangles are filed in, metres.
const GRID: float = 0.25
## Inside a triangle in plan within this share of its area (a corner on a shared edge).
const INSIDE_SLACK: float = 1e-5
## The most fault lines written for one call; the rest are counted.
const LINES_PER_CALL: int = 5


## Gives every corner of `mesh` whose builder triangle (in `triangles`) is walked only the light of
## the drawn surface it stands for, as the class notes say. Appends a line per fault to `problems`.
## Returns how many corners took a drawn surface's light.
static func fill(mesh: BakeMesh, triangles: Array[BuilderTriangle], reach: float, face_back: float,
		problems: PackedStringArray) -> int:
	var walked: PackedInt32Array = PackedInt32Array()
	for t: int in mesh.triangle_count():
		if triangles[mesh.sources[t]].walked_only:
			walked.append(t)
	if walked.is_empty():
		return 0
	if reach <= 0.0:
		problems.append("walked light: %d walked-only triangles and no proxy_light_reach (no wear knobs?)" % walked.size())
		return 0
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	var normals: PackedVector3Array = PackedVector3Array()
	normals.resize(mesh.triangle_count())
	for t: int in mesh.triangle_count():
		normals[t] = _normal(mesh, t)
	var grid: Dictionary[Vector2i, PackedInt32Array] = _file_drawn(mesh, triangles, reach + face_back)
	var walk_grid: Dictionary[Vector2i, PackedInt32Array] = {}
	for key: Vector2i in grid:
		var kept: PackedInt32Array = PackedInt32Array()
		for t: int in grid[key]:
			if normals[t].y > WALKABLE_Y:
				kept.append(t)
		walk_grid[key] = kept
	var faults: Dictionary[String, int] = {}
	var filled: int = 0
	for t: int in walked:
		var source: BuilderTriangle = triangles[mesh.sources[t]]
		var own: Vector3 = normals[t]
		var walkable: bool = own.y > WALKABLE_Y
		for k: int in 3:
			var i: int = t * 3 + k
			var p: Vector3 = mesh.corner(t, k)
			var found: Array = _on_vertical(mesh, walk_grid, p, reach) if walkable \
					else _nearest_facing(mesh, grid, normals, p, own, reach + face_back)
			if found.is_empty() and walkable:
				# A walked tread's front edge stands on the riser's foot line, up to `face_back` in front
				# of the drawn tread's worn front: it takes the nearest drawn walkable face's light.
				found = _nearest_facing(mesh, grid, normals, p, Vector3.UP, reach + face_back)
			if found.is_empty():
				var label: String = source.call_label()
				faults[label] = faults.get(label, 0) + 1
				if faults[label] <= LINES_PER_CALL:
					problems.append("walked light: %s corner at (%.2f, %.2f, %.2f) has no drawn %s surface within %.2f m"
							% [label, p.x, p.y, p.z, "walkable" if walkable else "facing", reach if walkable else reach + face_back])
				continue
			var d: int = found[0]
			var w: Vector3 = found[1]
			var sky: Color = Color(0, 0, 0, 1)
			var sun: Color = Color(0, 0, 0, 1)
			var share: float = 0.0
			for m: int in 3:
				var j: int = d * 3 + m
				var weight: float = w[m]
				sky += Color(mesh.corner_sky[j].r * weight, mesh.corner_sky[j].g * weight, mesh.corner_sky[j].b * weight, 0.0)
				sun += Color(mesh.corner_sun[j].r * weight, mesh.corner_sun[j].g * weight, mesh.corner_sun[j].b * weight, 0.0)
				share += mesh.corner_share[j] * weight
			mesh.corner_sky[i] = Color(sky.r, sky.g, sky.b, 1.0)
			mesh.corner_sun[i] = Color(sun.r, sun.g, sun.b, 1.0)
			mesh.corner_share[i] = share
			filled += 1
	for label: String in faults:
		if faults[label] > LINES_PER_CALL:
			problems.append("walked light: %s: %d more corners with no drawn surface" % [label, faults[label] - LINES_PER_CALL])
	return filled


# Files every drawn grounded triangle (no part, no sprite, not walked) in the plan grid cells its
# plan box, grown by `grow`, touches.
static func _file_drawn(mesh: BakeMesh, triangles: Array[BuilderTriangle], grow: float) -> Dictionary[Vector2i, PackedInt32Array]:
	var grid: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = triangles[mesh.sources[t]]
		if tri.walked_only or tri.part >= 0 or tri.is_sprite() or not PlaceShaderTable.is_grounded(tri.shader):
			continue
		var a: Vector3 = mesh.corner(t, 0)
		var b: Vector3 = mesh.corner(t, 1)
		var c: Vector3 = mesh.corner(t, 2)
		var lo: Vector2i = Vector2i(floori((minf(a.x, minf(b.x, c.x)) - grow) / GRID), floori((minf(a.z, minf(b.z, c.z)) - grow) / GRID))
		var hi: Vector2i = Vector2i(floori((maxf(a.x, maxf(b.x, c.x)) + grow) / GRID), floori((maxf(a.z, maxf(b.z, c.z)) + grow) / GRID))
		for x: int in range(lo.x, hi.x + 1):
			for z: int in range(lo.y, hi.y + 1):
				var key: Vector2i = Vector2i(x, z)
				if not grid.has(key):
					grid[key] = PackedInt32Array()
				grid[key].append(t)
	return grid


# The drawn walkable triangle on `p`'s vertical nearest it in height within `reach`, and its corner
# weights at `p`: [triangle, Vector3 weights], or [] for none. `walk_grid` holds only the drawn
# walkable triangles, in mesh order.
static func _on_vertical(mesh: BakeMesh, walk_grid: Dictionary[Vector2i, PackedInt32Array], p: Vector3, reach: float) -> Array:
	var best: Array = []
	var best_dy: float = INF
	var positions: PackedVector3Array = mesh.positions
	var corners: PackedInt32Array = mesh.corners
	for t: int in walk_grid.get(Vector2i(floori(p.x / GRID), floori(p.z / GRID)), PackedInt32Array()):
		var a: Vector3 = positions[corners[t * 3]]
		var b: Vector3 = positions[corners[t * 3 + 1]]
		var c: Vector3 = positions[corners[t * 3 + 2]]
		var w: Vector3 = _plan_weights(a, b, c, p)
		if w.x < -INSIDE_SLACK or w.y < -INSIDE_SLACK or w.z < -INSIDE_SLACK:
			continue
		var y: float = a.y * w.x + b.y * w.y + c.y * w.z
		var dy: float = absf(y - p.y)
		if dy <= reach and dy < best_dy:
			best_dy = dy
			best = [t, w]
	return best


# The drawn triangle facing within `FACING_MIN` of `own` nearest `p` within `reach`, and its corner
# weights at the nearest point: [triangle, Vector3 weights], or [] for none.
static func _nearest_facing(mesh: BakeMesh, grid: Dictionary[Vector2i, PackedInt32Array], normals: PackedVector3Array,
		p: Vector3, own: Vector3, reach: float) -> Array:
	var best: Array = []
	var best_d: float = INF
	var positions: PackedVector3Array = mesh.positions
	var corners: PackedInt32Array = mesh.corners
	for t: int in grid.get(Vector2i(floori(p.x / GRID), floori(p.z / GRID)), PackedInt32Array()):
		if normals[t].dot(own) < FACING_MIN:
			continue
		var a: Vector3 = positions[corners[t * 3]]
		var b: Vector3 = positions[corners[t * 3 + 1]]
		var c: Vector3 = positions[corners[t * 3 + 2]]
		var q: Vector3 = _closest_on_triangle(a, b, c, p)
		var d: float = p.distance_to(q)
		if d <= reach and d < best_d:
			best_d = d
			best = [t, _weights(a, b, c, q)]
	return best


# The unit normal of mesh triangle `t` (its front face), or zero.
static func _normal(mesh: BakeMesh, t: int) -> Vector3:
	var n: Vector3 = (mesh.corner(t, 2) - mesh.corner(t, 0)).cross(mesh.corner(t, 1) - mesh.corner(t, 0))
	return n.normalized() if n.length_squared() > 0.0 else Vector3.ZERO


# The corner weights of `p` in triangle a, b, c seen in plan (x, z); (-1, -1, -1) for none.
static func _plan_weights(a: Vector3, b: Vector3, c: Vector3, p: Vector3) -> Vector3:
	var det: float = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
	if absf(det) < 1e-12:
		return Vector3(-1, -1, -1)
	var wa: float = ((b.z - c.z) * (p.x - c.x) + (c.x - b.x) * (p.z - c.z)) / det
	var wb: float = ((c.z - a.z) * (p.x - c.x) + (a.x - c.x) * (p.z - c.z)) / det
	return Vector3(wa, wb, 1.0 - wa - wb)


# The corner weights of `q`, a point of triangle a, b, c, clamped into it.
static func _weights(a: Vector3, b: Vector3, c: Vector3, q: Vector3) -> Vector3:
	var v0: Vector3 = b - a
	var v1: Vector3 = c - a
	var v2: Vector3 = q - a
	var d00: float = v0.dot(v0)
	var d01: float = v0.dot(v1)
	var d11: float = v1.dot(v1)
	var d20: float = v2.dot(v0)
	var d21: float = v2.dot(v1)
	var den: float = d00 * d11 - d01 * d01
	if absf(den) < 1e-12:
		return Vector3(1, 0, 0)
	var wb: float = clampf((d11 * d20 - d01 * d21) / den, 0.0, 1.0)
	var wc: float = clampf((d00 * d21 - d01 * d20) / den, 0.0, 1.0 - wb)
	return Vector3(1.0 - wb - wc, wb, wc)


# The point of triangle a, b, c nearest `p`.
static func _closest_on_triangle(a: Vector3, b: Vector3, c: Vector3, p: Vector3) -> Vector3:
	var n: Vector3 = (b - a).cross(c - a)
	if n.length_squared() > 0.0:
		var on_plane: Vector3 = p - n.normalized() * (p - a).dot(n.normalized())
		var w: Vector3 = _unclamped(a, b, c, on_plane)
		if w.x >= 0.0 and w.y >= 0.0 and w.z >= 0.0:
			return on_plane
	var best: Vector3 = Geometry3D.get_closest_point_to_segment(p, a, b)
	for edge: Array in [[b, c], [c, a]]:
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, edge[0], edge[1])
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


# The unclamped corner weights of `q` on the plane of a, b, c.
static func _unclamped(a: Vector3, b: Vector3, c: Vector3, q: Vector3) -> Vector3:
	var v0: Vector3 = b - a
	var v1: Vector3 = c - a
	var v2: Vector3 = q - a
	var d00: float = v0.dot(v0)
	var d01: float = v0.dot(v1)
	var d11: float = v1.dot(v1)
	var den: float = d00 * d11 - d01 * d01
	if absf(den) < 1e-12:
		return Vector3(-1, -1, -1)
	var wb: float = (d11 * v2.dot(v0) - d01 * v2.dot(v1)) / den
	var wc: float = (d00 * v2.dot(v1) - d01 * v2.dot(v0)) / den
	return Vector3(1.0 - wb - wc, wb, wc)
