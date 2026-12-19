## Places for the light bake's bury test (place pipeline story 093): a closed block with a shutter
## block sunk into its face and a lintel block set on the shutter, on flat ground, in a hollow of
## rising banks, and in a court of walls 4 m away; a ravine whose floor climbs between banks; and a
## rail of single quads sunk into a post at each end (ruling 8, the last fill round).
## The figures are test fixtures, not shipped knobs.
class_name PlaceBuryFixtures
extends RefCounted

## What stands round the block: nothing, a rising bank on every side, a wall on every side.
enum Setting { FLAT, BANK, WALL }

const SHADER: StringName = &"spatial_env_baked"
## The sun the fixtures' lights are made with, in degrees.
const SUN_YAW: float = 135.0
const SUN_PITCH: float = 30.0
## The ground's half-size, and the block standing sunk in it.
const GROUND_HALF: float = 6.0
const BLOCK_LO: Vector3 = Vector3(-2.0, -0.5, -2.0)
const BLOCK_HI: Vector3 = Vector3(2.0, 4.0, 2.0)
## The shutter block sunk into the block's +x face, and the lintel block set on it: the lintel's
## foot and the shutter's top lie in one plane.
const SHUTTER_LO: Vector3 = Vector3(1.5, 1.0, -0.5)
const SHUTTER_HI: Vector3 = Vector3(2.1, 2.0, 0.5)
const LINTEL_LO: Vector3 = Vector3(1.5, 2.0, -0.7)
const LINTEL_HI: Vector3 = Vector3(2.15, 2.3, 0.7)
## How far from the block's faces the walls stand, and how high the walls and banks rise.
const WALL_AWAY: float = 4.0
const RISE: float = 40.0
## How far out a bank's top lies from its foot.
const BANK_RUN: float = 30.0
## The ravine: its floor's half-width, half-length and climb, and its banks' run and rise.
const RAVINE_HALF_WIDTH: float = 1.5
const RAVINE_HALF_LENGTH: float = 20.0
const RAVINE_CLIMB: float = 8.0
const RAVINE_BANK_RUN: float = 8.0
const RAVINE_BANK_RISE: float = 30.0
## The rail place: the two posts stand at -x and +x of these, and the rail runs between their
## middles, every corner of it inside a post.
const POST_LO: Vector3 = Vector3(1.05, -0.5, -0.15)
const POST_HI: Vector3 = Vector3(1.35, 1.6, 0.15)
const RAIL_LO: Vector3 = Vector3(-1.2, 1.0, -0.04)
const RAIL_HI: Vector3 = Vector3(1.2, 1.09, 0.04)
## A board over the sun's side of the rail, whose shadow's edge runs along the middle of the rail's
## top: the sun split then cuts the top's diagonal and leaves the long faces beside it whole.
const SHADE_LO: Vector3 = Vector3(-0.6, 1.29, 0.2249)
const SHADE_HI: Vector3 = Vector3(0.6, 1.35, 1.5)
## Where the rail place's middle stands, clear of a cell border so no cut crosses the rail.
const RAIL_AT: Vector3 = Vector3(20.0, 0.0, 20.0)


## Returns the light's figures the fixtures are baked with.
static func knobs() -> PlaceLightKnobs:
	return PlaceLightKnobs.from_dict({"light_ray_length": 90.0, "ray_lift": 0.06, "sun_rays": 10, "sun_spread_degrees": 5.0,
			"sky_rays": 20, "smooth_degrees": 50.0, "sky_red": 0.30, "sky_green": 0.33, "sky_blue": 0.38,
			"bounce_albedo": 0.3, "sun_red": 0.80, "sun_green": 0.76, "sun_blue": 0.66, "sun_share_edge": 0.5,
			"sun_share_step": 0.5, "sun_share_least": 0.0625, "shadow_keep_default": 0.32, "shade_light_default": 0.3,
			"room_box_slack": 0.5, "room_nudge": 0.05}, PackedStringArray())


