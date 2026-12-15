## The worn-stone geometry behind `PlaceBuilder.stair`, `paving` and `corner_dirt` (place pipeline
## story 087; art bible Section 3, "Crude, not geometric": no built form exactly level, ground never a
## plane, only a real corner shows as an edge). `PlaceBuilder` makes one when it is handed wear knobs
## and delegates to it; every drawn face goes through the builder's own `_quad` and `_tri`, drawn only
## (story 087 rulings 13 and 19: chips, joints, lips, dish, cracks and dirt are never walked), and the
## stair and the paving each build a simpler walked-only surface under their drawn stone through
## `walked_quad` and `walked_tri` (rulings 17 and 18; ADR-0001 Amendment 2026-12-14 (e)), which
## collision, navigation and the world's measure take as ground. Chance comes only from the
## builder's `seed_for` (one stream a call, named by the call's name) and its warp and grain noise.
##
## The builder is held as `Object` and reached through `call`, so this file and `place_builder.gd`
## never name each other's classes (tests/README.md, the class-loop trap).
##
## Every walkable face made here is at most `wear_slope_max_deg` or steeper than 60 degrees (wall):
## the lip bevel and the joint's V are checked by `PlaceWearKnobs`; a chip's facets fall `CHIP_STEEP`
## times their run. The walked floor under the paving is the floor's gentle roll alone, on a regular
## grid of `row_step`, and each drawn slab's settle is fitted to it (ruling 31); the walked flight's
## open side is one straight line a flight.
class_name WornStone
extends RefCounted

## The ground kind dirt is laid as: an existing kind with its existing look (story 087, Out of Scope).
const EARTH: StringName = &"earth"
## A chip's facet falls this many times as far as it runs in (63 degrees): wall, never a steep walkable face.
const CHIP_STEEP: float = 2.0
## How far a chip's end facets run along the arris, metres.
const CHIP_END: float = 0.01
## How far below the floor a dirt wedge's outer edge is laid, so it never floats on a tilted tread.
const DIRT_BURY: float = 0.02
## How far into the riser above a tread's dirt runs, metres.
const DIRT_RISER_INSET: float = 0.03
## How far short of the tread's tucked back edge (`back_tuck` into the wall behind) a tread's dirt
## runs into that wall, metres: more than `PlaceOpenEdges.CRACK_REACH`, so the dirt's buried top edge
## is not read as a crack along the tread's buried back edge (story 026 ruling 8; at 0.35, the
## shipped `back_tuck`, it lay 4 to 15 mm off it).
const DIRT_WALL_SHORT: float = 0.05
## A dirt run's taper: its height grows along the corner at most this share of `dirt_slope_max_deg`'s
## gradient, so the taper and the top slope together stay under it.
const DIRT_TAPER_SHARE: float = 0.45
## The paving's top squares are at most this, metres (the old paving's `FACE_STEP`).
const SLAB_CELL: float = 1.0
## A slab edge's bevel is worked out this many degrees under `wear_slope_max_deg`: the top's own fade
## and tilt across the bevel add to its slope.
const BEVEL_MARGIN_DEG: float = 8.0
## A slab edge's bevel is at most this share of the slab's lesser side.
const BEVEL_SHARE: float = 0.45
## A course's slab cut keeps this far from the course below's cuts, metres (staggered joints).
const STAGGER: float = 0.15
## A size redrawn when within this of its neighbour's, metres (no two neighbours repeat a size).
const REPEAT: float = 0.03
## How many times the stair's tilt and dish are narrowed, at most, to keep every riser in the limit.
const FIT_TRIES: int = 30
const FIT_STEP: float = 0.85
## How far from a riser line the riser fit samples the treads, and how finely, metres.
const FIT_REACH: float = 0.3
const SAMPLE: float = 0.1
## How far below the floor a stair's mass reaches, metres.
const STAIR_SINK: float = 0.3
## The stair's line wander reads the warp at this many times the position (a shorter wave).
## How many times the lip column is drawn in toward the walked nosing, at most, and how near the drawn
## nosing it may come, metres (story 087 ruling 49 (a)).
const LIP_FIT_STEPS: int = 4
const LIP_COLUMN_MIN: float = 0.02
const WANDER_SCALE: float = 4.0
const EPS: float = 1e-4
## A walked floor grid line at a multiple of `row_step` is dropped when it falls within this of a
## line kept for an area's, a hole's or a contact's edge, metres (no sliver rows).
const GRID_GAP: float = 0.05
## The walked open side's foot, below the floor, stands this far out from the drawn side's foot line,
## metres, so the drawn battered side lies behind the walked one at every height (Amendment (e) 3 (d)).
const SIDE_LEAD: float = 0.02
## How far either side of a drawn far-end corner its line along the run looks for the walked far end,
## metres (story 087 ruling 53).
const END_LOOK: float = 0.1
## How far past `proxy_face_back_max` a chip's back facet stays from the walked riser above, in plan,
## metres (story 087 ruling 55): past proxy fit's reach (`proxy_face_back_max` and its `MATCH_PAST`
## 0.01), so the facet is never read as that riser's face standing in front of it.
const CHIP_BACK_GAP: float = 0.02
## A dirt run's line corners stand this far in front of the drawn wall face behind them, metres
## (story 087 ruling 37): in the open, so the light bake never calls them buried.
const DIRT_FACE_GAP: float = 0.02
## How far either side of a dirt line a wall's drawn face is looked for, metres: past the gatehouse's
## warp and second wave together (1.6 times `warp_reach` 0.34 m).
const DIRT_FACE_REACH: float = 0.8
## A drawn face is a wall to dirt when its normal's y is under this (upright) and it faces out within
## this of the dirt's side (cos 60 degrees).
const DIRT_FACE_UPRIGHT: float = 0.5
const DIRT_FACE_FACING: float = 0.5
## A nosing's wear at the walking band's edges, as a share of its wear at the band's middle (story 087
## ruling 36: dished more at the middle of each tread than at the ends).
const LIP_BAND_EDGE: float = 0.45
## How much clear height a flight keeps over the agent height above every walked tread, metres
## (story 091: story 090's cellar mouth had 0.1 m over and the navigation bake's erosion closed it).
const HEAD_SPARE: float = 0.3
## How far in from a walked tread's open line, wall line and ends the head-room samples stand, and
## their most spacing across, metres.
const HEAD_INSET: float = 0.1
const HEAD_STEP: float = 0.5
## A face this little above a head-room sample is the tread's own surface, not one over it, metres.
const HEAD_OVER: float = 0.01

# The builder, held weakly: it holds this, and a strong hold back would be a cycle left at exit.
var _builder_ref: WeakRef = null
var _b: Object:
	get:
		return _builder_ref.get_ref()
var _row_step: float = 0.5
var _warp_reach: float = 0.34
var _wear: PlaceWearKnobs
var _records: Dictionary = {}
# The holes of the paving being laid: a slab edge on one is square, with no bevel into it.
var _holes: Array[Rect2] = []
var _areas: Array[Rect2] = []
# The paving being laid's walked floor (ruling 31): its grid lines and the roll's height at each
# crossing, `_floor_ys[x index][z index]`.
var _floor_xs: PackedFloat64Array = PackedFloat64Array()
var _floor_zs: PackedFloat64Array = PackedFloat64Array()
var _floor_ys: Array[PackedFloat64Array] = []
# The builder's drawn upright faces found so far, and how many of its triangles have been looked at,
# for laying dirt in front of the walls already drawn (`_wall_faces`).
var _uprights: Array[BuilderTriangle] = []
var _uprights_seen: int = 0
# The run of the flight `stair` is building with `ends_cut`, metres, or -1 otherwise: `_at` and the
# corners handed to the builder hold each point's distance along the run between the foot and the
# far end (story 091 ruling 7).
var _run: float = -1.0
var _run_foot: Vector3 = Vector3.ZERO
var _run_frame: Basis = Basis.IDENTITY
# The most `s` across the flight `stair` is building with `back_held` may reach, its back line plus
# `back_tuck`, metres, or -1 otherwise: `_at` and the corners handed to the builder hold each point
# there (story 044 ruling 12), as `_run` holds them along the run.
var _back: float = -1.0
# Each flight's head-room samples (story 091): [stair name, the stair call's number, its points].
var _heads: Array[Array] = []

