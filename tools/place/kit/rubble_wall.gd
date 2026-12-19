## The kit's house wall (place pipeline story 047, lead ruling 3): the art bible's one masonry,
## "coursed rubble walls with larger dressed stones at corners and openings" (Section 6, "One
## masonry, many seasons"), built cheaply enough for a house. The rubble itself is in the wall's tile
## (Section 6's texture table: "Masonry: rubble walls, paving, vaults", one 512 px tile over 4 m);
## the mesh carries the courses, the wall's lean and bulge, and the dressed stones. The coursed
## ashlar wall (`AshlarWall`, stories 041 and 042) lays every stone and costs 30 to 37 triangles a
## square metre of face, which no house budget holds; its rules are not thinned here.
##
## The wall runs along `frame`'s x axis from its origin for `length` metres, stands `height` metres
## up its y axis, and is `thick` metres through, centred on the origin along z; its front (outer)
## face looks along +z. Its front face is cut in columns at most `face_step` wide and in rows at the
## course joints (`courses`, shared by every wall of a house so courses meet at its corners), and
## each joint is pushed out of true: the face leans and bulges outward, each joint by its own seeded
## amount, the push easing to nothing within `true_taper` of the wall's ends and of every opening, so
## corners and openings stand true. The back (inner) face stands on the wall's line, so a room
## behind it ends exactly at it. Every figure is a field of the `wall` group of
## `place_kit_house_knobs.json` (`PlaceKitHouseKnobs`); every number drawn comes from `seed_for` on
## `<piece_name>/true` (and `<piece_name>/courses` when no courses are given).
##
## `params`:
## - `length`, `height`, `thick` (metres); `shader` (default `DEFAULT_SHADER`).
## - `rise`: a gable over the wall, its apex `rise` over the top at the middle (default 0).
## - `back_rise`: the top slopes up across the wall to `back_rise` over the top at the back, so a
##   roof's rafters seat on it (default 0).
## - `courses`: the joint heights from 0 to `height`; drawn when not given.
## - `openings`: an array of `{"at", "width", "sill", "head", "recess"}`: an opening whose middle is
##   `at` metres along the wall, from `sill` to `head` over the wall's line (openings may stack in one
##   column when their heights, lintel and sill stones counted, do not overlap; story 044 ruling 6);
##   `recess` 0 goes through
##   the wall, more is a blind recess that deep, closed at its back. Each has dressed jambs (stones
##   alternately `jamb_long` and `jamb_short` long, none taller than `jamb_rise_max`), a dressed
##   lintel over it, and, when its sill is above the ground, a dressed sill stone.
## - `quoin_start`, `quoin_end`: lay dressed corner stones at the wall's start or end, one a course,
##   alternately long along the face (`quoin_long`) and long into the corner's other wall.
## - `ends`: lay the faces at the wall's two ends (default true).
## - `back`: lay the back face (default true); `room_back` lays it in that room up to `back_top`
##   (above it, and every other face, in the room current); `back_rooms`, an array of `{"room", "top"}`
##   bands, lays it in each band's room from the band under it (or the ground) up to its `top`, so one
##   wall serves every floor of a tower (story 044 ruling 6; `room_back` is one band to `back_top`, and
##   the two are not given together); `back_from` and `back_to` bound it along the wall (default the
##   whole length), so a corner's share inside the other wall is not laid.
## - `dips` (story 048, a swallowed house): an array of Vector3 (x0, x1, top), spans along the wall
##   whose top is broken down to `top` metres, each a flat bed (no `back_rise`) ending in a plumb
##   step that shares every vertex with the faces beside it. The
##   caller gives tops that are course joints. Refused on a gable, past the wall's ends, or lower
##   than the lintel of an opening it passes over.
##
## Refused, by a line in `builder.check()`: a wall with no length, height or thickness; an opening
## wider than a door ("the round arch for every opening wider than a door", Section 6); an opening
## whose head and lintel stand over the wall; a recess not deeper than `dressed_depth`; a pier under
## `pier_min` between openings whose heights overlap, or an end pier under `jamb_long` (with `quoin_long` where a quoin
## stands); a room behind with no back face; a band of `back_rooms` with no room, or tops not
## rising above 0. Every face is a builder `quad` (story 041 lead ruling 3).
##
## Example:
## ```
## var wall := PlaceKitRubbleWall.new(house_knobs, budgets)
## wall.build(builder, frame, {"length": 6.0, "height": 3.0, "thick": 0.55,
##		"openings": [{"at": 2.0, "width": 1.0, "sill": 0.0, "head": 2.1}]}, PlaceKitPiece.Detail.NEAR, &"row/a")
## ```
class_name PlaceKitRubbleWall
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"wall"
## The tolerance on a position, metres.
const EPS: float = 1e-4
## Two cuts or rows closer than this, metres, are one.
const SPLIT: float = 0.01
## A step longer than any stone, so a dressed stone is one block of 12 triangles.
const WHOLE: float = 1.0e6

