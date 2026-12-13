## Steps 6 and 8 of the bake (ADR-0001 Decisions 6 and 13; ADR-0002 Decision 7): the cuts for the
## haze fade behind each opening, and the haze colour at every corner, from `HazeFade.colour_at()`
## (the one piece of code the game's `haze_colour_at()` also calls).
##
## **Which triangles.** For each opening between rooms of different haze colours, X is the darker
## room (by luminance) and n points into it. A triangle of X is cut when it lies within the fade's
## reach (0 <= d < hb, |u| < a + hs, |v| < b + hs, worked on its corners); a sprite and a part that
## travels between rooms are never cut (a travelling part carries 0 and takes the instance
## uniform, ADR-0001 Decision 8).
##
## **The cuts.** Along d = 0, d = hb, u = -a - hs, -a, a, a + hs and v = -b - hs, -b, b, b + hs,
## in that order. In each plane's pass every edge of a reached triangle that crosses the plane is
## cut once, for every triangle on it, at a vertex worked from its two ends in vertex-id order
## (set exactly on the plane when the plane is square to an axis), the edges in id order, so no
## vertex is left on another triangle's edge. Then, beside or above the opening (x > 0 or y > 0),
## edges are halved (longest-edge bisection, `PlaceSunSplit.close_longest` and `refine`) until
## none is longer than `haze_fade_edge`. Corners keep their front-face order and their builder
## triangle. A cut never leaves a cell's closed square. These triangles are never collision or
## navigation (Decision 6, step 5's rule).
##
## Example: `var haze := PlaceHazeBake.new(rooms, openings, parts, place, 4.0, 1.0, 0.25); haze.cut(mesh, tris); haze.colour(mesh, tris)`.
class_name PlaceHazeBake
extends RefCounted

## The most rounds of edge halving beside one opening before the bake stops and says so.
const MAX_ROUNDS: int = 64
## An opening whose rooms' colours differ by more than this, in 255ths in a channel, warns: the
## difference `HazeFormulas.fade_edge_bound` assumes (ADR-0002 asks row 13).
const DIFFERENCE_WARN: int = 166

## One opening's fade into its darker room.
class Fade:
	extends RefCounted
	## The opening's index in the place's openings.
	var index: int = -1
	## The darker room, X.
	var dark: int = -1
	## The rectangle's centre.
	var centre: Vector3 = Vector3.ZERO
	## The unit normal, into X.
	var normal: Vector3 = Vector3.ZERO
	## The rectangle's first unit axis.
	var axis_u: Vector3 = Vector3.ZERO
	## The rectangle's second unit axis.
	var axis_v: Vector3 = Vector3.ZERO
	## Half-size along `axis_u`.
	var half_u: float = 0.0
	## Half-size along `axis_v`.
	var half_v: float = 0.0

## The place's rooms, by room number.
var rooms: Array[RoomInfo] = []
## The place's openings.
var openings: Array[OpeningInfo] = []
## The place's parts.
var parts: Array[PlacePart] = []
## The place's haze colour, taken by the open air and every room with none of its own.
var place_colour: Color = Color(0, 0, 0, 1)
## `haze_blend`, the fade's depth, in metres.
var blend: float = 0.0
## `haze_blend_side`, its sideways and upward reach, in metres.
var side: float = 0.0
## `haze_fade_edge`, the longest edge left beside or above an opening, in metres.
var edge: float = 0.0


## Makes the haze bake of a place from its rooms, openings, parts and colour, and the render
## data's `haze_blend`, `haze_blend_side` and `haze_fade_edge`.
func _init(place_rooms: Array[RoomInfo], place_openings: Array[OpeningInfo], place_parts: Array[PlacePart],
		colour: Color, haze_blend: float, haze_blend_side: float, haze_fade_edge: float) -> void:
	rooms = place_rooms
	openings = place_openings
	parts = place_parts
	place_colour = colour
	blend = haze_blend
	side = haze_blend_side
	edge = haze_fade_edge


## Returns the fades: one for each opening whose two rooms' colours differ by luminance.
func fades() -> Array[Fade]:
	var out: Array[Fade] = []
	for i: int in openings.size():
		var o: OpeningInfo = openings[i]
		var lum_a: float = HazeFade.room_colour(o.room_a, rooms, place_colour).get_luminance()
		var lum_b: float = HazeFade.room_colour(o.room_b, rooms, place_colour).get_luminance()
		if lum_a == lum_b:
			continue
		var fade: Fade = Fade.new()
		fade.index = i
		fade.dark = o.room_a if lum_a < lum_b else o.room_b
		fade.normal = o.normal if lum_a < lum_b else -o.normal
		fade.centre = o.centre
		fade.axis_u = o.axis_u
		fade.axis_v = o.axis_v
		fade.half_u = o.half_u
		fade.half_v = o.half_v
		out.append(fade)
	return out


