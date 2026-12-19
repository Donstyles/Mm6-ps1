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
## An opening (story 042): `params["opening"]` is `{"at": <metres along the wall to its middle>,
## "span": <metres>, "spring": <metres up>}` (`spring` defaults to the arch figures' `clear_least`).
## It is a round arch (`PlaceKitArch`): under the springing the wall stands as two runs, each ending
## at the opening's side; the courses stop at the springing, and the ring's voussoirs (its first
## and last, the springers, bedded on that line) fill the arch. The courses between the springing
## and the keystone's flat top stop at the ring: the stone beside it in each course is dressed, as
## long as a corner stone at its narrowest and cut to the ring's edge exactly, so nothing shows
## through and nothing reaches into the ring. Over the keystone the courses run whole. The
## keystone's top rises from `keystone_rise_min` to `keystone_rise_max` over the extrados, to the
## first height whole courses fill above it. The ring's joints are drawn from `seed_for` on
## `<piece_name>/arch`. `arch_opening(room_a, room_b)` declares the opening and returns its
## rectangle. An arch with less clear height than `clear_least` at its springing warns.
##
## A run shorter than two of the longest corner stones and a field stone (a pier, a short run beside
## an opening, or a short wall) is laid of dressed stones only (story 042, from story 041 ruling 7): as few as
## keep each at most a corner stone long with room for two joint offsets, each through the wall, squared and chamfered
## (`PlaceKitStones`), its joints near the even split (`pier_joint_spread`), no stone over a corner
## stone's length, and offset as any other.
##
## A retaining wall (story 043, lead ruling 3): `params["batter_deg"]` leans the whole wall back
## from plumb by that many degrees, toward its back (-z), each point moved back by its height times
## the batter's tangent; `params["front_only"]` lays its front only, its back being against the earth:
## no back face stones, no back core, and through stones as their front halves, closed at the wall's
## middle. Its budget then counts the front face alone (and a pier's two ends). Neither may go with
## the two rooms.
##
## A wall laid against another wall's face (story 026 lead ruling 10): `params["abut_start"]` and
## `params["abut_end"]` (true or false) say its start (x 0) or its end (x `length`) meets the face of
## a wall `abut_thick` metres through (default its own `thick`), and that end runs on into the wall it
## meets to its middle line, half `abut_thick`, so no joint slot or proud stone of that wall shows the
## end, and the laid wall's line runs centreline to centreline. `length` and an opening's `at` stay
## measured from the face met; the wall's plan (`last_layout`) and its budget count it as laid.
##
## A wall met by another's end (a bonded T, story 026 lead ruling 11): `params["abutted"]` is a list
## of `{"at": <metres along the wall to the abutting wall's middle line>, "thick": <that wall's
## thickness, metres>}`, `at` measured as an opening's is. In every course no vertical joint falls
## within half `thick` and `abut_margin` of an `at`, on both faces (their joints are shared): a field
## stone or a corner stone spans it, a field stone that does being allowed as long as that span and
## `stone_min` together, so the abutting wall's end meets stone faces and never a joint.
##
## A growth state (story 048): `params["state"]` is `kept` (the default, the wall above), `yielding`
## or `swallowed`, laid with the figures of `set_weathering` on the same courses and joints as the
## kept wall of its name. Yielding: the joints under the top course are opened by `joint_open`, each
## top corner stone carries a rounded growth cap, and growth cards climb each face from the foot to
## under a third of the height; the top course is the kept one, so the skyline is unbroken.
## Swallowed: seeded notches take whole stones from the top down (`PlaceKitWeathering.notches`), the
## core is cut down to each notch's floor, some of the stones taken lie at the foot within
## `fall_reach`, solid, and growth cards may reach the top. An opening never changes: no notch
## touches the ring, its margin or the stones over it, and no fallen stone or card lies in its lane.
## A wall laid wholly as a pier keeps its stones in every state. Everything a state adds is counted
## in the wall's budget.
##
## Refused, by a line in `builder.check()`: a wall shorter than `pier_min`, lower than one course,
## or too thin for its stones' backs, or abutting one that is; one room named without the other;
## an abutted position whose span runs past the wall's ends or into an opening's ring;
## an opening with no arch figures, whose ring leaves a run under `pier_min` beside it, whose
## springing no whole courses fill, or with too little wall over its keystone. Every face is a builder `quad` or `tri` (story
## 041 lead ruling 3).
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
## How near, metres, a squared stone's outline point is to a bed's height to lie on it (as
## `PlaceKitStones` reads its beds).
const BED_NEAR: float = 1e-4
## The least distance, metres, a core step is kept from a core block's end; a nearer one is left
## out, so no sliver of core is cut.
const CORE_CUT_LEAST: float = 0.05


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
	## A corner stone whose end (wrapped, or cut to an opening) is at `x0`; else at `x1`.
	var start_end: bool = false
	## A dressed stone laid squared (a pier's, or one cut to an arch's ring): its outline in the
	## wall's elevation, `shape`. For one cut to the ring, `x0` to `x1` is its narrowest.
	var squared: bool = false
	var shape: PackedVector2Array = PackedVector2Array()
	## A pier stone's beds that other squared stones (or the ground) close: no side face is laid on
	## them.
	var beds: PackedFloat64Array = PackedFloat64Array()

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
	## The arched opening's ring, or null; its middle along the wall, its springing and its
	## keystone's top, metres; the ring's left and right edges and its voussoirs in the wall's
	## elevation.
	var ring: PlaceKitArch.Ring = null
	var at: float = 0.0
	var spring: float = 0.0
	var key_top: float = 0.0
	var left_edge: PackedVector2Array = PackedVector2Array()
	var right_edge: PackedVector2Array = PackedVector2Array()
	var voussoirs: Array[PackedVector2Array] = []
	## The mortar core's blocks: x0, x1, y0, y1, then 1 or 0 for a top, a start end and a finish end.
	var cores: Array[PackedFloat64Array] = []
	## The spans along the wall where no vertical joint falls (each abutted position's, story 026
	## lead ruling 11): least and most x, metres, as laid.
	var bonds: Array[Vector2] = []


## A stretch of one course between two ends: the wall's, an opening's side, or the ring's edge
## (`start_edge` or `finish_edge`, bottom to top, empty for a straight end).
class Run extends RefCounted:
	## Where it starts and finishes along the wall, metres (at the ring's edge, its narrowest).
	var a: float = 0.0
	var b: float = 0.0
	var start_edge: PackedVector2Array = PackedVector2Array()
	var finish_edge: PackedVector2Array = PackedVector2Array()

	func _init(from: float, to: float) -> void:
		a = from
		b = to


## How finely the keystone's top is raised looking for whole courses over it, metres.
const KEY_STEP: float = 0.005

