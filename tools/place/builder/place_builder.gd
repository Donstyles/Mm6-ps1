## The production place builder (ADR-0001 Decisions 3, 5, 8 and 12; Key Interfaces), rewritten
## from the look test's `soup.gd`. A place script fills it: rooms, openings, ground kinds, parts,
## and shape calls that each name the ADR-0002 shader that draws what they make. Every triangle
## is recorded with the room, ground kind, tile and part current when it was built, and the call
## that made it.
##
## Chance comes only from `seed_for`, a seed made of the place's seed and a name (ADR-0001
## Decision 5). A bad call is refused: it builds nothing, and `errors()` gets a line naming the
## method and its count in the script (`"room #2: ..."`). `check()` adds what only the whole
## script shows: a lit triangle with no room, a part never ended.
##
## Example:
## ```
## var builder := PlaceBuilder.new(place_seed, place_haze, ground_kinds, knobs)
## builder.room(&"keep", [keep_box])
## builder.ground(&"stone")
## builder.quad(&"spatial_env_baked", a, b, c, d, Vector3.UP)
## if not builder.check().is_empty(): fail the bake
## ```
class_name PlaceBuilder
extends RefCounted

## The kit budget row a terrain's cells are held to (place pipeline story 024).
const TERRAIN_BUDGET: StringName = &"terrain_cell"
## The shader `terrain` draws the ground with: a base tile and two overlays by the weights in `UV2`
## (place pipeline story 029, lead ruling 4).
const TERRAIN_SHADER: StringName = &"spatial_env_blend"
## Two corners of the pieces a water's depth line cuts the ground into are one corner within this,
## metres: each face cuts the edge it shares for itself.
const CUT_WELD: float = 1e-4
## The tile `water` draws a surface with when no tile is current (place pipeline story 027's fix,
## ruling 3): drawn by `tools/art/ground_tiles.py`.
const WATER_TILE: String = "res://assets/art/world/tiles/water.png"
## A walked-only triangle's shader: none (story 087 ruling 16).
const WALKED_SHADER: StringName = &""
## How far over the water a bed corner the water is not drawn over is read as standing, metres,
## when a cut on the wade line would otherwise have no place (`_bed_pieces`).
const UNDRAWN_ABOVE: float = 1000.0
## The tolerance on an opening's unit normal and axes, and on their right angles (ADR-0001
## Decision 12).
const AXIS_TOLERANCE: float = 1e-4
## The kinds of opening (story 092, lead ruling 3): a passage is walked (a door, an arch, a gate),
## a window is not. Sight and light pass both alike; only world measure's passage rule tells them
## apart, and holds a passage alone to the passage's size.
const OPENING_PASSAGE: StringName = &"passage"
const OPENING_WINDOW: StringName = &"window"
const OPENING_KINDS: Array[StringName] = [OPENING_PASSAGE, OPENING_WINDOW]
## The warp noise's fractal layers (the look test's unsteady hand, ported as it was signed off).
## The composition checks a script can ask for (story 040), as `compositions()` names them, and what
## the name of a twin that fails the bake starts with.
const LEAD_PATH: StringName = &"lead_path"
const PALER_LAYERS: StringName = &"paler_layers"
const CLEAR_OVERLOOK: StringName = &"clear_overlook"
const REQUIRE: String = "require_"
const WARP_OCTAVES: int = 3
## Each warp layer's step up in frequency.
const WARP_LACUNARITY: float = 2.7
## Each warp layer's fall in strength.
const WARP_GAIN: float = 0.42

var _place_seed: int = 0
var _place_haze: Color = Color(0, 0, 0, 0)
var _ground_kinds: Array[StringName] = []
var _knobs: PlaceBuilderKnobs

var _triangles: Array[BuilderTriangle] = []
var _rooms: Array[RoomInfo] = []
var _openings: Array[OpeningInfo] = []
var _opening_kinds: Array[StringName] = []
var _parts: Array[PlacePart] = []
# Each part's poses as builder.pose recorded them: part id to pose name to the move in the place's
# space (story 050).
var _pose_moves: Dictionary[StringName, Dictionary] = {}
var _errors: PackedStringArray = PackedStringArray()
var _warnings: PackedStringArray = PackedStringArray()
var _counts: Dictionary[StringName, int] = {}
var _seed_names: Array[StringName] = []

var _room: int = -1
var _ground: StringName = &""
var _tile: String = ""
var _look: PlaceGroundLook = null
var _blend_width: float = 0.0
var _part: int = -1
var _part_label: String = ""
var _plant: int = -1
var _plant_label: String = ""
var _plant_names: Array[StringName] = []
var _plant_kinds: Array[StringName] = []

# The call being made: set by `_begin`, read when a triangle is recorded.
var _call: StringName = &""
var _call_number: int = 0

# The place's warp (x, y, z) and grain noise, made on first use from `seed_for`.
var _warp_noise: Array[FastNoiseLite] = []
var _grain_noise: FastNoiseLite = null

# The worn-stone figures and the calls that use them (story 087), made by `set_wear`.
var _wear: PlaceWearKnobs = null
var _worn: WornStone = null
# The place's own cavity strength (story 049), set by `set_cavity_strength`; -1 when the script set none.
var _cavity_strength: float = -1.0

# The layers and joins (story 020), the climb placements its ladders leave, and how a join reads a
# mark: a Callable(StringName) -> Transform3D, `PlaceLayout.anchor` in a bake (`set_mark_reader`).
var _layers: PlaceLayers = PlaceLayers.new()
var _climbs: Array[PlacementInfo] = []
# The trigger placements the kit's plates, levers and counterweights declared (story 051).
var _triggers: Array[PlacementInfo] = []
# The puzzles the script declared (story 052), in call order.
var _puzzles: Array[PlacePuzzleDecl] = []
var _test_only: bool = false
## The far layers declared (story 038), in call order.
var _far_layers: Array[Dictionary] = []
var _far_forms: Array[Dictionary] = []
var _landmarks: Array[Dictionary] = []
# Story 040: each road's centre line by name, and the composition checks the script asked for.
var _road_lines: Dictionary[StringName, PackedVector3Array] = {}
var _compositions: Array[Dictionary] = []
var _mark_reader: Callable = Callable()
# The zones and their boundaries (story 026), checked by the bake's `zones` step.
var _zones: PlaceZones = PlaceZones.new()
# The deep water's edge line (story 027): stretches at the surface, two points each, the bed's
# height under each point, and the terrain knobs the walls take their figures from.
var _water_edges: PackedVector3Array = PackedVector3Array()
var _water_beds: PackedFloat64Array = PackedFloat64Array()
var _water_knobs: PlaceTerrainKnobs = null
# What each waterfall laid worked out (story 030).
var _falls: Array[PlaceKitWaterfall.Plan] = []


## Builds an empty builder for a place with seed `place_seed` and haze colour `place_haze`. Only
## kinds in `ground_kinds` (the rows of `world_ground_kinds.json`) may be set with `ground`.
func _init(place_seed: int, place_haze: Color, ground_kinds: Array[StringName],
		knobs: PlaceBuilderKnobs) -> void:
	_place_seed = place_seed
	_place_haze = place_haze
	_ground_kinds = ground_kinds.duplicate()
	_knobs = knobs


# --- chance -----------------------------------------------------------------------------------

## Returns the seed for `seed_name`: the place's seed and the name through `StableHash`, the same
## in every builder and whatever the global generator holds (ADR-0001 Decision 5).
func seed_for(seed_name: StringName) -> int:
	_seed_names.append(seed_name)
	return StableHash.stream_seed(_place_seed, seed_name)


## Returns every name `seed_for` was asked for, in order: what a recording test reads.
func seed_names() -> Array[StringName]:
	return _seed_names.duplicate()


# --- rooms, openings, ground kinds, parts -----------------------------------------------------

## Declares room `room_name` the first time the name is used, with one or more `boxes`, its own
## `haze_colour` (alpha 0: the place's), whether it is the open air, and a room-sound id; it
## becomes current. Called again with the name alone it makes that room current and declares
## nothing. Refused: an unknown name with no boxes, a name declared twice, a second open air, an
## open air with a colour of its own.
func room(room_name: StringName, boxes: Array[AABB] = [], haze_colour: Color = Color(0, 0, 0, 0),
		open_air: bool = false, sound: StringName = &"") -> void:
	_begin(&"room")
	var known: int = _room_index(room_name)
	if boxes.is_empty() and haze_colour.a == 0.0 and not open_air and sound == &"":
		if known < 0:
			_refuse("room '%s' is not declared and has no boxes" % room_name)
			return
		_room = known
		return
	if known >= 0:
		_refuse("room '%s' is already declared; call room(&\"%s\") alone to make it current"
				% [room_name, room_name])
		return
	if boxes.is_empty():
		_refuse("room '%s' has no boxes" % room_name)
		return
	if open_air:
		for other: RoomInfo in _rooms:
			if other.open_air:
				_refuse("room '%s' is a second open air; '%s' is the place's open air"
						% [room_name, other.name])
				return
		if haze_colour.a != 0.0:
			_refuse("room '%s' is the open air, which takes the place's haze colour" % room_name)
			return
	var info: RoomInfo = RoomInfo.new()
	info.name = room_name
	info.boxes = boxes.duplicate()
	info.open_air = open_air
	info.own_haze = haze_colour.a != 0.0
	info.haze_colour = haze_colour
	info.sound = sound
	_rooms.append(info)
	_room = _rooms.size() - 1


## Declares an opening between rooms `room_a` and `room_b` (or a room and the open air), the
## rectangle `rect` with its normal into `room_a`; `door` is the placement id of the part that
## closes it, or ""; `kind` is `OPENING_PASSAGE` (the default: a door, an arch, a gate, walked) or
## `OPENING_WINDOW` (sight and light pass, nobody walks it, so world measure does not hold it to
## the passage's size; story 092). Refused: an undeclared room, a normal and axes not unit and at
## right angles within `AXIS_TOLERANCE`, a kind not in `OPENING_KINDS`, or a window with a door.
func opening(room_a: StringName, room_b: StringName, rect: OpeningRect, door: String = "",
		kind: StringName = OPENING_PASSAGE) -> void:
	_begin(&"opening")
	if not OPENING_KINDS.has(kind):
		_refuse("kind '%s' is not one of %s" % [kind, OPENING_KINDS])
		return
	if kind == OPENING_WINDOW and not door.is_empty():
		_refuse("a window takes no door, and '%s' is given" % door)
		return
	var index_a: int = _room_index(room_a)
	var index_b: int = _room_index(room_b)
	if index_a < 0 or index_b < 0:
		_refuse("room '%s' is not declared" % (room_a if index_a < 0 else room_b))
		return
	if index_a == index_b:
		_refuse("both sides are room '%s'" % room_a)
		return
	if rect == null:
		_refuse("no rectangle")
		return
	var axes: Dictionary[String, Vector3] = {"normal": rect.normal, "axis_u": rect.axis_u,
			"axis_v": rect.axis_v}
	for axis_name: String in axes:
		if absf(axes[axis_name].length() - 1.0) > AXIS_TOLERANCE:
			_refuse("%s %s is not unit within %s" % [axis_name, axes[axis_name], AXIS_TOLERANCE])
			return
	var pairs: Array[PackedStringArray] = [PackedStringArray(["normal", "axis_u"]),
			PackedStringArray(["normal", "axis_v"]), PackedStringArray(["axis_u", "axis_v"])]
	for pair: PackedStringArray in pairs:
		if absf(axes[pair[0]].dot(axes[pair[1]])) > AXIS_TOLERANCE:
			_refuse("%s and %s are not at right angles within %s" % [pair[0], pair[1], AXIS_TOLERANCE])
			return
	var info: OpeningInfo = OpeningInfo.new()
	info.room_a = index_a
	info.room_b = index_b
	info.centre = rect.centre
	info.normal = rect.normal
	info.axis_u = rect.axis_u
	info.axis_v = rect.axis_v
	info.half_u = rect.half_u
	info.half_v = rect.half_v
	info.door = door
	_openings.append(info)
	_opening_kinds.append(kind)


## Makes `kind` the ground kind of every triangle built after it. Refused: a kind not in the
## place's list (`world_ground_kinds.json`).
func ground(kind: StringName) -> void:
	_begin(&"ground")
	if not _ground_kinds.has(kind):
		_refuse("ground kind '%s' is not in world_ground_kinds.json" % kind)
		return
	_ground = kind


