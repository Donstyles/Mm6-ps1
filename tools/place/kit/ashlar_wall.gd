## The kit's wall (place pipeline story 041): the art bible's one masonry (Section 6, "One masonry,
## many seasons"), coursed rubble with larger dressed stones at its corners, leaning, bulging and
## broken along its top (Section 3, "Environment geometry").
##
## The wall runs along `frame`'s x axis from its origin for `length` metres, stands `height` metres
## up its y axis, and is `thick` metres through, centred on the origin along z; its front face looks
## along +z. Its courses run through the wall: each course is between `course_min` and
## `course_max` high (never all alike), and they sum to the height. Every course has a corner stone
## at each end, longer than any field stone and through the whole thickness; between them each face
## has its own field stones, on joints shared by both faces (so a through stone's joints clear the
## course below on both), each keeping `joint_offset_min` from every joint in the course below. The top course is laid of through stones, each with its own top and
## tilt, some broken lower. Behind the stones a mortar core stands `face_back` back, so every joint
## shows mortar and nothing shows through. The whole wall leans and bulges along its normal by
## `out_of_true`, at most `lean_max` and `bulge_max` of its height together. Every figure is a row
## of `place_kit_wall_knobs.json` (`PlaceKitWallKnobs`); every number drawn comes from `seed_for` on
## `<piece_name>/layout` and `<piece_name>/true`, so one name and place seed lay the same wall.
##
## `params`: `length`, `height` and `thick` (metres); `shader` (default `DEFAULT_SHADER`); and
## `room_front` with `room_back`, both or neither. With the two rooms, the wall stands between them:
## it is built once from each side, every face, stone half and core half on the front laid in
## `room_front` and every one on the back in `room_back` (a through stone is laid as two halves that
## meet at the wall's middle), every triangle solid, and the room current before is current after.
## Without them, everything is laid in the current room and through stones are whole.
##
## Refused, by a line in `builder.check()`: a wall too short for two corner stones and a field
## stone, lower than one course, or too thin for its stones' backs; one room named without the
## other. Every face is a builder `quad` (story 041 lead ruling 3).
class_name AshlarWall
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"wall"
## How many joints a course's field search may try before the field is split evenly instead.
const FILL_STEPS: int = 4000
## Kept beyond `joint_offset_min` when a joint is moved off one below, metres, so rounding never
## brings it under.
const OFFSET_SPARE: float = 0.001
## The tolerance on a joint's position, metres.
const EPS: float = 1e-6


## One stone of the wall last laid.
class Stone extends RefCounted:
	## 1 on the front face, -1 on the back, 0 through the wall (a corner or top-course stone).
	var face: int = 0
	## The course, from 0 at the foot.
	var course: int = 0
	## Its extent along the wall, metres, joint to joint.
	var x0: float = 0.0
	var x1: float = 0.0
	## Its course's bottom and top above the wall's line, metres (the foot course runs on down by
	## `foot_sink`).
	var y0: float = 0.0
	var y1: float = 0.0
	## A corner stone.
	var corner: bool = false
	## A top-course stone's top at its middle, metres, and its rise per metre along the wall.
	var top: float = 0.0
	var slope: float = 0.0
	## A top-course field stone broken lower.
	var broken: bool = false
	## A field stone's face corners moved off true (bottom start, bottom end, top start, top end),
	## the z share outward.
	var jitter: PackedVector3Array = PackedVector3Array()

	## Returns its length along the wall, metres.
	func length() -> float:
		return x1 - x0

	## Returns a top-course stone's top at `x` along the wall, metres.
	func top_at(x: float) -> float:
		return top + slope * (x - (x0 + x1) * 0.5)