var _knobs: PlaceKitWallKnobs = null
var _arch_knobs: PlaceKitArchKnobs = null
var _arch: PlaceKitArch = null
var _layout: Layout = null
var _builder: PlaceBuilder = null
var _frame: Transform3D = Transform3D.IDENTITY
var _shader: StringName = &""
var _batter_tan: float = 0.0
# Every x the mortar core's faces are cut at (`_core_cut_set`), shared by all its blocks.
var _core_cuts: PackedFloat64Array = PackedFloat64Array()
# The spans along the wall, as laid, where no vertical joint may fall: each abutted position's.
var _bonds: Array[Vector2] = []
# The growth states' figures (story 048), and what the last wall's state planned: the stones a
# notch took, the spans taken course by course, the core's columns under them (x0, x1, top) with
# the heights they are cut at, the fallen stones and the growth cards.
var _weather: PlaceKitWeathering = null
var _gone: Dictionary[Stone, bool] = {}
var _removed: Array[PackedFloat64Array] = []
var _columns: Array[Vector3] = []
var _column_ys: PackedFloat64Array = PackedFloat64Array()
var _falls: Array[Dictionary] = []
var _cards: Array[Dictionary] = []


## Makes a wall laid by `knobs` and held to `budgets`; its arched openings by `arch_knobs`.
func _init(knobs: PlaceKitWallKnobs, budgets: PlaceKitBudgets, arch_knobs: PlaceKitArchKnobs = null) -> void:
	super(budgets)
	_knobs = knobs
	_arch_knobs = arch_knobs
	if arch_knobs != null:
		_arch = PlaceKitArch.new(arch_knobs, budgets)


## Declares the opening through the arch of the wall last built, from `room_a` on its front to
## `room_b` behind, and returns its rectangle (`PlaceKitArch.arch_opening`); null for a wall with no
## opening.
func arch_opening(room_a: StringName, room_b: StringName) -> OpeningRect:
	if _arch == null or _layout == null or _layout.ring == null:
		return null
	return _arch.arch_opening(room_a, room_b)


## Returns the rectangle of the arched opening of the wall last built, declaring nothing
## (`PlaceKitArch.held_rect`), or null for a wall with no opening: what a gate frame stands in
## (story 046).
func opening_rect() -> OpeningRect:
	if _arch == null or _layout == null or _layout.ring == null:
		return null
	return _arch.held_rect()


## Returns the builder that laid the wall last built with an opening, or null for none.
func opening_builder() -> PlaceBuilder:
	if _arch == null or _layout == null or _layout.ring == null:
		return null
	return _arch.held_builder()


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns true: the wall is built kept, yielding and swallowed (story 048).
func takes_states() -> bool:
	return true


## Sets the growth states' figures, which a yielding or swallowed wall is laid by.
func set_weathering(weather: PlaceKitWeathering) -> void:
	_weather = weather


## Returns the growth cards of the wall last built: each `{"x", "side", "width", "height"}` (its
## middle along the wall, 1 for the front face and -1 for the back, metres) with `"from"` and `"to"`,
## its triangles' range in the builder. Empty for a kept wall.
func growth_cards() -> Array[Dictionary]:
	return _cards.duplicate()


## Returns the fallen stones of the wall last built: each `{"x", "z", "half", "yaw", "side",
## "radius"}` in the wall's own space (`radius` its half-diagonal in plan), with `"from"` and `"to"`,
## its triangles' range in the builder. Empty unless swallowed.
func fallen() -> Array[Dictionary]:
	return _falls.duplicate()


## Returns the spans a swallowed wall's notches took, course by course from the foot (x0, x1, ...).
func notch_spans() -> Array[PackedFloat64Array]:
	return _removed.duplicate()


## Returns the square metres of the wall's two broad faces: what its budget is counted in. A wall
## laid wholly as a pier (shorter than `_least_coursed`) stands free and shows its two ends as
## well, so they are counted too (story 042).
func measure(params: Dictionary) -> float:
	var length: float = float(params.get("length", 0.0))
	var height: float = float(params.get("height", 0.0))
	var faces: float = 1.0 if bool(params.get("front_only", false)) else 2.0
	if _knobs != null and params.get("opening", {}).is_empty() and length < _least_coursed() - EPS:
		return faces * (length + float(params.get("thick", 0.0))) * height
	return faces * (length + run_in(params, &"abut_start") + run_in(params, &"abut_end")) * height


## Returns how far the wall's start (`end` `abut_start`) or end (`abut_end`) runs on into the wall
## it is laid against, metres: half that wall's thickness (`abut_thick`, default the wall's own
## `thick`), or 0 when that end is not laid against one.
static func run_in(params: Dictionary, end: StringName) -> float:
	if not bool(params.get(end, false)):
		return 0.0
	return 0.5 * float(params.get("abut_thick", params.get("thick", 0.0)))


