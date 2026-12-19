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
## The door's head is the scale-giver table's (`place_scale_givers.json`, 2.3 m; story 092), and an
## enterable house's open leaf stands beside its opening, on the wall's inner face, so the smallest
## navigation class walks the door: at the 2.1 m head it had, the room under the lintel, snapped to
## navigation's cells, fell under the class's height, and the leaf standing in the opening left the
## 1.0 m between the jambs no width for the class's radius. The width stays 1.0 m, not the table's
## 1.2 m: the small house's 4.0 m front cannot hold a 1.2 m door, a pier and its window.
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
## the door's first and a passage, the windows' as windows. Its room is a box on the place's axes,
## so an enterable house faces along x or z.
##
## Its budget is its size's row of `place_kit_budgets.json` (`small_house`, `medium_house`,
## `large_house`), counting every triangle it lays, walls and roof included.
##
## `params["slab_tile"]` (story 095), a tile's path, is the tile a slab roof is laid with; without it
## the roof takes the tile current, as the walls do, and nothing else changes.
## `params["windowless"]` true (story 048) lays the house with its door and no window, for a ruin
## that wants none. An enterable house bakes with its windows (story 092): the door is declared a
## passage and each window a window (`PlaceBuilder.OPENING_WINDOW`), so sight and light pass
## both and the bake's world measure holds the door alone to a passage's size.
##
## A growth state (story 048, lead rulings 5 and 6): `params["state"]` is `kept` (the default, the
## house above, triangle for triangle), `yielding` or `swallowed`, laid by the figures of
## `set_weathering` and drawing only from `<piece_name>/weather`. Yielding: growth cards climb the
## outer faces from the foot to under a third of the walls' height, clear of every opening; walls,
## roof and skyline are the kept ones. Swallowed: a drawn share of the roof is gone (a `hole` along
## the ridge, kept clear of both gables, `PlaceKitRoof`; with `roof_back_bare` the covering between
## the hole and the back gable is gone too, its rafters bare), there is no ceiling under it, the two side
## walls are broken down under it in beds at the course joints (`dips`, never into a window's
## lintel), stones lie fallen outside those walls within `fall_reach`, solid, growth cards may reach
## the walls' tops, and every wall lays its inner face, so the house shows no back of a face through
## the hole. A swallowed house is open to the sky, so it declares no room and no openings even
## when enterable: its door and windows go through, its floor is laid, and every face is laid in the
## room current (`last_room()` is ""). With `params["tree"]` naming a kit tree (`broadleaf` or `birch`) a swallowed house has
## that tree, plant `<piece_name>/tree`, standing on its floor under the hole and rising
## `tree_over` past the ridge; the tree is a plant held to its own budget, not the house's. The
## door, the windows and `opening_rects()` are the same in all three states, nothing fallen lies
## in the door's lane, and the tree stands clear of it.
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
## The kit trees a swallowed house may hold.
const TREES: Array[StringName] = [&"broadleaf", &"birch"]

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
var _weather: PlaceKitWeathering = null
var _hole: Vector2 = Vector2.ZERO
var _cards: Array[Dictionary] = []
var _falls: Array[Dictionary] = []
var _tree: PlaceTreeParts.Shape = null
var _frame: Transform3D = Transform3D.IDENTITY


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
		piece_name: StringName = &"house", covering: StringName = &"", state: StringName = KEPT,
		tree: StringName = &"") -> int:
	var flat: Vector3 = Vector3(frontage_dir.x, 0.0, frontage_dir.z)
	if flat.length() < AXIS_TOLERANCE:
		builder.add_problem("kit house '%s': its frontage %s is not a direction on the ground" % [piece_name, frontage_dir])
		return 0
	var z: Vector3 = flat.normalized()
	var frame: Transform3D = Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), at)
	var params: Dictionary = {"size": size, "enterable": enterable, "roof": covering}
	if state != KEPT:
		params["state"] = state
	if tree != &"":
		params["tree"] = tree
	return build(builder, frame, params, Detail.NEAR, piece_name)


## Returns true: the house is built kept, yielding and swallowed (story 048).
func takes_states() -> bool:
	return true


## Sets the growth states' figures, which a yielding or swallowed house is laid by.
func set_weathering(weather: PlaceKitWeathering) -> void:
	_weather = weather


## Returns the stretch of the ridge's length, z in the house's frame from x to y, where the roof of
## the house last built is gone; zero for a kept or yielding house.
func roof_hole() -> Vector2:
	return _hole


## Returns the frame of the house last built: x across its front, y up, z out of its front.
func last_frame() -> Transform3D:
	return _frame


