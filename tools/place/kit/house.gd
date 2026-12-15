## The kit's houses (place pipeline story 047): `house(builder, at, size, frontage_dir, enterable)`
## in three sizes from data (small about 4 by 5 m, medium 6 by 8, large 9 by 12), each four
## `PlaceKitRubbleWall`s (lead ruling 3) with gables front and back, a `PlaceKitRoof` of stone slab
## or thatch, a door at the scale-giver size in the front (street) wall beside its windows (lead
## ruling 2), more windows in the sides and back as the size row says, and its chimneys.
##
## The house stands with its ground at `at`, its front facing `frontage_dir` (flattened), its ridge
## running from front to back. Its outer walls are the size's `front` by `depth`; its courses,
## lean and bulge, the order and spacing of its openings, its covering (when none is asked for),
## its roof's courses and joints and its chimneys' places are seeded from `seed_for` on
## `<piece_name>/house` and its walls' names, so two houses of one size share a footprint and differ
## in detail. Every figure is `place_kit_house_knobs.json`'s (`PlaceKitHouseKnobs`).
##
## Not enterable (the default; which houses are enterable is a design call, story 047): no room;
## every face is laid in the room current (the open air); the walls lay their outer faces only, and
## the door and windows are blind recesses closed by a door leaf and shutters.
##
## Enterable: room `<piece_name>` is declared, one box ending at the walls' inner faces, from the
## ground to the ceiling's underside, so it costs a light layer (story 009). The walls lay their inner
## faces in it up to the ceiling; the floor, the ceiling's underside and the door leaf (open, standing
## into the room) are laid in it; everything else is laid in the room current. The door and windows
## go through, and each is declared as an opening from the room current (in front) to the house,
## the door's first. Its room is a box on the place's axes, so an enterable house faces along x or z.
##
## Its budget is its size's row of `place_kit_budgets.json` (`small_house`, `medium_house`,
## `large_house`), counting every triangle it lays, walls and roof included.
##
## Example:
## ```
## var house := PlaceKitHouse.new(house_knobs, budgets)
## house.house(builder, Vector3(12, 0, 4), &"medium", Vector3.BACK, false, &"hill_town/row_a/3")
## ```
class_name PlaceKitHouse
extends PlaceKitPiece

## How far off a place axis an enterable house's front may face.
const AXIS_TOLERANCE: float = 1e-4

var _knobs: PlaceKitHouseKnobs = null
var _wall: PlaceKitRubbleWall = null
var _roof: PlaceKitRoof = null
var _size: StringName = &""
var _covering: StringName = &""
var _room: StringName = &""
var _door: OpeningRect = null
var _front: Array[OpeningRect] = []
var _all: Array[OpeningRect] = []
var _chimneys: PackedVector3Array = PackedVector3Array()


## Makes a house laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitHouseKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_wall = PlaceKitRubbleWall.new(knobs, budgets)
	_roof = PlaceKitRoof.new(knobs)


## Returns the budget row of the size last built: `small_house`, `medium_house` or `large_house`.
func kind() -> StringName:
	return StringName("%s_house" % _size) if _size != &"" else &""


## Lays house `piece_name` of `size` with its ground at `at` and its front facing `frontage_dir`,
## enterable or not, covered with `covering` (`slab`, `thatch`, or "" to draw one). Returns how many
## triangles it made; 0 when refused.
func house(builder: PlaceBuilder, at: Vector3, size: StringName, frontage_dir: Vector3, enterable: bool = false,
		piece_name: StringName = &"house", covering: StringName = &"") -> int:
	var flat: Vector3 = Vector3(frontage_dir.x, 0.0, frontage_dir.z)
	if flat.length() < AXIS_TOLERANCE:
		builder.add_problem("kit house '%s': its frontage %s is not a direction on the ground" % [piece_name, frontage_dir])
		return 0
	var z: Vector3 = flat.normalized()
	var frame: Transform3D = Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), at)
	return build(builder, frame, {"size": size, "enterable": enterable, "roof": covering}, Detail.NEAR, piece_name)


## Returns the room the house last built declared, or "" when it was not enterable.
func last_room() -> StringName:
	return _room


## Returns the covering of the house last built.
func covering() -> StringName:
	return _covering


## Returns the door's rectangle of the house last built (its normal out of the front), or null.
func door_rect() -> OpeningRect:
	return _door


## Returns the rectangles of the front wall's openings, door and windows, in order along it.
func front_rects() -> Array[OpeningRect]:
	return _front.duplicate()


