## A place's collision (ADR-0001 Decision 14; place pipeline story 012), made from the builder
## triangles after step 5 and from nothing later, so every collision corner is a picture vertex
## with its light.
##
## **Which triangles.** A builder triangle that collides (`BuilderTriangle.solid`), is no sprite,
## and belongs to no part (a part is never chunked: `PlacePartBake` makes its own shape).
##
## **Chunks.** Each cell's collision triangles are halved at the median of their middles, along x
## then z in turn (ties by the triangles' vertex-table ids), until no group holds more than
## `collision_chunk_max`; no triangle is split. `check_chunks` fails a chunk over the cap and
## chunks that do not hold the cell's triangles exactly, each once. Each chunk becomes one
## `ConcavePolygonShape3D` with `backface_collision` on, its faces ordered by ground kind (the
## kinds file's order, then mesh order), with the run table (`ground_kinds`, `ground_face_ends`)
## and `face_light`. A place over `place_collision_triangles_max` fails (ADR-0020 Decision 8).
##
## **`face_light`**: 12 bytes a face in face order, per corner RGBA8: rgb the baked light in the
## vertex colour's form (light halved, clamped to 1: story 008 ruling 2), a the share of sun `s`.
##
## **Probes and the outer bound** need the bodies in a physics space: `add_bodies`, then
## `choose_probes` (`PlaceProbes`) and `check_outer_bound`, then `free_bodies`.
##
## Example: `var c := PlaceCollisionBake.new(64.0, 2500, 1000000, kinds); c.build(mesh, triangles)`.
class_name PlaceCollisionBake
extends RefCounted

## A face whose normal's y is above this is walkable ground (Decision 6, step 5).
const WALKABLE_Y: float = 0.5
## Walkable ground within this of the outermost squares' edge must have collision outward.
const BOUND_REACH: float = 1.0
## The heights above the ground of the outward rays; the higher is how far collision must rise.
const BOUND_HEIGHTS: Array[float] = [1.0, 2.0]
## How far past the edge an outward ray reaches, so a wall standing on the edge is met.
const BOUND_SLACK: float = 0.05
## The spacing of the points sampled along a walkable face's edges for the outer bound.
const BOUND_STEP: float = 0.5
## Collision layer bits (ADR-0010 Decision 1): cell chunks, parts, body-only walls.
const LAYER_CHUNK: int = 1
const LAYER_PART: int = 2
const LAYER_BODY_ONLY: int = 4
## The outer sides of a cell: neighbour offset, name, axis, and which end of the square.
const SIDES: Array = [[Vector2i(-1, 0), "west", Vector3.AXIS_X, 0], [Vector2i(1, 0), "east", Vector3.AXIS_X, 1],
		[Vector2i(0, -1), "north", Vector3.AXIS_Z, 0], [Vector2i(0, 1), "south", Vector3.AXIS_Z, 1]]

## One line a fault; the bake fails on any.
var errors: PackedStringArray = PackedStringArray()
## Collision triangles in the place.
var triangle_count: int = 0
## The cells with collision, sorted by x then z.
var cells: Array[Vector2i] = []
## Every cell of the place, with or without collision.
var place_cells: Dictionary[Vector2i, bool] = {}
## Per chunk, in cell then chunk order: its cell, record, shape, mesh triangle and builder
## triangle per face.
var chunk_cells: Array[Vector2i] = []
var chunks: Array[CellChunk] = []
var shapes: Array[ConcavePolygonShape3D] = []
var face_triangles: Array[PackedInt32Array] = []
var face_sources: Array[PackedInt32Array] = []
## Each cell's probe; a cell with collision and no probe fails the bake.
var probes: Dictionary[Vector2i, CellProbe] = {}
## The faces of every part at rest, in one body while probes are chosen.
var part_faces: PackedVector3Array = PackedVector3Array()
## Per chunk, its body while `add_bodies` holds them.
var bodies: Array[RID] = []

var _cell_size: float = 64.0
var _chunk_max: int = 2500
var _triangles_max: int = 1000000
var _kinds: Array[StringName] = []
var _triangles: Array[BuilderTriangle] = []
var _part_shape: ConcavePolygonShape3D = null
var _part_body: RID = RID()