## Returns the growth cards of the house last built: each `{"wall", "x", "height", "from", "to"}`
## (the wall's name, the card's middle along it and its height in metres, its triangles' range).
func growth_cards() -> Array[Dictionary]:
	return _cards.duplicate()


## Returns the fallen stones of the house last built: each `{"at", "radius", "from", "to"}` (its
## middle in the house's frame, its half-diagonal in plan, its triangles' range).
func fallen() -> Array[Dictionary]:
	return _falls.duplicate()


## Returns the shape of the tree standing in the house last built, or null when it has none.
func tree_shape() -> PlaceTreeParts.Shape:
	return _tree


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
	_hole = Vector2.ZERO
	_cards = []
	_falls = []
	_tree = null
	_frame = frame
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
	var state: StringName = state_of(params)
	var tree_kind: StringName = StringName(str(params.get("tree", "")))
	if state != KEPT and _weather == null:
		builder.add_problem("%s state '%s' and no weathering figures" % [head, state])
		return 0
	if tree_kind != &"" and (state != PlaceKitWeathering.SWALLOWED or not TREES.has(tree_kind)):
		builder.add_problem("%s tree '%s': only a swallowed house holds a tree, one of %s" % [head, tree_kind, TREES])
		return 0
	var swallowed: bool = state == PlaceKitWeathering.SWALLOWED
	var weather_draws: PlaceKitDraws = null
	if state != KEPT:
		weather_draws = PlaceKitDraws.new(builder.seed_for(StringName("%s/weather" % piece_name)))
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
	var roomed: bool = enterable and not swallowed
	if roomed:
		_room = piece_name
		builder.room(_room, [_box(frame, Vector3(-hw + t, 0.0, -hd + t), Vector3(hw - t, height - ceiling, hd - t))]
				as Array[AABB])
		builder.room(outside)

	var side_dips: Array[Vector3] = []
	if swallowed:
		_hole = _hole_drawn(depth, t, weather_draws)
		side_dips = _dips_drawn(joints, int(row["side_windows"]) > 0, weather_draws)
	var made: int = 0
	var base: Dictionary = {"height": height, "thick": t, "courses": joints, "shader": shader,
			"back": enterable or swallowed, "back_top": height - ceiling}
	if roomed:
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
	if bool(params.get("windowless", false)):
		for wall: Dictionary in walls:
			wall["windows"] = 0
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
			if not side_dips.is_empty():
				# The hole's z along this wall: the right wall runs toward the back, the left toward the front.
				var dips: Array[Vector3] = []
				for dip: Vector3 in side_dips:
					if wall["name"] == "right":
						dips.append(Vector3(hd - t - dip.y, hd - t - dip.x, dip.z))
					else:
						dips.append(Vector3(dip.x + hd - t, dip.y + hd - t, dip.z))
				params_wall["dips"] = dips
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
		if state != KEPT:
			made += _growth(builder, state, wall_frame, wall, plan, params_wall, weather_draws)
		if wall["name"] == "front":
			_front = rects
		for i: int in rects.size():
			if bool(plan[i].get("door", false)):
				_all.push_front(rects[i])
			else:
				_all.append(rects[i])
	if roomed:
		for rect: OpeningRect in _all:
			builder.opening(outside, _room, rect, "",
					PlaceBuilder.OPENING_PASSAGE if rect == _door else PlaceBuilder.OPENING_WINDOW)
	if enterable:
		made += _floor_and_ceiling(builder, shader, frame, hw - t, hd - t, height, ceiling, outside)
	# A slab roof takes `slab_tile` when one is given (story 095), else the tile current, as before.
	var walls_tile: String = builder.current_tile()
	var slab_tile: String = str(params.get("slab_tile", ""))
	if not slab_tile.is_empty():
		builder.tile(slab_tile)
	if swallowed:
		made += _roof.build(builder, frame, front_w, depth, height, _covering, draws, shader, _hole,
				_weather.n("roof_ragged"), weather_draws, _weather.n("roof_back_bare") > 0.0)
	else:
		made += _roof.build(builder, frame, front_w, depth, height, _covering, draws, shader)
	if not slab_tile.is_empty():
		builder.tile(walls_tile)
	made += _chimneys_laid(builder, shader, frame, int(row["chimneys"]), hw, hd, t, height, draws)
	if tree_kind != &"":
		var spec: PlacePlantSpec = PlacePlantSpec.new(tree_kind, StringName("%s/tree" % piece_name),
				{"height": _roof.ridge_top() + _weather.n("tree_over"), "spread": front_w * _weather.n("tree_spread_share"),
				"density": _weather.n("tree_density")})
		_tree = PlacePlantSpec.tree(builder, frame * Transform3D(Basis.IDENTITY,
				Vector3(0.0, _knobs.figure(&"roof", &"floor_lift") if enterable else 0.0, (_hole.x + _hole.y) * 0.5)), spec)
	return made


