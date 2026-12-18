## The kit's tower (place pipeline story 044): `tower(builder, at, plan, height, floors)`, a square or
## oblong tower of the house wall's coursed rubble (`PlaceKitRubbleWall`, lead ruling 2), built floor
## by floor as rooms (story 009), with a crown of merlons whose top profile is lean, broken or
## stepped by seed (lead ruling 3). `PlaceKitKeep` is the same piece with the `keep` group's figures.
##
## **Shell.** Four rubble walls run the full height on the place's axes (the front and back walls
## through, with dressed corner stones at both ends; the sides between them), `wall_thick` through.
## Floor k's top stands at k storeys (`height` / `floors`, or `floor_height` from data when no height
## is given); the roof walk is the top of the last. Each floor above the ground is a slab
## `floor_thick` deep between the walls' inner faces, holed where the stair from the floor below comes
## up; the roof slab is holed the same way, a hatch to the open-air roof walk. A door at the house
## door's size goes through the left (-x) wall into the ground floor; loopholes stack in shared columns
## (`loopholes_per_side` a wall a floor, or as many as fit their span, each in an equal cell at least
## `loophole_width` and `pier_min` long;
## none beside the door on the ground floor), on the side walls between the stair lanes and on the
## front and back walls clear of the stairs.
##
## **Rooms.** Floor k is room `<piece_name>/floor_<k>`, its boxes ending at the walls' inner faces,
## from `floor_thick` under its floor's top (so the slab it stands on, and the stair's sunk plinths,
## are its own) to the underside of the slab over it (the last floor to the roof walk's top). Over
## its stair hole it reaches `head_lip` over the next floor's top (lead ruling 7), so a worn top tread
## crowning over the mark stays in the room it is walked from; that lip runs `head_lip` past the
## stair's head, where the flight's end face meets the slab, and the slab's top over that strip is
## laid in the floor below. Floor k + 1's boxes go round the hole and begin over the lip. Boxes never
## overlap. Each floor's walls lay their inner faces in its room (`back_rooms`); its slab's underside
## and the hole's rims are laid in it. Every opening is declared: the door and loopholes from the room
## current (the open air), each stair hole between the two floors and the hatch to the open air.
##
## **Stairs** (lead ruling 5, not counted in the shell's budget). Each storey is climbed by a one-turn
## kit switchback (`PlaceKitStairs`, its own piece held to `stair_step` a step and `landing` a square
## metre), running along +x from `arrival_depth` in from the left wall, so each head lands on that
## strip. Floors alternate between two lanes, the front (+z) wall's and the back wall's; the upper
## flight of each stands `stair_stand_off` clear of its wall with its treads' tuck, so no face of the
## stair lies in the wall; its landing stands as far clear of the right wall. The plan must hold the
## switchback, its arrival strip, that stand-off and both lanes.
##
## **Crown and profile.** The walls rise `parapet_height` over the roof walk; merlons `merlon_width`
## wide alternate with crenels `crenel_width` wide along each wall (the `rampart` group's figures,
## both stretched alike within `crenel_fit` over the wall's outer length), flush with its face
## (`PlaceKitRubbleWall.push`). The profile is `params` `profile` or drawn from `seed_for` on
## `<piece_name>/profile` (the `profile` group's figures):
## - `lean`: the merlons rise toward a drawn side, by up to `lean_rise` there;
## - `broken`: a drawn stretch of `break_share_min` to `break_share_max` of the crown's run round the
##   tower is gone, cut to `break_depth` under the merlons' top, with a ragged stub (up to `stub_jag`
##   long) at each end; the walls stand whole to that cut and the crown over the rest is laid on them
##   (a stretch of crown shorter than the wall's `face_step` goes with the break);
## - `stepped`: a drawn corner rises `step_rise` over the merlons as a turret block on its two walls,
##   `step_share` of the plan's shorter side long on each.
##
## **Far form** (story 038, lead ruling 4). At `detail` FAR the piece lays nothing in the place: it
## hands the builder a far form (`PlaceBuilder.far_form`, named `piece_name`) and returns its
## triangles. The form is the outer faces of the four walls to the crown's foot (to the cut where a
## broken crown is gone), a cap at the roof walk, and each merlon and stepped block as a box with no
## underside, from the same draws as the full piece, so its top profile is the full piece's. No
## rooms, floors, stairs, openings, courses or wear; `params` may add `far_drawn` (false for the
## twin of a piece that stands in the place, which is measured and never drawn).
##
## Its budget row is `tower` (`keep` for a keep), counting the shell: walls, floors, loopholes, door
## and crown. Refused, by a line in `builder.check()`: no room current, no wear knobs, a floor count
## from 1 to `floors_max` not given, a frame off the place's axes, a storey too low for its loopholes,
## floors thinner than the stair's sunk plinths, a plan too small for its stairs, a crown its merlons
## cannot fit, a break cutting into the roof walk's head lip, an unknown profile.
##
## Example:
## ```
## var tower := PlaceKitTower.new(house_knobs, tower_knobs, stair_knobs, budgets)
## tower.tower(builder, Vector3(30, 0, 12), Vector2(10, 10), 18.0, 5, &"hill_town/watch")
## ```
class_name PlaceKitTower
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"tower"
## The top profiles a crown may take.
const PROFILES: Array[StringName] = [&"lean", &"broken", &"stepped"]
## The tolerance on a position, metres, and on the frame's axes.
const EPS: float = 1e-4
## The sides a lean may rise toward, in the tower's own axes.
const LEAN_SIDES: Array[Vector3] = [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]
## The corners a step may rise at, as signs of x and z in the tower's own axes.
const STEP_CORNERS: Array[Vector2] = [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)]
## A crown piece shorter than this, metres, is not laid.
const SLIVER: float = 0.05

