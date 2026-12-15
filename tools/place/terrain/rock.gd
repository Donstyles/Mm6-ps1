## Rock as large chunky faceted masses and cliff faces (place pipeline story 028), laid through the
## builder's own `tri` calls as the kit's pieces are (story 041), every face of ground kind `rock`
## and drawn by `SHADER`. Chance comes from `builder.seed_for` on the call's name only.
##
## **A piece is a closed convex solid**: the intersection of seeded half-spaces, cut from a box
## that every plane then clips (`Solid.clip`). A cut makes each new corner once, on the edge it
## cuts, so the two faces meeting at an edge share its corners exactly and the solid stays closed
## (the open-edge check holds); every facet is a plane by construction. Pieces may sink into each
## other and into the ground. Each facet is laid as a fan of triangles facing its plane's normal,
## round a corner at its middle;
## the light bake smooths normals only across edges under `smooth_degrees` (story 087's rule, the
## art bible's under 52 degrees), so the facets read.
##
## **`rock_mass`** lays one to `pieces_most` pieces (one more for each `piece_span` metres of its
## widest side). Each piece has the asked number of planes: a bottom sunk `mass_sink` under the
## mark, one to `tops_most` tops tilted at most `top_tilt_most_deg` (standing ground, never a slope
## too steep), and sides round it at even bearings moved by `side_yaw_jitter`, their normal y from
## `-side_fall_most` to `side_rise_most` (never walkable). No two planes of a piece are nearer than
## `facet_turn_least_deg`, so every edge turns at least that much. Its triangles are held to the
## `rock_mass` budget; over it adds a line naming the rock to `builder.check()`.
##
## **`cliff_face`** lays a stack of broken facets along its line, the face looking to the line's
## right (`along.cross(Vector3.UP)`: south for a line drawn west to east), its mass `cliff_depth`
## behind, its foot `cliff_sink` under the line. The line is cut into blocks of at most
## `cliff_segment` metres, each running `cliff_overlap` into the next; a block's face leans back up
## to `cliff_lean_most_deg`, turns up to `cliff_yaw_most_deg` off the line and breaks in two
## facets where it rises over `cliff_break_rise_least`. With a `trail` (a line drawn along the
## ledge, each point's y the tread's height there), a block whose middle the trail spans is two
## pieces: a lower one whose top is a level tread at the trail's height, its front edge on the
## line, and an upper one set back `ledge_depth` behind it, so a ledge at least `ledge_depth` less
## the face's turn either way runs along the trail. The two share their plumb end planes, the lower's
## pushed out `ledge_end_inset`, so the upper's faces under the tread lie inside its own lower piece
## (the light bake's buried test reads them so, story 087). Blocks along a trail are shortened (to
## `cliff_segment_least`) so no tread rises or falls more than `riser_most` from the next. Its
## triangles are held to the `cliff_face` budget per ten metres of line.
##
## Example:
## ```
## var rock := PlaceRock.new(builder, knobs, budgets)
## rock.rock_mass(&"boulder", Vector3(20, 0, 38), Vector3(6, 3, 4.5), 12)
## rock.cliff_face(&"crags", PackedVector3Array([Vector3(37, 0, 44), Vector3(8, 0, 44)]), 6.0, trail)
## ```
class_name PlaceRock
extends RefCounted

## The shader every rock face is drawn with (ADR-0002's baked environment shader).
const SHADER: StringName = &"spatial_env_baked"
## Every rock face's ground kind.
const KIND: StringName = &"rock"
## The budget rows a mass and a cliff are held to (`place_kit_budgets.json`).
const MASS_BUDGET: StringName = &"rock_mass"
const CLIFF_BUDGET: StringName = &"cliff_face"
## A corner nearer a cutting plane than this, metres, lies on it.
const ON_PLANE: float = 1e-4
## How far past a piece's own size its first box reaches, in sizes.
const BOX_REACH: float = 8.0

