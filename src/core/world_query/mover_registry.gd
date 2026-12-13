## Every body in play, the party's and each creature's, held as an upright cylinder by our own
## arithmetic, never an engine body, so bodies never block rays (ADR-0010 Decision 8; Hits rule
## 11; architecture section 6.6). Held as its concrete class and real in tests; built once by App
## (ADR-0005: no autoload).
##
## Bodies are kept in a uniform grid of `grid_size` squares (`registry_grid`, 4 m by default) on
## the flat plane (x, z): a body sits in every square its circle meets, so a query looks only into
## the squares its own area meets and tests each body found there exactly. Every query writes into
## a caller-owned `out`, cleared then filled, and allocates nothing (ADR-0010 Decision 2).
##
## Usage:
## [codeblock]
## var registry: MoverRegistry = MoverRegistry.new(clocks, knobs.registry_grid)
## registry.set_body(BearerId.party(), feet, 0.4, 1.8)  # the owner, in w4_bodies
## var near: Array[BearerId] = []  # held by the caller and reused
## registry.bodies_near(centre, 3.0, near)  # bearer order
## [/codeblock]
class_name MoverRegistry
extends RefCounted

## Read in place of a square with no entry in `_cells` (read-only).
const _NO_BODIES: Array = []

var _clocks: ClockView
var _grid: float
## Every body, keyed by `_key(id)`.
var _bodies: Dictionary[Vector3i, _Body] = {}
## The same bodies in a list, walked when a query's area covers more squares than there are bodies.
var _list: Array[_Body] = []
## Grid square to the bodies whose circle meets it. A square with no body has no entry.
var _cells: Dictionary[Vector2i, Array] = {}
## Raised once per query; a body whose `seen` equals it is already answered (no duplicates when a
## body sits in several squares).
var _stamp: int = 0
## Reused by `set_body` to work out a body's squares.
var _scratch_squares: Array[Vector2i] = []
## Reused by `_gather`: the bodies found in a query's squares, each once. Only the first
## `_found_count` entries are this query's; the array only grows, so a query allocates nothing
## once it has seen its largest crowd.
var _found: Array[_Body] = []
var _found_count: int = 0


## The parts, keyed by `part_id`.
var _parts: Dictionary[StringName, _Part] = {}
## The same parts in `part_id` order (kept so at `add_part`), walked by `moved_parts`.
var _part_order: Array[_Part] = []
## A part's server body to its `part_id`.
var _part_of_body: Dictionary[RID, StringName] = {}
## True once `take_part_mover` has answered the mover.
var _mover_taken: bool = false
var _logger: Log
var _registrar: PartRegistrar
var _reporter: BlockReporter
var _ground_view: BodyGroundView


## `clocks` gives the frame index that `PartMotion.moved` is read against (ADR-0004's
## `ClockView`). `grid_size` is the checked `registry_grid` knob (1 to 16 m, `CollisionKnobs`); it
## is not checked again here. `logger` receives the faults (ADR-0005 Decision 8); null discards
## them (a `NullLog`), for callers that do not ask about faults.
func _init(clocks: ClockView, grid_size: float, logger: Log = null) -> void:
	_clocks = clocks
	_grid = grid_size
	_logger = logger if logger != null else NullLog.new()
	_registrar = _Registrar.new(_add_part, _remove_part)
	_reporter = _Reporter.new(_report_blocked)
	_ground_view = _GroundView.new(_last_ground_of)


## Sets or moves the body of `id`: an upright cylinder standing at `feet` (the middle of its
## bottom), `radius` wide and `height` tall. Written only by the body's owner, in `w4_bodies`.
## `id` is matched by `equals()`, so any instance naming the same bearer moves the same body.
## A negative radius or height is taken as 0.
func set_body(id: BearerId, feet: Vector3, radius: float, height: float) -> void:
	var key: Vector3i = _key(id)
	var body: _Body = _bodies.get(key)
	if body == null:
		body = _Body.new()
		body.id = id
		body.key = key
		_bodies[key] = body
		_list.append(body)
	body.feet = feet
	body.radius = maxf(radius, 0.0)
	body.height = maxf(height, 0.0)
	_squares_of(body, _scratch_squares)
	if _scratch_squares == body.squares:
		return
	_leave_squares(body)
	for square: Vector2i in _scratch_squares:
		if not _cells.has(square):
			_cells[square] = []
		_cells[square].append(body)
		body.squares.append(square)


