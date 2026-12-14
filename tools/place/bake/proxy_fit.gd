## The fit of drawn stone to the walked-only surface under it (ADR-0001 Amendment 2026-12-14 (e) 3;
## place pipeline story 087 ruling 20). For every builder call that made walked-only triangles, its
## own drawn triangles are measured against its own walked ones:
##
## - (a) on the vertical through every drawn walkable corner (normal y above 0.5), no drawn stone
##   stands above the walked surface by more than `proxy_above_max`;
## - (b) none lies below it by more than `proxy_below_max`, except a hollow: a corner that deep is
##   passed when the hollow is narrower across than `proxy_hollow_width_max` (twice the shortest plan
##   distance, along a drawn edge from the corner, to where the drawn stone rises back to within
##   `proxy_below_max`) and it lies no deeper than `proxy_below_max` plus the call's own hollow knob (a
##   stair's deeper of `lip_wear_depth` and `chip_depth`, a paving's `joint_depth`): the hollow is cut
##   that deep into stone that may itself lie `proxy_below_max` under the walked surface;
## - (d) no corner of a drawn upright triangle stands in front of the walked surface (by more than
##   `FRONT_SLACK`, the line wander between corners), measured to the closest point of the nearest
##   walked upright triangle turned within 60 degrees of it, within `proxy_face_back_max` plus
##   `MATCH_PAST` (ruling 32: the surface, not a triangle's infinite plane), and the nearest drawn
##   face behind each walked upright face stands back at most `proxy_face_back_max`;
## - (e) the walked surface is one surface (no walked corner lies inside another walked edge that
##   only one walked triangle uses) and no walked walkable face is steeper than `wear_slope_max_deg`.
##
## Corner dirt (`earth`, rule (c)) is soft detail and is not measured. A drawn walkable corner with no
## walked surface on its vertical (within `FRONT_SLACK` in plan) is counted in the report line, not failed. Every fault names the
## call, the position and the distance.
##
## Example: `var fit := PlaceProxyFit.check(builder.triangles(), builder.wear_knobs())`, then
## `fit["faults"]` (fail the bake) and `fit["lines"]` (one report line a call).
class_name PlaceProxyFit
extends RefCounted

## A face whose normal's y is above this is walkable ground (Decision 6, step 5).
const WALKABLE_Y: float = 0.5
## An upright drawn corner is matched to a walked upright face turned within this (cos 60 degrees).
const FACING_MIN: float = 0.5
## How far a drawn upright corner may stand in front of its walked face: the stair's line wander
## read between the walked corners, metres.
const FRONT_SLACK: float = 0.005
## How far past `proxy_face_back_max` a drawn upright corner is still matched to a walked face, and
## how far off the face's outline in its plane, metres.
const MATCH_PAST: float = 0.01
## The side of the plan grid triangles and corners are filed in, metres.
const GRID: float = 1.0
## Inside a triangle in plan within this share of its area.
const INSIDE_SLACK: float = 1e-4
## Positions are keyed at this step, metres; a corner within this of an edge lies on it.
const KEY_STEP: float = 1e-4
## A figure is past its limit when over it by more than this.
const EPS: float = 1e-4
## The most fault lines written for one call; the rest are counted.
const LINES_PER_CALL: int = 5
## Soft detail, never measured (rule (c)).
const EARTH: StringName = &"earth"


