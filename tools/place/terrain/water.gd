## A pond or a river laid in the ground (place pipeline story 027, lead rulings 1 to 4): a
## `PlaceTerrainShape` of kind `pond` or `river`, applied by the height field after the roads.
##
## **The surface.** A pond's is flat at its `surface` setting over its outline (the layout line's
## points, closed). A river flows from its line's first point to its last; its surface, sampled
## every `water_step` along the line, is the running minimum of its banks' heights (the lower of the
## ground at its two edges, read from the field before it) less `river_freeboard`, so it never rises
## along the flow (lead ruling 4). A stretch falling steeper than `river_grade_max` is a bake
## problem (`grade_problems`).
##
## **The bed and the bank.** Inside the edge the bed falls from the surface at `water_shelf` metres
## a metre in, down to the shape's `depth`; past the edge a bank of `water_bank` metres blends from
## the surface's height back into the ground with a smoothstep, so the bank meets the surface at
## the edge. Past the bank the water adds nothing.
##
## **The split by depth** (lead ruling 2). Movement's `wade_depth` is read from
## `movement_tuning.json`, never copied. `cut` splits a triangle on the line where the depth (the
## surface's height less the triangle's) passes a level, so the bed's faces and the surface's are
## cut on the `wade_depth` line: deeper, the bed is `deep_water` and the surface collides as
## `deep_water`; shallower, the bed is `wade` and the surface has no collision. Each cut's segment
## on the surface is a stretch of the edge line.
##
## **Edge walls** (lead ruling 3; ADR-0010 Decision 7). `edge_walls` stands a wall on each stretch
## of the edge line, from `edge_wall_sink` under the bed to `edge_wall_rise` above the surface;
## over a stretch any solid face (no part, no sprite) lies above the surface, the wall there ends
## `edge_wall_under_span` under that face's lowest point (a deck's underside), so a body wading under
## a bridge is stopped and one on its deck meets nothing. The collision bake makes them `body_only`
## chunks (layer 3).
##
## Example:
## ```
## var water := PlaceTerrainWater.new(shape, knobs)
## water.set_banks(bank_heights)            # a river: the ground at each of bank_points()
## var y := water.height(x, z, under)       # the ground with the water's bed and bank laid in
## var surface := water.surface_mesh(field.height, wade_depth)
## ```
class_name PlaceTerrainWater
extends RefCounted

## Movement's own figures: `wade_depth` is read from its `knobs` object (lead ruling 2).
const MOVEMENT_FILE: String = "res://assets/data/movement/movement_tuning.json"
## The ground kinds the split gives: deeper than `wade_depth`, and wading.
const DEEP: StringName = &"deep_water"
const WADE: StringName = &"wade"
## The start of each line this class adds.
const HEAD: String = "water '%s':"
## A face over an edge stretch counts as spanning it only this far above the surface, metres.
const SPAN_CLEAR: float = 0.001
## The side of the plan grid faces are filed in for the edge walls, metres.
const SPAN_GRID: float = 2.0
## How many times an edge is halved to find where the shoreline crosses it.
const SHORE_HALVINGS: int = 24


## One triangle cut on a depth level: its pieces, which of them lie deeper than the level, and the
## cut's segment (two points, or none when the triangle lies all on one side).
class Cut:
	extends RefCounted

	## Each piece's three corners, in the triangle's own turn.
	var pieces: Array[PackedVector3Array] = []
	## 1 for a piece deeper than the level, 0 for one shallower, per piece.
	var deeper: PackedByteArray = PackedByteArray()
	## The cut's two ends, or empty.
	var edge: PackedVector3Array = PackedVector3Array()


## A water's surface meshed on its grid: triangles, which collide, and the edge line's stretches.
class Surface:
	extends RefCounted

	## Three corners a triangle, front face up.
	var corners: PackedVector3Array = PackedVector3Array()
	## 1 for a triangle over water deeper than `wade_depth` (it collides as `deep_water`), per triangle.
	var deep: PackedByteArray = PackedByteArray()
	## The edge line's stretches, two points each, at the surface's height.
	var edges: PackedVector3Array = PackedVector3Array()
	## The bed's height under each point of `edges`.
	var beds: PackedFloat64Array = PackedFloat64Array()