## Takes the body of `id` out of the registry; nothing is found for it afterwards. No body for
## `id`: nothing happens.
func remove_body(id: BearerId) -> void:
	var key: Vector3i = _key(id)
	var body: _Body = _bodies.get(key)
	if body == null:
		return
	_leave_squares(body)
	_bodies.erase(key)
	_list.erase(body)


## Writes into `out`, in bearer order, every body whose cylinder comes within `reach` of
## `centre`, measured to the nearest point of the body (Hits formula 9's distance: the flat
## distance less the radius, and the height above the top or below the feet). `out` is cleared
## first. Allocates nothing once `out` and the registry's own buffer have held their largest crowd.
##
## [codeblock]
## var _near: Array[BearerId] = []  # a member, reused
## registry.bodies_near(blow.centre, blow.burst_radius, _near)
## [/codeblock]
func bodies_near(centre: Vector3, reach: float, out: Array[BearerId]) -> void:
	# Story 035: the same squares, the same arithmetic as `_distance_to` done inline (each
	# comparison gives the same bits), one dictionary read a square, and bearer order compared on
	# each body's kept `key` while the bodies met are put in order in `_found`. The grid walk, the
	# hot path, repeats `_keep_near`'s body in place to spare a call a body; the two must stay the
	# same (`world_query_bodies_near_same_answers_test.gd` asks through both).
	out.clear()
	_stamp += 1
	_found_count = 0
	var low: Vector2i = _square_at(centre.x - reach, centre.z - reach)
	var high: Vector2i = _square_at(centre.x + reach, centre.z + reach)
	if _square_span(low, high) > _list.size():
		for body: _Body in _list:
			_keep_near(body, centre, reach)
	else:
		for x: int in range(low.x, high.x + 1):
			for z: int in range(low.y, high.y + 1):
				for body: _Body in _cells.get(Vector2i(x, z), _NO_BODIES):
					if body.seen == _stamp:
						continue
					body.seen = _stamp
					# `_keep_near`, in place.
					var feet: Vector3 = body.feet
					var flat: Vector2 = Vector2(centre.x - feet.x, centre.z - feet.z)
					var flat_length: float = flat.length()
					if flat_length > body.radius:
						flat *= body.radius / flat_length
					var y: float = clampf(centre.y, feet.y, feet.y + body.height)
					if not Vector3(feet.x + flat.x, y, feet.z + flat.y).distance_to(centre) <= reach:
						continue
					if _found_count == _found.size():
						_found.append(body)
					var at: int = _found_count
					var key: Vector3i = body.key
					while at > 0 and key < _found[at - 1].key:
						_found[at] = _found[at - 1]
						at -= 1
					_found[at] = body
					_found_count += 1
	out.resize(_found_count)
	for i: int in _found_count:
		out[i] = _found[i].id


## Writes into `out`, in bearer order, every body whose cylinder meets `box`, touching counted
## (ADR-0010 Decision 6 step 3: the creatures near a moved part). `out` is cleared first.
func bodies_in_box(box: AABB, out: Array[BearerId]) -> void:
	out.clear()
	_stamp += 1
	var area: AABB = box.abs()
	var low: Vector2i = _square_at(area.position.x, area.position.z)
	var high: Vector2i = _square_at(area.end.x, area.end.z)
	if _square_span(low, high) > _list.size():
		for body: _Body in _list:
			if _meets_box(body, area):
				_insert_in_order(body.id, out)
		return
	for x: int in range(low.x, high.x + 1):
		for z: int in range(low.y, high.y + 1):
			var square: Vector2i = Vector2i(x, z)
			if not _cells.has(square):
				continue
			for body: _Body in _cells[square]:
				if body.seen == _stamp:
					continue
				body.seen = _stamp
				if _meets_box(body, area):
					_insert_in_order(body.id, out)