## Returns a light whose scene is `builder`'s triangles.
static func light(builder: PlaceBuilder) -> PlaceLightBake:
	var made: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH), knobs())
	made.set_scene(builder.triangles(), builder.parts())
	return made


## Returns the block with its sunk shutter and lintel on one-sided ground, in `setting`.
static func block_place(setting: Setting) -> PlaceBuilder:
	var builder: PlaceBuilder = _outside()
	var g: float = GROUND_HALF
	builder.quad(SHADER, Vector3(-g, 0, -g), Vector3(g, 0, -g), Vector3(g, 0, g), Vector3(-g, 0, g), Vector3.UP)
	builder.box(SHADER, BLOCK_LO, BLOCK_HI, true, 0.0)
	builder.box(SHADER, SHUTTER_LO, SHUTTER_HI, true, 0.0)
	builder.box(SHADER, LINTEL_LO, LINTEL_HI, true, 0.0)
	if setting == Setting.FLAT:
		return builder
	# One one-sided face on each side, turned toward the block: a bank from the ground's edge, or a wall.
	for turn: int in 4:
		var frame: Basis = Basis(Vector3.UP, turn * PI * 0.5)
		var foot: float = g if setting == Setting.BANK else BLOCK_HI.x + WALL_AWAY
		var top: float = foot + (BANK_RUN if setting == Setting.BANK else 0.0)
		builder.quad(SHADER, frame * Vector3(foot, 0, -RISE), frame * Vector3(foot, 0, RISE), frame * Vector3(top, RISE, RISE),
				frame * Vector3(top, RISE, -RISE), frame * Vector3(-1, 0.5, 0))
	return builder


## Returns the starts and facings of samples on faces hidden inside the block: `[position, facing]`
## each, the middles and corners of the shutter's back and side, the lintel's back, and the two
## faces in one plane (the shutter's top under the lintel, the lintel's foot on the shutter).
static func hidden_samples() -> Array[Array]:
	var s0: Vector3 = SHUTTER_LO
	var s1: Vector3 = SHUTTER_HI
	var l0: Vector3 = LINTEL_LO
	var l1: Vector3 = LINTEL_HI
	var inside: float = (s0.x + BLOCK_HI.x) * 0.5
	var out: Array[Array] = []
	for y: float in [s0.y, (s0.y + s1.y) * 0.5, s1.y]:
		for z: float in [s0.z, 0.0, s1.z]:
			out.append([Vector3(s0.x, y, z), Vector3.LEFT])
		out.append([Vector3(s0.x, y, s1.z), Vector3.BACK])
		out.append([Vector3(inside, y, s1.z), Vector3.BACK])
	for y: float in [l0.y, (l0.y + l1.y) * 0.5, l1.y]:
		for z: float in [l0.z, 0.0, l1.z]:
			out.append([Vector3(l0.x, y, z), Vector3.LEFT])
	out.append([Vector3(inside, s1.y, 0.0), Vector3.UP])
	out.append([Vector3(inside, l0.y, 0.0), Vector3.DOWN])
	return out


## Returns the starts and facings of samples on the open faces: the block's far side, front and top,
## the shutter's front and the lintel's front and top.
static func open_samples() -> Array[Array]:
	var mid_y: float = (SHUTTER_LO.y + SHUTTER_HI.y) * 0.5
	return [[Vector3(BLOCK_LO.x, mid_y, 0.0), Vector3.LEFT], [Vector3(0.0, mid_y, BLOCK_HI.z), Vector3.BACK],
			[Vector3(BLOCK_HI.x, mid_y, (SHUTTER_HI.z + BLOCK_HI.z) * 0.5), Vector3.RIGHT], [Vector3(0.0, BLOCK_HI.y, 0.0), Vector3.UP],
			[Vector3(SHUTTER_HI.x, mid_y, 0.0), Vector3.RIGHT], [Vector3(LINTEL_HI.x, (LINTEL_LO.y + LINTEL_HI.y) * 0.5, 0.0), Vector3.RIGHT],
			[Vector3((BLOCK_HI.x + LINTEL_HI.x) * 0.5, LINTEL_HI.y, 0.0), Vector3.UP]]


