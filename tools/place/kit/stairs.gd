## The kit's stairs and switchbacks (place pipeline story 043): a stair rises between two marks at
## the scale-giver riser, every riser equal, its flights the builder's worn flights (`builder.stair`,
## stories 018, 087 and 091; lead ruling 1: the kit never lays a tread of its own) and its landings
## and plinths builder floors (`mass`, square masses of `builder.quad`s).
##
## **A straight stair** (`params` `from`, `to`, `width`; `turns` 0 or absent). It climbs from `from`
## (the first riser's foot, on the stair's middle line) toward `to` in plan to `to`'s height. Its step
## count is the whole number nearest the rise over `riser` (`place_kit_stair_knobs.json`), so every
## riser is the rise over that count; the steps fall into the fewest flights of at most
## `flight_risers_max` risers, their counts a step apart at most, with a landing `landing_depth` deep
## between two flights. The going is what is left of the run over the steps. Each flight after the
## first stands on a plinth, so nothing is open under it.
##
## **A switchback** (`turns` 1 or more). It climbs in `turns` + 1 flights of equal steps (the step
## count nearest the rise over `riser` that the flights share), each `going` deep, reversing on a
## landing `landing_depth` deep at every turn. The flights stand side by side, `width` plus
## `flight_gap` apart, stepping toward `to`'s side of the first flight's line (`along`, default the
## frame's x), so no two overlap in plan; each flight after the first stands on a plinth that also
## fills the gap toward the flight before, which that flight's treads run into. `to` must lie within
## `mark_reach` of the head in plan.
##
## Every flight's back runs into the mass toward `against` (default: a straight stair's right hand,
## `along` turned toward up; a switchback's next flight). The place lays that mass (a wall, a retaining
## wall, rock), except where the switchback's own plinths stand. With `open_tucked` the open side is
## tucked into a mass too (story 091). Every flight is built with `ends_cut` (a floor meets it at both
## ends). With `back_held` (story 044 ruling 12) every flight holds its back line too: no worn point
## runs past the back tuck into the mass, as a room's inner face needs. `from`, `to`, `along` and
## `against` are placed by `frame`.
##
## The piece's triangles are its flights' and are held to `stair_step`, per step; the landings and
## plinths are held to `landing`, per square metre of their laid faces, by a line of their own.
## Refused, by a line in `builder.check()`: no wear knobs, no rise, a width under `clear_width_min`, a
## riser over `riser_max`, a going under the wear row's `going_min`, a flight steeper than
## `slope_max_deg`, or a switchback whose head misses `to`.
class_name PlaceKitStairs
extends PlaceKitPiece

## The budget row the flights are held to, per step.
const KIND: StringName = &"stair_step"
## The budget row the landings and plinths are held to, per square metre of laid face.
const MASS_KIND: StringName = &"landing"
## The tolerance on a direction or a length, metres.
const EPS: float = 1e-4


## The plan of the stair last built: what a test reads. Each flight's figures are in place space.
class Plan extends RefCounted:
	## Each flight's builder stair name, foot, direction along its run, risers, rise and run.
	var names: Array[StringName] = []
	var feet: PackedVector3Array = PackedVector3Array()
	var alongs: PackedVector3Array = PackedVector3Array()
	var steps: PackedInt32Array = PackedInt32Array()
	var rises: PackedFloat64Array = PackedFloat64Array()
	var runs: PackedFloat64Array = PackedFloat64Array()
	## The riser every step climbs and the going, metres.
	var riser: float = 0.0
	var going: float = 0.0
	## Each landing's depth along the way it is walked, and its top's height, metres.
	var landing_depths: PackedFloat64Array = PackedFloat64Array()
	var landing_tops: PackedFloat64Array = PackedFloat64Array()
	## The head: the middle of the top flight's far end at its top, in place space.
	var head: Vector3 = Vector3.ZERO
	## The triangles the flights made, and the landings and plinths.
	var flight_triangles: int = 0
	var mass_triangles: int = 0

	## Returns the step count of all the flights.
	func step_count() -> int:
		var total: int = 0
		for n: int in steps:
			total += n
		return total


var _knobs: PlaceKitStairKnobs = null
var _plan: Plan = null