## One flight's figures in its own frame: `u` along the run from the foot, `s` across from the middle
## line toward the wall, heights above the foot.
class Flight:
	extends RefCounted
	var n: int = 0
	var half: float = 0.0
	var band: float = 0.0
	var fronts: PackedFloat64Array = PackedFloat64Array()
	var tops: PackedFloat64Array = PackedFloat64Array()
	var risers: PackedFloat64Array = PackedFloat64Array()
	var tilt_u: PackedFloat64Array = PackedFloat64Array()
	var tilt_s: PackedFloat64Array = PackedFloat64Array()
	var dish: PackedFloat64Array = PackedFloat64Array()
	var lip: PackedFloat64Array = PackedFloat64Array()
	var bat: PackedFloat64Array = PackedFloat64Array()
	# How far each tread's open end is pulled in toward the wall, so no two treads are one length.
	var short: PackedFloat64Array = PackedFloat64Array()
	var lip_depth: float = 0.0
	var lip_back: float = 0.0
	var side_tan: float = 0.0
	# How far the open side runs into a closed mass beside it (story 091), or 0 for a free open side.
	var open_tuck: float = 0.0
	var scale: float = 1.0
	# The walked tread planes (ruling 17): slopes along and across, and the height at the middle `uc`.
	var gu: PackedFloat64Array = PackedFloat64Array()
	var gs: PackedFloat64Array = PackedFloat64Array()
	var uc: PackedFloat64Array = PackedFloat64Array()
	var wc: PackedFloat64Array = PackedFloat64Array()
	# The walked open side's one straight line in plan (ruling 31): `s` = `edge_a` + `edge_k` * `u`.
	var edge_a: float = 0.0
	var edge_k: float = 0.0
	# Each walked tread's shared columns (`WornStone._walked_columns`), for clipping drawn back edges.
	var walk_cols: Array[PackedFloat64Array] = []

	## Tread `i`'s drawn top at (`u`, `s`) with its dish left out: a plane.
	func plane(i: int, u: float, s: float) -> float:
		if i < 0:
			return 0.0
		var pivot: float = half if i == n - 1 else 0.0
		return tops[i] + scale * (tan(tilt_u[i]) * (u - (fronts[i] + fronts[i + 1]) * 0.5) + tan(tilt_s[i]) * (s - pivot))

	## Tread `i`'s walked plane at (`u`, `s`); the floor (0) below the first.
	func walked(i: int, u: float, s: float) -> float:
		if i < 0:
			return 0.0
		return wc[i] + gu[i] * (u - uc[i]) + gs[i] * s

	## Works out the walked planes from the drawn ones at today's `scale`: each through the drawn
	## top's mean over the walking band (dish and lip left out), its tilt the drawn one clamped to
	## `tilt_max` radians.
	func set_walked(tilt_max: float) -> void:
		gu.resize(n)
		gs.resize(n)
		uc.resize(n)
		wc.resize(n)
		for i: int in n:
			gu[i] = tan(clampf(atan(scale * tan(tilt_u[i])), -tilt_max, tilt_max))
			gs[i] = tan(clampf(atan(scale * tan(tilt_s[i])), -tilt_max, tilt_max))
			uc[i] = (front(i) + fronts[i + 1]) * 0.5
			wc[i] = plane(i, uc[i], 0.0)

	## Tread `i`'s top at (`u`, `s`), lip and chips left out: its height, tilted about its middle (the
	## top tread about the wall side, so it meets the walkway) and dished in the walking band.
	func h(i: int, u: float, s: float) -> float:
		if i < 0:
			return 0.0
		var u0: float = fronts[i]
		var u1: float = fronts[i + 1]
		var pivot: float = half if i == n - 1 else 0.0
		var t: float = clampf((u - u0) / (u1 - u0), 0.0, 1.0)
		var dish_here: float = dish[i] * sin(PI * t) * (1.0 - smoothstep(band * 0.6, band, absf(s)))
		return tops[i] + scale * (tan(tilt_u[i]) * (u - (u0 + u1) * 0.5) + tan(tilt_s[i]) * (s - pivot) - dish_here)

	## How far tread `i`'s nosing is worn down at `s`: deepest at the walking line's middle, falling
	## to `LIP_BAND_EDGE` of that at the band's edges, and square at both ends.
	func lip_at(i: int, s: float) -> float:
		var a: float = absf(s)
		var middle: float = 1.0 - (1.0 - LIP_BAND_EDGE) * smoothstep(0.0, band, a)
		return lip[i] * lip_depth * middle * (1.0 - smoothstep(band, half, a))

	## Tread `i`'s drawn open edge: its full-length edge pulled in by its own `short` (story 088).
	func s_tread(i: int) -> float:
		return s_full(i) + (short[i] if i < short.size() else 0.0)

	## The open side's `s` at `u` along the run and height `y` below the strips' top row (story 088 ruling
	## 2): the battered side (`s_open`) pulled in by a lofted cut, fading to none at the sunk foot over the
	## lofted tread height. The cut runs straight along the run between knots at each riser's foot, where
	## it is the larger of the two treads' cuts (each end's own cut at the flight's foot and far end), so
	## under any tread it is never less than that tread's own and the side's top row never juts out
	## under the tread's cut edge as a ledge. It is one surface in `u` and `y`, so where a strip's first
	## column (tread i - 1's back corner) stands a riser below its second (tread i's front), and where the
	## two treads are cut to different lengths, no sliver facing along the flight (as wide as the riser's
	## batter, sky-lit darker than the side, a hairline from the court) runs down the side.
	func s_loft(u: float, y: float) -> float:
		var i: int = 0
		while i < n - 1 and u > fronts[i + 1]:
			i += 1
		var t: float = clampf((u - fronts[i]) / maxf(fronts[i + 1] - fronts[i], EPS), 0.0, 1.0)
		var cut: float = lerpf(_knot_cut(i), _knot_cut(i + 1), t)
		var top: float = lerpf(tops[i - 1] if i > 0 else tops[0], tops[i], t)
		return s_open(y) + cut * clampf((y + STAIR_SINK) / maxf(top + STAIR_SINK, EPS), 0.0, 1.0)

	# The lofted cut at riser `k`'s foot (`fronts[k]`): the larger of its two treads' cuts.
	func _knot_cut(k: int) -> float:
		return maxf(short[maxi(k - 1, 0)], short[mini(k, n - 1)])

	## Tread `i`'s full-length open edge: the battered side at its top. The walked flight, the fit and
	## the riser limit read this, so `tread_short_max` cuts the drawn treads only (story 088, ADR-0001
	## (e): the walked treads stay full length).
	func s_full(i: int) -> float:
		return s_open(tops[i])

	## Where riser `i`'s top meets tread `i`, along the run.
	func front(i: int) -> float:
		return fronts[i] + bat[i]

	## The open side's `s` at height `y`: it leans toward the wall as it rises.
	func s_open(y: float) -> float:
		return -half - open_tuck + side_tan * maxf(y, -STAIR_SINK)

	## Works out the walked open side's line (ruling 31): straight from the first tread's open edge
	## to the top tread's, moved out until it is nowhere behind a tread's full-length open edge.
	func set_edge() -> void:
		var run: float = fronts[n] - fronts[0]
		edge_k = (s_open(tops[n - 1]) - s_open(tops[0])) / run if n > 1 and run > EPS else 0.0
		edge_a = INF
		for i: int in n:
			edge_a = minf(edge_a, s_full(i) - edge_k * fronts[i + 1])

	## The walked open side's `s` at `u` along the run.
	func s_edge(u: float) -> float:
		return edge_a + edge_k * u


## One slab of paving: its rectangle in plan (x, z), course, and the plane its top is offset by.
class Slab:
	extends RefCounted
	var lo: Vector2 = Vector2.ZERO
	var hi: Vector2 = Vector2.ZERO
	var course: int = 0
	var o0: float = 0.0
	var gx: float = 0.0
	var gz: float = 0.0
	var sunk: float = 0.0
	var near: Array[int] = []

	## The slab's offset above the floor's roll at plan point `p`.
	func offset(p: Vector2) -> float:
		var mid: Vector2 = (lo + hi) * 0.5
		return o0 + gx * (p.x - mid.x) + gz * (p.y - mid.y)

	## True when plan point `p` lies on or in the slab, within `EPS`.
	func holds(p: Vector2) -> bool:
		return p.x >= lo.x - EPS and p.x <= hi.x + EPS and p.y >= lo.y - EPS and p.y <= hi.y + EPS


## Makes the shape calls for `builder` (a `PlaceBuilder`, held as `Object`), with its `row_step` and
## `warp_reach` and the wear figures `wear`.
func _init(builder: Object, row_step: float, warp_reach: float, wear: PlaceWearKnobs) -> void:
	_builder_ref = weakref(builder)
	_row_step = row_step
	_warp_reach = warp_reach
	_wear = wear


## Returns what call `call_name` worked out (a stair: its `risers`, `goings`, `tilt_scale` and
## `worst_riser`; a paving: its `slabs`, `sunk`, `broken` and `patches`; a corner_dirt: its `line`,
## the top corners of its runs where the slope meets the shelf), or an empty dictionary.
func record(call_name: StringName) -> Dictionary:
	return _records.get(call_name, {})


# --- the stair -----------------------------------------------------------------------------------

## See `PlaceBuilder.stair`.
func stair(shader: StringName, stair_name: StringName, foot: Vector3, along: Vector3, rise: float, steps: int,
		going: float, width: float, against: Vector3, open_tucked: bool = false, ends_cut: bool = false,
		back_held: bool = false) -> int:
	var u_dir: Vector3 = Vector3(along.x, 0.0, along.z)
	var a_dir: Vector3 = Vector3(against.x, 0.0, against.z)
	if steps < 1 or rise <= 0.0 or going <= 0.0 or width <= 0.0 or u_dir.length() < EPS or a_dir.length() < EPS:
		_refuse("stair '%s' has no steps, rise, going, width or direction" % stair_name)
		return 0
	u_dir = u_dir.normalized()
	a_dir = a_dir.normalized()
	if absf(u_dir.dot(a_dir)) > 1e-3:
		_refuse("stair '%s': against %s is not across along %s" % [stair_name, against, along])
		return 0
	var w: PlaceWearKnobs = _wear
	var limit: float = w.riser_limit()
	var mean: float = rise / steps
	if mean + w.riser_spread > limit + EPS:
		_refuse("stair '%s': riser_spread %.3f m on a mean riser of %.3f m reaches %.3f m, over the %.3f m limit (min(step_height, agent_max_climb) %.3f m less riser_margin %.3f m)"
				% [stair_name, w.riser_spread, mean, mean + w.riser_spread, limit, w.climb_max, w.riser_margin])
		return 0
	if going < w.going_min - EPS:
		_refuse("stair '%s': going %.3f m is under going_min %.3f m" % [stair_name, going, w.going_min])
		return 0
	var rng: RandomNumberGenerator = _stream(stair_name)
	var f: Flight = Flight.new()
	f.n = steps
	f.half = width * 0.5
	f.band = w.lip_wear_band * f.half
	f.lip_depth = w.lip_wear_depth
	f.lip_back = w.lip_wear_back
	f.side_tan = 0.0 if open_tucked else tan(deg_to_rad(w.side_batter_deg))
	f.open_tuck = w.back_tuck if open_tucked else 0.0
	f.risers = _spread(rng, steps, mean, w.riser_spread)
	var goings: PackedFloat64Array = _spread(rng, steps, going, minf(w.going_spread, going - w.going_min))
	f.fronts.append(0.0)
	var height: float = 0.0
	for i: int in steps:
		f.fronts.append(f.fronts[i] + goings[i])
		height += f.risers[i]
		f.tops.append(height)
		f.tilt_u.append(deg_to_rad(rng.randf_range(-1.0, 1.0) * w.tread_tilt_max_deg))
		f.tilt_s.append(deg_to_rad(rng.randf_range(-1.0, 1.0) * w.tread_tilt_max_deg))
		f.dish.append(w.tread_dish * rng.randf_range(0.6, 1.0))
		f.lip.append(rng.randf_range(w.lip_share_min, 1.0))
		f.bat.append(tan(deg_to_rad(w.riser_batter_deg * rng.randf_range(0.7, 1.3))) * f.risers[i])
	f.tops[steps - 1] = rise
	for i: int in steps:
		f.short.append(0.0 if open_tucked else rng.randf() * w.tread_short_max)
	f.set_edge()
	# The drawn tilt and dish shrink together (ruling 9's `tilt_scale`) until every riser, drawn and
	# walked, is inside the limit and the drawn top fits its walked tread (ruling 17: never the walked).
	var tilt_max: float = deg_to_rad(w.proxy_tread_tilt_max_deg)
	f.set_walked(tilt_max)
	var worst: float = _worst_riser(f)
	var fit: Vector2 = _fit(f)
	for attempt: int in FIT_TRIES:
		if worst <= limit and _fits(fit):
			break
		f.scale *= FIT_STEP
		f.set_walked(tilt_max)
		worst = _worst_riser(f)
		fit = _fit(f)
	if worst > limit or not _fits(fit):
		f.scale = 0.0
		f.set_walked(tilt_max)
		worst = _worst_riser(f)
		fit = _fit(f)
	if worst > limit + EPS:
		_refuse("stair '%s': a riser of %.3f m is over the %.3f m limit; narrow riser_spread" % [stair_name, worst, limit])
		return 0
	if not _fits(fit):
		_refuse("stair '%s': a drawn tread lies %.3f m above or %.3f m below its walked tread, past proxy_above_max %.3f or proxy_below_max %.3f; narrow tread_dish"
				% [stair_name, fit.x, fit.y, w.proxy_above_max, w.proxy_below_max])
		return 0
	var walked_tilt: float = 0.0
	for i: int in steps:
		walked_tilt = maxf(walked_tilt, rad_to_deg(acos(Vector3(-f.gu[i], 1.0, -f.gs[i]).normalized().y)))
	_records[stair_name] = {"risers": f.risers, "goings": goings, "tilt_scale": f.scale, "worst_riser": worst,
			"walked_tilt_deg": walked_tilt, "fit_above": fit.x, "fit_below": fit.y, "short": f.short}
	# Held only on request (story 091 ruling 7): gate court's flights keep their signed look.
	_run = f.fronts[steps] if ends_cut else -1.0
	_run_foot = foot
	_run_frame = Basis(u_dir, Vector3.UP, a_dir)
	# Held across only on request too (story 044 ruling 12).
	_back = f.half + w.back_tuck if back_held else -1.0
	var made: int = _build_flight(shader, f, foot, u_dir, a_dir, rng)
	_heads.append([stair_name, int(_b.get(&"_call_number")), _head_points(f, foot, Basis(u_dir, Vector3.UP, a_dir))])
	_run = -1.0
	_back = -1.0
	return made