## Cuts `mesh` (whose triangles came from `triangles`) for every fade. Returns the vertices it
## added (also counted in `mesh.haze_vertices`); -1 when halving stopped at `MAX_ROUNDS` with an
## edge left over `haze_fade_edge`.
func cut(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> int:
	var before: int = mesh.positions.size()
	for fade: Fade in fades():
		var planes: Array[Array] = [[fade.normal, 0.0], [fade.normal, blend],
				[fade.axis_u, -fade.half_u - side], [fade.axis_u, -fade.half_u], [fade.axis_u, fade.half_u],
				[fade.axis_u, fade.half_u + side], [fade.axis_v, -fade.half_v - side], [fade.axis_v, -fade.half_v],
				[fade.axis_v, fade.half_v], [fade.axis_v, fade.half_v + side]]
		for plane: Array in planes:
			_cut_plane(mesh, triangles, fade, plane[0], plane[1])
		if not _halve_beside(mesh, triangles, fade):
			return -1
	return mesh.positions.size() - before


## Returns the longest edge of a reached triangle beside or above an opening, in metres; 0 when none.
func longest_beside(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> float:
	var longest: float = 0.0
	for fade: Fade in fades():
		for t: int in mesh.triangle_count():
			if not _reached(mesh, triangles, t, fade) or not _beside(mesh.middle(t), fade):
				continue
			for k: int in 3:
				longest = maxf(longest, mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)))
	return longest


