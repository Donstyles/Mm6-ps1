## The real `WorldQuery` (ADR-0010 Decision 2, Key Interfaces; architecture section 6.6 and 13.3):
## answers each question from the engine's space of the `World3D` it is handed, reading that
## world's direct space state inside every call and never keeping it (Guideline 2). Layers and
## masks are Decision 1's; a part is told from a chunk by its body's RID through
## `MoverRegistry.part_of`, never by layer.
##
## Built by world queries stories 009 (`ray` and the start rule), 010 (`sweep`, `overlap`), 011
## (`ground_at` and the gap rule), 012 (`NOT_LOADED`), 013 (ground kinds and the fall-out height)
## and 026b (`up_cast_fraction`).
##
## Ground kinds (Decision 7): every STATIC and PART hit of `ray` and `ground_at` reads its kind
## from the hit's body and `face_index` through `kinds.ground_kind(body, face_index)` (World
## structure's `GroundKinds` view of the held place, ADR-0008), with no engine query; a miss, a
## `NOT_LOADED` hit and a sweep carry &"". `fall_out_height` answers `kinds.fall_out_height()`
## (Decision 9: the held place's `PlaceManifest.fall_out_height`, -INF with none held). With
## `kinds` null every kind is &"" and the fall-out height -INF (the scratch-space tests).
##
## Not loaded (Decision 2; ADR-0008 Decision 5): a cell that is not `QUERYABLE` is closed. Each
## call walks the cells' grid (`cells.cell_size`, squares half-open from the origin, ADR-0001
## Decision 6) in plan, since cells are columns: a ray along its segment, a sweep and an overlap
## over the square that bounds the cylinder, `ground_at` at its middle line and at each gap ray.
## The engine is asked only up to the first closed cell; if nothing nearer hit, the answer is
## kind `NOT_LOADED` at that border: a blocking hit to a ray, a wall to a sweep, overlap to a body,
## and never ground (never a fall). A call that stays in one queryable cell reads one cell state.
## The first touch of each closed cell logs one fault, until `forget_faults` (EPIC lead ruling 1:
## once per cell per place visit). With `cells` null every cell reads `QUERYABLE` and no grid is
## walked (the scratch-space tests of stories 009 to 011).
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
## The cells' side, read once from `cells` at `setup`; 0 when there is no grid to walk.
var _cell_size: float = 0.0
## Closed cells already logged since the last `forget_faults` (cell index in plan).
var _faulted: Dictionary[Vector2i, bool] = {}
## The last walk's cut: the normal of the border met (zero when it started closed) and its cell.
var _cut_normal: Vector3 = Vector3.ZERO
var _cut_cell: Vector2i = Vector2i.ZERO
## `_slab_in`'s second answer (the end of its interval), kept to avoid a returned pair.
var _slab_out: float = 0.0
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
## tells a part by its RID, the cell states (`state_at(point)` and a `cell_size` read; null: every
## cell queryable), the ground kinds (`ground_kind(body, face_index)` and `fall_out_height()`;
## null: no kinds and a fall-out height of -INF), the collision knobs and the logger.
## Called once. A `cells` whose `cell_size` is not above 0 logs one fault and walks no grid.
##
## Key Interfaces types `cells` as `CellStates` and `kinds` as `GroundKinds`; neither class exists
## yet (world structure's), so both are typed `RefCounted` until they do (ADR-0010's third
## amendment), and both are read by name.
func setup(world: World3D, registry: MoverRegistry, cells: RefCounted, kinds: RefCounted,
		knobs: CollisionKnobs, logger: Log) -> void:
	_world = world
	_registry = registry
	_cells = cells
	_kinds = kinds
	_knobs = knobs
	_logger = logger if logger != null else NullLog.new()
	_cell_size = 0.0
	if _cells != null:
		var size: float = _cells.cell_size
		if size > 0.0:
			_cell_size = size
		else:
			_logger.fault(&"world_query", "setup: cell_size %f is not above 0; no grid walked" % size)


## Forgets which closed cells have been logged, so the next touch of each logs again. Called when
## a place visit ends (EPIC lead ruling 1: one fault per cell per place visit).
func forget_faults() -> void:
	_faulted.clear()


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
##
## Not loaded: the line is walked cell by cell in plan and cast only up to the first closed cell;
## with nothing nearer the answer is kind `NOT_LOADED` at that border, its normal facing back
## across it. A ray starting in a closed cell is blocked at its start with no engine query.
func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
	_clear_ray(out, from)
	var line: Vector3 = to - from
	var length: float = line.length()
	if length <= 0.0:
		return false
	var dir: Vector3 = line / length
	var cut: float = _cut_line(from, line)
	if cut <= 0.0:
		_fill_ray_not_loaded(out, from, 0.0, -dir)
		return true
	var end: Vector3 = to if cut >= 1.0 else from + line * cut
	if _ray_engine(from, end, dir, length, mask, out):
		return true
	if cut >= 1.0:
		return false
	_fill_ray_not_loaded(out, end, cut, _cut_normal)
	return true


