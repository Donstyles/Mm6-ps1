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
## **Cards never drive it** (story 032 ruling 13). The change of `s` an edge is marked for is read in
## the light's `solid_share`, the `s` the solid faces alone give (no leaf card's shade), so a card's
## shadow edge cuts no ground; the `s` that is baked at each vertex still reads the cards. A plant's
## own triangles (its cards and wood) are never a target: they keep the vertices they were built with.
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
## different `s`, in metres; 0 when there is none. With `light` (whose corner state is the mesh's)
## the `s` read is its `solid_share`, as the split reads it: a card's shade is no change.
static func longest_change_edge(mesh: BakeMesh, triangles: Array[BuilderTriangle], which: int,
		light: PlaceLightBake = null) -> float:
	var share: PackedFloat32Array = _split_share(mesh, light)
	var longest: float = 0.0
	for t: int in mesh.triangle_count():
		if not _target(triangles[mesh.sources[t]], which == WALKABLE):
			continue
		for k: int in 3:
			if share[t * 3 + k] != share[t * 3 + (k + 1) % 3]:
				longest = maxf(longest, mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)))
	return longest


## Returns the largest change of `s` across an edge longer than `least` of a `which` triangle, leaving
## out edges with a buried end when `light` is given, and then reading its `solid_share` as the split
## does; 0 when there is none.
static func largest_jump(mesh: BakeMesh, triangles: Array[BuilderTriangle], which: int, least: float,
		light: PlaceLightBake = null) -> float:
	var share: PackedFloat32Array = _split_share(mesh, light)
	var largest: float = 0.0
	for t: int in mesh.triangle_count():
		if not _target(triangles[mesh.sources[t]], which == WALKABLE):
			continue
		for k: int in 3:
			var change: float = absf(share[t * 3 + k] - share[t * 3 + (k + 1) % 3])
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
##
## **Only what a round changed is worked again** (story 080). The rounds, the edges they mark and the
## mesh they leave are those of baking every corner again after each round; `SplitWork` says how.
static func split(mesh: BakeMesh, triangles: Array[BuilderTriangle], light: PlaceLightBake, edge: float,
		walkable: bool, step: float = 1.0, least: float = 0.0) -> int:
	if not light.has_state_for(mesh):
		light.bake(mesh, triangles)
	var work: SplitWork = SplitWork.new(mesh, triangles, light, walkable)
	return work.run(edge, step, least)


# The `s` per corner the split's edge search reads: `light`'s `solid_share` when it is of `mesh`,
# else the mesh's own.
static func _split_share(mesh: BakeMesh, light: PlaceLightBake) -> PackedFloat32Array:
	if light != null and light.has_state_for(mesh) and light.solid_share.size() == mesh.corners.size():
		return light.solid_share
	return mesh.corner_share


# True for a grounded triangle, walkable (normal y above 0.5) when `walkable`.
static func _target(triangle: BuilderTriangle, walkable: bool) -> bool:
	return Edges.target(triangle, walkable)


# The key of the edge between vertices `i` and `j`: the lower id first.
static func _key(i: int, j: int) -> Vector2i:
	return Edges.edge_key(i, j)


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
	return Edges.longest(tri, positions)


## Splits `tri` at its edges in `marked` (each mapped to its new vertex id), the longest first,
## keeping its corner order, and appends the pieces to `out`. The haze cuts use it too.
static func refine(tri: PackedInt32Array, marked: Dictionary[Vector2i, int], positions: PackedVector3Array,
		out: Array[PackedInt32Array]) -> void:
	Edges.refine(tri, marked, positions, out)