var _builder: PlaceBuilder = null
var _knobs: PlaceRockKnobs = null
var _budgets: PlaceKitBudgets = null
var _facets: Array[PackedVector3Array] = []
var _facet_normals: PackedVector3Array = PackedVector3Array()
var _facet_pieces: PackedInt32Array = PackedInt32Array()
var _pieces: int = 0
var _treads: PackedFloat64Array = PackedFloat64Array()


## A closed convex solid: corners, and faces as loops of corner indices going round, each with its
## outward normal and whether it is still a face of the first box.
class Solid:
	extends RefCounted

	## The corners.
	var corners: PackedVector3Array = PackedVector3Array()
	## Each face's corners, going round.
	var faces: Array[PackedInt32Array] = []
	## Each face's outward unit normal.
	var normals: PackedVector3Array = PackedVector3Array()
	## True for a face of the first box no plane has replaced.
	var boxed: Array[bool] = []

	## Makes the six-sided solid on `points` (eight corners, index x + 2y + 4z of the box's own
	## axes) whose faces look along `axes` (its x, y and z, unit).
	static func box(points: PackedVector3Array, axes: Basis) -> Solid:
		var solid: Solid = Solid.new()
		solid.corners = points.duplicate()
		var loops: Array[PackedInt32Array] = [PackedInt32Array([0, 2, 6, 4]), PackedInt32Array([1, 3, 7, 5]),
				PackedInt32Array([0, 1, 5, 4]), PackedInt32Array([2, 3, 7, 6]), PackedInt32Array([0, 1, 3, 2]),
				PackedInt32Array([4, 5, 7, 6])]
		var looks: Array[Vector3] = [-axes.x, axes.x, -axes.y, axes.y, -axes.z, axes.z]
		for k: int in 6:
			solid.faces.append(loops[k])
			solid.normals.append(looks[k].normalized())
			solid.boxed.append(true)
		return solid

	## Keeps the part of the solid on `plane`'s back (its distance at most 0), closing the cut with
	## a face looking along the plane's normal; a corner within `near` of the plane lies on it.
	## Returns 1 when it cut, 0 when the plane misses the solid, -1 when nothing is left.
	func clip(plane: Plane, near: float) -> int:
		var dist: PackedFloat64Array = PackedFloat64Array()
		var side: PackedInt32Array = PackedInt32Array()
		var any_out: bool = false
		var any_in: bool = false
		for p: Vector3 in corners:
			var d: float = plane.distance_to(p)
			dist.append(d)
			var s: int = 1 if d > near else (-1 if d < -near else 0)
			side.append(s)
			any_out = any_out or s > 0
			any_in = any_in or s < 0
		if not any_out:
			return 0
		if not any_in:
			return -1
		var made: Dictionary[int, int] = {}
		var cap: Dictionary[int, bool] = {}
		var kept_faces: Array[PackedInt32Array] = []
		var kept_normals: PackedVector3Array = PackedVector3Array()
		var kept_boxed: Array[bool] = []
		for f: int in faces.size():
			var loop: PackedInt32Array = faces[f]
			var out: PackedInt32Array = PackedInt32Array()
			var all_on: bool = true
			for k: int in loop.size():
				var a: int = loop[k]
				var b: int = loop[(k + 1) % loop.size()]
				if side[a] <= 0:
					out.append(a)
					if side[a] == 0:
						cap[a] = true
					else:
						all_on = false
				if side[a] * side[b] < 0:
					var key: int = mini(a, b) * 1048576 + maxi(a, b)
					if not made.has(key):
						var t: float = dist[a] / (dist[a] - dist[b])
						corners.append(corners[a] + (corners[b] - corners[a]) * t)
						made[key] = corners.size() - 1
					out.append(made[key])
					cap[made[key]] = true
					all_on = false
			if out.size() >= 3 and not all_on:
				kept_faces.append(out)
				kept_normals.append(normals[f])
				kept_boxed.append(boxed[f])
		var ring: PackedInt32Array = _round(cap.keys(), plane.normal)
		if ring.size() >= 3:
			kept_faces.append(ring)
			kept_normals.append(plane.normal)
			kept_boxed.append(false)
		faces = kept_faces
		normals = kept_normals
		boxed = kept_boxed
		return 1

	## Returns true while a face of the first box is left: the planes did not close the solid.
	func open() -> bool:
		return boxed.has(true)

	# Returns the corners `ids`, all on one plane of normal `normal`, going round it.
	func _round(ids: Array, normal: Vector3) -> PackedInt32Array:
		if ids.size() < 3:
			return PackedInt32Array()
		var middle: Vector3 = Vector3.ZERO
		for i: int in ids:
			middle += corners[i]
		middle /= float(ids.size())
		var u: Vector3 = normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT).normalized()
		var w: Vector3 = normal.cross(u)
		var keyed: Array = []
		for i: int in ids:
			var off: Vector3 = corners[i] - middle
			keyed.append([atan2(off.dot(w), off.dot(u)), i])
		keyed.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0] or (x[0] == y[0] and x[1] < y[1]))
		var out: PackedInt32Array = PackedInt32Array()
		for row: Array in keyed:
			out.append(int(row[1]))
		return out


