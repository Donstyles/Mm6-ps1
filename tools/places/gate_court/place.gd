## `gate_court` (place pipeline story 017; working name, the level designer's to change before saves
## exist): the first threshold of the sanctuary road. A walled court about 40 by 30 m on a low rise
## of rolling ground, straddling the cell border x = 64. The road climbs from the west to a squat
## gatehouse in the court's west wall, pierced by a round-arched passage closed by a timber
## portcullis (the mover `gate_court/gate/main`, its head following the arch, drawn with the
## timber tile `TIMBER_TILE`). Inside, a paved court; against the north wall a
## stair of `stair_steps` treads climbs east to the rampart walkway on top of that wall, behind a
## parapet; the walkway ends at the east wall. One window high on the gatehouse's court face is lit.
##
## Rooms: the open air (`outside`) and the gate passage (`gate_passage`), joined by one opening at
## the passage's outer mouth, whose door is the portcullis.
##
## **The gate's puzzle** (story 054): the portcullis has poses `rest` (shut) and `open` (raised by
## the passage's crown height) at `gate_seconds` a move; the kit lever `gate_court/lever/gate` on
## the walkway opens it from inside, by the puzzle `gate_court/puzzle/gate`.
##
## Every position a person may want to move is a mark of `assets/places/gate_court/layout.tscn`:
## the court's corners (`court_sw`, `court_ne`), the gate's outer mouth (`gate`), the stair's foot
## (`stair_foot`), the lit window (`window`), the walkway's lever (`lever`, story 054), the party's
## start for the bake's puzzle search (`start`, inside the court), the ground's extent (`ground_sw`, `ground_ne`) and the
## road (`road`); every size is a knob. This script holds no position of its own.
##
## **The look** (story 018). No long edge is dead straight and no top dead level (art bible Section 3,
## "Crude, not geometric"): the gatehouse's shell is moved by the builder's `warp` at `GATE_BEND`
## plus a second, shorter wave (`GATE_WAVE` at `GATE_WAVE_SCALE` times the frequency), fading to
## nothing within `BEND_CLEAR` of the passage, so the arch ring meets the passage's true faces and
## the portcullis still fits. Each of the gatehouse's faces is one lattice of vertices shared with
## its neighbours (the arch's own points carried up to the top), so no face has a seam, a crease
## or a crack where two pieces of it meet (story 018 rework). Its court face stands `GATE_PROUD`
## into the court and the curtain walls run `WALL_INTO_GATE` into it, so the joint is a closed
## step, never a slit. The rampart is moved sideways only (`_flat_bend`, its walkway stays level
## for the walk) at `RAMPART_BEND` along its whole length (story 087); its parapet's top rises and
## falls by `PARAPET_WOBBLE`. Every masonry face carries a vertex row `FOOT_ROW` above the ground
## and keeps it there. The ground takes a row of vertices `CONTACT` out from every wall's foot and
## none nearer. **Worn stone** (story 087): the stair, the paving and the dirt in the court's inner
## corners are the builder's `stair`, `paving` and `corner_dirt`, at the `WEAR_ROW` row of
## `place_wear_knobs.json`.
extends RefCounted

## The masonry and ground shader (ADR-0002 Decision 5).
const SHADER: StringName = &"spatial_env_baked"
## The lit window's shader: plain, it takes no light and shows its own colour.
const GLOW: StringName = &"spatial_fx_glow"
## The ground's square, in metres: light samples and the rolling ground's resolution.
const GROUND_STEP: float = 2.0
## The paving's and the gatehouse faces' square, in metres.
const FACE_STEP: float = 1.0
## How far the ground and the paving run in under a wall, in metres: more than the wall's warp
## (`warp_reach` 0.34 m), so no slit shows at a wall's foot.
const UNDER_WALL: float = 0.75
## How deep the gatehouse and the rampart are sunk below the ground at their feet, in metres (the
## curtain walls take the builder's `wall_foot_sink`).
const FOOT_SINK: float = 0.6
## Segments of the passage's half-round vault.
const VAULT_SEGMENTS: int = 10
## The rolling ground's noise scale (per metre) and how far from the walls it reaches full height.
const ROLL_SCALE: float = 0.045
const ROLL_FLAT: float = 3.0
const ROLL_FULL: float = 12.0
## The road's flat band beyond its own half-width, in metres.
const ROAD_SHOULDER: float = 3.0
## The wall walk's parapet: how thick, and how far its line stands in from the wall's outer face.
const PARAPET_THICK: float = 0.5
## The portcullis: its thickness, how far it stands in from the outer mouth, and its gap to the
## passage's sides and to the vault (its head follows the arch this far inside it).
const GATE_THICK: float = 0.4
const GATE_IN: float = 1.0
const GATE_SIDE_GAP: float = 0.05
## The portcullis leaf's rows below the springing are at most this far apart, in metres (the
## builder's `row_step`), so its baked light is sampled up its height.
const GATE_ROW: float = 0.5
## The portcullis's colour map: the timber stand-in tile (Ochre's ramp, art bible Section 4), so
## the leaf reads as timber, never as the vault's stone in shade (story 018, third rework).
const TIMBER_TILE: String = "res://assets/art/world/tiles/timber.png"
## The gate passage's room box past the passage: below its floor (above the gatehouse's foot),
## either side (past the passage's side walls, so the portcullis's sides are inside) and above
## the crown.
const ROOM_BELOW: float = 0.3
const ROOM_SIDE: float = 0.25
const ROOM_ABOVE: float = 0.1
## The lit window's half-width and half-height, and how far it stands off the (bent) wall.
const WINDOW_HALF: Vector2 = Vector2(0.35, 0.6)
const WINDOW_OFF: float = 0.06
## The gatehouse shell's warp (a share of the builder's `warp_reach`), and how far from the passage's
## section (in the wall's plane) it reaches full strength.
const GATE_BEND: float = 1.0
const BEND_CLEAR: float = 1.5
## The gatehouse's second, shorter wave: its strength (a share of `warp_reach`), how many times the
## warp's frequency it runs at, and how much more it moves up and down than the warp does.
const GATE_WAVE: float = 0.6
const GATE_WAVE_SCALE: float = 3.0
const GATE_WAVE_RISE: float = 2.0
## Over how many metres above `FOOT_ROW` the gatehouse's up-and-down bend grows from nothing, so its
## foot row stays at its height above the ground.
const FOOT_FADE: float = 1.0
## How far the gatehouse's court face stands into the court past the curtain walls' inner face, in
## metres: wider than the gatehouse's and the walls' warps together (`warp_reach` 0.34 m each), so
## the return reads as one shaded face from foot to top, never a blot that comes and goes (story 018,
## second rework; it was 0.3 m, under one warp).
const GATE_PROUD: float = 1.0
## How far the curtain walls either side of the gatehouse run on into it, in metres.
const WALL_INTO_GATE: float = 1.0
## The rampart's sideways warp, and how far past the stair's ends it reaches full strength.
const RAMPART_BEND: float = 0.8
## The height spread of the parapet's top, in metres (the builder's `wall_top_wobble` is the least).
const PARAPET_WOBBLE: float = 0.35
## The walkway's square, in metres: finer than `FACE_STEP`, so the parapet's soft shadow across it is
## sampled in rows, never drawn as slivers.
const WALK_STEP: float = 0.5
## How far out from a wall's foot the ground's and the paving's contact row lies, in metres: past
## the walls' warp (`warp_reach` 0.34 m), so the row is always in the open.
const CONTACT: float = 0.5
## No grid row lies closer than this outside a contact row toward the wall, in metres.
const CONTACT_GAP: float = 0.4
## The gatehouse's and the rampart's faces carry a row of vertices this high above the ground, so
## their baked shade at the foot is sampled in the open, never drawn up from a black row underground.
const FOOT_ROW: float = 0.12
## The court's growth state: its row of `tools/place/data/place_wear_knobs.json` (story 087, lead
## ruling 1: a held threshold on the sanctuary road).
const WEAR_ROW: StringName = &"kept"
## How far the paving's wall contacts reach out behind each wall's face, metres: past the walls.
const CONTACT_FAR: float = 20.0
## How far the wall-foot dirt runs back into a wall (past its warp, `warp_reach` 0.34 m), and how
## far the rampart's dirt stops short of the stair's ends, metres.
const DIRT_INSET: float = 0.4
## The portcullis's raised pose (story 054), its `open_poses`.
const OPEN: StringName = &"open"
const DIRT_CLEAR: float = 0.3

