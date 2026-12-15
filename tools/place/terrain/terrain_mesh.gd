## A height field made into triangles (place pipeline story 024): the ground the party stands on
## and the picture are these same triangles, laid by `PlaceBuilder.terrain`.
##
## **Squares.** The area is cut into squares of `terrain_step`. A square is halved, down to
## `terrain_fine_step`, while the field stands farther than `terrain_tolerance` from it (measured
## at nine inner points and four edge middles, along the square's normal); down to
## `terrain_line_step` within `terrain_line_reach` of a marked line (each pass's line, and every
## line the place script hands in); and down to `terrain_fine_step` within `cliff_fine_reach` of a
## cliff's foot line and of its top edge. A square with no corner of a smaller square on its sides
## is two triangles, cut along the diagonal that is nearer the field at its middle; one with such
## corners is a fan from its middle through every corner on its sides, so no edge carries a
## T-junction. Every corner stands at the field's height.
##
## **Cliffs as walls.** A corner within 0.34 of `terrain_fine_step` of a cliff's foot line or its
## top edge is moved onto it, so the face is laid between two rows of corners on its kinks, a
## plane wall at `cliff_face_deg`. A cliff with `overhang` leans its face out: each corner on the
## face moves outward, away from its top ground, by `overhang` times its share of the face's run
## (times the cliff's end fade), so the top edge stands `overhang` out past the foot. Corners on the
## area's edge never move.
##
## **Roads as strips** (story 025, lead ruling 2). Squares within a road's reach (its strip and
## shoulders) are split to `terrain_line_step`. A corner within 0.34 of `terrain_fine_step` of a
## strip's edge (half its width from its line) is moved onto it, across the line; then each ground
## triangle the edge crosses is cut along it, the cut corners standing on the edge at the field's
## height and shared by the triangles on both sides, so the strip's edges are mesh edges and no
## edge carries a T-junction. A road must stay inside the area, its reach clear of the area's edge.
##
## **The rim.** The area's four edges are closed by a cliff: from each edge corner an apron drops
## `RIM_DROP` over `RIM_GAP` outward (too steep to walk), and from its foot a face rises to
## `rim_height` over the ground at that corner, looking in; at the area's corners the faces run on
## `RIM_GAP` so they meet. So the outer-bound check (story 012) finds collision outward of every
## walkable face at its edge. The rim stays within `RIM_GAP` of the area, so an area set inside its
## cells' borders keeps its rim in those cells.
##
## **Ground kinds.** A face whose middle lies inside a road's strip takes the road's kind (the last
## road's, where two overlap). Else a face steeper than `rock_deg` (the rim and every overhang among
## them) is `ROCK`. A gentler face takes the `ground` tag of the last shape (not a road) whose reach
## covers its middle, else `DEFAULT_GROUND`.
##
## Triangles are in the builder's front-face order, up (or, for the rim, in) to the front.
##
## Example: `var mesh := PlaceTerrainMesh.build(field, Rect2(0, 0, 128, 64), [])`.
class_name PlaceTerrainMesh
extends RefCounted

## The kind of a face steeper than `rock_deg`.
const ROCK: StringName = &"rock"
## The kind of a gentle face no tagged shape covers.
const DEFAULT_GROUND: StringName = &"grass"
## How near a corner must be to a cliff's kink, as a share of `terrain_fine_step`, to be moved onto
## it: under a fine triangle's least height (0.707), so no three corners of one move onto one line.
const SNAP_SHARE: float = 0.34
## How far outward of the area's edge the rim's face stands, metres: past the edge, so an outward ray
## from ground on the edge meets it (story 012's outer bound).
const RIM_GAP: float = 0.05
## How far the rim's foot drops below the ground's edge, metres: with `RIM_GAP`, an apron too steep
## to walk, so the ground and the rim's face meet with no crack.
const RIM_DROP: float = 0.2
## Within this of a whole number of steps, an area's side is a whole number of them, metres.
const STEP_SLACK: float = 1e-6
## Within this of a road's strip edge, a corner is on it: neither side, metres.
const ON_EDGE: float = 1e-6
## The halvings that find where a triangle's side crosses a road's strip edge.
const CUT_HALVINGS: int = 40

## Every corner, in the place's space.
var positions: PackedVector3Array = PackedVector3Array()
## Three corners a triangle, front-face order.
var triangles: PackedInt32Array = PackedInt32Array()
## Each triangle's ground kind.
var kinds: Array[StringName] = []
## The first rim triangle: those before it are the ground.
var rim_from: int = 0
## One line a fault; nothing is meshed when there is any.
var problems: PackedStringArray = PackedStringArray()

