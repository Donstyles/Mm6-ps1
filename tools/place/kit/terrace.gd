## The kit's terraces and retaining walls (place pipeline story 043): ground stepped up behind a
## battered retaining wall, its levels joined only by the stairs the script declares.
##
## **The line.** Both calls take a line from `a` to `b`, the foot of the wall's front face on the
## lower level. Its front looks along the line turned to its right seen from above (the line's
## direction crossed with up); the earth, and the upper level, lie behind it.
##
## **A retaining wall** (`retaining_wall`, lead ruling 3) is an `AshlarWall` of `height` along the
## line, `wall_thick` through, leaning back `batter_deg` (`place_kit_stair_knobs.json`; `params`
## `batter_deg` overrides it), with its front face alone laid, its back against the earth.
##
## **A terrace** (`terrace`) is a retaining wall `rise` high and the upper level's earth behind it: a
## builder floor (`PlaceKitStairs.mass`) `depth` deep (at least `level_depth_min`) from the wall's
## top middle back, its top `rise` above the line, reaching down to `base` (default the line's
## height) less `mass_sink`. Each stair in `params["stairs"]` (`{"at": <metres along the line to its
## middle>, "width": <metres>}`) is a straight kit stair climbing from the lower level straight back
## to the upper level's front edge, at `going` a step and its risers nearest `riser`, through a gap
## in the wall its width and its open side's tuck (the wear row's `back_tuck`, toward the line's
## start; the tuck is walked, so no wall stands over it), its back running into the wall's end. The wall stands
## only where no stair is, so the levels join by the declared stairs and nowhere else. The level
## below is the ground or the terrace before; the terrace does not lay it.
##
## **A stair's cheek.** A stair stands out in front of its wall, so its back runs into a cheek the
## terrace lays (a builder floor, as the earth): `thick` wide beside the stair's back, from the wall's
## top middle to the stair's foot, its top the upper level's and its foot the earth's. Without it the
## stair stands free on both sides; the navigation bake's ledge rule then marks the sides of its
## lower treads, a riser short of the climb above the level below, and the stair's way is cut from
## the level it starts on (story 043 lead ruling 7, measured 2026-12-15). The cheek's top is
## `thick` wide, under two small bodies, so it is no way up.
##
## The terrace's own triangles are its earth's and its cheeks', and are held to `terrace`, per square
## metre of their laid faces; its walls and stairs are held by their own budgets. Refused, by a line in
## `builder.check()`: no rise, a level under `level_depth_min`, a stair off the line or overlapping
## another; and whatever the walls and stairs refuse (a run beside a stair under `pier_min`).
class_name PlaceKitTerrace
extends PlaceKitPiece

## The budget row the earth is held to, per square metre of its laid faces.
const KIND: StringName = &"terrace"
## The tolerance on a length, metres.
const EPS: float = 1e-4


## The plan of the terrace or retaining wall last built: what a test reads.
class Plan extends RefCounted:
	## The line's start and its unit directions along and out in front, in place space.
	var origin: Vector3 = Vector3.ZERO
	## The line's length in plan, metres.
	var length: float = 0.0
	var along: Vector3 = Vector3.RIGHT
	var out: Vector3 = Vector3.BACK
	## The level difference, the upper level's depth, the wall's thickness and batter (degrees).
	var rise: float = 0.0
	var depth: float = 0.0
	var thick: float = 0.0
	var batter_deg: float = 0.0
	## How far behind the line the wall's top middle stands, metres: the upper level's front edge.
	var top_back: float = 0.0
	## Each wall run: its piece, its frame, and its start and end along the line, metres.
	var walls: Array[AshlarWall] = []
	var frames: Array[Transform3D] = []
	var runs: Array[Vector2] = []
	## Each declared stair's piece, by the order declared.
	var stairs: Array[PlaceKitStairs] = []
	## The triangles the earth and the stairs' cheeks made.
	var earth_triangles: int = 0
	## Each stair's cheek as its low and high corners in the line's frame (along, up, out), metres.
	var cheeks: PackedVector3Array = PackedVector3Array()


var _knobs: PlaceKitStairKnobs = null
var _wall_knobs: PlaceKitWallKnobs = null
var _plan: Plan = null