## The plan of the wall last laid: what a test reads.
class Layout extends RefCounted:
	## Its length, height and thickness, metres.
	var length: float = 0.0
	var height: float = 0.0
	var thick: float = 0.0
	## Each course's height and bottom above the line, from the foot up, metres.
	var courses: PackedFloat64Array = PackedFloat64Array()
	var bottoms: PackedFloat64Array = PackedFloat64Array()
	## Each course's vertical joints on the front face and on the back, the wall's ends left out.
	var front_joints: Array[PackedFloat64Array] = []
	var back_joints: Array[PackedFloat64Array] = []
	## Every stone, course by course.
	var stones: Array[Stone] = []
	## The lean at the top and the bulge's crown, as shares of the height (signed).
	var lean: float = 0.0
	var bulge: float = 0.0


var _knobs: PlaceKitWallKnobs = null
var _layout: Layout = null
var _builder: PlaceBuilder = null
var _frame: Transform3D = Transform3D.IDENTITY
var _shader: StringName = &""


## Makes a wall laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitWallKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the square metres of the wall's two broad faces: what its budget is counted in.
func measure(params: Dictionary) -> float:
	return 2.0 * float(params.get("length", 0.0)) * float(params.get("height", 0.0))


## Returns the plan of the wall last laid, or null before the first.
func last_layout() -> Layout:
	return _layout


## Returns how far the wall last laid stands off true at `x` along it and `y` up it, metres along
## its front normal: its lean, rising evenly to the top, and its bulge, bowing the wall out from
## its ends and foot to its crown at the top of its middle, so its top's line is never straight in
## plan; 0 before the first.
func out_of_true(x: float, y: float) -> float:
	if _layout == null:
		return 0.0
	var u: float = clampf(x / _layout.length, 0.0, 1.0)
	var v: float = clampf(y / _layout.height, 0.0, 1.0)
	return _layout.height * (_layout.lean * v + _layout.bulge * sin(PI * 0.5 * v) * sin(PI * u))


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitWallKnobs = _knobs
	var length: float = float(params.get("length", 0.0))
	var height: float = float(params.get("height", 0.0))
	var thick: float = float(params.get("thick", 0.0))
	var room_front: StringName = StringName(str(params.get("room_front", "")))
	var room_back: StringName = StringName(str(params.get("room_back", "")))
	var least_length: float = 2.0 * k.corner_min + k.stone_min
	var least_thick: float = 2.0 * (k.depth() + k.joint_half + k.bevel)
	if length < least_length or height < k.course_min or thick <= least_thick:
		builder.add_problem("kit wall '%s': %.2f m long, %.2f m high and %.2f m thick; the least is %.2f m long, %.2f m high and over %.2f m thick"
				% [piece_name, length, height, thick, least_length, k.course_min, least_thick])
		return 0
	if (room_front == &"") != (room_back == &""):
		builder.add_problem("kit wall '%s': names one room of the two it stands between" % piece_name)
		return 0
	_layout = _lay(length, height, thick, PlaceKitDraws.new(builder.seed_for(StringName("%s/layout" % piece_name))))
	var bend: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/true" % piece_name)))
	_layout.lean = bend.between(-k.lean_max, k.lean_max)
	_layout.bulge = bend.between(k.bulge_min, k.bulge_max) * (1.0 if bend.next() < 0.5 else -1.0)
	_builder = builder
	_frame = frame
	_shader = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var split: bool = room_front != &""
	var kept: StringName = builder.current_room()
	var made: int = 0
	for side: int in [1, -1]:
		if split:
			builder.room(room_front if side == 1 else room_back)
		for stone: Stone in _layout.stones:
			if stone.face == side:
				made += _field(stone)
			elif stone.face == 0 and (split or side == 1):
				made += _through(stone, side if split else 0)
		made += _core(side)
	if split and kept != &"":
		builder.room(kept)
	_builder = null
	return made


# --- the plan -----------------------------------------------------------------------------------