## Lays rock with `builder`, shaped by `knobs` and held to `budgets`.
func _init(builder: PlaceBuilder, knobs: PlaceRockKnobs, budgets: PlaceKitBudgets) -> void:
	_builder = builder
	_knobs = knobs
	_budgets = budgets


## Lays the rock mass `rock_name` standing on `at` (its foot `mass_sink` under it), `size.x` by
## `size.z` metres in plan and `size.y` high, each piece cut by `facets` planes. Refused (a line in
## `builder.check()`, nothing laid): fewer facets than `facets_least`, or a size not above 0.
## Returns how many triangles it made.
func rock_mass(rock_name: StringName, at: Vector3, size: Vector3, facets: int) -> int:
	_clear()
	if facets < _knobs.facets_least:
		_builder.add_problem("rock '%s': %d facets, under the least %d" % [rock_name, facets, _knobs.facets_least])
		return 0
	if size.x <= 0.0 or size.y <= 0.0 or size.z <= 0.0:
		_builder.add_problem("rock '%s': size %s is not above 0" % [rock_name, size])
		return 0
	_builder.ground(KIND)
	var draws: PlaceKitDraws = PlaceKitDraws.new(_builder.seed_for(rock_name))
	var count: int = clampi(1 + floori(maxf(size.x, size.z) / _knobs.piece_span), 1, _knobs.pieces_most)
	var made: int = 0
	var start: float = draws.between(0.0, TAU)
	for k: int in count:
		var centre: Vector3 = at
		var radii: Vector2 = Vector2(size.x, size.z) * 0.5
		var high: float = size.y
		if k > 0:
			var bearing: float = start + TAU * float(k - 1) / float(count - 1) + draws.between(-0.5, 0.5)
			centre += Vector3(cos(bearing) * radii.x, 0.0, sin(bearing) * radii.y) * _knobs.piece_offset
			radii *= draws.between(_knobs.piece_scale_least, _knobs.piece_scale_most)
			high *= draws.between(_knobs.piece_height_least, 1.0)
		made += _piece(rock_name, draws, centre, radii, high, facets)
	_hold(MASS_BUDGET, rock_name, made, 1.0)
	return made