## Makes a terrace laid by `knobs` and `wall_knobs`, held to `budgets`.
func _init(knobs: PlaceKitStairKnobs, wall_knobs: PlaceKitWallKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_wall_knobs = wall_knobs


## Builds a terrace named `piece_name`: a retaining wall `rise` high along the line `a` to `b` and the
## upper level behind it. `params` may add `depth`, `stairs`, `base`, `thick` and `shader`. Returns
## how many triangles its earth made.
func terrace(builder: PlaceBuilder, a: Vector3, b: Vector3, rise: float, piece_name: StringName,
		params: Dictionary = {}) -> int:
	var all: Dictionary = params.duplicate()
	all["a"] = a
	all["b"] = b
	all["rise"] = rise
	return build(builder, Transform3D.IDENTITY, all, Detail.NEAR, piece_name)


## Builds the retaining wall named `piece_name`, `height` high along the line `a` to `b`. `params`
## may add `thick`, `batter_deg` and `shader`. Returns how many triangles it made.
func retaining_wall(builder: PlaceBuilder, a: Vector3, b: Vector3, height: float, piece_name: StringName,
		params: Dictionary = {}) -> int:
	_plan = _line_plan(a, b, height, params)
	return _wall_run(builder, _plan, 0.0, _plan.length, piece_name, params)


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the square metres of the earth's and the cheeks' laid faces: what its budget is counted in.
func measure(params: Dictionary) -> float:
	var plan: Plan = _line_plan(Vector3(params.get("a", Vector3.ZERO)), Vector3(params.get("b", Vector3.ZERO)),
			float(params.get("rise", 0.0)), params)
	var lo_hi: Array[Vector3] = _earth_box(plan, params)
	var area: float = PlaceKitStairs.mass_area(lo_hi[0], lo_hi[1])
	for row: Variant in params.get("stairs", []):
		var cheek: Array[Vector3] = _cheek_box(plan, params, row as Dictionary)
		area += PlaceKitStairs.mass_area(cheek[0], cheek[1])
	return area


## Returns the plan of the terrace or retaining wall last built, or null before the first.
func last_plan() -> Plan:
	return _plan


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitStairKnobs = _knobs
	var a: Vector3 = frame * Vector3(params.get("a", Vector3.ZERO))
	var b: Vector3 = frame * Vector3(params.get("b", Vector3.ZERO))
	var rise: float = float(params.get("rise", 0.0))
	var plan: Plan = _line_plan(a, b, rise, params)
	_plan = plan
	var length: float = Vector3(b.x - a.x, 0.0, b.z - a.z).length()
	if rise <= EPS or length <= EPS:
		builder.add_problem("kit terrace '%s': no rise or no line" % piece_name)
		return 0
	if plan.depth < k.level_depth_min - EPS:
		builder.add_problem("kit terrace '%s': its level is %.2f m deep, under level_depth_min %.2f m"
				% [piece_name, plan.depth, k.level_depth_min])
		return 0
	# The gaps the declared stairs climb through, in order along the line. A stair's open side (toward
	# the line's start) is tucked `back_tuck` into the wall's end; that tuck is walked (story 091), so
	# the gap opens over it too, or the wall's end would stand over a walked tread.
	var wear: PlaceWearKnobs = builder.wear_knobs()
	var tuck: float = wear.back_tuck if wear != null else 0.0
	var gaps: Array[Vector2] = []
	for row: Variant in params.get("stairs", []):
		var at: float = float((row as Dictionary).get("at", -1.0))
		var half: float = float((row as Dictionary).get("width", 0.0)) * 0.5
		gaps.append(Vector2(at - half - tuck, at + half))
	gaps.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
	var x: float = 0.0
	for gap: Vector2 in gaps:
		if gap.x < -EPS or gap.y > length + EPS or gap.x < x - EPS or gap.y - gap.x <= EPS:
			builder.add_problem("kit terrace '%s': a stair from %.2f to %.2f m along the line is off its %.2f m or overlaps another"
					% [piece_name, gap.x, gap.y, length])
			return 0
		x = gap.y
	x = 0.0
	var i: int = 0
	for gap: Vector2 in gaps + [Vector2(length, length)]:
		if gap.x - x > EPS:
			_wall_run(builder, plan, x, gap.x, StringName("%s/wall_%d" % [piece_name, i]), params)
			i += 1
		x = gap.y
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var box: Array[Vector3] = _earth_box(plan, params)
	plan.earth_triangles = PlaceKitStairs.mass(builder, shader, plan.origin, plan.along, plan.out, box[0], box[1], k.face_step)
	for row: Variant in params.get("stairs", []):
		var cheek: Array[Vector3] = _cheek_box(plan, params, row as Dictionary)
		plan.cheeks.append_array(PackedVector3Array(cheek))
		plan.earth_triangles += PlaceKitStairs.mass(builder, shader, plan.origin, plan.along, plan.out, cheek[0], cheek[1],
				k.face_step)
	for j: int in gaps.size():
		var stair: PlaceKitStairs = PlaceKitStairs.new(k, _budgets)
		var at: float = (gaps[j].x + tuck + gaps[j].y) * 0.5
		var run: float = _stair_run(rise)
		var head: Vector3 = plan.origin + plan.along * at - plan.out * plan.top_back
		stair.stairs(builder, head + plan.out * run, head + Vector3.UP * rise, gaps[j].y - gaps[j].x - tuck,
				StringName("%s/stair_%d" % [piece_name, j]),
				{"against": plan.along, "open_tucked": true, "shader": shader})
		plan.stairs.append(stair)
	return plan.earth_triangles


# The line's figures: where it starts, its directions, the wall's thickness and batter, and how far
# back the wall's top middle stands.
func _line_plan(a: Vector3, b: Vector3, rise: float, params: Dictionary) -> Plan:
	var plan: Plan = Plan.new()
	var flat: Vector3 = Vector3(b.x - a.x, 0.0, b.z - a.z)
	plan.origin = a
	plan.length = flat.length()
	plan.along = flat.normalized() if flat.length() > EPS else Vector3.RIGHT
	plan.out = plan.along.cross(Vector3.UP)
	plan.rise = rise
	plan.depth = float(params.get("depth", _knobs.level_depth_min))
	plan.thick = float(params.get("thick", _knobs.wall_thick))
	plan.batter_deg = float(params.get("batter_deg", _knobs.batter_deg))
	plan.top_back = plan.thick * 0.5 + rise * tan(deg_to_rad(plan.batter_deg))
	return plan


# The earth's box in the line's frame (along, up, out): from the wall's top middle `depth` back, from
# `base` less `mass_sink` up to `rise`.
func _earth_box(plan: Plan, params: Dictionary) -> Array[Vector3]:
	var base: float = float(params.get("base", plan.origin.y)) - plan.origin.y - _knobs.mass_sink
	return [Vector3(0.0, base, -plan.top_back - plan.depth), Vector3(plan.length, plan.rise, -plan.top_back)]


# The run in plan of a terrace stair climbing `rise`: its steps at `going` and its landings.
func _stair_run(rise: float) -> float:
	var count: int = maxi(1, roundi(rise / _knobs.riser))
	var flights: int = ceili(float(count) / _knobs.flight_risers_max)
	return count * _knobs.going + (flights - 1) * _knobs.landing_depth


# The cheek of the stair `row` declares, in the line's frame (along, up, out): `thick` wide beside the
# stair's back (toward the line's end), from the wall's top middle out to the stair's foot, from the
# earth's foot up to the upper level.
func _cheek_box(plan: Plan, params: Dictionary, row: Dictionary) -> Array[Vector3]:
	var back: float = float(row.get("at", 0.0)) + float(row.get("width", 0.0)) * 0.5
	var base: float = _earth_box(plan, params)[0].y
	return [Vector3(back, base, -plan.top_back), Vector3(back + plan.thick, plan.rise, _stair_run(plan.rise) - plan.top_back)]


# Builds one run of the retaining wall from `x0` to `x1` along the plan's line, recording it.
func _wall_run(builder: PlaceBuilder, plan: Plan, x0: float, x1: float, wall_name: StringName,
		params: Dictionary) -> int:
	var wall: AshlarWall = AshlarWall.new(_wall_knobs, _budgets)
	var frame: Transform3D = Transform3D(Basis(plan.along, Vector3.UP, plan.out),
			plan.origin + plan.along * x0 - plan.out * (plan.thick * 0.5))
	var made: int = wall.build(builder, frame, {"length": x1 - x0, "height": plan.rise, "thick": plan.thick,
			"front_only": true, "batter_deg": plan.batter_deg,
			"shader": StringName(str(params.get("shader", DEFAULT_SHADER)))}, Detail.NEAR, wall_name)
	plan.walls.append(wall)
	plan.frames.append(frame)
	plan.runs.append(Vector2(x0, x1))
	return made
