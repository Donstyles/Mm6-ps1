## The real `WorldQuery` (ADR-0010 Decision 2, Key Interfaces; architecture section 6.6 and 13.3):
## answers each question from the engine's space of the `World3D` it is handed, reading that
## world's direct space state inside every call and never keeping it (Guideline 2). Layers and
## masks are Decision 1's; a part is told from a chunk by its body's RID through
## `MoverRegistry.part_of`, never by layer.
##
## Built by world queries stories 009 (`ray` and the start rule), 010 (`sweep`, `overlap`) and 011
## (`ground_at` and the gap rule). `NOT_LOADED` is story 012's and ground kinds and the fall-out
## height story 013's; until then `cells` and `kinds` may be null and are not read.
##
## Engine queries are counted beside each engine call (`ray_queries`, `cast_queries`,
## `rest_queries`, `overlap_queries`), so tests assert counts, never times (ADR-0013 Decision 10).
## The query parameter objects are made once and refilled per call; the records are the caller's.
## The engine's own answer (a `Dictionary`, or a `PackedFloat32Array` for a cast) is made by the
## engine on each call and cannot be reused from GDScript; nothing else is made per call once a
## cylinder size has been seen.
##
## Usage:
## [codeblock]
## var query: PhysicsWorldQuery = PhysicsWorldQuery.new()
## query.setup(world_viewport.find_world_3d(), registry, cells, kinds, knobs, logger)  # Boot stage 9
## var hit: RayHit = RayHit.new()  # held by the caller and reused
## if query.ray(eye, target, WorldQuery.MASK_WORLD, hit) and hit.kind == WorldQuery.HitKind.PART:
##     door_seen = hit.part_id
## [/codeblock]
class_name PhysicsWorldQuery
extends WorldQuery

## Decision 2's start rule: a first hit near the start stands when the ray points into the
## surface, that is when `dir.dot(normal)` is below this. Part of the rule, not a knob.
const INTO_SURFACE: float = -0.01
## Most results one `overlap` reads back from the engine (`intersect_shape`'s default). A body's
## cylinder meets a handful of bodies at most; triangles of one body each answer, so the count is
## of contacts, not bodies. Fixed in code as an engine buffer size, not a tuning value.
const OVERLAP_RESULTS_MAX: int = 32
## The gap rule's along direction when `along` has no flat part (a body standing still, or moved
## straight up or down): -Z, facing 0 (Key Interfaces' facing). Either pair then spans a gap in
## any direction no wider than `gap_radius * sqrt(2)`; fixed in code with the two pairs (D14).
const GAP_ALONG_STILL: Vector3 = Vector3(0.0, 0.0, -1.0)

## Engine rays cast since the last `reset_query_counts` (the query-count seam, ADR-0013 D10).
var ray_queries: int = 0
## Engine motion casts (`cast_motion`) since the last reset.
var cast_queries: int = 0
## Engine rest infos (`get_rest_info`) since the last reset.
var rest_queries: int = 0
## Engine overlap tests (`intersect_shape`) since the last reset.
var overlap_queries: int = 0

var _world: World3D
var _registry: MoverRegistry
var _cells: RefCounted
var _kinds: RefCounted
var _knobs: CollisionKnobs
var _logger: Log
var _ray_params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
## One cylinder and its query parameters per (radius, height) (Guideline 2).
var _cylinders: Dictionary[Vector2, _Cylinder] = {}
## Handed to a query's `exclude` to clear it.
var _no_exclude: Array[RID] = []


# One cylinder size: its shape, its query parameters and a one-RID exclude list, made once.
class _Cylinder:
	var shape: CylinderShape3D = CylinderShape3D.new()
	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	var exclude: Array[RID] = [RID()]