## Lays the cliff face `cliff_name` along `line` (two or more points, each at the ground's height
## there), `height` metres high over it, with a ledge along `trail` when it has points (each at its
## tread's height). Refused: a line under two points or a height not above 0. A trail that does not
## run one way along the line, or whose treads cannot keep under `riser_most` or within the
## cliff's foot and top, adds a line naming the cliff. Returns how many triangles it made.
func cliff_face(cliff_name: StringName, line: PackedVector3Array, height: float,
		trail: PackedVector3Array = PackedVector3Array()) -> int:
	_clear()
	if line.size() < 2 or height <= 0.0:
		_builder.add_problem("cliff '%s': needs two points and a height above 0 (%d points, %.2f m)"
				% [cliff_name, line.size(), height])
		return 0
	_builder.ground(KIND)
	var draws: PlaceKitDraws = PlaceKitDraws.new(_builder.seed_for(cliff_name))
	var total: float = _plan_length(line)
	var trail_s: PackedFloat64Array = PackedFloat64Array()
	var trail_y: PackedFloat64Array = PackedFloat64Array()
	if not _trail_along(cliff_name, line, trail, trail_s, trail_y):
		return 0
	var blocks: PackedFloat64Array = _blocks(total, trail_s, trail_y)
	var made: int = 0
	var last_tread: float = NAN
	for i: int in blocks.size() - 1:
		var a: float = blocks[i]
		var b: float = blocks[i + 1]
		var middle: float = (a + b) * 0.5
		var tread: float = _trail_height(middle, trail_s, trail_y)
		var p0: Vector3 = _at(line, a)
		var p1: Vector3 = _at(line, b)
		var along: Vector3 = Vector3(p1.x - p0.x, 0.0, p1.z - p0.z).normalized()
		var foot: Vector3 = _at(line, middle)
		var frame: Transform3D = Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), foot)
		var low: float = minf(p0.y, p1.y) - foot.y - _knobs.cliff_sink
		var reach: float = (b - a) * 0.5 + _knobs.cliff_overlap
		if is_nan(tread):
			made += _block(cliff_name, draws, frame, reach, low, height, NAN)
			last_tread = NAN
			continue
		var rise: float = tread - foot.y
		if rise < low + _knobs.cliff_sink * 0.5 or rise > height - 1.0:
			_builder.add_problem("cliff '%s': its trail's tread %.2f m over the foot at %.1f m along is outside the cliff"
					% [cliff_name, rise, middle])
		if not is_nan(last_tread) and absf(tread - last_tread) > _knobs.riser_most + 1e-6:
			_builder.add_problem("cliff '%s': its trail rises %.3f m between treads at %.1f m along, over riser_most %.2f m"
					% [cliff_name, absf(tread - last_tread), middle, _knobs.riser_most])
		_treads.append(tread)
		last_tread = tread
		made += _block(cliff_name, draws, frame, reach, low, height, rise)
	_hold(CLIFF_BUDGET, cliff_name, made, total / 10.0)
	return made


## Returns the last call's facets, each its corners going round.
func laid_facets() -> Array[PackedVector3Array]:
	return _facets


## Returns the last call's facets' outward normals, in `laid_facets()` order.
func laid_normals() -> PackedVector3Array:
	return _facet_normals


## Returns which piece of the last call each facet is of, in `laid_facets()` order.
func laid_pieces() -> PackedInt32Array:
	return _facet_pieces


## Returns the last cliff's tread heights, one a block along its trail, in order along its line.
func treads() -> PackedFloat64Array:
	return _treads


# --- masses ---------------------------------------------------------------------------------------

