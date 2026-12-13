## The haze colour of a point in a room, faded behind each opening to a lighter room (ADR-0001
## Decision 13, ADR-0002 Decision 7, "The fade's formula"). One piece of code for both readers:
## the place bake writes it at every vertex for the vertex's triangle's room (place pipeline story
## 010), and the game's `haze_colour_at()` (period-rendering story 031) passes `room_at()` of the
## point. Pure and static: no state, nothing allocated but the answer.
##
## For each opening o of room X into a room Y whose colour is lighter (by luminance; equal colours
## give no fade), with n turned to point into X, hb = `haze_blend` and hs = `haze_blend_side`:
## d = dot(p - c, n) (w_o = 0 when d < 0), x = max(0, |dot(p - c, u)| - a),
## y = max(0, |dot(p - c, v)| - b),
## w_o = (1 - clamp(d / hb, 0, 1)) (1 - clamp(x / hs, 0, 1)) (1 - clamp(y / hs, 0, 1)), and
## colour(p) = X + sum_o w_o (Y_o - X) / max(1, sum_o w_o).
## A room's colour is its own (`own_haze`) or the place's; room -1 (no room) takes the place's.
##
## Example: `HazeFade.colour_at(feet, RoomAt.in_cell(...), manifest.rooms, manifest.openings, 4.0, 1.0, manifest.haze_colour)`.
class_name HazeFade
extends RefCounted


## Returns the haze colour at `point` of room number `room` (-1 for none), from `rooms` and
## `openings` (as the manifest holds them), the fade's depth `haze_blend` and side reach
## `haze_blend_side` in metres, and the place's colour `place_colour`. Alpha is 1.
static func colour_at(point: Vector3, room: int, rooms: Array[RoomInfo],
		openings: Array[OpeningInfo], haze_blend: float, haze_blend_side: float,
		place_colour: Color) -> Color:
	var own: Color = room_colour(room, rooms, place_colour)
	if room < 0 or room >= rooms.size():
		return own
	var own_light: float = own.get_luminance()
	var sum_w: float = 0.0
	var sum_r: float = 0.0
	var sum_g: float = 0.0
	var sum_b: float = 0.0
	for o: OpeningInfo in openings:
		var other: int = -1
		var n: Vector3 = o.normal
		if o.room_a == room:
			other = o.room_b
		elif o.room_b == room:
			other = o.room_a
			n = -o.normal
		else:
			continue
		var them: Color = room_colour(other, rooms, place_colour)
		if them.get_luminance() <= own_light:
			continue
		var w: float = weight(point, o.centre, n, o.axis_u, o.axis_v, o.half_u, o.half_v, haze_blend,
				haze_blend_side)
		if w <= 0.0:
			continue
		sum_w += w
		sum_r += w * (them.r - own.r)
		sum_g += w * (them.g - own.g)
		sum_b += w * (them.b - own.b)
	var scale: float = 1.0 / maxf(1.0, sum_w)
	return Color(own.r + sum_r * scale, own.g + sum_g * scale, own.b + sum_b * scale, 1.0)


## Returns room `room`'s haze colour: its own when it has one, else `place_colour` (room -1 too).
## Alpha is 1.
static func room_colour(room: int, rooms: Array[RoomInfo], place_colour: Color) -> Color:
	var colour: Color = place_colour
	if room >= 0 and room < rooms.size() and rooms[room].own_haze:
		colour = rooms[room].haze_colour
	return Color(colour.r, colour.g, colour.b, 1.0)


## Returns one opening's weight w_o at `point`: the rectangle at `centre` with unit `normal` (into
## the darker room), unit axes `axis_u` and `axis_v`, half-sizes `half_u` and `half_v`, a fade
## `blend` deep and `side` wide. A `blend` at or below 0 gives 0; a `side` at or below 0 leaves
## only the points within the rectangle's sides.
static func weight(point: Vector3, centre: Vector3, normal: Vector3, axis_u: Vector3, axis_v: Vector3,
		half_u: float, half_v: float, blend: float, side: float) -> float:
	var rel: Vector3 = point - centre
	var d: float = rel.dot(normal)
	if d < 0.0 or blend <= 0.0 or d >= blend:
		return 0.0
	var x: float = maxf(0.0, absf(rel.dot(axis_u)) - half_u)
	var y: float = maxf(0.0, absf(rel.dot(axis_v)) - half_v)
	return (1.0 - d / blend) * _side_term(x, side) * _side_term(y, side)


static func _side_term(beyond: float, side: float) -> float:
	if beyond <= 0.0:
		return 1.0
	if side <= 0.0:
		return 0.0
	return 1.0 - clampf(beyond / side, 0.0, 1.0)