# The engine's half of `ray`: the start rule on the line from `from` to `to` (cut short of any
# closed cell); fractions are of the whole line, `length` long along `dir`.
func _ray_engine(from: Vector3, to: Vector3, dir: Vector3, length: float, mask: int,
		out: RayHit) -> bool:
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
##
## Not loaded: the square that bounds the cylinder in plan is swept over the cells' grid; the cast
## is made only up to where that square first reaches into a closed cell, and with nothing nearer
## the answer is kind `NOT_LOADED` there: `fraction` with the square on the border, `point` on the
## border at the feet's height, `normal` facing back across it. A square already over a closed
## cell is a wall at fraction 0 with no engine query.
func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
		exclude_part: StringName, out: SweepHit) -> bool:
	out.hit = false
	out.kind = WorldQuery.HitKind.STATIC
	out.fraction = 1.0
	out.point = feet + motion
	out.normal = Vector3.ZERO
	out.part_id = &""
	var cut: float = _cut_box(feet, motion, radius)
	if cut <= 0.0:
		_fill_sweep_not_loaded(out, feet, motion, radius, 0.0)
		return true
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
	var reach: Vector3 = motion * cut if cut < 1.0 else motion
	params.transform = Transform3D(Basis.IDENTITY, feet + Vector3(0.0, height * 0.5, 0.0))
	params.motion = reach
	params.margin = 0.0
	cast_queries += 1
	var cast: PackedFloat32Array = state.cast_motion(params)
	var safe: float = cast[0]
	if safe >= 1.0:
		_release(params, excluded)
		if cut >= 1.0:
			return false
		_fill_sweep_not_loaded(out, feet, motion, radius, cut)
		return true
	out.hit = true
	out.fraction = safe * cut if cut < 1.0 else safe
	params.transform = Transform3D(Basis.IDENTITY,
			feet + reach * safe + Vector3(0.0, height * 0.5, 0.0))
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


## Decision 3 step 2a's up cast (story 026b): the safe fraction (1.0 when clear) of the upright
## cylinder at `feet` swept straight up by `rise` in `mask`. Costs 1 engine `cast_motion` and never
## a rest info, so it is the 1 query Decision 3 counts. A `rise` not above 0 answers 1.0 with no
## query. Not loaded: a cylinder whose square in plan reaches into a closed cell stands in a wall
## and answers 0 with no engine query (its first touch logged, as `sweep`).
##
## Example:
## [codeblock]
## var lift: float = query.up_cast_fraction(feet, 0.4, 0.4, 1.8, WorldQuery.MASK_BODY) * 0.4
## [/codeblock]
func up_cast_fraction(feet: Vector3, rise: float, radius: float, height: float, mask: int) -> float:
	if rise <= 0.0:
		return 1.0
	if _cut_box(feet, Vector3.ZERO, radius) <= 0.0:
		_touch(_cut_cell)
		return 0.0
	var params: PhysicsShapeQueryParameters3D = _cylinder(radius, height).params
	params.collision_mask = mask
	params.transform = Transform3D(Basis.IDENTITY, feet + Vector3(0.0, height * 0.5, 0.0))
	params.motion = Vector3.UP * rise
	params.margin = 0.0
	cast_queries += 1
	var cast: PackedFloat32Array = _world.direct_space_state.cast_motion(params)
	return minf(cast[0], 1.0)


## True when anything in `mask` overlaps the upright cylinder standing at `feet`; `out_parts` is
## cleared, then gets each overlapping part's id once, sorted by `part_id` (String order, as
## `MoverRegistry` keeps parts). Costs 1 engine `intersect_shape`, which gives no order.
##
## Not loaded: true as well when the square bounding the cylinder in plan reaches into a closed
## cell (a body there stands inside a wall); the engine is still asked, for the parts.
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
	if _cut_box(feet, Vector3.ZERO, radius) <= 0.0:
		_touch(_cut_cell)
		return true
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
## `GAP_ALONG_STILL`. `ground_kind` is the struck face's, through `kinds` (story 013).
##
## Not loaded: a middle line in a closed cell answers not found with kind `NOT_LOADED` (a wall,
## never a fall) and casts nothing. A gap ray whose line is in a closed cell is not cast, and its
## pair is not ground.
func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
		along: Vector3, out: GroundHit) -> bool:
	_clear_ground(out, at)
	if top <= bottom:
		return false
	if not _open_at(at.x, at.z):
		out.kind = WorldQuery.HitKind.NOT_LOADED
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