## Makes a collision bake for cells of `cell_size`, chunks of at most `chunk_max`, a place of at
## most `triangles_max` collision triangles, and the ground kinds `kinds` in the file's order.
func _init(cell_size: float, chunk_max: int, triangles_max: int, kinds: Array[StringName]) -> void:
	_cell_size = cell_size
	_chunk_max = maxi(chunk_max, 1)
	_triangles_max = triangles_max
	_kinds = kinds


## Returns true when `tri` is collision: solid, no sprite, and no part's.
static func collides(tri: BuilderTriangle) -> bool:
	return tri.solid and tri.part < 0 and not tri.is_sprite()


## Builds every cell's chunks from `mesh` (after step 5) and `triangles`, its sources.
func build(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> void:
	_triangles = triangles
	var lists: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = triangles[mesh.sources[t]]
		if collides(tri):
			var cell: Vector2i = PlaceCellCut.cell_of(mesh, t, _cell_size)
			if not lists.has(cell):
				lists[cell] = PackedInt32Array()
			lists[cell].append(t)
			triangle_count += 1
		elif tri.solid and tri.part >= 0 and not tri.is_sprite():
			for k: int in 3:
				part_faces.append(mesh.corner(t, k))
	for cell: Vector2i in PlaceCellCut.cells(mesh, _cell_size):
		place_cells[cell] = true
	if triangle_count > _triangles_max:
		errors.append("collision: %d collision triangles in the place, over place_collision_triangles_max %d (ADR-0020 Decision 8)"
				% [triangle_count, _triangles_max])
	for cell: Vector2i in lists:
		cells.append(cell)
	cells.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	var unknown: Dictionary[String, bool] = {}
	for cell: Vector2i in cells:
		var groups: Array[PackedInt32Array] = halve(mesh, lists[cell], _chunk_max)
		errors.append_array(check_chunks(PlaceCellWriter.cell_id(cell), groups, lists[cell], _chunk_max))
		for group: PackedInt32Array in groups:
			_add_chunk(mesh, cell, group, unknown)


## Adds `faces` (three corners a triangle; the deep water's edge walls, story 027) as `body_only`
## chunks (ADR-0010 Decision 7: layer 3), one a cell of their middles in cell order, each with the
## one ground kind `kind`, no `face_light` and no builder triangle behind its faces (-1). A cell
## with no other collision is added to `cells`; more than `collision_chunk_max` faces in a cell
## are split as `halve` would not (walls carry no mesh), so they fail like any chunk over the cap.
func add_body_only(faces: PackedVector3Array, kind: StringName) -> void:
	var lists: Dictionary[Vector2i, PackedVector3Array] = {}
	for f: int in faces.size() / 3:
		var mid: Vector3 = (faces[f * 3] + faces[f * 3 + 1] + faces[f * 3 + 2]) / 3.0
		var cell: Vector2i = Vector2i(floori(mid.x / _cell_size), floori(mid.z / _cell_size))
		if not lists.has(cell):
			lists[cell] = PackedVector3Array()
		lists[cell].append_array(faces.slice(f * 3, f * 3 + 3))
	var order: Array[Vector2i] = lists.keys()
	order.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	for cell: Vector2i in order:
		var list: PackedVector3Array = lists[cell]
		var count: int = list.size() / 3
		if count > _chunk_max:
			errors.append("collision: cell %s has %d edge-wall triangles, over collision_chunk_max %d"
					% [PlaceCellWriter.cell_id(cell), count, _chunk_max])
		if not cells.has(cell):
			cells.append(cell)
			cells.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
		place_cells[cell] = true
		var chunk: CellChunk = CellChunk.new()
		chunk.body_only = true
		chunk.ground_kinds = [kind] as Array[StringName]
		chunk.ground_face_ends = PackedInt32Array([count])
		chunk.triangle_count = count
		var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(list)
		var none: PackedInt32Array = PackedInt32Array()
		none.resize(count)
		none.fill(-1)
		chunk_cells.append(cell)
		chunks.append(chunk)
		shapes.append(shape)
		face_triangles.append(none)
		face_sources.append(none.duplicate())
		triangle_count += count


## Returns the indices into `chunks` of `cell`'s chunks, in order.
func chunks_of(cell: Vector2i) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for j: int in chunk_cells.size():
		if chunk_cells[j] == cell:
			out.append(j)
	return out


## Returns the bodies of `cell`'s chunks while `add_bodies` holds them.
func bodies_of(cell: Vector2i) -> Array[RID]:
	var out: Array[RID] = []
	for j: int in chunks_of(cell):
		if j < bodies.size():
			out.append(bodies[j])
	return out


## Splits `list` (triangles of `mesh`) at the median of their middles, along x then z in turn,
## until no group holds more than `cap`. Each group is in mesh order.
static func halve(mesh: BakeMesh, list: PackedInt32Array, cap: int) -> Array[PackedInt32Array]:
	var out: Array[PackedInt32Array] = []
	_halve(mesh, list, maxi(cap, 1), 0, out)
	return out


## Returns one line for each fault of `groups` against `wanted`, the cell's collision triangles:
## a group over `cap`, a triangle in no group, one in more than one, one not the cell's.
static func check_chunks(cell_label: String, groups: Array[PackedInt32Array], wanted: PackedInt32Array,
		cap: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var counts: Dictionary[int, int] = {}
	for g: int in groups.size():
		if groups[g].size() > cap:
			out.append("collision: cell %s: chunk %d holds %d triangles, over the cap collision_chunk_max %d"
					% [cell_label, g, groups[g].size(), cap])
		for t: int in groups[g]:
			counts[t] = counts.get(t, 0) + 1
	var missing: PackedInt32Array = PackedInt32Array()
	var twice: PackedInt32Array = PackedInt32Array()
	var own: Dictionary[int, bool] = {}
	for t: int in wanted:
		own[t] = true
		var n: int = counts.get(t, 0)
		if n == 0:
			missing.append(t)
		elif n > 1:
			twice.append(t)
	var strange: PackedInt32Array = PackedInt32Array()
	for t: int in counts:
		if not own.has(t):
			strange.append(t)
	if not missing.is_empty():
		out.append("collision: cell %s: %d triangles are in no chunk (first %d)" % [cell_label, missing.size(), missing[0]])
	if not twice.is_empty():
		out.append("collision: cell %s: %d triangles are in chunks more than once (first %d)" % [cell_label, twice.size(), twice[0]])
	if not strange.is_empty():
		out.append("collision: cell %s: %d chunk triangles are not the cell's (first %d)" % [cell_label, strange.size(), strange[0]])
	return out


## Returns triangle `t`'s 12 bytes of `face_light`: per corner, its light halved and clamped in
## rgb and its share of sun in a, each rounded to 255ths.
static func face_light_of(mesh: BakeMesh, t: int) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	for k: int in 3:
		var i: int = t * 3 + k
		var light: Color = mesh.corner_light(i)
		var s: float = mesh.corner_share[i] if i < mesh.corner_share.size() else 0.0
		out.append(roundi(clampf(light.r * 0.5, 0.0, 1.0) * 255.0))
		out.append(roundi(clampf(light.g * 0.5, 0.0, 1.0) * 255.0))
		out.append(roundi(clampf(light.b * 0.5, 0.0, 1.0) * 255.0))
		out.append(roundi(clampf(s, 0.0, 1.0) * 255.0))
	return out


## Enters every chunk as a static body in `space` (layer 1, or 3 when `body_only`) and every part
## at rest as one body on layer 2. `free_bodies` frees them.
func add_bodies(space: RID) -> void:
	free_bodies()
	for j: int in shapes.size():
		bodies.append(_body(space, shapes[j].get_rid(), LAYER_BODY_ONLY if chunks[j].body_only else LAYER_CHUNK))
	if not part_faces.is_empty():
		_part_shape = ConcavePolygonShape3D.new()
		_part_shape.backface_collision = true
		_part_shape.set_faces(part_faces)
		_part_body = _body(space, _part_shape.get_rid(), LAYER_PART)


## Frees every body `add_bodies` made; safe to call twice.
func free_bodies() -> void:
	for body: RID in bodies:
		PhysicsServer3D.free_rid(body)
	bodies.clear()
	if _part_body.is_valid():
		PhysicsServer3D.free_rid(_part_body)
	_part_body = RID()
	_part_shape = null


## Chooses each cell's probe with `PlaceProbes.choose` against the bodies in `space`; a cell with
## collision and no candidate is a fault naming it.
func choose_probes(space: RID) -> void:
	for cell: Vector2i in cells:
		var own: PackedInt32Array = PackedInt32Array()
		for j: int in chunks_of(cell):
			if not chunks[j].body_only:
				own.append(j)
		var probe: CellProbe = PlaceProbes.choose(space, own, bodies, shapes)
		if probe == null:
			errors.append("collision: cell %s has collision and no probe: no triangle whose ray from %s m out hits it first, %s m inside its edges, with nothing behind it (ADR-0001 Decision 14)"
					% [PlaceCellWriter.cell_id(cell), PlaceProbes.OUT, PlaceProbes.INSIDE])
		else:
			probes[cell] = probe


## Fails walkable ground within `BOUND_REACH` of an outermost square's edge (a side with no
## neighbouring cell) where an outward ray at 1 m or 2 m above it meets no collision before the
## edge; parts are left out. One line a builder call and side.
func check_outer_bound(space: RID) -> void:
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var exclude: Array[RID] = []
	if _part_body.is_valid():
		exclude.append(_part_body)
	var named: Dictionary[String, bool] = {}
	for j: int in chunks.size():
		var cell: Vector2i = chunk_cells[j]
		var faces: PackedVector3Array = shapes[j].get_faces()
		for side: Array in SIDES:
			if place_cells.has(cell + (side[0] as Vector2i)):
				continue
			var axis: int = side[2]
			var cell_at: int = cell.x if axis == Vector3.AXIS_X else cell.y
			var edge: float = (cell_at + int(side[3])) * _cell_size
			var outward: Vector3 = Vector3.ZERO
			outward[axis] = -1.0 if int(side[3]) == 0 else 1.0
			for f: int in faces.size() / 3:
				var a: Vector3 = faces[f * 3]
				var b: Vector3 = faces[f * 3 + 1]
				var c: Vector3 = faces[f * 3 + 2]
				var n: Vector3 = (c - a).cross(b - a)
				if n.length_squared() == 0.0 or n.normalized().y <= WALKABLE_Y:
					continue
				var open: Vector3 = _open_point(state, exclude, _samples(a, b, c), axis, edge, outward)
				if is_nan(open.x):
					continue
				var label: String = _triangles[face_sources[j][f]].call_label()
				var key: String = "%s|%s" % [label, side[1]]
				if named.has(key):
					continue
				named[key] = true
				errors.append("collision: outer bound: walkable ground at %s (%s) in cell %s is within %s m of the place's %s edge (%s = %s) with no collision rising %s m above it outward"
						% [open, label, PlaceCellWriter.cell_id(cell), BOUND_REACH, side[1],
						"x" if axis == Vector3.AXIS_X else "z", edge, BOUND_HEIGHTS[BOUND_HEIGHTS.size() - 1]])


# The first sample within reach of the edge whose outward rays miss; NAN in x when none.
func _open_point(state: PhysicsDirectSpaceState3D, exclude: Array[RID], samples: PackedVector3Array,
		axis: int, edge: float, outward: Vector3) -> Vector3:
	for p: Vector3 in samples:
		var distance: float = (edge - p[axis]) * outward[axis]
		if distance > BOUND_REACH or distance < -1e-6:
			continue
		for h: float in BOUND_HEIGHTS:
			var from: Vector3 = p + Vector3.UP * h
			var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from,
					from + outward * (distance + BOUND_SLACK))
			params.exclude = exclude
			if state.intersect_ray(params).is_empty():
				return p
	return Vector3(NAN, NAN, NAN)


# The corners, the middle and points every BOUND_STEP along the edges of a, b, c.
static func _samples(a: Vector3, b: Vector3, c: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array([a, b, c, (a + b + c) / 3.0])
	for edge: Array in [[a, b], [b, c], [c, a]]:
		var from: Vector3 = edge[0]
		var to: Vector3 = edge[1]
		var steps: int = int(ceil(from.distance_to(to) / BOUND_STEP))
		for s: int in range(1, steps):
			out.append(from.lerp(to, float(s) / float(steps)))
	return out


func _add_chunk(mesh: BakeMesh, cell: Vector2i, group: PackedInt32Array, unknown: Dictionary[String, bool]) -> void:
	# Faces by ground kind rank, then mesh order: `group` is in mesh order, so each rank's
	# triangles are taken in turn, in the group's order.
	var rank: PackedInt32Array = PackedInt32Array()
	var ranks: Dictionary[int, bool] = {}
	for t: int in group:
		var tri: BuilderTriangle = _triangles[mesh.sources[t]]
		var at: int = _kinds.find(tri.ground_kind)
		if at < 0:
			at = _kinds.size()
			if not unknown.has(tri.call_label()):
				unknown[tri.call_label()] = true
				errors.append("collision: %s: ground kind '%s' is not in world_ground_kinds.json" % [tri.call_label(), tri.ground_kind])
		rank.append(at)
		ranks[at] = true
	var kept: Array[int] = ranks.keys()
	kept.sort()
	var order: PackedInt32Array = PackedInt32Array()
	for at: int in kept:
		for n: int in group.size():
			if rank[n] == at:
				order.append(group[n])
	var chunk: CellChunk = CellChunk.new()
	var faces: PackedVector3Array = PackedVector3Array()
	var triangles: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	for f: int in order.size():
		var t: int = order[f]
		for k: int in 3:
			faces.append(mesh.corner(t, k))
		triangles.append(t)
		sources.append(mesh.sources[t])
		chunk.face_light.append_array(face_light_of(mesh, t))
		var kind: StringName = _triangles[mesh.sources[t]].ground_kind
		if chunk.ground_kinds.is_empty() or chunk.ground_kinds[chunk.ground_kinds.size() - 1] != kind:
			chunk.ground_kinds.append(kind)
			chunk.ground_face_ends.append(f + 1)
		else:
			chunk.ground_face_ends[chunk.ground_face_ends.size() - 1] = f + 1
	chunk.triangle_count = order.size()
	var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	chunk_cells.append(cell)
	chunks.append(chunk)
	shapes.append(shape)
	face_triangles.append(triangles)
	face_sources.append(sources)


static func _halve(mesh: BakeMesh, list: PackedInt32Array, cap: int, depth: int, out: Array[PackedInt32Array]) -> void:
	if list.size() <= cap:
		var kept: PackedInt32Array = list.duplicate()
		kept.sort()
		out.append(kept)
		return
	var axis: int = Vector3.AXIS_X if depth % 2 == 0 else Vector3.AXIS_Z
	# Each triangle's sort key is [its middle on the axis, its three vertex ids ascending, its
	# index]: a native sort of these arrays compares them element by element, in that order.
	var corners: PackedInt32Array = mesh.corners
	var keys: Array[Array] = []
	keys.resize(list.size())
	for n: int in list.size():
		var t: int = list[n]
		var c0: int = corners[t * 3]
		var c1: int = corners[t * 3 + 1]
		var c2: int = corners[t * 3 + 2]
		var low: int = mini(c0, mini(c1, c2))
		var high: int = maxi(c0, maxi(c1, c2))
		keys[n] = [mesh.middle(t)[axis], low, c0 + c1 + c2 - low - high, high, t]
	keys.sort()
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(keys.size())
	for n: int in keys.size():
		order[n] = keys[n][4]
	var half: int = order.size() / 2
	_halve(mesh, order.slice(0, half), cap, depth + 1, out)
	_halve(mesh, order.slice(half), cap, depth + 1, out)


func _body(space: RID, shape: RID, layer: int) -> RID:
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, space)
	return body