var _house: PlaceKitHouseKnobs = null
var _knobs: PlaceKitTowerKnobs = null
var _stair_knobs: PlaceKitStairKnobs = null
var _stairs: PlaceKitStairs = null
var _room_names: Array[StringName] = []
var _hole_rects: Array[Rect2] = []
var _tops: PackedFloat64Array = PackedFloat64Array()
var _plans: Array[PlaceKitStairs.Plan] = []
var _profile: StringName = &""
var _stair_triangles: int = 0
var _crown_top: float = 0.0
var _inner: Rect2 = Rect2()


## Makes a tower of the house wall's rubble (`house`), sized by `knobs`, climbed by stairs laid by
## `stair_knobs`, and held to `budgets`.
func _init(house: PlaceKitHouseKnobs, knobs: PlaceKitTowerKnobs, stair_knobs: PlaceKitStairKnobs,
		budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_house = house
	_knobs = knobs
	_stair_knobs = stair_knobs
	_stairs = PlaceKitStairs.new(stair_knobs, budgets)


## Builds tower `piece_name` with its ground's middle at `at`, its outer plan `plan` (x by z metres),
## `floors` floors in `height` metres to its roof walk (`floors` times `floor_height` when `height` is
## 0). `params` may add `profile` and `shader`. Returns the shell's triangles.
func tower(builder: PlaceBuilder, at: Vector3, plan: Vector2, height: float, floors: int, piece_name: StringName,
		params: Dictionary = {}) -> int:
	var all: Dictionary = params.duplicate()
	all["plan"] = plan
	all["height"] = height
	all["floors"] = floors
	return build(builder, Transform3D(Basis.IDENTITY, at), all, Detail.NEAR, piece_name)


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the room of each floor of the piece last built, the ground floor first.
func floor_rooms() -> Array[StringName]:
	return _room_names.duplicate()


## Returns each floor's stair hole in the piece's own plan (x and z about its middle), with its lip:
## the hole in the slab over floor k is entry k, the last the roof's hatch.
func hole_rects() -> Array[Rect2]:
	return _hole_rects.duplicate()


## Returns the inner faces' rectangle in the piece's own plan (x and z about its middle).
func inner_rect() -> Rect2:
	return _inner


## Returns each floor's top over the ground, the ground floor's (0) first and the roof walk's last.
func floor_tops() -> PackedFloat64Array:
	return _tops.duplicate()


## Returns the plan of each storey's stair of the piece last built, the ground floor's first.
func stair_plans() -> Array[PlaceKitStairs.Plan]:
	return _plans.duplicate()


## Returns the triangles the stairs of the piece last built made (flights, landings and plinths),
## which its own budget does not count (lead ruling 5).
func stair_triangles() -> int:
	return _stair_triangles


## Returns the top profile of the piece last built: one of `PROFILES`.
func profile() -> StringName:
	return _profile


## Returns the height of the merlons' top over the ground (before a lean or step).
func crown_top() -> float:
	return _crown_top


## The group of `place_kit_tower_knobs.json` the piece reads. A keep says its own.
func _group() -> StringName:
	return &"tower"


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	_room_names.clear()
	_hole_rects.clear()
	_plans.clear()
	_tops = PackedFloat64Array()
	_profile = &""
	_stair_triangles = 0
	if detail == Detail.FAR:
		return _build_far(builder, frame, params, piece_name)
	var head: String = "kit %s '%s':" % [_group(), piece_name]
	var plan: Vector2 = Vector2(params.get("plan", params.get("footprint", Vector2.ZERO)))
	var floors: int = int(params.get("floors", 0))
	var height: float = float(params.get("height", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var outside: StringName = builder.current_room()
	var wear: PlaceWearKnobs = builder.wear_knobs()
	if outside == &"" or wear == null:
		builder.add_problem("%s a %s needs the room it stands in current and wear knobs set" % [head, _group()])
		return 0
	if floors < 1 or floors > int(_f(&"floors_max")):
		builder.add_problem("%s %d floors is not from 1 to floors_max %d" % [head, floors, int(_f(&"floors_max"))])
		return 0
	var x_axis: Vector3 = frame.basis.x
	if not frame.basis.y.is_equal_approx(Vector3.UP) or absf(x_axis.length() - 1.0) > EPS \
			or (absf(absf(x_axis.x) - 1.0) > EPS and absf(absf(x_axis.z) - 1.0) > EPS):
		builder.add_problem("%s its rooms are boxes on the place's axes, so it stands on them, not on %s" % [head, frame.basis])
		return 0
	var storey: float = height / floors if height > 0.0 else _f(&"floor_height")
	var ft: float = _f(&"floor_thick")
	var lip: float = _f(&"head_lip")
	if storey < _f(&"loophole_head") + _w(&"lintel_height") + ft:
		builder.add_problem("%s a storey of %.2f m cannot hold its loopholes, lintels and floor" % [head, storey])
		return 0
	if ft < _stair_knobs.mass_sink - EPS:
		builder.add_problem("%s floor_thick %.2f m is under the stair's mass_sink %.2f m" % [head, ft, _stair_knobs.mass_sink])
		return 0
	var t: float = _f(&"wall_thick")
	var w: float = _f(&"stair_width")
	var steps: int = maxi(1, roundi(storey / (_stair_knobs.riser * 2.0)))
	var reach: float = steps * _stair_knobs.going + _stair_knobs.landing_depth
	var lane: float = 2.0 * w + _stair_knobs.flight_gap + wear.back_tuck + _f(&"stair_stand_off")
	var hx: float = plan.x * 0.5
	var hz: float = plan.y * 0.5
	var ix: float = hx - t
	var iz: float = hz - t
	var x0: float = -ix + _f(&"arrival_depth")
	if x0 + reach + _f(&"stair_stand_off") > ix + EPS or 2.0 * lane > 2.0 * iz + EPS:
		builder.add_problem(("%s a plan of %.2f by %.2f m is too small: its stairs need %.2f m inside along x (arrival"
				+ " strip and switchback) and %.2f m across (two lanes); it has %.2f by %.2f m") % [head, plan.x, plan.y,
				x0 + reach + _f(&"stair_stand_off") + ix, 2.0 * lane, 2.0 * ix, 2.0 * iz])
		return 0
	_inner = Rect2(-ix, -iz, 2.0 * ix, 2.0 * iz)

	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/profile" % piece_name)))
	var drawn: StringName = PROFILES[mini(int(draws.next() * PROFILES.size()), PROFILES.size() - 1)]
	var asked: StringName = StringName(str(params.get("profile", "")))
	if asked != &"" and not PROFILES.has(asked):
		builder.add_problem("%s profile '%s' is not one of %s" % [head, asked, PROFILES])
		return 0
	var pick: Dictionary = {"lean_side": mini(int(draws.next() * 4.0), 3), "break_start": draws.next(),
			"break_share": draws.between(_p(&"break_share_min"), _p(&"break_share_max")),
			"step_corner": mini(int(draws.next() * 4.0), 3), "stubs": PackedFloat64Array([draws.next(), draws.next()])}
	var profile_kind: StringName = asked if asked != &"" else drawn
	for k: int in floors + 1:
		_tops.append(k * storey)
	var roof: float = _tops[floors]
	var top: float = roof + _r(&"parapet_height")
	_crown_top = top + _r(&"merlon_height")
	var cut: float = _crown_top - _p(&"break_depth") if profile_kind == &"broken" else top
	if profile_kind == &"broken" and (cut < roof + 2.0 * lip - EPS or cut >= top - SLIVER):
		builder.add_problem("%s a break %.2f m deep leaves the walls %.2f m over the roof walk, not from %.2f to under %.2f m"
				% [head, _p(&"break_depth"), cut - roof, 2.0 * lip, top - roof])
		return 0

	# Holes and rooms.
	for k: int in floors:
		var zs: Vector2 = Vector2(iz - lane, iz) if k % 2 == 0 else Vector2(-iz, -iz + lane)
		_hole_rects.append(Rect2(x0 - lip, zs.x, minf(reach, ix - x0) + lip, zs.y - zs.x))
	var room_tops: PackedFloat64Array = PackedFloat64Array()
	for k: int in floors:
		room_tops.append(_tops[k + 1] - ft if k < floors - 1 else roof)
		_room_names.append(StringName("%s/floor_%d" % [piece_name, k]))
	for k: int in floors:
		var bottom: float = _tops[k] - ft
		var below: Rect2 = _hole_rects[k - 1] if k > 0 else Rect2()
		var boxes: Array[AABB] = []
		for r: Rect2 in _around(_inner, below):
			boxes.append(_box(frame, r, bottom, room_tops[k]))
		if k > 0:
			boxes.append(_box(frame, below, _tops[k] + lip, room_tops[k]))
		boxes.append(_box(frame, _hole_rects[k], room_tops[k], _tops[k + 1] + lip))
		builder.room(_room_names[k], boxes)
	builder.room(outside)

	# Walls, openings and crown.
	var made: int = 0
	var joints: PackedFloat64Array = PlaceKitRubbleWall.courses(top, _w(&"course_min"), _w(&"course_max"),
			PlaceKitDraws.new(builder.seed_for(StringName("%s/courses" % piece_name))))
	var bands: Array = []
	for k: int in floors:
		bands.append({"room": String(_room_names[k]), "top": room_tops[k]})
	var walls: Array[Dictionary] = [
		{"name": "front", "local": Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(-hx, 0.0, hz - t * 0.5)),
				"length": plan.x, "outer": plan.x, "offset": 0.0, "through": true},
		{"name": "right", "local": Transform3D(Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT), Vector3(hx - t * 0.5, 0.0, iz)),
				"length": 2.0 * iz, "outer": plan.y, "offset": t, "through": false},
		{"name": "back", "local": Transform3D(Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD), Vector3(hx, 0.0, -hz + t * 0.5)),
				"length": plan.x, "outer": plan.x, "offset": 0.0, "through": true},
		{"name": "left", "local": Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(-hx + t * 0.5, 0.0, -iz)),
				"length": 2.0 * iz, "outer": plan.y, "offset": t, "through": false},
	]
	var spans: Dictionary = {"front": _longer(Vector2(-ix, x0 - lip), Vector2(x0 + reach, ix)),
			"right": Vector2(-iz + lane, iz - lane), "left": Vector2(-iz + lane, iz - lane)}
	spans["back"] = spans["front"]
	var perimeter: float = 2.0 * (plan.x + plan.y)
	var break_from: float = float(pick["break_start"]) * perimeter
	var break_to: float = break_from + float(pick["break_share"]) * perimeter
	var along_perimeter: float = 0.0
	var wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house, _budgets)
	for wd: Dictionary in walls:
		var wname: String = wd["name"]
		var local: Transform3D = wd["local"]
		var length: float = wd["length"]
		var through: bool = wd["through"]
		var wall_frame: Transform3D = frame * local
		var openings: Array = []
		var rooms_of: Array[StringName] = []
		if wname == "left":
			openings.append({"at": iz, "width": _house.figure(&"door", &"width"), "sill": 0.0,
					"head": _house.figure(&"door", &"height"), "recess": 0.0})
			rooms_of.append(_room_names[0])
		var span: Vector2 = spans[wname]
		for k: int in floors:
			if wname == "left" and k == 0:
				continue
			var fit: int = floori((span.y - span.x) / (_f(&"loophole_width") + _w(&"pier_min")) + EPS)
			for x: float in _spread(span.x, span.y, clampi(fit, 0, int(_f(&"loopholes_per_side")))):
				var a: float = x + iz
				match wname:
					"front":
						a = x + hx
					"back":
						a = hx - x
					"right":
						a = iz - x
				openings.append({"at": a, "width": _f(&"loophole_width"), "sill": _tops[k] + _f(&"loophole_sill"),
						"head": _tops[k] + _f(&"loophole_head"), "recess": 0.0})
				rooms_of.append(_room_names[k])
		var wall_params: Dictionary = {"length": length, "height": cut, "thick": t, "courses": _joints_to(joints, cut),
				"shader": shader, "openings": openings, "back_rooms": bands, "ends": through, "quoin_start": through,
				"quoin_end": through}
		if through:
			wall_params["back_from"] = t
			wall_params["back_to"] = length - t
		var laid: int = wall.build(builder, wall_frame, wall_params, detail, StringName("%s/%s" % [piece_name, wname]))
		if laid == 0:
			return made
		made += laid
		var rects: Array[OpeningRect] = wall.opening_rects()
		for i: int in rects.size():
			builder.opening(outside, rooms_of[i], rects[i])
		# The crown's run on this wall, in its own along: broken stretches, raised stretches, merlons.
		var offset: float = wd["offset"]
		var gone: Array[Vector2] = []
		if profile_kind == &"broken":
			for shift: float in [0.0, -perimeter]:
				var lo: float = maxf(break_from + shift - along_perimeter - offset, 0.0)
				var hi: float = minf(break_to + shift - along_perimeter - offset, length)
				if hi - lo > SLIVER:
					gone.append(Vector2(lo, hi))
		var raised: Array[Vector2] = []
		if profile_kind == &"stepped":
			var corner: Vector2 = STEP_CORNERS[int(pick["step_corner"])]
			var share: float = _p(&"step_share") * minf(plan.x, plan.y)
			for e: int in 2:
				var end_point: Vector3 = local * Vector3(-offset if e == 0 else length + offset, 0.0, 0.0)
				if signf(end_point.x) == corner.x and signf(end_point.z) == corner.y:
					raised.append(Vector2(0.0, share - offset) if e == 0 else Vector2(length - share + offset, length))
		made += _crown(builder, shader, wall, wall_frame, local, wd, gone, raised, cut, top, pick, plan, joints,
				detail, StringName("%s/%s" % [piece_name, wname]), profile_kind)
		along_perimeter += float(wd["outer"])

	# Floors, slabs and the openings between floors.
	builder.room(_room_names[0])
	made += _grid(builder, shader, frame, _inner, 0.0, 1.0)
	for k: int in range(1, floors + 1):
		var hole: Rect2 = _hole_rects[k - 1]
		var lower: StringName = _room_names[k - 1]
		var upper: StringName = _room_names[k] if k < floors else outside
		var y: float = _tops[k]
		var true_hole: Rect2 = Rect2(hole.position.x + lip, hole.position.y, hole.size.x - lip, hole.size.y)
		var lip_strip: Rect2 = Rect2(hole.position.x, hole.position.y, lip, hole.size.y)
		builder.room(upper)
		for r: Rect2 in _around(_inner, hole):
			made += _grid(builder, shader, frame, r, y, 1.0)
		builder.room(lower)
		made += _grid(builder, shader, frame, lip_strip, y, 1.0)
		for r: Rect2 in _around(_inner, true_hole):
			made += _grid(builder, shader, frame, r, y - ft, -1.0)
		made += _rims(builder, shader, frame, true_hole, y - ft, y)
		var rect: OpeningRect = OpeningRect.new()
		var centre: Vector2 = true_hole.get_center()
		rect.centre = frame * Vector3(centre.x, y, centre.y)
		rect.normal = frame.basis * Vector3.DOWN
		rect.axis_u = frame.basis.x
		rect.axis_v = frame.basis.z
		rect.half_u = true_hole.size.x * 0.5
		rect.half_v = true_hole.size.y * 0.5
		builder.opening(lower, upper, rect)

	# Stairs, each its own piece in the floor it climbs from, their backs held to the tuck (lead
	# ruling 12) so no worn tread runs past the room's inner face. A keep builds them here too.
	var pitch: float = w + _stair_knobs.flight_gap
	for k: int in floors:
		var side: float = 1.0 if k % 2 == 0 else -1.0
		var z1: float = side * (iz - _f(&"stair_stand_off") - wear.back_tuck - w * 0.5)
		builder.room(_room_names[k])
		_stair_triangles += _stairs.switchback(builder, frame * Vector3(x0, _tops[k], z1 - side * pitch),
				frame * Vector3(x0, _tops[k + 1], z1), w, 1, StringName("%s/stair_%d" % [piece_name, k]),
				{"along": frame.basis.x, "shader": shader, "back_held": true})
		var stair_plan: PlaceKitStairs.Plan = _stairs.last_plan()
		if stair_plan == null:
			break
		_stair_triangles += stair_plan.mass_triangles
		_plans.append(stair_plan)
	builder.room(outside)
	_profile = profile_kind
	return made