## The state of the cell holding `at`, read from the cell states with no engine query (Decision 2;
## `CellStates.state_at`: `NOT_LOADED` outside every cell). `QUERYABLE` when `cells` is null.
func cell_state(at: Vector3) -> WorldQuery.CellState:
	if _cells == null:
		return WorldQuery.CellState.QUERYABLE
	return _cells.state_at(at)


## The height below which a body has fallen out of the held place (Decision 9): the ground kinds
## view's `fall_out_height()`, the place manifest's; -INF when no place is held or `kinds` is null.
## No engine query.
func fall_out_height() -> float:
	if _kinds == null:
		return -INF
	return _kinds.fall_out_height()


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
# A ray whose line is in a closed cell is not cast and counts as a miss.
func _gap_pair(state: PhysicsDirectSpaceState3D, at: Vector3, offset: Vector3, top: float,
		bottom: float, out: GroundHit) -> bool:
	if not _open_at(at.x + offset.x, at.z + offset.z):
		return false
	var ahead: Dictionary = _cast_down(state, at.x + offset.x, at.z + offset.z, top, bottom)
	if ahead.is_empty():
		return false
	if not _open_at(at.x - offset.x, at.z - offset.z):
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
	out.ground_kind = _kind_of(body, out.face_index)
	out.by_gap = by_gap


# The ground kind of face `face_index` of `body` through the ground kinds view (Decision 7); &""
# with no view.
func _kind_of(body: RID, face_index: int) -> StringName:
	if _kinds == null:
		return &""
	return _kinds.ground_kind(body, face_index)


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
	out.ground_kind = _kind_of(body, out.face_index)
	out.started_inside = stands
	if stands:
		out.fraction = 0.0  # `out.point` stays at the ray's start (`_clear_ray`)
	else:
		out.fraction = clampf(dir.dot(point - start) / length, 0.0, 1.0)
		out.point = point


# Fills `out` as a `NOT_LOADED` blocking hit at `point`, `fraction` along the line, and logs the
# first touch of the cut cell.
func _fill_ray_not_loaded(out: RayHit, point: Vector3, fraction: float, normal: Vector3) -> void:
	out.hit = true
	out.kind = WorldQuery.HitKind.NOT_LOADED
	out.point = point
	out.normal = normal
	out.fraction = fraction
	out.started_inside = fraction <= 0.0
	_touch(_cut_cell)


# Fills `out` as a `NOT_LOADED` wall met at `fraction` of `motion`: the point on the border at the
# feet's height (the feet when it started closed), and logs the first touch of the cut cell.
func _fill_sweep_not_loaded(out: SweepHit, feet: Vector3, motion: Vector3, radius: float,
		fraction: float) -> void:
	out.hit = true
	out.kind = WorldQuery.HitKind.NOT_LOADED
	out.fraction = fraction
	out.normal = _cut_normal
	out.point = feet + motion * fraction - _cut_normal * radius
	if _cut_normal == Vector3.ZERO and motion != Vector3.ZERO:
		out.normal = -motion.normalized()
	_touch(_cut_cell)


# True when the cell holding plan point (x, z) is queryable (always with no grid). A closed one
# is logged on its first touch.
func _open_at(x: float, z: float) -> bool:
	if _cell_size <= 0.0:
		return true
	var cell: Vector2i = Vector2i(floori(x / _cell_size), floori(z / _cell_size))
	if _cell_open(cell):
		return true
	_touch(cell)
	return false


# True when cell `cell` (index in plan) is `QUERYABLE`, read at its square's middle.
func _cell_open(cell: Vector2i) -> bool:
	var middle: Vector3 = Vector3((cell.x + 0.5) * _cell_size, 0.0, (cell.y + 0.5) * _cell_size)
	var state: WorldQuery.CellState = _cells.state_at(middle)
	return state == WorldQuery.CellState.QUERYABLE


# Logs one fault for closed cell `cell`, the first time it is touched since `forget_faults`.
func _touch(cell: Vector2i) -> void:
	if _faulted.has(cell):
		return
	_faulted[cell] = true
	_logger.fault(&"world_query", "NOT_LOADED touched: cell (%d, %d) is not queryable"
			% [cell.x, cell.y])