## Returns a ravine of one-sided faces: a floor climbing along z between two steep banks.
static func ravine_place() -> PlaceBuilder:
	var builder: PlaceBuilder = _outside()
	var w: float = RAVINE_HALF_WIDTH
	var l: float = RAVINE_HALF_LENGTH
	builder.quad(SHADER, Vector3(-w, 0, -l), Vector3(w, 0, -l), Vector3(w, RAVINE_CLIMB, l), Vector3(-w, RAVINE_CLIMB, l), ravine_facing())
	for side: float in [-1.0, 1.0]:
		var out: float = side * (w + RAVINE_BANK_RUN)
		builder.quad(SHADER, Vector3(side * w, 0, -l), Vector3(side * w, RAVINE_CLIMB, l), Vector3(out, RAVINE_CLIMB + RAVINE_BANK_RISE, l),
				Vector3(out, RAVINE_BANK_RISE, -l), Vector3(-side, 0.5, 0))
	return builder


## Returns the middle of the ravine's floor.
static func ravine_floor() -> Vector3:
	return Vector3(0.0, RAVINE_CLIMB * 0.5, 0.0)


## Returns the unit facing of the ravine's floor.
static func ravine_facing() -> Vector3:
	return Vector3(0.0, 2.0 * RAVINE_HALF_LENGTH, -RAVINE_CLIMB).normalized()


## Returns two closed posts on one-sided ground and a rail between them: four long faces and two end
## caps, each one quad, the rail's ends at the posts' middles. A long face's corners are all inside
## a post and its middle is in the open; an end cap is inside a post whole. With `shaded`, a board
## stands over the sun's side of the rail (`SHADE_LO`).
static func rail_place(shaded: bool = false) -> PlaceBuilder:
	var builder: PlaceBuilder = _outside()
	var g: float = GROUND_HALF
	var at: Vector3 = RAIL_AT
	builder.quad(SHADER, at + Vector3(-g, 0, -g), at + Vector3(g, 0, -g), at + Vector3(g, 0, g), at + Vector3(-g, 0, g), Vector3.UP)
	builder.box(SHADER, at + POST_LO, at + POST_HI, true, 0.0)
	builder.box(SHADER, at + Vector3(-POST_HI.x, POST_LO.y, POST_LO.z), at + Vector3(-POST_LO.x, POST_HI.y, POST_HI.z), true, 0.0)
	if shaded:
		builder.box(SHADER, at + SHADE_LO, at + SHADE_HI, true, 0.0)
	var lo: Vector3 = at + RAIL_LO
	var hi: Vector3 = at + RAIL_HI
	builder.quad(SHADER, Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3.UP)
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, lo.y, hi.z), Vector3.DOWN)
	builder.quad(SHADER, Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3.BACK)
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3.FORWARD)
	for x: float in [lo.x, hi.x]:
		builder.quad(SHADER, Vector3(x, lo.y, lo.z), Vector3(x, lo.y, hi.z), Vector3(x, hi.y, hi.z), Vector3(x, hi.y, lo.z),
				Vector3(signf(x - at.x), 0, 0))
	return builder


## Returns which part of the rail place a drawn triangle with corners `a`, `b`, `c` of `triangle` is:
## "long" for one of the rail's long faces, "cap" for one of its end caps, "" for the ground or a post.
static func rail_part(triangle: BuilderTriangle, a: Vector3, b: Vector3, c: Vector3) -> String:
	if triangle.call_name != &"quad" or minf(a.y, minf(b.y, c.y)) < RAIL_LO.y:
		return ""
	return "cap" if a.x == b.x and b.x == c.x else "long"


## Returns true when `point` of the rail lies in the open between the posts.
static func rail_open(point: Vector3) -> bool:
	return absf(point.x - RAIL_AT.x) < POST_LO.x


static func _outside() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-100, -10, -100), Vector3(200, 100, 200))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder
