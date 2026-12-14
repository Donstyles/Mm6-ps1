## `proving_stack` (place pipeline story 090): a test place, never reached in play, with no lore. It
## exists so the culling check (story 077) proves something: its visibility table must hide pieces.
## Stand-in quality from gate_court's kit (the masonry shader); its look is not judged. It declares
## itself `test_only`, so the player-facing catalogue never offers it.
##
## Three layers on one cell (cell 0_0):
## - **yard** (floor 0): a walled yard, 28 by 24 m inside walls `WALL_THICK` thick.
## - **cellar** (floor `CELLAR_FLOOR`, flat ceiling `CELLAR_CEILING`): under the yard's north-east,
##   reached by a ramp down through a walled stairhead whose walls stand `PARAPET_HEIGHT` over the
##   yard and whose mouth faces south. A kerbed shaft in the yard over the cellar is the drop: from
##   its open south lip straight down to the cellar floor, one way, 2.9 m (inside
##   `hits_tuning.json`'s `safe_fall`, 3.0 m).
## - **loft** (floor `LOFT_FLOOR`): over the gate room of a squat gatehouse in the yard's north-west
##   corner, reached by a ramp along the gate room's east wall through a hole `HOLE_SPARE` wider than
##   the ramp on its open side, railed. The gate room's only door faces south.
##
## Rooms: the open air (`outside`), `stairhead`, `cellar`, `gate_room` and `loft`.
##
## **How it is built** (story 090 lead ruling 4): the way gate_court is, from one-sided surfaces.
## Each face is laid in the room it faces: floors face up, ceilings down, walls into their room, and
## a face between two rooms is the builder's `slab` (ruling 6), one broad face in each. Walls stand
## on the floors and floors run to the wall faces, so no floor top is buried. Every face is cut on
## the builder's `row_step` grid, so faces meeting along a line share its vertices. The stairhead's
## walls and the gatehouse's eaves have tops steeper than walkable (`TOP_RISE`). The yard's own walls
## stay under the loft layer (`YARD_WALL_HEIGHT`). The gatehouse's hollow walls stand on a floor laid
## in the open air (ruling 7).
##
## **The ramps** (story 090 lead ruling 18): each join between layers is a ramp, a closed wedge
## standing on the lower floor (`_ramp`), its walked top no steeper than `RAMP_MAX_DEGREES`, its
## sides laid as walls, and the lower floor cut round its footprint. A wall the ramp runs along
## stands on the ramp's top (`_column_x`), so no wall face is buried in the wedge. The joins keep
## the kind `stairs`.
##
## Marks (`assets/places/proving_stack/layout.tscn`): the join ends and the arrival. The plan's
## figures are this script's own (bake-only, story 090), so the layout holds marks only.
extends RefCounted

## The masonry shader (ADR-0002 Decision 5).
const SHADER: StringName = &"spatial_env_baked"
## The builder's grid (`row_step`), metres: every face is cut on it.
const CELL_STEP: float = 0.5
## The steepest a ramp's walked top may be, degrees (story 090 lead ruling 18).
const RAMP_MAX_DEGREES: float = 25.0

## The yard's inside, x and z (metres), its walls' thickness and height (under the loft layer's
## floor less `PlaceLayers.LAYER_SLACK`, with the walls' top wobble).
const YARD_LO: Vector2 = Vector2(12.0, 12.0)
const YARD_HI: Vector2 = Vector2(40.0, 36.0)
const WALL_THICK: float = 1.5
const YARD_WALL_HEIGHT: float = 3.2

## The cellar's floor and ceiling heights and its inside, x and z.
const CELLAR_FLOOR: float = -2.9
const CELLAR_CEILING: float = -0.6
const CELLAR_LO: Vector2 = Vector2(28.0, 14.0)
const CELLAR_HI: Vector2 = Vector2(38.0, 26.0)
## The stairhead's well below the yard, x and z: the cellar ramp's width, and from the cellar's south
## face to the ramp's head. 3.0 m wide, centred on x 30.25 where the join marks stand, so the clear
## passage less rule 25's 0.5 m radius each side is above `MIN_PASSAGE`.
const HATCH_LO: Vector2 = Vector2(28.75, 26.0)
const HATCH_HI: Vector2 = Vector2(31.75, 33.0)
## The least clear passage, metres, the rule-25 navigation keeps on the cellar ramp (story 090 lead
## ruling 9).
const MIN_PASSAGE: float = 1.6
## How far the cellar ramp's foot stands south of the cellar's south face: the ramp rises only once
## the lintel over the mouth is behind it, so the head room under the lintel is the cellar's.
const CELLAR_RAMP_SET: float = 0.5
## The stairhead's walls over the yard: thickness, inner height, and how far they run on past the
## ramp's head, so the head landing is between them.
const PARAPET_THICK: float = 0.6
const PARAPET_HEIGHT: float = 1.8
const PARAPET_PAST: float = 0.6
## How much higher a sloped top's outer edge is than its inner edge, per metre across: above
## tan(60 degrees), so the slope is not walkable (`PlaceRule25Report.WALKABLE_Y` 0.5).
const TOP_RISE: float = 2.0
## How far over the loft floor the gate room's hole box reaches.
const HEAD_TUCK: float = 0.2
## The drop shaft's hole in the yard (x and z), and its kerb on three sides (open to the south).
const SHAFT_LO: Vector2 = Vector2(34.5, 16.0)
const SHAFT_HI: Vector2 = Vector2(36.5, 18.0)
const KERB_THICK: float = 0.5
const KERB_HEIGHT: float = 0.6