var _field: PlaceHeightField = null
var _knobs: PlaceTerrainKnobs = null
var _origin: Vector2 = Vector2.ZERO
var _fine: float = 0.0
var _count_x: int = 0
var _count_z: int = 0
var _stride: int = 0
var _cliffs: Array[PlaceTerrainShape] = []
var _tagged: Array[PlaceTerrainShape] = []
var _lines: Array[PackedVector2Array] = []
var _roads: Array[PlaceTerrainRoad] = []
# Each cut corner on a road's strip edge, by the road and the side's two corners.
var _cuts: Dictionary[Vector3i, int] = {}
var _index: Dictionary[int, int] = {}
var _used: Dictionary[int, bool] = {}


## Meshes `field` over `area` (x and z, its sides whole numbers of `terrain_step`), finer along
## each of `lines` (points in plan) as well as each pass's line. A bad area adds a line to
## `problems` and meshes nothing.
static func build(field: PlaceHeightField, area: Rect2, lines: Array[PackedVector2Array]) -> PlaceTerrainMesh:
	var mesh: PlaceTerrainMesh = new()
	mesh._field = field
	mesh._knobs = field.knobs()
	var knobs: PlaceTerrainKnobs = mesh._knobs
	var across: float = area.size.x / knobs.terrain_step
	var down: float = area.size.y / knobs.terrain_step
	if area.size.x <= 0.0 or area.size.y <= 0.0 or absf(across - roundf(across)) > STEP_SLACK \
			or absf(down - roundf(down)) > STEP_SLACK:
		mesh.problems.append("the area %s is not a whole number of %s m squares each way" % [area,
				knobs.terrain_step])
		return mesh
	mesh._origin = area.position
	mesh._fine = knobs.terrain_fine_step
	var per_square: int = 1 << PlaceTerrainKnobs.halvings(knobs.terrain_step, knobs.terrain_fine_step)
	var per_line: int = 1 << PlaceTerrainKnobs.halvings(knobs.terrain_line_step, knobs.terrain_fine_step)
	mesh._count_x = int(roundf(across)) * per_square
	mesh._count_z = int(roundf(down)) * per_square
	mesh._stride = mesh._count_x + 1
	for shape: PlaceTerrainShape in field.shapes():
		if shape.is_cliff():
			mesh._cliffs.append(shape)
		if shape.is_pass():
			mesh._lines.append(shape.plan_points())
		if shape.ground != &"" and not shape.is_road():
			mesh._tagged.append(shape)
	mesh._roads = field.roads()
	for road: PlaceTerrainRoad in mesh._roads:
		var held: Rect2 = area.grow(-STEP_SLACK)
		if road.shape.min_x < held.position.x or road.shape.max_x > held.end.x \
				or road.shape.min_z < held.position.y or road.shape.max_z > held.end.y:
			mesh.problems.append("road '%s' reaches past the area's edge: its line and %s m reach must stay inside %s"
					% [road.shape.shape_name, road.reach(), area])
	if not mesh.problems.is_empty():
		return mesh
	mesh._lines.append_array(lines)
	var leaves: Array[Vector3i] = mesh._leaves(per_square, per_line)
	mesh._lay(leaves)
	mesh.rim_from = mesh.triangles.size() / 3
	mesh._rim()
	return mesh


## Returns how many triangles there are.
func triangle_count() -> int:
	return triangles.size() / 3


## Returns the corners of triangle `t`, front-face order.
func corners(t: int) -> PackedVector3Array:
	return PackedVector3Array([positions[triangles[t * 3]], positions[triangles[t * 3 + 1]],
			positions[triangles[t * 3 + 2]]])


## Returns every ground kind the triangles use, in first-use order.
func kinds_used() -> Array[StringName]:
	var out: Array[StringName] = []
	for kind: StringName in kinds:
		if not out.has(kind):
			out.append(kind)
	return out


# --- squares ----------------------------------------------------------------------------------