## Returns the rectangles of every opening of the house last built, the door's first.
func opening_rects() -> Array[OpeningRect]:
	return _all.duplicate()


## Returns the roof piece, which holds the last roof's boards.
func roof_piece() -> PlaceKitRoof:
	return _roof


## Returns the top middle of each chimney of the house last built, in the place's space.
func chimney_tops() -> PackedVector3Array:
	return _chimneys


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, detail: Detail,
		piece_name: StringName) -> int:
	_size = &""
	_room = &""
	_door = null
	_front.clear()
	_all.clear()
	_chimneys = PackedVector3Array()
	var head: String = "kit house '%s':" % piece_name
	var size: StringName = StringName(str(params.get("size", "")))
	if not _knobs.has_size(size):
		builder.add_problem("%s size '%s' is not one of %s" % [head, size, PlaceKitHouseKnobs.SIZES])
		return 0
	var enterable: bool = bool(params.get("enterable", false))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var outside: StringName = builder.current_room()
	if enterable:
		var facing: Vector3 = frame.basis.z.normalized()
		if outside == &"":
			builder.add_problem("%s an enterable house needs the room it stands in to be current" % head)
			return 0
		if absf(absf(facing.x) - 1.0) > AXIS_TOLERANCE and absf(absf(facing.z) - 1.0) > AXIS_TOLERANCE:
			builder.add_problem("%s its room is a box on the place's axes, so an enterable house faces along x or z, not %s"
					% [head, facing])
			return 0
	var draws: PlaceKitDraws = PlaceKitDraws.new(builder.seed_for(StringName("%s/house" % piece_name)))
	var covering_asked: StringName = StringName(str(params.get("roof", "")))
	var share: float = _knobs.figure(&"roof", &"thatch_share")
	var drawn_covering: StringName = &"thatch" if draws.next() < share else &"slab"
	if covering_asked != &"" and not PlaceKitHouseKnobs.COVERINGS.has(covering_asked):
		builder.add_problem("%s covering '%s' is not one of %s" % [head, covering_asked, PlaceKitHouseKnobs.COVERINGS])
		return 0
	_size = size
	_covering = covering_asked if covering_asked != &"" else drawn_covering
	var row: Dictionary = _knobs.size_row(size)
	var front_w: float = row["front"]
	var depth: float = row["depth"]
	var height: float = row["wall_height"]
	var t: float = row["thick"]
	var hw: float = front_w * 0.5
	var hd: float = depth * 0.5
	var pitch: float = deg_to_rad(_knobs.figure(_covering, &"pitch_deg"))
	var ceiling: float = _knobs.figure(&"roof", &"ceiling_thick")
	var joints: PackedFloat64Array = PlaceKitRubbleWall.courses(height, _knobs.figure(&"wall", &"course_min"),
			_knobs.figure(&"wall", &"course_max"), draws)
	if enterable:
		_room = piece_name
		builder.room(_room, [_box(frame, Vector3(-hw + t, 0.0, -hd + t), Vector3(hw - t, height - ceiling, hd - t))]
				as Array[AABB])
		builder.room(outside)

	var made: int = 0
	var base: Dictionary = {"height": height, "thick": t, "courses": joints, "shader": shader, "back": enterable,
			"back_top": height - ceiling}
	if enterable:
		base["room_back"] = _room
	var walls: Array[Dictionary] = [
		{"name": "front", "local": Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(-hw, 0.0, hd - t * 0.5)),
				"length": front_w, "windows": int(row["front_windows"]), "door": true},
		{"name": "back", "local": Transform3D(Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD), Vector3(hw, 0.0, -hd + t * 0.5)),
				"length": front_w, "windows": int(row["back_windows"]), "door": false},
		{"name": "right", "local": Transform3D(Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT), Vector3(hw - t * 0.5, 0.0, hd - t)),
				"length": depth - 2.0 * t, "windows": int(row["side_windows"]), "door": false},
		{"name": "left", "local": Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(-hw + t * 0.5, 0.0, -hd + t)),
				"length": depth - 2.0 * t, "windows": int(row["side_windows"]), "door": false},
	]
	for wall: Dictionary in walls:
		var gable: bool = wall["name"] == "front" or wall["name"] == "back"
		var plan: Array[Dictionary] = _plan(wall, enterable, draws)
		if plan.is_empty() and (int(wall["windows"]) > 0 or bool(wall["door"])):
			builder.add_problem("%s its %s wall, %.2f m, cannot hold its openings" % [head, wall["name"], wall["length"]])
			return made
		var params_wall: Dictionary = base.duplicate()
		params_wall["length"] = wall["length"]
		params_wall["openings"] = plan
		if gable:
			params_wall["rise"] = hw * tan(pitch)
			params_wall["quoin_start"] = true
			params_wall["quoin_end"] = true
			params_wall["back_from"] = t
			params_wall["back_to"] = front_w - t
		else:
			params_wall["back_rise"] = t * tan(pitch)
			params_wall["ends"] = false
		var wall_frame: Transform3D = frame * (wall["local"] as Transform3D)
		var laid: int = _wall.build(builder, wall_frame, params_wall, detail, StringName("%s/%s" % [piece_name, wall["name"]]))
		if laid == 0:
			return made
		made += laid
		var rects: Array[OpeningRect] = _wall.opening_rects()
		for i: int in plan.size():
			var is_door: bool = bool(plan[i].get("door", false))
			if is_door:
				_door = rects[i]
			made += _leaf(builder, shader, wall_frame, plan[i], t, enterable, is_door, outside)
		if wall["name"] == "front":
			_front = rects
		for i: int in rects.size():
			if bool(plan[i].get("door", false)):
				_all.push_front(rects[i])
			else:
				_all.append(rects[i])
	if enterable:
		for rect: OpeningRect in _all:
			builder.opening(outside, _room, rect)
		made += _floor_and_ceiling(builder, shader, frame, hw - t, hd - t, height, ceiling, outside)
	made += _roof.build(builder, frame, front_w, depth, height, _covering, draws, shader)
	made += _chimneys_laid(builder, shader, frame, int(row["chimneys"]), hw, hd, t, height, draws)
	return made