## Makes the texture at `path` (a world tile under `assets/art/world/tiles/`, its colour map) the
## texture of every triangle built after it; "" for none, the shaders' white (story 018, third
## rework). A surface's own colour comes from its tile, never from its light (art bible Section 4,
## "Textures carry material; the region carries light"). Refused: a path that is not a texture.
func tile(path: String) -> void:
	_begin(&"tile")
	if not path.is_empty() and not ResourceLoader.exists(path, "Texture2D"):
		_refuse("tile '%s' is not a texture" % path)
		return
	_tile = path


## Starts part `id` of kind `kind`: geometry built until `end_part` is the part's (ADR-0001
## Decision 8). `shades = true` makes a baked part, otherwise a mover; `travels` marks a part that
## moves between rooms. Refused inside another part. The id's form is checked by the id list.
func part(id: String, kind: StringName, shades: bool = false, travels: bool = false) -> void:
	_begin(&"part")
	if _part >= 0:
		_refuse("part '%s' starts inside part '%s' (%s)" % [id, _parts[_part].id, _part_label])
		return
	var info: PlacePart = PlacePart.new()
	info.id = StringName(id)
	info.kind = kind
	info.style = PlacePart.Style.BAKED if shades else PlacePart.Style.MOVER
	info.travels = travels
	info.start_room = _room
	_parts.append(info)
	_part = _parts.size() - 1
	_part_label = "part #%d" % _call_number


## Declares how far the open part's box moves from rest to its farthest pose, in the place's space
## (place pipeline story 069): its swept volume is its rest box joined with that box moved by
## `offset`, and a route edge it overlaps is gated by the part. Refused when no part is open.
func travel(offset: Vector3) -> void:
	_begin(&"travel")
	if _part < 0:
		_refuse("no part is open")
		return
	_parts[_part].travel = offset


## Declares the poses in which the open part leaves the way it gates open (place pipeline story 053
## lead ruling 2): `PlacePart.open_poses`, read by the bake's puzzle search. A kit piece names them
## (a door its open pose, a lift every pose). Refused when no part is open.
func open_poses(pose_names: Array[StringName]) -> void:
	_begin(&"open_poses")
	if _part < 0:
		_refuse("no part is open")
		return
	_parts[_part].open_poses = pose_names.duplicate()


## Declares the open part's time for a full move between two of its poses, seconds (place pipeline
## story 054 lead ruling 3): `PlacePart.move_seconds`, which the run moves it by. A kit piece sets
## it from its knobs. Refused when no part is open or `seconds` is not above 0.
func move_seconds(seconds: float) -> void:
	_begin(&"move_seconds")
	if _part < 0:
		_refuse("no part is open")
		return
	if not seconds > 0.0:
		_refuse("part '%s': move_seconds %s is not above 0" % [_parts[_part].id, seconds])
		return
	_parts[_part].move_seconds = seconds


## Records pose `pose_name` of part `part_id` (place pipeline story 050, lead ruling 1): `move`
## is the rigid move, in the place's space, that takes the part from where it is built to that pose
## (a door's swing about its hinge, a lift's climb). The part bake turns it into
## `PlacePart.poses[pose_name]` in the part's own frame once its frame is known; `rest`, the pose
## it is built in, is the identity and is added then. Refused for a part not yet started, for the
## name `rest`, for a name given twice, and for a move that is not rigid.
func pose(part_id: String, pose_name: StringName, move: Transform3D) -> void:
	_begin(&"pose")
	var id: StringName = StringName(part_id)
	var found: bool = false
	for info: PlacePart in _parts:
		found = found or info.id == id
	if not found:
		_refuse("pose '%s' of part '%s', which is not started" % [pose_name, part_id])
		return
	if pose_name == PlacePart.REST or pose_name == &"":
		_refuse("part '%s': pose '%s' is not a name a pose is given (rest is where it is built)" % [part_id, pose_name])
		return
	if _pose_moves.has(id) and _pose_moves[id].has(pose_name):
		_refuse("part '%s': pose '%s' is given twice" % [part_id, pose_name])
		return
	if not move.basis.orthonormalized().is_equal_approx(move.basis):
		_refuse("part '%s': pose '%s' scales or shears the part" % [part_id, pose_name])
		return
	if not _pose_moves.has(id):
		_pose_moves[id] = {}
	_pose_moves[id][pose_name] = move


## Returns each part's poses as `pose` recorded them: part id to pose name to the move in the
## place's space. Read by the part bake.
func pose_moves() -> Dictionary[StringName, Dictionary]:
	return _pose_moves


## Ends the current part. Refused when no part is open.
func end_part() -> void:
	_begin(&"end_part")
	if _part < 0:
		_refuse("no part is open")
		return
	_part = -1
	_part_label = ""


## Starts plant `plant_name` of kind `kind` (place pipeline story 031 lead ruling 1): every triangle
## built until `end_plant` is the plant's (`BuilderTriangle.plant`), so the bake can hold its cards
## to its kind's budget and name it. A plant's cards must name the cut-out shader
## (`PlaceShaderTable.CUTOUT`). Refused: inside another plant, with no name, or a name used twice.
## Returns true when the plant was started, false when refused.
func plant(plant_name: StringName, kind: StringName) -> bool:
	_begin(&"plant")
	if _plant >= 0:
		_refuse("plant '%s' starts inside plant '%s' (%s)" % [plant_name, _plant_names[_plant], _plant_label])
		return false
	if plant_name == &"":
		_refuse("a plant with no name")
		return false
	if _plant_names.has(plant_name):
		_refuse("plant '%s' is built twice; a plant's name is its seed and must be its own" % plant_name)
		return false
	_plant_names.append(plant_name)
	_plant_kinds.append(kind)
	_plant = _plant_names.size() - 1
	_plant_label = "plant #%d" % _call_number
	return true


## Ends the current plant. Refused when no plant is open.
func end_plant() -> void:
	_begin(&"end_plant")
	if _plant < 0:
		_refuse("no plant is open")
		return
	_plant = -1
	_plant_label = ""


## Returns every plant's name, in the order they were started: `BuilderTriangle.plant` indexes it.
func plant_names() -> Array[StringName]:
	return _plant_names.duplicate()


## Returns every plant's kind, beside `plant_names()`.
func plant_kinds() -> Array[StringName]:
	return _plant_kinds.duplicate()


# --- the simplest shapes --------------------------------------------------------------------

## Builds the quad a, b, c, d (corners going round) facing `toward`'s side, as two triangles drawn
## with `shader`; `solid = false` makes it collide with nothing. Returns how many triangles it
## made; 0 when refused.
func quad(shader: StringName, a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3,
		solid: bool = true) -> int:
	_begin(&"quad")
	if not _shader_ok(shader):
		return 0
	return _quad(shader, a, b, c, d, toward, solid)


## Builds the triangle a, b, c facing `toward`'s side, drawn with `shader`. Returns how many
## triangles it made: 1, or 0 when refused or with no area.
func tri(shader: StringName, a: Vector3, b: Vector3, c: Vector3, toward: Vector3,
		solid: bool = true) -> int:
	_begin(&"tri")
	if not _shader_ok(shader):
		return 0
	return _tri(shader, a, b, c, toward, solid)


## Builds a vertical face from `p0` to `p1`, from `y0` to `y1` above them, in rows and columns of
## `row_step` so the bake has light samples, facing `toward`'s side; each corner moved by `warp`
## at `warp_amount`. Returns how many triangles it made.
func vrows(shader: StringName, p0: Vector3, p1: Vector3, y0: float, y1: float, toward: Vector3,
		solid: bool = true, warp_amount: float = 1.0) -> int:
	_begin(&"vrows")
	if not _shader_ok(shader):
		return 0
	if y1 - y0 <= 0.0 or p0.distance_to(p1) <= 0.0:
		_refuse("an empty face (%s to %s, %s to %s m)" % [point_text(p0), point_text(p1), y0, y1])
		return 0
	var ys: PackedFloat64Array = _splits(y0, y1)
	var columns: int = maxi(1, ceili(p0.distance_to(p1) / _knobs.row_step))
	var made: int = 0
	for i: int in columns:
		var q0: Vector3 = p0.lerp(p1, float(i) / columns)
		var q1: Vector3 = p0.lerp(p1, float(i + 1) / columns)
		for k: int in ys.size() - 1:
			made += _quad(shader, warp(q0 + Vector3.UP * ys[k], warp_amount),
					warp(q1 + Vector3.UP * ys[k], warp_amount),
					warp(q1 + Vector3.UP * ys[k + 1], warp_amount),
					warp(q0 + Vector3.UP * ys[k + 1], warp_amount), toward, solid)
	return made


## Builds the closed axis-aligned box from `lo` to `hi`, every face in squares of `row_step` and
## wound outward, its top drawn with `top_shader` when one is named; each corner moved by `warp`
## at `warp_amount`, so no long edge is dead straight. Returns how many triangles it made.
func box(shader: StringName, lo: Vector3, hi: Vector3, solid: bool = true, warp_amount: float = 1.0,
		top_shader: StringName = &"") -> int:
	_begin(&"box")
	if not _shader_ok(shader) or (top_shader != &"" and not _shader_ok(top_shader)):
		return 0
	if lo.x >= hi.x or lo.y >= hi.y or lo.z >= hi.z:
		_refuse("an empty box from %s to %s" % [point_text(lo), point_text(hi)])
		return 0
	var top: StringName = shader if top_shader == &"" else top_shader
	var xs: PackedFloat64Array = _splits(lo.x, hi.x)
	var ys: PackedFloat64Array = _splits(lo.y, hi.y)
	var zs: PackedFloat64Array = _splits(lo.z, hi.z)
	var w: float = warp_amount
	var made: int = 0
	for i: int in xs.size() - 1:
		for k: int in zs.size() - 1:
			made += _quad(top, warp(Vector3(xs[i], hi.y, zs[k]), w), warp(Vector3(xs[i + 1], hi.y, zs[k]), w),
					warp(Vector3(xs[i + 1], hi.y, zs[k + 1]), w), warp(Vector3(xs[i], hi.y, zs[k + 1]), w),
					Vector3.UP, solid)
			made += _quad(shader, warp(Vector3(xs[i], lo.y, zs[k]), w), warp(Vector3(xs[i + 1], lo.y, zs[k]), w),
					warp(Vector3(xs[i + 1], lo.y, zs[k + 1]), w), warp(Vector3(xs[i], lo.y, zs[k + 1]), w),
					Vector3.DOWN, solid)
	for i: int in xs.size() - 1:
		for j: int in ys.size() - 1:
			made += _quad(shader, warp(Vector3(xs[i], ys[j], hi.z), w), warp(Vector3(xs[i + 1], ys[j], hi.z), w),
					warp(Vector3(xs[i + 1], ys[j + 1], hi.z), w), warp(Vector3(xs[i], ys[j + 1], hi.z), w),
					Vector3.BACK, solid)
			made += _quad(shader, warp(Vector3(xs[i], ys[j], lo.z), w), warp(Vector3(xs[i + 1], ys[j], lo.z), w),
					warp(Vector3(xs[i + 1], ys[j + 1], lo.z), w), warp(Vector3(xs[i], ys[j + 1], lo.z), w),
					Vector3.FORWARD, solid)
	for k: int in zs.size() - 1:
		for j: int in ys.size() - 1:
			made += _quad(shader, warp(Vector3(hi.x, ys[j], zs[k]), w), warp(Vector3(hi.x, ys[j], zs[k + 1]), w),
					warp(Vector3(hi.x, ys[j + 1], zs[k + 1]), w), warp(Vector3(hi.x, ys[j + 1], zs[k]), w),
					Vector3.RIGHT, solid)
			made += _quad(shader, warp(Vector3(lo.x, ys[j], zs[k]), w), warp(Vector3(lo.x, ys[j], zs[k + 1]), w),
					warp(Vector3(lo.x, ys[j + 1], zs[k + 1]), w), warp(Vector3(lo.x, ys[j + 1], zs[k]), w),
					Vector3.LEFT, solid)
	return made