## The gatehouse's footprint (x and z), its walls' thickness (the east wall thinner), the gate
## room's ceiling, the loft's floor and ceiling, the roof's top and the eaves' height on the outer
## faces. It is 16 m deep so the loft ramp's run fits between a landing at its head and room at
## its foot.
const GATEHOUSE_LO: Vector2 = Vector2(12.0, 12.0)
const GATEHOUSE_HI: Vector2 = Vector2(23.0, 28.0)
const GATE_WALL: float = 1.5
const GATE_EAST: float = 1.0
const ROOM_CEILING: float = 3.0
const LOFT_FLOOR: float = 4.0
const LOFT_CEILING: float = 6.5
const ROOF_TOP: float = 7.5
const EAVE: float = ROOF_TOP - GATE_WALL * TOP_RISE
## The gate room's door in the south face: x from and to, and its head.
const DOOR_X: Vector2 = Vector2(14.5, 16.5)
const DOOR_HEAD: float = 2.5
## The loft ramp: along the gate room's east wall, rising north. Its width, its foot's z and its run
## (its head at `LOFT_RAMP_FOOT_Z - LOFT_RAMP_RUN`, the hole's north edge), and the hole in the
## ceiling over it, z from the ramp's head to where the head room over the ramp under the ceiling
## is still well above rule 25's 2 m (2.56 m).
const LOFT_RAMP_WIDTH: float = 2.0
const LOFT_RAMP_FOOT_Z: float = 24.5
const LOFT_RAMP_RUN: float = 9.0
const LOFT_HOLE_Z: Vector2 = Vector2(15.5, 23.5)
## How much wider the hole is than the loft ramp, on its open (west) side, so the open side looks
## down to the gate room's floor and leaves no slit (rule 25).
const HOLE_SPARE: float = 1.5
## The rail round the hole's west and south sides in the loft: thickness and height.
const RAIL_THICK: float = 0.3
const RAIL_HEIGHT: float = 1.0
## How far below its floor a room's box reaches.
const BOX_BELOW: float = 0.3
## Each room's ground kind (`world_ground_kinds.json`).
const GROUND_OF: Dictionary[StringName, StringName] = {&"outside": &"stone", &"cellar": &"stone",
		&"stairhead": &"stone", &"gate_room": &"stone", &"loft": &"wood"}

## The open air's box past the yard's walls, metres.
const AIR_MARGIN: float = 6.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 40.0

var _b: PlaceBuilder


## Builds the proving stack on `builder`. `layout` holds the join ends' marks, read by the builder's
## mark reader when the joins are declared.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	_b = builder
	assert(layout != null)
	builder.test_only()
	_rooms()
	builder.layer(&"cellar", CELLAR_FLOOR)
	builder.layer(&"yard", 0.0)
	builder.layer(&"loft", LOFT_FLOOR)

	_yard()
	_kerb()
	_cellar()
	_stairhead()
	_gatehouse_outer()
	_gate_room()
	_loft()

	_in(&"outside")
	builder.join(&"stairs", &"cellar_stair_foot", &"cellar_stair_head")
	builder.join(&"stairs", &"loft_stair_foot", &"loft_stair_head")
	builder.join(&"drop", &"drop_lip", &"drop_foot")


# --- rooms and openings ---------------------------------------------------------------------------

func _rooms() -> void:
	var air_lo: Vector3 = Vector3(YARD_LO.x - WALL_THICK - AIR_MARGIN, -AIR_BELOW, YARD_LO.y - WALL_THICK - AIR_MARGIN)
	var air_hi: Vector3 = Vector3(YARD_HI.x + WALL_THICK + AIR_MARGIN, AIR_ABOVE, YARD_HI.y + WALL_THICK + AIR_MARGIN)
	_b.room(&"outside", [_aabb(air_lo, air_hi)] as Array[AABB], Color(0, 0, 0, 0), true)
	_b.room(&"cellar", [_aabb(Vector3(CELLAR_LO.x, CELLAR_FLOOR - BOX_BELOW, CELLAR_LO.y),
			Vector3(CELLAR_HI.x, CELLAR_CEILING, CELLAR_HI.y))] as Array[AABB])
	var head_z: float = HATCH_HI.y + PARAPET_PAST
	var well: Vector2 = Vector2(HATCH_LO.x, HATCH_HI.x)
	# Below the yard the ramp's well; above, the air between its walls.
	_b.room(&"stairhead", [
		_aabb(Vector3(well.x, CELLAR_FLOOR - BOX_BELOW, HATCH_LO.y), Vector3(well.y, 0.0, head_z)),
		_aabb(Vector3(well.x, 0.0, HATCH_LO.y), Vector3(well.y, PARAPET_HEIGHT, head_z)),
	] as Array[AABB])
	var inner_lo: Vector2 = _inner_lo()
	var inner_hi: Vector2 = _inner_hi()
	var hole_x: float = _hole_x()
	var hole_top: float = LOFT_FLOOR + HEAD_TUCK
	_b.room(&"gate_room", [
		_aabb(Vector3(inner_lo.x, -BOX_BELOW, inner_lo.y), Vector3(inner_hi.x, ROOM_CEILING, inner_hi.y)),
		_aabb(Vector3(DOOR_X.x, -BOX_BELOW, inner_hi.y), Vector3(DOOR_X.y, DOOR_HEAD, GATEHOUSE_HI.y)),
		# The hole up to the loft, to just over the ramp's head (which is laid in this room).
		_aabb(Vector3(hole_x, ROOM_CEILING, LOFT_HOLE_Z.x), Vector3(inner_hi.x, hole_top, LOFT_HOLE_Z.y)),
	] as Array[AABB])
	# The loft's air, less the gate room's hole box.
	_b.room(&"loft", [
		_aabb(Vector3(inner_lo.x, LOFT_FLOOR, inner_lo.y), Vector3(hole_x, LOFT_CEILING, inner_hi.y)),
		_aabb(Vector3(hole_x, LOFT_FLOOR, inner_lo.y), Vector3(inner_hi.x, LOFT_CEILING, LOFT_HOLE_Z.x)),
		_aabb(Vector3(hole_x, LOFT_FLOOR, LOFT_HOLE_Z.y), Vector3(inner_hi.x, LOFT_CEILING, inner_hi.y)),
		_aabb(Vector3(hole_x, hole_top, LOFT_HOLE_Z.x), Vector3(inner_hi.x, LOFT_CEILING, LOFT_HOLE_Z.y)),
	] as Array[AABB])

	var mid_x: float = (well.x + well.y) * 0.5
	var half_x: float = (well.y - well.x) * 0.5
	# The stairhead's open top, at its walls' height, and its mouth at the head, facing south.
	_b.opening(&"stairhead", &"outside", _rect(Vector3(mid_x, PARAPET_HEIGHT, (HATCH_LO.y + head_z) * 0.5),
			Vector3.DOWN, Vector3.RIGHT, Vector3.BACK, half_x, (head_z - HATCH_LO.y) * 0.5))
	_b.opening(&"stairhead", &"outside", _rect(Vector3(mid_x, PARAPET_HEIGHT * 0.5, head_z),
			Vector3.FORWARD, Vector3.RIGHT, Vector3.UP, half_x, PARAPET_HEIGHT * 0.5))
	# The ramp's foot into the cellar, under the cellar's ceiling.
	_b.opening(&"stairhead", &"cellar", _rect(Vector3(mid_x, (CELLAR_FLOOR + CELLAR_CEILING) * 0.5, HATCH_LO.y),
			Vector3.BACK, Vector3.RIGHT, Vector3.UP, half_x, (CELLAR_CEILING - CELLAR_FLOOR) * 0.5))
	# The drop shaft, at the cellar's ceiling.
	var shaft_mid: Vector2 = (SHAFT_LO + SHAFT_HI) * 0.5
	_b.opening(&"cellar", &"outside", _rect(Vector3(shaft_mid.x, CELLAR_CEILING, shaft_mid.y), Vector3.DOWN,
			Vector3.RIGHT, Vector3.BACK, (SHAFT_HI.x - SHAFT_LO.x) * 0.5, (SHAFT_HI.y - SHAFT_LO.y) * 0.5))
	# The gate room's door, at the gatehouse's outer face.
	_b.opening(&"gate_room", &"outside", _rect(Vector3((DOOR_X.x + DOOR_X.y) * 0.5, DOOR_HEAD * 0.5,
			GATEHOUSE_HI.y), Vector3.FORWARD, Vector3.RIGHT, Vector3.UP, (DOOR_X.y - DOOR_X.x) * 0.5, DOOR_HEAD * 0.5))
	# The hole in the gate room's ceiling up to the loft.
	_b.opening(&"loft", &"gate_room", _rect(Vector3((hole_x + inner_hi.x) * 0.5, LOFT_FLOOR,
			(LOFT_HOLE_Z.x + LOFT_HOLE_Z.y) * 0.5), Vector3.UP, Vector3.RIGHT, Vector3.BACK,
			(inner_hi.x - hole_x) * 0.5, (LOFT_HOLE_Z.y - LOFT_HOLE_Z.x) * 0.5))


