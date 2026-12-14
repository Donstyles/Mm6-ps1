## Test double for `WorldQuery` (ADR-0005's table; ADR-0010 Decision 2; ADR-0012 Decision 10).
## Sound's use stays as it was: with `hit` set every ray answers the scripted `hit` and `kind`.
## Otherwise each question is answered by plain arithmetic from scripted planes, axis-aligned boxes
## and parts (an upright cylinder against a plane or a box, with the box's rounded corners), and
## every call is counted by kind. The start rule and the gap rule are the real query's (stories 009,
## 011): a ray starting inside a box hits at fraction 0, a plane is solid behind its normal, and
## `ground_script` scripts a `ground_at` answer where a walker test needs one. Every sweep and
## `ground_at` is also logged with its figures (the walker's tests read the pieces from the logs),
## and `add_seam` scripts a ghost contact at a coplanar seam (world queries story 017, P12).
## Shapes may share a body (`body` on `add_plane` and `add_box`), as a baked chunk is one body; a
## sweep or up cast that starts inside, or within `start_touch` of, any shape of a named body
## passes every shape of that body, as Jolt's `cast_motion` does (ADR-0010 amendment of 2026-12-14,
## seventh; place-pipeline story 085). `add_far_rest_point` scripts a hit whose rest point lies off
## the contact that stopped the cast (world queries story 036, case 4).
class_name FakeWorldQuery
extends WorldQuery

## One scripted shape: a plane (solid behind its normal) or an axis-aligned box.
class Shape:
	extends RefCounted
	## True for a plane, false for a box.
	var is_plane: bool = false
	## The plane, when `is_plane`.
	var plane: Plane = Plane()
	## The box, when not `is_plane`.
	var box: AABB = AABB()
	## Collision layer, 1 to 3 (Decision 1): chunks 1, parts 2, body-only walls 3.
	var layer: int = 1
	## The part's id; &"" for a chunk or a wall.
	var part_id: StringName = &""
	## The ground kind its faces report.
	var ground_kind: StringName = &""
	## A plane's bounds: when it has a size, the plane's face answers only inside it (in plan for
	## sweeps and overlaps), so a ramp can end. The bounds' own sides are not faces.
	var bounds: AABB = AABB()
	## The body it belongs to; &"" makes it a body of its own (story 085).
	var body: StringName = &""


## Whether every ray hits (Sound's script); when false, rays answer from the shapes.
var hit: bool = false
## The kind a scripted hit reports.
var kind: WorldQuery.HitKind = WorldQuery.HitKind.STATIC
## Rays asked so far.
var rays: int = 0
## Sweeps asked so far.
var sweeps: int = 0
## Overlaps asked so far.
var overlaps: int = 0
## `up_cast_fraction` calls so far (story 026b). Each is also logged and counted as a sweep
## straight up (`sweeps`, `sweep_motions`, `up_sweeps`), so the walker's sweep tallies read as before.
var up_casts: int = 0
## `ground_at` calls so far.
var grounds: int = 0
## Rays cast inside `ground_at` (1 to 5 a call by Decision 5; 0 for a scripted answer).
var ground_rays: int = 0
## `cell_state` calls so far.
var cell_asks: int = 0
## `fall_out_height` calls so far.
var fall_out_asks: int = 0
## What `cell_state` answers for every cell.
var cell: WorldQuery.CellState = WorldQuery.CellState.QUERYABLE
## What `fall_out_height` answers.
var fall_out: float = -INF
## When set, `ground_at` copies this answer in place of its arithmetic.
var ground_script: GroundHit = null
## Metres a sweep stops short of its contact (`CollisionKnobs.skin`'s starting value).
var skin: float = 0.001
## Metres within which a sweep's start counts as touching a shape of a named body, so the cast
## passes that whole body (Jolt's start rule; story 085). 0: only a start inside passes it.
var start_touch: float = 0.0
## Each sweep's `feet`, in the order asked.
var sweep_starts: PackedVector3Array = PackedVector3Array()
## Each sweep's `motion`, in the order asked.
var sweep_motions: PackedVector3Array = PackedVector3Array()
## Each sweep's answered safe fraction, in the order asked.
var sweep_fractions: PackedFloat64Array = PackedFloat64Array()
## Each `ground_at`'s `at`, in the order asked.
var ground_ats: PackedVector3Array = PackedVector3Array()
## Each `ground_at`'s `top`, in the order asked.
var ground_tops: PackedFloat64Array = PackedFloat64Array()
## Each `ground_at`'s `bottom`, in the order asked.
var ground_bottoms: PackedFloat64Array = PackedFloat64Array()
## Each `ground_at`'s `gap_radius`, in the order asked.
var ground_gap_radii: PackedFloat64Array = PackedFloat64Array()