## Returns the shortest run laid in courses of corner and field stones, metres: two of the longest
## corner stones and a field stone, so each corner stone has its whole range to keep its joint off
## the course below's. A shorter run is laid as a pier, of dressed stones only (story 042: from
## 2.75 m, two corner stones and a field stone, to this, the three-stone course could not keep its
## joints offset).
func _least_coursed() -> float:
	return 2.0 * _knobs.corner_max + _knobs.stone_min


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
	var least_length: float = k.pier_min
	_bonds = []
	var least_thick: float = 2.0 * (k.depth() + k.joint_half + k.bevel)
	if length < least_length or height < k.course_min or thick <= least_thick:
		builder.add_problem("kit wall '%s': %.2f m long, %.2f m high and %.2f m thick; the least is %.2f m long, %.2f m high and over %.2f m thick"
				% [piece_name, length, height, thick, least_length, k.course_min, least_thick])
		return 0
	var start_in: float = run_in(params, &"abut_start")
	var end_in: float = run_in(params, &"abut_end")
	if (start_in > 0.0 or end_in > 0.0) and 2.0 * maxf(start_in, end_in) <= least_thick:
		builder.add_problem("kit wall '%s': abuts a wall %.2f m thick; the least is over %.2f m"
				% [piece_name, 2.0 * maxf(start_in, end_in), least_thick])
		return 0
	if start_in > 0.0 or end_in > 0.0:
		frame = frame * Transform3D(Basis.IDENTITY, Vector3(-start_in, 0.0, 0.0))
		var face_length: float = length
		length += start_in + end_in
		var opening_in: Dictionary = params.get("opening", {})
		if not opening_in.is_empty():
			opening_in = opening_in.duplicate()
			opening_in["at"] = float(opening_in.get("at", face_length * 0.5)) + start_in
			params = params.duplicate()
			params["opening"] = opening_in
	if (room_front == &"") != (room_back == &""):
		builder.add_problem("kit wall '%s': names one room of the two it stands between" % piece_name)
		return 0
	var front_only: bool = bool(params.get("front_only", false))
	var batter_deg: float = float(params.get("batter_deg", 0.0))
	if room_front != &"" and (front_only or batter_deg != 0.0):
		builder.add_problem("kit wall '%s': a retaining wall stands against the earth, not between two rooms" % piece_name)
		return 0
	var opening: Dictionary = params.get("opening", {})
	var ring: PlaceKitArch.Ring = null
	var at: float = 0.0
	if not opening.is_empty():
		var refusal: String = _plan_opening(builder, frame, opening, length, height, piece_name)
		if refusal != "":
			builder.add_problem("kit wall '%s': %s" % [piece_name, refusal])
			return 0
		ring = _arch.last_ring()
		at = float(opening.get("at", length * 0.5))
	var bond_refusal: String = _plan_bonds(params, length, start_in, ring, at)
	if bond_refusal != "":
		builder.add_problem("kit wall '%s': %s" % [piece_name, bond_refusal])
		return 0
	_layout = _lay(length, height, thick, ring, at,
			PlaceKitDraws.new(builder.seed_for(StringName("%s/layout" % piece_name))))
	var bend: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/true" % piece_name)))
	_layout.lean = bend.between(-k.lean_max, k.lean_max)
	_layout.bulge = bend.between(k.bulge_min, k.bulge_max) * (1.0 if bend.next() < 0.5 else -1.0)
	var state: StringName = state_of(params)
	var opened: PlaceKitWallKnobs = null
	_gone.clear()
	_removed = []
	_columns = []
	_column_ys = PackedFloat64Array()
	_falls = []
	_cards = []
	if state != KEPT:
		if _weather == null:
			builder.add_problem("kit wall '%s': state '%s' and no weathering figures" % [piece_name, state])
			return 0
		opened = _opened(k, _weather.figure(state, "joint_open"))
		_weathered(state, bool(params.get("front_only", false)),
				PlaceKitDraws.new(builder.seed_for(StringName("%s/weather" % piece_name))))
	var top_course: int = _layout.courses.size() - 1
	_builder = builder
	_frame = frame
	_shader = StringName(str(params.get("shader", DEFAULT_SHADER)))
	_batter_tan = tan(deg_to_rad(batter_deg))
	var split: bool = room_front != &""
	var kept: StringName = builder.current_room()
	var stones: PlaceKitStones = PlaceKitStones.new(builder, _shader, _placed, frame.basis, k.bevel)
	var t: float = thick * 0.5
	var made: int = 0
	_core_cuts = _core_cut_set(_layout)
	_cut_at_columns()
	var sides: Array[int] = [1, -1]
	if front_only:
		sides = [1]
	for side: int in sides:
		if split:
			builder.room(room_front if side == 1 else room_back)
		var part: int = side if split else (1 if front_only else 0)
		for stone: Stone in _layout.stones:
			if _gone.has(stone):
				continue
			if opened != null:
				_knobs = opened if stone.course < top_course else k
			if stone.face == side:
				made += _field(stone)
			elif stone.face == 0 and (split or side == 1):
				made += stones.prism(stone.shape, -t, t, part, stone.beds) if stone.squared else _through(stone, part)
		if _layout.ring != null and (split or side == 1):
			for i: int in _layout.voussoirs.size():
				var z: float = t + _layout.ring.proud[i]
				made += stones.prism(_layout.voussoirs[i], -z, z, part)
		if opened != null:
			_knobs = k
		for b: int in _layout.cores.size():
			if not _columns.is_empty() and b == _layout.cores.size() - 1:
				made += _core_columns(side, _layout.cores[b])
			else:
				made += _core_block(side, _layout.cores[b])
		if state != KEPT:
			made += _weather_side(state, side, part, split, stones)
	if split and kept != &"":
		builder.room(kept)
	_builder = null
	return made


# --- the plan -----------------------------------------------------------------------------------

# Plans the arched opening `opening` in a wall `length` by `height` with the wall's arch, standing in
# `frame`. Returns "" when it is sound, else why it is refused.
func _plan_opening(builder: PlaceBuilder, frame: Transform3D, opening: Dictionary, length: float,
		height: float, piece_name: StringName) -> String:
	if _arch == null:
		return "has an opening and no arch figures"
	var k: PlaceKitWallKnobs = _knobs
	var ak: PlaceKitArchKnobs = _arch_knobs
	var at: float = float(opening.get("at", length * 0.5))
	var span: float = float(opening.get("span", 0.0))
	var spring: float = float(opening.get("spring", ak.clear_least))
	var outer: float = span * 0.5 + ak.ring_depth
	if span <= 4.0 * ak.bevel:
		return "an opening %.2f m wide; it must be over %.2f m" % [span, 4.0 * ak.bevel]
	if at - outer < k.pier_min - EPS or length - at - outer < k.pier_min - EPS:
		return "its arch's ring leaves %.2f m of wall before it and %.2f m after; the least is %.2f m" \
				% [at - outer, length - at - outer, k.pier_min]
	if not _fillable(spring):
		return "its arch springs %.2f m up, which no whole courses fill" % spring
	var key_top: float = -1.0
	var steps: int = floori((ak.keystone_rise_max - ak.keystone_rise_min) / KEY_STEP + EPS)
	for i: int in steps + 1:
		var top: float = spring + outer + ak.keystone_rise_min + i * KEY_STEP
		if _fillable(height - top):
			key_top = top
			break
	if key_top < 0.0:
		return "%.2f m of wall over its arch's extrados; whole courses over the keystone need more" \
				% (height - spring - outer)
	if spring < ak.clear_least - EPS:
		builder.add_warning("kit wall '%s': its arch has %.2f m clear at its springing, under %.2f m"
				% [piece_name, spring, ak.clear_least])
	var ring: PlaceKitArch.Ring = _arch.plan(span, ak.ring_depth, spring, key_top,
			PlaceKitDraws.new(builder.seed_for(StringName("%s/arch" % piece_name))))
	_arch.hold(builder, frame * Transform3D(Basis.IDENTITY, Vector3(at, 0.0, 0.0)), ring)
	return ""


# Plans `_bonds` from `params["abutted"]` in a wall `length` long as laid, its start run on by
# `start_in`, with the arched opening `ring` (or null) at `at`. Returns "" when every span is
# sound, else why one is refused.
func _plan_bonds(params: Dictionary, length: float, start_in: float, ring: PlaceKitArch.Ring,
		at: float) -> String:
	var abutted: Array = params.get("abutted", [])
	for row: Variant in abutted:
		var meet: Dictionary = row if row is Dictionary else {}
		var half: float = float(meet.get("thick", 0.0)) * 0.5 + _knobs.abut_margin
		var p: float = float(meet.get("at", -INF)) + start_in
		var span: Vector2 = Vector2(p - half, p + half)
		if meet.is_empty() or float(meet.get("thick", 0.0)) <= 0.0 or span.x < 0.0 or span.y > length:
			return "an abutted position %s runs past the wall's ends or has no thickness" % [row]
		if ring != null and span.y > at - ring.outer() and span.x < at + ring.outer():
			return "an abutted position %s runs into its opening's ring" % [row]
		_bonds.append(span)
	return ""