# The far form: see the header. The draws are taken in the order `_build` takes them, so the crown
# is the full piece's.
func _build_far(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, piece_name: StringName) -> int:
	var head: String = "kit %s '%s':" % [_group(), piece_name]
	var plan: Vector2 = Vector2(params.get("plan", params.get("footprint", Vector2.ZERO)))
	var floors: int = int(params.get("floors", 0))
	var height: float = float(params.get("height", 0.0))
	if floors < 1 or floors > int(_f(&"floors_max")) or plan.x <= 0.0 or plan.y <= 0.0:
		builder.add_problem("%s a far form takes 1 to floors_max %d floors on a plan above 0, not %d floors on %s"
				% [head, int(_f(&"floors_max")), floors, plan])
		return 0
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/profile" % piece_name)))
	var drawn: StringName = PROFILES[mini(int(draws.next() * PROFILES.size()), PROFILES.size() - 1)]
	var asked: StringName = StringName(str(params.get("profile", "")))
	if asked != &"" and not PROFILES.has(asked):
		builder.add_problem("%s profile '%s' is not one of %s" % [head, asked, PROFILES])
		return 0
	var pick: Dictionary = {"lean_side": mini(int(draws.next() * 4.0), 3), "break_start": draws.next(),
			"break_share": draws.between(_p(&"break_share_min"), _p(&"break_share_max")),
			"step_corner": mini(int(draws.next() * 4.0), 3), "stubs": PackedFloat64Array([draws.next(), draws.next()])}
	var profile_kind: StringName = asked if asked != &"" else drawn
	var storey: float = height / floors if height > 0.0 else _f(&"floor_height")
	var roof: float = floors * storey
	var top: float = roof + _r(&"parapet_height")
	_crown_top = top + _r(&"merlon_height")
	var cut: float = _crown_top - _p(&"break_depth") if profile_kind == &"broken" else top
	var t: float = _f(&"wall_thick")
	var hx: float = plan.x * 0.5
	var hz: float = plan.y * 0.5
	# Each wall's outer run, in the order `_build` goes round: its start, its direction, its outward
	# side, its outer length, and how far in from its ends its own wall begins.
	var runs: Array[Array] = [[Vector3(-hx, 0.0, hz), Vector3.RIGHT, Vector3.BACK, plan.x, 0.0],
			[Vector3(hx, 0.0, hz), Vector3.FORWARD, Vector3.RIGHT, plan.y, t],
			[Vector3(hx, 0.0, -hz), Vector3.LEFT, Vector3.FORWARD, plan.x, 0.0],
			[Vector3(-hx, 0.0, -hz), Vector3.BACK, Vector3.LEFT, plan.y, t]]
	var perimeter: float = 2.0 * (plan.x + plan.y)
	var break_from: float = float(pick["break_start"]) * perimeter
	var break_to: float = break_from + float(pick["break_share"]) * perimeter
	var merlon: float = _r(&"merlon_width")
	var crenel: float = _r(&"crenel_width")
	var lean_side: Vector3 = LEAN_SIDES[int(pick["lean_side"])]
	var extent: float = absf(lean_side.dot(Vector3(hx, 0.0, hz)))
	var corner: Vector2 = STEP_CORNERS[int(pick["step_corner"])]
	var share: float = _p(&"step_share") * minf(plan.x, plan.y)
	var out: PackedVector3Array = PackedVector3Array()
	var along_perimeter: float = 0.0
	for run: Array in runs:
		var start: Vector3 = run[0]
		var dir: Vector3 = run[1]
		var side: Vector3 = run[2]
		var outer: float = run[3]
		var offset: float = run[4]
		var stands: Array[Vector2] = [Vector2(offset, outer - offset)]
		if profile_kind == &"broken":
			for shift: float in [0.0, -perimeter]:
				var lo: float = maxf(break_from + shift - along_perimeter, offset)
				var hi: float = minf(break_to + shift - along_perimeter, outer - offset)
				if hi - lo <= SLIVER:
					continue
				var next: Array[Vector2] = []
				for s: Vector2 in stands:
					if lo - s.x > SLIVER:
						next.append(Vector2(s.x, minf(lo, s.y)))
					if s.y - hi > SLIVER:
						next.append(Vector2(maxf(hi, s.x), s.y))
				stands = next
			var kept: Array[Vector2] = []
			for s: Vector2 in stands:
				if s.y - s.x >= _w(&"face_step") - EPS:
					kept.append(s)
			stands = kept
		var raised: Array[Vector2] = []
		if profile_kind == &"stepped":
			for e: int in 2:
				var end_point: Vector3 = start + dir * (outer if e == 1 else 0.0) - side * t * 0.5
				if signf(end_point.x) == corner.x and signf(end_point.z) == corner.y:
					raised.append(Vector2(offset, share) if e == 0 else Vector2(outer - share, outer - offset))
		_far_face(out, start, start + dir * outer, start + dir * outer + Vector3.UP * cut, start + Vector3.UP * cut, side)
		if cut < top - SLIVER:
			for s: Vector2 in stands:
				_far_face(out, start + dir * s.x + Vector3.UP * cut, start + dir * s.y + Vector3.UP * cut,
						start + dir * s.y + Vector3.UP * top, start + dir * s.x + Vector3.UP * top, side)
		var count: int = maxi(1, roundi((outer + crenel) / (merlon + crenel)))
		var stretch: float = outer / (count * merlon + (count - 1) * crenel)
		if absf(stretch - 1.0) > _r(&"crenel_fit") + EPS:
			builder.add_problem("kit %s '%s': its crown is %.2f m; no count of merlons fits it within crenel_fit (%d stretch %.3f)"
					% [_group(), piece_name, outer, count, stretch])
			return 0
		for m: int in count:
			var a: float = maxf(m * (merlon + crenel) * stretch, offset)
			var b: float = minf(m * (merlon + crenel) * stretch + merlon * stretch, outer - offset)
			if b - a <= SLIVER or _hits(a, b, raised):
				continue
			var stood: bool = false
			for s: Vector2 in stands:
				stood = stood or (a >= s.x - EPS and b <= s.y + EPS)
			if not stood:
				continue
			var rise: float = 0.0
			if profile_kind == &"lean":
				var mid: Vector3 = start + dir * (a + b) * 0.5 - side * t * 0.5
				rise = _p(&"lean_rise") * clampf((mid.dot(lean_side) / extent + 1.0) * 0.5, 0.0, 1.0)
			_far_block(out, start, dir, side, Vector2(a, b), Vector2(top, top + _r(&"merlon_height") + rise), t)
		for r: Vector2 in raised:
			_far_block(out, start, dir, side, r, Vector2(top, top + _r(&"merlon_height") + _p(&"step_rise")), t)
		along_perimeter += outer
	_far_face(out, Vector3(-hx, roof, -hz), Vector3(hx, roof, -hz), Vector3(hx, roof, hz), Vector3(-hx, roof, hz), Vector3.UP)
	for i: int in out.size():
		out[i] = frame * out[i]
	builder.far_form(piece_name, out, bool(params.get("far_drawn", true)))
	_profile = profile_kind
	return out.size() / 3