# --- the yard -------------------------------------------------------------------------------------

# The yard's walls (closed masses in the open air, straight), its floor, and over the cellar the
# slab whose top is the yard's and whose underside is the cellar's ceiling.
func _yard() -> void:
	_in(&"outside")
	var half: float = WALL_THICK * 0.5
	var x0: float = YARD_LO.x - WALL_THICK
	var x1: float = YARD_HI.x + WALL_THICK
	var z0: float = YARD_LO.y - WALL_THICK
	var z1: float = YARD_HI.y + WALL_THICK
	# The north and west walls run from the gatehouse, whose outer faces close the yard's corner.
	_b.wall(SHADER, &"north_wall", Vector3(GATEHOUSE_HI.x, 0, YARD_LO.y - half), Vector3(x1, 0, YARD_LO.y - half),
			YARD_WALL_HEIGHT, WALL_THICK, true, 0.0)
	_b.wall(SHADER, &"south_wall", Vector3(x0, 0, YARD_HI.y + half), Vector3(x1, 0, YARD_HI.y + half),
			YARD_WALL_HEIGHT, WALL_THICK, true, 0.0)
	_b.wall(SHADER, &"west_wall", Vector3(YARD_LO.x - half, 0, GATEHOUSE_HI.y), Vector3(YARD_LO.x - half, 0, z1),
			YARD_WALL_HEIGHT, WALL_THICK, true, 0.0)
	_b.wall(SHADER, &"east_wall", Vector3(YARD_HI.x + half, 0, z0), Vector3(YARD_HI.x + half, 0, z1),
			YARD_WALL_HEIGHT, WALL_THICK, true, 0.0)
	var cellar: Rect2 = _plan(CELLAR_LO, CELLAR_HI)
	var gatehouse: Rect2 = _plan(GATEHOUSE_LO, GATEHOUSE_HI)
	var well: Vector2 = Vector2(HATCH_LO.x, HATCH_HI.x)
	var stairhead: Rect2 = _plan(Vector2(well.x, HATCH_LO.y), Vector2(well.y, HATCH_HI.y + PARAPET_PAST))
	var kerb: Rect2 = _kerb_plan()
	# The yard's floor runs under the stairhead's walls, which stand on it.
	_floor(&"outside", 0.0, YARD_LO, YARD_HI, [gatehouse, stairhead, kerb, cellar] as Array[Rect2], true)
	# Over the cellar: the slab (the cellar's ceiling under the yard's floor); the cellar's ceiling
	# alone under the kerb.
	var over: Array[Rect2] = [kerb]
	_slabs(CELLAR_LO, CELLAR_HI, CELLAR_CEILING, 0.0, &"cellar", &"outside", over)
	for r: Rect2 in over:
		_floor(&"cellar", CELLAR_CEILING, r.position, r.end, [_plan(SHAFT_LO, SHAFT_HI)] as Array[Rect2], false)