## Takes the `World3D` whose space holds the chunks and parts (ADR-0010's amendment of
## 2026-12-13: `WorldViewport.find_world_3d()`, read once at Boot stage 9), the registry that
## tells a part by its RID, the cell states and ground kinds (null until stories 012 and 013),
## the collision knobs and the logger. Called once.
##
## Lead ruling needed: Key Interfaces types `cells` as `CellStates` and `kinds` as `GroundKinds`;
## neither class exists yet (world structure's), so both are typed `RefCounted` here until they do.
func setup(world: World3D, registry: MoverRegistry, cells: RefCounted, kinds: RefCounted,
		knobs: CollisionKnobs, logger: Log) -> void:
	_world = world
	_registry = registry
	_cells = cells
	_kinds = kinds
	_knobs = knobs
	_logger = logger if logger != null else NullLog.new()


## Sets every engine query count to 0.
func reset_query_counts() -> void:
	ray_queries = 0
	cast_queries = 0
	rest_queries = 0
	overlap_queries = 0


## Every engine query since the last reset, of all kinds.
func engine_queries() -> int:
	return ray_queries + cast_queries + rest_queries + overlap_queries


## Nearest hit on the line from `from` to `to` in `mask`, with Decision 2's start rule, written
## to `out`; true on a hit. A miss leaves `out.hit` false, `out.point` at `from` and
## `out.fraction` 0 (as `FakeWorldQuery`). Costs 1 engine ray, 2 when the start rule looks again.
##
## The start rule, as built on Jolt 4.7.2 (probed, story 009): a first hit within
## `ray_start_skin` of `from` with a normal stands at fraction 0 when the ray points into the
## surface; a grazing one is re-cast once from `from + normal * ray_recast_offset`, a hit within
## the skin of that start ignored. A ray starting exactly on a face, or inside a convex solid, is
## answered by Jolt with a zero normal, which names no side: inside a convex solid the hit stands;
## on a trimesh face the one re-cast is made along the same line with back faces off, so the start
## face answers only when the ray goes into its front, and then stands.
func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
	_clear_ray(out, from)
	var line: Vector3 = to - from
	var length: float = line.length()
	if length <= 0.0:
		return false
	var dir: Vector3 = line / length
	var state: PhysicsDirectSpaceState3D = _world.direct_space_state
	var first: Dictionary = _cast_ray(state, from, to, mask, true)
	if first.is_empty():
		return false
	var point: Vector3 = first["position"]
	if point.distance_to(from) > _knobs.ray_start_skin:
		_fill_ray(out, first, from, dir, length, false)
		return true
	var normal: Vector3 = first["normal"]
	if normal != Vector3.ZERO:
		if dir.dot(normal) < INTO_SURFACE:
			_fill_ray(out, first, from, dir, length, true)
			return true
		var offset: Vector3 = normal * _knobs.ray_recast_offset
		var recast: Dictionary = _cast_ray(state, from + offset, to + offset, mask, true)
		if recast.is_empty():
			return false
		var again: Vector3 = recast["position"]
		if again.distance_to(from + offset) <= _knobs.ray_start_skin:
			return false
		_fill_ray(out, recast, from + offset, dir, length, false)
		return true
	if not _is_surface(first):
		_fill_ray(out, first, from, dir, length, true)
		out.normal = -dir
		return true
	var side: Dictionary = _cast_ray(state, from, to, mask, false)
	if side.is_empty():
		return false
	var side_point: Vector3 = side["position"]
	if side_point.distance_to(from) > _knobs.ray_start_skin:
		_fill_ray(out, side, from, dir, length, false)
		return true
	var side_normal: Vector3 = side["normal"]
	if dir.dot(side_normal) < INTO_SURFACE:
		_fill_ray(out, side, from, dir, length, true)
		return true
	return false