## The gap rule's along direction when `along` has no flat part (`PhysicsWorldQuery`'s).
const GAP_ALONG_STILL: Vector3 = Vector3(0.0, 0.0, -1.0)
## How near a sweep's start must be to a seam's point for the ghost contact to answer, m.
const SEAM_REACH: float = 0.001
## A sweep whose direction leaves the ghost's normal by more than this cosine is not stopped by it
## (a back-off cast moves away; a slide along the ghost's face is still stopped).
const SEAM_LEAVING: float = 0.001

var _shapes: Array[Shape] = []
var _up_hit: SweepHit = SweepHit.new()
var _stale_regions: Array[AABB] = []
var _stale_normals: PackedVector3Array = PackedVector3Array()
var _stale_parts: Array[StringName] = []
var _far_regions: Array[AABB] = []
var _far_shifts: PackedVector3Array = PackedVector3Array()
var _seam_points: PackedVector3Array = PackedVector3Array()
var _seam_normals: PackedVector3Array = PackedVector3Array()
# The named bodies the sweep being asked starts inside or touching (story 085).
var _started: Dictionary[StringName, bool] = {}
# The nearest contact of the shape being cast; filled by the helpers below.
var _t: float = INF
var _normal: Vector3 = Vector3.ZERO


## Adds a plane, solid behind `plane.normal`, on `layer` (1 a chunk); `bounds` with a size limits
## where its face answers (a ramp's run). `body` names the body it shares with other shapes (&"":
## a body of its own).
##
## Example:
## [codeblock]
## fake.add_plane(Plane(Vector3.UP, 0.0), &"stone", 1, AABB(), &"chunk")
## [/codeblock]
func add_plane(plane: Plane, ground_kind: StringName = &"", layer: int = 1,
		bounds: AABB = AABB(), body: StringName = &"") -> void:
	var shape: Shape = Shape.new()
	shape.is_plane = true
	shape.plane = plane
	shape.bounds = bounds
	shape.layer = layer
	shape.ground_kind = ground_kind
	shape.body = body
	_shapes.append(shape)


## Adds an axis-aligned box on `layer` (1 a chunk, 3 a body-only wall). `body` names the body it
## shares with other shapes (&"": a body of its own).
func add_box(box: AABB, ground_kind: StringName = &"", layer: int = 1,
		body: StringName = &"") -> void:
	var shape: Shape = Shape.new()
	shape.box = box
	shape.layer = layer
	shape.ground_kind = ground_kind
	shape.body = body
	_shapes.append(shape)


## Adds a part: a box on layer 2 that answers as `HitKind.PART` with `part_id`.
func add_part(part_id: StringName, box: AABB, ground_kind: StringName = &"") -> void:
	add_box(box, ground_kind, 2)
	_shapes[-1].part_id = part_id


## Moves the part `part_id`'s box to `box` (a walker test keeps it in step with the registry's
## transform; world queries story 022). A part not added: nothing happens.
func move_part(part_id: StringName, box: AABB) -> void:
	for shape: Shape in _shapes:
		if shape.part_id == part_id:
			shape.box = box