## Clips the flat move of the body of `id` standing at `feet` by `motion` against every other body
## whose heights overlap its own (ADR-0010 Decision 8; Movement rule 14, Creature behaviour rule 1):
## its circle is swept along the motion's flat part and stops where it first touches another
## body's circle, then the rest of the motion is slid once along that circle's tangent (not tested
## again; the walker's next piece does that). The body's radius and height are those last given
## to `set_body`; `feet` is where it stands now. A body is never clipped against itself, nor
## against a body named in `ignore` (pressing through). The party's circle is grown by
## `grow_party_by` (a barring creature's `bar_gap`); no other body is grown, and a negative value
## is taken as 0. A body already touching another stops at once when moving into it and is not
## held when moving away. Two bodies touched at the same fraction: the first in bearer order.
## `out` is written whole; for an `id` with no body the move is whole.
##
## [codeblock]
## registry.clip_move(creature_id, feet, motion, _no_ignore, bar_gap, _clip)
## feet += motion * _clip.fraction + _clip.slid_motion
## [/codeblock]
func clip_move(id: BearerId, feet: Vector3, motion: Vector3, ignore: Array[BearerId],
		grow_party_by: float, out: ClipResult) -> void:
	out.set_whole()
	var mover: _Body = _bodies.get(_key(id))
	if mover == null:
		return
	var grow: float = maxf(grow_party_by, 0.0)
	var flat_move: Vector2 = Vector2(motion.x, motion.z)
	var reach: float = mover.radius + grow
	_gather(minf(feet.x, feet.x + motion.x) - reach, minf(feet.z, feet.z + motion.z) - reach,
			maxf(feet.x, feet.x + motion.x) + reach, maxf(feet.z, feet.z + motion.z) + reach)
	var first: _Body = null
	var first_t: float = INF
	for i: int in _found_count:
		var body: _Body = _found[i]
		if body == mover or _named_in(body.id, ignore):
			continue
		if body.feet.y >= feet.y + mover.height or feet.y >= body.feet.y + body.height:
			continue
		var touch_radius: float = mover.radius + body.radius
		if body.id.kind == BearerId.Kind.PARTY:
			touch_radius += grow
		var t: float = _circle_entry(feet, flat_move, body, touch_radius)
		if t < 0.0:
			continue
		if t < first_t or (t == first_t and BearerId.before(body.id, first.id)):
			first_t = t
			first = body
	if first == null:
		return
	out.fraction = first_t
	out.touched = first.id
	var normal: Vector2 = Vector2(feet.x + motion.x * first_t - first.feet.x,
			feet.z + motion.z * first_t - first.feet.z)
	if normal.is_zero_approx():
		normal = -flat_move
	normal = normal.normalized()
	var rest: Vector3 = motion * (1.0 - first_t)
	var across: float = rest.x * normal.x + rest.z * normal.y
	out.slid_motion = Vector3(rest.x - normal.x * across, rest.y, rest.z - normal.y * across)