## An upright cylinder `radius` wide and `height` tall standing at `feet` (the middle of its
## bottom), swept by `motion` in `mask`, `exclude_part` (&"" none) left out; written to `out`, true
## on a hit. Costs 1 engine cast, plus 1 rest info (margin `rest_margin`) when it hits (Decision 2).
## `out.fraction` is the cast's safe fraction, so the cylinder stops short of the contact; the
## kind, part, point and normal are the rest info's at that place. A cast that starts inside
## something passes it (Guideline 3): ask `overlap` for overlap.
##
## Observed on Jolt 4.7.2 (story 010): the rest info answers the nearest contact within its margin,
## which is a floor under the feet when the cylinder stands within `rest_margin` of one, and a part
## the cylinder still overlaps when it started inside it. The walker sweeps lifted (Decision 3).
func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
		exclude_part: StringName, out: SweepHit) -> bool:
	out.hit = false
	out.kind = WorldQuery.HitKind.STATIC
	out.fraction = 1.0
	out.point = feet + motion
	out.normal = Vector3.ZERO
	out.part_id = &""
	var cylinder: _Cylinder = _cylinder(radius, height)
	var params: PhysicsShapeQueryParameters3D = cylinder.params
	var excluded: bool = false
	if exclude_part != &"":
		var body: RID = _registry.body_of_part(exclude_part) if _registry != null else RID()
		if body.is_valid():
			cylinder.exclude[0] = body
			params.exclude = cylinder.exclude
			excluded = true
	var state: PhysicsDirectSpaceState3D = _world.direct_space_state
	params.collision_mask = mask
	params.transform = Transform3D(Basis.IDENTITY, feet + Vector3(0.0, height * 0.5, 0.0))
	params.motion = motion
	params.margin = 0.0
	cast_queries += 1
	var cast: PackedFloat32Array = state.cast_motion(params)
	var safe: float = cast[0]
	if safe >= 1.0:
		_release(params, excluded)
		return false
	out.hit = true
	out.fraction = safe
	params.transform = Transform3D(Basis.IDENTITY,
			feet + motion * safe + Vector3(0.0, height * 0.5, 0.0))
	params.motion = Vector3.ZERO
	params.margin = _knobs.rest_margin
	rest_queries += 1
	var rest: Dictionary = state.get_rest_info(params)
	_release(params, excluded)
	if rest.is_empty():
		return true
	var body_hit: RID = rest["rid"]
	out.point = rest["point"]
	out.normal = rest["normal"]
	out.part_id = _registry.part_of(body_hit) if _registry != null else &""
	out.kind = WorldQuery.HitKind.PART if out.part_id != &"" else WorldQuery.HitKind.STATIC
	return true


## True when anything in `mask` overlaps the upright cylinder standing at `feet`; `out_parts` is
## cleared, then gets each overlapping part's id once, sorted by `part_id` (String order, as
## `MoverRegistry` keeps parts). Costs 1 engine `intersect_shape`, which gives no order.
func overlap(feet: Vector3, radius: float, height: float, mask: int,
		out_parts: Array[StringName]) -> bool:
	out_parts.clear()
	var params: PhysicsShapeQueryParameters3D = _cylinder(radius, height).params
	params.collision_mask = mask
	params.transform = Transform3D(Basis.IDENTITY, feet + Vector3(0.0, height * 0.5, 0.0))
	params.motion = Vector3.ZERO
	params.margin = 0.0
	overlap_queries += 1
	var results: Array[Dictionary] = _world.direct_space_state.intersect_shape(params,
			OVERLAP_RESULTS_MAX)
	if _registry != null:
		for result: Dictionary in results:
			var part_id: StringName = _registry.part_of(result["rid"])
			if part_id != &"" and not out_parts.has(part_id):
				_insert_by_id(part_id, out_parts)
	return not results.is_empty()


## How many cylinder sizes have a kept shape and parameters (Guideline 2: one per size). For tests.
func cylinder_sizes() -> int:
	return _cylinders.size()