## One line for each flight with less than the agent height and `HEAD_SPARE` clear over a walked
## tread, among the collision faces of `triangles` other than its own (story 091): naming the flight,
## the clear height, where, and the call whose face stands over it. Read by `PlaceBuilder.check`, so
## the bake fails before the navigation bake's erosion drops the flight's mouth.
func head_room(triangles: Array[BuilderTriangle]) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var need: float = _wear.agent_height + HEAD_SPARE
	for row: Array in _heads:
		var points: PackedVector3Array = row[2]
		if points.is_empty():
			continue
		var bounds: Rect2 = Rect2(Vector2(points[0].x, points[0].z), Vector2.ZERO)
		var low: float = INF
		for p: Vector3 in points:
			bounds = bounds.expand(Vector2(p.x, p.z))
			low = minf(low, p.y)
		var over: Array[BuilderTriangle] = []
		for t: BuilderTriangle in triangles:
			if not t.solid or t.part >= 0 or t.is_sprite() or absf(t.facing().y) < 1e-3:
				continue
			if t.call_name == &"stair" and t.call_number == int(row[1]):
				continue
			var lo: Vector2 = Vector2(minf(t.a.x, minf(t.b.x, t.c.x)), minf(t.a.z, minf(t.b.z, t.c.z)))
			var hi: Vector2 = Vector2(maxf(t.a.x, maxf(t.b.x, t.c.x)), maxf(t.a.z, maxf(t.b.z, t.c.z)))
			if maxf(t.a.y, maxf(t.b.y, t.c.y)) > low and Rect2(lo, hi - lo).grow(EPS).intersects(bounds, true):
				over.append(t)
		var least: float = INF
		var at: Vector3 = Vector3.ZERO
		var by: String = ""
		for p: Vector3 in points:
			for t: BuilderTriangle in over:
				var y: float = _plan_height(t, Vector2(p.x, p.z))
				if is_nan(y) or y - p.y <= HEAD_OVER or y - p.y >= least:
					continue
				least = y - p.y
				at = p
				by = t.call_label()
		if least < need - EPS:
			lines.append("stair '%s': %.2f m clear over its walked tread at %s, under %s; a flight needs the agent height %.2f m and %.2f m more (%.2f m)"
					% [row[0], least, _b.call(&"point_text", at), by, _wear.agent_height, HEAD_SPARE, need])
	return lines


# The head-room samples on each walked tread: at its front, middle and back (`HEAD_INSET` in), across
# from the open line to the wall line (`HEAD_INSET` in) at most `HEAD_STEP` apart.
func _head_points(f: Flight, foot: Vector3, frame: Basis) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for i: int in f.n:
		for u: float in [f.fronts[i] + HEAD_INSET, f.uc[i], f.fronts[i + 1] - HEAD_INSET]:
			var s0: float = f.s_edge(u) + HEAD_INSET
			var s1: float = f.half - HEAD_INSET
			var count: int = maxi(1, ceili((s1 - s0) / HEAD_STEP))
			for k: int in count + 1:
				out.append(_walked_at(f, i, u, lerpf(s0, s1, float(k) / count), foot, frame))
	return out


# The height of `t` over plan point `q`, or NAN when `q` is outside it in plan.
static func _plan_height(t: BuilderTriangle, q: Vector2) -> float:
	var a: Vector2 = Vector2(t.a.x, t.a.z)
	var v0: Vector2 = Vector2(t.b.x, t.b.z) - a
	var v1: Vector2 = Vector2(t.c.x, t.c.z) - a
	var v2: Vector2 = q - a
	var d: float = v0.x * v1.y - v1.x * v0.y
	if absf(d) < 1e-12:
		return NAN
	var wb: float = (v2.x * v1.y - v1.x * v2.y) / d
	var wc: float = (v0.x * v2.y - v2.x * v0.y) / d
	if wb < -1e-6 or wc < -1e-6 or wb + wc > 1.0 + 1e-6:
		return NAN
	return t.a.y + (t.b.y - t.a.y) * wb + (t.c.y - t.a.y) * wc


# The most the drawn tread tops (dish in, lip and chips out) stand above (x) and lie below (y) their
# walked treads, sampled every `SAMPLE` over each tread at full length (a cut tread's top is the same
# plane, so the tilt scale, and with it the walked flight, does not move with `short`).
func _fit(f: Flight) -> Vector2:
	var most: Vector2 = Vector2.ZERO
	for i: int in f.n:
		var s: float = f.s_full(i)
		while s <= f.half + _wear.back_tuck + EPS:
			var u: float = f.front(i)
			while u <= f.fronts[i + 1] + EPS:
				var d: float = f.h(i, u, s) - f.walked(i, u, s)
				most = Vector2(maxf(most.x, d), maxf(most.y, -d))
				u += SAMPLE
			s += SAMPLE
	return most


func _fits(fit: Vector2) -> bool:
	return fit.x <= _wear.proxy_above_max + EPS and fit.y <= _wear.proxy_below_max + EPS


# Builds the flight's treads, risers, open side, end face and (when the row says so) its dirt.
func _build_flight(shader: StringName, f: Flight, foot: Vector3, u_dir: Vector3, a_dir: Vector3,
		rng: RandomNumberGenerator) -> int:
	var w: PlaceWearKnobs = _wear
	var frame: Basis = Basis(u_dir, Vector3.UP, a_dir)
	var strip: float = w.chip_depth / CHIP_STEEP
	var made: int = 0
	var s_lists: Array[PackedFloat64Array] = []
	var u_lists: Array[PackedFloat64Array] = []
	var chips: Array[PackedVector3Array] = []
	f.walk_cols = _walked_columns(f)
	for i: int in f.n:
		s_lists.append(_tread_columns(f, f.s_tread(i), strip))
		# The tread's `u` points (lip column, chip ends) are read at full length, so a cut tread keeps
		# them and the walked tread, which is split at them, does not move (story 088).
		var full: PackedFloat64Array = _tread_columns(f, f.s_full(i), strip)
		var start: float = f.front(i)
		var end: float = f.fronts[i + 1]
		var us: PackedFloat64Array = PackedFloat64Array([start, end])
		var lip_u: float = _lip_column(f, i, full, foot, frame)
		if lip_u < end - 0.05:
			us.append(lip_u)
		var steps_u: int = maxi(1, ceili((end - start) / _row_step))
		for k: int in steps_u:
			us.append(lerpf(start, end, float(k) / steps_u))
		var tread_chips: PackedVector3Array = PackedVector3Array()
		var chip_end: float = _chip_end_max(f, i, full[0], foot, frame)
		var at: float = lip_u + 0.02
		while at < end - 0.05:
			var length: float = rng.randf_range(w.chip_length_min, w.chip_length_max)
			var stop: float = minf(at + length, end - 0.03)
			# Drawn short of the riser above; the stream and the next chip's start are as before.
			var drawn_stop: float = minf(stop, chip_end)
			if f.open_tuck <= 0.0 and rng.randf() < w.chip_share and drawn_stop - at > 3.0 * CHIP_END:
				tread_chips.append(Vector3(at, drawn_stop, w.chip_depth))
				us.append_array(PackedFloat64Array([at, at + CHIP_END, drawn_stop - CHIP_END, drawn_stop]))
			at = stop + rng.randf_range(0.02, 0.1)
		chips.append(tread_chips)
		u_lists.append(_tidy(us, start, end))
	# One row count for every open-side strip and the end face (story 087 ruling 40 (d)): neighbours
	# share a column, and split at the same shares they share its vertices, with no T-junction.
	var rows: int = 1
	for i: int in f.n:
		for t: Vector3 in _side_tops(f, i, s_lists, u_lists[i], chips[i]):
			rows = maxi(rows, ceili((t.y + STAIR_SINK) / _row_step))
	for s: float in s_lists[f.n - 1]:
		rows = maxi(rows, ceili((f.h(f.n - 1, f.fronts[f.n], s) + STAIR_SINK) / _row_step))
	for i: int in f.n:
		made += _tread(shader, f, i, s_lists[i], u_lists[i], chips[i], foot, frame)
		made += _riser(shader, f, i, s_lists, foot, frame)
		made += _side(shader, f, i, s_lists, u_lists[i], chips[i], foot, frame, rows)
	made += _end_face(shader, f, s_lists[f.n - 1], foot, frame, rows)
	made += _walked_flight(f, s_lists, u_lists, foot, frame)
	if w.stair_dirt > 0.0:
		var ground: StringName = _b.get(&"_ground")
		for i: int in f.n:
			var wall_line: PackedVector3Array = PackedVector3Array()
			for u: float in [f.front(i) + f.lip_back, f.fronts[i + 1] - 0.05]:
				wall_line.append(_at(foot, frame, u, f.h(i, u, f.half), f.half))
			made += _dirt(shader, rng, wall_line, -a_dir, maxf(w.back_tuck - DIRT_WALL_SHORT, DIRT_RISER_INSET))
		_b.set(&"_ground", ground)
	return made


# A tread's columns across, from its open edge `s0`: the edge, the chip strip `strip` in from it, the
# walking band's edges and middle, the wall line, the tuck, and rows of at most `row_step` between.
func _tread_columns(f: Flight, s0: float, strip: float) -> PackedFloat64Array:
	var ss: PackedFloat64Array = PackedFloat64Array([s0, s0 + strip, -f.band, -f.band * 0.5, 0.0, f.band * 0.5,
			f.band, f.half, f.half + _wear.back_tuck])
	var count: int = maxi(1, ceili((f.half - s0) / _row_step))
	for k: int in count:
		ss.append(lerpf(s0 + strip, f.half, float(k) / count))
	return _tidy(ss, s0, f.half + _wear.back_tuck)


# Tread `i`'s top: a grid on its `s` and `u` lists, the front column worn down by the lip and the open
# column lowered where chipped.
func _tread(shader: StringName, f: Flight, i: int, ss: PackedFloat64Array, us: PackedFloat64Array,
		chips: PackedVector3Array, foot: Vector3, frame: Basis) -> int:
	var made: int = 0
	var back: int = us.size() - 1
	for a: int in us.size() - 1:
		for k: int in ss.size() - 1:
			var p0: Vector3 = _tread_point(f, i, us[a], ss[k], a == 0, k == 0, chips, foot, frame)
			var p1: Vector3 = _tread_point(f, i, us[a + 1], ss[k], false, k == 0, chips, foot, frame)
			var p2: Vector3 = _tread_point(f, i, us[a + 1], ss[k + 1], false, false, chips, foot, frame)
			var p3: Vector3 = _tread_point(f, i, us[a], ss[k + 1], a == 0, false, chips, foot, frame)
			if a + 1 == back:
				p1 = _clip_back(f, i, p1, ss[k], foot, frame)
				p2 = _clip_back(f, i, p2, ss[k + 1], foot, frame)
			made += _quad(shader, p0, p1, p2, p3, Vector3.UP)
	return made


# Tread `i`'s lip column along the run (story 087 ruling 49 (a)): the dish's back, at most `lip_back`
# from the drawn nosing (`front(i)`, the batter in front of it) measured in the world's plan, line
# wander and all. The wander stretches a run by up to its slope, so the column is drawn in by the most
# it stretches over the tread's `ss`, and the hollow the lip makes stays inside `lip_back` (under
# `proxy_hollow_width_max`) at any wander. Measured from the walked nosing (`fronts[i]`) the dish would
# lose the batter's width and its faces pass `wear_slope_max_deg`, so the drawn nosing is the start.
func _lip_column(f: Flight, i: int, ss: PackedFloat64Array, foot: Vector3, frame: Basis) -> float:
	var u0: float = f.front(i)
	var nominal: float = u0 + f.lip_back
	var lip_u: float = nominal
	for s: float in ss:
		var nosing: Vector3 = _at(foot, frame, u0, 0.0, s)
		var u: float = nominal
		for step: int in LIP_FIT_STEPS:
			var back: Vector3 = _at(foot, frame, u, 0.0, s)
			var across: float = Vector2(back.x - nosing.x, back.z - nosing.z).length()
			if across <= f.lip_back + EPS:
				break
			u = u0 + (u - u0) * f.lip_back / across
		lip_u = minf(lip_u, u)
	return maxf(lip_u, f.front(i) + LIP_COLUMN_MIN)