## Writes into `out_ids` every body whose cylinder, grown by `pad` (its radius widened and its
## feet and top moved out by `pad`), the segment from `from` to `to` meets, but `exclude` (the
## shooter; null leaves no body out), and into `out_fractions` the fraction along the segment, 0 to
## 1, where it enters each (top, bottom or side; 0 when it starts inside). Nearest first, ties in
## bearer order (ADR-0010 Decisions 8 and 10). Bodies never block rays: a shot asks one `ray` for
## the world and this for bodies, `pad` = its radius. A negative `pad` is taken as 0. Both outs are
## cleared first and stay the same length.
##
## [codeblock]
## registry.bodies_along(start, end, shot_radius, issuer, _met_ids, _met_fractions)
## [/codeblock]
func bodies_along(from: Vector3, to: Vector3, pad: float, exclude: BearerId,
		out_ids: Array[BearerId], out_fractions: PackedFloat32Array) -> void:
	out_ids.clear()
	out_fractions.clear()
	var grow: float = maxf(pad, 0.0)
	_gather(minf(from.x, to.x) - grow, minf(from.z, to.z) - grow,
			maxf(from.x, to.x) + grow, maxf(from.z, to.z) + grow)
	var line: Vector3 = to - from
	for i: int in _found_count:
		var body: _Body = _found[i]
		if body.id.equals(exclude):
			continue
		var t: float = _segment_entry(from, line, body, grow)
		if t < 0.0:
			continue
		out_ids.append(body.id)
		out_fractions.append(t)
		# Into place by the stored (32-bit) fraction, so equal stored fractions tie exactly.
		var at: int = out_ids.size() - 1
		var stored: float = out_fractions[at]
		while at > 0 and (stored < out_fractions[at - 1] or (stored == out_fractions[at - 1]
				and BearerId.before(body.id, out_ids[at - 1]))):
			out_ids[at] = out_ids[at - 1]
			out_fractions[at] = out_fractions[at - 1]
			at -= 1
		out_ids[at] = body.id
		out_fractions[at] = stored


## The point of the body of `id` nearest `to` (Hits rule 26's place of a hit): on its side, top
## or bottom when `to` is outside; `to` itself when `to` is inside the cylinder (distance 0, as
## Hits formula 9 reads it). No body for `id`: answers `to`.
func nearest_point(id: BearerId, to: Vector3) -> Vector3:
	var body: _Body = _bodies.get(_key(id))
	if body == null:
		return to
	return _nearest_on(body, to)


## True when `id` has a body (set by `set_body` and not removed). Hits reads a receiver's cylinder
## through this and the three below (hits stories 010 and 027; ADR-0010 amendment 2026-12-13, fourth).
## Example: `if registry.has_body(id): var middle := registry.feet_of(id) + Vector3.UP * registry.height_of(id) * 0.5`
func has_body(id: BearerId) -> bool:
	return _bodies.has(_key(id))


## The feet (middle of the bottom) of `id`'s body as last given to `set_body`; zero with no body.
func feet_of(id: BearerId) -> Vector3:
	var body: _Body = _bodies.get(_key(id))
	return body.feet if body != null else Vector3.ZERO


## The radius of `id`'s body as last set; 0 with no body.
func radius_of(id: BearerId) -> float:
	var body: _Body = _bodies.get(_key(id))
	return body.radius if body != null else 0.0


## The height of `id`'s body as last set; 0 with no body.
func height_of(id: BearerId) -> float:
	var body: _Body = _bodies.get(_key(id))
	return body.height if body != null else 0.0


## Writes the feet, radius and height of `id`'s body, as last given to `set_body`, into `out` and
## answers true, through one lookup (world queries story 035: in place of `feet_of`, `radius_of`
## and `height_of` for a caller that reads all three). No body for `id`: answers false and writes
## zero to every field, so nothing from an earlier call is left. `out` is the caller's, reused;
## nothing is allocated.
##
## [codeblock]
## var _shape: BodyShape = BodyShape.new()  # a member, made once
## if registry.body_shape(id, _shape):
##     var top: float = _shape.feet.y + _shape.height
## [/codeblock]
func body_shape(id: BearerId, out: BodyShape) -> bool:
	var body: _Body = _bodies.get(Vector3i(id.kind, id.slot, id.creature))
	if body == null:
		out.feet = Vector3.ZERO
		out.radius = 0.0
		out.height = 0.0
		return false
	out.feet = body.feet
	out.radius = body.radius
	out.height = body.height
	return true


## The `part_id` of the part whose server body is `body`; &"" when the RID is not a part's
## (ADR-0010 Decision 2: a hit tells a part from a chunk by its RID).
func part_of(body: RID) -> StringName:
	return _part_of_body.get(body, &"")


## The server body of the part `part_id`; an empty RID when it is not entered. Read by
## `PhysicsWorldQuery.sweep` to leave one part out (ADR-0010 Decision 2's `exclude_part`; world
## queries story 010).
func body_of_part(part_id: StringName) -> RID:
	var part: _Part = _parts.get(part_id)
	return part.body if part != null else RID()