# Appends the quad `a`, `b`, `c`, `d` (round it) to `out` as two triangles facing `outward`
# (clockwise seen from there, as the far layers are wound).
static func _far_face(out: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3) -> void:
	if (b - a).cross(c - a).dot(outward) > 0.0:
		out.append_array(PackedVector3Array([a, d, c, a, c, b]))
	else:
		out.append_array(PackedVector3Array([a, b, c, a, c, d]))


# Appends a box with no underside to `out`: `along` (from, to) on the run from `start` along `dir`,
# `heights` (foot, top), `depth` in from the run's outer face on `side`.
static func _far_block(out: PackedVector3Array, start: Vector3, dir: Vector3, side: Vector3, along: Vector2,
		heights: Vector2, depth: float) -> void:
	var p: Array[Vector3] = []
	for inward: float in [0.0, depth]:
		for s: float in [along.x, along.y]:
			for y: float in [heights.x, heights.y]:
				p.append(start + dir * s + Vector3.UP * y - side * inward)
	_far_face(out, p[0], p[2], p[3], p[1], side)
	_far_face(out, p[4], p[6], p[7], p[5], -side)
	_far_face(out, p[1], p[3], p[7], p[5], Vector3.UP)
	_far_face(out, p[0], p[1], p[5], p[4], -dir)
	_far_face(out, p[2], p[3], p[7], p[6], dir)