var _knobs: PlaceKitHouseKnobs = null
var _rects: Array[OpeningRect] = []
var _opens: Array[Dictionary] = []
var _frame: Transform3D = Transform3D.IDENTITY
var _length: float = 0.0
var _height: float = 0.0
var _thick: float = 0.0
var _rise: float = 0.0
var _lean: float = 0.0
var _bulge: float = 0.0
var _joints: PackedFloat64Array = PackedFloat64Array()
var _jitter: PackedFloat64Array = PackedFloat64Array()
var _dips: Array[Vector3] = []


## Makes a house wall laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitHouseKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the square metres of face the wall sized by `params` shows: both faces (the front alone
## when it lays no back) over its length and height, a gable counted at half its rise.
func measure(params: Dictionary) -> float:
	var faces: float = 2.0 if bool(params.get("back", true)) else 1.0
	return faces * float(params.get("length", 0.0)) * (float(params.get("height", 0.0))
			+ 0.5 * float(params.get("rise", 0.0)))


## Returns the rectangle of each opening of the wall last built, in the order given, in the
## place's space: its normal along the wall's front (+z), its bottom on the sill.
func opening_rects() -> Array[OpeningRect]:
	return _rects.duplicate()


## Returns how far the front face of the wall last built is pushed out of true, metres along its +z,
## at `x` along it and `y` up it: its lean, bulge and joint jitter, eased to nothing near its ends
## and openings. A piece laid on the wall's top (a merlon, story 044) sits flush by it.
func push(x: float, y: float) -> float:
	return _off(x, y)