## Builds a closed block of half-size `half` under `frame`: fallen stones, lifted slabs, crates.
## Each corner is knocked off true by `grain` of its position, up to `block_knock` of the
## half-size, so no two blocks match. Six faces, 12 triangles, wound outward.
func block(shader: StringName, frame: Transform3D, half: Vector3, solid: bool = true,
		top_shader: StringName = &"") -> int:
	_begin(&"block")
	if not _shader_ok(shader) or (top_shader != &"" and not _shader_ok(top_shader)):
		return 0
	if half.x <= 0.0 or half.y <= 0.0 or half.z <= 0.0:
		_refuse("a block with no size (%s)" % point_text(half))
		return 0
	var top: StringName = shader if top_shader == &"" else top_shader
	# Corner index = x side * 4 + y side * 2 + z side, each side 0 for minus and 1 for plus.
	var c: Array[Vector3] = []
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var corner: Vector3 = Vector3(half.x * sx, half.y * sy, half.z * sz)
				var at: Vector3 = (frame * corner) * 2.3
				var jog: Vector3 = Vector3(grain(at), grain(at + Vector3(9.1, 0, 0)), grain(at + Vector3(0, 0, 7.7)))
				c.append(frame * (corner + jog * half * _knobs.block_knock))
	var axes: Basis = frame.basis
	return _quad(top, c[2], c[3], c[7], c[6], axes.y, solid) \
			+ _quad(shader, c[0], c[1], c[5], c[4], -axes.y, solid) \
			+ _quad(shader, c[4], c[5], c[7], c[6], axes.x, solid) \
			+ _quad(shader, c[0], c[1], c[3], c[2], -axes.x, solid) \
			+ _quad(shader, c[1], c[5], c[7], c[3], axes.z, solid) \
			+ _quad(shader, c[0], c[4], c[6], c[2], -axes.z, solid)


## Builds a closed lump: a ball of half-sizes `radii` under `frame`, pushed out of round by
## `grain` of its position (`lump_rough`), and pressed flat underneath for `sink` of its height:
## boulders, fallen stone, mounds. `segs` around and `rings` from top to bottom; wound outward.
func lump(shader: StringName, centre: Vector3, radii: Vector3, solid: bool = true, segs: int = 8,
		rings: int = 5, sink: float = 0.25, frame: Basis = Basis.IDENTITY) -> int:
	_begin(&"lump")
	if not _shader_ok(shader):
		return 0
	if radii.x <= 0.0 or radii.y <= 0.0 or radii.z <= 0.0 or segs < 3 or rings < 3:
		_refuse("a lump with no size, or fewer than 3 segments or 3 rings")
		return 0
	var offset: Vector3 = centre * 1.7
	var rough: float = _knobs.lump_rough
	var floor_y: float = -1.0 + clampf(sink, 0.0, 1.0) * 2.0
	var grid: Array[PackedVector3Array] = []
	for j: int in rings + 1:
		var phi: float = PI * j / rings
		var row: PackedVector3Array = PackedVector3Array()
		for i: int in segs:
			# A pole is one point, whatever the angle round.
			var theta: float = 0.0
			if j > 0 and j < rings:
				theta = TAU * i / segs + (PI / segs if j % 2 == 1 else 0.0)
			var dir: Vector3 = Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta))
			var rad: float = 1.0 + grain(dir * 1.3 + offset) * rough + grain(dir * 3.1 + offset * 1.9) * rough * 0.35
			row.append(centre + frame * (Vector3(dir.x * radii.x, maxf(dir.y, floor_y) * radii.y, dir.z * radii.z) * rad))
		grid.append(row)
	var made: int = 0
	for j: int in rings:
		for i: int in segs:
			var a: Vector3 = grid[j][i]
			var b: Vector3 = grid[j][(i + 1) % segs]
			var c: Vector3 = grid[j + 1][(i + 1) % segs]
			var d: Vector3 = grid[j + 1][i]
			var out: Vector3 = (a + b + c + d) * 0.25 - centre
			if j == 0:
				made += _tri(shader, a, c, d, out, solid)
			elif j == rings - 1:
				made += _tri(shader, a, b, c, out, solid)
			else:
				made += _quad(shader, a, b, c, d, out, solid)
	return made


## Builds a tube along `points`, one ring of `sides` corners a point at that point's radius from
## `radii`, each ring pushed out of round by `grain` (`tube_rough`): trunks, limbs, roots, posts,
## ropes. Rings share their corners, so it bends without a seam. `cap_end` closes the far end and
## `cap_start` the near one, each with a flat fan. Returns how many triangles it made.
func tube_path(shader: StringName, points: PackedVector3Array, radii: PackedFloat32Array, sides: int,
		cap_end: bool = false, cap_start: bool = false, solid: bool = true) -> int:
	_begin(&"tube_path")
	if not _shader_ok(shader):
		return 0
	var count: int = points.size()
	if count < 2 or radii.size() != count or sides < 3:
		_refuse("a tube needs 2 or more points, a radius each and 3 or more sides (%d points, %d radii, %d sides)"
				% [count, radii.size(), sides])
		return 0
	var across: Vector3 = Vector3.RIGHT
	if absf((points[1] - points[0]).normalized().dot(across)) > 0.9:
		across = Vector3.BACK
	var rings: Array[PackedVector3Array] = []
	var outs: Array[PackedVector3Array] = []
	for i: int in count:
		var p: Vector3 = points[i]
		var tangent: Vector3 = (points[mini(i + 1, count - 1)] - points[maxi(i - 1, 0)]).normalized()
		across = (across - tangent * across.dot(tangent)).normalized()
		var second: Vector3 = tangent.cross(across)
		var ring: PackedVector3Array = PackedVector3Array()
		var out: PackedVector3Array = PackedVector3Array()
		for k: int in sides:
			var angle: float = TAU * k / sides
			var d: Vector3 = across * cos(angle) + second * sin(angle)
			ring.append(p + d * radii[i] * (1.0 + grain(p * 1.9 + d * 1.3) * _knobs.tube_rough))
			out.append(d)
		rings.append(ring)
		outs.append(out)
	var made: int = 0
	for i: int in count - 1:
		for k: int in sides:
			var k1: int = (k + 1) % sides
			made += _quad(shader, rings[i][k], rings[i][k1], rings[i + 1][k1], rings[i + 1][k],
					outs[i][k] + outs[i][k1], solid)
	if cap_end:
		var face: Vector3 = (points[count - 1] - points[count - 2]).normalized()
		for k: int in sides:
			made += _tri(shader, points[count - 1], rings[count - 1][k], rings[count - 1][(k + 1) % sides],
					face, solid)
	if cap_start:
		var back: Vector3 = (points[0] - points[1]).normalized()
		for k: int in sides:
			made += _tri(shader, points[0], rings[0][k], rings[0][(k + 1) % sides], back, solid)
	return made


## Builds a closed wall from `a` to `b`, `thick` through, its foot `wall_foot_sink` below the line
## and its top `height` above it, cut into columns and rows of `row_step`. The top is a seeded
## function of distance along the wall: noise keyed by `seed_for(wall_name)`, stretched so its
## height spread is exactly `wall_top_wobble`, so no top is dead level and one name and place seed
## always give the same wall. Each corner is moved sideways by `warp` at `warp_amount`, so the
## wall's line is never dead straight while its top heights stay as drawn. `foot_row` above 0 puts a
## row of vertices that high above the line and the rows above it evenly up to the top (story 018),
## so the light baked at the wall's foot is sampled in the open, never only below the ground.
## `top_wobble` at or above 0 replaces `wall_top_wobble` as the top's height spread for this wall.
func wall(shader: StringName, wall_name: StringName, a: Vector3, b: Vector3, height: float,
		thick: float, solid: bool = true, warp_amount: float = 1.0, foot_row: float = 0.0,
		top_wobble: float = -1.0) -> int:
	_begin(&"wall")
	if not _shader_ok(shader):
		return 0
	var along: Vector3 = b - a
	var flat: Vector3 = Vector3(along.x, 0.0, along.z)
	if flat.length() < 0.01 or height <= 0.0 or thick <= 0.0:
		_refuse("wall '%s' has no length, height or thickness" % wall_name)
		return 0
	var forward: Vector3 = flat.normalized()
	var side: Vector3 = forward.cross(Vector3.UP) * (thick * 0.5)
	var columns: int = maxi(1, ceili(along.length() / _knobs.row_step))
	var wobble: float = top_wobble if top_wobble >= 0.0 else _knobs.wall_top_wobble
	var tops: PackedFloat64Array = _wall_tops(wall_name, along.length(), columns, height, wobble)
	var foot: float = foot_row if foot_row > 0.0 and foot_row < height - wobble * 0.5 else -_knobs.wall_foot_sink
	var rows: int = maxi(1, ceili((height + wobble * 0.5 - foot) / _knobs.row_step))
	if foot > -_knobs.wall_foot_sink:
		rows += 1
	var plus: Array[PackedVector3Array] = []
	var minus: Array[PackedVector3Array] = []
	for i: int in columns + 1:
		var on_line: Vector3 = a.lerp(b, float(i) / columns)
		var column_plus: PackedVector3Array = PackedVector3Array()
		var column_minus: PackedVector3Array = PackedVector3Array()
		for j: int in rows + 1:
			var up: Vector3 = Vector3.UP * _wall_row(j, rows, foot, tops[i])
			column_plus.append(_warp_flat(on_line + side + up, warp_amount))
			column_minus.append(_warp_flat(on_line - side + up, warp_amount))
		plus.append(column_plus)
		minus.append(column_minus)
	var made: int = 0
	for i: int in columns:
		for j: int in rows:
			made += _quad(shader, plus[i][j], plus[i + 1][j], plus[i + 1][j + 1], plus[i][j + 1], side, solid)
			made += _quad(shader, minus[i][j], minus[i + 1][j], minus[i + 1][j + 1], minus[i][j + 1], -side, solid)
		made += _quad(shader, plus[i][rows], plus[i + 1][rows], minus[i + 1][rows], minus[i][rows], Vector3.UP, solid)
		made += _quad(shader, plus[i][0], plus[i + 1][0], minus[i + 1][0], minus[i][0], Vector3.DOWN, solid)
	for j: int in rows:
		made += _quad(shader, plus[0][j], minus[0][j], minus[0][j + 1], plus[0][j + 1], -forward, solid)
		made += _quad(shader, plus[columns][j], minus[columns][j], minus[columns][j + 1],
				plus[columns][j + 1], forward, solid)
	return made


## Builds a slab between two rooms (story 090 lead ruling 6): the axis-aligned box from `lo` to `hi`,
## thin along `axis` (`Vector3.RIGHT`, `UP` or `BACK`), drawn as its two broad faces only. The face
## at `lo` along `axis` looks along `-axis` and is laid in room `room_lo`; the face at `hi` looks
## along `axis` and is laid in room `room_hi`. So a wall or floor between two rooms puts each face in
## the room it faces, which `box` (all six faces in the current room) cannot. Both faces are cut in
## `row_step` squares on the builder's grid and not warped; the rims are not drawn (the caller
## closes them where they show); the current room is kept. Refused: an undeclared room, another
## axis, or a slab with no extent. Returns how many triangles it made.
func slab(shader: StringName, lo: Vector3, hi: Vector3, axis: Vector3, room_lo: StringName,
		room_hi: StringName, solid: bool = true) -> int:
	_begin(&"slab")
	if not _shader_ok(shader):
		return 0
	var index_lo: int = _room_index(room_lo)
	var index_hi: int = _room_index(room_hi)
	if index_lo < 0 or index_hi < 0:
		_refuse("room '%s' is not declared" % (room_lo if index_lo < 0 else room_hi))
		return 0
	var k: int = [Vector3.RIGHT, Vector3.UP, Vector3.BACK].find(axis)
	if k < 0:
		_refuse("axis %s is not RIGHT, UP or BACK" % axis)
		return 0
	if lo.x >= hi.x or lo.y >= hi.y or lo.z >= hi.z:
		_refuse("an empty slab from %s to %s" % [point_text(lo), point_text(hi)])
		return 0
	var u: int = (k + 1) % 3
	var v: int = (k + 2) % 3
	var us: PackedFloat64Array = _splits(lo[u], hi[u])
	var vs: PackedFloat64Array = _splits(lo[v], hi[v])
	var kept: int = _room
	var made: int = 0
	for side: int in 2:
		_room = index_lo if side == 0 else index_hi
		var at: float = lo[k] if side == 0 else hi[k]
		var toward: Vector3 = -axis if side == 0 else axis
		for i: int in us.size() - 1:
			for j: int in vs.size() - 1:
				var corners: Array[Vector3] = []
				for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
					var p: Vector3 = Vector3.ZERO
					p[k] = at
					p[u] = us[c.x]
					p[v] = vs[c.y]
					corners.append(p)
				made += _quad(shader, corners[0], corners[1], corners[2], corners[3], toward, solid)
	_room = kept
	return made