# The kerb round the shaft's west, north and east sides, and the shaft's sides down to the cellar's
# ceiling; all in the open air.
func _kerb() -> void:
	var k: Rect2 = _kerb_plan()
	var lo: Vector2 = k.position
	var hi: Vector2 = k.end
	_wall_x(&"outside", lo.x, -1.0, lo.y, hi.y, 0.0, KERB_HEIGHT)
	_wall_x(&"outside", hi.x, 1.0, lo.y, hi.y, 0.0, KERB_HEIGHT)
	_wall_z(&"outside", lo.y, -1.0, lo.x, hi.x, 0.0, KERB_HEIGHT)
	_wall_z(&"outside", hi.y, 1.0, lo.x, SHAFT_LO.x, 0.0, KERB_HEIGHT)
	_wall_z(&"outside", hi.y, 1.0, SHAFT_HI.x, hi.x, 0.0, KERB_HEIGHT)
	_floor(&"outside", KERB_HEIGHT, lo, hi, [_plan(SHAFT_LO, SHAFT_HI)] as Array[Rect2], true)
	_wall_x(&"outside", SHAFT_LO.x, 1.0, SHAFT_LO.y, SHAFT_HI.y, CELLAR_CEILING, KERB_HEIGHT)
	_wall_x(&"outside", SHAFT_HI.x, -1.0, SHAFT_LO.y, SHAFT_HI.y, CELLAR_CEILING, KERB_HEIGHT)
	_wall_z(&"outside", SHAFT_LO.y, 1.0, SHAFT_LO.x, SHAFT_HI.x, CELLAR_CEILING, KERB_HEIGHT)
	_wall_z(&"outside", SHAFT_HI.y, -1.0, SHAFT_LO.x, SHAFT_HI.x, CELLAR_CEILING, 0.0)


# --- the cellar and its stairhead -----------------------------------------------------------------

func _cellar() -> void:
	var lo: Vector2 = CELLAR_LO
	var hi: Vector2 = CELLAR_HI
	var y0: float = CELLAR_FLOOR
	var y1: float = CELLAR_CEILING
	_floor(&"cellar", y0, lo, hi, [] as Array[Rect2], true)
	_wall_x(&"cellar", lo.x, 1.0, lo.y, hi.y, y0, y1)
	_wall_x(&"cellar", hi.x, -1.0, lo.y, hi.y, y0, y1)
	_wall_z(&"cellar", lo.y, 1.0, lo.x, hi.x, y0, y1)
	var well: Vector2 = Vector2(HATCH_LO.x, HATCH_HI.x)
	var mouth: Rect2 = Rect2(well.x, y0, well.y - well.x, y1 - y0)
	_wall_z(&"cellar", hi.y, -1.0, lo.x, hi.x, y0, y1, [mouth] as Array[Rect2])


# The stairhead: its floor before the ramp, the ramp (its sides laid in the open air beyond the
# well, under the yard), the well's sides standing on the ramp's top, its north face under the
# yard, the head landing, and its walls over the yard (each a `slab` between the stairhead and the
# open air) with their steep tops and ends.
func _stairhead() -> void:
	var x0: float = HATCH_LO.x
	var x1: float = HATCH_HI.x
	var z0: float = HATCH_LO.y
	var head_z: float = HATCH_HI.y + PARAPET_PAST
	var t: float = PARAPET_THICK
	var h: float = PARAPET_HEIGHT
	var top: float = h + t * TOP_RISE
	var foot_z: float = z0 + CELLAR_RAMP_SET
	assert(cellar_passage() >= MIN_PASSAGE - 1e-4)
	_floor(&"stairhead", CELLAR_FLOOR, Vector2(x0, z0), Vector2(x1, foot_z), [] as Array[Rect2], true)
	_ramp(&"stairhead", x0, x1, foot_z, HATCH_HI.y, CELLAR_FLOOR, 0.0, 0.0, &"outside", &"outside")
	var zs: PackedFloat64Array = _cuts(z0, HATCH_HI.y, [Rect2(foot_z, 0, 0, 0)] as Array[Rect2], true, true)
	for j: int in zs.size() - 1:
		var bot: Vector2 = Vector2(CELLAR_FLOOR, CELLAR_FLOOR)
		if zs[j] >= foot_z - 1e-4:
			bot = Vector2(_ramp_y(zs[j], foot_z, HATCH_HI.y, CELLAR_FLOOR, 0.0),
					_ramp_y(zs[j + 1], foot_z, HATCH_HI.y, CELLAR_FLOOR, 0.0))
		_column_x(&"stairhead", x0, 1.0, zs[j], zs[j + 1], bot, Vector2.ZERO)
		_column_x(&"stairhead", x1, -1.0, zs[j], zs[j + 1], bot, Vector2.ZERO)
	_wall_z(&"stairhead", z0, 1.0, x0, x1, CELLAR_CEILING, 0.0)
	_floor(&"stairhead", 0.0, Vector2(x0, HATCH_HI.y), Vector2(x1, head_z), [] as Array[Rect2], true)

	_b.slab(SHADER, Vector3(x0 - t, 0, z0), Vector3(x0, h, head_z), Vector3.RIGHT, &"outside", &"stairhead")
	_b.slab(SHADER, Vector3(x1, 0, z0), Vector3(x1 + t, h, head_z), Vector3.RIGHT, &"stairhead", &"outside")
	_b.slab(SHADER, Vector3(x0, 0, z0 - t), Vector3(x1, h, z0), Vector3.BACK, &"outside", &"stairhead")
	# The outer corners under the walls' height, and the outer faces over it up to the steep tops.
	_wall_x(&"outside", x0 - t, -1.0, z0 - t, z0, 0.0, h)
	_wall_x(&"outside", x1 + t, 1.0, z0 - t, z0, 0.0, h)
	_wall_z(&"outside", z0 - t, -1.0, x0 - t, x0, 0.0, h)
	_wall_z(&"outside", z0 - t, -1.0, x1, x1 + t, 0.0, h)
	_wall_x(&"outside", x0 - t, -1.0, z0 - t, head_z, h, top)
	_wall_x(&"outside", x1 + t, 1.0, z0 - t, head_z, h, top)
	_wall_z(&"outside", z0 - t, -1.0, x0 - t, x1 + t, h, top)
	# The steep tops (inner edge at the walls' height, outer edge at `top`): no walkable top, so no
	# gap across the well between them (rule 25). Then the walls' ends at the mouth.
	_patch(&"outside", Vector3(x0, h, head_z), Vector3(x0, h, z0), Vector3(x0 - t, top, z0 - t),
			Vector3(x0 - t, top, head_z), Vector3(-1, 1, 0))
	_patch(&"outside", Vector3(x1, h, head_z), Vector3(x1, h, z0), Vector3(x1 + t, top, z0 - t),
			Vector3(x1 + t, top, head_z), Vector3(1, 1, 0))
	_patch(&"outside", Vector3(x0, h, z0), Vector3(x1, h, z0), Vector3(x1 + t, top, z0 - t),
			Vector3(x0 - t, top, z0 - t), Vector3(0, 1, -1))
	_patch(&"outside", Vector3(x0 - t, 0, head_z), Vector3(x0, 0, head_z), Vector3(x0, h, head_z),
			Vector3(x0 - t, top, head_z), Vector3.BACK)
	_patch(&"outside", Vector3(x1, 0, head_z), Vector3(x1 + t, 0, head_z), Vector3(x1 + t, top, head_z),
			Vector3(x1, h, head_z), Vector3.BACK)