# Lays out the courses, joints and stones of a wall `length` by `height`, `thick` through.
func _lay(length: float, height: float, thick: float, draws: PlaceKitDraws) -> Layout:
	var k: PlaceKitWallKnobs = _knobs
	var layout: Layout = Layout.new()
	layout.length = length
	layout.height = height
	layout.thick = thick
	layout.courses = _course_heights(height, draws)
	var y: float = 0.0
	for h: float in layout.courses:
		layout.bottoms.append(y)
		y += h
	var last: int = layout.courses.size() - 1
	var below_front: PackedFloat64Array = PackedFloat64Array()
	var below_back: PackedFloat64Array = PackedFloat64Array()
	for c: int in layout.courses.size():
		var both: PackedFloat64Array = below_front.duplicate()
		both.append_array(below_back)
		var start_hi: float = minf(k.corner_max, length - k.corner_min - k.stone_min)
		var start: float = _pick(k.corner_min, start_hi, draws.between(k.corner_min, start_hi), both)
		var finish_lo: float = maxf(length - k.corner_max, start + k.stone_min)
		var finish: float = _pick(finish_lo, length - k.corner_min,
				draws.between(finish_lo, length - k.corner_min), both)
		var front: PackedFloat64Array = PackedFloat64Array([start])
		front.append_array(_fill(start, finish, both, draws))
		front.append(finish)
		var back: PackedFloat64Array = front.duplicate()
		layout.front_joints.append(front)
		layout.back_joints.append(back)
		var y0: float = layout.bottoms[c]
		var y1: float = y0 + layout.courses[c]
		layout.stones.append(_stone_record(0, c, 0.0, start, y0, y1, true, c == last, draws))
		if c == last:
			for i: int in front.size() - 1:
				layout.stones.append(_stone_record(0, c, front[i], front[i + 1], y0, y1, false, true, draws))
		else:
			for i: int in front.size() - 1:
				layout.stones.append(_stone_record(1, c, front[i], front[i + 1], y0, y1, false, false, draws))
			for i: int in back.size() - 1:
				layout.stones.append(_stone_record(-1, c, back[i], back[i + 1], y0, y1, false, false, draws))
		layout.stones.append(_stone_record(0, c, finish, length, y0, y1, true, c == last, draws))
		below_front = front
		below_back = back
	return layout


# Returns the course heights from the foot up: between `course_min` and `course_max`, summing to
# `height`. Drawn in range, then each moved by its share of the room left to its bound, so the sum
# is exact and none leaves the range. A height no whole number of courses can fill in range is cut
# into equal courses.
func _course_heights(height: float, draws: PlaceKitDraws) -> PackedFloat64Array:
	var k: PlaceKitWallKnobs = _knobs
	var fewest: int = ceili(height / k.course_max - EPS)
	var most: int = floori(height / k.course_min + EPS)
	var out: PackedFloat64Array = PackedFloat64Array()
	if fewest > most:
		for i: int in fewest:
			out.append(height / fewest)
		return out
	var count: int = clampi(roundi(height / ((k.course_min + k.course_max) * 0.5)), fewest, most)
	var total: float = 0.0
	for i: int in count:
		out.append(draws.between(k.course_min, k.course_max))
		total += out[i]
	var short: float = height - total
	var room: float = 0.0
	for h: float in out:
		room += (k.course_max - h) if short > 0.0 else (h - k.course_min)
	for i: int in count:
		if room > 0.0:
			var own: float = (k.course_max - out[i]) if short > 0.0 else (out[i] - k.course_min)
			out[i] += short * own / room
	return out


# Returns the field joints between the corner joints `a` and `b`: each stone from `stone_min` to
# `stone_max` long, each joint `joint_offset_min` from every one of `below`. Searched depth first,
# each step trying the drawn length, then the nearest lengths that clear the joints below, within
# `FILL_STEPS` steps; then the field is split evenly (only a wall whose figures cannot be met comes
# to that, and the joint test fails it).
func _fill(a: float, b: float, below: PackedFloat64Array, draws: PlaceKitDraws) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	var steps: Array[int] = [FILL_STEPS]
	if _fill_from(a, b, below, draws, out, steps):
		return out
	var even: PackedFloat64Array = PackedFloat64Array()
	var pieces: int = maxi(1, ceili((b - a) / _knobs.stone_max - EPS))
	for i: int in range(1, pieces):
		even.append(a + (b - a) * i / pieces)
	return even