## Builds a cut-out card standing on `base_centre`: `right` is half its width and `up` its full
## height; it faces `right.cross(up)`, its texture runs 0 to 1, and it collides with nothing.
## Inside a plant (`plant`) any shader but `PlaceShaderTable.CUTOUT` is refused, naming the plant
## (story 031 lead ruling 2).
func card(shader: StringName, base_centre: Vector3, right: Vector3, up: Vector3) -> int:
	_begin(&"card")
	if not _shader_ok(shader):
		return 0
	if _plant >= 0 and shader != PlaceShaderTable.CUTOUT:
		_refuse("plant '%s': a card drawn with '%s'; a plant's cards are cut out at a threshold with '%s', never blended"
				% [_plant_names[_plant], shader, PlaceShaderTable.CUTOUT])
		return 0
	if right.cross(up).length_squared() < 1e-12:
		_refuse("a card with no area")
		return 0
	var p0: Vector3 = base_centre - right
	var p1: Vector3 = base_centre + right
	var p2: Vector3 = p1 + up
	var p3: Vector3 = p0 + up
	var none: PackedVector2Array = PackedVector2Array()
	return _record(shader, p0, p2, p1, false, none,
			PackedVector2Array([Vector2(0, 1), Vector2(1, 0), Vector2(1, 1)])) \
			+ _record(shader, p0, p3, p2, false, none,
			PackedVector2Array([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0)]))


## Builds a sprite: a quad `size` wide that always faces the eye, every corner at `centre` and
## moved out by the shader along its view-space offset, turned by `roll`. Its front face is to
## the eye (view-space normal (0, 0, 1)), as ADR-0002's sprite row needs to take light. It
## collides with nothing. Returns 2, or 0 when refused.
func sprite(shader: StringName, centre: Vector3, size: float, roll: float = 0.0) -> int:
	_begin(&"sprite")
	if not _shader_ok(shader):
		return 0
	if size <= 0.0:
		_refuse("a sprite with no size")
		return 0
	var corners: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var made: int = 0
	# Clockwise seen from +z, the eye's side in view space: the engine's front face.
	for order: PackedInt32Array in [PackedInt32Array([0, 2, 1]), PackedInt32Array([0, 3, 2])]:
		var offsets: PackedVector2Array = PackedVector2Array()
		var uvs: PackedVector2Array = PackedVector2Array()
		for i: int in order:
			offsets.append(corners[i].rotated(roll) * size * 0.5)
			uvs.append(Vector2(0.5 + corners[i].x * 0.5, 0.5 - corners[i].y * 0.5))
		made += _record(shader, centre, centre, centre, false, offsets, uvs)
	return made


# --- layers and joins (story 020) --------------------------------------------------------------

## Hands the builder the way a join reads where a mark stands: `reader.call(mark_name)` returns
## the mark's `Transform3D` in the place's space (the bake hands `PlaceLayout.anchor`, which fails
## the bake by name on a missing mark).
func set_mark_reader(reader: Callable) -> void:
	_mark_reader = reader


## Declares layer `layer_name` with its floor at `floor_y` metres (ADR-0001 Amendment 2026-12-14
## (b)). With `opens_from` (a part id) the layer is sealed: the bake does not ask that it be reached
## from the arrival until that part is open, only that it is reached then. A name used twice, or a
## floor within `PlaceLayers.LAYER_SLACK` of another's, is refused.
func layer(layer_name: StringName, floor_y: float, opens_from: StringName = &"") -> void:
	_begin(&"layer")
	var fault: String = _layers.add_layer(layer_name, floor_y, opens_from)
	if not fault.is_empty():
		_refuse(fault)


## Declares a join of `kind` (`PlaceLayers.KINDS`) from mark `mark_a` to mark `mark_b`; a `lift`
## or `far_side_gate` names its part as `part_id`, built in this script. A `ladder` is also drawn
## here (rails and rungs, `PlaceLayers.ladder_pieces`, in the room and tile current) and leaves a
## `climb` placement at `mark_a`, its foot. A bad kind, a missing part id, a part id on a kind that
## takes none, or no mark reader is refused.
func join(kind: StringName, mark_a: StringName, mark_b: StringName, part_id: StringName = &"") -> void:
	_begin(&"join")
	if not _mark_reader.is_valid():
		_refuse("no layout to read marks '%s' and '%s' from" % [mark_a, mark_b])
		return
	var a: Transform3D = _mark_reader.call(mark_a)
	var b: Transform3D = _mark_reader.call(mark_b)
	var fault: String = _layers.add_join(kind, mark_a, mark_b, a, b, part_id)
	if not fault.is_empty():
		_refuse(fault)
		return
	if kind != &"ladder":
		return
	var frames: Array[Transform3D] = []
	var halves: PackedVector3Array = PackedVector3Array()
	PlaceLayers.ladder_pieces(a, b.origin, frames, halves)
	if frames.is_empty():
		_refuse("a ladder from '%s' to '%s' too short to hold a rung" % [mark_a, mark_b])
		return
	for i: int in frames.size():
		_straight_box(PlaceLayers.LADDER_SHADER, frames[i], halves[i], PlaceLayers.LADDER_SOLID)
	var climb: PlacementInfo = PlacementInfo.new()
	climb.id = "%s:%s:%s" % [PlaceLayers.CLIMB_KIND, mark_a, mark_b]
	climb.kind = PlaceLayers.CLIMB_KIND
	climb.transform = a
	climb.data = {"to": String(mark_b), "height": b.origin.y - a.origin.y}
	_climbs.append(climb)


## Declares far layer `layer_name` (story 038, `PlaceKitFarLayer`): a silhouette of top-line recipe
## `profile` standing `distance` m off and at most `height` m high. `params` may give `from` (the
## eye point it is measured from, a `Vector3`; the middle of the place's cells when left out) and
## `toward` (the bearing its arc is about; +x when left out). Its top line is drawn from
## `seed_for` on `far_layer/<layer_name>`. Refused: a name declared twice, a distance or height
## not above 0.
func far_layer(layer_name: StringName, profile: StringName, distance: float, height: float, params: Dictionary = {}) -> void:
	_begin(&"far_layer")
	for row: Dictionary in _far_layers:
		if row["name"] == layer_name:
			_refuse("far layer '%s' is declared twice" % layer_name)
			return
	if distance <= 0.0 or height <= 0.0:
		_refuse("far layer '%s': distance %s m and height %s m must both be above 0" % [layer_name, distance, height])
		return
	_far_layers.append({"name": layer_name, "profile": profile, "distance": distance, "height": height,
			"has_from": params.has("from"), "from": params.get("from", Vector3.ZERO),
			"toward": params.get("toward", Vector3.RIGHT), "seed": seed_for(StringName("far_layer/%s" % layer_name))})


## Returns the far layers declared, in call order: one dictionary each (`name`, `profile`,
## `distance`, `height`, `has_from`, `from`, `toward`, `seed`).
func far_layers() -> Array[Dictionary]:
	return _far_layers.duplicate(true)


## Declares far form `form_name` (story 038, lead ruling 4): the cheap form of a landmark, `corners`
## three a triangle in the place's space, clockwise seen from outside. Like a far layer it is in no
## cell, room, collision or light bake; when `drawn` it is saved in `far.scn` beside the cells
## (`PlaceKitFarLayer.save`). A kit piece built at `PlaceKitPiece.Detail.FAR` calls this. Refused: a
## name declared twice, corners that are not whole triangles.
func far_form(form_name: StringName, corners: PackedVector3Array, drawn: bool = true) -> void:
	_begin(&"far_form")
	for row: Dictionary in _far_forms:
		if row["name"] == form_name:
			_refuse("far form '%s' is declared twice" % form_name)
			return
	if corners.is_empty() or corners.size() % 3 != 0:
		_refuse("far form '%s': %d corners are not whole triangles" % [form_name, corners.size()])
		return
	_far_forms.append({"name": form_name, "corners": corners, "drawn": drawn})


## Returns the far forms declared, in call order: one dictionary each (`name`, `corners`, `drawn`).
func far_forms() -> Array[Dictionary]:
	return _far_forms.duplicate(true)


## Declares landmark `landmark_name` (story 038, lead rulings 5 and 6), its outline far form
## `form_name` (declared before by `far_form`). A landmark that stands in the place carries the name
## of its `landmark` mark in the layout; `overlook` marks name it. The bake compares every pair's
## top profiles and holds each overlook's sight of it (`PlaceKitLandmark.check`). Refused: a name
## declared twice.
func landmark(landmark_name: StringName, form_name: StringName) -> void:
	_begin(&"landmark")
	for row: Dictionary in _landmarks:
		if row["name"] == landmark_name:
			_refuse("landmark '%s' is declared twice" % landmark_name)
			return
	_landmarks.append({"name": landmark_name, "form": form_name})


## Returns the landmarks declared, in call order: one dictionary each (`name`, `form`).
func landmarks() -> Array[Dictionary]:
	return _landmarks.duplicate(true)


## Declares the centre line of road `road_name`, `points` in the place's space on the ground, for a
## road `terrain` did not lay (a street of slabs, a stair); `terrain` declares each of its field's
## roads itself. `lead_path` reads it (story 040). Refused: a name declared twice, under two points.
func road_line(road_name: StringName, points: PackedVector3Array) -> void:
	_begin(&"road_line")
	if _road_lines.has(road_name):
		_refuse("road '%s' is declared twice" % road_name)
		return
	if points.size() < 2:
		_refuse("road '%s': %d points are not a line" % [road_name, points.size()])
		return
	_road_lines[road_name] = points.duplicate()


## Returns each road's centre line by name: every `road_line`, and each road a `terrain` laid.
func road_lines() -> Dictionary[StringName, PackedVector3Array]:
	return _road_lines.duplicate(true)


## Asks the bake to check that road `road_name` leads the eye to landmark `landmark_name` (story 040
## ruling 3; `PlaceKitComposition`): walked toward the landmark, `lead_share` of its samples must
## run within `lead_angle` of the landmark's bearing with its top in clear sight. A road that does
## not is a warning in the bake report naming its longest stretch that does not.
func lead_path(road_name: StringName, landmark_name: StringName) -> void:
	_ask(LEAD_PATH, false, [road_name, landmark_name] as Array[StringName])


## As `lead_path`, but a road that does not lead the eye fails the bake.
func require_lead_path(road_name: StringName, landmark_name: StringName) -> void:
	_ask(LEAD_PATH, true, [road_name, landmark_name] as Array[StringName])


## Asks the bake to check that each of far layers `layer_names` is paler than the next nearer of
## them (story 040 ruling 2). A layer that is not is a warning in the bake report naming both.
func paler_layers(layer_names: Array[StringName]) -> void:
	_ask(PALER_LAYERS, false, layer_names.duplicate())


## As `paler_layers`, but a layer that is not paler than the nearer one fails the bake.
func require_paler_layers(layer_names: Array[StringName]) -> void:
	_ask(PALER_LAYERS, true, layer_names.duplicate())


## Asks the bake to check that nothing stands between an eye over layout mark `anchor_name` and the
## top of landmark `landmark_name` (story 040 rulings 2 and 4): story 038's overlook ray, from any
## mark. A blocked sight is a warning in the bake report naming the piece that blocks it.
func clear_overlook(anchor_name: StringName, landmark_name: StringName) -> void:
	_ask(CLEAR_OVERLOOK, false, [anchor_name, landmark_name] as Array[StringName])


## As `clear_overlook`, but a blocked sight fails the bake.
func require_clear_overlook(anchor_name: StringName, landmark_name: StringName) -> void:
	_ask(CLEAR_OVERLOOK, true, [anchor_name, landmark_name] as Array[StringName])


## Returns the composition checks asked for, in call order: one dictionary each (`check`, one of
## `LEAD_PATH`, `PALER_LAYERS` or `CLEAR_OVERLOOK`; `require`, true for a `require_` twin; `names`, what it named).
func compositions() -> Array[Dictionary]:
	return _compositions.duplicate(true)


## Declares the place a test place (story 090 lead ruling 3): the bake writes `test_only` into its
## manifest, and the catalogue's player-facing list skips it.
func test_only() -> void:
	_begin(&"test_only")
	_test_only = true


## Returns true when the place script declared `test_only()`.
func is_test_only() -> bool:
	return _test_only


## Returns the declared layers and joins.
func layers() -> PlaceLayers:
	return _layers


## Declares the zone `zone_name` (place pipeline story 026 lead ruling 1): `outline` is a closed
## layout line, read in plan (x, z); a last point on the first is dropped. Refused: no name, a name
## given twice, fewer than 3 points. The bake's `zones` step checks it.
func zone(zone_name: StringName, outline: PackedVector3Array) -> void:
	_begin(&"zone")
	var refusal: String = _zones.add_zone(zone_name, outline)
	if refusal != "":
		_refuse(refusal)