## Writes the motion of the part `part_id` into `out` and answers true: `moved` only when its last
## move was in this frame, `before` its frame-start transform and `now` its transform now (the same
## when it has not moved this frame). A part not entered answers false, `out` set to not moved at
## the identity.
func part_motion(part_id: StringName, out: PartMotion) -> bool:
	var part: _Part = _parts.get(part_id)
	if part == null:
		out.moved = false
		out.before = Transform3D.IDENTITY
		out.now = Transform3D.IDENTITY
		return false
	out.moved = part.moved_frame == _clocks.frame_index()
	out.before = part.start if out.moved else part.now
	out.now = part.now
	return true


## The bounding box of the part `part_id` in its own frame (`PartRegistrar.add_part`'s `local_box`); an empty `AABB()` when
## it has none or is not entered. A value, so nothing is allocated.
##
## [codeblock]
## var box: AABB = registry.part_box(&"door")
## if box.has_volume():
##     var near: AABB = motion.now * box
## [/codeblock]
func part_box(part_id: StringName) -> AABB:
	var part: _Part = _parts.get(part_id)
	return part.box if part != null else AABB()


## Writes into `out`, in `part_id` order, every part moved in this frame (ADR-0010 Decision 6:
## pushes are taken in that order; none moved, no push work). `out` is cleared first.
func moved_parts(out: Array[StringName]) -> void:
	out.clear()
	var frame: int = _clocks.frame_index()
	for part: _Part in _part_order:
		if part.moved_frame == frame:
			out.append(part.id)


## The view that enters and removes parts: made once, the same object on every call. Held by World
## structure's loader and `free_all` only.
func registrar() -> PartRegistrar:
	return _registrar


## The one capability to move parts. The first call answers it (App, when it builds the
## registry); every later call answers null and logs one fault (ADR-0005's capability table).
func take_part_mover() -> PartMover:
	if _mover_taken:
		_logger.fault(&"mover_registry", "take_part_mover refused: the part mover is already taken")
		return null
	_mover_taken = true
	return PartMover.new(_move_part, _frame_start_xform, _take_blocked)


## The side of a grid square, in metres, as built (`CollisionKnobs.registry_grid`).
func grid_size() -> float:
	return _grid


## The view through which Movement and the creature push report a blocked part: made once, the
## same object on every call.
func block_reporter() -> BlockReporter:
	return _reporter


## Presentation's view of each body's last ground hit: made once, the same object on every call.
func ground_view() -> BodyGroundView:
	return _ground_view


## Keeps a copy of `hit` (every field; `GroundHit.copy_from`, no allocation) as the last ground
## hit of the body of `id`, read through `ground_view()`. Written by the body's owner after its
## step (ADR-0010 Decision 8). The copy goes with the body when it is removed. No body for `id`:
## one fault, nothing kept.
func set_last_ground(id: BearerId, hit: GroundHit) -> void:
	var body: _Body = _bodies.get(_key(id))
	if body == null:
		_logger.fault(&"mover_registry", "set_last_ground refused: no body for %s" % id.describe())
		return
	body.ground.copy_from(hit)
	body.has_ground = true


# One body: its cylinder, its squares and the query stamp it was last seen in.
class _Body:
	var id: BearerId
	## `_key(id)`: kind, slot, creature. `Vector3i`'s `<` compares x, then y, then z, which is
	## bearer order (`BearerId.before`); `bodies_near` orders by it.
	var key: Vector3i = Vector3i.ZERO
	var feet: Vector3 = Vector3.ZERO
	var radius: float = 0.0
	var height: float = 0.0
	var squares: Array[Vector2i] = []
	var seen: int = 0
	## The last ground hit kept by `set_last_ground`, valid when `has_ground`.
	var ground: GroundHit = GroundHit.new()
	var has_ground: bool = false


