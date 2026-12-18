## The bake's open-edge check (story 087 ruling 38): names a crack in the drawn surface, so one
## fails the bake rather than showing as a line of whatever lies behind it.
##
## **An open edge** is an edge of the welded mesh used by one drawn triangle (not walked-only, not
## a sprite, not a card, not a waterfall's face) whose two ends are not both on one side of the place's outer bound (the box, in x and
## z, round every drawn vertex). Much of the place is open on purpose: a ground's hole under the
## court's paving, a paving slab's rim, a dirt patch laid on a floor. **A crack** is an open edge
## beside which another open edge's vertex lies, nearer than `CRACK_REACH` and farther than that
## from both its ends, without sharing it, on an open edge of its own running along it (within
## `ALONG_COS`): two faces that should meet along it each end at their
## own line (the gate court's rampart cut the walkway top in 0.5 m columns and its court face in
## 1.0 m columns, then moved each corner on its own, so the walkway edge's middle vertex stood 4.3
## mm off the face's top edge and the camera saw through). The weld joins and splits anything
## nearer than its tolerance, so what it leaves this near is a crack. One line a crack.
##
## A cut-out card is left out with the sprites (story 032 ruling 9): it is open by nature, and two
## leaf cards that pass within `CRACK_REACH` of each other are not a crack.
##
## Example: `for line: String in PlaceOpenEdges.faults(mesh, triangles): report.fail(line)`.
class_name PlaceOpenEdges
extends RefCounted

## How near, in metres, another open edge's vertex may lie to an open edge before the two are a
## crack: above the weld's tolerance, under the least gap a builder call leaves on purpose.
const CRACK_REACH: float = 0.02
## The least cosine between the edge and an open edge from the vertex beside it for a crack: the two
## faces' edges run along each other (a T-junction), not across (a dirt patch's rim over another's).
const ALONG_COS: float = 0.94
## How near, in metres, a vertex is to the outer bound's side to be on it.
const BOUND_NEAR: float = 1e-4
## The side, in metres, of the grid the open edges' vertices are sorted into for the search.
const BUCKET: float = 1.0


## Returns true when builder triangle `t` is drawn masonry or ground: not walked-only, not a sprite,
## not a cut-out card and not a waterfall's face (story 030: a sheet of water is open by nature).
static func drawn(t: BuilderTriangle) -> bool:
	return not t.walked_only and not t.is_sprite() and not t.is_card() and not t.is_fall()


## Returns one line for each crack in `mesh` (welded from `triangles`), in edge order: the edge,
## the call that drew it, the vertex beside it, its call and how far off it lies.
static func faults(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> PackedStringArray:
	var users: Dictionary[Vector2i, int] = {}
	var first: Dictionary[Vector2i, int] = {}
	var lo: Vector2 = Vector2(INF, INF)
	var hi: Vector2 = Vector2(-INF, -INF)
	for t: int in mesh.triangle_count():
		if not drawn(triangles[mesh.sources[t]]):
			continue
		for k: int in 3:
			var a: int = mesh.corners[t * 3 + k]
			var b: int = mesh.corners[t * 3 + (k + 1) % 3]
			var p: Vector3 = mesh.positions[a]
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.z))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.z))
			var key: Vector2i = Vector2i(mini(a, b), maxi(a, b))
			users[key] = users.get(key, 0) + 1
			if not first.has(key):
				first[key] = t
	var open: Array[Vector2i] = []
	var owner: Dictionary[int, int] = {}
	var ends: Dictionary[int, PackedInt32Array] = {}
	var buckets: Dictionary[Vector3i, PackedInt32Array] = {}
	for key: Vector2i in users:
		if users[key] != 1 or _on_bound(mesh.positions[key.x], mesh.positions[key.y], lo, hi):
			continue
		open.append(key)
		for v: int in [key.x, key.y]:
			if not ends.has(v):
				ends[v] = PackedInt32Array()
			ends[v].append(key.y if v == key.x else key.x)
			if owner.has(v):
				continue
			owner[v] = first[key]
			var cell: Vector3i = Vector3i((mesh.positions[v] / BUCKET).floor())
			if not buckets.has(cell):
				buckets[cell] = PackedInt32Array()
			buckets[cell].append(v)
	open.sort()
	var lines: PackedStringArray = PackedStringArray()
	for key: Vector2i in open:
		var a: Vector3 = mesh.positions[key.x]
		var b: Vector3 = mesh.positions[key.y]
		var near: int = -1
		var near_off: float = INF
		var from: Vector3i = Vector3i(((a.min(b) - Vector3.ONE * CRACK_REACH) / BUCKET).floor())
		var to: Vector3i = Vector3i(((a.max(b) + Vector3.ONE * CRACK_REACH) / BUCKET).floor())
		for x: int in range(from.x, to.x + 1):
			for y: int in range(from.y, to.y + 1):
				for z: int in range(from.z, to.z + 1):
					for v: int in buckets.get(Vector3i(x, y, z), PackedInt32Array()):
						if v == key.x or v == key.y or not _runs_along(mesh, v, ends[v], (b - a).normalized()):
							continue
						var p: Vector3 = mesh.positions[v]
						var foot: Vector3 = Geometry3D.get_closest_point_to_segment(p, a, b)
						var off: float = p.distance_to(foot)
						if off < CRACK_REACH and foot.distance_to(a) > CRACK_REACH and foot.distance_to(b) > CRACK_REACH \
								and (off < near_off or (off == near_off and v < near)):
							near = v
							near_off = off
		if near >= 0:
			lines.append("open edges: a crack along %s to %s of %s: the vertex at %s of %s lies %.4f m off it, unshared"
					% [_text(a), _text(b), triangles[mesh.sources[first[key]]].call_label(), _text(mesh.positions[near]),
					triangles[mesh.sources[owner[near]]].call_label(), near_off])
	return lines


# True when `a` and `b` both lie on one side of the outer bound `lo` to `hi` (x, z).
static func _on_bound(a: Vector3, b: Vector3, lo: Vector2, hi: Vector2) -> bool:
	for side: Array in [[0, lo.x], [0, hi.x], [2, lo.y], [2, hi.y]]:
		var axis: int = side[0]
		if absf(a[axis] - float(side[1])) < BOUND_NEAR and absf(b[axis] - float(side[1])) < BOUND_NEAR:
			return true
	return false


# True when one of the open edges from vertex `v` to `others` runs along unit direction `along`.
static func _runs_along(mesh: BakeMesh, v: int, others: PackedInt32Array, along: Vector3) -> bool:
	for w: int in others:
		var d: Vector3 = mesh.positions[w] - mesh.positions[v]
		if d.length_squared() > 0.0 and absf(d.normalized().dot(along)) >= ALONG_COS:
			return true
	return false


# A point as text, to the millimetre.
static func _text(p: Vector3) -> String:
	return "(%.3f, %.3f, %.3f)" % [p.x, p.y, p.z]