## Scripts a ghost contact (P12): a sweep starting within `SEAM_REACH` of `point` whose motion
## does not leave along `normal` answers fraction 0 with `normal`, before any shape is asked.
func add_seam(point: Vector3, normal: Vector3) -> void:
	_seam_points.append(point)
	_seam_normals.append(normal.normalized())


## Scripts amendment 3's rest info (world queries story 026b): a sweep that hits from `feet`
## inside `region` answers `normal` and `part_id` (kind PART when it names one) in place of its
## contact's own, as the engine's rest info names a part the cylinder still overlaps; unless
## `part_id` is the sweep's `exclude_part`, when the contact's own answer stands.
##
## Example:
## [codeblock]
## fake.add_stale_contact(AABB(Vector3(1, 0, -1), Vector3(1, 1, 2)), Vector3(0, 0, 1), &"crate")
## [/codeblock]
func add_stale_contact(region: AABB, normal: Vector3, part_id: StringName = &"") -> void:
	_stale_regions.append(region)
	_stale_normals.append(normal.normalized())
	_stale_parts.append(part_id)


## Scripts a rest point that is not the cast's stopping contact (world queries story 036, case 4):
## a sweep that hits from `feet` inside `region` answers its contact point moved by `shift`, its
## normal and fraction unchanged. On the gate court's rampart Jolt's rest info (margin
## `rest_margin`) named a point on a quad's inner diagonal 2.7 to 9 mm off the cylinder while the
## cast had stopped at a crease it touched.
##
## Example:
## [codeblock]
## fake.add_far_rest_point(AABB(Vector3(-10, -10, -10), Vector3(20, 20, 20)), Vector3(0.003, 0, 0))
## [/codeblock]
func add_far_rest_point(region: AABB, shift: Vector3) -> void:
	_far_regions.append(region)
	_far_shifts.append(shift)


## Clears the sweep and `ground_at` logs and the call counts (a test's set-up made calls).
func clear_log() -> void:
	sweep_starts.clear()
	sweep_motions.clear()
	sweep_fractions.clear()
	ground_ats.clear()
	ground_tops.clear()
	ground_bottoms.clear()
	ground_gap_radii.clear()
	rays = 0
	sweeps = 0
	up_casts = 0
	overlaps = 0
	grounds = 0
	ground_rays = 0


## Sweeps asked straight up (no flat part, rising): the walker's up casts.
func up_sweeps() -> int:
	var count: int = 0
	for motion: Vector3 in sweep_motions:
		if motion.x == 0.0 and motion.z == 0.0 and motion.y > 0.0:
			count += 1
	return count


## Fills `out` with the scripted answer when `hit` is set, else the nearest shape in `mask`.
func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
	rays += 1
	if hit:
		out.hit = true
		out.kind = kind
		out.point = to
		out.fraction = 1.0
		return true
	return _cast_ray(from, to, mask, out)


## Sweeps an upright cylinder against the shapes in `mask`, leaving out `exclude_part`.
func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
		exclude_part: StringName, out: SweepHit) -> bool:
	sweeps += 1
	out.hit = false
	out.kind = WorldQuery.HitKind.STATIC
	out.fraction = 1.0
	out.point = feet + motion
	out.normal = Vector3.ZERO
	out.part_id = &""
	sweep_starts.append(feet)
	sweep_motions.append(motion)
	if _ghost(feet, motion, out):
		sweep_fractions.append(out.fraction)
		return true
	_started_bodies(feet, radius, height, mask)
	var best: float = INF
	for shape: Shape in _shapes:
		if not _in_mask(shape, mask) or (shape.part_id != &"" and shape.part_id == exclude_part):
			continue
		if shape.body != &"" and _started.has(shape.body):
			continue
		_t = INF
		if shape.is_plane:
			_sweep_plane(feet, motion, radius, height, shape.plane)
			if _t < INF and not _in_bounds(shape, _support(feet, radius, height, shape.plane.normal) + motion * _t):
				_t = INF
		else:
			_sweep_box(feet, motion, radius, height, shape.box)
		if _t < best:
			best = _t
			out.hit = true
			out.kind = _kind_of(shape)
			out.normal = _normal
			out.part_id = shape.part_id
			if shape.is_plane:
				# The touching point of the cylinder (its support toward the plane), not the
				# middle line projected (party movement story 006, lead ruling 2).
				out.point = _support(feet + motion * _t, radius, height, shape.plane.normal)
			else:
				out.point = _contact_point(feet + motion * _t, height, shape)
	if out.hit:
		var length: float = motion.length()
		out.fraction = maxf(0.0, best - (skin / length if length > 0.0 else 0.0))
		_stale(feet, exclude_part, out)
		for index: int in _far_regions.size():
			if _far_regions[index].has_point(feet):
				out.point += _far_shifts[index]
				break
	sweep_fractions.append(out.fraction)
	return out.hit