# One part: its server body, its transform at the frame's start and now, and the frame index of
# its last move (-1 before any).
class _Part:
	var id: StringName
	var body: RID
	var start: Transform3D = Transform3D.IDENTITY
	var now: Transform3D = Transform3D.IDENTITY
	var moved_frame: int = -1
	var blocked: bool = false
	## Its bounding box in its own frame (`PartRegistrar.add_part`'s `local_box`); empty when it has none.
	var box: AABB = AABB()


# `registrar()`'s implementation: forwards to the registry's private calls through `Callable`s,
# never holding the registry (ADR-0005 adapters).
class _Registrar extends PartRegistrar:
	var _add: Callable
	var _remove: Callable

	func _init(add: Callable, remove: Callable) -> void:
		_add = add
		_remove = remove

	func add_part(part_id: StringName, body: RID, xform: Transform3D,
			local_box: AABB = AABB()) -> void:
		_add.call(part_id, body, xform, local_box)

	func remove_part(part_id: StringName) -> void:
		_remove.call(part_id)


# `block_reporter()`'s implementation, through a `Callable` (ADR-0005 adapters).
class _Reporter extends BlockReporter:
	var _report: Callable

	func _init(report: Callable) -> void:
		_report = report

	func report_blocked(part_id: StringName) -> void:
		_report.call(part_id)


# `ground_view()`'s implementation, through a `Callable` (ADR-0005 adapters).
class _GroundView extends BodyGroundView:
	var _read: Callable

	func _init(read: Callable) -> void:
		_read = read

	func last_ground_of(id: BearerId, out: GroundHit) -> bool:
		return _read.call(id, out)


# `BlockReporter.report_blocked`.
func _report_blocked(part_id: StringName) -> void:
	var part: _Part = _parts.get(part_id)
	if part == null:
		_logger.fault(&"mover_registry", "report_blocked: no part %s is entered" % part_id)
		return
	part.blocked = true


# `PartMover.take_blocked`: true once per report, clearing it.
func _take_blocked(part_id: StringName) -> bool:
	var part: _Part = _parts.get(part_id)
	if part == null or not part.blocked:
		return false
	part.blocked = false
	return true


# `BodyGroundView.last_ground_of`.
func _last_ground_of(id: BearerId, out: GroundHit) -> bool:
	var body: _Body = _bodies.get(_key(id))
	if body == null or not body.has_ground:
		return false
	out.copy_from(body.ground)
	return true


# `PartRegistrar.add_part`: refuses an id or body already entered; keeps `_part_order` sorted.
func _add_part(part_id: StringName, body: RID, xform: Transform3D, local_box: AABB) -> void:
	if _parts.has(part_id):
		_logger.fault(&"mover_registry", "add_part refused: part %s is already entered" % part_id)
		return
	if _part_of_body.has(body):
		_logger.fault(&"mover_registry", "add_part refused: part %s's body is already part %s's"
				% [part_id, _part_of_body[body]])
		return
	var part: _Part = _Part.new()
	part.id = part_id
	part.body = body
	part.start = xform
	part.now = xform
	part.box = local_box.abs()
	_parts[part_id] = part
	_part_of_body[body] = part_id
	var at: int = _part_order.size()
	var key: String = String(part_id)
	while at > 0 and key < String(_part_order[at - 1].id):
		at -= 1
	_part_order.insert(at, part)


# `PartRegistrar.remove_part`.
func _remove_part(part_id: StringName) -> void:
	var part: _Part = _parts.get(part_id)
	if part == null:
		return
	_parts.erase(part_id)
	_part_of_body.erase(part.body)
	_part_order.erase(part)


# `PartMover.move_part`: records the frame start on the frame's first move, then the transform,
# then sets it on the body in the same call (ADR-0010 Decision 6).
func _move_part(part_id: StringName, xform: Transform3D) -> void:
	var part: _Part = _parts.get(part_id)
	if part == null:
		_logger.fault(&"mover_registry", "move_part refused: no part %s is entered" % part_id)
		return
	var frame: int = _clocks.frame_index()
	if part.moved_frame != frame:
		part.start = part.now
		part.moved_frame = frame
	part.now = xform
	PhysicsServer3D.body_set_state(part.body, PhysicsServer3D.BODY_STATE_TRANSFORM, xform)