# True when whole courses from `course_min` to `course_max` fill a height `h`.
func _fillable(h: float) -> bool:
	var k: PlaceKitWallKnobs = _knobs
	return h >= k.course_min - EPS and ceili(h / k.course_max - EPS) <= floori(h / k.course_min + EPS)


# Lays out the courses, joints and stones of a wall `length` by `height`, `thick` through, with the
# arched opening `ring` (or null) at `at` along it.
func _lay(length: float, height: float, thick: float, ring: PlaceKitArch.Ring, at: float,
		draws: PlaceKitDraws) -> Layout:
	var k: PlaceKitWallKnobs = _knobs
	var layout: Layout = Layout.new()
	layout.bonds = _bonds.duplicate()
	layout.length = length
	layout.height = height
	layout.thick = thick
	if ring == null:
		layout.courses = _course_heights(height, draws)
	else:
		layout.ring = ring
		layout.at = at
		layout.spring = ring.spring
		layout.key_top = ring.key_top
		layout.left_edge = _shifted(ring.left_edge(), at)
		layout.right_edge = _shifted(ring.right_edge(), at)
		for outline: PackedVector2Array in ring.stones:
			layout.voussoirs.append(_shifted(outline, at))
		for h: float in [ring.spring, ring.key_top - ring.spring, height - ring.key_top]:
			layout.courses.append_array(_course_heights(h, draws))
	var y: float = 0.0
	for h: float in layout.courses:
		layout.bottoms.append(y)
		y += h
	var last: int = layout.courses.size() - 1
	var below: PackedFloat64Array = PackedFloat64Array()
	for c: int in layout.courses.size():
		var both: PackedFloat64Array = below.duplicate()
		both.append_array(below)
		var joints: PackedFloat64Array = PackedFloat64Array()
		for run: Run in _runs(layout, c):
			joints.append_array(_lay_run(layout, c, run, both, draws, c == last))
		layout.front_joints.append(joints)
		layout.back_joints.append(joints.duplicate())
		below = joints
	var least: float = _least_coursed() - EPS
	var top: float = layout.bottoms[last] + k.face_back
	if ring == null:
		if length >= least:
			layout.cores.append(PackedFloat64Array([k.face_back, length - k.face_back, -k.foot_sink, top, 1, 1, 1]))
	else:
		var half: float = ring.radius
		for run: Array in [[0.0, at - half], [at + half, length]]:
			if float(run[1]) - float(run[0]) >= least:
				layout.cores.append(PackedFloat64Array([float(run[0]) + k.face_back, float(run[1]) - k.face_back,
						-k.foot_sink, ring.spring, 0, 1, 1]))
		if length >= least:
			layout.cores.append(PackedFloat64Array([k.face_back, length - k.face_back, ring.key_top, top, 1, 1, 1]))
	_settle_beds(layout)
	_share_ends(layout)
	return layout


# Settles the squared stones' beds (story 026 lead ruling 8): every bed under another stone gets
# its side face, and a stone's bottom bed is left open, its chamfers meeting the face beneath, only
# where the squared stones of the course below cover it whole (the foot's, which the ground closes,
# is kept). So no two open chamfers meet along a bed, each split at its own joints, where the weld
# would leave a T-junction on the bend of the wall; one open chamfer lies on a closed face.
func _settle_beds(layout: Layout) -> void:
	for stone: Stone in layout.stones:
		if not stone.squared or stone.beds.is_empty():
			continue
		var kept: PackedFloat64Array = PackedFloat64Array()
		for h: float in stone.beds:
			if absf(h - stone.y1) < BED_NEAR:
				continue
			if absf(h - stone.y0) >= BED_NEAR:
				kept.append(h)
				continue
			var spans: Array[Vector2] = []
			for other: Stone in layout.stones:
				if other.squared and other.course == stone.course - 1:
					spans.append(_bed_span(other.shape, h))
			if _covered(_bed_span(stone.shape, h), spans):
				kept.append(h)
		stone.beds = kept


# Splits every upright end of a squared stone at the corners of the squared stones beside it (story
# 026 lead ruling 8). Two pier stones of the top course meet on one joint with their own tops, so the
# taller's end runs past the shorter's top corner; cut there, the two ends and their chamfers share
# that vertex, with no T-junction for the weld to leave.
func _share_ends(layout: Layout) -> void:
	for stone: Stone in layout.stones:
		if not stone.squared:
			continue
		var outline: PackedVector2Array = stone.shape
		var split: PackedVector2Array = PackedVector2Array()
		for i: int in outline.size():
			var a: Vector2 = outline[i]
			var b: Vector2 = outline[(i + 1) % outline.size()]
			split.append(a)
			if absf(a.x - b.x) >= EPS:
				continue
			var heights: PackedFloat64Array = PackedFloat64Array()
			for other: Stone in layout.stones:
				if other == stone or not other.squared:
					continue
				for p: Vector2 in other.shape:
					var inside: bool = p.y > minf(a.y, b.y) + BED_NEAR and p.y < maxf(a.y, b.y) - BED_NEAR
					if absf(p.x - a.x) < EPS and inside and not heights.has(p.y):
						heights.append(p.y)
			heights.sort()
			if b.y < a.y:
				heights.reverse()
			for y: float in heights:
				split.append(Vector2(a.x, y))
		stone.shape = split


# The least and most x of `outline`'s points at height `h`; (INF, -INF) when it has none there.
static func _bed_span(outline: PackedVector2Array, h: float) -> Vector2:
	var span: Vector2 = Vector2(INF, -INF)
	for p: Vector2 in outline:
		if absf(p.y - h) < BED_NEAR:
			span = Vector2(minf(span.x, p.x), maxf(span.y, p.x))
	return span


# True when the union of `spans` (each least x, most x) covers `span` from end to end.
static func _covered(span: Vector2, spans: Array[Vector2]) -> bool:
	if span.y <= span.x:
		return false
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var reached: float = span.x
	for s: Vector2 in spans:
		if s.x > reached + BED_NEAR:
			break
		reached = maxf(reached, s.y)
	return reached >= span.y - BED_NEAR