# The furthest along the run a chip on tread `i`'s open edge (at `s`) may end (story 087 ruling 55).
# A chip's back facet faces down the flight, as the riser above does; within proxy fit's reach of that
# riser, and standing above the walked tread's back edge (where the drawn top stands over the walked
# one, inside `proxy_above_max`), it is read as the riser's drawn face, in front of it (kept seed 1 at
# `lip_wear_band` 0.4: 0.059 m). So the chip ends at least `proxy_face_back_max` + `CHIP_BACK_GAP` short
# of the walked riser's foot line in the world's plan, line wander and all. The top tread has no riser
# above and keeps the old end.
func _chip_end_max(f: Flight, i: int, s: float, foot: Vector3, frame: Basis) -> float:
	var end: float = f.fronts[i + 1]
	if i >= f.n - 1:
		return end - 0.03
	var clear: float = _wear.proxy_face_back_max + CHIP_BACK_GAP
	var riser: Vector3 = _at(foot, frame, end, 0.0, s)
	var u: float = end - clear
	for step: int in LIP_FIT_STEPS:
		var p: Vector3 = _at(foot, frame, u, 0.0, s)
		var across: float = Vector2(riser.x - p.x, riser.z - p.z).length()
		if across >= clear - EPS:
			break
		u = end - (end - u) * clear / maxf(across, EPS)
	return minf(u, end - 0.03)


# Drawn point `p` on tread `i`'s back edge at `s`, put in plan on tread `i`'s walked back edge, the
# chord between its walked columns either side of `s`. Ruling 31: the line wander carried kept seed 3's
# back-edge corner past it, over the walked tread above. Ruling 49 (a): the same corner is the drawn
# riser above's foot, and where the wander's curve bows down the run from the chord it stood in
# front of the walked riser (kept seeds 1 and 3, 0.006 m), so the corner is put on the chord from
# either side. The top tread's is put on the walked far end's top line, the same chord, so the drawn
# far end (`_end_face`) stands on the walked one (ruling 49 (a): kept seed 3, 0.006 m in front).
func _clip_back(f: Flight, i: int, p: Vector3, s: float, foot: Vector3, frame: Basis) -> Vector3:
	if i < 0 or i >= f.n or f.walk_cols.size() != f.n:
		return p
	var u: float = f.fronts[i + 1]
	var ss: PackedFloat64Array = PackedFloat64Array([f.s_edge(u)])
	ss.append_array(f.walk_cols[i])
	var k: int = clampi(ss.bsearch(s) - 1, 0, ss.size() - 2)
	var a: Vector3 = _at(foot, frame, u, 0.0, ss[k])
	var b: Vector3 = _at(foot, frame, u, 0.0, ss[k + 1])
	var out: Vector3 = Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
	var past: float = Vector3(p.x - a.x, 0.0, p.z - a.z).dot(out)
	return p - out * past


func _tread_point(f: Flight, i: int, u: float, s: float, nosing: bool, open: bool, chips: PackedVector3Array,
		foot: Vector3, frame: Basis) -> Vector3:
	var y: float = f.h(i, u, s)
	if nosing:
		y -= f.lip_at(i, s)
	if open:
		y -= _chip_drop(chips, u)
	return _at(foot, frame, u, y, s)


static func _chip_drop(chips: PackedVector3Array, u: float) -> float:
	for chip: Vector3 in chips:
		if u >= chip.x + CHIP_END - EPS and u <= chip.y - CHIP_END + EPS:
			return chip.z
	return 0.0


# Riser `i`: from tread `i - 1`'s back edge (the sunk foot for the first) up to tread `i`'s worn
# front, zipped by `s` between the two edges' own columns (tread `i - 1`'s below, tread `i`'s above),
# so it shares every vertex of both and leaves no T-junction (story 087 ruling 40 (d)); its open end
# meets the open side.
func _riser(shader: StringName, f: Flight, i: int, s_lists: Array[PackedFloat64Array], foot: Vector3,
		frame: Basis) -> int:
	var ss: PackedFloat64Array = s_lists[i]
	# The first riser's sunk foot keeps the full-length tread's columns (story 088): at the cut ones its
	# chords, bent by the line wander, stood 0.005 m in front of the walked riser's foot (seed 1).
	var low_ss: PackedFloat64Array = s_lists[i - 1] if i > 0 else _tread_columns(f, f.s_full(0), _wear.chip_depth / CHIP_STEEP)
	if i == 0:
		low_ss[0] = f.s_open(-STAIR_SINK)
	var u0: float = f.fronts[i]
	var low: PackedVector3Array = PackedVector3Array()
	for s: float in low_ss:
		var y_low: float = f.h(i - 1, u0, s) if i > 0 else -STAIR_SINK
		low.append(_clip_back(f, i - 1, _at(foot, frame, u0, y_low, s), s, foot, frame))
	var high: PackedVector3Array = PackedVector3Array()
	for s: float in ss:
		high.append(_at(foot, frame, f.front(i), f.h(i, f.front(i), s) - f.lip_at(i, s), s))
	var made: int = 0
	var a: int = 0
	var b: int = 0
	while a < ss.size() - 1 or b < low_ss.size() - 1:
		var take_high: bool = b >= low_ss.size() - 1 or (a < ss.size() - 1 and ss[a + 1] <= low_ss[b + 1])
		var c: Vector3 = high[a + 1] if take_high else low[b + 1]
		made += _tri(shader, high[a], c, low[b], -frame.x)
		if take_high:
			a += 1
		else:
			b += 1
	return made


# Tread `i`'s strip of the open side, from the sunk foot up to the riser's foot and the tread's open
# edge, in the flight's `rows` (each about `row_step` or less); it leans toward the wall with the
# side's batter. Its first column is the strip below's last, split at the same shares.
# Below its top row each column stands on `Flight.s_loft` (story 088 ruling 2), so a cut tread's
# step from its neighbour folds only in the top row, under the riser's open end.
func _side(shader: StringName, f: Flight, i: int, s_lists: Array[PackedFloat64Array], us: PackedFloat64Array,
		chips: PackedVector3Array, foot: Vector3, frame: Basis, rows: int) -> int:
	var tops: Array[Vector3] = _side_tops(f, i, s_lists, us, chips)
	var bottom_s: float = f.s_open(-STAIR_SINK)
	var made: int = 0
	# The first column's top is tread i - 1's clipped back corner and the last column's tread i's: each
	# column leans to its own.
	var corner: Vector3 = _at(foot, frame, tops[0].x, tops[0].y, tops[0].z)
	var lean: Vector3 = _clip_back(f, i - 1, corner, tops[0].z, foot, frame) - corner
	var last: int = tops.size() - 1
	var back_corner: Vector3 = _at(foot, frame, tops[last].x, tops[last].y, tops[last].z)
	var back_lean: Vector3 = _clip_back(f, i, back_corner, tops[last].z, foot, frame) - back_corner
	for a: int in tops.size() - 1:
		for r: int in rows:
			var c: Array[Vector3] = []
			for pair: Vector2i in [Vector2i(a, r), Vector2i(a + 1, r), Vector2i(a + 1, r + 1), Vector2i(a, r + 1)]:
				var t: Vector3 = tops[pair.x]
				var share: float = float(pair.y) / rows
				# Below the top row the side stands on the lofted surface (ruling 2). The top row is the
				# treads' own cut edges, and the last strip's last column is the far end's open column,
				# which runs straight from the sunk foot to the top tread's back corner.
				var y: float = lerpf(-STAIR_SINK, t.y, share)
				var s: float = f.s_loft(t.x, y)
				if pair.y == rows or (i == f.n - 1 and pair.x == last):
					s = lerpf(bottom_s, t.z, share)
				var here: Vector3 = _at(foot, frame, t.x, y, s)
				if pair.x == 0:
					here += lean * share
				elif pair.x == last:
					here += back_lean * share
				c.append(here)
			made += _quad(shader, c[0], c[1], c[2], c[3], -frame.z)
	return made


# The tops of tread `i`'s open-side strip, in the flight's frame (`u`, height, `s`): tread `i - 1`'s
# back corner (the sunk foot for the first), then tread `i`'s open edge at each of `us`.
func _side_tops(f: Flight, i: int, s_lists: Array[PackedFloat64Array], us: PackedFloat64Array,
		chips: PackedVector3Array) -> Array[Vector3]:
	var tops: Array[Vector3] = []
	var below_open: float = s_lists[i - 1][0] if i > 0 else f.s_open(-STAIR_SINK)
	tops.append(Vector3(f.fronts[i], f.h(i - 1, f.fronts[i], below_open) if i > 0 else -STAIR_SINK, below_open))
	var s0: float = s_lists[i][0]
	for a: int in us.size():
		var y: float = f.h(i, us[a], s0) - (f.lip_at(i, s0) if a == 0 else 0.0) - _chip_drop(chips, us[a])
		tops.append(Vector3(us[a], y, s0))
	return tops


# The flight's far end: from the sunk foot up to the top tread's back edge, in the flight's `rows`
# (its open column is the last open-side strip's last).
func _end_face(shader: StringName, f: Flight, ss: PackedFloat64Array, foot: Vector3, frame: Basis, rows: int) -> int:
	var u: float = f.fronts[f.n]
	var made: int = 0
	# Each column's top stands on the walked far end's chord (`_clip_back` of its top corner, the top
	# tread's back corner): the open column leans to it as the side strip does. The other columns'
	# lower corners are put on the walked far end itself at their own height (ruling 53: its open bay
	# runs on a longer chord below the top than the top tread's back edge, and at `lip_wear_band` 0.4 a
	# column moved whole by its top's lean stood 0.0055 m in front of it on seed 2).
	var walked_end: Array[PackedVector3Array] = _walked_end_quads(f, foot, frame)
	var leans: Array[Vector3] = []
	for s: float in ss:
		var corner: Vector3 = _at(foot, frame, u, f.h(f.n - 1, u, s), s)
		leans.append(_clip_back(f, f.n - 1, corner, s, foot, frame) - corner)
	for k: int in ss.size() - 1:
		for r: int in rows:
			var c: Array[Vector3] = []
			for pair: Vector2i in [Vector2i(k, r), Vector2i(k + 1, r), Vector2i(k + 1, r + 1), Vector2i(k, r + 1)]:
				var s: float = ss[pair.x]
				var top: float = f.h(f.n - 1, u, s)
				var share: float = float(pair.y) / rows
				var s_here: float = lerpf(f.s_open(-STAIR_SINK), s, share) if pair.x == 0 else s
				var here: Vector3 = _at(foot, frame, u, lerpf(-STAIR_SINK, top, share), s_here)
				if pair.x == 0:
					here += leans[0] * share
				elif pair.y == rows:
					here += leans[pair.x]
				else:
					here = _onto_walked_end(here, leans[pair.x], walked_end, frame)
				c.append(here)
			made += _quad(shader, c[0], c[1], c[2], c[3], frame.x)
	return made


# The walked far end's quads, each four corners in `walked_quad`'s order (split on its first and third):
# from the sunk foot line up to the top tread's walked back edge, one a walked column of the top tread,
# the first from the open side's foot up to the walked open line.
func _walked_end_quads(f: Flight, foot: Vector3, frame: Basis) -> Array[PackedVector3Array]:
	var sink_s: float = f.s_open(-STAIR_SINK) - SIDE_LEAD
	var u_end: float = f.fronts[f.n]
	var ends: PackedFloat64Array = _walked_columns(f)[f.n - 1]
	var quads: Array[PackedVector3Array] = []
	for k: int in ends.size():
		var s_lo: float = sink_s if k == 0 else ends[k - 1]
		quads.append(PackedVector3Array([_at(foot, frame, u_end, -STAIR_SINK, s_lo), _at(foot, frame, u_end, -STAIR_SINK, ends[k]),
				_walked_col(f, f.n - 1, u_end, k + 1, ends, foot, frame), _walked_col(f, f.n - 1, u_end, k, ends, foot, frame)]))
	return quads