# --- the gatehouse --------------------------------------------------------------------------------

# The gatehouse's outer faces up to the eaves, its steep eaves up to the roof, all in the open air.
func _gatehouse_outer() -> void:
	var lo: Vector2 = GATEHOUSE_LO
	var hi: Vector2 = GATEHOUSE_HI
	var door: Rect2 = Rect2(DOOR_X.x, 0.0, DOOR_X.y - DOOR_X.x, DOOR_HEAD)
	_wall_x(&"outside", lo.x, -1.0, lo.y, hi.y, 0.0, EAVE)
	_wall_x(&"outside", hi.x, 1.0, lo.y, hi.y, 0.0, EAVE)
	_wall_z(&"outside", lo.y, -1.0, lo.x, hi.x, 0.0, EAVE)
	_wall_z(&"outside", hi.y, 1.0, lo.x, hi.x, 0.0, EAVE, [door] as Array[Rect2])
	var a: Vector2 = _inner_lo()
	var b: Vector2 = _inner_hi()
	_patch(&"outside", Vector3(lo.x, EAVE, lo.y), Vector3(hi.x, EAVE, lo.y), Vector3(b.x, ROOF_TOP, a.y),
			Vector3(a.x, ROOF_TOP, a.y), Vector3(0, 1, -1))
	_patch(&"outside", Vector3(lo.x, EAVE, hi.y), Vector3(hi.x, EAVE, hi.y), Vector3(b.x, ROOF_TOP, b.y),
			Vector3(a.x, ROOF_TOP, b.y), Vector3(0, 1, 1))
	_patch(&"outside", Vector3(lo.x, EAVE, lo.y), Vector3(lo.x, EAVE, hi.y), Vector3(a.x, ROOF_TOP, b.y),
			Vector3(a.x, ROOF_TOP, a.y), Vector3(-1, 1, 0))
	_patch(&"outside", Vector3(hi.x, EAVE, lo.y), Vector3(hi.x, EAVE, hi.y), Vector3(b.x, ROOF_TOP, b.y),
			Vector3(b.x, ROOF_TOP, a.y), Vector3(1, 1, 0))
	# The ground under the wall ring (story 090 lead ruling 7): the hollow walls stand on it, so
	# rule 25 finds no slit between the yard and the gate room.
	var passage: Rect2 = Rect2(DOOR_X.x, b.y, DOOR_X.y - DOOR_X.x, hi.y - b.y)
	_floor(&"outside", 0.0, lo, hi, [_plan(a, b), passage] as Array[Rect2], true)