# The openings of `wall`: its door (when it has one) and windows, ordered and spaced along it from
# `draws`. Empty when they do not fit.
func _plan(wall: Dictionary, enterable: bool, draws: PlaceKitDraws) -> Array[Dictionary]:
	var count: int = int(wall["windows"]) + (1 if bool(wall["door"]) else 0)
	var plan: Array[Dictionary] = []
	if count == 0:
		return plan
	var door_at: int = mini(int(draws.next() * count), count - 1) if bool(wall["door"]) else -1
	var widths: PackedFloat64Array = PackedFloat64Array()
	for i: int in count:
		widths.append(_knobs.figure(&"door", &"width") if i == door_at else _knobs.figure(&"window", &"width"))
	var end_min: float = _knobs.figure(&"wall", &"quoin_long") + _knobs.figure(&"wall", &"jamb_long")
	var pier: float = _knobs.figure(&"wall", &"pier_min")
	var slack: float = float(wall["length"]) - 2.0 * end_min - (count - 1) * pier
	for w: float in widths:
		slack -= w
	if slack < 0.0:
		return plan
	var weights: PackedFloat64Array = PackedFloat64Array()
	var total: float = 0.0
	for i: int in count + 1:
		var weight: float = draws.between(0.5, 1.5)
		weights.append(weight)
		total += weight
	var x: float = 0.0
	for i: int in count:
		x += (end_min if i == 0 else pier) + slack * weights[i] / total
		var is_door: bool = i == door_at
		var opening: Dictionary = {"at": x + widths[i] * 0.5, "width": widths[i], "door": is_door,
				"sill": 0.0 if is_door else _knobs.figure(&"window", &"sill"),
				"head": _knobs.figure(&"door", &"height") if is_door else _knobs.figure(&"window", &"head"),
				"recess": 0.0 if enterable else _knobs.figure(&"door" if is_door else &"window", &"recess")}
		plan.append(opening)
		x += widths[i]
	return plan


# The door leaf or shutter of `opening` in the wall framed by `wall_frame`: shut at the back of a
# blind recess; for an enterable house, the door leaf stands open into the room, and windows have
# none.
func _leaf(builder: PlaceBuilder, shader: StringName, wall_frame: Transform3D, opening: Dictionary, t: float,
		enterable: bool, is_door: bool, outside: StringName) -> int:
	if enterable and not is_door:
		return 0
	var group: StringName = &"door" if is_door else &"window"
	var gap: float = _knobs.figure(&"door", &"gap")
	var leaf: float = _knobs.figure(group, &"thick")
	var a: float = float(opening["at"]) - float(opening["width"]) * 0.5
	var b: float = float(opening["at"]) + float(opening["width"]) * 0.5
	var s: float = opening["sill"]
	var top: float = opening["head"]
	var kept_tile: String = builder.current_tile()
	builder.tile(_knobs.timber_tile)
	var made: int = 0
	if enterable:
		var clear: float = _knobs.figure(&"door", &"clear")
		var inner: float = -t * 0.5 - clear
		builder.room(_room)
		made = PlaceKitIron.block(builder, shader, wall_frame,
				Vector3(a + gap, _knobs.figure(&"roof", &"floor_lift") + clear, inner - (b - a - 2.0 * gap)),
				Vector3(a + gap + leaf, top - gap, inner), PlaceKitRubbleWall.WHOLE)
		builder.room(outside)
	else:
		var back: float = t * 0.5 - float(opening["recess"]) + 0.005
		made = PlaceKitIron.block(builder, shader, wall_frame, Vector3(a + gap, s + gap, back),
				Vector3(b - gap, top - gap, back + leaf), PlaceKitRubbleWall.WHOLE)
	builder.tile(kept_tile)
	return made