# One step of `_fill`'s search from joint `x`: appends to `out` and returns true when the rest of
# the field to `b` is laid; `steps` holds the steps left.
func _fill_from(x: float, b: float, below: PackedFloat64Array, draws: PlaceKitDraws, out: PackedFloat64Array,
		steps: Array[int]) -> bool:
	var k: PlaceKitWallKnobs = _knobs
	if b - x <= k.stone_max + EPS:
		return b - x >= k.stone_min - EPS
	steps[0] -= 1
	if steps[0] < 0:
		return false
	var lo: float = x + k.stone_min
	var hi: float = minf(x + k.stone_max, b - k.stone_min)
	if hi < lo:
		return false
	for at: float in _clear_points(lo, hi, draws.between(lo, hi), below):
		out.append(at)
		if _fill_from(at, b, below, draws, out, steps):
			return true
		out.remove_at(out.size() - 1)
	return false


# Returns the points from `lo` to `hi` that keep `joint_offset_min` from every one of `below`:
# `want` when it does, and each edge of a joint's reach, nearest `want` first.
func _clear_points(lo: float, hi: float, want: float, below: PackedFloat64Array) -> PackedFloat64Array:
	var reach: float = _knobs.joint_offset_min + OFFSET_SPARE
	var candidates: Array[float] = [want]
	for f: float in below:
		candidates.append(f - reach)
		candidates.append(f + reach)
	var clear: Array[float] = []
	for at: float in candidates:
		if at < lo - EPS or at > hi + EPS:
			continue
		var free: bool = true
		for f: float in below:
			free = free and absf(at - f) >= reach - OFFSET_SPARE * 0.5
		if free:
			clear.append(clampf(at, lo, hi))
	clear.sort_custom(func(p: float, q: float) -> bool: return absf(p - want) < absf(q - want))
	return PackedFloat64Array(clear)


# Returns the point from `lo` to `hi` nearest `want` that keeps `joint_offset_min` from every one of
# `below`, or `want` itself when none does (only a wall whose figures cannot be met comes to that).
func _pick(lo: float, hi: float, want: float, below: PackedFloat64Array) -> float:
	var clear: PackedFloat64Array = _clear_points(lo, hi, want, below)
	return want if clear.is_empty() else clear[0]


# Records one stone and draws what is its own: a field stone's face corners off true, a top
# stone's top, tilt and break.
func _stone_record(face: int, course: int, x0: float, x1: float, y0: float, y1: float, corner: bool,
		top_course: bool, draws: PlaceKitDraws) -> Stone:
	var k: PlaceKitWallKnobs = _knobs
	var stone: Stone = Stone.new()
	stone.face = face
	stone.course = course
	stone.x0 = x0
	stone.x1 = x1
	stone.y0 = y0
	stone.y1 = y1
	stone.corner = corner
	if face != 0:
		var proud: float = draws.between(-k.proud_spread, k.proud_spread)
		for i: int in 4:
			stone.jitter.append(Vector3(draws.between(-k.corner_jitter, k.corner_jitter),
					draws.between(-k.corner_jitter, k.corner_jitter),
					face * (proud + draws.between(-k.proud_spread, k.proud_spread) * 0.5)))
	if top_course:
		stone.top = y1 + draws.between(-k.top_spread, k.top_spread)
		stone.slope = tan(deg_to_rad(draws.between(-k.top_tilt_max_deg, k.top_tilt_max_deg)))
		if not corner and draws.next() < k.break_share:
			stone.broken = true
			stone.top = y0 + (y1 - y0) * (1.0 - draws.between(k.break_drop_min, k.break_drop_max))
	return stone


# --- the stones ---------------------------------------------------------------------------------