# Lays one piece of rock `rock_name` on `centre`, `radii` in plan and `high` metres high, cut by
# `count` planes drawn from `draws`. Returns its triangles.
func _piece(rock_name: StringName, draws: PlaceKitDraws, centre: Vector3, radii: Vector2, high: float,
		count: int) -> int:
	var middle: Vector3 = centre + Vector3(0.0, high * 0.5, 0.0)
	var semi: Vector3 = Vector3(radii.x, high * 0.5, radii.y)
	var foot: float = centre.y - _knobs.mass_sink
	var looks: PackedVector3Array = PackedVector3Array([Vector3.DOWN])
	var planes: Array[Plane] = [Plane(Vector3.DOWN, Vector3(centre.x, foot, centre.z))]
	var tops: int = clampi(1 + floori(float(count - _knobs.facets_least) / 4.0), 1, _knobs.tops_most)
	var sides: int = count - 1 - tops
	var limit: float = cos(deg_to_rad(_knobs.facet_turn_least_deg))
	var turn: float = draws.between(0.0, TAU)
	for i: int in sides:
		for _attempt: int in _knobs.draws_most:
			var bearing: float = turn + TAU * (float(i) + draws.between(-_knobs.side_yaw_jitter,
					_knobs.side_yaw_jitter)) / float(sides)
			var ny: float = draws.between(-_knobs.side_fall_most, _knobs.side_rise_most)
			var flat: float = sqrt(1.0 - ny * ny)
			var n: Vector3 = Vector3(cos(bearing) * flat, ny, sin(bearing) * flat)
			var share: float = draws.between(_knobs.side_reach_least, 1.0)
			if _apart(n, looks, limit):
				looks.append(n)
				planes.append(Plane(n, n.dot(middle) + share * _support(n, semi)))
				break
	for i: int in tops:
		for _attempt: int in _knobs.draws_most:
			var tilt: float = deg_to_rad(draws.between(0.0, _knobs.top_tilt_most_deg))
			var bearing: float = draws.between(0.0, TAU)
			var n: Vector3 = Vector3(sin(tilt) * cos(bearing), cos(tilt), sin(tilt) * sin(bearing))
			var share: float = draws.between(_knobs.top_reach_least, 1.0)
			if _apart(n, looks, limit):
				looks.append(n)
				planes.append(Plane(n, n.dot(middle) + share * _support(n, semi)))
				break
	var reach: Vector3 = Vector3(semi.x, high, semi.z) * BOX_REACH
	var lo: Vector3 = Vector3(centre.x - reach.x, foot - 1.0, centre.z - reach.z)
	var hi: Vector3 = Vector3(centre.x + reach.x, centre.y + reach.y, centre.z + reach.z)
	return _lay(rock_name, _cut(_box_points(lo, hi, Transform3D.IDENTITY), Basis.IDENTITY, planes))


# The support of the ellipsoid of half-sizes `semi` along unit `n`: how far its tangent plane
# facing `n` stands from its middle.
static func _support(n: Vector3, semi: Vector3) -> float:
	return Vector3(n.x * semi.x, n.y * semi.y, n.z * semi.z).length()


# True when `n` is at least the angle whose cosine is `limit` from every one of `looks`.
static func _apart(n: Vector3, looks: PackedVector3Array, limit: float) -> bool:
	for m: Vector3 in looks:
		if n.dot(m) > limit:
			return false
	return true


# --- cliffs ---------------------------------------------------------------------------------------