# Walks the cells the segment from `from` along `line` crosses in plan, in order (a grid walk),
# and answers the fraction where it first enters a closed cell: 0 when it starts in one, 1 when
# it meets none. Sets `_cut_normal` (facing back across the border; zero at 0) and `_cut_cell`.
# A cell the line only touches at a corner or a start on its border is not entered.
func _cut_line(from: Vector3, line: Vector3) -> float:
	_cut_normal = Vector3.ZERO
	if _cell_size <= 0.0:
		return 1.0
	var size: float = _cell_size
	var cell: Vector2i = Vector2i(floori(from.x / size), floori(from.z / size))
	var step_x: int = int(signf(line.x))
	var step_z: int = int(signf(line.z))
	var next_x: float = INF
	var next_z: float = INF
	var delta_x: float = INF
	var delta_z: float = INF
	if step_x != 0:
		var edge_x: float = (cell.x + (1 if step_x > 0 else 0)) * size
		next_x = (edge_x - from.x) / line.x
		delta_x = size / absf(line.x)
	if step_z != 0:
		var edge_z: float = (cell.y + (1 if step_z > 0 else 0)) * size
		next_z = (edge_z - from.z) / line.z
		delta_z = size / absf(line.z)
	var enter: float = 0.0
	var normal: Vector3 = Vector3.ZERO
	while true:
		var leave: float = minf(minf(next_x, next_z), 1.0)
		if (leave > enter or (leave >= 1.0 and enter <= 0.0)) and not _cell_open(cell):
			_cut_normal = normal
			_cut_cell = cell
			return enter
		if leave >= 1.0:
			return 1.0
		if next_x <= next_z:
			cell.x += step_x
			enter = next_x
			next_x += delta_x
			normal = Vector3(-step_x, 0.0, 0.0)
		else:
			cell.y += step_z
			enter = next_z
			next_z += delta_z
			normal = Vector3(0.0, 0.0, -step_z)
	return 1.0


# The fraction of `motion` at which the square of half side `radius` round `feet` (in plan) first
# reaches into a closed cell, by each cell its swept bounds cover: 0 when it starts over one, 1
# when it meets none. A square touching a border without crossing it is not in that cell. Sets
# `_cut_normal` (facing back across the border met; zero at 0) and `_cut_cell`.
func _cut_box(feet: Vector3, motion: Vector3, radius: float) -> float:
	_cut_normal = Vector3.ZERO
	if _cell_size <= 0.0:
		return 1.0
	var size: float = _cell_size
	var lo_x: float = minf(feet.x, feet.x + motion.x) - radius
	var hi_x: float = maxf(feet.x, feet.x + motion.x) + radius
	var lo_z: float = minf(feet.z, feet.z + motion.z) - radius
	var hi_z: float = maxf(feet.z, feet.z + motion.z) + radius
	var best: float = 1.0
	for ix: int in range(floori(lo_x / size), floori(hi_x / size) + 1):
		var x_in: float = _slab_in(feet.x, motion.x, radius, ix * size, (ix + 1) * size)
		var x_out: float = _slab_out
		if x_in >= best or x_in >= x_out:
			continue
		for iz: int in range(floori(lo_z / size), floori(hi_z / size) + 1):
			var z_in: float = _slab_in(feet.z, motion.z, radius, iz * size, (iz + 1) * size)
			var z_out: float = _slab_out
			var enter: float = maxf(maxf(x_in, z_in), 0.0)
			if enter >= best or enter >= minf(x_out, z_out):
				continue
			var cell: Vector2i = Vector2i(ix, iz)
			if _cell_open(cell):
				continue
			best = enter
			_cut_cell = cell
			if enter <= 0.0:
				_cut_normal = Vector3.ZERO
			elif x_in >= z_in:
				_cut_normal = Vector3(-signf(motion.x), 0.0, 0.0)
			else:
				_cut_normal = Vector3(0.0, 0.0, -signf(motion.z))
	return best


# The open interval of time, on one axis, in which a span of half width `half` round `start`
# moving by `move` overlaps [lo, hi]: answers its start and leaves its end in `_slab_out`. Empty
# (start INF) when it never overlaps; all time (-INF to INF) when it overlaps and does not move.
func _slab_in(start: float, move: float, half: float, lo: float, hi: float) -> float:
	if move == 0.0:
		if start - half < hi and start + half > lo:
			_slab_out = INF
			return -INF
		_slab_out = -INF
		return INF
	var a: float = (lo - half - start) / move
	var b: float = (hi + half - start) / move
	_slab_out = maxf(a, b)
	return minf(a, b)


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