# A field stone on its face: one face, rounded back to the core on every side.
func _field(stone: Stone) -> int:
	var s: float = float(stone.face)
	var zf: float = s * _layout.thick * 0.5
	var zi: float = s * (_layout.thick * 0.5 - _knobs.depth())
	var y0: float = _foot(stone)
	var o0: PackedVector3Array = PackedVector3Array([Vector3(stone.x0, y0, zf), Vector3(stone.x1, y0, zf)])
	var o1: PackedVector3Array = PackedVector3Array([Vector3(stone.x0, stone.y1, zf), Vector3(stone.x1, stone.y1, zf)])
	var i0: PackedVector3Array = PackedVector3Array([Vector3(stone.x0, y0, zi), Vector3(stone.x1, y0, zi)])
	var i1: PackedVector3Array = PackedVector3Array([Vector3(stone.x0, stone.y1, zi), Vector3(stone.x1, stone.y1, zi)])
	return _stone(o0, o1, i0, i1, true, true, false, stone.jitter)


# A through stone, whole (`part` 0) or its front (1) or back (-1) half: a corner stone wraps the
# wall's end, a top-course field stone wraps its top.
func _through(stone: Stone, part: int) -> int:
	var t: float = _layout.thick * 0.5
	var zi: float = t - _knobs.depth()
	var top_course: bool = stone.course == _layout.courses.size() - 1
	if stone.corner:
		var at_start: bool = stone.x0 < EPS
		var end_x: float = 0.0 if at_start else _layout.length
		var joint_x: float = stone.x1 if at_start else stone.x0
		var in_x: float = end_x + (_knobs.depth() if at_start else -_knobs.depth())
		var plan: PackedVector2Array = PackedVector2Array([Vector2(joint_x, t), Vector2(end_x, t),
				Vector2(end_x, -t), Vector2(joint_x, -t)])
		var plan_in: PackedVector2Array = PackedVector2Array([Vector2(joint_x, zi), Vector2(in_x, zi),
				Vector2(in_x, -zi), Vector2(joint_x, -zi)])
		plan = _halve(plan, part)
		plan_in = _halve(plan_in, part)
		var y0: float = _foot(stone)
		var o0: PackedVector3Array = PackedVector3Array()
		var o1: PackedVector3Array = PackedVector3Array()
		var i0: PackedVector3Array = PackedVector3Array()
		var i1: PackedVector3Array = PackedVector3Array()
		for i: int in plan.size():
			var y1: float = stone.top_at(plan[i].x) if top_course else stone.y1
			var y1_in: float = stone.top_at(plan_in[i].x) if top_course else stone.y1
			o0.append(Vector3(plan[i].x, y0, plan[i].y))
			o1.append(Vector3(plan[i].x, y1, plan[i].y))
			i0.append(Vector3(plan_in[i].x, y0, plan_in[i].y))
			i1.append(Vector3(plan_in[i].x, y1_in, plan_in[i].y))
		return _stone(o0, o1, i0, i1, part >= 0, part <= 0, top_course)
	var d: float = _knobs.depth()
	var ends: Array[PackedVector3Array] = []
	for x: float in [stone.x0, stone.x1]:
		var top: float = stone.top_at(x)
		var section: PackedVector2Array = _halve(PackedVector2Array([Vector2(stone.y0, t),
				Vector2(top, t), Vector2(top, -t), Vector2(stone.y0, -t)]), part)
		var section_in: PackedVector2Array = _halve(PackedVector2Array([Vector2(stone.y0, zi),
				Vector2(top - d, zi), Vector2(top - d, -zi), Vector2(stone.y0, -zi)]), part)
		var outer: PackedVector3Array = PackedVector3Array()
		var inner: PackedVector3Array = PackedVector3Array()
		for i: int in section.size():
			outer.append(Vector3(x, section[i].x, section[i].y))
			inner.append(Vector3(x, section_in[i].x, section_in[i].y))
		ends.append(outer)
		ends.append(inner)
	return _stone(ends[0], ends[2], ends[1], ends[3], part >= 0, part <= 0, false)