# The crown on one wall: for a broken crown, the crown's courses laid on the cut walls where the
# break is not, with a stub at each end of the break; the merlons (risen by a lean) where the crown
# stands and no step rises; a stepped corner's raised block.
func _crown(builder: PlaceBuilder, shader: StringName, wall: PlaceKitRubbleWall, wall_frame: Transform3D,
		local: Transform3D, wd: Dictionary, gone: Array[Vector2], raised: Array[Vector2], cut: float, top: float,
		pick: Dictionary, plan: Vector2, joints: PackedFloat64Array, detail: Detail, piece_name: StringName,
		profile_kind: StringName) -> int:
	var made: int = 0
	var length: float = wd["length"]
	var t: float = _f(&"wall_thick")
	var through: bool = wd["through"]
	# The pieces the merlons stand on: [from, to, the wall that pushes their face, its start].
	var bases: Array = []
	if gone.is_empty():
		bases.append([0.0, length, wall, 0.0])
	else:
		var stands: Array[Vector2] = [Vector2(0.0, length)]
		for g: Vector2 in gone:
			var next: Array[Vector2] = []
			for s: Vector2 in stands:
				if g.x - s.x > SLIVER:
					next.append(Vector2(s.x, minf(g.x, s.y)))
				if s.y - g.y > SLIVER:
					next.append(Vector2(maxf(g.y, s.x), s.y))
			stands = next
		# A stand shorter than a face step is too small a wall; the break takes it.
		var kept: Array[Vector2] = []
		for s: Vector2 in stands:
			if s.y - s.x >= _w(&"face_step") - EPS:
				kept.append(s)
		stands = kept
		var crown_joints: PackedFloat64Array = PackedFloat64Array()
		for j: float in joints:
			if j > cut + SLIVER:
				crown_joints.append(j - cut)
		crown_joints.insert(0, 0.0)
		for i: int in stands.size():
			var s: Vector2 = stands[i]
			var crown_wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house, _budgets)
			var at: Transform3D = wall_frame * Transform3D(Basis.IDENTITY, Vector3(s.x, cut, 0.0))
			made += crown_wall.build(builder, at, {"length": s.y - s.x, "height": top - cut, "thick": t,
					"courses": crown_joints, "shader": shader, "quoin_start": through and s.x <= EPS,
					"quoin_end": through and s.y >= length - EPS}, detail, StringName("%s/crown_%d" % [piece_name, i]))
			bases.append([s.x, s.y, crown_wall, s.x])
		for g: int in gone.size():
			for e: int in 2:
				var end_at: float = gone[g].x if e == 0 else gone[g].y
				var beside: bool = false
				for s: Vector2 in stands:
					beside = beside or absf(s.x - end_at) <= EPS or absf(s.y - end_at) <= EPS
				if not beside:
					continue
				var jag: float = _p(&"stub_jag") * (0.5 + 0.5 * float((pick["stubs"] as PackedFloat64Array)[e]))
				var rise: float = (top - cut) * (0.3 + 0.5 * float((pick["stubs"] as PackedFloat64Array)[1 - e]))
				var a: float = end_at if e == 0 else end_at - jag
				made += PlaceKitIron.block(builder, shader, wall_frame, Vector3(a, cut, -t * 0.5),
						Vector3(a + jag, cut + rise, t * 0.5 + wall.push(end_at, cut)), PlaceKitRubbleWall.WHOLE)
	# Merlons, over the wall's outer length, laid where a base stands and no step rises.
	var merlon: float = _r(&"merlon_width")
	var crenel: float = _r(&"crenel_width")
	var outer: float = wd["outer"]
	var offset: float = wd["offset"]
	var count: int = maxi(1, roundi((outer + crenel) / (merlon + crenel)))
	var stretch: float = outer / (count * merlon + (count - 1) * crenel)
	if absf(stretch - 1.0) > _r(&"crenel_fit") + EPS:
		builder.add_problem("kit %s '%s': its crown is %.2f m; no count of merlons fits it within crenel_fit (%d stretch %.3f)"
				% [_group(), piece_name, outer, count, stretch])
		return made
	var lean_side: Vector3 = LEAN_SIDES[int(pick["lean_side"])]
	var extent: float = absf(lean_side.dot(Vector3(plan.x * 0.5, 0.0, plan.y * 0.5)))
	for m: int in count:
		var a: float = maxf(m * (merlon + crenel) * stretch - offset, 0.0)
		var b: float = minf(m * (merlon + crenel) * stretch + merlon * stretch - offset, length)
		if b - a <= SLIVER or _hits(a, b, raised):
			continue
		var base: Array = []
		for bs: Array in bases:
			if a >= float(bs[0]) - EPS and b <= float(bs[1]) + EPS:
				base = bs
		if base.is_empty():
			continue
		var rise: float = 0.0
		if profile_kind == &"lean":
			var mid: Vector3 = local * Vector3((a + b) * 0.5, 0.0, 0.0)
			rise = _p(&"lean_rise") * clampf((mid.dot(lean_side) / extent + 1.0) * 0.5, 0.0, 1.0)
		var pusher: PlaceKitRubbleWall = base[2]
		var front: float = 0.0
		for k: int in 5:
			front = maxf(front, pusher.push(lerpf(a, b, k * 0.25) - float(base[3]), top - (cut if pusher != wall else 0.0)))
		made += PlaceKitIron.block(builder, shader, wall_frame, Vector3(a, top, -t * 0.5),
				Vector3(b, top + _r(&"merlon_height") + rise, t * 0.5 + front), PlaceKitRubbleWall.WHOLE)
	for r: Vector2 in raised:
		var front: float = 0.0
		for k: int in 5:
			front = maxf(front, wall.push(lerpf(r.x, r.y, k * 0.25), top))
		made += PlaceKitIron.block(builder, shader, wall_frame, Vector3(r.x, top, -t * 0.5),
				Vector3(r.y, top + _r(&"merlon_height") + _p(&"step_rise"), t * 0.5 + front), _w(&"face_step"))
	return made