## Returns course joints from 0 to `height`: as many courses as keep each near the middle of
## `least` to `most`, each drawn from `draws` in that range and all scaled to sum to `height`.
static func courses(height: float, least: float, most: float, draws: PlaceKitDraws) -> PackedFloat64Array:
	var fewest: int = maxi(1, ceili(height / most - EPS))
	var count: int = maxi(fewest, roundi(height / ((least + most) * 0.5)))
	var drawn: PackedFloat64Array = PackedFloat64Array()
	var total: float = 0.0
	for i: int in count:
		var h: float = draws.between(least, most)
		drawn.append(h)
		total += h
	var out: PackedFloat64Array = PackedFloat64Array([0.0])
	var at: float = 0.0
	for i: int in count:
		at += drawn[i] * height / total
		out.append(at)
	out[count] = height
	return out


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	_rects.clear()
	_opens.clear()
	_frame = frame
	_length = float(params.get("length", 0.0))
	_height = float(params.get("height", 0.0))
	_thick = float(params.get("thick", 0.0))
	_rise = float(params.get("rise", 0.0))
	var back_rise: float = float(params.get("back_rise", 0.0))
	var lay_back: bool = bool(params.get("back", true))
	var room_back: StringName = StringName(str(params.get("room_back", "")))
	var back_top: float = float(params.get("back_top", _height))
	var back_from: float = float(params.get("back_from", 0.0))
	var back_to: float = float(params.get("back_to", _length))
	var ends: bool = bool(params.get("ends", true))
	var quoin_start: bool = bool(params.get("quoin_start", false))
	var quoin_end: bool = bool(params.get("quoin_end", false))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var head: String = "kit rubble wall '%s':" % piece_name
	var kept: StringName = builder.current_room()
	if _length <= 0.0 or _height <= 0.0 or _thick <= 2.0 * _w(&"dressed_depth") or _rise < 0.0 or back_rise < 0.0:
		builder.add_problem("%s %.2f m long, %.2f m high and %.2f m thick is no wall" % [head, _length, _height, _thick])
		return 0
	var bands: Array[Dictionary] = []
	var band_refusal: String = _bands(params.get("back_rooms", []), room_back, back_top, bands)
	if band_refusal != "":
		builder.add_problem("%s %s" % [head, band_refusal])
		return 0
	if not bands.is_empty() and (not lay_back or kept == &""):
		builder.add_problem("%s a room behind needs a back face and a room current" % head)
		return 0
	var given: Variant = params.get("openings", [])
	var refusal: String = _plan(given if typeof(given) == TYPE_ARRAY else [], quoin_start, quoin_end)
	if refusal != "":
		builder.add_problem("%s %s" % [head, refusal])
		return 0
	_dips = []
	var dips_given: Variant = params.get("dips", [])
	for item: Variant in (dips_given if typeof(dips_given) == TYPE_ARRAY else []):
		if typeof(item) != TYPE_VECTOR3:
			continue
		var dip: Vector3 = item
		var dip_refusal: String = _dip_refusal(dip)
		if dip_refusal != "":
			builder.add_problem("%s %s" % [head, dip_refusal])
			return 0
		_dips.append(dip)
	var joints: Variant = params.get("courses")
	if typeof(joints) == TYPE_PACKED_FLOAT64_ARRAY and (joints as PackedFloat64Array).size() >= 2:
		_joints = joints
	else:
		_joints = courses(_height, _w(&"course_min"), _w(&"course_max"),
				PlaceKitDraws.new(builder.seed_for(StringName("%s/courses" % piece_name))))
	if absf(_joints[0]) > EPS or absf(_joints[_joints.size() - 1] - _height) > EPS:
		builder.add_problem("%s its courses do not run from 0 to its height" % head)
		return 0
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/true" % piece_name)))
	_lean = draws.next() * _w(&"lean_max") * _height
	_bulge = draws.between(0.5, 1.0) * _w(&"bulge_max")
	_jitter = PackedFloat64Array()
	for j: int in _joints.size():
		_jitter.append(0.0 if j == 0 else draws.next() * _w(&"joint_jitter"))
	for o: Dictionary in _opens:
		_rects.append(_rect(o))

	var made: int = 0
	var foot: float = -_w(&"foot_sink")
	var zb: float = -_thick * 0.5
	var out: Vector3 = frame.basis.z
	var more: Array[float] = [back_from, back_to]
	for dip: Vector3 in _dips:
		more.append(dip.x)
		more.append(dip.y)
	var xs: PackedFloat64Array = _cuts(more)
	var whole_rise: float = back_rise
	var tops: PackedFloat64Array = PackedFloat64Array()
	for i: int in xs.size() - 1:
		var x0: float = xs[i]
		var x1: float = xs[i + 1]
		var t0: float = _top(x0)
		var t1: float = _top(x1)
		var dipped: float = _dip_top((x0 + x1) * 0.5)
		back_rise = whole_rise if dipped < 0.0 else 0.0
		if dipped >= 0.0:
			t0 = dipped
			t1 = dipped
		tops.append(t0)
		var holes: Array[int] = _holes((x0 + x1) * 0.5)
		var extra: Array[float] = []
		for hole: int in holes:
			extra.append(float(_opens[hole]["sill"]))
			extra.append(float(_opens[hole]["head"]))
		# The top joint (the eaves) is left out of every column, so a gable's columns, whose tops pass
		# it, are cut at the same joints as its end columns, whose tops stand on it: a vertex at the
		# eaves on one side of a column edge and none on the other was a T-junction (story 026 ruling 8).
		var ys: PackedFloat64Array = _rows(foot, minf(t0, t1), _joints.slice(0, _joints.size() - 1), extra)
		for j: int in ys.size():
			var last: bool = j == ys.size() - 1
			var y1a: float = t0 if last else ys[j + 1]
			var y1b: float = t1 if last else ys[j + 1]
			if _in_any(holes, ys[j], minf(y1a, y1b)):
				continue
			made += builder.quad(shader, _front(x0, ys[j]), _front(x1, ys[j]), _front(x1, y1b), _front(x0, y1a), out)
		made += builder.quad(shader, _front(x0, t0), _front(x1, t1), _p(x1, t1 + back_rise, zb),
				_p(x0, t0 + back_rise, zb), frame.basis.y)
		if not lay_back or x0 < back_from - EPS or x1 > back_to + EPS:
			continue
		var through: Array[int] = []
		var back_extra: Array[float] = []
		for hole: int in holes:
			if float(_opens[hole]["recess"]) <= 0.0:
				through.append(hole)
				back_extra.append(float(_opens[hole]["sill"]))
				back_extra.append(float(_opens[hole]["head"]))
		for band: Dictionary in bands:
			back_extra.append(float(band["top"]))
		for dip: Vector3 in _dips:
			back_extra.append(dip.z)
		var bottom: float = 0.0 if not bands.is_empty() else foot
		var bys: PackedFloat64Array = _rows(bottom, minf(t0, t1) + back_rise, PackedFloat64Array(), back_extra)
		for j: int in bys.size():
			var last: bool = j == bys.size() - 1
			var y1a: float = t0 + back_rise if last else bys[j + 1]
			var y1b: float = t1 + back_rise if last else bys[j + 1]
			if _in_any(through, bys[j], minf(y1a, y1b)):
				continue
			if not bands.is_empty():
				builder.room(_band_room(bands, bys[j], kept))
			made += builder.quad(shader, _p(x0, bys[j], zb), _p(x1, bys[j], zb), _p(x1, y1b, zb), _p(x0, y1a, zb), -out)
		if not bands.is_empty():
			builder.room(kept)
	back_rise = whole_rise
	if not _dips.is_empty():
		made += _steps_laid(builder, shader, xs, tops, back_rise)
	if ends:
		made += _ends(builder, shader, foot, back_rise)
	made += _openings(builder, shader)
	made += _quoins(builder, shader, quoin_start, quoin_end)
	return made


