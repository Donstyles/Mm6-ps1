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


## `clocks` is kept for the parts' frame index (story 005). `grid_size` is the checked
## `registry_grid` knob (1 to 16 m, `CollisionKnobs`); it is not checked again here.
func _init(clocks: ClockView, grid_size: float) -> void:
	_clocks = clocks
	_grid = grid_size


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
## first.
func bodies_near(centre: Vector3, reach: float, out: Array[BearerId]) -> void:
	out.clear()
	_stamp += 1
	var low: Vector2i = _square_at(centre.x - reach, centre.z - reach)
	var high: Vector2i = _square_at(centre.x + reach, centre.z + reach)
	if _square_span(low, high) > _list.size():
		for body: _Body in _list:
			if _distance_to(body, centre) <= reach:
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
				if _distance_to(body, centre) <= reach:
					_insert_in_order(body.id, out)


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


# One body: its cylinder, its squares and the query stamp it was last seen in.
class _Body:
	var id: BearerId
	var feet: Vector3 = Vector3.ZERO
	var radius: float = 0.0
	var height: float = 0.0
	var squares: Array[Vector2i] = []
	var seen: int = 0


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
