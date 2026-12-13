## Test double for `WorldQuery` (ADR-0005's table; ADR-0010 Decision 2; ADR-0012 Decision 10).
## Sound's use stays as it was: with `hit` set every ray answers the scripted `hit` and `kind`.
## Otherwise each question is answered by plain arithmetic from scripted planes, axis-aligned boxes
## and parts (an upright cylinder against a plane or a box, with the box's rounded corners), and
## every call is counted by kind. The start rule and the gap rule are the real query's (stories 009,
## 011): a ray starting inside a box hits at fraction 0, a plane is solid behind its normal, and
## `ground_script` scripts a `ground_at` answer where a walker test needs one.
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
## `ground_at` calls so far.
var grounds: int = 0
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

var _shapes: Array[Shape] = []
# The nearest contact of the shape being cast; filled by the helpers below.
var _t: float = INF
var _normal: Vector3 = Vector3.ZERO


## Adds a plane, solid behind `plane.normal`, on `layer` (1 a chunk).
func add_plane(plane: Plane, ground_kind: StringName = &"", layer: int = 1) -> void:
	var shape: Shape = Shape.new()
	shape.is_plane = true
	shape.plane = plane
	shape.layer = layer
	shape.ground_kind = ground_kind
	_shapes.append(shape)


## Adds an axis-aligned box on `layer` (1 a chunk, 3 a body-only wall).
func add_box(box: AABB, ground_kind: StringName = &"", layer: int = 1) -> void:
	var shape: Shape = Shape.new()
	shape.box = box
	shape.layer = layer
	shape.ground_kind = ground_kind
	_shapes.append(shape)


## Adds a part: a box on layer 2 that answers as `HitKind.PART` with `part_id`.
func add_part(part_id: StringName, box: AABB, ground_kind: StringName = &"") -> void:
	add_box(box, ground_kind, 2)
	_shapes[-1].part_id = part_id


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
	var best: float = INF
	for shape: Shape in _shapes:
		if not _in_mask(shape, mask) or (shape.part_id != &"" and shape.part_id == exclude_part):
			continue
		_t = INF
		if shape.is_plane:
			_sweep_plane(feet, motion, radius, height, shape.plane)
		else:
			_sweep_box(feet, motion, radius, height, shape.box)
		if _t < best:
			best = _t
			out.hit = true
			out.kind = _kind_of(shape)
			out.normal = _normal
			out.part_id = shape.part_id
			out.point = _contact_point(feet + motion * _t, height, shape)
	if out.hit:
		var length: float = motion.length()
		out.fraction = maxf(0.0, best - (skin / length if length > 0.0 else 0.0))
	return out.hit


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


## Copies `ground_script` when set; else casts down the middle line through layers 1 and 2.
func ground_at(at: Vector3, top: float, bottom: float, _gap_radius: float,
		_along: Vector3, out: GroundHit) -> bool:
	grounds += 1
	if ground_script != null:
		out.copy_from(ground_script)
		return out.found
	var down: RayHit = RayHit.new()
	_cast_ray(Vector3(at.x, top, at.z), Vector3(at.x, bottom, at.z), WorldQuery.MASK_WORLD, down)
	out.found = down.hit
	out.kind = down.kind
	out.point = down.point
	out.height = down.point.y
	out.normal = down.normal
	out.ground_kind = down.ground_kind
	out.part_id = down.part_id
	out.body = RID()
	out.face_index = down.face_index
	out.by_gap = false
	return out.found


## Answers `cell`.
func cell_state(_at: Vector3) -> WorldQuery.CellState:
	cell_asks += 1
	return cell


## Answers `fall_out`.
func fall_out_height() -> float:
	fall_out_asks += 1
	return fall_out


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
		return shape.plane.distance_to(_support(feet, radius, height, shape.plane.normal)) < 0.0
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