var _b: PlaceBuilder
var _court_lo: Vector3
var _court_hi: Vector3
var _mouth: Vector3
var _wall_thick: float
var _rampart_thick: float
var _gate_lo: Vector3
var _gate_hi: Vector3
var _passage_half: float
var _spring: float
var _road: PackedVector3Array
var _road_half: float
var _roll: float
var _fall: float
var _crown: float
var _stair_x: Vector2


## Builds the gate court on `builder` from `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	_b = builder
	_court_lo = layout.anchor(&"court_sw").origin
	_court_hi = layout.anchor(&"court_ne").origin
	_mouth = layout.anchor(&"gate").origin
	_wall_thick = layout.knob(&"wall_thick")
	_rampart_thick = layout.knob(&"rampart_thick")
	_passage_half = layout.knob(&"passage_width") * 0.5
	_spring = layout.knob(&"passage_spring")
	_road = layout.line(&"road")
	_road_half = layout.knob(&"road_width") * 0.5
	_roll = layout.knob(&"ground_roll")
	_fall = layout.knob(&"ground_fall")
	var gate_half: float = layout.knob(&"gatehouse_width") * 0.5
	_gate_lo = Vector3(_mouth.x, -FOOT_SINK, _mouth.z - gate_half)
	_gate_hi = Vector3(_court_lo.x + GATE_PROUD, layout.knob(&"gatehouse_height"), _mouth.z + gate_half)
	var crown: float = _spring + _passage_half
	_crown = crown
	var foot: Vector3 = layout.anchor(&"stair_foot").origin
	_stair_x = Vector2(foot.x, foot.x + layout.knob(&"stair_steps") * layout.knob(&"stair_tread"))

	var everywhere: AABB = AABB(layout.anchor(&"ground_sw").origin + Vector3(-8, -20, -8), Vector3.ZERO)
	everywhere = everywhere.expand(layout.anchor(&"ground_ne").origin + Vector3(8, 40, 8))
	builder.room(&"outside", [everywhere] as Array[AABB], Color(0, 0, 0, 0), true)
	var passage_box: AABB = AABB(Vector3(_mouth.x, -ROOM_BELOW, _mouth.z - _passage_half - ROOM_SIDE),
			Vector3(_gate_hi.x - _mouth.x, crown + ROOM_ABOVE + ROOM_BELOW, (_passage_half + ROOM_SIDE) * 2.0))
	builder.room(&"gate_passage", [passage_box] as Array[AABB])
	var mouth_rect: OpeningRect = OpeningRect.new()
	mouth_rect.centre = Vector3(_mouth.x, crown * 0.5, _mouth.z)
	mouth_rect.normal = Vector3.RIGHT
	mouth_rect.axis_u = Vector3.BACK
	mouth_rect.axis_v = Vector3.UP
	mouth_rect.half_u = _passage_half
	mouth_rect.half_v = crown * 0.5
	builder.opening(&"gate_passage", &"outside", mouth_rect, "gate_court/gate/main")

	builder.room(&"outside")
	_ground(layout.anchor(&"ground_sw").origin, layout.anchor(&"ground_ne").origin)
	builder.ground(&"stone")
	var problems: PackedStringArray = PackedStringArray()
	builder.set_wear(PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, WEAR_ROW, problems), problems)
	_paving(layout.knob(&"stair_width"))
	builder.ground(&"stone")
	_curtain(layout.knob(&"wall_height"))
	_rampart(layout.knob(&"walkway_height"), layout.knob(&"parapet_height"))
	_stair(layout.anchor(&"stair_foot").origin, layout.knob(&"stair_steps"), layout.knob(&"stair_tread"),
			layout.knob(&"stair_width"), layout.knob(&"walkway_height"))
	_gatehouse(crown)
	_window(layout.anchor(&"window").origin)
	# After every wall and the gatehouse: the dirt reads their drawn faces (story 087 ruling 37).
	_wall_dirt(layout.knob(&"stair_width"))
	builder.ground(&"stone")
	builder.room(&"gate_passage")
	builder.ground(&"stone")
	_passage()
	builder.part("gate_court/gate/main", &"gate")
	# Story 054 ruling 5: shut at rest; `open` raised by the passage's height at its crown, so the
	# whole passage stands clear for any body that fits it; at `gate_seconds` a full move.
	builder.pose("gate_court/gate/main", OPEN, Transform3D(Basis.IDENTITY, Vector3(0.0, crown, 0.0)))
	builder.open_poses([OPEN] as Array[StringName])
	builder.move_seconds(layout.knob(&"gate_seconds"))
	builder.ground(&"wood")
	builder.tile(TIMBER_TILE)
	_portcullis()
	builder.tile("")
	builder.end_part()
	builder.room(&"outside")
	builder.ground(&"stone")
	_lever(builder, layout, problems)