# "" when `dip` (x0, x1, top) may be cut from the wall's top, else why not.
func _dip_refusal(dip: Vector3) -> String:
	if _rise > 0.0:
		return "a gable's top is not broken down: 'dips' on a wall with a rise"
	if dip.x < -EPS or dip.y > _length + EPS or dip.y - dip.x < SPLIT or dip.z <= 0.0 or dip.z > _height - SPLIT:
		return "the dip from %.2f to %.2f m down to %.2f m does not lie in the wall's top" % [dip.x, dip.y, dip.z]
	var reach: float = maxf(_w(&"lintel_reach"), _w(&"jamb_long"))
	for o: Dictionary in _opens:
		if dip.x < float(o["b"]) + reach and dip.y > float(o["a"]) - reach \
				and dip.z < float(o["head"]) + _w(&"lintel_height") - EPS:
			return "the dip from %.2f to %.2f m down to %.2f m cuts into the lintel of the opening at %.2f m" % [
					dip.x, dip.y, dip.z, (float(o["a"]) + float(o["b"])) * 0.5]
	return ""


# The top the wall is broken down to at `x`, or -1 where no dip lies.
func _dip_top(x: float) -> float:
	for dip: Vector3 in _dips:
		if x > dip.x and x < dip.y:
			return dip.z
	return -1.0