# The gate room: floor, walls, door passage, ceiling (the loft floor's `slab` where the two meet),
# the hole's sides, the loft ramp, and the east wall standing on the ramp's top.
func _gate_room() -> void:
	var lo: Vector2 = _inner_lo()
	var hi: Vector2 = _inner_hi()
	var hole_x: float = _hole_x()
	var door: Rect2 = Rect2(DOOR_X.x, 0.0, DOOR_X.y - DOOR_X.x, DOOR_HEAD)
	# The floor less the loft ramp's footprint (rulings 10 and 18): the ramp stands on nothing buried.
	var ramp: Rect2 = _loft_ramp_plan()
	_floor(&"gate_room", 0.0, lo, hi, [ramp] as Array[Rect2], true)
	_floor(&"gate_room", 0.0, Vector2(DOOR_X.x, hi.y), Vector2(DOOR_X.y, GATEHOUSE_HI.y), [] as Array[Rect2], true)
	_wall_x(&"gate_room", lo.x, 1.0, lo.y, hi.y, 0.0, ROOM_CEILING)
	_wall_z(&"gate_room", lo.y, 1.0, lo.x, hi.x, 0.0, ROOM_CEILING)
	_wall_z(&"gate_room", hi.y, -1.0, lo.x, hi.x, 0.0, ROOM_CEILING, [door] as Array[Rect2])
	_wall_x(&"gate_room", DOOR_X.x, 1.0, hi.y, GATEHOUSE_HI.y, 0.0, DOOR_HEAD)
	_wall_x(&"gate_room", DOOR_X.y, -1.0, hi.y, GATEHOUSE_HI.y, 0.0, DOOR_HEAD)
	_floor(&"gate_room", DOOR_HEAD, Vector2(DOOR_X.x, hi.y), Vector2(DOOR_X.y, GATEHOUSE_HI.y), [] as Array[Rect2], false)

	# The ceiling: under the loft's open floor a `slab` (gate room below, loft above); under the
	# rails the ceiling alone.
	var hole: Rect2 = Rect2(hole_x, LOFT_HOLE_Z.x, hi.x - hole_x, LOFT_HOLE_Z.y - LOFT_HOLE_Z.x)
	var rails: Array[Rect2] = _rail_plans()
	_slabs(lo, hi, ROOM_CEILING, LOFT_FLOOR, &"gate_room", &"loft", [hole, rails[0], rails[1]] as Array[Rect2])
	for r: Rect2 in rails:
		_floor(&"gate_room", ROOM_CEILING, r.position, r.end, [hole] as Array[Rect2], false)
	# The hole's sides between the ceiling and the loft floor, and up to the hole box's top; its
	# north side only beside the ramp, whose head fills the rest.
	var hole_top: float = LOFT_FLOOR + HEAD_TUCK
	_wall_x(&"gate_room", hole_x, 1.0, LOFT_HOLE_Z.x, LOFT_HOLE_Z.y, ROOM_CEILING, hole_top)
	_wall_z(&"gate_room", LOFT_HOLE_Z.y, -1.0, hole_x, hi.x, ROOM_CEILING, hole_top)
	_wall_z(&"gate_room", LOFT_HOLE_Z.x, 1.0, hole_x, ramp.position.x, ROOM_CEILING, LOFT_FLOOR)
	# The ramp: its open side faces the gate room, its side against the east wall faces the wall's
	# hollow, and its head end faces the gate room under the loft floor's slab.
	var foot_z: float = ramp.end.y
	var head_z: float = ramp.position.y
	_ramp(&"gate_room", ramp.position.x, ramp.end.x, foot_z, head_z, 0.0, LOFT_FLOOR, ROOM_CEILING,
			&"gate_room", &"outside")
	# The east wall: on the ramp's top where the ramp runs along it, up to the hole box's top over
	# the hole and to the ceiling elsewhere.
	var edges: Array[Rect2] = [Rect2(head_z, 0, foot_z - head_z, 0),
			Rect2(LOFT_HOLE_Z.x, 0, LOFT_HOLE_Z.y - LOFT_HOLE_Z.x, 0)]
	var zs: PackedFloat64Array = _cuts(lo.y, hi.y, edges, true, true)
	for j: int in zs.size() - 1:
		var mid: float = (zs[j] + zs[j + 1]) * 0.5
		var bot: Vector2 = Vector2.ZERO
		if mid > head_z and mid < foot_z:
			bot = Vector2(_ramp_y(zs[j], foot_z, head_z, 0.0, LOFT_FLOOR),
					_ramp_y(zs[j + 1], foot_z, head_z, 0.0, LOFT_FLOOR))
		var y1: float = hole_top if mid > LOFT_HOLE_Z.x and mid < LOFT_HOLE_Z.y else ROOM_CEILING
		_column_x(&"gate_room", hi.x, -1.0, zs[j], zs[j + 1], bot, Vector2(y1, y1))


# The loft: its walls, its ceiling (the roof's `slab`: loft below, open air above) and the rails
# round the hole (its floor is laid with the gate room's ceiling).
func _loft() -> void:
	var lo: Vector2 = _inner_lo()
	var hi: Vector2 = _inner_hi()
	var hole_x: float = _hole_x()
	var hole_top: float = LOFT_FLOOR + HEAD_TUCK
	var y0: float = LOFT_FLOOR
	var y1: float = LOFT_CEILING
	_wall_x(&"loft", lo.x, 1.0, lo.y, hi.y, y0, y1)
	var band: Rect2 = Rect2(LOFT_HOLE_Z.x, y0, LOFT_HOLE_Z.y - LOFT_HOLE_Z.x, HEAD_TUCK)
	_wall_x(&"loft", hi.x, -1.0, lo.y, hi.y, y0, y1, [band] as Array[Rect2])
	_wall_z(&"loft", lo.y, 1.0, lo.x, hi.x, y0, y1)
	_wall_z(&"loft", hi.y, -1.0, lo.x, hi.x, y0, y1)
	_slabs(lo, hi, LOFT_CEILING, ROOF_TOP, &"loft", &"outside", [] as Array[Rect2])
	# The rails: west (along the hole's open side) and south, `RAIL_HEIGHT` over the loft floor.
	var top: float = y0 + RAIL_HEIGHT
	var r0: float = hole_x - RAIL_THICK
	var rz: float = LOFT_HOLE_Z.y + RAIL_THICK
	_wall_x(&"loft", hole_x, 1.0, LOFT_HOLE_Z.x, LOFT_HOLE_Z.y, hole_top, top)
	_wall_z(&"loft", LOFT_HOLE_Z.y, -1.0, hole_x, hi.x, hole_top, top)
	_wall_x(&"loft", r0, -1.0, LOFT_HOLE_Z.x, rz, y0, top)
	_wall_z(&"loft", rz, 1.0, r0, hi.x, y0, top)
	_wall_z(&"loft", LOFT_HOLE_Z.x, -1.0, r0, hole_x, y0, top)
	var rails: Array[Rect2] = _rail_plans()
	for r: Rect2 in rails:
		_floor(&"loft", top, r.position, r.end, [] as Array[Rect2], true)


# --- plans ----------------------------------------------------------------------------------------

func _inner_lo() -> Vector2:
	return GATEHOUSE_LO + Vector2(GATE_WALL, GATE_WALL)


func _inner_hi() -> Vector2:
	return GATEHOUSE_HI - Vector2(GATE_EAST, GATE_WALL)


# The hole's west edge: `HOLE_SPARE` west of the loft ramp's open side.
func _hole_x() -> float:
	return _loft_ramp_plan().position.x - HOLE_SPARE


# The loft ramp's footprint (x and z): from its open side to the gate room's east wall, and from
# its head to its foot. The gate room's floor is cut round it.
func _loft_ramp_plan() -> Rect2:
	var hi: Vector2 = _inner_hi()
	return Rect2(hi.x - LOFT_RAMP_WIDTH, LOFT_RAMP_FOOT_Z - LOFT_RAMP_RUN, LOFT_RAMP_WIDTH, LOFT_RAMP_RUN)