## Gives the stretch of the border zones `zone_a` and `zone_b` share along `line` (a layout line,
## read in plan) the treatment `treatment`, one of `PlaceZones.TREATMENTS` (story 026 lead ruling
## 1). `boundary_name` names it in the bake's lines; left empty it is "boundary #n". Refused: a zone
## not declared before it, one zone on both sides, another treatment, a line under 2 points.
func boundary(zone_a: StringName, zone_b: StringName, treatment: StringName, line: PackedVector3Array,
		boundary_name: StringName = &"") -> void:
	_begin(&"boundary")
	var named: StringName = boundary_name if boundary_name != &"" else StringName("boundary #%d" % _call_number)
	var refusal: String = _zones.add_boundary(zone_a, zone_b, treatment, line, named)
	if refusal != "":
		_refuse(refusal)


## Returns the declared zones and boundaries.
func zones() -> PlaceZones:
	return _zones


## Returns the declared joins, in the script's order.
func joins() -> Array[JoinInfo]:
	return _layers.joins


## Returns the `climb` placements the ladders left, in the script's order.
func climbs() -> Array[PlacementInfo]:
	return _climbs


## Declares part `part_id` a trigger of `kind` (place pipeline story 051 lead ruling 1: a plate, a
## lever or a counterweight of the kit): a placement of that id and kind at `at`, its settings a
## deep copy of `settings` (`{"drives": [{"part": <part id>, "pose": <pose name>}, ...], "mode": ...}`
## and the kind's own). The bake's `triggers` step checks it once the parts are baked. Refused: an
## empty id or kind, an id declared twice.
func trigger(part_id: String, kind: StringName, at: Transform3D, settings: Dictionary) -> void:
	_begin(&"trigger")
	if part_id.is_empty() or kind == &"":
		_refuse("a trigger needs a part id and a kind ('%s', '%s')" % [part_id, kind])
		return
	for info: PlacementInfo in _triggers:
		if info.id == part_id:
			_refuse("trigger '%s' is declared twice" % part_id)
			return
	var info: PlacementInfo = PlacementInfo.new()
	info.id = part_id
	info.kind = kind
	info.transform = at
	info.data = settings.duplicate(true)
	_triggers.append(info)


## Returns the trigger placements `trigger` declared, in the script's order.
func triggers() -> Array[PlacementInfo]:
	return _triggers


## Declares the puzzle with placed id `id` (place pipeline story 052 lead ruling 1: a placed id
## `<place_name>/puzzle/<name>` listed live with kind `puzzle`) and returns its declaration, whose
## `element`, `state`, `rule` and `goal` calls chain. The `ids` step counts the id present; the
## `puzzles` step checks the rest once the parts are baked and the triggers checked.
func puzzle(id: String) -> PlacePuzzleDecl:
	_begin(&"puzzle")
	var decl: PlacePuzzleDecl = PlacePuzzleDecl.new(id)
	_puzzles.append(decl)
	return decl


## Returns the puzzles `puzzle` declared, in call order.
func puzzles() -> Array[PlacePuzzleDecl]:
	return _puzzles


# --- worn stone (story 087) ----------------------------------------------------------------------

## Hands the builder the worn-stone figures `knobs` (a growth state's row of
## `place_wear_knobs.json`) that `stair`, `paving` and `corner_dirt` read. Each line of `problems`
## (the file's faults, by field name) is refused here, so `check()` fails the bake on a bad file.
func set_wear(knobs: PlaceWearKnobs, problems: PackedStringArray = PackedStringArray()) -> void:
	_begin(&"set_wear")
	for line: String in problems:
		_refuse(line)
	if knobs == null:
		if problems.is_empty():
			_refuse("no wear knobs")
		return
	_wear = knobs
	_worn = WornStone.new(self, _knobs.row_step, _knobs.warp_reach, knobs)


## Builds a worn flight from `foot` (the first riser's foot, on the flight's middle line) rising
## `rise` over `steps` risers along `along`, each tread about `going` deep and the flight `width`
## wide, its back run `back_tuck` into the wall that lies toward `against`. Risers vary by up to
## `riser_spread` and sum to `rise`; goings vary by up to `going_spread` and sum to the run; no tread
## is level, nosings are worn in the walking band, risers lean back, the open side is one battered
## face, its arris chipped; dirt in its inner corners when the row says so. Seeded by
## `seed_for(stair_name)`. Refused: no wear knobs, a bad direction, or a riser that would pass
## min(`step_height`, `agent_max_climb`) less `riser_margin` (naming `riser_spread`). Returns how
## many triangles it made.
## With `open_tucked` (story 091) the open side meets a closed mass too: it is drawn plumb, the treads
## run `back_tuck` into that mass as their backs do, and no tread is cut short or chipped there, so no
## slit opens between the flight and the mass under any wear row. With `ends_cut` (story 091 ruling 7)
## a floor is cut exactly at the flight's foot and far end: no drawn or walked point passes either
## end, since the line wander is held back to it. Gate court's flights do not use it, so their
## signed stills stand. With `back_held` (story 044 ruling 12) every drawn and walked point and every
## corner is held across the flight to within `back_tuck` of its back line, the wall side toward
## `against`, as `ends_cut` holds them along it: no wander or dirt carries a tread past the tuck.
## Gate court's flights do not use it either. `check()` fails a flight with less than the agent
## height and `WornStone.HEAD_SPARE` clear over any of its walked treads.
func stair(shader: StringName, stair_name: StringName, foot: Vector3, along: Vector3, rise: float,
		steps: int, going: float, width: float, against: Vector3, open_tucked: bool = false,
		ends_cut: bool = false, back_held: bool = false) -> int:
	_begin(&"stair")
	if not _shader_ok(shader) or not _wear_ok():
		return 0
	return _worn.stair(shader, stair_name, foot, along, rise, steps, going, width, against, open_tucked, ends_cut,
			back_held)


## Lays settled, jointed paving over `areas` (rectangles in plan, x and z) less `holes`, at about
## `y0`: courses of slabs, a slow roll, settled, sunk, broken and patched slabs, V joints; within
## `contact_fade` of every rectangle of `contacts` (wall feet, thresholds) the wear fades to `y0`.
## Seeded by `seed_for(paving_name)`. Returns how many triangles it made.
func paving(shader: StringName, paving_name: StringName, areas: Array[Rect2], holes: Array[Rect2],
		contacts: Array[Rect2], y0: float = 0.0) -> int:
	_begin(&"paving")
	if not _shader_ok(shader) or not _wear_ok():
		return 0
	return _worn.paving(shader, paving_name, areas, holes, contacts, y0)


## Lays seeded runs of an earth wedge along the inner corner `line` (points on the floor at the
## wall's or riser's foot), sloping out toward `side`, its top run `inset` back into the wall: at most
## `dirt_height_max` high and `dirt_slope_max_deg` steep. Its line corners stand in the open in front
## of the drawn upright faces already built along `line` (story 087 ruling 37), so call it after the
## walls it meets. Seeded by `seed_for(dirt_name)`. Refused:
## no wear knobs, fewer than 2 points, or no `earth` ground kind. Returns how many triangles it made.
func corner_dirt(dirt_name: StringName, line: PackedVector3Array, side: Vector3, inset: float = 0.4,
		shader: StringName = &"spatial_env_baked") -> int:
	_begin(&"corner_dirt")
	if not _shader_ok(shader) or not _wear_ok():
		return 0
	return _worn.corner_dirt(shader, dirt_name, line, side, inset)


## Sets the ground look table and the blend's width (metres) `terrain` draws with, in place of the
## shipped `place_ground_look.json` and `place_bake_knobs.json`'s `blend_width`, which `terrain` reads
## itself when none was set (place pipeline story 029, lead rulings 2 to 4).
func set_ground_look(look: PlaceGroundLook, blend_width: float) -> void:
	_look = look
	_blend_width = blend_width


## Lays the ground of `field` over `area` (x and z) as `PlaceTerrainMesh` meshes it (place pipeline
## story 024), solid, in the current room: the ground the party stands on and the picture are the
## same triangles. `shader` must be a place's grounded shader; the ground itself is drawn with
## `TERRAIN_SHADER`, each triangle with the tile of its ground kind from the ground look table
## (story 029, lead ruling 3; the current `tile` is not read) and its neighbours' kinds blended in
## across `blend_width` at every kind border, at most three kinds a triangle (`PlaceGroundBlend`;
## ruling 4). Under the field's water a face is cut on the depth lines and each bed piece is a face of
## its own kind (`wade` or `deep_water`) to the tile and to the blend (story 034 ruling 11). A kind the mesh uses with no row in the table, or whose row's texture file is missing,
## refuses the terrain naming the kind (ruling 2). A triangle's `ground_kind`, what collision
## reads, stays its face's own kind (ruling 5). Each face takes its own ground kind (`rock` when
## steep, else its shape's `ground` tag, else `grass`); the current kind is kept for the calls after.
## `lines` (points in plan) are meshed finer, as each pass's line is. Then each `cell_size` cell's
## terrain triangles are held to `budgets`' `terrain_cell` row: a cell over it fails the bake,
## naming the terrain, the cell and its count. Refused: no field or budgets, a bad area, or a
## ground kind not in the place's list; nothing is laid. An area with an edge within the field's
## `terrain_edge_clear` of a cell border (lead ruling 8) adds a bake line naming the edge and the
## border, and nothing is laid.
## Roads (story 025): each of the field's roads steeper than `road_grade_max` along a stretch fails
## the bake, one line a stretch naming the road and where the stretch starts and ends along it.
## With `sun_yaw` (the layout's knob, degrees), each road segment within `sun_road_clear` of the
## sun's ground direction is a warning naming the road and the segment; a field with a road and no
## `sun_yaw` (NAN) is refused, so no road goes unchecked. Returns how many triangles it made.
func terrain(shader: StringName, terrain_name: StringName, field: PlaceHeightField, area: Rect2,
		budgets: PlaceKitBudgets, cell_size: float, lines: Array[PackedVector2Array] = [],
		sun_yaw: float = NAN) -> int:
	_begin(&"terrain")
	if not _shader_ok(shader):
		return 0
	if field == null or budgets == null or cell_size <= 0.0:
		_refuse("terrain '%s': no field, no budgets or no cell size" % terrain_name)
		return 0
	if not _terrain_edges_clear(terrain_name, area, cell_size, field.knobs().terrain_edge_clear):
		return 0
	var roads: Array[PlaceTerrainRoad] = field.roads()
	if not roads.is_empty() and is_nan(sun_yaw):
		_refuse("terrain '%s': it has roads and no sun_yaw to hold them off the sun's line" % terrain_name)
		return 0
	for road: PlaceTerrainRoad in roads:
		for line: String in road.grade_problems():
			add_problem("terrain #%d '%s': %s" % [_call_number, terrain_name, line])
		for line: String in road.sun_warnings(sun_yaw):
			add_warning("terrain #%d '%s': %s" % [_call_number, terrain_name, line])
		var centre: PackedVector3Array = PackedVector3Array()
		var plan: PackedVector2Array = road.sample_points()
		for i: int in plan.size():
			centre.append(Vector3(plan[i].x, road.profile_at(road.shape.length() * i / float(maxi(plan.size() - 1, 1))), plan[i].y))
		_road_lines[road.shape.shape_name] = centre
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(field, area, lines)
	for line: String in mesh.problems:
		_refuse("terrain '%s': %s" % [terrain_name, line])
	if not mesh.problems.is_empty():
		return 0
	for kind: StringName in mesh.kinds_used():
		if not _ground_kinds.has(kind):
			_refuse("terrain '%s': ground kind '%s' is not in world_ground_kinds.json" % [terrain_name, kind])
			return 0
	var wade_depth: float = 0.0
	if not field.waters().is_empty():
		var problems: PackedStringArray = PackedStringArray()
		wade_depth = PlaceTerrainWater.read_wade_depth(PlaceTerrainWater.MOVEMENT_FILE, problems)
		for line: String in problems:
			_refuse("terrain '%s': %s" % [terrain_name, line])
		if not problems.is_empty():
			return 0
		for water: PlaceTerrainWater in field.waters():
			for line: String in water.grade_problems():
				add_problem("terrain #%d '%s': %s" % [_call_number, terrain_name, line])
	if not _read_ground_look(terrain_name):
		return 0
	var looked: Array[StringName] = mesh.kinds_used()
	if wade_depth > 0.0:
		# A bed face is drawn with its own kind's tile (story 034 ruling 11).
		for kind: StringName in [PlaceTerrainWater.DEEP, PlaceTerrainWater.WADE] as Array[StringName]:
			if not looked.has(kind):
				looked.append(kind)
	var unlooked: PackedStringArray = _look.problems_for(looked)
	for line: String in unlooked:
		_refuse("terrain '%s': %s" % [terrain_name, line])
	if not unlooked.is_empty():
		return 0
	# The faces as laid: each mesh triangle, or its pieces where water lies over it. A bed piece is a
	# face of its own kind (`wade` or `deep_water`) to the blend, so it is drawn with that kind's
	# tile and blends to the bank's kind as any border does (story 034 ruling 11).
	var laid_positions: PackedVector3Array = mesh.positions.duplicate()
	var laid_corners: PackedInt32Array = PackedInt32Array()
	var laid_kinds: Array[StringName] = []
	var cut_corners: Dictionary[Vector3i, int] = {}
	for t: int in mesh.triangle_count():
		var c: PackedVector3Array = mesh.corners(t)
		var pieces: Array[PackedVector3Array] = [c]
		var kinds: Array[StringName] = [mesh.kinds[t]]
		if wade_depth > 0.0:
			_bed_pieces(field, c, mesh.kinds[t], wade_depth, pieces, kinds)
		for n: int in pieces.size():
			for p: Vector3 in pieces[n]:
				var own: int = c.find(p)
				if own >= 0:
					laid_corners.append(mesh.triangles[t * 3 + own])
					continue
				var key: Vector3i = Vector3i((p / CUT_WELD).round())
				if not cut_corners.has(key):
					cut_corners[key] = laid_positions.size()
					laid_positions.append(p)
				laid_corners.append(cut_corners[key])
			laid_kinds.append(kinds[n])
	var blend: PlaceGroundBlend = PlaceGroundBlend.build(laid_positions, laid_corners, laid_kinds, _blend_width)
	var was: StringName = _ground
	var made: int = 0
	var per_cell: Dictionary[Vector2i, int] = {}
	for t: int in laid_kinds.size():
		var a: Vector3 = laid_positions[laid_corners[t * 3]]
		var b: Vector3 = laid_positions[laid_corners[t * 3 + 1]]
		var c: Vector3 = laid_positions[laid_corners[t * 3 + 2]]
		_ground = laid_kinds[t]
		if _record(TERRAIN_SHADER, a, b, c, true) == 0:
			continue
		var lay: PlaceGroundBlend.Lay = blend.lay(t, _look)
		var lay_tiles: PackedStringArray = PackedStringArray()
		var lay_metres: PackedFloat32Array = PackedFloat32Array()
		for kind: StringName in lay.kinds:
			lay_tiles.append(_look.texture(kind))
			lay_metres.append(_look.tile_metres(kind))
		var laid: BuilderTriangle = _triangles[_triangles.size() - 1]
		laid.tile = _look.texture(laid_kinds[t])
		laid.blend_kinds = PackedStringArray(lay.kinds)
		laid.blend_tiles = lay_tiles
		laid.blend_metres = lay_metres
		laid.weights = lay.uv2
		made += 1
		var mid: Vector3 = (a + b + c) / 3.0
		var cell: Vector2i = Vector2i(floori(mid.x / cell_size), floori(mid.z / cell_size))
		per_cell[cell] = per_cell.get(cell, 0) + 1
	_ground = was
	var most: int = budgets.limit(TERRAIN_BUDGET, 1.0)
	var cells: Array[Vector2i] = []
	cells.assign(per_cell.keys())
	cells.sort()
	for cell: Vector2i in cells:
		if most < 0 or per_cell[cell] > most:
			add_problem("terrain #%d '%s': cell %d_%d has %d terrain triangles, over its budget of %d (%s)"
					% [_call_number, terrain_name, cell.x, cell.y, per_cell[cell], most, TERRAIN_BUDGET])
	return made


