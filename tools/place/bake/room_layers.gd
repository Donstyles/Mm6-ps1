## Light layers for rooms (ADR-0002 Decision 12, which owns the sharing rule; ADR-0001 Decision 12;
## story 009 ruling 1: R + S). With R `room_light_reach_max` and S `room_box_slack`, rooms X and Z
## are **too near** unless all three hold: (i) d(X, Z) >= R + S; (ii) for every opening o of X,
## d(o, Z) >= 2R + S, or every room W with d(W, o) <= R has d(W, Z) >= R + S (the ADR-0002
## amendment of 2026-12-14: a light's mask follows a chain of openings, so a light in any room W
## within R of o can carry X's layer; story 009b); (iii) the same with X and Z swapped. Distances
## are least straight-line distances between plain boxes and opening rectangles, through walls,
## every door counted open; no room is special by name.
##
## Rooms are coloured in declared order, each with the lowest layer no too-near room holds, from
## layer 2; a place needing more than 18 (layers 2 to 19) fails, and the count and the too-near
## pairs are reported.
##
## Example: `var needed := PlaceRoomLayers.colour(rooms, openings, 12.0, 0.5, problems, lines)`.
class_name PlaceRoomLayers
extends RefCounted

## The first room layer; layer 1 is held back.
const FIRST_LAYER: int = 2
## How many room layers there are (2 to 19; layer 20 is held back).
const LAYER_COUNT: int = 18
## Golden-section steps for a distance along a segment.
const SEARCH_STEPS: int = 64


## Returns every too-near pair of room numbers (lower first, in order) for reach `reach` and
## slack `slack`.
static func too_near_pairs(rooms: Array[RoomInfo], openings: Array[OpeningInfo], reach: float,
		slack: float) -> Array[Vector2i]:
	var count: int = rooms.size()
	var between: Array[PackedFloat64Array] = []
	for i: int in count:
		var row: PackedFloat64Array = PackedFloat64Array()
		for j: int in count:
			row.append(0.0 if i == j else room_distance(rooms[i], rooms[j]))
		between.append(row)
	var from_opening: Array[PackedFloat64Array] = []
	for o: OpeningInfo in openings:
		var row: PackedFloat64Array = PackedFloat64Array()
		for j: int in count:
			var least: float = INF
			for box: AABB in rooms[j].boxes:
				least = minf(least, opening_box_distance(o, box))
			row.append(least)
		from_opening.append(row)
	var out: Array[Vector2i] = []
	for i: int in count:
		for j: int in range(i + 1, count):
			if between[i][j] < reach + slack or not _clear(i, j, openings, between, from_opening, reach, slack) \
					or not _clear(j, i, openings, between, from_opening, reach, slack):
				out.append(Vector2i(i, j))
	return out


## Gives each of `rooms` its `layer` and returns how many layers they need. A `reach` below 0
## (`room_light_reach_max` null) refuses a place of more than one room; more than 18 layers fails.
## Faults go to `problems` (and no layer is given); the report's lines to `lines`.
static func colour(rooms: Array[RoomInfo], openings: Array[OpeningInfo], reach: float, slack: float,
		problems: PackedStringArray, lines: PackedStringArray) -> int:
	if rooms.is_empty():
		return 0
	if reach < 0.0:
		if rooms.size() > 1:
			problems.append("light layers: room_light_reach_max is null, so a place of %d rooms cannot be given layers"
					% rooms.size())
			return 0
		rooms[0].layer = FIRST_LAYER
		lines.append("light layers: 1 of %d (one room)" % LAYER_COUNT)
		return 1
	var near: Array[Vector2i] = too_near_pairs(rooms, openings, reach, slack)
	var neighbours: Array[PackedInt32Array] = []
	for i: int in rooms.size():
		neighbours.append(PackedInt32Array())
	for pair: Vector2i in near:
		neighbours[pair.x].append(pair.y)
		neighbours[pair.y].append(pair.x)
	var colours: PackedInt32Array = PackedInt32Array()
	var needed: int = 0
	for i: int in rooms.size():
		var taken: Dictionary[int, bool] = {}
		for other: int in neighbours[i]:
			if other < i:
				taken[colours[other]] = true
		var c: int = 0
		while taken.has(c):
			c += 1
		colours.append(c)
		needed = maxi(needed, c + 1)
	var names: PackedStringArray = PackedStringArray()
	for pair: Vector2i in near:
		names.append("'%s'-'%s'" % [rooms[pair.x].name, rooms[pair.y].name])
	lines.append("light layers: %d of %d (room_light_reach_max %.2f m, room_box_slack %.2f m); %d too-near pairs"
			% [needed, LAYER_COUNT, reach, slack, near.size()])
	if not near.is_empty():
		lines.append("light layers: too near: %s" % ", ".join(names))
	if needed > LAYER_COUNT:
		problems.append("light layers: the rooms need %d light layers, more than the %d there are (2 to 19)"
				% [needed, LAYER_COUNT])
		return needed
	for i: int in rooms.size():
		rooms[i].layer = FIRST_LAYER + colours[i]
	return needed