## The safe fraction (1.0 when clear) of the cylinder at `feet` swept straight up by `rise`: this
## fake's own `sweep`, so it is logged and counted as one (story 026b).
func up_cast_fraction(feet: Vector3, rise: float, radius: float, height: float, mask: int) -> float:
	up_casts += 1
	if not sweep(feet, Vector3.UP * rise, radius, height, mask, &"", _up_hit):
		return 1.0
	return _up_hit.fraction


## True when a shape in `mask` overlaps the cylinder; `out_parts` gets the part ids, sorted.
func overlap(feet: Vector3, radius: float, height: float, mask: int,
		out_parts: Array[StringName]) -> bool:
	overlaps += 1
	out_parts.clear()
	var any: bool = false
	for shape: Shape in _shapes:
		if not _in_mask(shape, mask) or not _overlaps(feet, radius, height, shape):
			continue
		any = true
		if shape.part_id != &"":
			out_parts.append(shape.part_id)
	out_parts.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return any


## Copies `ground_script` when set; else casts down the middle line through layers 1 and 2, and
## on a miss with `gap_radius` > 0 follows Decision 5 as `PhysicsWorldQuery` does: the along pair
## (`along` flattened; -Z when it has no flat part), then the across pair, each stopping at its
## first miss; a pair whose rays both hit is ground (the higher, `by_gap`). Counts `ground_rays`.
func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
		along: Vector3, out: GroundHit) -> bool:
	grounds += 1
	ground_ats.append(at)
	ground_tops.append(top)
	ground_bottoms.append(bottom)
	ground_gap_radii.append(gap_radius)
	if ground_script != null:
		out.copy_from(ground_script)
		return out.found
	_clear_ground(out, at)
	if top <= bottom:
		return false
	if _ground_ray(at, top, bottom, out):
		return true
	if gap_radius <= 0.0:
		return false
	var flat: Vector3 = Vector3(along.x, 0.0, along.z)
	var dir: Vector3 = flat.normalized() if flat.length_squared() > 0.0 else GAP_ALONG_STILL
	var step: Vector3 = dir * gap_radius
	if _gap_pair(at, step, top, bottom, out):
		return true
	return _gap_pair(at, Vector3(-step.z, 0.0, step.x), top, bottom, out)


## Answers `cell`.
func cell_state(_at: Vector3) -> WorldQuery.CellState:
	cell_asks += 1
	return cell


## Answers `fall_out`.
func fall_out_height() -> float:
	fall_out_asks += 1
	return fall_out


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


# One ground ray down through (at.x, at.z) in layers 1 and 2; fills `out` on a hit.
func _ground_ray(at: Vector3, top: float, bottom: float, out: GroundHit) -> bool:
	ground_rays += 1
	var down: RayHit = RayHit.new()
	if not _cast_ray(Vector3(at.x, top, at.z), Vector3(at.x, bottom, at.z), WorldQuery.MASK_WORLD, down):
		return false
	out.found = true
	out.kind = down.kind
	out.point = down.point
	out.height = down.point.y
	out.normal = down.normal
	out.ground_kind = down.ground_kind
	out.part_id = down.part_id
	out.body = RID()
	out.face_index = down.face_index
	out.by_gap = false
	return true