# Returns a through stone's four-point outline `ring` (front leg, across, back leg) cut to its
# front (`part` 1) or back (-1) half, ending at the wall's middle; whole for `part` 0. Each point's
# second value is its distance out along the wall's normal.
static func _halve(ring: PackedVector2Array, part: int) -> PackedVector2Array:
	if part == 1:
		return PackedVector2Array([ring[0], ring[1], Vector2(ring[2].x, 0.0)])
	if part == -1:
		return PackedVector2Array([Vector2(ring[1].x, 0.0), ring[2], ring[3]])
	return ring.duplicate()


# The bottom of a stone as drawn: the foot course runs on down by `foot_sink`.
func _foot(stone: Stone) -> float:
	return stone.y0 - _knobs.foot_sink if stone.course == 0 else stone.y0


# Builds one stone from its outline at its two ends along the way it runs: `outer0` and `outer1`
# its face points, `inner0` and `inner1` the same sunk into the core. The face is cut back by
# `joint_half` and `bevel` at both ends and at an open outline end (`open_start`, `open_end`) and
# rounded back to the inner outline, cut back by `joint_half`; a closed outline end meets the other
# half of a through stone. With `cap` the far end is closed by a flat top instead, its open edge
# rounded down by `bevel`. `jitter` moves the face points (`outer0` then `outer1`). Returns how many
# triangles it made.
func _stone(outer0: PackedVector3Array, outer1: PackedVector3Array, inner0: PackedVector3Array,
		inner1: PackedVector3Array, open_start: bool, open_end: bool, cap: bool,
		jitter: PackedVector3Array = PackedVector3Array()) -> int:
	var k: PlaceKitWallKnobs = _knobs
	var jb: float = k.joint_half + k.bevel
	var n: int = outer0.size() - 1
	var axis: Vector3 = (outer1[0] - outer0[0]).normalized()
	var o0: PackedVector3Array = _moved(outer0, axis * jb)
	var o1: PackedVector3Array = outer1.duplicate() if cap else _moved(outer1, -axis * jb)
	var i0: PackedVector3Array = _moved(inner0, axis * k.joint_half)
	var i1: PackedVector3Array = _moved(inner1, -axis * (k.bevel if cap else k.joint_half))
	if open_start:
		o0 = _cut(o0, 0, 1, jb)
		o1 = _cut(o1, 0, 1, jb)
		i0 = _cut(i0, 0, 1, k.joint_half)
		i1 = _cut(i1, 0, 1, k.joint_half)
	if open_end:
		o0 = _cut(o0, n, n - 1, jb)
		o1 = _cut(o1, n, n - 1, jb)
		i0 = _cut(i0, n, n - 1, k.joint_half)
		i1 = _cut(i1, n, n - 1, k.joint_half)
	if jitter.size() == 2 * (n + 1):
		var moved0: PackedVector3Array = PackedVector3Array()
		var moved1: PackedVector3Array = PackedVector3Array()
		for i: int in n + 1:
			moved0.append(o0[i] + jitter[i])
			moved1.append(o1[i] + jitter[n + 1 + i])
		o0 = moved0
		o1 = moved1
	var centre: Vector3 = Vector3.ZERO
	for p: Vector3 in i0:
		centre += p
	for p: Vector3 in i1:
		centre += p
	centre /= float(i0.size() + i1.size())
	var made: int = 0
	for s: int in n:
		made += _face(o0[s], o0[s + 1], o1[s + 1], o1[s], centre)
		made += _face(o0[s], o0[s + 1], i0[s + 1], i0[s], centre)
		if not cap:
			made += _face(o1[s], o1[s + 1], i1[s + 1], i1[s], centre)
	if open_start:
		made += _face(o0[0], o1[0], i1[0], i0[0], centre)
	if open_end:
		made += _face(o0[n], o1[n], i1[n], i0[n], centre)
	if cap:
		if n == 3:
			made += _face(o1[0], o1[1], o1[2], o1[3], centre)
			made += _face(o1[3], o1[0], i1[0], i1[3], centre)
		elif open_start:
			var extra: Vector3 = o1[2] + (o1[0] - o1[1])
			var extra_in: Vector3 = i1[2] + (i1[0] - i1[1])
			made += _face(o1[0], o1[1], o1[2], extra, centre)
			made += _face(o1[0], extra, extra_in, i1[0], centre)
		else:
			var extra: Vector3 = o1[0] + (o1[2] - o1[1])
			var extra_in: Vector3 = i1[0] + (i1[2] - i1[1])
			made += _face(extra, o1[0], o1[1], o1[2], centre)
			made += _face(o1[2], extra, extra_in, i1[2], centre)
	return made