## The clear passage, metres, the rule-25 navigation keeps on the cellar ramp between the well's
## sides: the well's width less `PlaceRule25Report.RADIUS` each side (ruling 9).
func cellar_passage() -> float:
	return HATCH_HI.x - HATCH_LO.x - 2.0 * PlaceRule25Report.RADIUS


## The slope, degrees, of a ramp rising `rise` metres over `run` metres.
static func ramp_degrees(rise: float, run: float) -> float:
	return rad_to_deg(atan2(absf(rise), absf(run)))


# The rails' plans: west, then south.
func _rail_plans() -> Array[Rect2]:
	var hole_x: float = _hole_x()
	return [Rect2(hole_x - RAIL_THICK, LOFT_HOLE_Z.x, RAIL_THICK, LOFT_HOLE_Z.y + RAIL_THICK - LOFT_HOLE_Z.x),
			Rect2(hole_x, LOFT_HOLE_Z.y, _inner_hi().x - hole_x, RAIL_THICK)] as Array[Rect2]


func _kerb_plan() -> Rect2:
	return _plan(SHAFT_LO - Vector2(KERB_THICK, KERB_THICK), Vector2(SHAFT_HI.x + KERB_THICK, SHAFT_HI.y))


static func _plan(lo: Vector2, hi: Vector2) -> Rect2:
	return Rect2(lo, hi - lo)


# --- laying faces ---------------------------------------------------------------------------------

# Makes `room_name` current with its ground kind.
func _in(room_name: StringName) -> void:
	_b.room(room_name)
	_b.ground(GROUND_OF[room_name])


# A ramp (story 090 lead ruling 18): a closed wedge standing on the floor at `y_foot`, from `x0` to
# `x1` across, its walked top rising along z from `y_foot` at `z_foot` to `y_head` at `z_head`, cut
# on the grid. Its top, head end (from the floor to `end_top`, facing on past the head) and
# underside are laid in `room_name`; its sides, laid as walls from the floor up to the top facing
# out, in `west_room` (at `x0`) and `east_room` (at `x1`).
func _ramp(room_name: StringName, x0: float, x1: float, z_foot: float, z_head: float, y_foot: float,
		y_head: float, end_top: float, west_room: StringName, east_room: StringName) -> void:
	assert(ramp_degrees(y_head - y_foot, z_head - z_foot) <= RAMP_MAX_DEGREES + 1e-4)
	var z_lo: float = minf(z_foot, z_head)
	var z_hi: float = maxf(z_foot, z_head)
	var zs: PackedFloat64Array = _cuts(z_lo, z_hi, [] as Array[Rect2], true, true)
	var xs: PackedFloat64Array = _cuts(x0, x1, [] as Array[Rect2], true, true)
	_in(room_name)
	for i: int in xs.size() - 1:
		for j: int in zs.size() - 1:
			var ya: float = _ramp_y(zs[j], z_foot, z_head, y_foot, y_head)
			var yb: float = _ramp_y(zs[j + 1], z_foot, z_head, y_foot, y_head)
			_b.quad(SHADER, Vector3(xs[i], ya, zs[j]), Vector3(xs[i + 1], ya, zs[j]),
					Vector3(xs[i + 1], yb, zs[j + 1]), Vector3(xs[i], yb, zs[j + 1]), Vector3.UP)
	for j: int in zs.size() - 1:
		var bot: Vector2 = Vector2(y_foot, y_foot)
		var top: Vector2 = Vector2(_ramp_y(zs[j], z_foot, z_head, y_foot, y_head),
				_ramp_y(zs[j + 1], z_foot, z_head, y_foot, y_head))
		_column_x(west_room, x0, -1.0, zs[j], zs[j + 1], bot, top)
		_column_x(east_room, x1, 1.0, zs[j], zs[j + 1], bot, top)
	_wall_z(room_name, z_head, signf(z_head - z_foot), x0, x1, y_foot, end_top)
	_floor(room_name, y_foot, Vector2(x0, z_lo), Vector2(x1, z_hi), [] as Array[Rect2], false)


# The height of a ramp's top at `z`, the ramp rising from `y_foot` at `z_foot` to `y_head` at `z_head`.
static func _ramp_y(z: float, z_foot: float, z_head: float, y_foot: float, y_head: float) -> float:
	return lerpf(y_foot, y_head, clampf((z - z_foot) / (z_head - z_foot), 0.0, 1.0))


# A column of a face at `x` facing `toward` x, from `za` to `zb`, standing on `bot` (its height at
# `za`, then at `zb`) up to `top` (likewise), cut in rows on the grid between the two, so a sloped
# foot or head meets a ramp's top at the ramp's own vertices.
func _column_x(room_name: StringName, x: float, toward: float, za: float, zb: float, bot: Vector2,
		top: Vector2) -> void:
	_in(room_name)
	var rows_a: PackedFloat64Array = PackedFloat64Array([bot.x])
	var rows_b: PackedFloat64Array = PackedFloat64Array([bot.y])
	var low: float = maxf(bot.x, bot.y)
	var high: float = minf(top.x, top.y)
	var i: int = floori(low / CELL_STEP) + 1
	while i * CELL_STEP < high - 0.01:
		if i * CELL_STEP > low + 0.01:
			rows_a.append(i * CELL_STEP)
			rows_b.append(i * CELL_STEP)
		i += 1
	rows_a.append(top.x)
	rows_b.append(top.y)
	for r: int in rows_a.size() - 1:
		_b.quad(SHADER, Vector3(x, rows_a[r], za), Vector3(x, rows_b[r], zb), Vector3(x, rows_b[r + 1], zb),
				Vector3(x, rows_a[r + 1], za), Vector3(toward, 0.0, 0.0))


# A level face at `y` over `lo` to `hi` (x and z) less `holes`, facing up or down, in `room_name`.
func _floor(room_name: StringName, y: float, lo: Vector2, hi: Vector2, holes: Array[Rect2], up: bool) -> void:
	_plane(room_name, 1, y, 1.0 if up else -1.0, 0, Vector2(lo.x, hi.x), 2, Vector2(lo.y, hi.y), holes)