# The leaf squares, each (i, j, side) in fine steps.
func _leaves(per_square: int, per_line: int) -> Array[Vector3i]:
	var out: Array[Vector3i] = []
	var stack: Array[Vector3i] = []
	for j: int in range(0, _count_z, per_square):
		for i: int in range(0, _count_x, per_square):
			stack.append(Vector3i(i, j, per_square))
	while not stack.is_empty():
		var square: Vector3i = stack.pop_back()
		if square.z > 1 and _must_split(square, per_line):
			var half: int = square.z / 2
			stack.append(Vector3i(square.x, square.y, half))
			stack.append(Vector3i(square.x + half, square.y, half))
			stack.append(Vector3i(square.x, square.y + half, half))
			stack.append(Vector3i(square.x + half, square.y + half, half))
			continue
		out.append(square)
		for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			_used[_key(square.x + c.x * square.z, square.y + c.y * square.z)] = true
	out.sort()
	return out


func _must_split(square: Vector3i, per_line: int) -> bool:
	var size: float = square.z * _fine
	var centre: Vector2 = _plan(square.x, square.y) + Vector2(size, size) * 0.5
	var spread: float = size * 0.70711
	for cliff: PlaceTerrainShape in _cliffs:
		var frame: PackedFloat64Array = cliff.cliff_frame(centre.x, centre.y)
		if frame[3] <= 0.0:
			continue
		var reach: float = _knobs.cliff_fine_reach + spread
		if absf(frame[0]) < reach or absf(frame[0] - cliff.face_run()) < reach:
			return true
	if square.z > per_line:
		for line: PackedVector2Array in _lines:
			if _to_line(centre, line) < _knobs.terrain_line_reach + spread:
				return true
		for road: PlaceTerrainRoad in _roads:
			if road.shape.line_frame(centre.x, centre.y)[2] < road.reach() + spread:
				return true
	return _stray(square) > _knobs.terrain_tolerance


# How far the field stands from the square's corners' bilinear surface, along its normal: the most
# at nine inner points and four edge middles.
func _stray(square: Vector3i) -> float:
	var size: float = square.z * _fine
	var at: Vector2 = _plan(square.x, square.y)
	var h00: float = _field.height(at.x, at.y)
	var h10: float = _field.height(at.x + size, at.y)
	var h01: float = _field.height(at.x, at.y + size)
	var h11: float = _field.height(at.x + size, at.y + size)
	var gx: float = (h10 + h11 - h00 - h01) / (2.0 * size)
	var gz: float = (h01 + h11 - h00 - h10) / (2.0 * size)
	var lean: float = 1.0 / sqrt(1.0 + gx * gx + gz * gz)
	var worst: float = 0.0
	for t: Vector2 in [Vector2(0.25, 0.25), Vector2(0.5, 0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.5),
			Vector2(0.5, 0.5), Vector2(0.75, 0.5), Vector2(0.25, 0.75), Vector2(0.5, 0.75), Vector2(0.75, 0.75),
			Vector2(0.5, 0.0), Vector2(0.5, 1.0), Vector2(0.0, 0.5), Vector2(1.0, 0.5)]:
		var flat: float = lerpf(lerpf(h00, h10, t.x), lerpf(h01, h11, t.x), t.y)
		var y: float = _field.height(at.x + t.x * size, at.y + t.y * size)
		worst = maxf(worst, absf(y - flat) * lean)
	return worst


# --- triangles --------------------------------------------------------------------------------

func _lay(leaves: Array[Vector3i]) -> void:
	for square: Vector3i in leaves:
		var n: int = square.z
		var ring: Array[Vector2i] = []
		var hanging: bool = false
		for side: Array in [[Vector2i(0, 0), Vector2i(1, 0)], [Vector2i(1, 0), Vector2i(0, 1)],
				[Vector2i(1, 1), Vector2i(-1, 0)], [Vector2i(0, 1), Vector2i(0, -1)]]:
			var start: Vector2i = Vector2i(square.x, square.y) + (side[0] as Vector2i) * n
			var dir: Vector2i = side[1]
			ring.append(start)
			for k: int in range(1, n):
				var p: Vector2i = start + dir * k
				if _used.has(_key(p.x, p.y)):
					ring.append(p)
					hanging = true
		if not hanging:
			var c00: int = _vertex(square.x, square.y)
			var c10: int = _vertex(square.x + n, square.y)
			var c11: int = _vertex(square.x + n, square.y + n)
			var c01: int = _vertex(square.x, square.y + n)
			var mid: Vector2 = _plan(square.x, square.y) + Vector2(n, n) * (_fine * 0.5)
			var y: float = _field.height(mid.x, mid.y)
			var along_main: float = absf((positions[c00].y + positions[c11].y) * 0.5 - y)
			var along_other: float = absf((positions[c10].y + positions[c01].y) * 0.5 - y)
			if along_main <= along_other:
				_triangle(c00, c10, c11)
				_triangle(c00, c11, c01)
			else:
				_triangle(c00, c10, c01)
				_triangle(c10, c11, c01)
			continue
		var centre: int = _vertex(square.x + n / 2, square.y + n / 2)
		for k: int in ring.size():
			var a: Vector2i = ring[k]
			var b: Vector2i = ring[(k + 1) % ring.size()]
			_triangle(centre, _vertex(a.x, a.y), _vertex(b.x, b.y))