# Lays one block of cliff `cliff_name` under `frame` (x along the line, y up, z out of the face; its
# origin on the line at the block's middle): `reach` either way along, its foot `low` (under 0), its
# top about `height`. With `rise` a number, a ledge's tread at `rise` over the origin: a lower piece
# topped by it and an upper piece set back `ledge_depth`. Returns its triangles.
func _block(cliff_name: StringName, draws: PlaceKitDraws, frame: Transform3D, reach: float, low: float,
		height: float, rise: float) -> int:
	var depth: float = _knobs.cliff_depth
	var yaw_most: float = deg_to_rad(_knobs.cliff_yaw_most_deg)
	var top: float = height * draws.between(_knobs.cliff_top_least, 1.0)
	var made: int = 0
	if not is_nan(rise):
		var back: float = _knobs.ledge_depth + _knobs.ledge_bury
		var ends: Array[Plane] = _ends(draws, frame, reach, false)
		var lower: Array[Plane] = []
		for end: Plane in ends:
			lower.append(Plane(end.normal, end.d + _knobs.ledge_end_inset))
		lower.append(_plane(frame, Vector3.DOWN, Vector3(0.0, low, 0.0)))
		lower.append(_plane(frame, Vector3.UP, Vector3(0.0, rise, 0.0)))
		lower.append(_plane(frame, Vector3(0.0, 0.0, -1.0), Vector3(0.0, 0.0, -back)))
		lower.append_array(_front(draws, frame, Vector3(0.0, rise, 0.0), rise - low, false))
		made += _lay(cliff_name, _cut(_box_points(Vector3(-reach - 2.0, low - 1.0, -back - 2.0),
				Vector3(reach + 2.0, rise + 2.0, rise - low + 2.0), frame), frame.basis, lower))
		var upper: Array[Plane] = ends.duplicate()
		upper.append(_plane(frame, Vector3.DOWN, Vector3(0.0, low, 0.0)))
		upper.append(_top(draws, frame, Vector3(0.0, top, -depth * 0.5)))
		upper.append(_plane(frame, Vector3(draws.between(-0.1, 0.1), 0.0, -1.0), Vector3(0.0, 0.0, -depth)))
		var guard: float = -_knobs.ledge_depth + reach * tan(yaw_most) + 0.05
		upper.append(_plane(frame, Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, guard)))
		upper.append_array(_front(draws, frame, Vector3(0.0, rise, -_knobs.ledge_depth), top - rise, true))
		made += _lay(cliff_name, _cut(_box_points(Vector3(-reach - 2.0, low - 1.0, -depth - 2.0),
				Vector3(reach + 2.0, height + 2.0, height + 2.0), frame), frame.basis, upper))
		return made
	var whole: Array[Plane] = _ends(draws, frame, reach, true)
	whole.append(_plane(frame, Vector3.DOWN, Vector3(0.0, low, 0.0)))
	whole.append(_top(draws, frame, Vector3(0.0, top, -depth * 0.5)))
	whole.append(_plane(frame, Vector3(draws.between(-0.1, 0.1), 0.0, -1.0), Vector3(0.0, 0.0, -depth)))
	whole.append_array(_front(draws, frame, Vector3.ZERO, top, true))
	return _lay(cliff_name, _cut(_box_points(Vector3(-reach - 2.0, low - 1.0, -depth - 2.0),
			Vector3(reach + 2.0, height + 2.0, height + 2.0), frame), frame.basis, whole))


# A block's two ends, `reach` either way along, each turned off square by up to `cliff_end_tilt_deg`;
# tilted up or down as well when `tilted`, else plumb (a tread's riser).
func _ends(draws: PlaceKitDraws, frame: Transform3D, reach: float, tilted: bool) -> Array[Plane]:
	var most: float = deg_to_rad(_knobs.cliff_end_tilt_deg)
	var out: Array[Plane] = []
	for way: float in [-1.0, 1.0]:
		var turn: float = draws.between(-most, most)
		var lift: float = draws.between(-most, most) if tilted else 0.0
		var n: Vector3 = Vector3(way * cos(turn) * cos(lift), sin(lift), sin(turn) * cos(lift))
		out.append(_plane(frame, n, Vector3(way * reach, 0.0, 0.0)))
	return out


# A block's face through `point`, rising `rise` from it: up from it (`upward`) or down to it. One
# facet leaning back up to `cliff_lean_most_deg`; a face rising over `cliff_break_rise_least` breaks
# into a second facet, leaning further back above (upward) or less below, through a point on the
# first, so the first still meets `point`'s level along the line.
func _front(draws: PlaceKitDraws, frame: Transform3D, point: Vector3, rise: float, upward: bool) -> Array[Plane]:
	var lean_most: float = deg_to_rad(_knobs.cliff_lean_most_deg)
	var yaw_most: float = deg_to_rad(_knobs.cliff_yaw_most_deg)
	var lean: float = draws.between(0.0, lean_most)
	var yaw: float = draws.between(-yaw_most, yaw_most)
	var first: Vector3 = Vector3(sin(yaw) * cos(lean), sin(lean), cos(yaw) * cos(lean))
	var out: Array[Plane] = [_plane(frame, first, point)]
	var bend: float = deg_to_rad(draws.between(14.0, 20.0))
	var share: float = draws.between(0.35, 0.6)
	var turn: float = yaw + draws.between(-yaw_most, yaw_most) * 0.5
	if rise < _knobs.cliff_break_rise_least:
		return out
	var second_lean: float = minf(lean + bend, lean_most + deg_to_rad(6.0)) if upward \
			else maxf(lean - bend, deg_to_rad(-10.0))
	var second: Vector3 = Vector3(sin(turn) * cos(second_lean), sin(second_lean), cos(turn) * cos(second_lean))
	var y: float = rise * share if upward else -rise * share
	# The first facet's out offset at `y` over `point`, along the block's middle.
	var z: float = point.z - first.y * y / first.z
	out.append(_plane(frame, second, Vector3(0.0, point.y + y, z)))
	return out