# True when `a` to `b` overlaps any of `stretches`.
func _hits(a: float, b: float, stretches: Array[Vector2]) -> bool:
	for s: Vector2 in stretches:
		if a < s.y - EPS and b > s.x + EPS:
			return true
	return false


# `inner` less `cut` (a rectangle within it), as up to four rectangles; `inner` when `cut` is empty.
static func _around(inner: Rect2, cut: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not cut.has_area():
		out.append(inner)
		return out
	var pieces: Array[Rect2] = [
		Rect2(inner.position.x, inner.position.y, cut.position.x - inner.position.x, inner.size.y),
		Rect2(cut.end.x, inner.position.y, inner.end.x - cut.end.x, inner.size.y),
		Rect2(cut.position.x, inner.position.y, cut.size.x, cut.position.y - inner.position.y),
		Rect2(cut.position.x, cut.end.y, cut.size.x, inner.end.y - cut.end.y),
	]
	for r: Rect2 in pieces:
		if r.size.x > EPS and r.size.y > EPS:
			out.append(r)
	return out


# The box in the place's space over plan rectangle `r` (the piece's own x and z) from `y0` to `y1`.
static func _box(frame: Transform3D, r: Rect2, y0: float, y1: float) -> AABB:
	var box: AABB = AABB(frame * Vector3(r.position.x, y0, r.position.y), Vector3.ZERO)
	for corner: Vector3 in [Vector3(r.end.x, y0, r.position.y), Vector3(r.position.x, y0, r.end.y),
			Vector3(r.end.x, y1, r.end.y), Vector3(r.position.x, y1, r.position.y)]:
		box = box.expand(frame * corner)
	return box


# The longer of the two spans (from, to).
static func _longer(a: Vector2, b: Vector2) -> Vector2:
	return a if a.y - a.x >= b.y - b.x else b


# The middles of `count` equal cells from `lo` to `hi`.
static func _spread(lo: float, hi: float, count: int) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in count:
		out.append(lerpf(lo, hi, (i + 0.5) / count))
	return out


# `joints` (from 0 to over `height`) up to `height`: those under it by half the least course, then it.
func _joints_to(joints: PackedFloat64Array, height: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for j: float in joints:
		if j < height - _w(&"course_min") * 0.5:
			out.append(j)
	out.append(height)
	return out


# A level face over plan rectangle `r` at `y`, facing up (`up` 1) or down (-1), in squares of at
# most the wall's `face_step`, in the room current.
func _grid(builder: PlaceBuilder, shader: StringName, frame: Transform3D, r: Rect2, y: float, up: float) -> int:
	var step: float = _w(&"face_step")
	var nx: int = maxi(1, ceili(r.size.x / step - 1e-6))
	var nz: int = maxi(1, ceili(r.size.y / step - 1e-6))
	var made: int = 0
	for i: int in nx:
		for j: int in nz:
			var x0: float = lerpf(r.position.x, r.end.x, float(i) / nx)
			var x1: float = lerpf(r.position.x, r.end.x, float(i + 1) / nx)
			var z0: float = lerpf(r.position.y, r.end.y, float(j) / nz)
			var z1: float = lerpf(r.position.y, r.end.y, float(j + 1) / nz)
			made += builder.quad(shader, frame * Vector3(x0, y, z0), frame * Vector3(x1, y, z0),
					frame * Vector3(x1, y, z1), frame * Vector3(x0, y, z1), frame.basis.y * up)
	return made


# The rims of a slab round `hole`, from `y0` to `y1`, each facing into the hole, but where the hole
# meets the inner faces, in the room current.
func _rims(builder: PlaceBuilder, shader: StringName, frame: Transform3D, hole: Rect2, y0: float, y1: float) -> int:
	var made: int = 0
	var lo: Vector2 = hole.position
	var hi: Vector2 = hole.end
	if lo.x > _inner.position.x + EPS:
		made += builder.quad(shader, frame * Vector3(lo.x, y0, lo.y), frame * Vector3(lo.x, y0, hi.y),
				frame * Vector3(lo.x, y1, hi.y), frame * Vector3(lo.x, y1, lo.y), frame.basis.x)
	if hi.x < _inner.end.x - EPS:
		made += builder.quad(shader, frame * Vector3(hi.x, y0, lo.y), frame * Vector3(hi.x, y0, hi.y),
				frame * Vector3(hi.x, y1, hi.y), frame * Vector3(hi.x, y1, lo.y), -frame.basis.x)
	if lo.y > _inner.position.y + EPS:
		made += builder.quad(shader, frame * Vector3(lo.x, y0, lo.y), frame * Vector3(hi.x, y0, lo.y),
				frame * Vector3(hi.x, y1, lo.y), frame * Vector3(lo.x, y1, lo.y), frame.basis.z)
	if hi.y < _inner.end.y - EPS:
		made += builder.quad(shader, frame * Vector3(lo.x, y0, hi.y), frame * Vector3(hi.x, y0, hi.y),
				frame * Vector3(hi.x, y1, hi.y), frame * Vector3(lo.x, y1, hi.y), -frame.basis.z)
	return made


func _f(field: StringName) -> float:
	return _knobs.figure(_group(), field)


func _r(field: StringName) -> float:
	return _knobs.figure(&"rampart", field)


func _p(field: StringName) -> float:
	return _knobs.figure(&"profile", field)


func _w(field: StringName) -> float:
	return _house.figure(&"wall", field)