# One gap pair at `at + offset` and `at - offset`: ground when both hit, the higher kept (the first
# on a tie); the second ray is not cast when the first misses.
func _gap_pair(at: Vector3, offset: Vector3, top: float, bottom: float, out: GroundHit) -> bool:
	var first: GroundHit = GroundHit.new()
	if not _ground_ray(at + offset, top, bottom, first):
		return false
	var second: GroundHit = GroundHit.new()
	if not _ground_ray(at - offset, top, bottom, second):
		return false
	out.copy_from(first if first.height >= second.height else second)
	out.by_gap = true
	return true


func _in_bounds(shape: Shape, point: Vector3) -> bool:
	if not shape.is_plane or shape.bounds.size == Vector3.ZERO:
		return true
	var lo: Vector3 = shape.bounds.position - Vector3.ONE * 0.000001
	var hi: Vector3 = shape.bounds.end + Vector3.ONE * 0.000001
	return point.x >= lo.x and point.x <= hi.x and point.z >= lo.z and point.z <= hi.z \
			and point.y >= lo.y and point.y <= hi.y


# A scripted stale rest info (see `add_stale_contact`): the first region holding `feet` whose part
# is not `exclude` names its normal and part in `out`.
func _stale(feet: Vector3, exclude: StringName, out: SweepHit) -> void:
	for index: int in _stale_regions.size():
		var part_id: StringName = _stale_parts[index]
		if part_id != &"" and part_id == exclude:
			continue
		if not _stale_regions[index].grow(0.000001).has_point(feet):
			continue
		out.normal = _stale_normals[index]
		out.part_id = part_id
		out.kind = WorldQuery.HitKind.PART if part_id != &"" else WorldQuery.HitKind.STATIC
		return


# A scripted ghost contact at a seam: fraction 0 with the seam's normal (see `add_seam`).
func _ghost(feet: Vector3, motion: Vector3, out: SweepHit) -> bool:
	if motion.length_squared() == 0.0:
		return false
	for index: int in _seam_points.size():
		var normal: Vector3 = _seam_normals[index]
		if feet.distance_to(_seam_points[index]) <= SEAM_REACH \
				and motion.normalized().dot(normal) <= SEAM_LEAVING:
			out.hit = true
			out.fraction = 0.0
			out.point = feet
			out.normal = normal
			return true
	return false


func _cast_ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool:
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
	var motion: Vector3 = to - from
	var best: float = INF
	for shape: Shape in _shapes:
		if not _in_mask(shape, mask):
			continue
		_t = INF
		var inside: bool = false
		if shape.is_plane:
			_cast_plane(from, motion, shape.plane)
			if _t < INF and not _in_bounds(shape, from + motion * _t):
				_t = INF
		else:
			inside = _slab(from, motion, shape.box.position, shape.box.end) == 2
			if inside:
				_t = 0.0
				_normal = -motion.normalized()
		if _t < best:
			best = _t
			out.hit = true
			out.kind = _kind_of(shape)
			out.point = from + motion * _t
			out.normal = _normal
			out.fraction = _t
			out.part_id = shape.part_id
			out.face_index = 0
			out.ground_kind = shape.ground_kind
			out.started_inside = inside
	return out.hit


# Fills `_started` with the named bodies in `mask` that the cylinder at `feet` is inside or within
# `start_touch` of (Jolt's start rule; story 085).
func _started_bodies(feet: Vector3, radius: float, height: float, mask: int) -> void:
	_started.clear()
	for shape: Shape in _shapes:
		if shape.body == &"" or _started.has(shape.body) or not _in_mask(shape, mask):
			continue
		if _touches(feet, radius, height, shape, start_touch):
			_started[shape.body] = true