func _triangle(a: int, b: int, c: int) -> void:
	_cut(a, b, c, 0)


# Lays a, b, c cut along the strip edges of road `k` and every road after it.
func _cut(a: int, b: int, c: int, k: int) -> void:
	if k == _roads.size():
		triangles.append_array(PackedInt32Array([a, b, c]))
		kinds.append(_kind_of(positions[a], positions[b], positions[c]))
		return
	var road: PlaceTerrainRoad = _roads[k]
	var ring: PackedInt32Array = PackedInt32Array([a, b, c])
	var sides: PackedInt32Array = PackedInt32Array()
	for v: int in ring:
		sides.append(_edge_side(road, positions[v]))
	if not (sides.has(-1) and sides.has(1)):
		_cut(a, b, c, k + 1)
		return
	var inner: PackedInt32Array = PackedInt32Array()
	var outer: PackedInt32Array = PackedInt32Array()
	for i: int in 3:
		var j: int = (i + 1) % 3
		if sides[i] <= 0:
			inner.append(ring[i])
		if sides[i] >= 0:
			outer.append(ring[i])
		if sides[i] * sides[j] < 0:
			var at: int = _cut_corner(k, ring[i], ring[j])
			inner.append(at)
			outer.append(at)
	for poly: PackedInt32Array in [inner, outer]:
		for j: int in range(1, poly.size() - 1):
			_cut(poly[0], poly[j], poly[j + 1], k + 1)


# -1 inside road's strip, 1 outside, 0 on its edge (within ON_EDGE).
func _edge_side(road: PlaceTerrainRoad, p: Vector3) -> int:
	var g: float = road.shape.line_frame(p.x, p.z)[2] - road.half_width()
	if g < -ON_EDGE:
		return -1
	return 1 if g > ON_EDGE else 0


# The corner where the side from corner `p` to corner `q` crosses road `k`'s strip edge: made once
# for the side whichever way it is walked, at the field's height.
func _cut_corner(k: int, p: int, q: int) -> int:
	var key: Vector3i = Vector3i(k, mini(p, q), maxi(p, q))
	if _cuts.has(key):
		return _cuts[key]
	var road: PlaceTerrainRoad = _roads[k]
	var from: Vector2 = Vector2(positions[key.y].x, positions[key.y].z)
	var to: Vector2 = Vector2(positions[key.z].x, positions[key.z].z)
	var in_first: bool = road.shape.line_frame(from.x, from.y)[2] < road.half_width()
	var lo: float = 0.0
	var hi: float = 1.0
	for n: int in CUT_HALVINGS:
		var mid: float = (lo + hi) * 0.5
		var at: Vector2 = from.lerp(to, mid)
		if (road.shape.line_frame(at.x, at.y)[2] < road.half_width()) == in_first:
			lo = mid
		else:
			hi = mid
	var cut: Vector2 = from.lerp(to, (lo + hi) * 0.5)
	positions.append(Vector3(cut.x, _field.height(cut.x, cut.y), cut.y))
	_cuts[key] = positions.size() - 1
	return positions.size() - 1


func _kind_of(a: Vector3, b: Vector3, c: Vector3) -> StringName:
	var mid: Vector3 = (a + b + c) / 3.0
	for k: int in range(_roads.size() - 1, -1, -1):
		if _roads[k].inside(mid.x, mid.z):
			return _roads[k].shape.ground
	var n: Vector3 = (c - a).cross(b - a)
	if n.length_squared() <= 0.0 or rad_to_deg(acos(clampf(n.normalized().y, -1.0, 1.0))) > _knobs.rock_deg:
		return ROCK
	for k: int in range(_tagged.size() - 1, -1, -1):
		if _tagged[k].covers(mid.x, mid.z):
			return _tagged[k].ground
	return DEFAULT_GROUND