# Drawn far-end corner `p` moved along the run onto the walked far end `quads` at its own height,
# from either side; `p` moved by `lean` when its line meets none within `END_LOOK`.
static func _onto_walked_end(p: Vector3, lean: Vector3, quads: Array[PackedVector3Array], frame: Basis) -> Vector3:
	var along: Vector3 = Vector3(frame.x.x, 0.0, frame.x.z).normalized()
	var from: Vector3 = p + along * END_LOOK
	var best: Variant = null
	for q: PackedVector3Array in quads:
		for tri: Array in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
			var hit: Variant = Geometry3D.ray_intersects_triangle(from, -along, tri[0], tri[1], tri[2])
			if hit == null or (hit as Vector3).distance_to(p) > END_LOOK:
				continue
			if best == null or (hit as Vector3).distance_to(p) < (best as Vector3).distance_to(p):
				best = hit
	return p + lean if best == null else best


# The walked flight (rulings 17 and 31): story 017's box flight with small tilts. A plane a tread on
# the drawn tread's own `u` points from the riser's foot line to its back (chips and lip left out),
# its open column on the flight's one straight open line and its others the flight's shared columns
# inside that line; a plumb riser on each drawn riser's foot line from the walked tread below to the
# one above; the open side from the sunk foot up to the open line; and the far end. All walked only.
func _walked_flight(f: Flight, s_lists: Array[PackedFloat64Array], u_lists: Array[PackedFloat64Array],
		foot: Vector3, frame: Basis) -> int:
	var made: int = 0
	var sink_s: float = f.s_open(-STAIR_SINK) - SIDE_LEAD
	var lists: Array[PackedFloat64Array] = _walked_columns(f)
	for i: int in f.n:
		var cols: PackedFloat64Array = lists[i]
		var m: int = cols.size()
		# The drawn tread's `u` points, its first (the riser's batter, a sliver) moved to the foot line.
		var with_foot: PackedFloat64Array = u_lists[i].slice(1)
		with_foot.append(f.fronts[i])
		var us: PackedFloat64Array = _tidy(with_foot, f.fronts[i], f.fronts[i + 1])
		var u0: float = f.fronts[i]
		for a: int in us.size() - 1:
			for k: int in m:
				made += _walked_quad(_walked_col(f, i, us[a], k, cols, foot, frame), _walked_col(f, i, us[a + 1], k, cols, foot, frame),
						_walked_col(f, i, us[a + 1], k + 1, cols, foot, frame), _walked_col(f, i, us[a], k + 1, cols, foot, frame), Vector3.UP)
		# The riser: tread i's front edge over tread i - 1's back edge (whose columns are tread i's and
		# a few more), zipped by `s`; the first from the sunk foot, its open end down to the side's foot.
		var top: PackedVector3Array = PackedVector3Array()
		var top_s: PackedFloat64Array = PackedFloat64Array()
		for k: int in m + 1:
			top.append(_walked_col(f, i, u0, k, cols, foot, frame))
			top_s.append(f.s_edge(u0) if k == 0 else cols[k - 1])
		var bottom: PackedVector3Array = PackedVector3Array()
		var low_s: PackedFloat64Array = PackedFloat64Array()
		if i > 0:
			for k: int in lists[i - 1].size() + 1:
				bottom.append(_walked_col(f, i - 1, u0, k, lists[i - 1], foot, frame))
				low_s.append(f.s_edge(u0) if k == 0 else lists[i - 1][k - 1])
		else:
			low_s.append(sink_s)
			low_s.append_array(top_s)
			for s: float in low_s:
				bottom.append(_at(foot, frame, u0, -STAIR_SINK, s))
		made += _walked_zip(top, top_s, bottom, low_s, -frame.x)
		# The open side under this tread, from the sunk foot line up to the open line.
		var side_foot: Array[Vector3] = []
		for u: float in us:
			side_foot.append(_at(foot, frame, u, -STAIR_SINK, sink_s))
		for a: int in us.size() - 1:
			var high_a: Vector3 = _walked_col(f, i, us[a], 0, cols, foot, frame)
			var high_b: Vector3 = _walked_col(f, i, us[a + 1], 0, cols, foot, frame)
			if a == 0 and i > 0:
				# Tread i - 1's open corner lies on this strip's first edge: the strip is split there,
				# so the side shares that edge with tread i - 1's side and the riser.
				made += _walked_tri(side_foot[0], side_foot[1], bottom[0], -frame.z)
				made += _walked_tri(bottom[0], side_foot[1], high_b, -frame.z)
				made += _walked_tri(bottom[0], high_b, high_a, -frame.z)
			else:
				made += _walked_quad(side_foot[a], side_foot[a + 1], high_b, high_a, -frame.z)
	# The far end, from the sunk foot up to the top tread's back edge.
	for q: PackedVector3Array in _walked_end_quads(f, foot, frame):
		made += _walked_quad(q[0], q[1], q[2], q[3], frame.x)
	return made


# Each walked tread's columns past its open line (the walking band's edges, the wall line, the tuck,
# and rows of `row_step` across the whole width): a column is a tread's when it lies inside the open
# line all along that tread, so tread i - 1's columns are tread i's and at most a few more, and every
# riser's triangles keep two corners at one `s`.
func _walked_columns(f: Flight) -> Array[PackedFloat64Array]:
	var grid: PackedFloat64Array = PackedFloat64Array([-f.band, -f.band * 0.5, 0.0, f.band * 0.5, f.band, f.half,
			f.half + _wear.back_tuck])
	var count: int = maxi(1, ceili(2.0 * f.half / _row_step))
	for k: int in count + 1:
		grid.append(lerpf(-f.half, f.half, float(k) / count))
	grid = _tidy(grid, f.s_edge(f.fronts[0]), f.half + _wear.back_tuck)
	var out: Array[PackedFloat64Array] = []
	for i: int in f.n:
		var cols: PackedFloat64Array = PackedFloat64Array()
		for g: float in grid:
			if g > f.s_edge(f.fronts[i + 1]) + 0.005:
				cols.append(g)
		out.append(cols)
	return out


# Tread `i`'s walked corner at `u` on column `k`: column 0 is the open line, column k the shared
# column k - 1.
func _walked_col(f: Flight, i: int, u: float, k: int, cols: PackedFloat64Array, foot: Vector3, frame: Basis) -> Vector3:
	return _walked_at(f, i, u, f.s_edge(u) if k == 0 else cols[k - 1], foot, frame)


# A walked tread's corner: the drawn plan point (line wander and all), its height read from the
# walked plane at where the point now stands, so each walked tread is one plane in the world.
func _walked_at(f: Flight, i: int, u: float, s: float, foot: Vector3, frame: Basis) -> Vector3:
	var p: Vector3 = _at(foot, frame, u, 0.0, s)
	var local: Vector3 = p - foot
	return p + Vector3.UP * f.walked(i, local.dot(frame.x), local.dot(frame.z))


# Walked triangles between two polylines across the flight, `top` at `top_s` and `bottom` at
# `bottom_s` (each rising), zipped by `s`; front faces `toward`.
func _walked_zip(top: PackedVector3Array, top_s: PackedFloat64Array, bottom: PackedVector3Array,
		bottom_s: PackedFloat64Array, toward: Vector3) -> int:
	var a: int = 0
	var b: int = 0
	var made: int = 0
	while a < top.size() - 1 or b < bottom.size() - 1:
		var take_top: bool = b >= bottom.size() - 1 or (a < top.size() - 1 and top_s[a + 1] <= bottom_s[b + 1])
		if take_top:
			made += _walked_tri(top[a], top[a + 1], bottom[b], toward)
			a += 1
		else:
			made += _walked_tri(top[a], bottom[b + 1], bottom[b], toward)
			b += 1
	return made


# The largest step from one tread to the next, read within `FIT_REACH` either side of each riser
# line across the full width (the first from the floor), tilt, dish and all; the lip only lowers.
func _worst_riser(f: Flight) -> float:
	var worst: float = 0.0
	for i: int in f.n:
		var s: float = f.s_full(i)
		while s <= f.half + EPS:
			var high: float = -INF
			var u: float = f.front(i)
			while u <= minf(f.front(i) + FIT_REACH, f.fronts[i + 1]) + EPS:
				high = maxf(high, f.h(i, u, s))
				u += SAMPLE
			var low: float = INF
			if i == 0:
				low = 0.0
			else:
				u = maxf(f.fronts[i] - FIT_REACH, f.front(i - 1))
				while u <= f.fronts[i] + EPS:
					low = minf(low, f.h(i - 1, u, s))
					u += SAMPLE
			worst = maxf(worst, high - low)
			worst = maxf(worst, f.walked(i, f.fronts[i], s) - f.walked(i - 1, f.fronts[i], s))
			s += SAMPLE
	return worst


# --- the paving ----------------------------------------------------------------------------------

## See `PlaceBuilder.paving`.
func paving(shader: StringName, paving_name: StringName, areas: Array[Rect2], holes: Array[Rect2],
		contacts: Array[Rect2], y0: float) -> int:
	if areas.is_empty():
		_refuse("paving '%s' has no area" % paving_name)
		return 0
	var w: PlaceWearKnobs = _wear
	var rng: RandomNumberGenerator = _stream(paving_name)
	var bound: Rect2 = areas[0]
	for area: Rect2 in areas:
		bound = bound.merge(area)
	# Course lines and slab cuts keep `STAGGER` from every hole's edges, so no sliver is cut off by one.
	var hole_zs: PackedFloat64Array = PackedFloat64Array()
	for hole: Rect2 in holes:
		hole_zs.append_array(PackedFloat64Array([hole.position.y, hole.end.y]))
	var zs: PackedFloat64Array = PackedFloat64Array([bound.position.y])
	var last: float = -1.0
	while zs[zs.size() - 1] < bound.end.y - EPS:
		var size: float = _fresh(rng, w.course_min, w.course_max, last)
		for attempt: int in 8:
			if not _near_any(hole_zs, zs[zs.size() - 1] + size, STAGGER):
				break
			size = _fresh(rng, w.course_min, w.course_max, last)
		var z1: float = zs[zs.size() - 1] + size
		if bound.end.y - z1 < w.course_min:
			z1 = bound.end.y
		zs.append(z1)
		last = size
	var slabs: Array[Slab] = []
	var by_course: Array[PackedInt32Array] = []
	var below: PackedFloat64Array = PackedFloat64Array()
	var counts: Dictionary = {"sunk": 0, "broken": 0, "patches": 0, "settle_shrunk": 0}
	for c: int in zs.size() - 1:
		by_course.append(PackedInt32Array())
		var avoid: PackedFloat64Array = below.duplicate()
		for hole: Rect2 in holes:
			if hole.position.y < zs[c + 1] and hole.end.y > zs[c]:
				avoid.append_array(PackedFloat64Array([hole.position.x, hole.end.x]))
		var cuts: PackedFloat64Array = PackedFloat64Array([bound.position.x])
		var last_length: float = -1.0
		while cuts[cuts.size() - 1] < bound.end.x - EPS:
			var length: float = _fresh(rng, w.slab_min, w.slab_max, last_length)
			for attempt: int in 8:
				if not _near_any(avoid, cuts[cuts.size() - 1] + length, STAGGER):
					break
				length = _fresh(rng, w.slab_min, w.slab_max, last_length)
			var x1: float = cuts[cuts.size() - 1] + length
			if bound.end.x - x1 < w.slab_min:
				x1 = bound.end.x
			cuts.append(x1)
			last_length = length
		for k: int in cuts.size() - 1:
			_lay_slab(rng, Vector2(cuts[k], zs[c]), Vector2(cuts[k + 1], zs[c + 1]), c, areas, holes, slabs,
					by_course, counts)
		below = cuts
	for i: int in slabs.size():
		var s: Slab = slabs[i]
		for c: int in range(maxi(0, s.course - 1), mini(by_course.size(), s.course + 2)):
			for j: int in by_course[c]:
				if j != i and s.lo.x <= slabs[j].hi.x + EPS and slabs[j].lo.x <= s.hi.x + EPS \
						and s.lo.y <= slabs[j].hi.y + EPS and slabs[j].lo.y <= s.hi.y + EPS:
					s.near.append(j)
	var made: int = 0
	_holes = holes
	_areas = areas
	_lay_floor(bound, areas, holes, contacts, y0)
	for i: int in slabs.size():
		made += _slab(shader, slabs, i, contacts, y0)
	var first: int = (_b.call(&"triangles") as Array).size()
	made += _walked_floor(areas, holes)
	_refuse_steep(paving_name, first)
	_holes = []
	_areas = []
	_floor_xs = PackedFloat64Array()
	_floor_zs = PackedFloat64Array()
	_floor_ys = []
	_records[paving_name] = {"slabs": slabs.size(), "sunk": counts["sunk"], "broken": counts["broken"],
			"patches": counts["patches"], "settle_shrunk": counts["settle_shrunk"],
			"sunk_depth": minf(w.sunk_depth, w.proxy_below_max)}
	return made