## Returns the least distance between the plain boxes of two rooms.
static func room_distance(a: RoomInfo, b: RoomInfo) -> float:
	var least: float = INF
	for p: AABB in a.boxes:
		for q: AABB in b.boxes:
			least = minf(least, box_distance(p, q))
	return least


## Returns the least distance between two boxes; 0 when they touch.
static func box_distance(a: AABB, b: AABB) -> float:
	var gap: Vector3 = Vector3.ZERO
	for axis: int in 3:
		gap[axis] = maxf(0.0, maxf(a.position[axis] - b.end[axis], b.position[axis] - a.end[axis]))
	return gap.length()


## Returns the least distance between an opening's rectangle and a box; 0 when they touch. An
## axis-aligned rectangle is a flat box; any other is measured edge by edge.
static func opening_box_distance(opening: OpeningInfo, box: AABB) -> float:
	var u: Vector3 = opening.axis_u * opening.half_u
	var v: Vector3 = opening.axis_v * opening.half_v
	var corners: Array[Vector3] = [opening.centre - u - v, opening.centre + u - v, opening.centre + u + v,
			opening.centre - u + v]
	if _axis_aligned(opening.axis_u) and _axis_aligned(opening.axis_v):
		var flat: AABB = AABB(corners[0], Vector3.ZERO)
		for p: Vector3 in corners:
			flat = flat.expand(p)
		return box_distance(flat, box)
	var least: float = INF
	for k: int in 4:
		var a: Vector3 = corners[k]
		var b: Vector3 = corners[(k + 1) % 4]
		least = minf(least, _along(a, b, func(p: Vector3) -> float: return _point_box(p, box)))
	var ends: Array[Vector3] = []
	for i: int in 8:
		ends.append(box.get_endpoint(i))
	var edges: Array[Vector2i] = [Vector2i(0, 1), Vector2i(2, 3), Vector2i(4, 5), Vector2i(6, 7),
			Vector2i(0, 2), Vector2i(1, 3), Vector2i(4, 6), Vector2i(5, 7),
			Vector2i(0, 4), Vector2i(1, 5), Vector2i(2, 6), Vector2i(3, 7)]
	for edge: Vector2i in edges:
		least = minf(least, _along(ends[edge.x], ends[edge.y],
				func(p: Vector3) -> float: return _point_rect(p, opening)))
	return least


# True for x, y or z within 1e-6.
static func _axis_aligned(axis: Vector3) -> bool:
	var big: int = 0
	for k: int in 3:
		if absf(axis[k]) > 1e-6:
			big += 1
	return big <= 1


# (ii) for X = `x` against Z = `z`: every opening o of x has d(o, Z) >= 2R + S, or every room W with
# d(W, o) <= R has d(W, Z) >= R + S.
static func _clear(x: int, z: int, openings: Array[OpeningInfo], between: Array[PackedFloat64Array],
		from_opening: Array[PackedFloat64Array], reach: float, slack: float) -> bool:
	for k: int in openings.size():
		var o: OpeningInfo = openings[k]
		if o.room_a != x and o.room_b != x:
			continue
		if _escape(k, z, between, from_opening, reach, slack):
			continue
		if from_opening[k][z] < 2.0 * reach + slack:
			return false
	return true


# True when every room W within `reach` of opening `k` is at least R + S from room `z`.
static func _escape(k: int, z: int, between: Array[PackedFloat64Array],
		from_opening: Array[PackedFloat64Array], reach: float, slack: float) -> bool:
	for w: int in between.size():
		if from_opening[k][w] <= reach and between[w][z] < reach + slack:
			return false
	return true


# The least of `f`, convex along the segment a to b, by golden-section search.
static func _along(a: Vector3, b: Vector3, f: Callable) -> float:
	var lo: float = 0.0
	var hi: float = 1.0
	var ratio: float = (sqrt(5.0) - 1.0) * 0.5
	for i: int in SEARCH_STEPS:
		var m1: float = hi - (hi - lo) * ratio
		var m2: float = lo + (hi - lo) * ratio
		if f.call(a.lerp(b, m1)) <= f.call(a.lerp(b, m2)):
			hi = m2
		else:
			lo = m1
	return minf(f.call(a.lerp(b, (lo + hi) * 0.5)), minf(f.call(a), f.call(b)))


static func _point_box(p: Vector3, box: AABB) -> float:
	return p.distance_to(p.clamp(box.position, box.end))


static func _point_rect(p: Vector3, o: OpeningInfo) -> float:
	var d: Vector3 = p - o.centre
	var u: float = clampf(d.dot(o.axis_u), -o.half_u, o.half_u)
	var v: float = clampf(d.dot(o.axis_v), -o.half_v, o.half_v)
	return p.distance_to(o.centre + o.axis_u * u + o.axis_v * v)