# The lever on the walkway that opens the gate from inside (story 054 ruling 5: a far-side gate,
# barred from the road), at the `lever` mark, its working side toward the mark's +z; and the puzzle
# it drives: lever `on` opens the gate, back at `rest` shuts it; the goal is the gate open.
func _lever(builder: PlaceBuilder, layout: PlaceLayout, problems: PackedStringArray) -> void:
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	if knobs == null or budgets == null:
		for line: String in problems:
			builder.add_problem("gate_court: %s" % line)
		return
	var lever: PlaceKitLever = PlaceKitLever.new(knobs, budgets)
	lever.lever("gate_court/lever/gate", builder, layout.anchor(&"lever"), {
		"drives": [{"part": "gate_court/gate/main", "pose": String(OPEN)}],
		"mode": "toggle",
	})
	builder.puzzle("gate_court/puzzle/gate").element("gate_court/lever/gate").element("gate_court/gate/main") \
			.state("gate", ["shut", "open"]) \
			.rule({"element": "gate_court/lever/gate", "pose": "on"},
					{"set": {"gate": "open"}, "move": {"gate_court/gate/main": String(OPEN)}}) \
			.rule({"element": "gate_court/lever/gate", "pose": "rest"},
					{"set": {"gate": "shut"}, "move": {"gate_court/gate/main": "rest"}}) \
			.goal({"gate": "open"})


# --- the ground -----------------------------------------------------------------------------------

# The rolling ground from `lo` to `hi` (x, z), in squares of `GROUND_STEP`, with a hole where the
# court, its walls and the gatehouse stand (run in `UNDER_WALL` under the walls) and the passage
# left to its own floor. Earth on the road, grass elsewhere; level at the walls' feet.
func _ground(lo: Vector3, hi: Vector3) -> void:
	var west: float = _court_lo.x - _wall_thick
	var east: float = _court_hi.x + _wall_thick
	var south: float = _court_lo.z - _wall_thick
	var north: float = _court_hi.z + _rampart_thick
	var xs: PackedFloat64Array = _breaks(lo.x, hi.x, [_mouth.x, _mouth.x + UNDER_WALL,
			west + UNDER_WALL, east - UNDER_WALL, _mouth.x - CONTACT, west - CONTACT, east + CONTACT],
			GROUND_STEP, [_outside(_mouth.x, -1.0), _outside(west, -1.0), _outside(east, 1.0)])
	var zs: PackedFloat64Array = _breaks(lo.z, hi.z, [_mouth.z - _passage_half, _mouth.z + _passage_half,
			_gate_lo.z + UNDER_WALL, _gate_hi.z - UNDER_WALL, south + UNDER_WALL, north - UNDER_WALL,
			_gate_lo.z - CONTACT, _gate_hi.z + CONTACT, south - CONTACT, north + CONTACT],
			GROUND_STEP, [_outside(_gate_lo.z, -1.0), _outside(_gate_hi.z, 1.0), _outside(south, -1.0),
			_outside(north, 1.0)])
	for i: int in xs.size() - 1:
		for k: int in zs.size() - 1:
			var middle: Vector3 = Vector3((xs[i] + xs[i + 1]) * 0.5, 0, (zs[k] + zs[k + 1]) * 0.5)
			if _in_hole(middle):
				continue
			_b.ground(&"earth" if _road_distance(middle) <= _road_half else &"grass")
			var a: Vector3 = _ground_point(xs[i], zs[k])
			var b: Vector3 = _ground_point(xs[i + 1], zs[k])
			var c: Vector3 = _ground_point(xs[i + 1], zs[k + 1])
			var d: Vector3 = _ground_point(xs[i], zs[k + 1])
			_b.quad(SHADER, a, b, c, d, Vector3.UP)