## Ground on the vertical through `at` from `top` down to `bottom`, written to `out`; true when
## found (Decision 2's `ground_at` row, Decision 5). One engine ray down the middle line in
## `MASK_WORLD` (layers 1 and 2 whatever the caller moves with: a body-only wall is never ground).
## On a miss with `gap_radius` > 0, two pairs of rays at plus and minus `gap_radius`: first along
## `along` (flattened to plan and normalised), then across it. A pair is ground when both its rays
## hit: the higher hit, its normal, `by_gap` true. A pair stops at its first miss, so the call
## costs 1 to 5 engine rays, and nothing when `top` is not above `bottom`.
##
## The ground rays hit back faces (every shape is two-sided, Decision 15) but not from inside: on
## Jolt 4.7.2 a down ray starting exactly on a floor then answers it at the start with its normal
## up, where hitting from inside answers a zero normal (probed, story 011). They take no start rule:
## Decision 2 counts `ground_at` at 1 ray plus up to 4. `along` with no flat part reads as
## `GAP_ALONG_STILL`. `ground_kind` stays &"" until story 013; `NOT_LOADED` is story 012's.
func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
		along: Vector3, out: GroundHit) -> bool:
	_clear_ground(out, at)
	if top <= bottom:
		return false
	var state: PhysicsDirectSpaceState3D = _world.direct_space_state
	var middle: Dictionary = _cast_down(state, at.x, at.z, top, bottom)
	if not middle.is_empty():
		_fill_ground(out, middle, false)
		return true
	if gap_radius <= 0.0:
		return false
	var flat: Vector3 = Vector3(along.x, 0.0, along.z)
	var length: float = flat.length()
	var dir: Vector3 = flat / length if length > 0.0 else GAP_ALONG_STILL
	var step: Vector3 = dir * gap_radius
	if _gap_pair(state, at, step, top, bottom, out):
		return true
	return _gap_pair(state, at, Vector3(-step.z, 0.0, step.x), top, bottom, out)


## Every cell is QUERYABLE until `CellStates` is read (story 012).
func cell_state(_at: Vector3) -> WorldQuery.CellState:
	return WorldQuery.CellState.QUERYABLE


## -INF: no place's fall-out height is read yet (story 013).
func fall_out_height() -> float:
	return -INF


# One engine ray on the kept parameters. `back_faces` false reads only front faces, and then not
# from inside (the start rule's side read); true is every other ray.
func _cast_ray(state: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, mask: int,
		back_faces: bool) -> Dictionary:
	_ray_params.from = from
	_ray_params.to = to
	_ray_params.collision_mask = mask
	_ray_params.hit_back_faces = back_faces
	_ray_params.hit_from_inside = back_faces
	ray_queries += 1
	return state.intersect_ray(_ray_params)


# One engine ground ray straight down from (x, top, z) to (x, bottom, z) in `MASK_WORLD`: back
# faces hit, not from inside (see `ground_at`).
func _cast_down(state: PhysicsDirectSpaceState3D, x: float, z: float, top: float,
		bottom: float) -> Dictionary:
	_ray_params.from = Vector3(x, top, z)
	_ray_params.to = Vector3(x, bottom, z)
	_ray_params.collision_mask = WorldQuery.MASK_WORLD
	_ray_params.hit_back_faces = true
	_ray_params.hit_from_inside = false
	ray_queries += 1
	return state.intersect_ray(_ray_params)


# One pair of the gap rule at `at + offset` and `at - offset`: ground when both hit, the higher
# written to `out` (the first on a tie). The second ray is not cast when the first misses.
func _gap_pair(state: PhysicsDirectSpaceState3D, at: Vector3, offset: Vector3, top: float,
		bottom: float, out: GroundHit) -> bool:
	var ahead: Dictionary = _cast_down(state, at.x + offset.x, at.z + offset.z, top, bottom)
	if ahead.is_empty():
		return false
	var behind: Dictionary = _cast_down(state, at.x - offset.x, at.z - offset.z, top, bottom)
	if behind.is_empty():
		return false
	var ahead_point: Vector3 = ahead["position"]
	var behind_point: Vector3 = behind["position"]
	_fill_ground(out, ahead if ahead_point.y >= behind_point.y else behind, true)
	return true