# A face at `x` from `z0` to `z1` and `y0` to `y1` (less `holes`, in z and y) facing `toward` x.
func _wall_x(room_name: StringName, x: float, toward: float, z0: float, z1: float, y0: float, y1: float,
		holes: Array[Rect2] = []) -> void:
	_plane(room_name, 0, x, toward, 2, Vector2(z0, z1), 1, Vector2(y0, y1), holes)


# A face at `z` from `x0` to `x1` and `y0` to `y1` (less `holes`, in x and y) facing `toward` z.
func _wall_z(room_name: StringName, z: float, toward: float, x0: float, x1: float, y0: float, y1: float,
		holes: Array[Rect2] = []) -> void:
	_plane(room_name, 2, z, toward, 0, Vector2(x0, x1), 1, Vector2(y0, y1), holes)


# An axis-aligned face across world axis `k` at `at`, facing `toward` along it, over world axis `a`
# from `a_range.x` to `.y` and axis `b` over `b_range`, cut on the grid and at the edges of `holes`
# (rectangles in a and b), each cell whose middle is in a hole left out.
func _plane(room_name: StringName, k: int, at: float, toward: float, a: int, a_range: Vector2, b: int,
		b_range: Vector2, holes: Array[Rect2]) -> void:
	_in(room_name)
	var cuts_a: PackedFloat64Array = _cuts(a_range.x, a_range.y, holes, true, true)
	var cuts_b: PackedFloat64Array = _cuts(b_range.x, b_range.y, holes, false, true)
	var normal: Vector3 = Vector3.ZERO
	normal[k] = toward
	for i: int in cuts_a.size() - 1:
		for j: int in cuts_b.size() - 1:
			var middle: Vector2 = Vector2((cuts_a[i] + cuts_a[i + 1]) * 0.5, (cuts_b[j] + cuts_b[j + 1]) * 0.5)
			if _in_any(middle, holes):
				continue
			var corners: Array[Vector3] = []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var p: Vector3 = Vector3.ZERO
				p[k] = at
				p[a] = cuts_a[c.x]
				p[b] = cuts_b[c.y]
				corners.append(p)
			_b.quad(SHADER, corners[0], corners[1], corners[2], corners[3], normal)


# Level `slab`s from `y0` (laid in `room_lo`) to `y1` (in `room_hi`) over `lo` to `hi` less `holes`,
# one per rectangle between the holes' edges (the builder cuts each on its grid).
func _slabs(lo: Vector2, hi: Vector2, y0: float, y1: float, room_lo: StringName, room_hi: StringName,
		holes: Array[Rect2]) -> void:
	var xs: PackedFloat64Array = _cuts(lo.x, hi.x, holes, true, false)
	var zs: PackedFloat64Array = _cuts(lo.y, hi.y, holes, false, false)
	for i: int in xs.size() - 1:
		for j: int in zs.size() - 1:
			if _in_any(Vector2((xs[i] + xs[i + 1]) * 0.5, (zs[j] + zs[j + 1]) * 0.5), holes):
				continue
			_b.slab(SHADER, Vector3(xs[i], y0, zs[j]), Vector3(xs[i + 1], y1, zs[j + 1]), Vector3.UP,
					room_lo, room_hi)


# A four-cornered face p0, p1, p2, p3 (going round) facing `toward`'s side, cut into cells no
# longer or wider than `CELL_STEP`, in `room_name`.
func _patch(room_name: StringName, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, toward: Vector3) -> void:
	_in(room_name)
	var n: int = maxi(1, ceili(maxf(p0.distance_to(p1), p3.distance_to(p2)) / CELL_STEP))
	var m: int = maxi(1, ceili(maxf(p0.distance_to(p3), p1.distance_to(p2)) / CELL_STEP))
	for i: int in n:
		for j: int in m:
			_b.quad(SHADER, _bilinear(p0, p1, p2, p3, float(i) / n, float(j) / m),
					_bilinear(p0, p1, p2, p3, float(i + 1) / n, float(j) / m),
					_bilinear(p0, p1, p2, p3, float(i + 1) / n, float(j + 1) / m),
					_bilinear(p0, p1, p2, p3, float(i) / n, float(j + 1) / m), toward)


static func _bilinear(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, u: float, v: float) -> Vector3:
	return p0.lerp(p1, u).lerp(p3.lerp(p2, u), v)


# The cuts from `lo` to `hi`: the ends, the edges of `holes` between them (their first axis when
# `first`, else their second), and with `grid` every multiple of `CELL_STEP` (the builder's grid).
static func _cuts(lo: float, hi: float, holes: Array[Rect2], first: bool, grid: bool) -> PackedFloat64Array:
	var out: Array[float] = [lo, hi]
	for h: Rect2 in holes:
		for edge: float in ([h.position.x, h.end.x] if first else [h.position.y, h.end.y]):
			if edge > lo + 0.01 and edge < hi - 0.01:
				out.append(edge)
	if grid:
		var i: int = floori(lo / CELL_STEP) + 1
		while i * CELL_STEP < hi - 0.01:
			if i * CELL_STEP > lo + 0.01:
				out.append(i * CELL_STEP)
			i += 1
	out.sort()
	var cuts: PackedFloat64Array = PackedFloat64Array()
	for c: float in out:
		if cuts.is_empty() or c - cuts[-1] > 1e-4:
			cuts.append(c)
	return cuts


static func _in_any(point: Vector2, rects: Array[Rect2]) -> bool:
	for r: Rect2 in rects:
		if r.has_point(point):
			return true
	return false


static func _aabb(lo: Vector3, hi: Vector3) -> AABB:
	return AABB(lo, hi - lo)


static func _rect(centre: Vector3, normal: Vector3, axis_u: Vector3, axis_v: Vector3, half_u: float,
		half_v: float) -> OpeningRect:
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = centre
	rect.normal = normal
	rect.axis_u = axis_u
	rect.axis_v = axis_v
	rect.half_u = half_u
	rect.half_v = half_v
	return rect