# Adds the slab `lo` to `hi` of course `c`, settled, sunk, broken or patched by chance, cut where a
# hole's or an area's edge crosses it; pieces outside every area or inside a hole are left out.
func _lay_slab(rng: RandomNumberGenerator, lo: Vector2, hi: Vector2, c: int, areas: Array[Rect2],
		holes: Array[Rect2], slabs: Array[Slab], by_course: Array[PackedInt32Array], counts: Dictionary) -> void:
	var w: PlaceWearKnobs = _wear
	var pieces: Array[Rect2] = [Rect2(lo, hi - lo)]
	var kinds: PackedInt32Array = PackedInt32Array([0])
	if rng.randf() < w.broken_share:
		if rng.randf() < w.patch_share:
			kinds[0] = 2
			counts["patches"] += 1
		elif hi.x - lo.x >= 0.5:
			var least: float = minf(0.25, (hi.x - lo.x) * 0.5) / (hi.x - lo.x)
			var split: float = lerpf(lo.x, hi.x, clampf(rng.randf_range(0.35, 0.65), least, 1.0 - least))
			pieces = [Rect2(lo, Vector2(split - lo.x, hi.y - lo.y)), Rect2(Vector2(split, lo.y), Vector2(hi.x - split, hi.y - lo.y))]
			kinds = PackedInt32Array([1, 1])
			counts["broken"] += 1
	var sunk: float = 0.0
	if kinds[0] == 0 and rng.randf() < w.sunk_share:
		sunk = minf(w.sunk_depth, w.proxy_below_max) * rng.randf_range(0.6, 1.0)
		counts["sunk"] += 1
	var lip: float = w.slab_lip_max * 0.5
	for p: int in pieces.size():
		var o0: float = rng.randf_range(-w.slab_settle, w.slab_settle)
		var tilt: float = tan(deg_to_rad(w.slab_tilt_max_deg))
		var gx: float = rng.randf_range(-tilt, tilt)
		var gz: float = rng.randf_range(-tilt, tilt)
		if kinds[p] == 1:
			o0 += rng.randf_range(-w.broken_offset, w.broken_offset)
		var rect: Rect2 = pieces[p]
		o0 = clampf(o0, -lip, lip)
		var room: float = lip - absf(o0)
		var reach: float = absf(gx) * rect.size.x * 0.5 + absf(gz) * rect.size.y * 0.5
		if reach > room:
			var shrink: float = room / reach if reach > 0.0 else 0.0
			gx *= shrink
			gz *= shrink
		# The fit to the walked roll (ruling 31): settle and tilt shrink until every drawn top lies
		# within `proxy_above_max` above and `proxy_below_max` below it, a sunk middle counted.
		var shrunk: bool = false
		for attempt: int in FIT_TRIES:
			if _settle_fits(o0, gx, gz, rect.size, sunk):
				break
			o0 *= FIT_STEP
			gx *= FIT_STEP
			gz *= FIT_STEP
			shrunk = true
		if not _settle_fits(o0, gx, gz, rect.size, sunk):
			o0 = 0.0
			gx = 0.0
			gz = 0.0
		if kinds[p] == 2:
			o0 = minf(minf(w.patch_proud, lip), w.proxy_above_max)
			gx = 0.0
			gz = 0.0
		elif shrunk:
			counts["settle_shrunk"] += 1
		for piece: Rect2 in _cut(rect, areas, holes):
			var slab: Slab = Slab.new()
			slab.lo = piece.position
			slab.hi = piece.end
			slab.course = c
			slab.o0 = o0
			slab.gx = gx
			slab.gz = gz
			slab.sunk = sunk
			by_course[c].append(slabs.size())
			slabs.append(slab)


# True when a slab of plan `size` settled by `o0` with slopes `gx` and `gz`, and sunk by `sunk` in its
# middle, lies everywhere within `proxy_above_max` above and `proxy_below_max` below the walked roll.
func _settle_fits(o0: float, gx: float, gz: float, size: Vector2, sunk: float) -> bool:
	var reach: float = absf(gx) * size.x * 0.5 + absf(gz) * size.y * 0.5
	return o0 + reach <= _wear.proxy_above_max + EPS * 0.1 and o0 - reach - sunk >= -_wear.proxy_below_max - EPS * 0.1


# `rect` cut at every hole's and area's edge inside it, keeping the pieces whose middle is in an area
# and in no hole.
static func _cut(rect: Rect2, areas: Array[Rect2], holes: Array[Rect2]) -> Array[Rect2]:
	var xs: PackedFloat64Array = PackedFloat64Array([rect.position.x, rect.end.x])
	var zs: PackedFloat64Array = PackedFloat64Array([rect.position.y, rect.end.y])
	for edge: Rect2 in areas + holes:
		if not edge.intersects(rect):
			continue
		for x: float in [edge.position.x, edge.end.x]:
			if x > rect.position.x + 0.01 and x < rect.end.x - 0.01:
				xs.append(x)
		for z: float in [edge.position.y, edge.end.y]:
			if z > rect.position.y + 0.01 and z < rect.end.y - 0.01:
				zs.append(z)
	xs.sort()
	zs.sort()
	var out: Array[Rect2] = []
	for i: int in xs.size() - 1:
		for k: int in zs.size() - 1:
			var mid: Vector2 = Vector2((xs[i] + xs[i + 1]) * 0.5, (zs[k] + zs[k + 1]) * 0.5)
			var kept: bool = false
			for area: Rect2 in areas:
				kept = kept or area.has_point(mid)
			for hole: Rect2 in holes:
				kept = kept and not hole.has_point(mid)
			if kept:
				out.append(Rect2(xs[i], zs[k], xs[i + 1] - xs[i], zs[k + 1] - zs[k]))
	return out


# Slab `i`: its top (squares of at most `SLAB_CELL`, a sunk slab's middle lowered) inset from each
# edge by a bevel down to the joint line, the line's height shared with the slabs beside it (the
# lower top less `joint_depth`), and each bevel wide enough to stay under `wear_slope_max_deg`.
func _slab(shader: StringName, slabs: Array[Slab], i: int, contacts: Array[Rect2], y0: float) -> int:
	var w: PlaceWearKnobs = _wear
	var s: Slab = slabs[i]
	var size: Vector2 = s.hi - s.lo
	var gentle: float = tan(deg_to_rad(w.wear_slope_max_deg - BEVEL_MARGIN_DEG))
	var corners: Array[Vector2] = [s.lo, Vector2(s.hi.x, s.lo.y), s.hi, Vector2(s.lo.x, s.hi.y)]
	var edges: Array[PackedVector2Array] = []
	var insets: PackedFloat64Array = PackedFloat64Array()
	var square: Array[bool] = []
	for e: int in 4:
		var line: PackedVector2Array = _edge_points(slabs, i, corners[e], corners[(e + 1) % 4])
		edges.append(line)
		square.append(_on_hole(corners[e], corners[(e + 1) % 4], (s.lo + s.hi) * 0.5))
		if square[e]:
			insets.append(0.0)
			continue
		# The drop is read from the top at the bevel's inner edge, so the top's own slope across the
		# bevel (its fade near a contact, its tilt) is counted; three rounds settle the width.
		var inward: Vector2 = ((s.lo + s.hi) * 0.5 - (corners[e] + corners[(e + 1) % 4]) * 0.5).project(
				(corners[(e + 1) % 4] - corners[e]).orthogonal()).normalized()
		var cap: float = BEVEL_SHARE * minf(size.x, size.y)
		var inset: float = w.joint_width * 0.5
		for round_number: int in 3:
			var drop: float = 0.0
			var c0: Vector2 = corners[e]
			var c1: Vector2 = corners[(e + 1) % 4]
			var h0: float = _height(s, c0 + inward * inset, contacts, y0)
			var h1: float = _height(s, c1 + inward * inset, contacts, y0)
			for q: Vector2 in line:
				# The drawn rim runs straight between its points: read it both ways.
				var straight: float = lerpf(h0, h1, (q - c0).length() / (c1 - c0).length())
				var top: float = maxf(straight, _height(s, q + inward * inset, contacts, y0))
				drop = maxf(drop, top - _joint(slabs, i, q, contacts, y0))
			inset = clampf(maxf(w.joint_width * 0.5, drop / gentle), 0.0, cap)
		insets.append(inset)
	var lo: Vector2 = s.lo + Vector2(insets[3], insets[0])
	var hi: Vector2 = s.hi - Vector2(insets[1], insets[2])
	var nx: int = maxi(2 if s.sunk > 0.0 else 1, ceili((hi.x - lo.x) / SLAB_CELL))
	var nz: int = maxi(2 if s.sunk > 0.0 else 1, ceili((hi.y - lo.y) / SLAB_CELL))
	var grid: Array[PackedVector3Array] = []
	for a: int in nx + 1:
		var column: PackedVector3Array = PackedVector3Array()
		for b: int in nz + 1:
			var q: Vector2 = Vector2(lerpf(lo.x, hi.x, float(a) / nx), lerpf(lo.y, hi.y, float(b) / nz))
			var dip: float = s.sunk * sin(PI * a / nx) * sin(PI * b / nz) * _fade(q, contacts)
			column.append(Vector3(q.x, _height(s, q, contacts, y0) - dip, q.y))
		grid.append(column)
	var made: int = 0
	for a: int in nx:
		for b: int in nz:
			made += _quad(shader, grid[a][b], grid[a + 1][b], grid[a + 1][b + 1], grid[a][b + 1], Vector3.UP)
	# The top's edges, going round as the slab's corners do: south (low z), east, north, west.
	var rims: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(),
			PackedVector3Array()]
	for a: int in nx + 1:
		rims[0].append(grid[a][0])
		rims[2].append(grid[nx - a][nz])
	for b: int in nz + 1:
		rims[1].append(grid[nx][b])
		rims[3].append(grid[0][nz - b])
	for e: int in 4:
		if square[e]:
			continue
		var bottom: PackedVector3Array = PackedVector3Array()
		for q: Vector2 in edges[e]:
			bottom.append(Vector3(q.x, _joint(slabs, i, q, contacts, y0), q.y))
		made += _strip(shader, rims[e], bottom)
	return made


# Lays the walked floor's grid (ruling 31): lines at every multiple of `row_step` from `bound`'s
# corner, and at every area's, hole's and contact's edge inside it (so the floor meets each contact's
# height exactly), a multiple within `GRID_GAP` of an edge line dropped; each crossing at the roll.
func _lay_floor(bound: Rect2, areas: Array[Rect2], holes: Array[Rect2], contacts: Array[Rect2], y0: float) -> void:
	var edge_xs: PackedFloat64Array = PackedFloat64Array()
	var edge_zs: PackedFloat64Array = PackedFloat64Array()
	for r: Rect2 in areas + holes + contacts:
		edge_xs.append_array(PackedFloat64Array([r.position.x, r.end.x]))
		edge_zs.append_array(PackedFloat64Array([r.position.y, r.end.y]))
	_floor_xs = _grid_lines(bound.position.x, bound.end.x, edge_xs)
	_floor_zs = _grid_lines(bound.position.y, bound.end.y, edge_zs)
	_floor_ys = []
	for x: float in _floor_xs:
		var column: PackedFloat64Array = PackedFloat64Array()
		for z: float in _floor_zs:
			column.append(_roll(Vector2(x, z), contacts, y0))
		_floor_ys.append(column)