# True when the cylinder at `feet` is inside `shape` or within `reach` of it.
func _touches(feet: Vector3, radius: float, height: float, shape: Shape, reach: float) -> bool:
	if shape.is_plane:
		var support: Vector3 = _support(feet, radius, height, shape.plane.normal)
		return shape.plane.distance_to(support) <= reach and _in_bounds(shape, support)
	var lo: Vector3 = shape.box.position
	var hi: Vector3 = shape.box.end
	if feet.y > hi.y + reach or feet.y + height < lo.y - reach:
		return false
	var nearest: Vector2 = Vector2(clampf(feet.x, lo.x, hi.x), clampf(feet.z, lo.z, hi.z))
	return Vector2(feet.x, feet.z).distance_to(nearest) <= radius + reach


func _in_mask(shape: Shape, mask: int) -> bool:
	return mask & (1 << (shape.layer - 1)) != 0


func _kind_of(shape: Shape) -> WorldQuery.HitKind:
	return WorldQuery.HitKind.PART if shape.part_id != &"" else WorldQuery.HitKind.STATIC


# A point moving by `motion` crossing the plane from its front: sets `_t` and `_normal`.
func _cast_plane(origin: Vector3, motion: Vector3, plane: Plane) -> void:
	var d0: float = plane.distance_to(origin)
	var d1: float = plane.distance_to(origin + motion)
	if d0 >= 0.0 and d1 < 0.0:
		_t = d0 / (d0 - d1)
		_normal = plane.normal


# The cylinder's lowest point along the plane's normal, swept: a start behind it passes.
func _sweep_plane(feet: Vector3, motion: Vector3, radius: float, height: float, plane: Plane) -> void:
	var support: Vector3 = _support(feet, radius, height, plane.normal)
	if plane.distance_to(support) >= 0.0:
		_cast_plane(support, motion, plane)


func _support(feet: Vector3, radius: float, height: float, normal: Vector3) -> Vector3:
	var flat: Vector3 = Vector3(-normal.x, 0.0, -normal.z)
	var point: Vector3 = feet + (Vector3.UP * height if normal.y < 0.0 else Vector3.ZERO)
	if flat.length_squared() > 0.0:
		point += flat.normalized() * radius
	return point


# The feet point against the box grown by the cylinder: two slabs and four corner columns. A
# start inside any of them passes the whole box (a cast that starts inside passes).
func _sweep_box(feet: Vector3, motion: Vector3, radius: float, height: float, box: AABB) -> void:
	var lo: Vector3 = box.position
	var hi: Vector3 = box.end
	var y_lo: float = lo.y - height
	var best: float = INF
	var best_normal: Vector3 = Vector3.ZERO
	var grown: PackedVector3Array = PackedVector3Array([
			Vector3(lo.x - radius, y_lo, lo.z), Vector3(hi.x + radius, hi.y, hi.z),
			Vector3(lo.x, y_lo, lo.z - radius), Vector3(hi.x, hi.y, hi.z + radius)])
	for pair: int in 2:
		var found: int = _slab(feet, motion, grown[pair * 2], grown[pair * 2 + 1])
		if found == 2:
			return
		if found == 1 and _t < best:
			best = _t
			best_normal = _normal
	for corner: Vector2 in [Vector2(lo.x, lo.z), Vector2(lo.x, hi.z), Vector2(hi.x, lo.z), Vector2(hi.x, hi.z)]:
		var flat_from: Vector2 = Vector2(feet.x, feet.z) - corner
		if flat_from.length() < radius and feet.y > y_lo and feet.y < hi.y:
			return
		_column(feet, motion, corner, radius, y_lo, hi.y)
		if _t < best:
			best = _t
			best_normal = _normal
	_t = best
	_normal = best_normal