# The mortar core's face on `side`, and that side's half of its top and of its two ends.
func _core(side: int) -> int:
	var k: PlaceKitWallKnobs = _knobs
	var s: float = float(side)
	var zc: float = s * (_layout.thick * 0.5 - k.face_back)
	var top: float = _layout.bottoms[_layout.bottoms.size() - 1] + k.face_back
	var xs: PackedFloat64Array = _steps(k.face_back, _layout.length - k.face_back)
	var ys: PackedFloat64Array = _steps(-k.foot_sink, top)
	var out: Vector3 = Vector3(0.0, 0.0, s)
	var made: int = 0
	for i: int in xs.size() - 1:
		for j: int in ys.size() - 1:
			made += _quad(Vector3(xs[i], ys[j], zc), Vector3(xs[i + 1], ys[j], zc),
					Vector3(xs[i + 1], ys[j + 1], zc), Vector3(xs[i], ys[j + 1], zc), out)
		made += _quad(Vector3(xs[i], top, 0.0), Vector3(xs[i + 1], top, 0.0), Vector3(xs[i + 1], top, zc),
				Vector3(xs[i], top, zc), Vector3.UP)
	for end: int in 2:
		var x: float = xs[0] if end == 0 else xs[xs.size() - 1]
		var toward: Vector3 = Vector3.LEFT if end == 0 else Vector3.RIGHT
		for j: int in ys.size() - 1:
			made += _quad(Vector3(x, ys[j], 0.0), Vector3(x, ys[j], zc), Vector3(x, ys[j + 1], zc),
					Vector3(x, ys[j + 1], 0.0), toward)
	return made


# --- drawing ------------------------------------------------------------------------------------

# A face of a stone, wound to look away from the stone's middle `centre`.
func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, centre: Vector3) -> int:
	return _quad(a, b, c, d, (a + b + c + d) * 0.25 - centre)


# The quad a, b, c, d in the wall's own space, facing `toward`, bent out of true and placed by the
# frame, as a builder `quad`.
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	return _builder.quad(_shader, _placed(a), _placed(b), _placed(c), _placed(d), _frame.basis * toward, true)


# A point in the wall's own space, moved along its normal by `out_of_true` and placed by the frame.
func _placed(p: Vector3) -> Vector3:
	return _frame * Vector3(p.x, p.y, p.z + out_of_true(p.x, p.y))


# `lo` to `hi` in equal steps of at most `core_step`.
func _steps(lo: float, hi: float) -> PackedFloat64Array:
	var count: int = maxi(1, ceili((hi - lo) / _knobs.core_step - EPS))
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in count + 1:
		out.append(lerpf(lo, hi, float(i) / count))
	return out


# A copy of `points`, each moved by `by`.
static func _moved(points: PackedVector3Array, by: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in points:
		out.append(p + by)
	return out


# A copy of `points` with point `i` moved toward point `j` by `by`.
static func _cut(points: PackedVector3Array, i: int, j: int, by: float) -> PackedVector3Array:
	var out: PackedVector3Array = points.duplicate()
	out[i] += (points[j] - points[i]).normalized() * by
	return out