# Every field of `out` to "no ground", its point at `at`.
func _clear_ground(out: GroundHit, at: Vector3) -> void:
	out.found = false
	out.kind = WorldQuery.HitKind.STATIC
	out.point = at
	out.height = 0.0
	out.normal = Vector3.ZERO
	out.ground_kind = &""
	out.part_id = &""
	out.body = RID()
	out.face_index = -1
	out.by_gap = false


# Fills `out` from an engine ground ray's hit; kind by the body's RID (Decision 1).
func _fill_ground(out: GroundHit, result: Dictionary, by_gap: bool) -> void:
	var body: RID = result["rid"]
	var point: Vector3 = result["position"]
	out.found = true
	out.point = point
	out.height = point.y
	out.normal = result["normal"]
	out.body = body
	out.face_index = result["face_index"]
	out.part_id = _registry.part_of(body) if _registry != null else &""
	out.kind = WorldQuery.HitKind.PART if out.part_id != &"" else WorldQuery.HitKind.STATIC
	out.by_gap = by_gap


# True when the hit shape is a surface (a trimesh or a height map), false for a convex solid.
func _is_surface(result: Dictionary) -> bool:
	var body: RID = result["rid"]
	var shape: RID = PhysicsServer3D.body_get_shape(body, result["shape"])
	var type: PhysicsServer3D.ShapeType = PhysicsServer3D.shape_get_type(shape)
	return type == PhysicsServer3D.SHAPE_CONCAVE_POLYGON or type == PhysicsServer3D.SHAPE_HEIGHTMAP


func _clear_ray(out: RayHit, from: Vector3) -> void:
	out.hit = false
	out.kind = WorldQuery.HitKind.STATIC
	out.point = from
	out.normal = Vector3.ZERO
	out.fraction = 0.0
	out.part_id = &""
	out.body = RID()
	out.face_index = -1
	out.ground_kind = &""
	out.started_inside = false


# Fills `out` from an engine hit on a line starting at `start` along `dir`. `stands` keeps it at
# the ray's start, fraction 0 (the start rule).
func _fill_ray(out: RayHit, result: Dictionary, start: Vector3, dir: Vector3, length: float,
		stands: bool) -> void:
	var body: RID = result["rid"]
	var point: Vector3 = result["position"]
	out.hit = true
	out.body = body
	out.normal = result["normal"]
	out.face_index = result["face_index"]
	out.part_id = _registry.part_of(body) if _registry != null else &""
	out.kind = WorldQuery.HitKind.PART if out.part_id != &"" else WorldQuery.HitKind.STATIC
	out.started_inside = stands
	if stands:
		out.fraction = 0.0  # `out.point` stays at the ray's start (`_clear_ray`)
	else:
		out.fraction = clampf(dir.dot(point - start) / length, 0.0, 1.0)
		out.point = point


# The kept cylinder of this size, made on its first use.
func _cylinder(radius: float, height: float) -> _Cylinder:
	var size: Vector2 = Vector2(radius, height)
	var cylinder: _Cylinder = _cylinders.get(size)
	if cylinder == null:
		cylinder = _Cylinder.new()
		cylinder.shape.radius = radius
		cylinder.shape.height = height
		cylinder.params.shape = cylinder.shape
		_cylinders[size] = cylinder
	return cylinder


# Clears the exclude list set in this call (Guideline 2: set and cleared in the same call).
func _release(params: PhysicsShapeQueryParameters3D, excluded: bool) -> void:
	if excluded:
		params.exclude = _no_exclude


# Inserts `part_id` into `out`, kept in String order of `part_id`.
static func _insert_by_id(part_id: StringName, out: Array[StringName]) -> void:
	var at: int = out.size()
	var key: String = String(part_id)
	while at > 0 and key < String(out[at - 1]):
		at -= 1
	out.insert(at, part_id)