# True when the ground's square with middle `p` is under the court's masonry or in the passage.
func _in_hole(p: Vector3) -> bool:
	var curtain: Rect2 = Rect2(_court_lo.x - _wall_thick + UNDER_WALL, _court_lo.z - _wall_thick + UNDER_WALL, 0, 0)
	curtain = curtain.expand(Vector2(_court_hi.x + _wall_thick - UNDER_WALL, _court_hi.z + _rampart_thick - UNDER_WALL))
	var gatehouse: Rect2 = Rect2(_mouth.x + UNDER_WALL, _gate_lo.z + UNDER_WALL, 0, 0)
	gatehouse = gatehouse.expand(Vector2(_court_lo.x, _gate_hi.z - UNDER_WALL))
	var passage: Rect2 = Rect2(_mouth.x, _mouth.z - _passage_half, _court_lo.x - _mouth.x, _passage_half * 2.0)
	var at: Vector2 = Vector2(p.x, p.z)
	return curtain.has_point(at) or gatehouse.has_point(at) or passage.has_point(at)


# The ground's point at (x, z): level at the walls' feet, falling away by `ground_fall` a metre
# from them, rolling by `ground_roll` (seeded `grain`) away from the walls and the road.
func _ground_point(x: float, z: float) -> Vector3:
	var flat: Vector3 = Vector3(x, 0, z)
	var away: float = _footprint_distance(flat)
	var roll: float = smoothstep(ROLL_FLAT, ROLL_FULL, away) \
			* smoothstep(_road_half, _road_half + ROAD_SHOULDER, _road_distance(flat))
	return Vector3(x, -_fall * away + _roll * roll * _b.grain(flat * ROLL_SCALE), z)


# How far `p` is, in plan, from the court's and the gatehouse's outer faces (0 inside).
func _footprint_distance(p: Vector3) -> float:
	var curtain: float = _rect_distance(p, Vector2(_court_lo.x - _wall_thick, _court_lo.z - _wall_thick),
			Vector2(_court_hi.x + _wall_thick, _court_hi.z + _rampart_thick))
	var gatehouse: float = _rect_distance(p, Vector2(_mouth.x, _gate_lo.z), Vector2(_court_lo.x, _gate_hi.z))
	return minf(curtain, gatehouse)


static func _rect_distance(p: Vector3, lo: Vector2, hi: Vector2) -> float:
	var at: Vector2 = Vector2(p.x, p.z)
	return at.distance_to(at.clamp(lo, hi))


# How far `p` is, in plan, from the road's line.
func _road_distance(p: Vector3) -> float:
	var best: float = INF
	var at: Vector2 = Vector2(p.x, p.z)
	for i: int in _road.size() - 1:
		var a: Vector2 = Vector2(_road[i].x, _road[i].z)
		var b: Vector2 = Vector2(_road[i + 1].x, _road[i + 1].z)
		best = minf(best, at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)))
	return best


# The court's paving (story 087): the builder's `paving`, courses of settled, jointed slabs that roll,
# run in `UNDER_WALL` under the curtain walls and the gatehouse but not under the passage (and its
# room's `ROOM_SIDE` either side), whose floor is its own. Its contacts are every wall's footprint,
# the gatehouse (its proud face and the passage's threshold) and the stair's footprint, so the walls'
# `FOOT_ROW` stays in the open and the passage's floor meets the court flush.
func _paving(stair_width: float) -> void:
	var lo: Vector2 = Vector2(_court_lo.x - UNDER_WALL, _court_lo.z - UNDER_WALL)
	var hi: Vector2 = Vector2(_court_hi.x + UNDER_WALL, _court_hi.z + UNDER_WALL)
	var p0: float = _mouth.z - _passage_half - ROOM_SIDE
	var p1: float = _mouth.z + _passage_half + ROOM_SIDE
	var area: Rect2 = Rect2(lo, hi - lo)
	var hole: Rect2 = Rect2(lo.x, p0, _gate_hi.x - lo.x, p1 - p0)
	var far: float = CONTACT_FAR
	var size: Vector2 = Vector2(_court_hi.x - _court_lo.x, _court_hi.z - _court_lo.z)
	var contacts: Array[Rect2] = [
		Rect2(_court_lo.x - far, _court_lo.z - far, far, size.y + far * 2.0),
		Rect2(_court_lo.x - far, _court_lo.z - far, size.x + far * 2.0, far),
		Rect2(_court_hi.x, _court_lo.z - far, far, size.y + far * 2.0),
		Rect2(_court_lo.x - far, _court_hi.z, size.x + far * 2.0, far),
		Rect2(_court_lo.x - far, _gate_lo.z, _gate_hi.x - _court_lo.x + far, _gate_hi.z - _gate_lo.z),
		Rect2(_stair_x.x, _court_hi.z - stair_width, _stair_x.y - _stair_x.x, stair_width)]
	_b.paving(SHADER, &"court_paving", [area] as Array[Rect2], [hole] as Array[Rect2], contacts, 0.0)


# --- the walls ------------------------------------------------------------------------------------

# The curtain: the west wall either side of the gatehouse (run `WALL_INTO_GATE` on into it), the
# south and the east walls, each `wall_height` high and `wall_thick` through, their lines on the
# walls' middles, each with its foot row `FOOT_ROW` above the ground.
func _curtain(height: float) -> void:
	var half: float = _wall_thick * 0.5
	var west: float = _court_lo.x - half
	var south: float = _court_lo.z - half
	var east: float = _court_hi.x + half
	var north_out: float = _court_hi.z + _rampart_thick
	_b.wall(SHADER, &"west_wall_south", Vector3(west, 0, _court_lo.z - _wall_thick),
			Vector3(west, 0, _gate_lo.z + WALL_INTO_GATE), height, _wall_thick, true, 1.0, FOOT_ROW)
	_b.wall(SHADER, &"west_wall_north", Vector3(west, 0, _gate_hi.z - WALL_INTO_GATE), Vector3(west, 0, north_out),
			height, _wall_thick, true, 1.0, FOOT_ROW)
	_b.wall(SHADER, &"south_wall", Vector3(_court_lo.x - _wall_thick, 0, south),
			Vector3(_court_hi.x + _wall_thick, 0, south), height, _wall_thick, true, 1.0, FOOT_ROW)
	_b.wall(SHADER, &"east_wall", Vector3(east, 0, _court_lo.z - _wall_thick), Vector3(east, 0, north_out),
			height, _wall_thick, true, 1.0, FOOT_ROW)