## The water's line and settings.
var shape: PlaceTerrainShape = null

var _shelf: float = 0.0
var _bank: float = 0.0
var _overlap: float = 0.0
var _step: float = 0.0
var _freeboard: float = 0.0
var _grade_max: float = 0.0
var _half: float = 0.0
# A river's surface along its line: the spacing and the height at each sample.
var _spacing: float = 0.0
var _count: int = 0
var _profile: PackedFloat64Array = PackedFloat64Array()


## Makes the water of `water_shape` (a shape of kind `pond` or `river`) with the terrain `knobs`. A
## river's surface is level at 0 until `set_banks` hands it its banks.
func _init(water_shape: PlaceTerrainShape, knobs: PlaceTerrainKnobs) -> void:
	shape = water_shape
	_shelf = knobs.water_shelf
	_bank = knobs.water_bank
	_overlap = knobs.water_overlap
	_step = knobs.water_step
	_freeboard = knobs.river_freeboard
	_grade_max = knobs.river_grade_max
	if is_river():
		_half = water_shape.width * 0.5
		_count = int(ceil(water_shape.length() / _step)) + 1
		_spacing = water_shape.length() / float(_count - 1)
		_profile.resize(_count)
	water_shape.set_water_reach(_half + maxf(_bank, _overlap))


## Reads Movement's `wade_depth` from the `knobs` object of the file at `path` (lead ruling 2); a
## missing file, object or figure, or one not above 0, is a line in `problems`, and the answer NAN.
static func read_wade_depth(path: String, problems: PackedStringArray) -> float:
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK \
			or not json.data is Dictionary:
		problems.append("water: Movement's figures at %s are missing or do not parse" % path)
		return NAN
	var knobs: Variant = (json.data as Dictionary).get("knobs")
	var figure: Variant = (knobs as Dictionary).get("wade_depth") if knobs is Dictionary else null
	if (typeof(figure) != TYPE_FLOAT and typeof(figure) != TYPE_INT) or float(figure) <= 0.0:
		problems.append("water: %s has no 'wade_depth' above 0 in its 'knobs'" % path)
		return NAN
	return float(figure)


## Returns true for a river, false for a pond.
func is_river() -> bool:
	return shape.kind == PlaceTerrainShape.Kind.RIVER


## Returns the points in plan where a river's banks are read: for each sample along the line, its
## left-hand edge then its right-hand edge. Empty for a pond.
func bank_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in _count:
		var at: Vector2 = shape.point_along(i * _spacing)
		var ahead: Vector2 = shape.point_along(minf(i * _spacing + 0.01, shape.length()))
		var behind: Vector2 = shape.point_along(maxf(i * _spacing - 0.01, 0.0))
		var along: Vector2 = (ahead - behind).normalized()
		var right: Vector2 = Vector2(-along.y, along.x)
		out.append(at - right * _half)
		out.append(at + right * _half)
	return out


## Sets a river's surface from `ground`, the ground's height at each of `bank_points()`: the running
## minimum along the flow of the lower bank, less `river_freeboard` (lead ruling 4).
func set_banks(ground: PackedFloat64Array) -> void:
	var low: float = INF
	for i: int in _count:
		low = minf(low, minf(ground[i * 2], ground[i * 2 + 1]))
		_profile[i] = low - _freeboard


## Returns a river's surface height `along` metres along its line, metres.
func profile_at(along: float) -> float:
	var at: float = clampf(along / _spacing, 0.0, float(_count - 1))
	var i: int = mini(int(at), _count - 2)
	return lerpf(_profile[i], _profile[i + 1], at - i)


## Returns the surface's height at (`x`, `z`) wherever the water lies: a pond's `surface`, or a
## river's profile at the nearest point of its line.
func level(x: float, z: float) -> float:
	if not is_river():
		return shape.surface
	return profile_at(shape.line_frame(x, z)[1])


## Returns how far (`x`, `z`) lies inside the water's edge, metres: negative outside it.
func inward(x: float, z: float) -> float:
	if is_river():
		return _half - shape.distance_to(x, z)
	var d: float = shape.distance_to(x, z)
	return d if shape.encloses(x, z) else -d