# A vertical column of `radius` round `corner` from `y_lo` to `y_hi`: side and caps.
func _column(origin: Vector3, motion: Vector3, corner: Vector2, radius: float, y_lo: float, y_hi: float) -> void:
	_t = INF
	var rel: Vector2 = Vector2(origin.x, origin.z) - corner
	var dir: Vector2 = Vector2(motion.x, motion.z)
	var a: float = dir.length_squared()
	if a > 0.0:
		var b: float = 2.0 * rel.dot(dir)
		var c: float = rel.length_squared() - radius * radius
		var disc: float = b * b - 4.0 * a * c
		if disc >= 0.0:
			var t: float = (-b - sqrt(disc)) / (2.0 * a)
			var y: float = origin.y + motion.y * t
			if t >= 0.0 and t <= 1.0 and y >= y_lo and y <= y_hi:
				_t = t
				var side: Vector2 = (rel + dir * t).normalized()
				_normal = Vector3(side.x, 0.0, side.y)
	if motion.y != 0.0:
		var cap: float = y_hi if motion.y < 0.0 else y_lo
		var t: float = (cap - origin.y) / motion.y
		if t >= 0.0 and t <= 1.0 and t < _t and (rel + dir * t).length() <= radius:
			_t = t
			_normal = Vector3.UP if motion.y < 0.0 else Vector3.DOWN


# Slab test of a point moving by `motion` against the box `lo` to `hi`: 0 none, 1 a hit (sets
# `_t` and `_normal`), 2 it starts inside.
func _slab(origin: Vector3, motion: Vector3, lo: Vector3, hi: Vector3) -> int:
	var t_enter: float = -INF
	var t_exit: float = INF
	var normal: Vector3 = Vector3.ZERO
	for axis: int in 3:
		if absf(motion[axis]) < 0.000000001:
			if origin[axis] < lo[axis] or origin[axis] > hi[axis]:
				return 0
			continue
		var t1: float = (lo[axis] - origin[axis]) / motion[axis]
		var t2: float = (hi[axis] - origin[axis]) / motion[axis]
		var face: Vector3 = Vector3.ZERO
		face[axis] = -1.0 if motion[axis] > 0.0 else 1.0
		if t1 > t2:
			var swap: float = t1
			t1 = t2
			t2 = swap
		if t1 > t_enter:
			t_enter = t1
			normal = face
		t_exit = minf(t_exit, t2)
	if t_enter > t_exit or t_exit < 0.0:
		return 0
	if t_enter < 0.0:
		return 2
	if t_enter > 1.0:
		return 0
	_t = t_enter
	_normal = normal
	return 1


func _overlaps(feet: Vector3, radius: float, height: float, shape: Shape) -> bool:
	if shape.is_plane:
		var support: Vector3 = _support(feet, radius, height, shape.plane.normal)
		return shape.plane.distance_to(support) < 0.0 and _in_bounds(shape, support)
	var lo: Vector3 = shape.box.position
	var hi: Vector3 = shape.box.end
	if feet.y >= hi.y or feet.y + height <= lo.y:
		return false
	var nearest: Vector2 = Vector2(clampf(feet.x, lo.x, hi.x), clampf(feet.z, lo.z, hi.z))
	return Vector2(feet.x, feet.z).distance_to(nearest) < radius


# Where the cylinder standing at `at` touches the shape: the axis clamped into a box, or the
# lowest point along a plane's normal.
func _contact_point(at: Vector3, height: float, shape: Shape) -> Vector3:
	if shape.is_plane:
		return shape.plane.project(at)
	var lo: Vector3 = shape.box.position
	var hi: Vector3 = shape.box.end
	var y: float = clampf(at.y, lo.y, hi.y)
	if _normal.y > 0.0:
		y = hi.y
	elif _normal.y < 0.0:
		y = lo.y
	elif at.y + height < lo.y:
		y = lo.y
	return Vector3(clampf(at.x, lo.x, hi.x), y, clampf(at.z, lo.z, hi.z))