# The corner at lattice point (i, j): made once, moved onto a cliff's kinks and leaned out.
func _vertex(i: int, j: int) -> int:
	var key: int = _key(i, j)
	if _index.has(key):
		return _index[key]
	var at: Vector2 = _plan(i, j)
	var lean: Vector2 = Vector2.ZERO
	var edge: bool = i == 0 or j == 0 or i == _count_x or j == _count_z
	if not edge:
		var reach: float = SNAP_SHARE * _fine
		for cliff: PlaceTerrainShape in _cliffs:
			var frame: PackedFloat64Array = cliff.cliff_frame(at.x, at.y)
			if frame[3] <= 0.0:
				continue
			var u: float = frame[0]
			var foot: Vector2 = Vector2(frame[1], frame[2])
			var run: float = cliff.face_run()
			var out: Vector2 = (at - foot) / u if absf(u) > 1e-9 else Vector2.ZERO
			if absf(u) < reach:
				at = foot
				u = 0.0
			elif u > 0.0 and absf(u - run) < reach:
				at = foot + out * run
				u = run
			if cliff.overhang > 0.0 and u > 0.0 and u <= run:
				lean -= out * (cliff.overhang * frame[3] * u / run)
		for road: PlaceTerrainRoad in _roads:
			var near: PackedFloat64Array = road.shape.nearest(at.x, at.y)
			if near[0] > 1e-9 and absf(near[0] - road.half_width()) < reach:
				var foot: Vector2 = Vector2(near[2], near[3])
				at = foot + (at - foot) * (road.half_width() / near[0])
	var y: float = _field.height(at.x, at.y)
	positions.append(Vector3(at.x + lean.x, y, at.y + lean.y))
	_index[key] = positions.size() - 1
	return positions.size() - 1


# --- the rim ----------------------------------------------------------------------------------

func _rim() -> void:
	var rise: float = _knobs.rim_height
	# Each edge: its corners in order along it, and the way in.
	var edges: Array[Array] = [[[], Vector3.BACK], [[], Vector3.LEFT], [[], Vector3.FORWARD], [[], Vector3.RIGHT]]
	for i: int in _count_x + 1:
		if _used.has(_key(i, 0)):
			(edges[0][0] as Array).append(_index[_key(i, 0)])
		if _used.has(_key(i, _count_z)):
			(edges[2][0] as Array).append(_index[_key(i, _count_z)])
	for j: int in _count_z + 1:
		if _used.has(_key(_count_x, j)):
			(edges[1][0] as Array).append(_index[_key(_count_x, j)])
		if _used.has(_key(0, j)):
			(edges[3][0] as Array).append(_index[_key(0, j)])
	for edge: Array in edges:
		var ground: Array = edge[0]
		var inward: Vector3 = edge[1]
		var last: int = ground.size() - 1
		var along: Vector3 = positions[ground[last]] - positions[ground[0]]
		along.y = 0.0
		along = along.normalized()
		var feet: PackedInt32Array = PackedInt32Array()
		var tops: PackedInt32Array = PackedInt32Array()
		for k: int in ground.size():
			var at: Vector3 = positions[ground[k]]
			var out: Vector3 = -inward * RIM_GAP
			if k == 0:
				out -= along * RIM_GAP
			elif k == last:
				out += along * RIM_GAP
			positions.append(at + out + Vector3.DOWN * RIM_DROP)
			feet.append(positions.size() - 1)
			positions.append(at + out + Vector3.UP * rise)
			tops.append(positions.size() - 1)
		for k: int in last:
			var a: int = ground[k]
			var b: int = ground[k + 1]
			_facing(a, b, feet[k + 1], Vector3.UP)
			_facing(a, feet[k + 1], feet[k], Vector3.UP)
			_facing(feet[k], feet[k + 1], tops[k + 1], inward)
			_facing(feet[k], tops[k + 1], tops[k], inward)


func _facing(a: int, b: int, c: int, toward: Vector3) -> void:
	if (positions[c] - positions[a]).cross(positions[b] - positions[a]).dot(toward) < 0.0:
		triangles.append_array(PackedInt32Array([a, c, b]))
	else:
		triangles.append_array(PackedInt32Array([a, b, c]))
	kinds.append(ROCK)


# --- helpers ----------------------------------------------------------------------------------

func _key(i: int, j: int) -> int:
	return j * _stride + i


func _plan(i: int, j: int) -> Vector2:
	return _origin + Vector2(i * _fine, j * _fine)


static func _to_line(p: Vector2, line: PackedVector2Array) -> float:
	if line.size() == 1:
		return p.distance_to(line[0])
	var best: float = INF
	for k: int in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[k], line[k + 1])))
	return best