## Returns true when the surface is drawn over (`x`, `z`): inside the edge or within
## `water_overlap` past it.
func drawn_over(x: float, z: float) -> bool:
	if x < shape.min_x or x > shape.max_x or z < shape.min_z or z > shape.max_z:
		return false
	return inward(x, z) > -_overlap


## Returns the ground's height at (`x`, `z`) with the water's bed and bank laid on `under`, the
## height there without it, metres.
func height(x: float, z: float, under: float) -> float:
	if x < shape.min_x or x > shape.max_x or z < shape.min_z or z > shape.max_z:
		return under
	var e: float = inward(x, z)
	if e <= -_bank:
		return under
	var top: float = level(x, z)
	if e >= 0.0:
		return top - minf(_shelf * e, shape.depth)
	var t: float = clampf(-e / _bank, 0.0, 1.0)
	return lerpf(top, under, t * t * (3.0 - 2.0 * t))


## Returns the steepest fall of a river's surface along its line, degrees; 0 for a pond.
func steepest() -> float:
	var most: float = 0.0
	for i: int in maxi(_count - 1, 0):
		most = maxf(most, _grade(i))
	return most


## Returns one line for each stretch of a river's surface falling steeper than `river_grade_max`,
## naming the river and where the stretch starts and ends along it, with its steepest fall.
func grade_problems() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var start: int = -1
	var most: float = 0.0
	for i: int in _count:
		var steep: bool = i < _count - 1 and _grade(i) > _grade_max
		if steep:
			if start < 0:
				start = i
				most = 0.0
			most = maxf(most, _grade(i))
		elif start >= 0:
			out.append("%s from %.1f m to %.1f m along it the surface falls %.1f degrees, over river_grade_max %s"
					% [HEAD % shape.shape_name, start * _spacing, i * _spacing, most, _grade_max])
			start = -1
	return out


## Meshes the surface on a `water_step` grid over the water's bounds, each square two triangles.
## Where all three corners are drawn over (`drawn_over`) a triangle is cut on the line where the
## depth to the ground passes `wade_depth` (`cut`); the deeper pieces collide and are kept whole, as
## the edge line is. Every shallower piece, and every other triangle with a wet corner, is clipped
## to the shoreline (`wet` passing 0; story 027's fix, ruling 9) and only its wet side kept: no
## corner is left with the ground over it but by a float's rounding. `ground` is the ground's height
## at (x, z), the bed laid in (the height field's `height`).
func surface_mesh(ground: Callable, wade_depth: float) -> Surface:
	var out: Surface = Surface.new()
	var x0: float = floorf(shape.min_x / _step) * _step
	var z0: float = floorf(shape.min_z / _step) * _step
	var nx: int = int(ceil((shape.max_x - x0) / _step)) + 1
	var nz: int = int(ceil((shape.max_z - z0) / _step)) + 1
	var points: PackedVector3Array = PackedVector3Array()
	var depths: PackedFloat64Array = PackedFloat64Array()
	var kept: PackedByteArray = PackedByteArray()
	var wets: PackedFloat64Array = PackedFloat64Array()
	for j: int in nz:
		for i: int in nx:
			var x: float = x0 + i * _step
			var z: float = z0 + j * _step
			var top: float = level(x, z)
			points.append(Vector3(x, top, z))
			depths.append(top - float(ground.call(x, z)))
			kept.append(1 if drawn_over(x, z) else 0)
			wets.append(minf(depths[depths.size() - 1], inward(x, z)))
	for j: int in nz - 1:
		for i: int in nx - 1:
			var a: int = j * nx + i
			var b: int = a + 1
			var c: int = a + nx + 1
			var d: int = a + nx
			for tri: PackedInt32Array in [PackedInt32Array([a, b, c]), PackedInt32Array([a, c, d])]:
				var dry: int = 0
				for n: int in 3:
					if wets[tri[n]] <= 0.0:
						dry += 1
				var corners: PackedVector3Array = PackedVector3Array([points[tri[0]], points[tri[1]], points[tri[2]]])
				if kept[tri[0]] == 0 or kept[tri[1]] == 0 or kept[tri[2]] == 0:
					if dry < 3:
						_add_wet(out, corners, ground)
					continue
				var at: PackedFloat64Array = PackedFloat64Array([depths[tri[0]], depths[tri[1]], depths[tri[2]]])
				var piece_cut: Cut = cut(corners, at, wade_depth)
				for n: int in piece_cut.pieces.size():
					if piece_cut.deeper[n] == 0 and dry > 0:
						_add_wet(out, piece_cut.pieces[n], ground)
						continue
					out.corners.append_array(piece_cut.pieces[n])
					out.deep.append(piece_cut.deeper[n])
				for p: Vector3 in piece_cut.edge:
					out.edges.append(p)
					out.beds.append(float(ground.call(p.x, p.z)))
	return out