## Writes every corner's haze colour into `mesh.corner_haze`: `HazeFade.colour_at()` at its vertex
## for its triangle's room, or 0 (alpha 0 too) on a part that travels.
func colour(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> void:
	mesh.corner_haze.resize(mesh.corners.size())
	for i: int in mesh.corners.size():
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if _travels(tri):
			mesh.corner_haze[i] = Color(0, 0, 0, 0)
			continue
		mesh.corner_haze[i] = HazeFade.colour_at(mesh.positions[mesh.corners[i]], tri.room, rooms, openings,
				blend, side, place_colour)


## Returns one warning line for each opening whose two rooms' haze colours differ by more than
## `DIFFERENCE_WARN` in 255 in a channel, naming the opening (from 1, declared order), both rooms,
## the largest difference and its channel.
func warnings() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var channels: Array[String] = ["red", "green", "blue"]
	for i: int in openings.size():
		var o: OpeningInfo = openings[i]
		var a: Color = HazeFade.room_colour(o.room_a, rooms, place_colour)
		var b: Color = HazeFade.room_colour(o.room_b, rooms, place_colour)
		var worst: int = 0
		var which: int = 0
		for k: int in 3:
			var apart: int = roundi(absf(a[k] - b[k]) * 255.0)
			if apart > worst:
				worst = apart
				which = k
		if worst > DIFFERENCE_WARN:
			out.append("haze: opening #%d ('%s' to '%s') joins haze colours %d in 255 apart in %s, over the %d HazeFormulas.fade_edge_bound assumes"
					% [i + 1, _room_name(o.room_a), _room_name(o.room_b), worst, channels[which], DIFFERENCE_WARN])
	return out


func _room_name(room: int) -> String:
	return String(rooms[room].name) if room >= 0 and room < rooms.size() else "(no room)"


func _travels(tri: BuilderTriangle) -> bool:
	return tri.part >= 0 and tri.part < parts.size() and parts[tri.part].travels


# True when triangle `t` is X's, cuttable, and within the fade's reach.
func _reached(mesh: BakeMesh, triangles: Array[BuilderTriangle], t: int, fade: Fade) -> bool:
	var tri: BuilderTriangle = triangles[mesh.sources[t]]
	if tri.room != fade.dark or not tri.offsets.is_empty() or _travels(tri):
		return false
	var low: Vector3 = Vector3(INF, INF, INF)
	var high: Vector3 = Vector3(-INF, -INF, -INF)
	for k: int in 3:
		var rel: Vector3 = mesh.corner(t, k) - fade.centre
		var at: Vector3 = Vector3(rel.dot(fade.normal), rel.dot(fade.axis_u), rel.dot(fade.axis_v))
		low = low.min(at)
		high = high.max(at)
	var tol: float = _tolerance(fade)
	var reach_u: float = fade.half_u + side
	var reach_v: float = fade.half_v + side
	return high.x >= -tol and low.x < blend and low.y < reach_u and high.y > -reach_u \
			and low.z < reach_v and high.z > -reach_v


# True when `p` lies within the fade's reach and beside or above the opening.
func _beside(p: Vector3, fade: Fade) -> bool:
	var rel: Vector3 = p - fade.centre
	var d: float = rel.dot(fade.normal)
	var x: float = absf(rel.dot(fade.axis_u)) - fade.half_u
	var y: float = absf(rel.dot(fade.axis_v)) - fade.half_v
	return d >= 0.0 and d < blend and x < side and y < side and (x > 0.0 or y > 0.0)


func _tolerance(fade: Fade) -> float:
	return PlaceWeld.tolerance_at(PlaceWeld.largest(fade.centre) + blend + side + maxf(fade.half_u, fade.half_v))


# Cuts every reached triangle crossing the plane dot(p - centre, axis) = offset.
func _cut_plane(mesh: BakeMesh, triangles: Array[BuilderTriangle], fade: Fade, axis: Vector3, offset: float) -> void:
	var tol: float = _tolerance(fade)
	var side_of: PackedInt32Array = PackedInt32Array()
	side_of.resize(mesh.positions.size())
	for v: int in mesh.positions.size():
		var f: float = _signed(mesh.positions[v], fade.centre, axis, offset)
		side_of[v] = 0 if absf(f) <= tol else (1 if f > 0.0 else -1)
	var marked: Dictionary[Vector2i, int] = {}
	for t: int in mesh.triangle_count():
		if not _reached(mesh, triangles, t, fade):
			continue
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			if side_of[i] * side_of[j] < 0:
				marked[Vector2i(mini(i, j), maxi(i, j))] = -1
	if marked.is_empty():
		return
	var square: int = -1
	for k: int in 3:
		if absf(axis[k]) == 1.0:
			square = k
	for key: Vector2i in _sorted(marked):
		var lo: Vector3 = mesh.positions[key.x]
		var hi: Vector3 = mesh.positions[key.y]
		var f_lo: float = _signed(lo, fade.centre, axis, offset)
		var f_hi: float = _signed(hi, fade.centre, axis, offset)
		var t: float = f_lo / (f_lo - f_hi)
		var p: Vector3 = Vector3(float(lo.x) + (float(hi.x) - lo.x) * t, float(lo.y) + (float(hi.y) - lo.y) * t,
				float(lo.z) + (float(hi.z) - lo.z) * t)
		if square >= 0:
			p[square] = float(fade.centre[square]) + offset * axis[square]
		marked[key] = mesh.positions.size()
		mesh.positions.append(p)
		mesh.haze_vertices += 1
	_rebuild(mesh, marked)


# Halves edges beside or above the opening until none is over `edge`; false past `MAX_ROUNDS`.
func _halve_beside(mesh: BakeMesh, triangles: Array[BuilderTriangle], fade: Fade) -> bool:
	for round_number: int in MAX_ROUNDS:
		var marked: Dictionary[Vector2i, int] = {}
		for t: int in mesh.triangle_count():
			if not _reached(mesh, triangles, t, fade) or not _beside(mesh.middle(t), fade):
				continue
			for k: int in 3:
				var i: int = mesh.corners[t * 3 + k]
				var j: int = mesh.corners[t * 3 + (k + 1) % 3]
				if mesh.positions[i].distance_to(mesh.positions[j]) > edge:
					marked[Vector2i(mini(i, j), maxi(i, j))] = -1
		if marked.is_empty():
			return true
		PlaceSunSplit.close_longest(mesh, marked)
		for key: Vector2i in _sorted(marked):
			var lo: Vector3 = mesh.positions[key.x]
			var hi: Vector3 = mesh.positions[key.y]
			marked[key] = mesh.positions.size()
			mesh.positions.append(Vector3((float(lo.x) + float(hi.x)) * 0.5, (float(lo.y) + float(hi.y)) * 0.5,
					(float(lo.z) + float(hi.z)) * 0.5))
			mesh.haze_vertices += 1
		_rebuild(mesh, marked)
	return false


static func _signed(p: Vector3, centre: Vector3, axis: Vector3, offset: float) -> float:
	return (float(p.x) - centre.x) * axis.x + (float(p.y) - centre.y) * axis.y + (float(p.z) - centre.z) * axis.z - offset


static func _sorted(marked: Dictionary[Vector2i, int]) -> Array[Vector2i]:
	var keys: Array[Vector2i] = []
	for key: Vector2i in marked:
		keys.append(key)
	keys.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	return keys


# Splits every triangle of `mesh` at its edges in `marked`, keeping order, facing and source.
static func _rebuild(mesh: BakeMesh, marked: Dictionary[Vector2i, int]) -> void:
	var corners: PackedInt32Array = PackedInt32Array()
	var sources: PackedInt32Array = PackedInt32Array()
	for t: int in mesh.triangle_count():
		var pieces: Array[PackedInt32Array] = []
		PlaceSunSplit.refine(mesh.corners.slice(t * 3, t * 3 + 3), marked, mesh.positions, pieces)
		for piece: PackedInt32Array in pieces:
			corners.append_array(piece)
			sources.append(mesh.sources[t])
	mesh.corners = corners
	mesh.sources = sources