## Measures every call of `triangles` that made walked-only triangles against `wear`'s `proxy`
## figures. Returns {faults: PackedStringArray, lines: PackedStringArray (one a call), worst:
## Dictionary label -> {above, below, hollow, face_back}}.
static func check(triangles: Array[BuilderTriangle], wear: PlaceWearKnobs) -> Dictionary:
	var faults: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	var worst: Dictionary = {}
	var walked: Dictionary[String, Array] = {}
	var drawn: Dictionary[String, Array] = {}
	var order: PackedStringArray = PackedStringArray()
	for t: BuilderTriangle in triangles:
		var label: String = t.call_label()
		if not walked.has(label):
			walked[label] = []
			drawn[label] = []
			order.append(label)
		(walked[label] if t.walked_only else drawn[label]).append(t)
	for label: String in order:
		if walked[label].is_empty():
			continue
		if wear == null:
			faults.append("proxy fit: %s made walked-only triangles and there are no wear knobs" % label)
			continue
		var call_faults: PackedStringArray = PackedStringArray()
		var figures: Dictionary = _check_call(walked[label], drawn[label], wear, call_faults)
		for k: int in mini(call_faults.size(), LINES_PER_CALL):
			faults.append("proxy fit: %s: %s" % [label, call_faults[k]])
		if call_faults.size() > LINES_PER_CALL:
			faults.append("proxy fit: %s: and %d more" % [label, call_faults.size() - LINES_PER_CALL])
		worst[label] = figures
		lines.append("proxy fit: %s: above %.3f m, below %.3f m, hollows to %.3f m, face back %.3f m; %d drawn walkable corners, %d with no walked surface on their vertical; %d walked triangles"
				% [label, figures["above"], figures["below"], figures["hollow"], figures["face_back"], figures["corners"],
				figures["unmatched"], walked[label].size()])
	return {"faults": faults, "lines": lines, "worst": worst}