## Returns how wet the surface is at (`x`, `z`), metres, given the surface's height `top` there and
## `ground`, the ground's height at (x, z): the depth of water over the ground, or how far inside
## the water's edge the point lies when that is less (past the edge the surface is not drawn, though
## the ground fall away under it). Above 0 is water; the line where it passes 0 is the shoreline.
func wet(x: float, z: float, top: float, ground: Callable) -> float:
	return minf(top - float(ground.call(x, z)), inward(x, z))


# Adds the wet side of the surface triangle `corners` to `out` as shallow pieces: the whole of it
# when every corner is wet, nothing when none is, else the triangle or the quad its wet corners make
# with the shoreline's crossings of its edges, in its own turn.
func _add_wet(out: Surface, corners: PackedVector3Array, ground: Callable) -> void:
	var is_wet: Array[bool] = []
	var count: int = 0
	for p: Vector3 in corners:
		is_wet.append(wet(p.x, p.z, p.y, ground) > 0.0)
		count += 1 if is_wet[is_wet.size() - 1] else 0
	if count == 0:
		return
	var pieces: Array[PackedVector3Array] = [corners]
	if count < 3:
		var lone: int = 0
		if is_wet[1] != is_wet[0] and is_wet[1] != is_wet[2]:
			lone = 1
		elif is_wet[2] != is_wet[0] and is_wet[2] != is_wet[1]:
			lone = 2
		var j: int = (lone + 1) % 3
		var k: int = (lone + 2) % 3
		if count == 1:
			pieces = [PackedVector3Array([corners[lone], _shore(corners[lone], corners[j], ground),
					_shore(corners[lone], corners[k], ground)])]
		else:
			var at_j: Vector3 = _shore(corners[j], corners[lone], ground)
			var at_k: Vector3 = _shore(corners[k], corners[lone], ground)
			pieces = [PackedVector3Array([at_j, corners[j], corners[k]]), PackedVector3Array([at_j, corners[k], at_k])]
	for piece: PackedVector3Array in pieces:
		out.corners.append_array(piece)
		out.deep.append(0)


# The shoreline's crossing of the surface's edge from the wet point `from` to the dry point `to`:
# found by halving, always from the wet end, so the two triangles sharing the edge find one point,
# and ending on the wet side.
func _shore(from: Vector3, to: Vector3, ground: Callable) -> Vector3:
	var low: float = 0.0
	var high: float = 1.0
	for _n: int in SHORE_HALVINGS:
		var mid: float = (low + high) * 0.5
		var p: Vector3 = from.lerp(to, mid)
		if wet(p.x, p.z, p.y, ground) > 0.0:
			low = mid
		else:
			high = mid
	return from.lerp(to, low)