# The north wall: a closed rampart `rampart_thick` through whose level top is the walkway at
# `walkway_height`, run under the west and east walls, with a parapet along its outer edge whose
# foot row stands `FOOT_ROW` above the walkway and whose top rises and falls by `PARAPET_WOBBLE`.
# Every face is cut in the walkway's `WALK_STEP` squares, so each edge two faces share has the same
# vertices on both and `_flat_bend` moves them alike: a face cut coarser left the walkway's middle
# vertices off its top edge, a see-through crack (story 087 ruling 38).
func _rampart(walkway: float, parapet: float) -> void:
	var north_out: float = _court_hi.z + _rampart_thick
	var lo: Vector3 = Vector3(_court_lo.x - _wall_thick, -FOOT_SINK, _court_hi.z)
	var hi: Vector3 = Vector3(_court_hi.x + _wall_thick, walkway, north_out)
	var size: Vector3 = hi - lo
	_bent_grid(lo, Vector3(size.x, 0, 0), Vector3(0, size.y, 0), Vector3.FORWARD, true, WALK_STEP)
	_bent_grid(Vector3(lo.x, lo.y, hi.z), Vector3(size.x, 0, 0), Vector3(0, size.y, 0), Vector3.BACK, true, WALK_STEP)
	_bent_grid(Vector3(lo.x, hi.y, lo.z), Vector3(size.x, 0, 0), Vector3(0, 0, size.z), Vector3.UP, true, WALK_STEP)
	_bent_grid(lo, Vector3(size.x, 0, 0), Vector3(0, 0, size.z), Vector3.DOWN, true, WALK_STEP)
	_bent_grid(lo, Vector3(0, 0, size.z), Vector3(0, size.y, 0), Vector3.LEFT, true, WALK_STEP)
	_bent_grid(Vector3(hi.x, lo.y, lo.z), Vector3(0, 0, size.z), Vector3(0, size.y, 0), Vector3.RIGHT, true, WALK_STEP)
	var line_z: float = north_out - PARAPET_THICK * 0.5
	_b.wall(SHADER, &"parapet", Vector3(_court_lo.x, walkway, line_z), Vector3(_court_hi.x, walkway, line_z),
			parapet, PARAPET_THICK, true, 1.0, FOOT_ROW, PARAPET_WOBBLE)


# The stair: `steps` worn treads about `tread` deep and `width` wide against the north wall, rising
# east from `foot` (the first tread's front, on its middle line) to the walkway, by the builder's
# `stair` (story 087), its backs run into the rampart.
func _stair(foot: Vector3, steps: float, tread: float, width: float, walkway: float) -> void:
	_b.stair(SHADER, &"stair", foot, Vector3.RIGHT, walkway, roundi(steps), tread, width, Vector3.BACK)


# Dirt along the court's inner wall feet (story 087): the south, east and west walls, the
# gatehouse's court face either side of the passage, and the rampart either side of the stair.
func _wall_dirt(stair_width: float) -> void:
	var lo: Vector3 = _court_lo
	var hi: Vector3 = _court_hi
	var p0: float = _mouth.z - _passage_half - ROOM_SIDE
	var p1: float = _mouth.z + _passage_half + ROOM_SIDE
	var runs: Array = [
		[&"dirt_south", Vector3(lo.x, 0, lo.z), Vector3(hi.x, 0, lo.z), Vector3.BACK],
		[&"dirt_east", Vector3(hi.x, 0, lo.z), Vector3(hi.x, 0, hi.z), Vector3.LEFT],
		[&"dirt_west_south", Vector3(lo.x, 0, lo.z), Vector3(lo.x, 0, _gate_lo.z), Vector3.RIGHT],
		[&"dirt_west_north", Vector3(lo.x, 0, _gate_hi.z), Vector3(lo.x, 0, hi.z), Vector3.RIGHT],
		[&"dirt_gate_south", Vector3(_gate_hi.x, 0, _gate_lo.z), Vector3(_gate_hi.x, 0, p0), Vector3.RIGHT],
		[&"dirt_gate_north", Vector3(_gate_hi.x, 0, p1), Vector3(_gate_hi.x, 0, _gate_hi.z), Vector3.RIGHT],
		[&"dirt_north_west", Vector3(lo.x, 0, hi.z), Vector3(_stair_x.x - DIRT_CLEAR, 0, hi.z), Vector3.FORWARD],
		[&"dirt_north_east", Vector3(_stair_x.y + DIRT_CLEAR, 0, hi.z), Vector3(hi.x, 0, hi.z), Vector3.FORWARD]]
	for run: Array in runs:
		_b.corner_dirt(run[0], PackedVector3Array([run[1], run[2]]), run[3], DIRT_INSET)
	# The stair's open side stands on the paving as one battered face: no dirt is laid along it.
	var _unused: float = stair_width


