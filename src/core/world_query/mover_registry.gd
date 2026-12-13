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