static func _check_call(walked: Array, drawn: Array, wear: PlaceWearKnobs, faults: PackedStringArray) -> Dictionary:
	var call_name: StringName = (walked[0] as BuilderTriangle).call_name
	var hollow_knob: float = maxf(wear.lip_wear_depth, wear.chip_depth) if call_name == &"stair" \
			else (wear.joint_depth if call_name == &"paving" else 0.0)
	var floors: Dictionary[Vector2i, Array] = {}
	var uprights: Dictionary[Vector2i, Array] = {}
	for t: BuilderTriangle in walked:
		var n: Vector3 = t.facing().normalized()
		if n.y > WALKABLE_Y:
			if rad_to_deg(acos(clampf(n.y, -1.0, 1.0))) > wear.wear_slope_max_deg + 0.01:
				faults.append("(e) a walked face at %s slopes %.1f degrees, over wear_slope_max_deg %.1f"
						% [_text(t.middle()), rad_to_deg(acos(n.y)), wear.wear_slope_max_deg])
			_file(floors, t, 0.0)
		else:
			_file(uprights, t, wear.proxy_face_back_max + MATCH_PAST)
	# The drawn corners: walkable ones once each, upright ones with their face's normal.
	var walkable: Dictionary[Vector3i, Vector3] = {}
	var links: Dictionary[Vector3i, Array] = {}
	var upright: Array[BuilderTriangle] = []
	for t: BuilderTriangle in drawn:
		if t.ground_kind == EARTH:
			continue
		var n: Vector3 = t.facing().normalized()
		if n.y > WALKABLE_Y:
			for pair: Array in [[t.a, t.b], [t.b, t.c], [t.c, t.a]]:
				for k: int in 2:
					var key: Vector3i = _key(pair[k])
					walkable[key] = pair[k]
					if not links.has(key):
						links[key] = []
					links[key].append(pair[1 - k])
		elif n.y > -WALKABLE_Y:
			upright.append(t)
	var above: float = 0.0
	var below: float = 0.0
	var hollow: float = 0.0
	var unmatched: int = 0
	var depths: Dictionary[Vector3i, float] = {}
	var deep: Array = []
	for p: Vector3 in walkable.values():
		var y: float = _walked_y(floors, p, maxf(FRONT_SLACK, wear.line_wander))
		if is_nan(y):
			unmatched += 1
			continue
		var d: float = p.y - y
		above = maxf(above, d)
		if d > wear.proxy_above_max + EPS:
			faults.append("(a) drawn stone at %s stands %.3f m above the walked surface (proxy_above_max %.3f)"
					% [_text(p), d, wear.proxy_above_max])
		depths[_key(p)] = -d
		if d >= -wear.proxy_below_max - EPS:
			below = maxf(below, -d)
		else:
			deep.append([p, -d])
	for entry: Array in deep:
		var p: Vector3 = entry[0]
		var depth: float = entry[1]
		var across: float = 2.0 * _rise_back(p, depth, links, depths, wear.proxy_below_max)
		if across <= wear.proxy_hollow_width_max + EPS and depth <= wear.proxy_below_max + hollow_knob + EPS:
			hollow = maxf(hollow, depth)
			continue
		below = maxf(below, depth)
		faults.append("(b) drawn stone at %s lies %.3f m below the walked surface (proxy_below_max %.3f; a hollow %s m across, proxy_hollow_width_max %.3f, to %.3f deep)"
				% [_text(p), depth, wear.proxy_below_max, "%.3f" % across if across < INF else "unbounded",
				wear.proxy_hollow_width_max, wear.proxy_below_max + hollow_knob])
	# (d), ruling 32: each drawn upright corner against the closest point of the nearest walked upright
	# triangle turned within 60 degrees of its face (the walked surface, not a triangle's plane); the
	# face is filed to the walked triangle nearest its middle.
	var nearest_back: Dictionary[BuilderTriangle, float] = {}
	var reach: float = wear.proxy_face_back_max + MATCH_PAST
	for drawn_face: BuilderTriangle in upright:
		var n: Vector3 = drawn_face.facing().normalized()
		var front: float = -INF
		var back: float = -INF
		var worst: Vector3 = drawn_face.middle()
		for p: Vector3 in [drawn_face.a, drawn_face.b, drawn_face.c]:
			var near: Array = _nearest_upright(uprights, p, n, reach)
			if near.is_empty():
				continue
			if float(near[1]) > front:
				front = near[1]
				worst = p
			back = maxf(back, -float(near[1]))
		var home: Array = _nearest_upright(uprights, drawn_face.middle(), n, reach)
		if home.is_empty() or front == -INF:
			continue
		if front > FRONT_SLACK:
			faults.append("(d) a drawn face at %s stands %.3f m in front of its walked face" % [_text(worst), front])
		var t: BuilderTriangle = home[0]
		nearest_back[t] = minf(nearest_back.get(t, INF), back)
	# The drawn face a walked face stands for is the nearest behind it (a chip's facet may lie further).
	var face_back: float = 0.0
	for t: BuilderTriangle in nearest_back:
		face_back = maxf(face_back, nearest_back[t])
		if nearest_back[t] > wear.proxy_face_back_max + EPS:
			faults.append("(d) the walked face at %s has its nearest drawn face %.3f m back (proxy_face_back_max %.3f)"
					% [_text(t.middle()), nearest_back[t], wear.proxy_face_back_max])
	_check_one_surface(walked, faults)
	return {"above": above, "below": below, "hollow": hollow, "face_back": face_back, "corners": walkable.size(),
			"unmatched": unmatched}


# (e): a walked corner lying inside a walked edge that only one walked triangle uses is a crack.
static func _check_one_surface(walked: Array, faults: PackedStringArray) -> void:
	var uses: Dictionary[String, int] = {}
	var corners: Dictionary[Vector2i, PackedVector3Array] = {}
	var seen: Dictionary[Vector3i, bool] = {}
	for t: BuilderTriangle in walked:
		for pair: Array in [[t.a, t.b], [t.b, t.c], [t.c, t.a]]:
			var key: String = _edge(pair[0], pair[1])
			uses[key] = uses.get(key, 0) + 1
		for p: Vector3 in [t.a, t.b, t.c]:
			if not seen.has(_key(p)):
				seen[_key(p)] = true
				var cell: Vector2i = _cell(p)
				if not corners.has(cell):
					corners[cell] = PackedVector3Array()
				corners[cell].append(p)
	for t: BuilderTriangle in walked:
		for pair: Array in [[t.a, t.b], [t.b, t.c], [t.c, t.a]]:
			if uses[_edge(pair[0], pair[1])] != 1:
				continue
			var a: Vector3 = pair[0]
			var b: Vector3 = pair[1]
			var cells: Dictionary[Vector2i, bool] = {}
			for cx: int in range(floori(minf(a.x, b.x) / GRID), floori(maxf(a.x, b.x) / GRID) + 1):
				for cz: int in range(floori(minf(a.z, b.z) / GRID), floori(maxf(a.z, b.z) / GRID) + 1):
					cells[Vector2i(cx, cz)] = true
			for cell: Vector2i in cells:
				for p: Vector3 in corners.get(cell, PackedVector3Array()):
					if p.distance_to(a) < KEY_STEP or p.distance_to(b) < KEY_STEP:
						continue
					if p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b)) < KEY_STEP:
						faults.append("(e) the walked surface is not one surface: a walked corner at %s lies inside the edge %s to %s"
								% [_text(p), _text(a), _text(b)])