## Cuts the triangle `corners` on the line where `depths` (one a corner, interpolated straight
## across it) passes `depth_level`: one piece when every corner lies on one side, else a triangle
## and a quad (as two triangles), each in the triangle's own turn, with the cut's two ends.
static func cut(corners: PackedVector3Array, depths: PackedFloat64Array, depth_level: float) -> Cut:
	var out: Cut = Cut.new()
	var over: Array[bool] = [depths[0] > depth_level, depths[1] > depth_level, depths[2] > depth_level]
	if over[0] == over[1] and over[1] == over[2]:
		out.pieces.append(corners)
		out.deeper.append(1 if over[0] else 0)
		return out
	var lone: int = 0
	if over[1] != over[0] and over[1] != over[2]:
		lone = 1
	elif over[2] != over[0] and over[2] != over[1]:
		lone = 2
	var j: int = (lone + 1) % 3
	var k: int = (lone + 2) % 3
	var at_j: Vector3 = corners[lone].lerp(corners[j], (depth_level - depths[lone]) / (depths[j] - depths[lone]))
	var at_k: Vector3 = corners[lone].lerp(corners[k], (depth_level - depths[lone]) / (depths[k] - depths[lone]))
	out.pieces.append(PackedVector3Array([corners[lone], at_j, at_k]))
	out.deeper.append(1 if over[lone] else 0)
	out.pieces.append(PackedVector3Array([at_j, corners[j], corners[k]]))
	out.deeper.append(0 if over[lone] else 1)
	out.pieces.append(PackedVector3Array([at_j, corners[k], at_k]))
	out.deeper.append(0 if over[lone] else 1)
	out.edge = PackedVector3Array([at_j, at_k])
	return out


## Returns the edge walls' faces (three corners a triangle) for the edge line's stretches `edges`
## (two points each, at the surface) with the bed's height under each point `beds`, as the class
## notes say: from `edge_wall_sink` under the bed to `edge_wall_rise` above the surface, ending
## `edge_wall_under_span` under the lowest point of any solid face of `triangles` (no part, no
## sprite) that lies above the surface over the stretch.
static func edge_walls(edges: PackedVector3Array, beds: PackedFloat64Array,
		triangles: Array[BuilderTriangle], knobs: PlaceTerrainKnobs) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	if edges.is_empty():
		return out
	var lowest: float = INF
	var bounds: Rect2 = Rect2(Vector2(edges[0].x, edges[0].z), Vector2.ZERO)
	for p: Vector3 in edges:
		lowest = minf(lowest, p.y)
		bounds = bounds.expand(Vector2(p.x, p.z))
	var grid: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in triangles.size():
		var tri: BuilderTriangle = triangles[t]
		if not tri.solid or tri.part >= 0 or tri.is_sprite():
			continue
		if maxf(tri.a.y, maxf(tri.b.y, tri.c.y)) <= lowest:
			continue
		var lo: Vector2 = Vector2(minf(tri.a.x, minf(tri.b.x, tri.c.x)), minf(tri.a.z, minf(tri.b.z, tri.c.z)))
		var hi: Vector2 = Vector2(maxf(tri.a.x, maxf(tri.b.x, tri.c.x)), maxf(tri.a.z, maxf(tri.b.z, tri.c.z)))
		if not Rect2(lo, hi - lo).grow(SPAN_GRID).intersects(bounds, true):
			continue
		for gx: int in range(floori(lo.x / SPAN_GRID), floori(hi.x / SPAN_GRID) + 1):
			for gz: int in range(floori(lo.y / SPAN_GRID), floori(hi.y / SPAN_GRID) + 1):
				var key: Vector2i = Vector2i(gx, gz)
				if not grid.has(key):
					grid[key] = PackedInt32Array()
				grid[key].append(t)
	for e: int in edges.size() / 2:
		_wall(edges[e * 2], edges[e * 2 + 1], beds[e * 2], beds[e * 2 + 1], triangles, grid, knobs, out)
	return out