# An enterable house's floor and ceiling between its inner faces: the floor and the ceiling's
# underside in its room, the ceiling's top in `outside`.
func _floor_and_ceiling(builder: PlaceBuilder, shader: StringName, frame: Transform3D, ix: float, iz: float,
		height: float, ceiling: float, outside: StringName) -> int:
	var step: float = _knobs.figure(&"wall", &"face_step")
	var made: int = 0
	builder.room(_room)
	made += _grid(builder, shader, frame, ix, iz, _knobs.figure(&"roof", &"floor_lift"), 1.0, step)
	made += _grid(builder, shader, frame, ix, iz, height - ceiling, -1.0, step)
	builder.room(outside)
	made += _grid(builder, shader, frame, ix, iz, height, 1.0, PlaceKitRubbleWall.WHOLE)
	return made


# A level face from -`ix` to `ix` and -`iz` to `iz` at `y`, facing up (`up` 1) or down (-1), cut
# in squares of at most `step`.
func _grid(builder: PlaceBuilder, shader: StringName, frame: Transform3D, ix: float, iz: float, y: float,
		up: float, step: float) -> int:
	var nx: int = maxi(1, ceili(2.0 * ix / step - 1e-6))
	var nz: int = maxi(1, ceili(2.0 * iz / step - 1e-6))
	var made: int = 0
	for i: int in nx:
		for j: int in nz:
			var x0: float = lerpf(-ix, ix, float(i) / nx)
			var x1: float = lerpf(-ix, ix, float(i + 1) / nx)
			var z0: float = lerpf(-iz, iz, float(j) / nz)
			var z1: float = lerpf(-iz, iz, float(j + 1) / nz)
			made += builder.quad(shader, frame * Vector3(x0, y, z0), frame * Vector3(x1, y, z0),
					frame * Vector3(x1, y, z1), frame * Vector3(x0, y, z1), frame.basis.y * up)
	return made


# `count` chimneys, the first on the back gable and the next on the front, each standing from the
# walls' top to `above` over the ridge, with a cap.
func _chimneys_laid(builder: PlaceBuilder, shader: StringName, frame: Transform3D, count: int, hw: float, hd: float,
		t: float, height: float, draws: PlaceKitDraws) -> int:
	var cw: float = _knobs.figure(&"chimney", &"width")
	var cd: float = _knobs.figure(&"chimney", &"depth")
	var reach: float = _knobs.figure(&"chimney", &"cap_reach")
	var cap: float = _knobs.figure(&"chimney", &"cap_height")
	var step: float = _knobs.figure(&"wall", &"face_step")
	var top: float = _roof.ridge_top() + _knobs.figure(&"chimney", &"above")
	var made: int = 0
	for c: int in count:
		var z: float = (-hd + t * 0.5) if c % 2 == 0 else (hd - t * 0.5)
		var x: float = draws.between(-1.0, 1.0) * _knobs.figure(&"chimney", &"spread") * maxf(hw - t - cw * 0.5, 0.0)
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x - cw * 0.5, height, z - cd * 0.5),
				Vector3(x + cw * 0.5, top, z + cd * 0.5), step)
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x - cw * 0.5 - reach, top, z - cd * 0.5 - reach),
				Vector3(x + cw * 0.5 + reach, top + cap, z + cd * 0.5 + reach), PlaceKitRubbleWall.WHOLE)
		_chimneys.append(frame * Vector3(x, top + cap, z))
	return made


# The box in the place's space holding the corners `lo` to `hi` under `frame`.
static func _box(frame: Transform3D, lo: Vector3, hi: Vector3) -> AABB:
	var box: AABB = AABB(frame * lo, Vector3.ZERO)
	for corner: Vector3 in [Vector3(hi.x, lo.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, lo.y, hi.z),
			Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), hi]:
		box = box.expand(frame * corner)
	return box