# The walked walkable surface's height on `p`'s vertical nearest `p`, or NAN. A walked triangle up to
# `slack` away in plan counts (a drawn corner on the line-wandered curve, its walked edge the chord).
static func _walked_y(floors: Dictionary[Vector2i, Array], p: Vector3, slack: float) -> float:
	var best: float = NAN
	for t: BuilderTriangle in floors.get(_cell(p), []):
		var w: Vector3 = _plan_weights(t.a, t.b, t.c, p)
		if (w.x < -INSIDE_SLACK or w.y < -INSIDE_SLACK or w.z < -INSIDE_SLACK) and _plan_off(t, p) > slack:
			continue
		var y: float = t.a.y * w.x + t.b.y * w.y + t.c.y * w.z
		if is_nan(best) or absf(y - p.y) < absf(best - p.y):
			best = y
	return best


# The shortest plan distance, along a drawn edge from the deep corner `p` (`depth` below the walked
# surface), to where the drawn stone rises back to within `below_max`; INF when no edge rises.
static func _rise_back(p: Vector3, depth: float, links: Dictionary[Vector3i, Array], depths: Dictionary[Vector3i, float],
		below_max: float) -> float:
	var best: float = INF
	for q: Vector3 in links.get(_key(p), []):
		var other: float = depths.get(_key(q), INF)
		if other == INF or other > below_max + EPS:
			continue
		var share: float = (depth - below_max) / maxf(depth - other, EPS)
		best = minf(best, share * Vector2(q.x - p.x, q.z - p.z).length())
	return best


# The walked upright triangle in `grid` nearest `p`, turned within `FACING_MIN` of `n`, with `p` over
# its outline (within `MATCH_PAST`) and no further than `reach`: [triangle, signed distance along its normal from its closest point (in front
# positive), distance]; empty when there is none.
static func _nearest_upright(grid: Dictionary[Vector2i, Array], p: Vector3, n: Vector3, reach: float) -> Array:
	var best: Array = []
	var best_gap: float = INF
	for t: BuilderTriangle in grid.get(_cell(p), []):
		var own: Vector3 = t.facing().normalized()
		if own.dot(n) < FACING_MIN:
			continue
		# Only a triangle the corner stands over, within `MATCH_PAST` of its outline in its plane: a chip's
		# end facet beside a riser is not the riser's face.
		var q: Vector3 = p - own * (p - t.a).dot(own)
		if q.distance_to(_closest_on(t, q)) > MATCH_PAST:
			continue
		var c: Vector3 = _closest_on(t, p)
		var gap: float = p.distance_to(c)
		if gap <= reach and gap < best_gap:
			best_gap = gap
			best = [t, (p - c).dot(own), gap]
	return best