# Adds the wall on the stretch p to q (at the surface; beds under them) to `out`, split where a face
# above the surface starts or ends over it.
static func _wall(p: Vector3, q: Vector3, bed_p: float, bed_q: float, triangles: Array[BuilderTriangle],
		grid: Dictionary[Vector2i, PackedInt32Array], knobs: PlaceTerrainKnobs, out: PackedVector3Array) -> void:
	if Vector2(q.x - p.x, q.z - p.z).length_squared() < 1e-12:
		return
	var spans: Array[Vector3] = []
	var seen: Dictionary[int, bool] = {}
	for gx: int in range(floori(minf(p.x, q.x) / SPAN_GRID), floori(maxf(p.x, q.x) / SPAN_GRID) + 1):
		for gz: int in range(floori(minf(p.z, q.z) / SPAN_GRID), floori(maxf(p.z, q.z) / SPAN_GRID) + 1):
			for t: int in grid.get(Vector2i(gx, gz), PackedInt32Array()):
				if seen.has(t):
					continue
				seen[t] = true
				var span: Vector3 = _span(triangles[t], p, q)
				if not is_nan(span.x):
					spans.append(span)
	var cuts: PackedFloat64Array = PackedFloat64Array([0.0, 1.0])
	for span: Vector3 in spans:
		cuts.append(span.x)
		cuts.append(span.y)
	cuts.sort()
	for n: int in cuts.size() - 1:
		var t0: float = cuts[n]
		var t1: float = cuts[n + 1]
		if t1 - t0 < 1e-9:
			continue
		var mid: float = (t0 + t1) * 0.5
		var low: float = INF
		for span: Vector3 in spans:
			if span.x <= mid and mid <= span.y:
				low = minf(low, span.z)
		var a: Vector3 = p.lerp(q, t0)
		var b: Vector3 = p.lerp(q, t1)
		var top_a: float = minf(a.y + knobs.edge_wall_rise, low - knobs.edge_wall_under_span)
		var top_b: float = minf(b.y + knobs.edge_wall_rise, low - knobs.edge_wall_under_span)
		var foot_a: Vector3 = Vector3(a.x, lerpf(bed_p, bed_q, t0) - knobs.edge_wall_sink, a.z)
		var foot_b: Vector3 = Vector3(b.x, lerpf(bed_p, bed_q, t1) - knobs.edge_wall_sink, b.z)
		var head_a: Vector3 = Vector3(a.x, top_a, a.z)
		var head_b: Vector3 = Vector3(b.x, top_b, b.z)
		out.append_array(PackedVector3Array([foot_a, head_b, foot_b, foot_a, head_a, head_b]))


# Where face `tri` lies over the stretch p to q in plan and above the surface: (from, to, lowest
# height) in shares of the stretch, or NAN in x when it does not.
static func _span(tri: BuilderTriangle, p: Vector3, q: Vector3) -> Vector3:
	var n: Vector3 = (tri.c - tri.a).cross(tri.b - tri.a)
	if absf(n.y) < 1e-9:
		return Vector3(NAN, NAN, NAN)
	var t0: float = 0.0
	var t1: float = 1.0
	var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
	var turn: float = signf(n.y)
	for i: int in 3:
		var u: Vector3 = corners[i]
		var v: Vector3 = corners[(i + 1) % 3]
		# Inside is the side of edge u to v the triangle's third corner lies on: positive here.
		var ex: float = v.x - u.x
		var ez: float = v.z - u.z
		var fp: float = (ex * (p.z - u.z) - ez * (p.x - u.x)) * turn
		var fq: float = (ex * (q.z - u.z) - ez * (q.x - u.x)) * turn
		if fp < 0.0 and fq < 0.0:
			return Vector3(NAN, NAN, NAN)
		if fp < 0.0 or fq < 0.0:
			var at: float = fp / (fp - fq)
			if fp < 0.0:
				t0 = maxf(t0, at)
			else:
				t1 = minf(t1, at)
	if t1 - t0 < 1e-9:
		return Vector3(NAN, NAN, NAN)
	var low: float = minf(_plane_y(tri, n, p.lerp(q, t0)), _plane_y(tri, n, p.lerp(q, t1)))
	if low <= maxf(p.y, q.y) + SPAN_CLEAR:
		return Vector3(NAN, NAN, NAN)
	return Vector3(t0, t1, low)


# The height of `tri`'s plane (normal `n`) over `at` in plan.
static func _plane_y(tri: BuilderTriangle, n: Vector3, at: Vector3) -> float:
	return tri.a.y - (n.x * (at.x - tri.a.x) + n.z * (at.z - tri.a.z)) / n.y


# The surface's fall from sample `i` to the next, degrees (0 where it rises, which it never does).
func _grade(i: int) -> float:
	return rad_to_deg(atan(maxf(_profile[i] - _profile[i + 1], 0.0) / _spacing))