# The runs of course `c`: the whole wall; or, beside an opening, a run each side of it, ending at
# its sides under the springing and at the ring's edges above.
func _runs(layout: Layout, c: int) -> Array[Run]:
	var y0: float = layout.bottoms[c]
	var y1: float = y0 + layout.courses[c]
	if layout.ring == null or y0 >= layout.key_top - EPS:
		return [Run.new(0.0, layout.length)]
	if y1 <= layout.spring + EPS:
		return [Run.new(0.0, layout.at - layout.ring.radius), Run.new(layout.at + layout.ring.radius, layout.length)]
	var nearest: float = INF
	for p: Vector2 in _clip(layout.left_edge, y0, y1):
		nearest = minf(nearest, p.x)
	var left: Run = Run.new(0.0, nearest)
	left.finish_edge = layout.left_edge
	nearest = -INF
	for p: Vector2 in _clip(layout.right_edge, y0, y1):
		nearest = maxf(nearest, p.x)
	var right: Run = Run.new(nearest, layout.length)
	right.start_edge = layout.right_edge
	return [left, right]


# Lays run `run` of course `c` (the top course when `top_course`), its joints clear of `below`.
# Returns its joints, its ends left out.
func _lay_run(layout: Layout, c: int, run: Run, below: PackedFloat64Array, draws: PlaceKitDraws,
		top_course: bool) -> PackedFloat64Array:
	var k: PlaceKitWallKnobs = _knobs
	var a: float = run.a
	var b: float = run.b
	var y0: float = layout.bottoms[c]
	var y1: float = y0 + layout.courses[c]
	var joints: PackedFloat64Array = PackedFloat64Array()
	var none: PackedVector2Array = PackedVector2Array()
	if b - a >= _least_coursed() - EPS:
		var start_hi: float = minf(k.corner_max, b - a - k.corner_min - k.stone_min)
		var longer: float = 2.0 * (k.joint_offset_min + OFFSET_SPARE)
		var start: float = _pick(a + k.corner_min, a + start_hi, draws.between(a + k.corner_min, a + start_hi), below,
				a + k.corner_min, minf(a + start_hi + longer, b - k.corner_min - k.stone_min))
		var finish_lo: float = maxf(b - k.corner_max, start + k.stone_min)
		var finish: float = _pick(finish_lo, b - k.corner_min, draws.between(finish_lo, b - k.corner_min), below,
				maxf(finish_lo - longer, start + k.stone_min), b - k.corner_min)
		joints.append(start)
		joints.append_array(_fill(start, finish, below, draws))
		joints.append(finish)
		var first: Stone = _stone_record(0, c, a, start, y0, y1, true, top_course, draws)
		first.start_end = true
		_shape(layout, first, run.start_edge, none, false)
		layout.stones.append(first)
		if top_course:
			for i: int in joints.size() - 1:
				layout.stones.append(_stone_record(0, c, joints[i], joints[i + 1], y0, y1, false, true, draws))
		else:
			for i: int in joints.size() - 1:
				layout.stones.append(_stone_record(1, c, joints[i], joints[i + 1], y0, y1, false, false, draws))
			for i: int in joints.size() - 1:
				layout.stones.append(_stone_record(-1, c, joints[i], joints[i + 1], y0, y1, false, false, draws))
		var end: Stone = _stone_record(0, c, finish, b, y0, y1, true, top_course, draws)
		_shape(layout, end, none, run.finish_edge, false)
		layout.stones.append(end)
		if not run.finish_edge.is_empty():
			layout.cores.append(PackedFloat64Array([a + k.face_back, finish, y0, y1, 0, 1, 0]))
		if not run.start_edge.is_empty():
			layout.cores.append(PackedFloat64Array([start, b - k.face_back, y0, y1, 0, 0, 1]))
		return joints
	var count: int = maxi(1, ceili((b - a + 2.0 * (k.joint_offset_min + OFFSET_SPARE)) / k.corner_max - EPS))
	var cuts: PackedFloat64Array = PackedFloat64Array([a])
	for i: int in range(1, count):
		var even: float = a + (b - a) * i / count
		var reach: float = (b - a) / count * k.pier_joint_spread
		var lo: float = maxf(even - reach, b - (count - i) * k.corner_max)
		var hi: float = minf(even + reach, cuts[i - 1] + k.corner_max)
		var cut: float = _pick(lo, hi, draws.between(lo, hi), below)
		cuts.append(cut)
		joints.append(cut)
	cuts.append(b)
	for i: int in count:
		var stone: Stone = _stone_record(0, c, cuts[i], cuts[i + 1], y0, y1, true, top_course, draws)
		stone.start_end = i == 0
		_shape(layout, stone, run.start_edge if i == 0 else none, run.finish_edge if i == count - 1 else none, true)
		stone.beds = PackedFloat64Array([_foot(stone)])
		if not top_course:
			stone.beds.append(y1)
		layout.stones.append(stone)
	return joints


# Makes `stone` a squared stone when `squared` or when an end is the ring's edge (`start_edge`,
# `finish_edge`): its outline runs along its bed, up its ends (the ring's edge cut exactly, or
# straight) and along its top (a top stone's own tilt).
func _shape(layout: Layout, stone: Stone, start_edge: PackedVector2Array, finish_edge: PackedVector2Array,
		squared: bool) -> void:
	if not squared and start_edge.is_empty() and finish_edge.is_empty():
		return
	var bottom: float = _foot(stone)
	var top_course: bool = stone.course == layout.courses.size() - 1
	var left: PackedVector2Array = _clip(start_edge, stone.y0, stone.y1) if not start_edge.is_empty() \
			else PackedVector2Array([Vector2(stone.x0, bottom),
			Vector2(stone.x0, stone.top_at(stone.x0) if top_course else stone.y1)])
	var right: PackedVector2Array = _clip(finish_edge, stone.y0, stone.y1) if not finish_edge.is_empty() \
			else PackedVector2Array([Vector2(stone.x1, bottom),
			Vector2(stone.x1, stone.top_at(stone.x1) if top_course else stone.y1)])
	var outline: PackedVector2Array = PackedVector2Array([left[0]])
	outline.append_array(right)
	for i: int in range(left.size() - 1, 0, -1):
		outline.append(left[i])
	stone.squared = true
	stone.shape = outline