# The plumb steps of a wall with dips: where two columns side by side (cut at `xs`, topped at
# `tops`) stand at different heights, the face between them from the lower top to the higher, in
# a fan from its lower back corner to the front face's vertices at the course joints and its upper
# back corner (a whole column's `back_rise` over its top), so it shares every vertex with the faces
# beside it; the back face is cut at every dip's top. Returns the triangles made.
func _steps_laid(builder: PlaceBuilder, shader: StringName, xs: PackedFloat64Array, tops: PackedFloat64Array,
		back_rise: float) -> int:
	var made: int = 0
	var zb: float = -_thick * 0.5
	for i: int in range(1, tops.size()):
		if absf(tops[i] - tops[i - 1]) < SPLIT:
			continue
		var x: float = xs[i]
		var low: float = minf(tops[i], tops[i - 1])
		var high: float = maxf(tops[i], tops[i - 1])
		var toward: Vector3 = _frame.basis.x * (1.0 if tops[i] < tops[i - 1] else -1.0)
		var ys: PackedFloat64Array = PackedFloat64Array([low])
		for y: float in _joints:
			if y > low + SPLIT and y < high - SPLIT:
				ys.append(y)
		ys.append(high)
		var back_low: Vector3 = _p(x, low, zb)
		for j: int in range(1, ys.size() - 1):
			made += builder.tri(shader, back_low, _front(x, ys[j]), _front(x, ys[j + 1]), toward)
		var whole: bool = absf(high - _height) < SPLIT
		made += builder.quad(shader, _front(x, low), back_low, _p(x, high + (back_rise if whole else 0.0), zb),
				_front(x, ys[1]), toward) if ys.size() == 2 else builder.tri(shader, _front(x, low), back_low, _front(x, ys[1]), toward) \
				+ builder.tri(shader, back_low, _p(x, high + (back_rise if whole else 0.0), zb), _front(x, high), toward)
	return made


# The faces at the wall's two ends, in rows at the course joints.
func _ends(builder: PlaceBuilder, shader: StringName, foot: float, back_rise: float) -> int:
	var made: int = 0
	var zb: float = -_thick * 0.5
	for e: int in 2:
		var x: float = 0.0 if e == 0 else _length
		var top: float = _top(x)
		var ys: PackedFloat64Array = _rows(foot, top, _joints, [] as Array[float])
		for j: int in ys.size():
			var last: bool = j == ys.size() - 1
			var y1: float = top if last else ys[j + 1]
			var y1b: float = top + back_rise if last else ys[j + 1]
			made += builder.quad(shader, _front(x, ys[j]), _p(x, ys[j], zb), _p(x, y1b, zb), _front(x, y1),
					_frame.basis.x * (-1.0 if e == 0 else 1.0))
	return made


# Each opening's reveals, head, sill or threshold and recess back, and its dressed stones.
func _openings(builder: PlaceBuilder, shader: StringName) -> int:
	var made: int = 0
	var zf: float = _thick * 0.5
	var zr: float = zf - _w(&"dressed_depth")
	var proud: float = _w(&"dressed_proud")
	var axes: Basis = _frame.basis
	for o: Dictionary in _opens:
		var a: float = o["a"]
		var b: float = o["b"]
		var s: float = o["sill"]
		var hd: float = o["head"]
		var recess: float = o["recess"]
		var zin: float = -zf if recess <= 0.0 else zf - recess
		var door: bool = s <= EPS
		made += builder.quad(shader, _p(a, s, zin), _p(a, s, zr), _p(a, hd, zr), _p(a, hd, zin), axes.x)
		made += builder.quad(shader, _p(b, s, zin), _p(b, s, zr), _p(b, hd, zr), _p(b, hd, zin), -axes.x)
		made += builder.quad(shader, _p(a, hd, zin), _p(b, hd, zin), _p(b, hd, zr), _p(a, hd, zr), -axes.y)
		var sill_front: float = zf if door else zr
		made += builder.quad(shader, _p(a, s, zin), _p(b, s, zin), _p(b, s, sill_front), _p(a, s, sill_front), axes.y)
		if recess > 0.0:
			made += builder.quad(shader, _p(a, s, zin), _p(b, s, zin), _p(b, hd, zin), _p(a, hd, zin), axes.z)
		var rises: int = maxi(1, ceili((hd - s) / _w(&"jamb_rise_max") - EPS))
		for r: int in rises:
			var y0: float = lerpf(s, hd, float(r) / rises)
			var y1: float = lerpf(s, hd, float(r + 1) / rises)
			for side: int in 2:
				var reach: float = _w(&"jamb_long") if (r + side) % 2 == 0 else _w(&"jamb_short")
				if side == 0:
					made += _dressed(builder, shader, a - reach, a, y0, y1, zr, proud)
				else:
					made += _dressed(builder, shader, b, b + reach, y0, y1, zr, proud)
		made += _dressed(builder, shader, a - _w(&"lintel_reach"), b + _w(&"lintel_reach"), hd,
				hd + _w(&"lintel_height"), zr, proud)
		if not door:
			made += _dressed(builder, shader, a - _w(&"sill_reach"), b + _w(&"sill_reach"), s - _w(&"sill_height"), s,
					zr, _w(&"sill_proud"))
	return made