# The stretch of the ridge's length where a swallowed roof is gone, for a house `depth` long with
# walls `t` thick: a drawn share of it, `roof_keep_end` kept at each gable, its middle far enough
# behind the door's lane that a tree standing in it is clear of the lane.
func _hole_drawn(depth: float, t: float, draws: PlaceKitDraws) -> Vector2:
	var w: PlaceKitWeathering = _weather
	var hd: float = depth * 0.5
	var keep: float = w.n("roof_keep_end")
	var gone: float = minf(draws.between(w.n("roof_gone_min"), w.n("roof_gone_max")) * depth, depth - 2.0 * keep)
	var least: float = -hd + keep + gone * 0.5
	var most: float = minf(hd - keep - gone * 0.5, hd - t - w.figure(PlaceKitWeathering.SWALLOWED, "door_clear_depth")
			- w.n("tree_door_clear"))
	var middle: float = draws.between(least, maxf(least, most))
	return Vector2(middle - gone * 0.5, middle + gone * 0.5)


# The beds a swallowed house's side walls are broken down to under the hole: Vector3 (z0, z1, top)
# along the ridge in the house's frame, each at least `wall_dip_min` long and topped at a drawn
# course joint of `joints`, none lower than `wall_dip_share` of the height down nor, where the side
# walls have windows (`windowed`), than a window's lintel.
func _dips_drawn(joints: PackedFloat64Array, windowed: bool, draws: PlaceKitDraws) -> Array[Vector3]:
	var w: PlaceKitWeathering = _weather
	var height: float = joints[joints.size() - 1]
	var floor_y: float = height * (1.0 - w.n("wall_dip_share"))
	if windowed:
		floor_y = maxf(floor_y, _knobs.figure(&"window", &"head") + _knobs.figure(&"wall", &"lintel_height"))
	var allowed: Array[int] = []
	for j: int in range(1, joints.size() - 1):
		if joints[j] >= floor_y - 1e-6:
			allowed.append(j)
	var out: Array[Vector3] = []
	var beds: int = maxi(1, floori((_hole.y - _hole.x) / maxf(w.n("wall_dip_min"), 1e-3)))
	if allowed.is_empty() or _hole.y <= _hole.x:
		return out
	for b: int in beds:
		var top: float = joints[allowed[mini(int(draws.next() * allowed.size()), allowed.size() - 1)]]
		out.append(Vector3(lerpf(_hole.x, _hole.y, float(b) / beds), lerpf(_hole.x, _hole.y, float(b + 1) / beds), top))
	return out