# `PartMover.frame_start_xform`.
func _frame_start_xform(part_id: StringName) -> Transform3D:
	var part: _Part = _parts.get(part_id)
	if part == null:
		_logger.fault(&"mover_registry", "frame_start_xform: no part %s is entered" % part_id)
		return Transform3D.IDENTITY
	return part.start if part.moved_frame == _clocks.frame_index() else part.now


# The dictionary key of a bearer: its three fields, so ids that are `equals()` share it.
static func _key(id: BearerId) -> Vector3i:
	return Vector3i(id.kind, id.slot, id.creature)


func _square_at(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / _grid), floori(z / _grid))


static func _square_span(low: Vector2i, high: Vector2i) -> int:
	return (high.x - low.x + 1) * (high.y - low.y + 1)


# Clears `out` and fills it with every square the body's circle meets, row by row.
func _squares_of(body: _Body, out: Array[Vector2i]) -> void:
	out.clear()
	var low: Vector2i = _square_at(body.feet.x - body.radius, body.feet.z - body.radius)
	var high: Vector2i = _square_at(body.feet.x + body.radius, body.feet.z + body.radius)
	for x: int in range(low.x, high.x + 1):
		for z: int in range(low.y, high.y + 1):
			var near_x: float = clampf(body.feet.x, x * _grid, (x + 1) * _grid)
			var near_z: float = clampf(body.feet.z, z * _grid, (z + 1) * _grid)
			var dx: float = body.feet.x - near_x
			var dz: float = body.feet.z - near_z
			if dx * dx + dz * dz <= body.radius * body.radius:
				out.append(Vector2i(x, z))


func _leave_squares(body: _Body) -> void:
	for square: Vector2i in body.squares:
		var cell: Array = _cells[square]
		cell.erase(body)
		if cell.is_empty():
			_cells.erase(square)
	body.squares.clear()


func _nearest_on(body: _Body, to: Vector3) -> Vector3:
	var flat: Vector2 = Vector2(to.x - body.feet.x, to.z - body.feet.z)
	var flat_length: float = flat.length()
	if flat_length > body.radius:
		flat *= body.radius / flat_length
	var y: float = clampf(to.y, body.feet.y, body.feet.y + body.height)
	return Vector3(body.feet.x + flat.x, y, body.feet.z + flat.y)


func _distance_to(body: _Body, point: Vector3) -> float:
	return _nearest_on(body, point).distance_to(point)


func _meets_box(body: _Body, area: AABB) -> bool:
	if body.feet.y > area.end.y or body.feet.y + body.height < area.position.y:
		return false
	var near_x: float = clampf(body.feet.x, area.position.x, area.end.x)
	var near_z: float = clampf(body.feet.z, area.position.z, area.end.z)
	var dx: float = body.feet.x - near_x
	var dz: float = body.feet.z - near_z
	return dx * dx + dz * dz <= body.radius * body.radius


# Puts `id` into `out` after every id before it in bearer order.
static func _insert_in_order(id: BearerId, out: Array[BearerId]) -> void:
	var at: int = out.size()
	while at > 0 and BearerId.before(id, out[at - 1]):
		at -= 1
	out.insert(at, id)


# Fills `_found` (the first `_found_count` entries) with every body in the squares that the flat
# area from (`low_x`, `low_z`) to (`high_x`, `high_z`) meets, each once; or with every body when
# the area covers more squares than there are bodies.
func _gather(low_x: float, low_z: float, high_x: float, high_z: float) -> void:
	_found_count = 0
	_stamp += 1
	var low: Vector2i = _square_at(low_x, low_z)
	var high: Vector2i = _square_at(high_x, high_z)
	if _square_span(low, high) > _list.size():
		for body: _Body in _list:
			_keep_found(body)
		return
	for x: int in range(low.x, high.x + 1):
		for z: int in range(low.y, high.y + 1):
			var square: Vector2i = Vector2i(x, z)
			if not _cells.has(square):
				continue
			for body: _Body in _cells[square]:
				if body.seen == _stamp:
					continue
				body.seen = _stamp
				_keep_found(body)