# The dressed corner stones, one a course at each end asked for.
func _quoins(builder: PlaceBuilder, shader: StringName, at_start: bool, at_end: bool) -> int:
	var made: int = 0
	var zf: float = _thick * 0.5
	var proud: float = _w(&"dressed_proud")
	var short: float = _thick - _w(&"dressed_depth")
	for e: int in 2:
		if (e == 0 and not at_start) or (e == 1 and not at_end):
			continue
		for c: int in _joints.size() - 1:
			var along: float = _w(&"quoin_long") if c % 2 == 0 else short
			var into: float = short if c % 2 == 0 else _w(&"quoin_long")
			var x0: float = -proud if e == 0 else _length - along
			var x1: float = along if e == 0 else _length + proud
			var front: float = zf + proud + _off_most(maxf(x0, 0.0), minf(x1, _length), _joints[c], _joints[c + 1])
			made += PlaceKitIron.block(builder, shader, _frame, Vector3(x0, _joints[c], zf - into),
					Vector3(x1, _joints[c + 1], front), WHOLE)
	return made


# One dressed stone from `x0` to `x1` and `y0` to `y1`, from `z_back` to `proud` before the face's
# farthest push over it, so the face never shows through it.
func _dressed(builder: PlaceBuilder, shader: StringName, x0: float, x1: float, y0: float, y1: float,
		z_back: float, proud: float) -> int:
	var front: float = _thick * 0.5 + proud + _off_most(maxf(x0, 0.0), minf(x1, _length), y0, y1)
	return PlaceKitIron.block(builder, shader, _frame, Vector3(x0, y0, z_back), Vector3(x1, y1, front), WHOLE)


# Reads `list` into `_opens` (in its order) and returns "" when every opening fits, else why not.
func _plan(list: Array, quoin_start: bool, quoin_end: bool) -> String:
	var door_width: float = _knobs.figure(&"door", &"width")
	for item: Variant in list:
		if typeof(item) != TYPE_DICTIONARY:
			return "an opening is not an object"
		var given: Dictionary = item
		var at: float = float(given.get("at", 0.0))
		var width: float = float(given.get("width", 0.0))
		var o: Dictionary = {"a": at - width * 0.5, "b": at + width * 0.5, "sill": float(given.get("sill", 0.0)),
				"head": float(given.get("head", 0.0)), "recess": float(given.get("recess", 0.0))}
		if width <= 0.0 or float(o["sill"]) < 0.0 or float(o["head"]) <= float(o["sill"]):
			return "the opening at %.2f m has no size" % at
		if width > door_width + EPS:
			return ("the opening at %.2f m is %.2f m wide, wider than a door (%.2f m); the round arch serves every"
					+ " opening wider than a door") % [at, width, door_width]
		if float(o["head"]) + _w(&"lintel_height") > _height + EPS:
			return "the opening at %.2f m: its head and lintel stand over the wall's %.2f m" % [at, _height]
		var recess: float = o["recess"]
		if recess > 0.0 and (recess <= _w(&"dressed_depth") or recess >= _thick):
			return "the opening at %.2f m: a recess %.2f m deep is not between the dressed stones' depth and the wall's" % [
					at, recess]
		_opens.append(o)
	var end_start: float = _w(&"jamb_long") + (_w(&"quoin_long") if quoin_start else 0.0)
	var end_end: float = _w(&"jamb_long") + (_w(&"quoin_long") if quoin_end else 0.0)
	for i: int in _opens.size():
		var o: Dictionary = _opens[i]
		var mid: float = (float(o["a"]) + float(o["b"])) * 0.5
		if float(o["a"]) < end_start - EPS:
			return "the pier before the opening at %.2f m is %.2f m, under %.2f m" % [mid, float(o["a"]), end_start]
		if _length - float(o["b"]) < end_end - EPS:
			return "the pier after the opening at %.2f m is %.2f m, under %.2f m" % [mid, _length - float(o["b"]), end_end]
		for k: int in i:
			var other: Dictionary = _opens[k]
			if not _overlap_up(o, other):
				continue
			var later: Dictionary = o if float(other["a"]) <= float(o["a"]) else other
			var earlier: Dictionary = other if float(other["a"]) <= float(o["a"]) else o
			var pier: float = float(later["a"]) - float(earlier["b"])
			if pier < _w(&"pier_min") - EPS:
				return "the pier before the opening at %.2f m is %.2f m, under %.2f m" % [
						(float(later["a"]) + float(later["b"])) * 0.5, pier, _w(&"pier_min")]
	return ""