# The grid lines from `lo` to `hi`: both ends, every edge in `edges` between them, and every multiple
# of `row_step` from `lo` not within `GRID_GAP` of an end or an edge; sorted, none repeated.
func _grid_lines(lo: float, hi: float, edges: PackedFloat64Array) -> PackedFloat64Array:
	var kept: PackedFloat64Array = PackedFloat64Array([lo, hi])
	for e: float in edges:
		if e > lo + EPS and e < hi - EPS:
			kept.append(e)
	var out: PackedFloat64Array = kept.duplicate()
	var k: int = 1
	while lo + k * _row_step < hi - EPS:
		var v: float = lo + k * _row_step
		if not _near_any(kept, v, GRID_GAP):
			out.append(v)
		k += 1
	out.sort()
	var tidy: PackedFloat64Array = PackedFloat64Array()
	for v: float in out:
		if tidy.is_empty() or v - tidy[tidy.size() - 1] > EPS:
			tidy.append(v)
	return tidy


# The walked floor's quads: every grid cell whose middle is in an area and in no hole, so the floor
# runs under a wall wherever the drawn paving's area does. Returns the triangles made.
func _walked_floor(areas: Array[Rect2], holes: Array[Rect2]) -> int:
	var made: int = 0
	for a: int in _floor_xs.size() - 1:
		for b: int in _floor_zs.size() - 1:
			var mid: Vector2 = Vector2((_floor_xs[a] + _floor_xs[a + 1]) * 0.5, (_floor_zs[b] + _floor_zs[b + 1]) * 0.5)
			var kept: bool = false
			for area: Rect2 in areas:
				kept = kept or area.has_point(mid)
			for hole: Rect2 in holes:
				kept = kept and not hole.has_point(mid)
			if kept:
				made += _walked_quad(_floor_point(a, b), _floor_point(a + 1, b), _floor_point(a + 1, b + 1),
						_floor_point(a, b + 1), Vector3.UP)
	return made


func _floor_point(a: int, b: int) -> Vector3:
	return Vector3(_floor_xs[a], _floor_ys[a][b], _floor_zs[b])


# The walked floor's height at plan point `q`, read in its own triangles (each grid quad split from
# its low corner to its high one, as `PlaceBuilder.walked_quad` splits it), so a drawn top fitted to
# it is fitted to what collides.
func _floor_y(q: Vector2) -> float:
	var a: int = clampi(_floor_xs.bsearch(q.x) - 1, 0, _floor_xs.size() - 2)
	var b: int = clampi(_floor_zs.bsearch(q.y) - 1, 0, _floor_zs.size() - 2)
	var tx: float = clampf((q.x - _floor_xs[a]) / (_floor_xs[a + 1] - _floor_xs[a]), 0.0, 1.0)
	var tz: float = clampf((q.y - _floor_zs[b]) / (_floor_zs[b + 1] - _floor_zs[b]), 0.0, 1.0)
	var y00: float = _floor_ys[a][b]
	var y10: float = _floor_ys[a + 1][b]
	var y11: float = _floor_ys[a + 1][b + 1]
	var y01: float = _floor_ys[a][b + 1]
	if tx >= tz:
		return y00 + tx * (y10 - y00) + tz * (y11 - y10)
	return y00 + tz * (y01 - y00) + tx * (y11 - y01)


# The floor's gentle roll at plan point `q`, faded to `y0` within `contact_fade` of a contact.
func _roll(q: Vector2, contacts: Array[Rect2], y0: float) -> float:
	var roll: float = float(_b.call(&"grain", Vector3(q.x, 0.0, q.y) * _wear.floor_roll_scale + Vector3(31.7, 0.0, 17.3))) / 1.6
	return y0 + _roll_fade(q, contacts) * _wear.floor_roll * clampf(roll, -1.0, 1.0)


# The roll's share at `q` (story 087 ruling 36): 0 within `contact_fade` of the nearest contact, so
# the floor keeps the contact's height there, rising to 1 over the next `floor_roll_reach`.
func _roll_fade(q: Vector2, contacts: Array[Rect2]) -> float:
	var near: float = INF
	for contact: Rect2 in contacts:
		near = minf(near, q.distance_to(q.clamp(contact.position, contact.end)))
	if near == INF:
		return 1.0
	return smoothstep(_wear.contact_fade, _wear.contact_fade + _wear.floor_roll_reach, near)


# Refuses the paving `paving_name` when a walked face it made (builder triangles from `first` on)
# is steeper than `wear_slope_max_deg` (Amendment (e) 3 (e)), naming the steepest.
func _refuse_steep(paving_name: StringName, first: int) -> void:
	var all: Array = _b.call(&"triangles")
	var steepest: float = 0.0
	var at: Vector3 = Vector3.ZERO
	var corners: String = ""
	for t: int in range(first, all.size()):
		var tri: Object = all[t]
		var n: Vector3 = (tri.call(&"facing") as Vector3).normalized()
		var deg: float = rad_to_deg(acos(clampf(n.y, -1.0, 1.0)))
		if deg > steepest:
			steepest = deg
			at = tri.call(&"middle")
			corners = "%s %s %s" % [tri.get(&"a"), tri.get(&"b"), tri.get(&"c")]
	if steepest > _wear.wear_slope_max_deg + 0.01:
		_refuse("paving '%s': a walked face at (%.2f, %.2f, %.2f) slopes %.1f degrees, over wear_slope_max_deg %.1f (corners %s)"
				% [paving_name, at.x, at.y, at.z, steepest, _wear.wear_slope_max_deg, corners])


# True when the slab edge `from` to `to` lies on a hole's rim or the paving's outer edge: the point
# just outside its middle, away from the slab's middle `centre`, is in a hole or in no area. Such an edge is cut square, with no bevel into the
# hole, so nothing the paving draws enters the hole (a threshold meets its own floor flush).
func _on_hole(from: Vector2, to: Vector2, centre: Vector2) -> bool:
	var mid: Vector2 = (from + to) * 0.5
	var out: Vector2 = (mid - centre).project(Vector2(to - from).orthogonal()).normalized()
	var beyond: Vector2 = mid + out * 0.01
	for hole: Rect2 in _holes:
		if hole.has_point(beyond):
			return true
	for area: Rect2 in _areas:
		if area.has_point(beyond):
			return false
	return true


# The points along slab `i`'s edge from `from` to `to`: its two corners and every neighbour's corner on
# the edge between them, in order, so the joint line meets its neighbours' with no crack.
func _edge_points(slabs: Array[Slab], i: int, from: Vector2, to: Vector2) -> PackedVector2Array:
	var along: Vector2 = to - from
	var length: float = along.length()
	var ts: PackedFloat64Array = PackedFloat64Array([0.0, 1.0])
	for j: int in slabs[i].near:
		var other: Slab = slabs[j]
		for q: Vector2 in [other.lo, other.hi, Vector2(other.lo.x, other.hi.y), Vector2(other.hi.x, other.lo.y)]:
			var t: float = (q - from).dot(along) / (length * length)
			if t > 0.001 and t < 0.999 and (from + along * t).distance_to(q) < EPS and not _near_any(ts, t, 0.0005):
				ts.append(t)
	ts.sort()
	var out: PackedVector2Array = PackedVector2Array()
	for t: float in ts:
		out.append(from + along * t)
	return out


# The joint line's height at plan point `q` on slab `i`'s edge: the lowest top of the slabs there,
# less `joint_depth`. A function of the point and its slabs, so neighbours agree on it.
func _joint(slabs: Array[Slab], i: int, q: Vector2, contacts: Array[Rect2], y0: float) -> float:
	var low: float = _height(slabs[i], q, contacts, y0)
	for j: int in slabs[i].near:
		if slabs[j].holds(q):
			low = minf(low, _height(slabs[j], q, contacts, y0))
	return low - _wear.joint_depth


# Slab `s`'s top at plan point `q`: the walked roll under it and the slab's settle, the settle faded
# to nothing within `contact_fade` of a contact. `y0` is the contact's height, already in the roll.
func _height(s: Slab, q: Vector2, contacts: Array[Rect2], _y0: float) -> float:
	return _floor_y(q) + _fade(q, contacts) * s.offset(q)


# 0 on or in a contact, rising to 1 at `contact_fade` from the nearest.
func _fade(q: Vector2, contacts: Array[Rect2]) -> float:
	var near: float = INF
	for contact: Rect2 in contacts:
		near = minf(near, q.distance_to(q.clamp(contact.position, contact.end)))
	return smoothstep(0.0, _wear.contact_fade, near) if near < INF else 1.0


# Triangles between two polylines that run the same way: `top` (the slab top's edge) and `bottom`
# (the joint line), each walked by its share of its own length; front faces up.
func _strip(shader: StringName, top: PackedVector3Array, bottom: PackedVector3Array) -> int:
	var first: int = (_b.call(&"triangles") as Array).size()
	var made: int = _strip_with(shader, top, bottom, false)
	# The bevel is the joint's own smoothing group (story 087 ruling 29): a slab's top keeps its own
	# facing at its rim, and the bevel's light is smoothed only along the joint.
	var all: Array = _b.call(&"triangles")
	for k: int in range(first, all.size()):
		(all[k] as BuilderTriangle).smooth_group = BuilderTriangle.SMOOTH_JOINT
	return made


# `_strip`, walked only when `walked` (no shader).
func _strip_with(shader: StringName, top: PackedVector3Array, bottom: PackedVector3Array, walked: bool) -> int:
	var tt: PackedFloat64Array = _shares(top)
	var tb: PackedFloat64Array = _shares(bottom)
	var a: int = 0
	var b: int = 0
	var made: int = 0
	while a < top.size() - 1 or b < bottom.size() - 1:
		var take_top: bool = b >= bottom.size() - 1 or (a < top.size() - 1 and tt[a + 1] <= tb[b + 1])
		var c: Vector3 = top[a + 1] if take_top else bottom[b + 1]
		if walked:
			made += int(_b.call(&"walked_tri", top[a], c, bottom[b], Vector3.UP))
		else:
			made += _tri(shader, top[a], c, bottom[b], Vector3.UP)
		if take_top:
			a += 1
		else:
			b += 1
	return made


static func _shares(line: PackedVector3Array) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array([0.0])
	var total: float = 0.0
	for k: int in range(1, line.size()):
		total += Vector2(line[k].x - line[k - 1].x, line[k].z - line[k - 1].z).length()
		out.append(total)
	for k: int in out.size():
		out[k] = out[k] / total if total > 0.0 else float(k) / maxi(1, out.size() - 1)
	return out


# --- dirt ----------------------------------------------------------------------------------------

## See `PlaceBuilder.corner_dirt`.
func corner_dirt(shader: StringName, dirt_name: StringName, line: PackedVector3Array, side: Vector3,
		inset: float) -> int:
	if line.size() < 2 or Vector3(side.x, 0.0, side.z).length() < EPS:
		_refuse("corner_dirt '%s' needs a line of 2 or more points and a side" % dirt_name)
		return 0
	if not (_b.get(&"_ground_kinds") as Array).has(EARTH):
		_refuse("corner_dirt '%s': ground kind '%s' is not in world_ground_kinds.json" % [dirt_name, EARTH])
		return 0
	var ground: StringName = _b.get(&"_ground")
	var line_corners: Array = []
	var made: int = _dirt(shader, _stream(dirt_name), line, side, inset, line_corners)
	_records[dirt_name] = {"line": PackedVector3Array(line_corners)}
	_b.set(&"_ground", ground)
	return made