# The point of triangle `t` closest to `p` (Ericson, Real-Time Collision Detection 5.1.5).
static func _closest_on(t: BuilderTriangle, p: Vector3) -> Vector3:
	var a: Vector3 = t.a
	var b: Vector3 = t.b
	var c: Vector3 = t.c
	var ab: Vector3 = b - a
	var ac: Vector3 = c - a
	var ap: Vector3 = p - a
	var d1: float = ab.dot(ap)
	var d2: float = ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp: Vector3 = p - b
	var d3: float = ab.dot(bp)
	var d4: float = ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc: float = d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp: Vector3 = p - c
	var d5: float = ab.dot(cp)
	var d6: float = ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb: float = d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va: float = d3 * d6 - d5 * d4
	if va <= 0.0 and d4 - d3 >= 0.0 and d5 - d6 >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var denom: float = 1.0 / (va + vb + vc)
	return a + ab * (vb * denom) + ac * (vc * denom)


# Files triangle `t` in every plan cell its outline, grown by `grow`, touches.
static func _file(grid: Dictionary[Vector2i, Array], t: BuilderTriangle, grow: float) -> void:
	var lo: Vector2 = Vector2(minf(t.a.x, minf(t.b.x, t.c.x)), minf(t.a.z, minf(t.b.z, t.c.z))) - Vector2.ONE * grow
	var hi: Vector2 = Vector2(maxf(t.a.x, maxf(t.b.x, t.c.x)), maxf(t.a.z, maxf(t.b.z, t.c.z))) + Vector2.ONE * grow
	for cx: int in range(floori(lo.x / GRID), floori(hi.x / GRID) + 1):
		for cz: int in range(floori(lo.y / GRID), floori(hi.y / GRID) + 1):
			var cell: Vector2i = Vector2i(cx, cz)
			if not grid.has(cell):
				grid[cell] = []
			grid[cell].append(t)


# True when `q` (in `t`'s plane) lies inside `t` or on its edge.
static func _inside(t: BuilderTriangle, q: Vector3) -> bool:
	var n: Vector3 = (t.c - t.a).cross(t.b - t.a)
	var s0: float = (t.b - t.a).cross(q - t.a).dot(n)
	var s1: float = (t.c - t.b).cross(q - t.b).dot(n)
	var s2: float = (t.a - t.c).cross(q - t.c).dot(n)
	return (s0 >= 0.0 and s1 >= 0.0 and s2 >= 0.0) or (s0 <= 0.0 and s1 <= 0.0 and s2 <= 0.0)


# `p`'s weights in triangle a, b, c in plan (x, z), or a negative weight when the triangle has no
# plan area.
static func _plan_weights(a: Vector3, b: Vector3, c: Vector3, p: Vector3) -> Vector3:
	var area: float = (b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)
	if absf(area) < 1e-12:
		return Vector3(-1.0, -1.0, -1.0)
	var wb: float = ((p.x - a.x) * (c.z - a.z) - (c.x - a.x) * (p.z - a.z)) / area
	var wc: float = ((b.x - a.x) * (p.z - a.z) - (p.x - a.x) * (b.z - a.z)) / area
	return Vector3(1.0 - wb - wc, wb, wc)


# How far `p` lies outside triangle `t` in plan, metres (0 inside): a drawn corner on the line-wandered
# curve may stand just past a walked edge drawn as its chord.
static func _plan_off(t: BuilderTriangle, p: Vector3) -> float:
	var q: Vector2 = Vector2(p.x, p.z)
	var corners: PackedVector2Array = PackedVector2Array([Vector2(t.a.x, t.a.z), Vector2(t.b.x, t.b.z), Vector2(t.c.x, t.c.z)])
	if Geometry2D.point_is_inside_triangle(q, corners[0], corners[1], corners[2]):
		return 0.0
	var best: float = INF
	for k: int in 3:
		best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, corners[k], corners[(k + 1) % 3])))
	return best


static func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / GRID), floori(p.z / GRID))


static func _key(p: Vector3) -> Vector3i:
	return Vector3i((p / KEY_STEP).round())


static func _edge(a: Vector3, b: Vector3) -> String:
	var ka: Vector3i = _key(a)
	var kb: Vector3i = _key(b)
	return "%s|%s" % [ka, kb] if str(ka) < str(kb) else "%s|%s" % [kb, ka]


static func _text(p: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [p.x, p.y, p.z]