# Reads the ground look table and the blend's width from their shipped files when none was set;
# false, with the terrain refused, when either does not read.
func _read_ground_look(terrain_name: StringName) -> bool:
	if _look != null and _blend_width > 0.0:
		return true
	var problems: PackedStringArray = PackedStringArray()
	var look: PlaceGroundLook = PlaceGroundLook.read_file(PlaceGroundLook.FILE, problems)
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	for line: String in problems:
		_refuse("terrain '%s': %s" % [terrain_name, line])
	if look == null or bake == null:
		return false
	_look = look
	_blend_width = bake.blend_width
	return true


# True when every corner of every piece of `bed` is a finite point.
static func _cut_is_finite(bed: PlaceTerrainWater.Cut) -> bool:
	for piece: PackedVector3Array in bed.pieces:
		for p: Vector3 in piece:
			if not p.is_finite():
				return false
	return true


# Replaces `pieces` and `kinds` (the terrain triangle `corners` of kind `kind`) with the triangle cut
# on the `wade_depth` line under the field's water (story 027, lead ruling 2): a piece deeper than
# it is `deep_water`, a shallower one under the surface `wade`, the rest keeps `kind`.
func _bed_pieces(field: PlaceHeightField, corners: PackedVector3Array, kind: StringName,
		wade_depth: float, pieces: Array[PackedVector3Array], kinds: Array[StringName]) -> void:
	var depths: PackedFloat64Array = PackedFloat64Array()
	var wet: bool = false
	for p: Vector3 in corners:
		var d: float = field.water_depth(p.x, p.z, p.y)
		depths.append(d)
		wet = wet or d > 0.0
	if not wet:
		return
	var bed: PlaceTerrainWater.Cut = PlaceTerrainWater.cut(corners, depths, wade_depth)
	if not _cut_is_finite(bed):
		# A corner the water is not drawn over reads -INF, and a cut from it has no place (story
		# 030: a stream that ends at a fall's lip, deep at its end over ground that drops away).
		# It is read as standing `UNDRAWN_ABOVE` over the water, so the cut falls beside the
		# drawn corners.
		for i: int in depths.size():
			if not is_finite(depths[i]):
				depths[i] = -UNDRAWN_ABOVE
		bed = PlaceTerrainWater.cut(corners, depths, wade_depth)
	pieces.clear()
	kinds.clear()
	for n: int in bed.pieces.size():
		var p: PackedVector3Array = bed.pieces[n]
		var mid: Vector3 = (p[0] + p[1] + p[2]) / 3.0
		pieces.append(p)
		if bed.deeper[n] == 1:
			kinds.append(PlaceTerrainWater.DEEP)
		elif field.water_depth(mid.x, mid.z, mid.y) > 0.0:
			kinds.append(PlaceTerrainWater.WADE)
		else:
			kinds.append(kind)


## Lays the surface of each of `field`'s ponds and rivers (story 027, lead rulings 1 to 3), drawn
## with `shader` (`spatial_env_water`, whose look is period-rendering's) in the current room and
## tile: meshed on the `water_step` grid and cut on Movement's `wade_depth` line (read from
## `movement_tuning.json`), the deeper pieces solid with ground kind `deep_water`, the shallower
## drawn only. The cuts' segments are kept as the edge line, for `edge_walls`. The current kind is
## kept for the calls after. Refused: no field, or no `wade_depth`. Returns how many triangles it
## made.
## Each face is drawn with the current tile, or with `WATER_TILE` when there is none, and carries
## the depth of water under its corners (`BuilderTriangle.depths`, from `field`'s bed), by which the
## bake gives it its cover (story 027's fix, rulings 2 and 3).
func water(shader: StringName, water_name: StringName, field: PlaceHeightField) -> int:
	_begin(&"water")
	if not _shader_ok(shader):
		return 0
	if field == null:
		_refuse("water '%s': no field" % water_name)
		return 0
	var problems: PackedStringArray = PackedStringArray()
	var wade_depth: float = PlaceTerrainWater.read_wade_depth(PlaceTerrainWater.MOVEMENT_FILE, problems)
	for line: String in problems:
		_refuse("water '%s': %s" % [water_name, line])
	if not problems.is_empty():
		return 0
	if not _ground_kinds.has(PlaceTerrainWater.DEEP) or not _ground_kinds.has(PlaceTerrainWater.WADE):
		_refuse("water '%s': ground kinds '%s' and '%s' must be in world_ground_kinds.json"
				% [water_name, PlaceTerrainWater.DEEP, PlaceTerrainWater.WADE])
		return 0
	_water_knobs = field.knobs()
	var was: StringName = _ground
	var was_tile: String = _tile
	if _tile.is_empty():
		_tile = WATER_TILE
	var made: int = 0
	for body: PlaceTerrainWater in field.waters():
		var surface: PlaceTerrainWater.Surface = body.surface_mesh(field.height, wade_depth)
		for t: int in surface.deep.size():
			var deep: bool = surface.deep[t] == 1
			_ground = PlaceTerrainWater.DEEP if deep else PlaceTerrainWater.WADE
			if _record(shader, surface.corners[t * 3], surface.corners[t * 3 + 1],
					surface.corners[t * 3 + 2], deep) == 0:
				continue
			made += 1
			var laid: BuilderTriangle = _triangles[_triangles.size() - 1]
			for p: Vector3 in [laid.a, laid.b, laid.c]:
				laid.depths.append(p.y - field.height(p.x, p.z))
		_water_edges.append_array(surface.edges)
		_water_beds.append_array(surface.beds)
	_ground = was
	_tile = was_tile
	return made


## Lays a small pool of deep water (place pipeline story 036 lead ruling 4: a well's foot): a fan
## of `rim` (three points or more at the surface's height, a convex outline) about its middle,
## `depth` metres of water under every corner, the faces `water` lays: drawn with `shader` in the
## current room and tile (`WATER_TILE` when there is none), solid with ground kind `deep_water`
## and carrying their depth, by which the bake lights and covers them. No edge line is kept: what
## stands round the pool (a well's ring) keeps a walker out. `knobs` are the terrain's, by which
## the cell writer covers water. Refused: a rim under three points, a depth of 0 or less, no
## knobs, or no `deep_water` ground kind. Returns how many triangles it made.
func pool(shader: StringName, pool_name: StringName, rim: PackedVector3Array, depth: float,
		knobs: PlaceTerrainKnobs) -> int:
	_begin(&"pool")
	if not _shader_ok(shader):
		return 0
	if rim.size() < 3 or depth <= 0.0 or knobs == null or not _ground_kinds.has(PlaceTerrainWater.DEEP):
		_refuse("pool '%s': it needs a rim of three points, a depth, the terrain's knobs and ground kind '%s'"
				% [pool_name, PlaceTerrainWater.DEEP])
		return 0
	_water_knobs = knobs
	var was: StringName = _ground
	var was_tile: String = _tile
	if _tile.is_empty():
		_tile = WATER_TILE
	_ground = PlaceTerrainWater.DEEP
	var middle: Vector3 = Vector3.ZERO
	for p: Vector3 in rim:
		middle += p / float(rim.size())
	var made: int = 0
	for k: int in rim.size():
		if _tri(shader, middle, rim[k], rim[(k + 1) % rim.size()], Vector3.UP, true) == 0:
			continue
		made += 1
		_triangles[_triangles.size() - 1].depths = PackedFloat32Array([depth, depth, depth])
	_ground = was
	_tile = was_tile
	return made