## Makes a stair laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitStairKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Builds a straight stair named `piece_name` from `from` to `to`, `width` wide, in place space.
## `params` may add `against`, `open_tucked`, `back_held` and `shader`. Returns how many triangles its
## flights made.
func stairs(builder: PlaceBuilder, from: Vector3, to: Vector3, width: float, piece_name: StringName,
		params: Dictionary = {}) -> int:
	var all: Dictionary = params.duplicate()
	all["from"] = from
	all["to"] = to
	all["width"] = width
	all["turns"] = 0
	return build(builder, Transform3D.IDENTITY, all, Detail.NEAR, piece_name)


## Builds a switchback named `piece_name` from `from` to `to` in `turns` turns, `width` wide, in place
## space. `params` may add `along`, `open_tucked`, `back_held` and `shader`. Returns how many triangles
## its flights made.
func switchback(builder: PlaceBuilder, from: Vector3, to: Vector3, width: float, turns: int,
		piece_name: StringName, params: Dictionary = {}) -> int:
	var all: Dictionary = params.duplicate()
	all["from"] = from
	all["to"] = to
	all["width"] = width
	all["turns"] = turns
	return build(builder, Transform3D.IDENTITY, all, Detail.NEAR, piece_name)


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the stair's step count: what its budget is counted in.
func measure(params: Dictionary) -> float:
	var rise: float = Vector3(params.get("to", Vector3.ZERO)).y - Vector3(params.get("from", Vector3.ZERO)).y
	return float(maxi(1, _step_count(rise, int(params.get("turns", 0)))))


## Returns the plan of the stair last built, or null before the first or after a refusal.
func last_plan() -> Plan:
	return _plan


## Lays the square mass from `lo` to `hi` (along, up, across) in the frame at `origin` with axes
## `along` and `across` (level and square), as its top and four sides, each cut in squares of at most
## `step` metres: a builder floor (landings, plinths, a terrace's earth). Its bottom is not laid.
## Returns how many triangles it made.
static func mass(builder: PlaceBuilder, shader: StringName, origin: Vector3, along: Vector3, across: Vector3,
		lo: Vector3, hi: Vector3, step: float) -> int:
	var made: int = 0
	var us: PackedFloat64Array = _cuts(lo.x, hi.x, step)
	var ys: PackedFloat64Array = _cuts(lo.y, hi.y, step)
	var ss: PackedFloat64Array = _cuts(lo.z, hi.z, step)
	var at: Callable = func(u: float, y: float, s: float) -> Vector3:
		return origin + along * u + Vector3.UP * y + across * s
	for i: int in us.size() - 1:
		for k: int in ss.size() - 1:
			made += builder.quad(shader, at.call(us[i], hi.y, ss[k]), at.call(us[i + 1], hi.y, ss[k]),
					at.call(us[i + 1], hi.y, ss[k + 1]), at.call(us[i], hi.y, ss[k + 1]), Vector3.UP)
	for j: int in ys.size() - 1:
		for i: int in us.size() - 1:
			for side: int in 2:
				var s: float = lo.z if side == 0 else hi.z
				made += builder.quad(shader, at.call(us[i], ys[j], s), at.call(us[i + 1], ys[j], s),
						at.call(us[i + 1], ys[j + 1], s), at.call(us[i], ys[j + 1], s), across * (-1.0 if side == 0 else 1.0))
		for k: int in ss.size() - 1:
			for side: int in 2:
				var u: float = lo.x if side == 0 else hi.x
				made += builder.quad(shader, at.call(u, ys[j], ss[k]), at.call(u, ys[j], ss[k + 1]),
						at.call(u, ys[j + 1], ss[k + 1]), at.call(u, ys[j + 1], ss[k]), along * (-1.0 if side == 0 else 1.0))
	return made