# A block's top through `point`, tilted up to `cliff_top_tilt_most_deg`.
func _top(draws: PlaceKitDraws, frame: Transform3D, point: Vector3) -> Plane:
	var tilt: float = deg_to_rad(draws.between(0.0, _knobs.cliff_top_tilt_most_deg))
	var bearing: float = draws.between(0.0, TAU)
	return _plane(frame, Vector3(sin(tilt) * cos(bearing), cos(tilt), sin(tilt) * sin(bearing)), point)


# The plane under `frame` facing `normal` (the frame's own axes) through `point` (in the frame).
static func _plane(frame: Transform3D, normal: Vector3, point: Vector3) -> Plane:
	return Plane((frame.basis * normal).normalized(), frame * point)


# Returns the line positions where blocks start and end, from 0 to its plan length: at most
# `cliff_segment` apart, shortened along a trail so its height changes at most `riser_most` (to
# no less than `cliff_segment_least`), a last short block joined to the one before.
func _blocks(total: float, trail_s: PackedFloat64Array, trail_y: PackedFloat64Array) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array([0.0])
	var s: float = 0.0
	while s < total - 1e-6:
		var step: float = _knobs.cliff_segment
		var here: float = _trail_height(s, trail_s, trail_y)
		while step > _knobs.cliff_segment_least and not is_nan(here):
			var there: float = _trail_height(minf(s + step, total), trail_s, trail_y)
			if is_nan(there) or absf(there - here) <= _knobs.riser_most * 0.95:
				break
			step = maxf(step * 0.8, _knobs.cliff_segment_least)
		var e: float = s + step
		if total - e < _knobs.cliff_segment_least:
			e = total
		out.append(e)
		s = e
	return out


# Fills `trail_s` and `trail_y` with each trail point's position along `line` (plan) and its height,
# ascending along the line. False (a line naming the cliff added) when the trail doubles back.
func _trail_along(cliff_name: StringName, line: PackedVector3Array, trail: PackedVector3Array,
		trail_s: PackedFloat64Array, trail_y: PackedFloat64Array) -> bool:
	for p: Vector3 in trail:
		trail_s.append(_project(line, p))
		trail_y.append(p.y)
	if trail_s.size() >= 2 and trail_s[trail_s.size() - 1] < trail_s[0]:
		trail_s.reverse()
		trail_y.reverse()
	for i: int in range(1, trail_s.size()):
		if trail_s[i] <= trail_s[i - 1]:
			_builder.add_problem("cliff '%s': its trail doubles back along the line at point %d" % [cliff_name, i])
			return false
	return true


# The trail's height at `s` along the line, NAN outside its span (or with no trail).
static func _trail_height(s: float, trail_s: PackedFloat64Array, trail_y: PackedFloat64Array) -> float:
	if trail_s.size() < 2 or s < trail_s[0] or s > trail_s[trail_s.size() - 1]:
		return NAN
	for i: int in range(1, trail_s.size()):
		if s <= trail_s[i]:
			var t: float = (s - trail_s[i - 1]) / (trail_s[i] - trail_s[i - 1])
			return lerpf(trail_y[i - 1], trail_y[i], t)
	return trail_y[trail_y.size() - 1]


# The line's length in plan.
static func _plan_length(line: PackedVector3Array) -> float:
	var total: float = 0.0
	for i: int in range(1, line.size()):
		total += Vector2(line[i].x - line[i - 1].x, line[i].z - line[i - 1].z).length()
	return total