## Lays the waterfall `fall_name` (place pipeline story 030; `PlaceKitWaterfall`): a sheet of
## falling water from the lip to a pool's surface that follows the cliff and bows out from it, two
## thin side strands, a short run-in over the lip and mist at the foot, all drawn by ADR-0002's
## plain fall shader, in the current room, colliding with nothing and never walked. `line_top`
## runs with the water, two points or more, the last on the lip, each at the water's height; the
## fall leaves along its last stretch, `width` metres across, and drops `drop` metres. Call it
## after the cliff and the pool are laid: the sheet reads the cliff's face from the solid faces
## built so far, and its foot must come down within `fall_foot_within` of a water surface of
## ground kind `deep_water` (`water` or `pool`). `params`: `bow`, `rows`, `mist` (see the kit).
## The figures are `place_kit_fall_knobs.json`'s. Each face carries its cover
## (`BuilderTriangle.covers`), by which the bake lights it and writes its alpha; the mist reads its
## light at the foot. Refused, naming the fall, nothing laid: see `PlaceKitWaterfall`. Returns how
## many triangles it made.
func waterfall(fall_name: StringName, line_top: PackedVector3Array, drop: float, width: float,
		params: Dictionary = {}) -> int:
	_begin(&"waterfall")
	if not _shader_ok(PlaceKitWaterfall.SHADER):
		return 0
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitFallKnobs = PlaceKitFallKnobs.read_file(PlaceKitFallKnobs.FILE, problems)
	var plan: PlaceKitWaterfall.Plan = null
	if knobs != null:
		plan = PlaceKitWaterfall.plan(fall_name, line_top, drop, width, params, knobs, _triangles)
		problems.append_array(plan.problems)
	for line: String in problems:
		_refuse(line)
	if plan == null or not problems.is_empty():
		return 0
	var was_tile: String = _tile
	var made: int = 0
	for face: PlaceKitWaterfall.Face in plan.faces:
		var mist: bool = face.piece == PlaceKitWaterfall.MIST
		_tile = PlaceKitWaterfall.MIST_TILE if mist else PlaceKitWaterfall.FALL_TILE
		if _record(PlaceKitWaterfall.SHADER, face.a, face.b, face.c, false, PackedVector2Array(), face.uvs) == 0:
			continue
		made += 1
		var laid: BuilderTriangle = _triangles[_triangles.size() - 1]
		laid.covers = face.covers
		if mist:
			laid.foot_lit = true
			laid.foot = plan.mist_foot
			laid.foot_facing = Vector3.UP
		else:
			# Where a corner sunk in the ground reads its light instead: the open lip.
			laid.foot = plan.lip
			laid.foot_facing = Vector3.UP
	_tile = was_tile
	_falls.append(plan)
	return made


## Returns what each `waterfall` call that laid a fall worked out, in call order: its lip, foot,
## the surface found, the foot's gap and the pool's depth (`PlaceKitWaterfall.Plan`).
func falls() -> Array[PlaceKitWaterfall.Plan]:
	return _falls


## Cuts a hole through the terrain laid so far (place pipeline story 036 lead ruling 4: a well's
## shaft): `outline` is a convex outline in plan (x, z), three points or more. Every triangle
## `terrain` laid that the outline overlaps is replaced by what of it lies outside, on its own
## plane, with its own kind, tiles and blend (its shares carried to the new corners), so the
## ground's look, collision and navigation all end at the hole's rim. A triangle is cut only where
## the outline crosses it, so no neighbour is left with a corner on its edge; one that holds the
## outline's middle is first cut in three about it. Call it before anything reads the ground
## (`PlaceCoverGround`). Refused: a bad outline, or no terrain under it. Returns how many terrain
## triangles it cut or dropped.
func terrain_hole(hole_name: StringName, outline: PackedVector2Array) -> int:
	_begin(&"terrain_hole")
	if outline.size() < 3 or Geometry2D.convex_hull(outline).size() != outline.size() + 1:
		_refuse("terrain hole '%s': its outline is not a convex outline of three points or more" % hole_name)
		return 0
	var middle: Vector2 = Vector2.ZERO
	var box: Rect2 = Rect2(outline[0], Vector2.ZERO)
	for p: Vector2 in outline:
		middle += p / float(outline.size())
		box = box.expand(p)
	var kept: Array[BuilderTriangle] = []
	var cut: int = 0
	for t: BuilderTriangle in _triangles:
		var plan: PackedVector2Array = PackedVector2Array([Vector2(t.a.x, t.a.z), Vector2(t.b.x, t.b.z), Vector2(t.c.x, t.c.z)])
		var own: Rect2 = Rect2(plan[0], Vector2.ZERO).expand(plan[1]).expand(plan[2])
		if t.call_name != &"terrain" or not own.intersects(box, true) or Geometry2D.intersect_polygons(plan, outline).is_empty():
			kept.append(t)
			continue
		cut += 1
		var sources: Array[PackedVector2Array] = [plan]
		if Geometry2D.point_is_inside_triangle(middle, plan[0], plan[1], plan[2]):
			sources = [PackedVector2Array([plan[0], plan[1], middle]), PackedVector2Array([plan[1], plan[2], middle]),
					PackedVector2Array([plan[2], plan[0], middle])]
		for source: PackedVector2Array in sources:
			for piece: PackedVector2Array in Geometry2D.clip_polygons(source, outline):
				if Geometry2D.is_polygon_clockwise(piece) != Geometry2D.is_polygon_clockwise(source):
					continue
				var corners: PackedInt32Array = Geometry2D.triangulate_polygon(piece)
				for n: int in corners.size() / 3:
					var part_of: BuilderTriangle = _hole_piece(t, plan, outline, piece[corners[n * 3]],
							piece[corners[n * 3 + 1]], piece[corners[n * 3 + 2]])
					if part_of != null:
						kept.append(part_of)
	if cut == 0:
		_refuse("terrain hole '%s': no terrain lies under it" % hole_name)
		return 0
	_triangles = kept
	return cut


# Returns the piece of terrain triangle `t` (in plan, `plan`) over the plan triangle p, q, r: on
# `t`'s plane, facing as it does, with its look and its shares at the new corners; null for a piece
# with no area. A corner within `CUT_WELD` of one of `t`'s or of `outline`'s is set on it.
func _hole_piece(t: BuilderTriangle, plan: PackedVector2Array, outline: PackedVector2Array, p: Vector2, q: Vector2,
		r: Vector2) -> BuilderTriangle:
	var piece: BuilderTriangle = BuilderTriangle.new()
	var corners: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var weights: PackedVector2Array = PackedVector2Array()
	for at: Vector2 in [p, q, r]:
		var point: Vector2 = at
		for near: Vector2 in outline:
			if near.distance_to(at) < CUT_WELD:
				point = near
		for near: Vector2 in plan:
			if near.distance_to(at) < CUT_WELD:
				point = near
		var share: Vector3 = Geometry3D.get_triangle_barycentric_coords(Vector3(point.x, 0.0, point.y),
				Vector3(plan[0].x, 0.0, plan[0].y), Vector3(plan[1].x, 0.0, plan[1].y), Vector3(plan[2].x, 0.0, plan[2].y))
		# The height is the triangle's own there; the plan point is kept exact, so the rim's corners
		# are the outline's own and what lines the hole welds to them.
		corners.append(Vector3(point.x, t.a.y * share.x + t.b.y * share.y + t.c.y * share.z, point.y))
		uvs.append(t.uvs[0] * share.x + t.uvs[1] * share.y + t.uvs[2] * share.z)
		if t.weights.size() == 3:
			weights.append(t.weights[0] * share.x + t.weights[1] * share.y + t.weights[2] * share.z)
	if (corners[2] - corners[0]).cross(corners[1] - corners[0]).dot(t.facing()) < 0.0:
		var held: Vector3 = corners[1]
		corners[1] = corners[2]
		corners[2] = held
		var held_uv: Vector2 = uvs[1]
		uvs[1] = uvs[2]
		uvs[2] = held_uv
		if weights.size() == 3:
			var held_weight: Vector2 = weights[1]
			weights[1] = weights[2]
			weights[2] = held_weight
	piece.a = corners[0]
	piece.b = corners[1]
	piece.c = corners[2]
	if (piece.c - piece.a).cross(piece.b - piece.a).length_squared() < 1e-12:
		return null
	piece.uvs = uvs
	piece.weights = weights
	piece.room = t.room
	piece.shader = t.shader
	piece.ground_kind = t.ground_kind
	piece.tile = t.tile
	piece.blend_kinds = t.blend_kinds
	piece.blend_tiles = t.blend_tiles
	piece.blend_metres = t.blend_metres
	piece.part = t.part
	piece.plant = t.plant
	piece.solid = t.solid
	piece.smooth_group = t.smooth_group
	piece.call_name = t.call_name
	piece.call_number = t.call_number
	return piece


## Returns the deep water's edge line laid by `water`: stretches at the surface, two points each.
func water_edges() -> PackedVector3Array:
	return _water_edges


## Returns the edge walls' faces (three corners a triangle; ADR-0010 Decision 7) on the edge line
## laid by `water`, lowered under every solid face built so far that spans it
## (`PlaceTerrainWater.edge_walls`): called by the collision step after the script, so a deck built
## after the water is seen. Empty with no water.
func edge_walls() -> PackedVector3Array:
	if _water_knobs == null:
		return PackedVector3Array()
	return PlaceTerrainWater.edge_walls(_water_edges, _water_beds, _triangles, _water_knobs)


## Adds one bake line for each edge of `area` (west, east, north, south) that lies within `clear`
## metres of a `cell_size` cell border, naming the edge and the border. Returns true when none does.
func _terrain_edges_clear(terrain_name: StringName, area: Rect2, cell_size: float, clear: float) -> bool:
	var edges: Array[Array] = [["west", "x", area.position.x], ["east", "x", area.end.x],
			["north", "z", area.position.y], ["south", "z", area.end.y]]
	var ok: bool = true
	for edge: Array in edges:
		var at: float = edge[2]
		var border: float = roundf(at / cell_size) * cell_size
		var off: float = absf(at - border)
		if off <= clear:
			add_problem("terrain #%d '%s': the %s edge %s %.2f lies %.2f m from the cell border %s %.2f, within %.2f m (terrain_edge_clear)"
					% [_call_number, terrain_name, edge[0], edge[1], at, off, edge[1], border, clear])
			ok = false
	return ok


## Builds the quad a, b, c, d (corners going round) facing `toward`'s side as two **walked-only**
## triangles (ADR-0001 Amendment 2026-12-14 (e)): collision, navigation and the world's measure, with
## no shader and no picture, the ground kind from `ground()`, labelled with the call it is built
## under. Used only under a call that owns the drawn surface it stands for (`stair`, `paving`),
## never to patch the walk round a bad face. Returns how many triangles it made.
func walked_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	var across: Vector3 = (b - a).cross(d - a) + (d - c).cross(b - c)
	if across.dot(toward) < 0.0:
		var swap: Vector3 = b
		b = d
		d = swap
	return _record_walked(a, c, b) + _record_walked(a, d, c)


## Builds the walked-only triangle a, b, c facing `toward`'s side, as `walked_quad` does. Returns 1,
## or 0 with no area.
func walked_tri(a: Vector3, b: Vector3, c: Vector3, toward: Vector3) -> int:
	if (c - a).cross(b - a).dot(toward) < 0.0:
		return _record_walked(a, c, b)
	return _record_walked(a, b, c)


## Returns the worn-stone figures handed to `set_wear`, or null.
func wear_knobs() -> PlaceWearKnobs:
	return _wear


## Sets the place's own `cavity_strength` (story 049), in place of the light knobs' figure: how much
## of a fully closed-in light sample's light the cavity term takes away, 0 (off) to 1. Refused when
## it is not a number from 0 to 1.
func set_cavity_strength(strength: float) -> void:
	_begin(&"set_cavity_strength")
	if is_nan(strength) or strength < 0.0 or strength > 1.0:
		_refuse("cavity strength %s is not from 0 to 1" % strength)
		return
	_cavity_strength = strength


## Returns the strength `set_cavity_strength` set, or `fallback` (the light knobs' figure) when the
## script set none.
func cavity_strength(fallback: float) -> float:
	return _cavity_strength if _cavity_strength >= 0.0 else fallback


## Returns what worn call `call_name` worked out (`WornStone.record`), or an empty dictionary.
func wear_record(call_name: StringName) -> Dictionary:
	return _worn.record(call_name) if _worn != null else {}


func _wear_ok() -> bool:
	if _worn == null:
		_refuse("no wear knobs; call set_wear first")
		return false
	return true


# --- seeded functions of position -------------------------------------------------------------

## Returns `point` moved by the place's slow noise, up to about `warp_reach * amount` metres
## sideways and half that upward: the unsteady hand. A function of position only, keyed by
## `seed_for`, so two calls that share a corner move it alike, whatever the call order.
func warp(point: Vector3, amount: float = 1.0) -> Vector3:
	if amount <= 0.0:
		return point
	_make_noise()
	return point + Vector3(_warp_noise[0].get_noise_3dv(point), _warp_noise[1].get_noise_3dv(point) * 0.5,
			_warp_noise[2].get_noise_3dv(point)) * (_knobs.warp_reach * amount)


## Returns smooth noise of `point`, in about -1.6 to 1.6, keyed by `seed_for`: for shapes that
## want their own lumps.
func grain(point: Vector3) -> float:
	_make_noise()
	return _grain_noise.get_noise_3dv(point) * 1.6


# --- what was built -------------------------------------------------------------------------

## Returns every triangle built, in build order.
func triangles() -> Array[BuilderTriangle]:
	return _triangles