## The edge helpers `split` and `SplitWork` share (story 084): a leaf inner class, so `SplitWork`
## calls `Edges.x()` and no inner class names `PlaceSunSplit`, its outer class, as a value
## (tests/README.md, leak traps). The outer statics of the same names hand on to these.
class Edges:
	extends RefCounted

	# True for a grounded triangle, walkable (normal y above 0.5) when `walkable`. Never a plant's
	# own (its cards and its wood; story 032 ruling 13): a tree keeps the light of the vertices it
	# was built with, and no shadow edge across a leaf or a branch is cut finer.
	static func target(triangle: BuilderTriangle, walkable: bool) -> bool:
		if not PlaceShaderTable.is_grounded(triangle.shader) or not triangle.offsets.is_empty() or triangle.plant >= 0:
			return false
		return not walkable or triangle.facing().y > 0.5

	# The key of the edge between vertices `i` and `j`: the lower id first.
	static func edge_key(i: int, j: int) -> Vector2i:
		return Vector2i(mini(i, j), maxi(i, j))

	# The longest edge of `tri` as a key; a tie goes to the lower key.
	static func longest(tri: PackedInt32Array, positions: PackedVector3Array) -> Vector2i:
		var best: Vector2i = Vector2i(-1, -1)
		var best_length: float = -1.0
		for k: int in 3:
			var key: Vector2i = edge_key(tri[k], tri[(k + 1) % 3])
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
			var key: Vector2i = edge_key(tri[k], tri[(k + 1) % 3])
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