func _keep_found(body: _Body) -> void:
	if _found_count < _found.size():
		_found[_found_count] = body
	else:
		_found.append(body)
	_found_count += 1


# `bodies_near`'s test of one body: when its nearest point is within `reach` of `centre`, puts it
# into `_found`'s first `_found_count` entries after every body before it in bearer order. The
# distance is `_distance_to`'s, written out with the same operations so it gives the same bits.
func _keep_near(body: _Body, centre: Vector3, reach: float) -> void:
	var feet: Vector3 = body.feet
	var flat: Vector2 = Vector2(centre.x - feet.x, centre.z - feet.z)
	var flat_length: float = flat.length()
	if flat_length > body.radius:
		flat *= body.radius / flat_length
	var y: float = clampf(centre.y, feet.y, feet.y + body.height)
	# `not <=`, as the first form's test: a NaN distance is never taken.
	if not Vector3(feet.x + flat.x, y, feet.z + flat.y).distance_to(centre) <= reach:
		return
	if _found_count == _found.size():
		_found.append(body)
	var at: int = _found_count
	var key: Vector3i = body.key
	while at > 0 and key < _found[at - 1].key:
		_found[at] = _found[at - 1]
		at -= 1
	_found[at] = body
	_found_count += 1


static func _named_in(id: BearerId, ids: Array[BearerId]) -> bool:
	for named: BearerId in ids:
		if id.equals(named):
			return true
	return false


# The fraction of the flat move `flat_move` from `feet` at which the mover's circle first touches
# `body`'s, their radii summed to `touch_radius`; -1 when it does not within the move. Already
# touching or inside: 0 when moving into the body, -1 when not.
static func _circle_entry(feet: Vector3, flat_move: Vector2, body: _Body,
		touch_radius: float) -> float:
	var wx: float = feet.x - body.feet.x
	var wz: float = feet.z - body.feet.z
	var a: float = flat_move.dot(flat_move)
	var b: float = wx * flat_move.x + wz * flat_move.y
	var c: float = wx * wx + wz * wz - touch_radius * touch_radius
	if c <= 0.0:
		return 0.0 if b < 0.0 else -1.0
	if a == 0.0 or b >= 0.0:
		return -1.0
	var disc: float = b * b - a * c
	if disc < 0.0:
		return -1.0
	var t: float = (-b - sqrt(disc)) / a
	return t if t <= 1.0 else -1.0


# The fraction along `line` from `from` (0 to 1) where the segment enters `body`'s cylinder grown
# by `grow`; 0 when it starts inside; -1 when it misses. The flat circle and the height band each
# give a span of the line; the segment meets the cylinder where both spans and [0, 1] overlap.
static func _segment_entry(from: Vector3, line: Vector3, body: _Body, grow: float) -> float:
	var enter: float = 0.0
	var leave: float = 1.0
	var radius: float = body.radius + grow
	var wx: float = from.x - body.feet.x
	var wz: float = from.z - body.feet.z
	var a: float = line.x * line.x + line.z * line.z
	var b: float = wx * line.x + wz * line.z
	var c: float = wx * wx + wz * wz - radius * radius
	if a == 0.0:
		if c > 0.0:
			return -1.0
	else:
		var disc: float = b * b - a * c
		if disc < 0.0:
			return -1.0
		var root: float = sqrt(disc)
		enter = maxf(enter, (-b - root) / a)
		leave = minf(leave, (-b + root) / a)
	var bottom: float = body.feet.y - grow
	var top: float = body.feet.y + body.height + grow
	if line.y == 0.0:
		if from.y < bottom or from.y > top:
			return -1.0
	else:
		var t_bottom: float = (bottom - from.y) / line.y
		var t_top: float = (top - from.y) / line.y
		enter = maxf(enter, minf(t_bottom, t_top))
		leave = minf(leave, maxf(t_bottom, t_top))
	return enter if enter <= leave else -1.0