# Runs of a seeded dirt wedge along `line` (on the floor, against a wall or riser): a level shelf
# from `inset` behind the line to the line at the run's height, then a slope out to the floor
# `dirt_width_min` to `dirt_width_max` away on `side`, its outer edge `DIRT_BURY` under the floor.
# Each run tapers from nothing at its ends; seeded gaps of `dirt_gap_share` lie between runs.
func _dirt(shader: StringName, rng: RandomNumberGenerator, line: PackedVector3Array, side: Vector3,
		inset: float, line_corners: Array = []) -> int:
	var w: PlaceWearKnobs = _wear
	var out: Vector3 = Vector3(side.x, 0.0, side.z).normalized()
	var steep: float = tan(deg_to_rad(w.dirt_slope_max_deg)) * 0.9
	var lengths: PackedFloat64Array = PackedFloat64Array([0.0])
	for k: int in range(1, line.size()):
		lengths.append(lengths[k - 1] + line[k].distance_to(line[k - 1]))
	var total: float = lengths[lengths.size() - 1]
	var faces: Array[BuilderTriangle] = _wall_faces(line, out)
	_b.set(&"_ground", EARTH)
	var made: int = 0
	var at: float = rng.randf_range(0.0, 0.3)
	while at < total - 0.2:
		var width: float = rng.randf_range(w.dirt_width_min, w.dirt_width_max)
		var high: float = minf(w.dirt_height_max, steep * width - DIRT_BURY) * rng.randf_range(0.6, 1.0)
		var taper: float = maxf(high, 0.0) / (steep * DIRT_TAPER_SHARE)
		var run: float = rng.randf_range(2.0 * taper + 0.1, 2.0 * taper + 1.5)
		var end: float = minf(at + run, total)
		if high > 0.005 and end - at > 2.0 * taper:
			var count: int = maxi(2, ceili((end - at) / _row_step))
			var marks: PackedFloat64Array = PackedFloat64Array()
			for k: int in count + 1:
				marks.append(lerpf(at, end, float(k) / count))
			for d: float in [at + taper, end - taper]:
				if not _near_any(marks, d, 0.02):
					marks.append(d)
			marks.sort()
			var rows: Array[PackedVector3Array] = []
			var pressed: bool = false
			for d: float in marks:
				var p: Vector3 = _along(line, lengths, d)
				p += out * _face_push(p, out, faces)
				var lift: float = high * minf(minf(d - at, end - d) / taper, 1.0) if taper > 0.0 else high
				var room: float = _dirt_room(p, out)
				pressed = pressed or room <= 0.0
				rows.append(PackedVector3Array([p - out * minf(inset, room) + Vector3.UP * lift, p + Vector3.UP * lift,
						p + out * width - Vector3.UP * DIRT_BURY]))
				line_corners.append(p + Vector3.UP * lift)
			# A run whose wall line stands at or past a `back_held` flight's tuck would be pressed flat
			# on its back line, along the tread's buried back edge (a crack, story 026 ruling 8): it is
			# not laid, and the draws after it are as before.
			var laid: int = 0 if pressed else rows.size() - 1
			for k: int in laid:
				made += _quad(shader, rows[k][0], rows[k + 1][0], rows[k + 1][1], rows[k][1], Vector3.UP)
				made += _quad(shader, rows[k][1], rows[k + 1][1], rows[k + 1][2], rows[k][2], Vector3.UP)
		at = end + run * w.dirt_gap_share / maxf(1.0 - w.dirt_gap_share, 0.05) * rng.randf_range(0.5, 1.5)
	return made


# The drawn upright faces near `line` that face `out` (within `DIRT_FACE_FACING`): the walls a dirt run
# along `line` meets, as drawn so far. Faces drawn after the dirt are not seen, so a place script
# lays its dirt after the walls it meets.
func _wall_faces(line: PackedVector3Array, out: Vector3) -> Array[BuilderTriangle]:
	var all: Array = _b.call(&"triangles")
	for k: int in range(_uprights_seen, all.size()):
		var t: BuilderTriangle = all[k]
		if not t.walked_only and t.ground_kind != EARTH and absf(t.facing().y) < DIRT_FACE_UPRIGHT:
			_uprights.append(t)
	_uprights_seen = all.size()
	var box: AABB = AABB(line[0], Vector3.ZERO)
	for p: Vector3 in line:
		box = box.expand(p)
	box = box.grow(DIRT_FACE_REACH + 0.1)
	var faces: Array[BuilderTriangle] = []
	for t: BuilderTriangle in _uprights:
		var near: AABB = AABB(t.a, Vector3.ZERO).expand(t.b).expand(t.c)
		if near.intersects(box) and t.facing().dot(out) > DIRT_FACE_FACING:
			faces.append(t)
	return faces


# How far along `out` a dirt line corner at `p` moves so it stands `DIRT_FACE_GAP` in front of the
# nearest of `faces` within `DIRT_FACE_REACH` either side (negative where the wall stands back), read
# at the floor, half `dirt_height_max` and `dirt_height_max` up and taking the most; 0 with no face.
func _face_push(p: Vector3, out: Vector3, faces: Array[BuilderTriangle]) -> float:
	var most: float = -INF
	for share: float in [0.0, 0.5, 1.0]:
		var from: Vector3 = p + Vector3.UP * (_wear.dirt_height_max * share) + out * DIRT_FACE_REACH
		var to: Vector3 = from - out * (2.0 * DIRT_FACE_REACH)
		var nearest: float = INF
		for t: BuilderTriangle in faces:
			var hit: Variant = Geometry3D.segment_intersects_triangle(from, to, t.a, t.b, t.c)
			if hit != null:
				nearest = minf(nearest, from.distance_to(hit as Vector3))
		if nearest < INF:
			most = maxf(most, DIRT_FACE_REACH - nearest)
	return most + DIRT_FACE_GAP if most > -INF else 0.0


static func _along(line: PackedVector3Array, lengths: PackedFloat64Array, d: float) -> Vector3:
	for k: int in range(1, line.size()):
		if d <= lengths[k] + EPS or k == line.size() - 1:
			var span: float = lengths[k] - lengths[k - 1]
			return line[k - 1].lerp(line[k], clampf((d - lengths[k - 1]) / span, 0.0, 1.0) if span > 0.0 else 0.0)
	return line[line.size() - 1]


# --- shared --------------------------------------------------------------------------------------

# The point `u` along, `y` up and `s` across from `foot` in `frame`, its plan moved by the stair's
# line wander (the builder's warp read at `WANDER_SCALE` times the position, reaching `line_wander`).
func _at(foot: Vector3, frame: Basis, u: float, y: float, s: float) -> Vector3:
	var p: Vector3 = foot + frame.x * u + Vector3.UP * y + frame.z * s
	if _wear.line_wander <= 0.0:
		return p
	var q: Vector3 = Vector3(p.x, 0.0, p.z) * WANDER_SCALE
	var moved: Vector3 = (_b.call(&"warp", q, _wear.line_wander / _warp_reach) as Vector3) - q
	var flat: Vector3 = Vector3(moved.x, 0.0, moved.z)
	var moved_p: Vector3 = p + flat
	if _run > 0.0:
		# Story 091 ruling 7: the wander never carries a point past the foot or the far end. One the
		# flight lays past an end on purpose keeps its own place.
		moved_p = _held(moved_p, foot, frame, minf(u, 0.0), maxf(u, _run))
	if _back > 0.0:
		# Story 044 ruling 12: nor past the back line's tuck, across the flight, on the same terms.
		moved_p = _backed(moved_p, foot, frame, maxf(s, _back))
	return moved_p


# `p` moved along the run, if it must be, so its distance along the run from `foot` is between `lo`
# and `hi` (story 091 ruling 7). Outside `stair` it is `p`.
func _held(p: Vector3, foot: Vector3, frame: Basis, lo: float, hi: float) -> Vector3:
	if _run <= 0.0:
		return p
	var run_dir: Vector3 = Vector3(frame.x.x, 0.0, frame.x.z).normalized()
	var along: float = (p - foot).dot(run_dir)
	return p - run_dir * (along - clampf(along, lo, hi))


# A corner `stair` hands the builder, held between the flight's foot and far end (story 091 ruling 7):
# a corner worked out from wandered points (a clip, a lean) can run on a fraction of a millimetre
# past the end that `_at` held them to.
func _corner(p: Vector3) -> Vector3:
	return _backed(_held(p, _run_foot, _run_frame, 0.0, _run), _run_foot, _run_frame, _back)


# `p` moved across the flight toward its middle line, if it must be, so its distance across from
# `foot` toward the wall is at most `hi` (story 044 ruling 12). Outside a `back_held` stair it is `p`.
func _backed(p: Vector3, foot: Vector3, frame: Basis, hi: float) -> Vector3:
	if _back <= 0.0:
		return p
	var across: Vector3 = Vector3(frame.z.x, 0.0, frame.z.z).normalized()
	var s: float = (p - foot).dot(across)
	return p - across * maxf(s - hi, 0.0)


# How far behind `p` (toward the wall, against `out`) a dirt shelf may run in a `back_held` flight:
# to `DIRT_WALL_SHORT` short of its back line's tuck, so `_backed` never presses it onto that line.
# Outside one, INF.
func _dirt_room(p: Vector3, out: Vector3) -> float:
	if _back <= 0.0:
		return INF
	var across: Vector3 = Vector3(_run_frame.z.x, 0.0, _run_frame.z.z).normalized()
	var s: float = (p - _run_foot).dot(across)
	return (_back - DIRT_WALL_SHORT - s) / maxf(-out.dot(across), EPS)


# `count` values about `mean`, each at most `spread` from it, summing to exactly `count * mean`:
# seeded noise, centred, then scaled so its largest stays inside the spread.
static func _spread(rng: RandomNumberGenerator, count: int, mean: float, spread: float) -> PackedFloat64Array:
	var noise: PackedFloat64Array = PackedFloat64Array()
	var centre: float = 0.0
	for i: int in count:
		noise.append(rng.randf_range(-1.0, 1.0))
		centre += noise[i] / count
	var most: float = 1.0
	for i: int in count:
		noise[i] -= centre
		most = maxf(most, absf(noise[i]))
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in count:
		out.append(mean + maxf(spread, 0.0) * noise[i] / most)
	return out


# A size from `lo` to `hi`, redrawn (up to 8 times) while within `REPEAT` of `last`.
static func _fresh(rng: RandomNumberGenerator, lo: float, hi: float, last: float) -> float:
	var size: float = rng.randf_range(lo, hi)
	for attempt: int in 8:
		if absf(size - last) >= REPEAT or hi - lo < 2.0 * REPEAT:
			break
		size = rng.randf_range(lo, hi)
	return size


static func _near_any(values: PackedFloat64Array, value: float, gap: float) -> bool:
	for v: float in values:
		if absf(v - value) < gap:
			return true
	return false


# `values` sorted, kept within `lo` to `hi`, with any within 5 mm of the one before dropped.
static func _tidy(values: PackedFloat64Array, lo: float, hi: float) -> PackedFloat64Array:
	values.sort()
	var out: PackedFloat64Array = PackedFloat64Array()
	for v: float in values:
		if v < lo - EPS or v > hi + EPS:
			continue
		if out.is_empty() or v - out[out.size() - 1] > 0.005:
			out.append(v)
	return out


func _stream(call_name: StringName) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(_b.call(&"seed_for", call_name))
	return rng


# A drawn face: drawn only (rulings 13 and 19), the walked surface under it collides.
func _quad(shader: StringName, a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	return int(_b.call(&"_quad", shader, _corner(a), _corner(b), _corner(c), _corner(d), toward, false))


func _tri(shader: StringName, a: Vector3, b: Vector3, c: Vector3, toward: Vector3) -> int:
	return int(_b.call(&"_tri", shader, _corner(a), _corner(b), _corner(c), toward, false))


func _walked_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	return int(_b.call(&"walked_quad", _corner(a), _corner(b), _corner(c), _corner(d), toward))


func _walked_tri(a: Vector3, b: Vector3, c: Vector3, toward: Vector3) -> int:
	return int(_b.call(&"walked_tri", _corner(a), _corner(b), _corner(c), toward))


func _refuse(what: String) -> void:
	_b.call(&"_refuse", what)