# The point `s` along the line (plan length), its height between its points'.
static func _at(line: PackedVector3Array, s: float) -> Vector3:
	var gone: float = 0.0
	for i: int in range(1, line.size()):
		var piece: float = Vector2(line[i].x - line[i - 1].x, line[i].z - line[i - 1].z).length()
		if s <= gone + piece or i == line.size() - 1:
			var t: float = clampf((s - gone) / piece, 0.0, 1.0) if piece > 0.0 else 0.0
			return line[i - 1].lerp(line[i], t)
		gone += piece
	return line[line.size() - 1]


# The plan length along `line` of its nearest point to `p` in plan.
static func _project(line: PackedVector3Array, p: Vector3) -> float:
	var best: float = INF
	var best_s: float = 0.0
	var gone: float = 0.0
	var q: Vector2 = Vector2(p.x, p.z)
	for i: int in range(1, line.size()):
		var a: Vector2 = Vector2(line[i - 1].x, line[i - 1].z)
		var b: Vector2 = Vector2(line[i].x, line[i].z)
		var piece: float = a.distance_to(b)
		var t: float = clampf((q - a).dot(b - a) / (piece * piece), 0.0, 1.0) if piece > 0.0 else 0.0
		var d: float = q.distance_to(a.lerp(b, t))
		if d < best:
			best = d
			best_s = gone + t * piece
		gone += piece
	return best_s


# --- solids ---------------------------------------------------------------------------------------

# The eight corners of the box from `lo` to `hi` in `frame`'s space, index x + 2y + 4z.
static func _box_points(lo: Vector3, hi: Vector3, frame: Transform3D) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for k: int in 8:
		out.append(frame * Vector3(hi.x if (k & 1) != 0 else lo.x, hi.y if (k & 2) != 0 else lo.y,
				hi.z if (k & 4) != 0 else lo.z))
	return out


# The box on `points`, its faces along `axes`, clipped by each of `planes`; null when a plane leaves
# nothing or the planes do not close it.
static func _cut(points: PackedVector3Array, axes: Basis, planes: Array[Plane]) -> Solid:
	var solid: Solid = Solid.box(points, axes)
	for plane: Plane in planes:
		if solid.clip(plane, ON_PLANE) < 0:
			return null
	return null if solid.open() else solid


# Lays `solid`'s faces facing their normals, recording each facet; a null solid adds a line naming
# `piece_name`. Every facet is a fan round a corner added at its middle, so a
# facet whose own corners all lie buried in a neighbouring piece while its middle is seen still has
# a seen corner the light bake fills the rest from (story 087's buried-corner check). Returns its
# triangles.
func _lay(piece_name: StringName, solid: Solid) -> int:
	if solid == null:
		_builder.add_problem("rock '%s': piece %d is not closed by its planes" % [piece_name, _pieces])
		_pieces += 1
		return 0
	var made: int = 0
	for f: int in solid.faces.size():
		var loop: PackedInt32Array = solid.faces[f]
		var n: Vector3 = solid.normals[f]
		var points: PackedVector3Array = PackedVector3Array()
		for i: int in loop:
			points.append(solid.corners[i])
		var middle: Vector3 = Vector3.ZERO
		for p: Vector3 in points:
			middle += p
		middle /= float(points.size())
		for i: int in points.size():
			made += _builder.tri(SHADER, middle, points[i], points[(i + 1) % points.size()], n)
		_facets.append(points)
		_facet_normals.append(n)
		_facet_pieces.append(_pieces)
	_pieces += 1
	return made


# Holds `made` triangles of `piece_name` to budget row `kind` at `units` of it.
func _hold(kind: StringName, piece_name: StringName, made: int, units: float) -> void:
	var line: String = _budgets.over(kind, piece_name, made, units)
	if line != "":
		_builder.add_problem(line)


func _clear() -> void:
	_facets = []
	_facet_normals = PackedVector3Array()
	_facet_pieces = PackedInt32Array()
	_pieces = 0
	_treads = PackedFloat64Array()