## Returns the declared rooms; the index is the room number.
func rooms() -> Array[RoomInfo]:
	return _rooms


## Returns the declared openings.
func openings() -> Array[OpeningInfo]:
	return _openings


## Returns the kind of declared opening `index` (its place in `openings()`): `OPENING_PASSAGE` or
## `OPENING_WINDOW`; `OPENING_PASSAGE` for an index that is no opening's.
func opening_kind(index: int) -> StringName:
	return _opening_kinds[index] if index >= 0 and index < _opening_kinds.size() else OPENING_PASSAGE


## Returns the declared parts; a triangle's `part` indexes this list.
func parts() -> Array[PlacePart]:
	return _parts


## Returns how many times `method` was called, refused calls counted.
func call_count(method: StringName) -> int:
	return _counts.get(method, 0)


## Returns one line for each refused call and each `add_problem` line, in call order.
func errors() -> PackedStringArray:
	return _errors.duplicate()


## Adds `line` to `errors()` and so to `check()`, failing the bake by it: a kit piece over its
## triangle budget names itself and its count here (place pipeline story 041).
func add_problem(line: String) -> void:
	_errors.append(line)


## Adds `line` to `warnings()`: the bake reports it and goes on (place pipeline story 042: an arch
## with less clear height at its springing than the kit's least).
func add_warning(line: String) -> void:
	_warnings.append(line)


## Returns each `add_warning` line, in call order.
func warnings() -> PackedStringArray:
	return _warnings.duplicate()


## Returns the name of the current room, or "" when none is current: what a call that lays faces
## in other rooms (a kit wall between two rooms, story 041) makes current again when it is done.
func current_room() -> StringName:
	return _rooms[_room].name if _room >= 0 else &""


## Returns the texture current for the triangles built next (`tile`), or "" for none: what a kit
## piece that lays its own material (a gate's iron, place pipeline story 046) makes current again
## when it is done.
func current_tile() -> String:
	return _tile


## Returns the ground kind current for the triangles built next (`ground`), or `&""` for none: what
## a kit piece that lays its own ground kind (a plate's top, story 051) makes current again after.
func current_ground() -> StringName:
	return _ground


## Returns every refusal, then each flight with too little head room (`WornStone.head_room`), then
## each call that built a lit triangle with no room (named once, with its first such triangle's
## middle), then a part never ended, then a plant never ended, then each part a join or a sealed
## layer names that is never built. Empty when the script is sound.
func check() -> PackedStringArray:
	var problems: PackedStringArray = _errors.duplicate()
	if _worn != null:
		problems.append_array(_worn.head_room(_triangles))
	var named: Dictionary[String, bool] = {}
	for t: BuilderTriangle in _triangles:
		if t.room >= 0 or not PlaceShaderTable.is_grounded(t.shader):
			continue
		var label: String = t.call_label()
		if named.has(label):
			continue
		named[label] = true
		problems.append("%s: a lit triangle (%s) with no room, its middle at %s"
				% [label, t.shader, point_text(t.middle())])
	if _part >= 0:
		problems.append("%s: part '%s' is never ended" % [_part_label, _parts[_part].id])
	if _plant >= 0:
		problems.append("%s: plant '%s' is never ended" % [_plant_label, _plant_names[_plant]])
	for asked: Array in _layers.parts_named():
		var found: bool = false
		for info: PlacePart in _parts:
			found = found or info.id == asked[0]
		if not found:
			problems.append("%s: part '%s' is never built" % [asked[1], asked[0]])
	return problems


## Returns the haze colour a triangle starts from: its room's own colour, or the place's when it
## has no room or its room has none (ADR-0001 Decision 12). The fade near openings is
## `HazeFade`'s (story 010).
func haze_colour_of(triangle: BuilderTriangle) -> Color:
	if triangle.room >= 0 and triangle.room < _rooms.size() and _rooms[triangle.room].own_haze:
		return _rooms[triangle.room].haze_colour
	return _place_haze


## Returns `point` as the report writes it: `"(x, y, z)"` to the centimetre.
static func point_text(point: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [point.x, point.y, point.z]


# --- inside -----------------------------------------------------------------------------------

# Records composition check `check` on `names`, failing the bake when `require`.
func _ask(check_name: StringName, require: bool, names: Array[StringName]) -> void:
	_begin(StringName((REQUIRE if require else "") + String(check_name)))
	_compositions.append({"check": check_name, "require": require, "names": names})


func _begin(method: StringName) -> void:
	_counts[method] = _counts.get(method, 0) + 1
	_call = method
	_call_number = _counts[method]


func _refuse(what: String) -> void:
	_errors.append("%s #%d: %s" % [_call, _call_number, what])


func _shader_ok(shader: StringName) -> bool:
	if shader == &"":
		_refuse("no shader named")
		return false
	if not PlaceShaderTable.has_shader(shader):
		_refuse("shader '%s' is not in ADR-0002's table" % shader)
		return false
	if not PlaceShaderTable.for_places(shader):
		_refuse("shader '%s' is ADR-0002's but drawn by the game, not baked into a place" % shader)
		return false
	return true


func _room_index(room_name: StringName) -> int:
	for i: int in _rooms.size():
		if _rooms[i].name == room_name:
			return i
	return -1


# A straight box of half-size `half` under `frame`, six faces wound outward, as the current call.
func _straight_box(shader: StringName, frame: Transform3D, half: Vector3, solid: bool) -> int:
	var c: Array[Vector3] = []
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				c.append(frame * Vector3(half.x * sx, half.y * sy, half.z * sz))
	var axes: Basis = frame.basis
	return _quad(shader, c[2], c[3], c[7], c[6], axes.y, solid) \
			+ _quad(shader, c[0], c[1], c[5], c[4], -axes.y, solid) \
			+ _quad(shader, c[4], c[5], c[7], c[6], axes.x, solid) \
			+ _quad(shader, c[0], c[1], c[3], c[2], -axes.x, solid) \
			+ _quad(shader, c[1], c[5], c[7], c[3], axes.z, solid) \
			+ _quad(shader, c[0], c[4], c[6], c[2], -axes.z, solid)


# Two triangles for the quad a, b, c, d, wound so their front faces `toward`'s side.
func _quad(shader: StringName, a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3,
		solid: bool) -> int:
	var across: Vector3 = (b - a).cross(d - a) + (d - c).cross(b - c)
	if across.dot(toward) < 0.0:
		var swap: Vector3 = b
		b = d
		d = swap
	return _record(shader, a, c, b, solid) + _record(shader, a, d, c, solid)


# One triangle a, b, c, wound so its front faces `toward`'s side.
func _tri(shader: StringName, a: Vector3, b: Vector3, c: Vector3, toward: Vector3, solid: bool) -> int:
	if (c - a).cross(b - a).dot(toward) < 0.0:
		return _record(shader, a, c, b, solid)
	return _record(shader, a, b, c, solid)


# Records the triangle a, b, c (front-face order) with what is current; a sprite's corners all
# sit at its centre and carry `offsets`. Texture coordinates are `uvs` when three are given, else
# world metres. Returns 0 for a triangle with no area.
func _record(shader: StringName, a: Vector3, b: Vector3, c: Vector3, solid: bool,
		offsets: PackedVector2Array = PackedVector2Array(),
		uvs: PackedVector2Array = PackedVector2Array()) -> int:
	if offsets.is_empty() and (c - a).cross(b - a).length_squared() < 1e-12:
		return 0
	var t: BuilderTriangle = BuilderTriangle.new()
	t.a = a
	t.b = b
	t.c = c
	t.offsets = offsets
	if uvs.size() == 3:
		t.uvs = uvs
	else:
		var n: Vector3 = t.facing()
		t.uvs = PackedVector2Array([_uvw(a, n), _uvw(b, n), _uvw(c, n)])
	t.room = _room
	t.shader = shader
	t.ground_kind = _ground
	t.tile = _tile
	t.part = _part
	t.plant = _plant
	t.solid = solid
	t.call_name = _call
	t.call_number = _call_number
	_triangles.append(t)
	return 1


# Records a walked-only triangle a, b, c (front-face order): solid, no shader, no picture.
func _record_walked(a: Vector3, b: Vector3, c: Vector3) -> int:
	if (c - a).cross(b - a).length_squared() < 1e-12:
		return 0
	var t: BuilderTriangle = BuilderTriangle.new()
	t.a = a
	t.b = b
	t.c = c
	t.room = _room
	t.shader = WALKED_SHADER
	t.ground_kind = _ground
	t.part = _part
	t.solid = true
	t.walked_only = true
	t.call_name = _call
	t.call_number = _call_number
	_triangles.append(t)
	return 1


# World-space texture coordinates in metres, from the axis the face looks along most (look test).
static func _uvw(p: Vector3, n: Vector3) -> Vector2:
	var ax: float = absf(n.x)
	var ay: float = absf(n.y)
	var az: float = absf(n.z)
	if ay >= ax and ay >= az:
		return Vector2(p.x, p.z)
	if ax >= az:
		return Vector2(p.z, -p.y)
	return Vector2(p.x, -p.y)


# `warp` with its upward share left out: a wall's line wanders, its top heights stay as drawn.
func _warp_flat(point: Vector3, amount: float) -> Vector3:
	var moved: Vector3 = warp(point, amount)
	return Vector3(moved.x, point.y, moved.z)


# The height above a wall's line of row `j` of `rows` under a top at `top`: evenly from the sunk
# foot when `foot` is the sink itself; else row 0 at the sink, row 1 at `foot` and the rest evenly
# from `foot` to the top.
func _wall_row(j: int, rows: int, foot: float, top: float) -> float:
	var sink: float = -_knobs.wall_foot_sink
	if foot <= sink:
		return lerpf(sink, top, float(j) / rows)
	if j == 0:
		return sink
	return lerpf(foot, top, float(j - 1) / (rows - 1))


# The heights of a wall's top above its line at each of `columns + 1` columns: noise of distance
# along it, keyed by `seed_for(wall_name)`, stretched to a spread of exactly `wobble` about
# `height`. A wall whose samples all agree takes a steady slope of that spread instead.
func _wall_tops(wall_name: StringName, length: float, columns: int, height: float,
		wobble: float) -> PackedFloat64Array:
	var noise: FastNoiseLite = _noise(seed_for(wall_name), _knobs.warp_frequency)
	var raw: PackedFloat64Array = PackedFloat64Array()
	for i: int in columns + 1:
		raw.append(noise.get_noise_1d(length * i / columns))
	var low: float = INF
	var high: float = -INF
	for value: float in raw:
		low = minf(low, value)
		high = maxf(high, value)
	if high - low < 1e-9:
		for i: int in raw.size():
			raw[i] = float(i) / columns
		low = 0.0
		high = 1.0
	var tops: PackedFloat64Array = PackedFloat64Array()
	for value: float in raw:
		tops.append(height + wobble * ((value - low) / (high - low) - 0.5))
	return tops


# Cuts `lo` to `hi` at every whole `row_step`, leaving out cuts within 1 cm of either end.
func _splits(lo: float, hi: float) -> PackedFloat64Array:
	var step: float = _knobs.row_step
	var out: PackedFloat64Array = PackedFloat64Array([lo])
	var i: int = floori(lo / step) + 1
	while i * step < hi - 0.01:
		if i * step > lo + 0.01:
			out.append(i * step)
		i += 1
	out.append(hi)
	return out


# Makes the place's warp and grain noise on first use, each seeded through `seed_for`.
func _make_noise() -> void:
	if _grain_noise != null:
		return
	_warp_noise = [_noise(seed_for(&"builder/warp_x"), _knobs.warp_frequency, WARP_OCTAVES),
			_noise(seed_for(&"builder/warp_y"), _knobs.warp_frequency, WARP_OCTAVES),
			_noise(seed_for(&"builder/warp_z"), _knobs.warp_frequency, WARP_OCTAVES)]
	_grain_noise = _noise(seed_for(&"builder/grain"), _knobs.grain_frequency)


# A Perlin noise with the low 31 bits of `stream` as its seed; `octaves` above 1 adds fractal
# layers as the look test did.
static func _noise(stream: int, frequency: float, octaves: int = 1) -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.seed = stream & 0x7FFFFFFF
	noise.frequency = frequency
	if octaves > 1:
		noise.fractal_type = FastNoiseLite.FRACTAL_FBM
		noise.fractal_octaves = octaves
		noise.fractal_lacunarity = WARP_LACUNARITY
		noise.fractal_gain = WARP_GAIN
	else:
		noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	return noise