# The gatehouse's outer shell: its west and east faces with the arch cut, its north and south
# faces, its top and its foot; the passage's own faces are `_passage`'s. Every face is cut on one
# lattice (`xs`, `zs`, `ys`): the arch's own points carried up to the crown in z (even columns,
# `above`, from the crown to the top) and its heights carried out to the corners in y, so two
# faces or two parts of a face share every vertex on the edge between them and nothing is left to
# open a crack when the shell is bent.
func _gatehouse(crown: float) -> void:
	var lo: Vector3 = _gate_lo
	var hi: Vector3 = _gate_hi
	var p0: float = _mouth.z - _passage_half
	var p1: float = _mouth.z + _passage_half
	var arch_y: PackedFloat64Array = PackedFloat64Array()
	var zs: PackedFloat64Array = _even(lo.z, p0)
	zs.resize(zs.size() - 1)
	var first_arch: int = zs.size()
	for k: int in VAULT_SEGMENTS + 1:
		var a: Vector3 = _arch(0.0, k)
		zs.append(a.z)
		arch_y.append(a.y)
	zs.append_array(_even(p1, hi.z).slice(1))
	# Above the crown the arch's points give way to even columns: the crown row lies where the bend is
	# nothing, so the change leaves no crack, and the face above carries no narrow columns to show.
	var above: PackedFloat64Array = _even(lo.z, p0)
	above.append_array(_even(p0, p1).slice(1))
	above.append_array(_even(p1, hi.z).slice(1))
	var ys: PackedFloat64Array = PackedFloat64Array([lo.y])
	ys.append_array(_even(FOOT_ROW, _spring))
	for k: int in range(1, VAULT_SEGMENTS / 2):
		ys.append(arch_y[k])
	ys.append_array(_even(crown, hi.y))
	var xs: PackedFloat64Array = _even(lo.x, hi.x)
	for x: float in [lo.x, hi.x]:
		var out: Vector3 = Vector3.LEFT if x == lo.x else Vector3.RIGHT
		for i: int in zs.size() - 1:
			var z0: float = zs[i]
			var z1: float = zs[i + 1]
			if i < first_arch or i >= first_arch + VAULT_SEGMENTS:
				for j: int in ys.size() - 1:
					if ys[j] < crown - 1e-4:
						_cell(Vector3(x, ys[j], z0), Vector3(x, ys[j], z1), Vector3(x, ys[j + 1], z1), Vector3(x, ys[j + 1], z0), out)
				continue
			_cell(Vector3(x, lo.y, z0), Vector3(x, lo.y, z1), Vector3(x, 0.0, z1), Vector3(x, 0.0, z0), out)
			_arch_strip(x, z0, z1, arch_y[i - first_arch], arch_y[i - first_arch + 1], crown, ys, out)
		for i: int in above.size() - 1:
			for j: int in ys.size() - 1:
				if ys[j] >= crown - 1e-4:
					_cell(Vector3(x, ys[j], above[i]), Vector3(x, ys[j], above[i + 1]), Vector3(x, ys[j + 1], above[i + 1]),
							Vector3(x, ys[j + 1], above[i]), out)
	for z: float in [lo.z, hi.z]:
		var out_z: Vector3 = Vector3.FORWARD if z == lo.z else Vector3.BACK
		for i: int in xs.size() - 1:
			for j: int in ys.size() - 1:
				_cell(Vector3(xs[i], ys[j], z), Vector3(xs[i + 1], ys[j], z), Vector3(xs[i + 1], ys[j + 1], z),
						Vector3(xs[i], ys[j + 1], z), out_z)
	for y: float in [lo.y, hi.y]:
		var out_y: Vector3 = Vector3.DOWN if y == lo.y else Vector3.UP
		var cols: PackedFloat64Array = zs if y == lo.y else above
		for i: int in xs.size() - 1:
			for k: int in cols.size() - 1:
				_cell(Vector3(xs[i], y, cols[k]), Vector3(xs[i + 1], y, cols[k]), Vector3(xs[i + 1], y, cols[k + 1]),
						Vector3(xs[i], y, cols[k + 1]), out_y)


# The gatehouse face at x between the arch's points (z0, y0) and (z1, y1) and the crown: a
# triangle up to the higher point, then a cell for each of `ys`'s rows up to the crown, so the
# strip shares every vertex with its neighbours and the face above.
func _arch_strip(x: float, z0: float, z1: float, y0: float, y1: float, crown: float, ys: PackedFloat64Array,
		out: Vector3) -> void:
	var high: float = maxf(y0, y1)
	if y0 < y1:
		_tri_cell(Vector3(x, y0, z0), Vector3(x, y1, z1), Vector3(x, y1, z0), out)
	elif y1 < y0:
		_tri_cell(Vector3(x, y0, z0), Vector3(x, y1, z1), Vector3(x, y0, z1), out)
	var levels: PackedFloat64Array = PackedFloat64Array([high])
	for y: float in ys:
		if y > high + 1e-4 and y < crown - 1e-4:
			levels.append(y)
	if high < crown - 1e-4:
		levels.append(crown)
	for j: int in levels.size() - 1:
		_cell(Vector3(x, levels[j], z0), Vector3(x, levels[j], z1), Vector3(x, levels[j + 1], z1),
				Vector3(x, levels[j + 1], z0), out)


# A gatehouse quad with every corner moved by `_bend`.
func _cell(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3) -> void:
	_b.quad(SHADER, _bend(a), _bend(b), _bend(c), _bend(d), out)