# What a state adds to one wall (`wall`, laid under `wall_frame` by `params_wall` with openings
# `plan`): growth cards on its outer face, clear of every opening, none taller than the wall's top
# where it stands; and for a wall with dips the stones fallen outside it. Returns the triangles made.
func _growth(builder: PlaceBuilder, state: StringName, wall_frame: Transform3D, wall: Dictionary,
		plan: Array[Dictionary], params_wall: Dictionary, draws: PlaceKitDraws) -> int:
	var w: PlaceKitWeathering = _weather
	var length: float = wall["length"]
	var height: float = params_wall["height"]
	var t: float = params_wall["thick"]
	var lanes: Array[Vector2] = []
	for opening: Dictionary in plan:
		lanes.append(w.lane(state, float(opening["at"]), float(opening["width"])))
	var dips: Array = params_wall.get("dips", [])
	var kept_tile: String = builder.current_tile()
	var made: int = 0
	builder.tile(w.growth_tile)
	for spot: Vector3 in w.cards(state, length, height, lanes, draws):
		var tall: float = spot.z
		for dip: Vector3 in dips:
			if spot.x + spot.y * 0.5 > dip.x and spot.x - spot.y * 0.5 < dip.y:
				tall = minf(tall, dip.z)
		var off: float = t * 0.5 + _knobs.figure(&"wall", &"dressed_proud") + w.figure(state, "card_off")
		for y: float in [0.0, tall * 0.5, tall]:
			off = maxf(off, t * 0.5 + _wall.push(spot.x, y) + _knobs.figure(&"wall", &"dressed_proud") + w.figure(state, "card_off"))
		var from: int = builder.triangles().size()
		made += builder.card(PlaceShaderTable.CUTOUT, wall_frame * Vector3(spot.x, 0.0, off),
				wall_frame.basis.x * (spot.y * 0.5), wall_frame.basis.y * tall)
		_cards.append({"wall": wall["name"], "x": spot.x, "height": tall, "from": from, "to": builder.triangles().size()})
	builder.tile(kept_tile)
	var least: float = w.figure(state, "fall_stone_min")
	var most: float = w.figure(state, "fall_stone_max")
	var into: Transform3D = _frame.affine_inverse()
	for dip: Vector3 in dips:
		var count: int = roundi((dip.y - dip.x) * w.figure(state, "fall_share") / maxf(most, 1e-3))
		for i: int in count:
			var half: Vector3 = Vector3(draws.between(least, most), draws.between(least, most), draws.between(least, most)) * 0.5
			var radius: float = Vector2(half.x, half.z).length()
			var out: float = draws.between(1.2 * radius, maxf(1.2 * radius, w.figure(state, "fall_reach") - 1.5 * radius))
			var at: Transform3D = wall_frame * Transform3D(Basis(Vector3.UP, draws.between(0.0, TAU)),
					Vector3(draws.between(dip.x, dip.y), half.y * 0.6, t * 0.5 + out))
			var from: int = builder.triangles().size()
			made += builder.block(StringName(str(params_wall["shader"])), at, half, true)
			_falls.append({"at": into * at.origin, "radius": radius, "from": from, "to": builder.triangles().size()})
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
# blind recess; for an enterable house, the door leaf stands open into the room beside the opening
# (on its low-x side, clear of the way through), and windows have none.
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
		if _room != &"":
			builder.room(_room)
		# Hung on the wall's inner face, the open leaf stands beside the opening, not in it: the whole
		# width between the jambs is the walker's (story 092).
		made = PlaceKitIron.block(builder, shader, wall_frame,
				Vector3(a - gap - leaf, _knobs.figure(&"roof", &"floor_lift") + clear, inner - (b - a - 2.0 * gap)),
				Vector3(a - gap, top - gap, inner), PlaceKitRubbleWall.WHOLE)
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
	if _room != &"":
		builder.room(_room)
	made += _grid(builder, shader, frame, ix, -iz, iz, _knobs.figure(&"roof", &"floor_lift"), 1.0, step)
	if _hole.y <= _hole.x:
		made += _grid(builder, shader, frame, ix, -iz, iz, height - ceiling, -1.0, step)
		builder.room(outside)
		made += _grid(builder, shader, frame, ix, -iz, iz, height, 1.0, PlaceKitRubbleWall.WHOLE)
		return made
	# A swallowed house: no ceiling under the hole; each part's broken side is closed by a face.
	for part: Vector2 in [Vector2(-iz, maxf(-iz, _hole.x)), Vector2(minf(iz, _hole.y), iz)]:
		if part.y - part.x < PlaceKitRubbleWall.SPLIT:
			continue
		made += _grid(builder, shader, frame, ix, part.x, part.y, height - ceiling, -1.0, step)
		builder.room(outside)
		made += _grid(builder, shader, frame, ix, part.x, part.y, height, 1.0, PlaceKitRubbleWall.WHOLE)
		var z: float = part.y if part.x <= -iz else part.x
		made += builder.quad(shader, frame * Vector3(-ix, height - ceiling, z), frame * Vector3(ix, height - ceiling, z),
				frame * Vector3(ix, height, z), frame * Vector3(-ix, height, z), frame.basis.z * (1.0 if part.x <= -iz else -1.0))
	builder.room(outside)
	return made


# A level face from -`ix` to `ix` and `za` to `zb` at `y`, facing up (`up` 1) or down (-1), cut
# in squares of at most `step`.
func _grid(builder: PlaceBuilder, shader: StringName, frame: Transform3D, ix: float, za: float, zb: float, y: float,
		up: float, step: float) -> int:
	var nx: int = maxi(1, ceili(2.0 * ix / step - 1e-6))
	var nz: int = maxi(1, ceili((zb - za) / step - 1e-6))
	var made: int = 0
	for i: int in nx:
		for j: int in nz:
			var x0: float = lerpf(-ix, ix, float(i) / nx)
			var x1: float = lerpf(-ix, ix, float(i + 1) / nx)
			var z0: float = lerpf(za, zb, float(j) / nz)
			var z1: float = lerpf(za, zb, float(j + 1) / nz)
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