## The work of one `split` (story 080): the same rounds, marks and mesh as baking every corner again
## after each round, at the cost of what each round changed.
##
## - A triangle split is replaced, in the mesh's order, by its pieces; until the end the pieces are
##   kept as a tree (`parent`, `kids`) and the mesh is written once, leaves in order.
## - A vertex's builder triangles never change once it exists (a split keeps every corner of the
##   triangle it splits), so its smoothed normal and its light never change: a piece's corner at an
##   old vertex takes its parent's light; a new vertex is sampled with the builder triangles of the
##   edge it splits.
## - A buried corner's fill is worked again only where a round changed the triangles at its vertex,
##   or a corner it reads changed. A corner filled in round r is filled from the darkest of the corners
##   next to it with the least round (open corners 0), the lower in mesh order on a tie; that is the
##   bake's fill, round by round.
## - A triangle is marked again only when it is new or a corner's light changed; any other kept every
##   mark it had, and had none, or it would have been split.
class SplitWork:
	extends RefCounted

	var mesh: BakeMesh = null
	var triangles: Array[BuilderTriangle] = []
	var light: PlaceLightBake = null
	## Per builder triangle: its facing, 1 when grounded, 1 when a target of this split.
	var facing: PackedVector3Array = PackedVector3Array()
	var grounded: PackedByteArray = PackedByteArray()
	var target: PackedByteArray = PackedByteArray()
	## How many triangles the mesh had: the slots 0 to `original` - 1 are its triangles, in order.
	var original: int = 0
	## Per slot (a triangle of the mesh or a piece of one): its vertices, builder triangle, whether
	## it is still in the mesh, the slot it was cut from (-1 for the mesh's) and its place among
	## those pieces (for the mesh's, its index).
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	var alive: PackedByteArray = PackedByteArray()
	var parent: PackedInt32Array = PackedInt32Array()
	var place: PackedInt32Array = PackedInt32Array()
	## Per slot that was cut: its pieces, in order.
	var kids: Dictionary[int, PackedInt32Array] = {}
	## Per corner of a slot: its own sample's light and whether it started buried, its light after the
	## fill and the fill round (`PlaceLightBake.fill_round`).
	var raw_share: PackedFloat32Array = PackedFloat32Array()
	var raw_sky: PackedColorArray = PackedColorArray()
	var raw_sun: PackedColorArray = PackedColorArray()
	var raw_buried: PackedByteArray = PackedByteArray()
	var share: PackedFloat32Array = PackedFloat32Array()
	## Per corner: `PlaceLightBake.solid_share`, which the marks read.
	var solid: PackedFloat32Array = PackedFloat32Array()
	var sky: PackedColorArray = PackedColorArray()
	var sun: PackedColorArray = PackedColorArray()
	var rounds: PackedByteArray = PackedByteArray()
	## Per vertex: the slots in the mesh that use it.
	var at: Dictionary[int, PackedInt32Array] = {}

	var _limit: float = 0.0
	## Per new vertex: the builder triangles of the edge it splits, ascending, once each.
	var _new_sources: Dictionary[int, PackedInt32Array] = {}


	## Takes `mesh`, lit by `light` (whose corner state is the mesh's), for a split of walkable
	## targets when `walkable`, else of every grounded one.
	func _init(of_mesh: BakeMesh, of_triangles: Array[BuilderTriangle], of_light: PlaceLightBake, walkable: bool) -> void:
		mesh = of_mesh
		triangles = of_triangles
		light = of_light
		_limit = cos(deg_to_rad(light.knobs.smooth_degrees))
		var count: int = triangles.size()
		facing.resize(count)
		grounded.resize(count)
		target.resize(count)
		for u: int in count:
			var t: BuilderTriangle = triangles[u]
			facing[u] = t.facing()
			grounded[u] = 1 if PlaceShaderTable.is_grounded(t.shader) else 0
			target[u] = 1 if Edges.target(t, walkable) else 0
		original = mesh.triangle_count()
		corners = mesh.corners.duplicate()
		sources = mesh.sources.duplicate()
		alive.resize(original)
		alive.fill(1)
		parent.resize(original)
		parent.fill(-1)
		place.resize(original)
		for s: int in original:
			place[s] = s
		raw_share = light.raw_share.duplicate()
		raw_sky = light.raw_sky.duplicate()
		raw_sun = light.raw_sun.duplicate()
		raw_buried = light.raw_buried.duplicate()
		share = mesh.corner_share.duplicate()
		solid = light.solid_share.duplicate()
		sky = mesh.corner_sky.duplicate()
		sun = mesh.corner_sun.duplicate()
		rounds = light.fill_round.duplicate()
		for c: int in corners.size():
			var v: int = corners[c]
			if not at.has(v):
				at[v] = PackedInt32Array()
			at[v].append(c / 3)


	## Runs the rounds (see `PlaceSunSplit.split`), writes the mesh and the light's corner state, and
	## returns the vertices added, or -1 when `MAX_ROUNDS` left edges marked.
	func run(edge: float, step: float, least: float) -> int:
		var added: int = 0
		var dirty: PackedInt32Array = PackedInt32Array()
		dirty.resize(original)
		for s: int in original:
			dirty[s] = s
		var cut: bool = false
		for round_number: int in MAX_ROUNDS:
			var marked: Dictionary[Vector2i, int] = _marks(dirty, edge, step, least)
			if marked.is_empty():
				if cut:
					_write()
				return added
			_close(marked)
			var keys: Array[Vector2i] = []
			for key: Vector2i in marked:
				keys.append(key)
			keys.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
			var to_cut: Dictionary[int, bool] = {}
			for key: Vector2i in keys:
				var m: int = mesh.positions.size()
				marked[key] = m
				var lo: Vector3 = mesh.positions[key.x]
				var hi: Vector3 = mesh.positions[key.y]
				mesh.positions.append(Vector3((float(lo.x) + float(hi.x)) * 0.5, (float(lo.y) + float(hi.y)) * 0.5,
						(float(lo.z) + float(hi.z)) * 0.5))
				added += 1
				var found: Dictionary[int, bool] = {}
				for s: int in _on_edge(key.x, key.y):
					found[sources[s]] = true
					to_cut[s] = true
				var list: PackedInt32Array = PackedInt32Array(found.keys())
				list.sort()
				_new_sources[m] = list
			var slots: PackedInt32Array = PackedInt32Array(to_cut.keys())
			slots.sort()
			dirty = PackedInt32Array()
			var touched: Dictionary[int, bool] = {}
			for s: int in slots:
				_cut(s, marked, dirty, touched)
			cut = true
			for s: int in _fill(touched):
				dirty.append(s)
		_write()
		return -1


	# Marks every edge of a target slot among `dirty` that the split's two rules take.
	func _marks(dirty: PackedInt32Array, edge: float, step: float, least: float) -> Dictionary[Vector2i, int]:
		var marked: Dictionary[Vector2i, int] = {}
		for s: int in dirty:
			if alive[s] == 0 or target[sources[s]] == 0:
				continue
			for k: int in 3:
				var c: int = s * 3 + k
				var d: int = s * 3 + (k + 1) % 3
				var i: int = corners[c]
				var j: int = corners[d]
				var change: float = absf(solid[c] - solid[d])
				var length: float = mesh.positions[i].distance_to(mesh.positions[j])
				var steep: bool = change > step and length > least and not light.vertex_buried(i) \
						and not light.vertex_buried(j)
				if (change > 0.0 and length > edge) or steep:
					marked[Edges.edge_key(i, j)] = -1
		return marked


	# The slots in the mesh with the edge from vertex `i` to `j`.
	func _on_edge(i: int, j: int) -> PackedInt32Array:
		var out: PackedInt32Array = PackedInt32Array()
		for s: int in at.get(i, PackedInt32Array()):
			if corners[s * 3] == j or corners[s * 3 + 1] == j or corners[s * 3 + 2] == j:
				out.append(s)
		return out


	# `PlaceSunSplit.close_longest` over the slots: marks the longest edge of every slot with a marked
	# edge until none is added. The closure is one set, whatever the order.
	func _close(marked: Dictionary[Vector2i, int]) -> void:
		var work: PackedInt32Array = PackedInt32Array()
		for key: Vector2i in marked:
			work.append_array(_on_edge(key.x, key.y))
		while not work.is_empty():
			var s: int = work[work.size() - 1]
			work.remove_at(work.size() - 1)
			var longest: Vector2i = Edges.longest(corners.slice(s * 3, s * 3 + 3), mesh.positions)
			if marked.has(longest):
				continue
			marked[longest] = -1
			work.append_array(_on_edge(longest.x, longest.y))


	# Cuts slot `s` at its marked edges into pieces (new slots, appended to `made`), each corner
	# taking its light, and adds the vertices whose triangles changed to `touched`.
	func _cut(s: int, marked: Dictionary[Vector2i, int], made: PackedInt32Array, touched: Dictionary[int, bool]) -> void:
		var tri: PackedInt32Array = corners.slice(s * 3, s * 3 + 3)
		var pieces: Array[PackedInt32Array] = []
		Edges.refine(tri, marked, mesh.positions, pieces)
		var src: int = sources[s]
		var list: PackedInt32Array = PackedInt32Array()
		var black: Color = Color(0, 0, 0, 1)
		for p: int in pieces.size():
			var n: int = alive.size()
			list.append(n)
			made.append(n)
			alive.append(1)
			parent.append(s)
			place.append(p)
			sources.append(src)
			for k: int in 3:
				var w: int = pieces[p][k]
				corners.append(w)
				var from: int = tri.find(w)
				if from >= 0:
					raw_share.append(raw_share[s * 3 + from])
					raw_sky.append(raw_sky[s * 3 + from])
					raw_sun.append(raw_sun[s * 3 + from])
					raw_buried.append(raw_buried[s * 3 + from])
				elif grounded[src] == 1:
					var sample: Array = light.sample_at(w, mesh.positions[w],
							light.normal_at(triangles, _new_sources[w], src))
					raw_sky.append(sample[1])
					raw_sun.append(sample[2])
					raw_share.append(sample[3])
					raw_buried.append(1 if sample[4] else 0)
				else:
					raw_share.append(0.0)
					raw_sky.append(black)
					raw_sun.append(black)
					raw_buried.append(0)
				var c: int = n * 3 + k
				if from >= 0:
					solid.append(solid[s * 3 + from])
				elif grounded[src] == 1 and raw_buried[c] == 0:
					solid.append(light.sample_at(w, mesh.positions[w],
							light.normal_at(triangles, _new_sources[w], src))[5])
				else:
					solid.append(raw_share[c])
				share.append(raw_share[c])
				sky.append(raw_sky[c])
				sun.append(raw_sun[c])
				rounds.append(PlaceLightBake.NEVER_FILLED if raw_buried[c] == 1 else 0)
				if not at.has(w):
					at[w] = PackedInt32Array()
				at[w].append(n)
				touched[w] = true
		kids[s] = list
		alive[s] = 0
		for k: int in 3:
			var v: int = tri[k]
			touched[v] = true
			var slots: PackedInt32Array = at[v]
			var keep: PackedInt32Array = PackedInt32Array()
			for t: int in slots:
				if t != s:
					keep.append(t)
			at[v] = keep


	# Works the fill again for every buried corner at a vertex of `touched`, and on for every buried
	# corner that reads one whose light or round changed, until none changes; one no round fills then
	# takes the last round's light of its own piece (`PlaceLightBake.last_fill`). Returns the slots
	# whose corners' light changed.
	func _fill(touched: Dictionary[int, bool]) -> PackedInt32Array:
		var queue: PackedInt32Array = PackedInt32Array()
		var queued: Dictionary[int, bool] = {}
		for v: int in touched:
			_queue_buried_at(v, queue, queued)
		var changed: Dictionary[int, bool] = {}
		# The corners no round filled when they were worked: the last round's, once the rest is settled.
		var unfilled: Dictionary[int, bool] = {}
		while not queue.is_empty():
			var c: int = queue[queue.size() - 1]
			queue.remove_at(queue.size() - 1)
			queued.erase(c)
			if alive[c / 3] == 0:
				continue
			var found: PackedInt32Array = _darkest(c)
			var r: int = found[0]
			var best: int = found[1]
			var new_share: float = raw_share[c] if best < 0 else share[best]
			var new_solid: float = raw_share[c] if best < 0 else solid[best]
			var new_sky: Color = raw_sky[c] if best < 0 else sky[best]
			var new_sun: Color = raw_sun[c] if best < 0 else sun[best]
			if best < 0:
				unfilled[c] = true
			if r == rounds[c] and new_share == share[c] and new_sky == sky[c] and new_sun == sun[c] \
					and new_solid == solid[c]:
				continue
			rounds[c] = r
			solid[c] = new_solid
			share[c] = new_share
			sky[c] = new_sky
			sun[c] = new_sun
			changed[c / 3] = true
			var s: int = c / 3
			for k: int in 3:
				var w: int = corners[s * 3 + k]
				if w != corners[c]:
					_queue_buried_at(w, queue, queued)
		for c: int in unfilled:
			# The last round (story 093 ruling 8): the light of an open point of its own piece. It is
			# asked only of a corner the settled rounds left unfilled, as a whole bake asks it.
			var slot: int = c / 3
			if alive[slot] == 0 or rounds[c] != PlaceLightBake.NEVER_FILLED:
				continue
			var last: Array = light.last_fill(triangles[sources[slot]], mesh.positions[corners[slot * 3]],
					mesh.positions[corners[slot * 3 + 1]], mesh.positions[corners[slot * 3 + 2]], c % 3)
			if last.is_empty():
				continue
			rounds[c] = PlaceLightBake.LAST_ROUND
			sky[c] = last[1]
			sun[c] = last[2]
			share[c] = last[3]
			solid[c] = last[5]
			changed[slot] = true
		return PackedInt32Array(changed.keys())


	# Queues every buried corner at vertex `v`.
	func _queue_buried_at(v: int, queue: PackedInt32Array, queued: Dictionary[int, bool]) -> void:
		for t: int in at.get(v, PackedInt32Array()):
			for k: int in 3:
				var c: int = t * 3 + k
				if corners[c] == v and raw_buried[c] == 1 and not queued.has(c):
					queued[c] = true
					queue.append(c)


	# The fill of buried corner `c`: `[round, corner it takes its light from]`, or
	# `[NEVER_FILLED, -1]` when no round fills it. A corner of the last round (`LAST_ROUND`) is no
	# open neighbour: it is over `FILL_ROUNDS` and passed by.
	func _darkest(c: int) -> PackedInt32Array:
		var v: int = corners[c]
		var own: Vector3 = facing[sources[c / 3]]
		var least: int = PlaceLightBake.NEVER_FILLED
		var best_light: float = INF
		var ties: PackedInt32Array = PackedInt32Array()
		for t: int in at.get(v, PackedInt32Array()):
			var src: int = sources[t]
			if grounded[src] == 0 or facing[src].dot(own) < _limit:
				continue
			for k: int in 3:
				var j: int = t * 3 + k
				if corners[j] == v:
					continue
				var r: int = rounds[j]
				if r >= PlaceLightBake.FILL_ROUNDS:
					continue
				var value: float = PlaceLightBake._brightness(sky[j]) + PlaceLightBake._brightness(sun[j]) * share[j]
				if r < least or (r == least and value < best_light):
					least = r
					best_light = value
					ties = PackedInt32Array([j])
				elif r == least and value == best_light:
					ties.append(j)
		if ties.is_empty():
			return PackedInt32Array([PlaceLightBake.NEVER_FILLED, -1])
		return PackedInt32Array([least + 1, _first(ties)])


	# The first of corners `ties` in the mesh's order, or any when they hold the same light.
	func _first(ties: PackedInt32Array) -> int:
		var best: int = ties[0]
		var same: bool = true
		for j: int in ties:
			if share[j] != share[best] or sky[j] != sky[best] or sun[j] != sun[best]:
				same = false
		if same:
			return best
		var best_path: PackedInt32Array = _path(best / 3)
		for n: int in range(1, ties.size()):
			var j: int = ties[n]
			var path: PackedInt32Array = _path(j / 3)
			if _before(path, j % 3, best_path, best % 3):
				best = j
				best_path = path
		return best


	# The places from the mesh's triangle down to slot `s`.
	func _path(s: int) -> PackedInt32Array:
		var out: PackedInt32Array = PackedInt32Array()
		while s >= 0:
			out.append(place[s])
			s = parent[s]
		out.reverse()
		return out


	# True when corner `k` of the slot at `path` comes before corner `other_k` of the slot at `other`.
	static func _before(path: PackedInt32Array, k: int, other: PackedInt32Array, other_k: int) -> bool:
		for n: int in mini(path.size(), other.size()):
			if path[n] != other[n]:
				return path[n] < other[n]
		if path.size() != other.size():
			return path.size() < other.size()
		return k < other_k


	# Writes the mesh, leaves in order, and the light's corner state of it.
	func _write() -> void:
		var mesh_corners: PackedInt32Array = PackedInt32Array()
		var mesh_sources: PackedInt32Array = PackedInt32Array()
		var out_share: PackedFloat32Array = PackedFloat32Array()
		var out_sky: PackedColorArray = PackedColorArray()
		var out_sun: PackedColorArray = PackedColorArray()
		var out_raw_share: PackedFloat32Array = PackedFloat32Array()
		var out_raw_sky: PackedColorArray = PackedColorArray()
		var out_raw_sun: PackedColorArray = PackedColorArray()
		var out_buried: PackedByteArray = PackedByteArray()
		var out_rounds: PackedByteArray = PackedByteArray()
		var out_solid: PackedFloat32Array = PackedFloat32Array()
		var leaves: PackedInt32Array = PackedInt32Array()
		for s: int in original:
			if not kids.has(s):
				leaves.append(s)
				continue
			var stack: PackedInt32Array = PackedInt32Array([s])
			while not stack.is_empty():
				var x: int = stack[stack.size() - 1]
				stack.remove_at(stack.size() - 1)
				if not kids.has(x):
					leaves.append(x)
					continue
				var list: PackedInt32Array = kids[x]
				for n: int in range(list.size() - 1, -1, -1):
					stack.append(list[n])
		var n: int = 0
		while n < leaves.size():
			var first: int = leaves[n]
			var last: int = first
			while n + 1 < leaves.size() and leaves[n + 1] == last + 1:
				n += 1
				last += 1
			n += 1
			var a: int = first * 3
			var b: int = last * 3 + 3
			mesh_corners.append_array(corners.slice(a, b))
			mesh_sources.append_array(sources.slice(first, last + 1))
			out_share.append_array(share.slice(a, b))
			out_sky.append_array(sky.slice(a, b))
			out_sun.append_array(sun.slice(a, b))
			out_raw_share.append_array(raw_share.slice(a, b))
			out_raw_sky.append_array(raw_sky.slice(a, b))
			out_raw_sun.append_array(raw_sun.slice(a, b))
			out_buried.append_array(raw_buried.slice(a, b))
			out_rounds.append_array(rounds.slice(a, b))
			out_solid.append_array(solid.slice(a, b))
		mesh.corners = mesh_corners
		mesh.sources = mesh_sources
		mesh.corner_share = out_share
		mesh.corner_sky = out_sky
		mesh.corner_sun = out_sun
		light.keep_state(mesh, out_raw_share, out_raw_sky, out_raw_sun, out_buried, out_rounds, out_solid)