# A gatehouse triangle with every corner moved by `_bend`.
func _tri_cell(a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	_b.tri(SHADER, _bend(a), _bend(b), _bend(c), out)


# `lo` to `hi` cut evenly into steps of at most `FACE_STEP`, both ends included.
static func _even(lo: float, hi: float) -> PackedFloat64Array:
	var n: int = maxi(1, ceili((hi - lo) / FACE_STEP - 1e-6))
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in n + 1:
		out.append(lo + (hi - lo) * i / n)
	return out


# The passage: its floor (stone, level at y 0), its two side walls up to the springing and its
# half-round vault, all facing in.
func _passage() -> void:
	var lo: float = _mouth.x
	var length: float = _gate_hi.x - _mouth.x
	var p0: float = _mouth.z - _passage_half
	var p1: float = _mouth.z + _passage_half
	_grid(Vector3(lo, 0, p0), Vector3(length, 0, 0), Vector3(0, 0, p1 - p0), Vector3.UP)
	_grid(Vector3(lo, 0, p0), Vector3(length, 0, 0), Vector3(0, _spring, 0), Vector3.BACK)
	_grid(Vector3(lo, 0, p1), Vector3(length, 0, 0), Vector3(0, _spring, 0), Vector3.FORWARD)
	var columns: int = maxi(1, ceili(length / FACE_STEP))
	# The portcullis's slot (story 054): the vault's column the leaf rises through is drawn but
	# collides with nothing, so the leaf runs up into the masonry above the crown, as a real one
	# runs up its slot; no body reaches the vault's height in the passage.
	var slot_lo: float = _mouth.x + GATE_IN
	var slot_hi: float = slot_lo + GATE_THICK
	for i: int in columns:
		var x0: float = lo + length * i / columns
		var x1: float = lo + length * (i + 1) / columns
		var solid: bool = x1 <= slot_lo or x0 >= slot_hi
		for k: int in VAULT_SEGMENTS:
			var a0: Vector3 = _arch(x0, k)
			var b0: Vector3 = _arch(x0, k + 1)
			var inward: Vector3 = Vector3(0, _spring, _mouth.z) - Vector3(0, (a0.y + b0.y) * 0.5, (a0.z + b0.z) * 0.5)
			_b.quad(SHADER, a0, b0, _arch(x1, k + 1), _arch(x1, k), inward, solid)


# The portcullis, a closed timber leaf `GATE_IN` in from the outer mouth and `GATE_THICK` through,
# built at rest, shut. Its head follows the vault's curve `GATE_SIDE_GAP` inside it, at the vault's
# own angles (`VAULT_SEGMENTS`), so from the court its outline is the arch's, never a stepped shape
# (story 018, third rework; until then three narrowing rows stood over the leaf). Its two broad
# faces are cut on one lattice: a column at each of the head's points, rows every `GATE_ROW` up to
# the springing and then at the head's heights, so each column's strip shares every vertex with its
# neighbours and the leaf's edges share theirs with the faces: closed, with no T-junction.
func _portcullis() -> void:
	var x0: float = _mouth.x + GATE_IN
	var x1: float = x0 + GATE_THICK
	var r: float = _passage_half - GATE_SIDE_GAP
	var zs: PackedFloat64Array = PackedFloat64Array()
	var tops: PackedFloat64Array = PackedFloat64Array()
	for k: int in VAULT_SEGMENTS + 1:
		var angle: float = PI * float(k) / VAULT_SEGMENTS
		zs.append(_mouth.z - cos(angle) * r)
		tops.append(_spring + sin(angle) * r)
	var rows: int = maxi(1, ceili(_spring / GATE_ROW - 1e-6))
	var ys: PackedFloat64Array = PackedFloat64Array()
	for j: int in rows + 1:
		ys.append(_spring * j / rows)
	for k: int in range(1, VAULT_SEGMENTS / 2 + 1):
		ys.append(tops[k])
	for x: float in [x0, x1]:
		var out: Vector3 = Vector3.LEFT if x == x0 else Vector3.RIGHT
		for i: int in VAULT_SEGMENTS:
			var low: float = minf(tops[i], tops[i + 1])
			for j: int in ys.size() - 1:
				if ys[j + 1] <= low + 1e-4:
					_b.quad(SHADER, Vector3(x, ys[j], zs[i]), Vector3(x, ys[j], zs[i + 1]),
							Vector3(x, ys[j + 1], zs[i + 1]), Vector3(x, ys[j + 1], zs[i]), out)
			if tops[i] < tops[i + 1]:
				_b.tri(SHADER, Vector3(x, low, zs[i]), Vector3(x, low, zs[i + 1]), Vector3(x, tops[i + 1], zs[i + 1]), out)
			elif tops[i + 1] < tops[i]:
				_b.tri(SHADER, Vector3(x, low, zs[i]), Vector3(x, low, zs[i + 1]), Vector3(x, tops[i], zs[i]), out)
	for i: int in VAULT_SEGMENTS:
		_b.quad(SHADER, Vector3(x0, 0, zs[i]), Vector3(x1, 0, zs[i]), Vector3(x1, 0, zs[i + 1]), Vector3(x0, 0, zs[i + 1]),
				Vector3.DOWN)
		var a: Vector3 = Vector3(x0, tops[i], zs[i])
		var b: Vector3 = Vector3(x0, tops[i + 1], zs[i + 1])
		var outward: Vector3 = Vector3(0, (a.y + b.y) * 0.5 - _spring, (a.z + b.z) * 0.5 - _mouth.z)
		_b.quad(SHADER, a, Vector3(x1, a.y, a.z), Vector3(x1, b.y, b.z), b, outward)
	for side: int in [0, VAULT_SEGMENTS]:
		var toward: Vector3 = Vector3.FORWARD if side == 0 else Vector3.BACK
		for j: int in rows:
			_b.quad(SHADER, Vector3(x0, ys[j], zs[side]), Vector3(x1, ys[j], zs[side]),
					Vector3(x1, ys[j + 1], zs[side]), Vector3(x0, ys[j + 1], zs[side]), toward)


# The lit window: a plain glowing pane on the gatehouse's court face at `centre` (the mark stands on
# the curtain walls' face line; the gatehouse's face is `GATE_PROUD` in front of it), colliding
# with nothing.
func _window(centre: Vector3) -> void:
	var off: Vector3 = Vector3.RIGHT * WINDOW_OFF
	var x: float = centre.x + GATE_PROUD
	_b.quad(GLOW, _bend(Vector3(x, centre.y - WINDOW_HALF.y, centre.z - WINDOW_HALF.x)) + off,
			_bend(Vector3(x, centre.y - WINDOW_HALF.y, centre.z + WINDOW_HALF.x)) + off,
			_bend(Vector3(x, centre.y + WINDOW_HALF.y, centre.z + WINDOW_HALF.x)) + off,
			_bend(Vector3(x, centre.y + WINDOW_HALF.y, centre.z - WINDOW_HALF.x)) + off, Vector3.RIGHT, false)


# --- faces ----------------------------------------------------------------------------------------

# The parallelogram from `origin` along `u` and `v`, in squares of about `FACE_STEP`, facing `out`.
func _grid(origin: Vector3, u: Vector3, v: Vector3, out: Vector3) -> void:
	var nu: int = maxi(1, ceili(u.length() / FACE_STEP))
	var nv: int = maxi(1, ceili(v.length() / FACE_STEP))
	for i: int in nu:
		for k: int in nv:
			var a: Vector3 = origin + u * (float(i) / nu) + v * (float(k) / nv)
			var b: Vector3 = origin + u * (float(i + 1) / nu) + v * (float(k) / nv)
			var c: Vector3 = origin + u * (float(i + 1) / nu) + v * (float(k + 1) / nv)
			var d: Vector3 = origin + u * (float(i) / nu) + v * (float(k + 1) / nv)
			_b.quad(SHADER, a, b, c, d, out)


# `_grid`'s squares, of about `step`, with every corner moved: by `_bend` (the gatehouse), or by
# `_flat_bend` when `flat` (the rampart).
func _bent_grid(origin: Vector3, u: Vector3, v: Vector3, out: Vector3, flat: bool = false,
		step: float = FACE_STEP) -> void:
	if v.x == 0.0 and v.z == 0.0 and origin.y < FOOT_ROW - 0.05 and origin.y + v.y > FOOT_ROW + 0.05:
		var low: Vector3 = Vector3(0, FOOT_ROW - origin.y, 0)
		_bent_grid(origin, u, low, out, flat, step)
		_bent_grid(origin + low, u, v - low, out, flat, step)
		return
	var nu: int = maxi(1, ceili(u.length() / step))
	var nv: int = maxi(1, ceili(v.length() / step))
	for i: int in nu:
		for k: int in nv:
			var corners: Array[Vector3] = [origin + u * (float(i) / nu) + v * (float(k) / nv),
					origin + u * (float(i + 1) / nu) + v * (float(k) / nv),
					origin + u * (float(i + 1) / nu) + v * (float(k + 1) / nv),
					origin + u * (float(i) / nu) + v * (float(k + 1) / nv)]
			for c: int in 4:
				corners[c] = _flat_bend(corners[c]) if flat else _bend(corners[c])
			_b.quad(SHADER, corners[0], corners[1], corners[2], corners[3], out)


# A gatehouse corner moved by the builder's `warp` at `GATE_BEND` and by a second wave (`warp` read
# at `GATE_WAVE_SCALE` times the position, at `GATE_WAVE`, moving `GATE_WAVE_RISE` times as much up
# and down), both fading to nothing within `BEND_CLEAR` of the passage room's section (the passage
# and the room's margins `ROOM_SIDE` and `ROOM_ABOVE`, seen along x), so the arch ring stays on the
# passage's own true faces and no bent face enters the passage's room. Up and down it moves only
# from `FOOT_ROW` up, over `FOOT_FADE`, so the foot row stays above the ground. A
# function of position only: shared corners move alike.
func _bend(p: Vector3) -> Vector3:
	var dz: float = absf(p.z - _mouth.z)
	var to_room: float = Vector2(maxf(dz - _passage_half - ROOM_SIDE, 0.0), maxf(p.y - _crown - ROOM_ABOVE, 0.0)).length()
	var fade: float = smoothstep(0.0, BEND_CLEAR, to_room)
	if fade <= 0.0:
		return p
	var q: Vector3 = p * GATE_WAVE_SCALE
	var wave: Vector3 = _b.warp(q, GATE_WAVE * fade) - q
	var moved: Vector3 = _b.warp(p, GATE_BEND * fade) + Vector3(wave.x, wave.y * GATE_WAVE_RISE, wave.z)
	var rise: float = smoothstep(FOOT_ROW, FOOT_ROW + FOOT_FADE, p.y)
	return Vector3(moved.x, p.y + (moved.y - p.y) * rise, moved.z)


# A rampart corner moved sideways only (its height kept, so the walkway stays level) by the
# builder's `warp` at `RAMPART_BEND` along its whole length: the stair's treads run `back_tuck` into
# it (story 087), so its wander shows behind the flight too.
func _flat_bend(p: Vector3) -> Vector3:
	var moved: Vector3 = _b.warp(p, RAMPART_BEND)
	return Vector3(moved.x, p.y, moved.z)


# The interval a contact row keeps clear of grid rows: from the wall's `face` outward (`side` -1:
# toward lower values, 1: higher) up to `CONTACT` plus `CONTACT_GAP`, so no row lies in the wall's
# warped foot.
static func _outside(face: float, side: float) -> Vector2:
	var far: float = face + side * (CONTACT + CONTACT_GAP)
	return Vector2(minf(face, far), maxf(face, far))


# The vault's point `k` of `VAULT_SEGMENTS` at x, from the south springing over the crown to the
# north springing.
func _arch(x: float, k: int) -> Vector3:
	var angle: float = PI * float(k) / VAULT_SEGMENTS
	return Vector3(x, _spring + sin(angle) * _passage_half, _mouth.z - cos(angle) * _passage_half)


# The splits from `lo` to `hi`: every `step` from `lo` but those strictly inside an interval of
# `avoid`, and every one of `extra` inside, sorted.
static func _breaks(lo: float, hi: float, extra: Array, step: float = GROUND_STEP, avoid: Array = []) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	var at: float = lo
	while at < hi - 0.01:
		var inside: bool = false
		for gap: Vector2 in avoid:
			inside = inside or (at > gap.x + 0.01 and at < gap.y - 0.01)
		if at <= lo + 0.01 or not inside:
			out.append(at)
		at += step
	out.append(hi)
	for value: float in extra:
		if value > lo + 0.01 and value < hi - 0.01 and not _has_near(out, value):
			out.append(value)
	out.sort()
	return out


static func _has_near(values: PackedFloat64Array, value: float) -> bool:
	for v: float in values:
		if absf(v - value) < 0.01:
			return true
	return false