# The rectangle of opening `o` in the place's space.
func _rect(o: Dictionary) -> OpeningRect:
	var axes: Basis = _frame.basis.orthonormalized()
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = _frame * Vector3((float(o["a"]) + float(o["b"])) * 0.5, (float(o["sill"]) + float(o["head"])) * 0.5, 0.0)
	rect.normal = axes.z
	rect.axis_u = axes.x
	rect.axis_v = axes.y
	rect.half_u = (float(o["b"]) - float(o["a"])) * 0.5
	rect.half_v = (float(o["head"]) - float(o["sill"])) * 0.5
	return rect


# The column cuts: the ends, each opening's sides, the gable's apex and `more`, then the
# `face_step` grid where it is not within a quarter step of one of them.
func _cuts(more: Array[float]) -> PackedFloat64Array:
	var keys: Array[float] = [0.0, _length]
	for o: Dictionary in _opens:
		keys.append(float(o["a"]))
		keys.append(float(o["b"]))
	if _rise > 0.0:
		keys.append(_length * 0.5)
	for x: float in more:
		if x > 0.0 and x < _length:
			keys.append(x)
	var step: float = _w(&"face_step")
	var all: Array[float] = keys.duplicate()
	var n: int = maxi(1, ceili(_length / step - EPS))
	for i: int in range(1, n):
		var x: float = _length * i / n
		var near: bool = false
		for key: float in keys:
			near = near or absf(key - x) < step * 0.25
		if not near:
			all.append(x)
	all.sort()
	var out: PackedFloat64Array = PackedFloat64Array()
	for x: float in all:
		if out.is_empty() or x > out[out.size() - 1] + SPLIT:
			out.append(x)
	return out


# The row heights from `bottom` up to under `ceiling`: `joints` and `extra` between, in order.
func _rows(bottom: float, ceiling: float, joints: PackedFloat64Array, extra: Array[float]) -> PackedFloat64Array:
	var all: Array[float] = []
	for y: float in joints:
		all.append(y)
	all.append_array(extra)
	all.sort()
	var out: PackedFloat64Array = PackedFloat64Array([bottom])
	for y: float in all:
		if y > out[out.size() - 1] + SPLIT and y < ceiling - SPLIT:
			out.append(y)
	return out


# Every opening whose sides hold `x` strictly, stacked ones among them.
func _holes(x: float) -> Array[int]:
	var out: Array[int] = []
	for i: int in _opens.size():
		if x > float(_opens[i]["a"]) and x < float(_opens[i]["b"]):
			out.append(i)
	return out


# True when the row from `y0` to `y1` lies in the height of one of openings `holes`.
func _in_any(holes: Array[int], y0: float, y1: float) -> bool:
	for i: int in holes:
		if y0 >= float(_opens[i]["sill"]) - EPS and y1 <= float(_opens[i]["head"]) + EPS:
			return true
	return false