# The part of `edge` (its height rising along it) from height `y0` to `y1`: its points between them
# and the points where it crosses them.
static func _clip(edge: PackedVector2Array, y0: float, y1: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array([_edge_at(edge, y0)])
	for p: Vector2 in edge:
		if p.y > y0 + EPS and p.y < y1 - EPS:
			out.append(p)
	out.append(_edge_at(edge, y1))
	return out


# The point of `edge` (its height rising along it) at height `y`, held to its ends.
static func _edge_at(edge: PackedVector2Array, y: float) -> Vector2:
	if y <= edge[0].y:
		return Vector2(edge[0].x, y)
	for i: int in edge.size() - 1:
		if y <= edge[i + 1].y:
			var u: float = (y - edge[i].y) / maxf(edge[i + 1].y - edge[i].y, EPS)
			return edge[i].lerp(edge[i + 1], u)
	return Vector2(edge[edge.size() - 1].x, y)


# A copy of `points` moved `by` along the wall.
static func _shifted(points: PackedVector2Array, by: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		out.append(Vector2(p.x + by, p.y))
	return out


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
	var longest: float = k.stone_max
	for bond: Vector2 in _bonds:
		if bond.x > x - EPS and bond.x < x + k.stone_max:
			longest = maxf(longest, bond.y - bond.x + k.stone_min)
	if b - x <= longest + EPS:
		return b - x >= k.stone_min - EPS
	steps[0] -= 1
	if steps[0] < 0:
		return false
	var lo: float = x + k.stone_min
	var hi: float = minf(x + longest, b - k.stone_min)
	if hi < lo:
		return false
	for at: float in _clear_points(lo, hi, draws.between(lo, hi), below):
		out.append(at)
		if _fill_from(at, b, below, draws, out, steps):
			return true
		out.remove_at(out.size() - 1)
	return false


# Returns the points from `lo` to `hi` that keep `joint_offset_min` from every one of `below` and
# fall in no bond's span: `want` when it does, and each edge of a joint's reach or a bond's span,
# nearest `want` first.
func _clear_points(lo: float, hi: float, want: float, below: PackedFloat64Array) -> PackedFloat64Array:
	var reach: float = _knobs.joint_offset_min + OFFSET_SPARE
	var candidates: Array[float] = [want]
	for f: float in below:
		candidates.append(f - reach)
		candidates.append(f + reach)
	for bond: Vector2 in _bonds:
		candidates.append(bond.x)
		candidates.append(bond.y)
	var clear: Array[float] = []
	for at: float in candidates:
		if at < lo - EPS or at > hi + EPS:
			continue
		var free: bool = true
		for f: float in below:
			free = free and absf(at - f) >= reach - OFFSET_SPARE * 0.5
		for bond: Vector2 in _bonds:
			free = free and (at <= bond.x + EPS or at >= bond.y - EPS)
		if free:
			clear.append(clampf(at, lo, hi))
	clear.sort_custom(func(p: float, q: float) -> bool: return absf(p - want) < absf(q - want))
	return PackedFloat64Array(clear)


# Returns the point from `lo` to `hi` nearest `want` that keeps `joint_offset_min` from every one of
# `below`; when none does, the nearest from `wide_lo` to `wide_hi` (a corner stone made up to two
# joint offsets longer: two joints below can close a corner stone's whole range beside an arch);
# else `want` itself (only a wall whose figures cannot be met comes to that).
func _pick(lo: float, hi: float, want: float, below: PackedFloat64Array, wide_lo: float = INF,
		wide_hi: float = -INF) -> float:
	var clear: PackedFloat64Array = _clear_points(lo, hi, want, below)
	if clear.is_empty() and wide_lo <= wide_hi and (wide_lo < lo or wide_hi > hi):
		clear = _clear_points(wide_lo, wide_hi, want, below)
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
		var at_start: bool = stone.start_end
		var end_x: float = stone.x0 if at_start else stone.x1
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


# One block of the mortar core on `side`: its face, and that side's half of its top and ends where
# `block` asks for them (x0, x1, y0, y1, top, start end, finish end).
func _core_block(side: int, block: PackedFloat64Array) -> int:
	var k: PlaceKitWallKnobs = _knobs
	var s: float = float(side)
	var zc: float = s * (_layout.thick * 0.5 - k.face_back)
	var top: float = block[3]
	var xs: PackedFloat64Array = PackedFloat64Array()
	for x: float in _core_cuts:
		if x >= block[0] and x <= block[1]:
			xs.append(x)
	var ys: PackedFloat64Array = _steps(block[2], top)
	var out: Vector3 = Vector3(0.0, 0.0, s)
	var made: int = 0
	for i: int in xs.size() - 1:
		for j: int in ys.size() - 1:
			made += _quad(Vector3(xs[i], ys[j], zc), Vector3(xs[i + 1], ys[j], zc),
					Vector3(xs[i + 1], ys[j + 1], zc), Vector3(xs[i], ys[j + 1], zc), out)
		if block[4] > 0.0:
			made += _quad(Vector3(xs[i], top, 0.0), Vector3(xs[i + 1], top, 0.0), Vector3(xs[i + 1], top, zc),
					Vector3(xs[i], top, zc), Vector3.UP)
	for end: int in 2:
		if block[5 + end] <= 0.0:
			continue
		var x: float = xs[0] if end == 0 else xs[xs.size() - 1]
		var toward: Vector3 = Vector3.LEFT if end == 0 else Vector3.RIGHT
		for j: int in ys.size() - 1:
			made += _quad(Vector3(x, ys[j], 0.0), Vector3(x, ys[j], zc), Vector3(x, ys[j + 1], zc),
					Vector3(x, ys[j + 1], 0.0), toward)
	return made


# --- the growth states (story 048) --------------------------------------------------------------

# A copy of `k` with its joints opened `by` times.
static func _opened(k: PlaceKitWallKnobs, by: float) -> PlaceKitWallKnobs:
	var out: PlaceKitWallKnobs = PlaceKitWallKnobs.new()
	for field: StringName in PlaceKitWallKnobs.fields():
		out.set(field, k.get(field))
	out.joint_half = k.joint_half * by
	return out


# The lanes kept clear along the wall in `state`: its opening's, with the ring's own margin.
func _lanes(state: StringName) -> Array[Vector2]:
	var lanes: Array[Vector2] = []
	if _layout.ring != null:
		var lane: Vector2 = _weather.lane(state, _layout.at, 2.0 * _layout.ring.outer())
		var margin: float = _weather.figure(state, "ring_margin")
		lanes.append(Vector2(lane.x - margin, lane.y + margin))
	return lanes


# Plans what `state` adds to the wall last laid out, drawing from `draws`: a swallowed wall's
# notches, core columns and fallen stones, and either state's growth cards.
func _weathered(state: StringName, front_only: bool, draws: PlaceKitDraws) -> void:
	var layout: Layout = _layout
	var w: PlaceKitWeathering = _weather
	var last: int = layout.courses.size() - 1
	var lanes: Array[Vector2] = _lanes(state)
	if state == PlaceKitWeathering.SWALLOWED and not layout.cores.is_empty():
		var by_course: Array[PackedFloat64Array] = []
		for c: int in last + 1:
			by_course.append(PackedFloat64Array())
		for stone: Stone in layout.stones:
			if _takeable(stone, last) and stone.face >= 0:
				by_course[stone.course].append_array(PackedFloat64Array([stone.x0, stone.x1]))
		var floor_min: int = maxi(1, ceili((last + 1) * (1.0 - w.figure(state, "notch_depth_share")) - EPS))
		var keep: Array[Vector2] = lanes.duplicate()
		keep.append_array(layout.bonds)
		if layout.ring != null:
			for c: int in last + 1:
				if layout.bottoms[c] < layout.key_top - EPS:
					floor_min = maxi(floor_min, c + 1)
		_removed = w.notches(by_course, layout.length, floor_min, keep, draws)
		for stone: Stone in layout.stones:
			if _takeable(stone, last) and PlaceKitWeathering.in_spans(_removed[stone.course], (stone.x0 + stone.x1) * 0.5):
				_gone[stone] = true
		_plan_columns(layout.cores[layout.cores.size() - 1])
		var least: float = w.figure(state, "fall_stone_min")
		var most: float = w.figure(state, "fall_stone_max")
		for stone: Stone in layout.stones:
			if not _gone.has(stone) or draws.next() >= w.figure(state, "fall_share"):
				continue
			var side: int = stone.face if stone.face != 0 else (1 if draws.next() < 0.5 else -1)
			var half: Vector3 = Vector3(clampf(stone.length(), least, most), clampf(stone.y1 - stone.y0, least, most),
					draws.between(least, most)) * 0.5
			var radius: float = Vector2(half.x, half.z).length()
			var out: float = draws.between(1.2 * radius, maxf(1.2 * radius, w.figure(state, "fall_reach") - 1.5 * radius))
			var x: float = (stone.x0 + stone.x1) * 0.5 + draws.between(-radius, radius)
			var yaw: float = draws.between(0.0, TAU)
			if PlaceKitWeathering.in_lane(x, radius, lanes):
				continue
			_falls.append({"x": x, "z": (1 if front_only else side) * (layout.thick * 0.5 + out), "half": half, "yaw": yaw,
					"side": 1 if front_only else side, "radius": radius, "from": 0, "to": 0})
	for side: int in ([1] if front_only else [1, -1]):
		for spot: Vector3 in w.cards(state, layout.length, layout.height, lanes, draws):
			var height: float = minf(spot.z, _floor_at(spot.x))
			if height > EPS:
				_cards.append({"x": spot.x, "side": side, "width": spot.y, "height": height, "from": 0, "to": 0})


# True for a stone a notch may take: a field stone, or a top-course stone that is no corner.
static func _takeable(stone: Stone, last: int) -> bool:
	return not stone.corner and not stone.squared and (stone.face != 0 or stone.course == last)


# The masonry's top at `x` along a swallowed wall, above its line: the floor of the deepest notch
# there, or the wall's height.
func _floor_at(x: float) -> float:
	for c: int in _removed.size():
		if PlaceKitWeathering.in_spans(_removed[c], x):
			return _layout.bottoms[c]
	return _layout.height


# Cuts the core's top block `block` into `_columns`, one for each stretch between the ends of the
# spans taken, each topped at its deepest notch's floor (the bed of the lowest course taken there)
# or at the block's own top; and gathers `_column_ys`, the heights every column is cut at, so two
# columns side by side share every vertex along the line between them.
func _plan_columns(block: PackedFloat64Array) -> void:
	var xs: PackedFloat64Array = PackedFloat64Array([block[0], block[1]])
	for spans: PackedFloat64Array in _removed:
		for x: float in spans:
			if x > block[0] + CORE_CUT_LEAST and x < block[1] - CORE_CUT_LEAST:
				xs.append(x)
	xs.sort()
	var ys: PackedFloat64Array = _steps(block[2], block[3])
	var from: float = xs[0]
	for i: int in range(1, xs.size()):
		if xs[i] - from < CORE_CUT_LEAST and i < xs.size() - 1:
			continue
		var top: float = minf(block[3], _floor_at((from + xs[i]) * 0.5))
		_columns.append(Vector3(from, xs[i], top))
		if not ys.has(top):
			ys.append(top)
		from = xs[i]
	ys.sort()
	_column_ys = ys


# Where the core has blocks under its top one (a wall with an opening), adds every column's two ends
# to `_core_cuts`, so the blocks under a swallowed wall's columns are
# cut where the columns are and each column at the cuts of the blocks under it: no vertex of one
# lies unshared on an edge of the other (the bake's open-edge check).
func _cut_at_columns() -> void:
	if _columns.is_empty() or _layout.cores.size() < 2:
		return
	var cuts: PackedFloat64Array = _core_cuts.duplicate()
	for column: Vector3 in _columns:
		for x: float in [column.x, column.y]:
			var found: bool = false
			for cut: float in cuts:
				found = found or absf(cut - x) < EPS
			if not found:
				cuts.append(x)
	cuts.sort()
	_core_cuts = cuts


# The core's top block `block` on `side`, laid as `_columns`: each column's face and that side's
# half of its top, the block's own ends, and at every step between two columns the taller one's end
# from the lower one's top up.
func _core_columns(side: int, block: PackedFloat64Array) -> int:
	var s: float = float(side)
	var zc: float = s * (_layout.thick * 0.5 - _knobs.face_back)
	var out: Vector3 = Vector3(0.0, 0.0, s)
	var made: int = 0
	for i: int in _columns.size():
		var column: Vector3 = _columns[i]
		var ys: PackedFloat64Array = PackedFloat64Array()
		for y: float in _column_ys:
			if y <= column.z + EPS:
				ys.append(y)
		var xs: PackedFloat64Array = _steps(column.x, column.y)
		if _layout.cores.size() > 1:
			xs = PackedFloat64Array()
			for x: float in _core_cuts:
				if x >= column.x - EPS and x <= column.y + EPS:
					xs.append(x)
		for a: int in xs.size() - 1:
			for j: int in ys.size() - 1:
				made += _quad(Vector3(xs[a], ys[j], zc), Vector3(xs[a + 1], ys[j], zc),
						Vector3(xs[a + 1], ys[j + 1], zc), Vector3(xs[a], ys[j + 1], zc), out)
			made += _quad(Vector3(xs[a], column.z, 0.0), Vector3(xs[a + 1], column.z, 0.0),
					Vector3(xs[a + 1], column.z, zc), Vector3(xs[a], column.z, zc), Vector3.UP)
		for end: int in 2:
			var at_edge: bool = i == 0 if end == 0 else i == _columns.size() - 1
			var from: float = block[2]
			if at_edge and block[5 + end] <= 0.0:
				continue
			if not at_edge:
				from = _columns[i - 1].z if end == 0 else _columns[i + 1].z
			var x: float = column.x if end == 0 else column.y
			var toward: Vector3 = Vector3.LEFT if end == 0 else Vector3.RIGHT
			for j: int in ys.size() - 1:
				if ys[j] >= from - EPS:
					made += _quad(Vector3(x, ys[j], 0.0), Vector3(x, ys[j], zc), Vector3(x, ys[j + 1], zc),
							Vector3(x, ys[j + 1], 0.0), toward)
	return made


# What `state` adds on `side` of the wall, after its stones and core: the growth caps on its top
# corner stones (whole, or `part`'s half between two rooms), the faces closing each top-course
# stone's end where a notch took the stone beside it, the fallen stones and the growth cards.
# Returns the triangles made.
func _weather_side(state: StringName, side: int, part: int, split: bool, stones: PlaceKitStones) -> int:
	var k: PlaceKitWallKnobs = _knobs
	var w: PlaceKitWeathering = _weather
	var layout: Layout = _layout
	var last: int = layout.courses.size() - 1
	var t: float = layout.thick * 0.5
	var s: float = float(side)
	var kept_tile: String = _builder.current_tile()
	var made: int = 0
	var top_spans: PackedFloat64Array = _removed[last] if _removed.size() > last else PackedFloat64Array()
	for stone: Stone in layout.stones:
		if stone.course != last or stone.face != 0 or stone.squared or _gone.has(stone):
			continue
		for end: int in 2:
			var joint: float = stone.x0 if end == 0 else stone.x1
			if stone.corner and (end == 0) == stone.start_end:
				continue
			if not PlaceKitWeathering.at_span_end(top_spans, joint):
				continue
			var x: float = joint + (k.joint_half if end == 0 else -k.joint_half)
			var y1: float = stone.top_at(x) - (k.bevel if stone.corner else k.depth())
			var zi: float = s * (t - k.depth())
			# One face through the wall where the stone is whole (the stone's own edges run from face
			# to face with no vertex on the wall's line), a half between two rooms.
			if part == 0 and side != 1:
				continue
			var zo: float = -zi if part == 0 else 0.0
			made += _quad(Vector3(x, stone.y0, zo), Vector3(x, stone.y0, zi), Vector3(x, y1, zi), Vector3(x, y1, zo),
					Vector3.LEFT if end == 0 else Vector3.RIGHT)
	if split or side == 1:
		_builder.tile(w.cap_tile)
		var reach: float = w.figure(state, "cap_reach")
		for stone: Stone in layout.stones:
			if stone.course != last or not stone.corner or stone.squared:
				continue
			# The cap overhangs the wall's end and stops `reach` short of the stone's other end, clear
			# of the joint there (an edge beside the next stone's would be a crack to the bake).
			var xa: float = stone.x0 + (-reach if stone.start_end else reach)
			var xb: float = stone.x1 + (-reach if stone.start_end else reach)
			var low: float = minf(stone.top_at(stone.x0), stone.top_at(stone.x1)) - k.bevel
			var rise: float = maxf(stone.top_at(stone.x0), stone.top_at(stone.x1)) + w.figure(state, "cap_rise") - low
			var span: float = xb - xa
			var outline: PackedVector2Array = PackedVector2Array([Vector2(xa, low), Vector2(xb, low),
					Vector2(xb, low + 0.45 * rise), Vector2(xb - 0.2 * span, low + 0.85 * rise),
					Vector2((xa + xb) * 0.5, low + rise), Vector2(xa + 0.2 * span, low + 0.85 * rise),
					Vector2(xa, low + 0.45 * rise)])
			made += stones.prism(outline, -t - reach, t + reach, part, PackedFloat64Array([low]))
		_builder.tile(kept_tile)
	for fall: Dictionary in _falls:
		if int(fall["side"]) != side:
			continue
		var half: Vector3 = fall["half"]
		fall["from"] = _builder.triangles().size()
		made += _builder.block(_shader, _frame * Transform3D(Basis(Vector3.UP, float(fall["yaw"])),
				Vector3(float(fall["x"]), half.y * 0.6, float(fall["z"]))), half, true)
		fall["to"] = _builder.triangles().size()
	_builder.tile(w.growth_tile)
	for card: Dictionary in _cards:
		if int(card["side"]) != side:
			continue
		card["from"] = _builder.triangles().size()
		made += _builder.card(PlaceShaderTable.CUTOUT, _frame * Vector3(float(card["x"]), 0.0,
				s * (t + w.figure(state, "card_off"))), _frame.basis.x * (s * float(card["width"]) * 0.5),
				_frame.basis.y * float(card["height"]))
		card["to"] = _builder.triangles().size()
	_builder.tile(kept_tile)
	return made


# --- drawing ------------------------------------------------------------------------------------

# A face of a stone, wound to look away from the stone's middle `centre`.
func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, centre: Vector3) -> int:
	return _quad(a, b, c, d, (a + b + c + d) * 0.25 - centre)


# The quad a, b, c, d in the wall's own space, facing `toward`, bent out of true and placed by the
# frame, as a builder `quad`.
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	return _builder.quad(_shader, _placed(a), _placed(b), _placed(c), _placed(d), _frame.basis * toward, true)


# A point in the wall's own space, moved along its normal by `out_of_true`, back by its batter, and
# placed by the frame.
func _placed(p: Vector3) -> Vector3:
	return _frame * Vector3(p.x, p.y, p.z + out_of_true(p.x, p.y) - p.y * _batter_tan)


# The x every block of `layout`'s mortar core is cut at, sorted (story 026 lead ruling 8): every
# block's two ends; the middle of every joint of the top course (ruling 10), whose through stones'
# joints run down to the core's top, so the mortar seen down a joint has its own corners there,
# lit, and never only corners buried in the stones beside it; and the steps of at most `core_step`
# along the whole core that lie at least `CORE_CUT_LEAST` from each of those. Each block is cut at all of them within it, so two blocks one on
# another share every vertex along the course line between them, with no T-junction for the weld to
# leave.
func _core_cut_set(layout: Layout) -> PackedFloat64Array:
	var ends: PackedFloat64Array = PackedFloat64Array()
	for block: PackedFloat64Array in layout.cores:
		for x: float in [block[0], block[1]]:
			if not ends.has(x):
				ends.append(x)
	var cuts: PackedFloat64Array = ends.duplicate()
	if not ends.is_empty():
		ends.sort()
		var kept: PackedFloat64Array = ends.duplicate()
		if not layout.front_joints.is_empty():
			for x: float in layout.front_joints[layout.front_joints.size() - 1]:
				if x > ends[0] + CORE_CUT_LEAST and x < ends[ends.size() - 1] - CORE_CUT_LEAST:
					cuts.append(x)
					kept.append(x)
		for x: float in _steps(ends[0], ends[ends.size() - 1]):
			var clear: bool = true
			for e: float in kept:
				clear = clear and absf(x - e) >= CORE_CUT_LEAST
			if clear:
				cuts.append(x)
	cuts.sort()
	return cuts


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