## Returns the square metres of the laid faces of the mass from `lo` to `hi`: its top and four sides.
static func mass_area(lo: Vector3, hi: Vector3) -> float:
	var size: Vector3 = hi - lo
	return size.x * size.z + 2.0 * (size.x + size.z) * size.y


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	_plan = null
	var k: PlaceKitStairKnobs = _knobs
	var from: Vector3 = frame * Vector3(params.get("from", Vector3.ZERO))
	var to: Vector3 = frame * Vector3(params.get("to", Vector3.ZERO))
	var width: float = float(params.get("width", 0.0))
	var turns: int = int(params.get("turns", 0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var wear: PlaceWearKnobs = builder.wear_knobs()
	var rise: float = to.y - from.y
	var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z)
	if wear == null:
		builder.add_problem("kit stair '%s': no wear knobs; call set_wear first" % piece_name)
		return 0
	if rise <= EPS or flat.length() <= EPS or turns < 0:
		builder.add_problem("kit stair '%s': no rise or no run from %s to %s" % [piece_name,
				PlaceBuilder.point_text(from), PlaceBuilder.point_text(to)])
		return 0
	if width < k.clear_width_min - EPS:
		builder.add_problem("kit stair '%s': %.2f m wide, under rule 25's %.2f m" % [piece_name, width, k.clear_width_min])
		return 0
	var plan: Plan = Plan.new()
	var count: int = _step_count(rise, turns)
	plan.riser = rise / count
	if plan.riser > k.riser_max + EPS:
		builder.add_problem("kit stair '%s': a riser of %.3f m is over rule 25's %.2f m" % [piece_name, plan.riser, k.riser_max])
		return 0
	# Each flight's `against`, and each mass as [origin, along, across, lo, hi].
	var againsts: PackedVector3Array = PackedVector3Array()
	var masses: Array[PackedVector3Array] = []
	var refusal: String = ""
	if turns == 0:
		refusal = _plan_straight(plan, piece_name, from, flat, rise, count, wear, frame, params, againsts, masses)
	else:
		refusal = _plan_switchback(plan, piece_name, from, to, rise, count, turns, wear, frame, params, againsts, masses)
	if refusal == "" and rad_to_deg(atan(plan.riser / plan.going)) > k.slope_max_deg + EPS:
		refusal = "%.1f degrees steep, over rule 25's %.0f" % [rad_to_deg(atan(plan.riser / plan.going)), k.slope_max_deg]
	if refusal != "":
		builder.add_problem("kit stair '%s': %s" % [piece_name, refusal])
		return 0
	var tucked: bool = bool(params.get("open_tucked", false))
	var back_held: bool = bool(params.get("back_held", false))
	var made: int = 0
	for i: int in plan.names.size():
		made += builder.stair(shader, plan.names[i], plan.feet[i], plan.alongs[i], plan.rises[i], plan.steps[i],
				plan.going, width, againsts[i], tucked, true, back_held)
	var area: float = 0.0
	for m: PackedVector3Array in masses:
		plan.mass_triangles += mass(builder, shader, m[0], m[1], m[2], m[3], m[4], k.face_step)
		area += mass_area(m[3], m[4])
	if plan.mass_triangles > 0:
		var line: String = _budgets.over(MASS_KIND, StringName("%s/landings" % piece_name), plan.mass_triangles, area)
		if line != "":
			builder.add_problem(line)
	plan.flight_triangles = made
	_plan = plan
	return made


# The step count: the whole number nearest `rise` over `riser`; for a switchback, the nearest that
# its `turns` + 1 flights share equally.
func _step_count(rise: float, turns: int) -> int:
	if _knobs == null or rise <= 0.0:
		return 1
	if turns <= 0:
		return maxi(1, roundi(rise / _knobs.riser))
	var flights: int = turns + 1
	return flights * maxi(1, roundi(rise / (_knobs.riser * flights)))


# Plans a straight stair into `plan`, each flight's `against` and the plinths and landings.
# Returns "" or why it is refused.
func _plan_straight(plan: Plan, piece_name: StringName, from: Vector3, flat: Vector3, rise: float, count: int,
		wear: PlaceWearKnobs, frame: Transform3D, params: Dictionary, againsts: PackedVector3Array,
		masses: Array[PackedVector3Array]) -> String:
	var k: PlaceKitStairKnobs = _knobs
	var d: Vector3 = flat.normalized()
	var against: Vector3 = frame.basis * Vector3(params.get("against", Vector3.ZERO))
	if against.length() <= EPS:
		against = Vector3.UP.cross(d)
	against = Vector3(against.x, 0.0, against.z).normalized()
	var flights: int = ceili(float(count) / k.flight_risers_max)
	plan.going = (flat.length() - (flights - 1) * k.landing_depth) / count
	if plan.going < wear.going_min - EPS:
		return "a going of %.3f m for %d steps over %.2f m is under going_min %.2f m" % [plan.going, count,
				flat.length(), wear.going_min]
	var width: float = float(params.get("width", 0.0))
	var s_lo: float = -width * 0.5 - (wear.back_tuck if bool(params.get("open_tucked", false)) else 0.0)
	var s_hi: float = width * 0.5 + wear.back_tuck
	var base: float = -k.mass_sink
	var u: float = 0.0
	var y: float = 0.0
	for i: int in flights:
		var n: int = count / flights + (1 if i < count % flights else 0)
		var flight_rise: float = rise - y if i == flights - 1 else n * plan.riser
		plan.names.append(StringName("%s/flight_%d" % [piece_name, i]))
		plan.feet.append(from + d * u + Vector3.UP * y)
		plan.alongs.append(d)
		plan.steps.append(n)
		plan.rises.append(flight_rise)
		plan.runs.append(n * plan.going)
		againsts.append(against)
		if i > 0:
			masses.append(PackedVector3Array([from, d, against, Vector3(u, base, s_lo), Vector3(u + n * plan.going, y, s_hi)]))
		u += n * plan.going
		y += flight_rise
		if i < flights - 1:
			masses.append(PackedVector3Array([from, d, against, Vector3(u, base, s_lo), Vector3(u + k.landing_depth, y, s_hi)]))
			plan.landing_depths.append(k.landing_depth)
			plan.landing_tops.append(from.y + y)
			u += k.landing_depth
	plan.head = from + d * u + Vector3.UP * rise
	return ""


# Plans a switchback into `plan`, as `_plan_straight`. Returns "" or why it is refused.
func _plan_switchback(plan: Plan, piece_name: StringName, from: Vector3, to: Vector3, rise: float, count: int,
		turns: int, wear: PlaceWearKnobs, frame: Transform3D, params: Dictionary, againsts: PackedVector3Array,
		masses: Array[PackedVector3Array]) -> String:
	var k: PlaceKitStairKnobs = _knobs
	var d: Vector3 = frame.basis * Vector3(params.get("along", Vector3.RIGHT))
	d = Vector3(d.x, 0.0, d.z).normalized()
	var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var e: Vector3 = flat - d * flat.dot(d)
	if d.length() <= EPS or e.length() <= EPS:
		return "the target %s does not lie to either side of the first flight's line" % PlaceBuilder.point_text(to)
	e = e.normalized()
	var width: float = float(params.get("width", 0.0))
	var flights: int = turns + 1
	var n: int = count / flights
	var run: float = n * k.going
	var pitch: float = width + k.flight_gap
	var half: float = width * 0.5
	var base: float = -k.mass_sink
	plan.going = k.going
	if plan.going < wear.going_min - EPS:
		return "the going %.3f m is under going_min %.2f m" % [plan.going, wear.going_min]
	for i: int in flights:
		var forward: bool = i % 2 == 0
		var y: float = i * n * plan.riser
		plan.names.append(StringName("%s/flight_%d" % [piece_name, i]))
		plan.feet.append(from + e * (i * pitch) + d * (0.0 if forward else run) + Vector3.UP * y)
		plan.alongs.append(d if forward else -d)
		plan.steps.append(n)
		plan.rises.append(rise - y if i == flights - 1 else n * plan.riser)
		plan.runs.append(run)
		againsts.append(e)
		if i > 0:
			masses.append(PackedVector3Array([from, d, e, Vector3(0.0, base, (i - 1) * pitch + half),
					Vector3(run, y, i * pitch + half)]))
	for i: int in turns:
		var top: float = (i + 1) * n * plan.riser
		var u0: float = run if i % 2 == 0 else -k.landing_depth
		masses.append(PackedVector3Array([from, d, e, Vector3(u0, base, i * pitch - half),
				Vector3(u0 + k.landing_depth, top, (i + 1) * pitch + half + wear.back_tuck)]))
		plan.landing_depths.append(k.landing_depth)
		plan.landing_tops.append(from.y + top)
	plan.head = from + e * (turns * pitch) + d * (run if flights % 2 == 1 else 0.0) + Vector3.UP * rise
	var miss: float = Vector2(plan.head.x - to.x, plan.head.z - to.z).length()
	if miss > k.mark_reach + EPS:
		return "its head %s lies %.2f m from the target %s in plan, past mark_reach %.2f m" % [
				PlaceBuilder.point_text(plan.head), miss, PlaceBuilder.point_text(to), k.mark_reach]
	return ""


# Cuts `lo` to `hi` into equal steps of at most `step`.
static func _cuts(lo: float, hi: float, step: float) -> PackedFloat64Array:
	var count: int = maxi(1, ceili((hi - lo) / step - EPS))
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in count + 1:
		out.append(lerpf(lo, hi, float(i) / count))
	return out