# True when openings `p` and `q` overlap in height, each from under its sill stone (its sill when
# it is a door) to over its lintel.
func _overlap_up(p: Dictionary, q: Dictionary) -> bool:
	var lo_p: float = float(p["sill"]) - (_w(&"sill_height") if float(p["sill"]) > EPS else 0.0)
	var lo_q: float = float(q["sill"]) - (_w(&"sill_height") if float(q["sill"]) > EPS else 0.0)
	var hi_p: float = float(p["head"]) + _w(&"lintel_height")
	var hi_q: float = float(q["head"]) + _w(&"lintel_height")
	return lo_p < hi_q - EPS and lo_q < hi_p - EPS


# Reads `given` (the `back_rooms` param) into `bands`, lowest first, or `room_back` up to `back_top`
# as one band. Returns "" when they are sound, else why not.
func _bands(given: Variant, room_back: StringName, back_top: float, bands: Array[Dictionary]) -> String:
	var list: Array = given if typeof(given) == TYPE_ARRAY else []
	if room_back != &"" and not list.is_empty():
		return "'room_back' and 'back_rooms' are given together"
	if room_back != &"":
		bands.append({"room": room_back, "top": back_top})
		return ""
	var below: float = 0.0
	for item: Variant in list:
		if typeof(item) != TYPE_DICTIONARY or str((item as Dictionary).get("room", "")) == "":
			return "a band of 'back_rooms' names no room"
		var top: float = float((item as Dictionary).get("top", 0.0))
		if top <= below + EPS:
			return "the band of 'back_rooms' in '%s' tops at %.2f m, not above %.2f m" % [
					(item as Dictionary)["room"], top, below]
		bands.append({"room": StringName(str((item as Dictionary)["room"])), "top": top})
		below = top
	return ""


# The room the back face's row from `y` is laid in: the first band topping over it, else `kept`.
func _band_room(bands: Array[Dictionary], y: float, kept: StringName) -> StringName:
	for band: Dictionary in bands:
		if y < float(band["top"]) - EPS:
			return band["room"]
	return kept


# The wall's top at `x` along it: its height, and the gable over it.
func _top(x: float) -> float:
	if _rise <= 0.0:
		return _height
	return _height + _rise * (1.0 - absf(x - _length * 0.5) / (_length * 0.5))


# How far the front face is pushed out at `x` along the wall and `y` up it.
func _off(x: float, y: float) -> float:
	var reach: float = minf(x, _length - x)
	for o: Dictionary in _opens:
		var a: float = o["a"]
		var b: float = o["b"]
		reach = minf(reach, 0.0 if x > a and x < b else minf(absf(x - a), absf(x - b)))
	var ease: float = clampf(reach / _w(&"true_taper"), 0.0, 1.0)
	var up: float = clampf(y, 0.0, _height) / _height
	return ease * (_lean * up + _bulge * sin(PI * up) + _jit(y))


# The farthest push over the rectangle from `x0` to `x1` and `y0` to `y1`, sampled on a 3 by 3 grid.
func _off_most(x0: float, x1: float, y0: float, y1: float) -> float:
	var most: float = 0.0
	for i: int in 3:
		for j: int in 3:
			most = maxf(most, _off(lerpf(x0, x1, i * 0.5), lerpf(y0, y1, j * 0.5)))
	return most


# The joints' own push at `y`, linear between joints.
func _jit(y: float) -> float:
	if y <= 0.0 or _jitter.is_empty():
		return 0.0
	for j: int in range(1, _joints.size()):
		if y <= _joints[j]:
			var f: float = (y - _joints[j - 1]) / maxf(_joints[j] - _joints[j - 1], EPS)
			return lerpf(_jitter[j - 1], _jitter[j], f)
	return _jitter[_jitter.size() - 1]


func _front(x: float, y: float) -> Vector3:
	return _p(x, y, _thick * 0.5 + _off(x, y))


func _p(x: float, y: float, z: float) -> Vector3:
	return _frame * Vector3(x, y, z)


func _w(field: StringName) -> float:
	return _knobs.figure(&"wall", field)
