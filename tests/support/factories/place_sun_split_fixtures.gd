## A place for the sun split's own figures (place pipeline story 094): a relief wall facing the sun,
## its ledges each throwing a near shadow down the wall across one row of its vertices, and a far
## wall up the sun whose shadow's edge lies across open ground between them.
## The figures are test fixtures, not shipped knobs.
class_name PlaceSunSplitFixtures
extends RefCounted

const SHADER: StringName = &"spatial_env_baked"
## The sun, in degrees: from +x, so the far wall's shadow edge runs along z.
const SUN_YAW: float = 90.0
const SUN_PITCH: float = 30.0
## Where the place's middle stands, clear of a cell border so no cut crosses it.
const AT: Vector3 = Vector3(32.0, 0.0, 32.0)
## The ground: from the relief wall at `-GROUND_X` to `GROUND_END`, `GROUND_Z` either side.
const GROUND_X: float = 12.0
const GROUND_END: float = 9.0
const GROUND_Z: float = 6.0
## The far wall, up the sun past the ground's end and wider than the ground.
const FAR_LO: Vector3 = Vector3(10.0, -0.5, -12.0)
const FAR_HI: Vector3 = Vector3(10.5, 4.0, 12.0)
## The relief wall: rows of this height up to `WALL_ROWS` of them.
const WALL_ROW: float = 0.4
const WALL_ROWS: int = 10
## The ledges: each `LEDGE_OUT` out of the wall and `LEDGE_HIGH` high, its foot at one of `LEDGE_FEET`,
## so the wall's row of vertices just under it (0.8, 2.0, 3.2 m) lies in its shadow.
const LEDGE_OUT: float = 0.3
const LEDGE_HIGH: float = 0.2
const LEDGE_FEET: Array[float] = [0.9, 2.1, 3.3]
## The fine figures (the shipped light knobs' at story 094) and a place's coarse ones.
const FINE: Dictionary = {"sun_share_edge": 0.5, "sun_share_step": 0.5, "sun_share_least": 0.0625}
const COARSE: Dictionary = {"sun_share_edge": 1.0, "sun_share_step": 0.5, "sun_share_least": 0.25}
## A reach past every ledge's tip along the sun ray and far short of the far wall.
const RELIEF_REACH: float = 0.5


## Returns the light's figures the fixture is baked with: the bury fixtures', the split's the fine ones.
static func knobs() -> PlaceLightKnobs:
	return PlaceBuryFixtures.knobs()


## Returns the unit direction toward the fixture's sun.
static func sun() -> Vector3:
	return PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH)


## Returns a light whose scene is `builder`'s triangles, its sun ray starting `relief_reach` out.
static func light(builder: PlaceBuilder, relief_reach: float = 0.0) -> PlaceLightBake:
	var made: PlaceLightBake = PlaceLightBake.new(sun(), knobs())
	made.sun_relief_reach = relief_reach
	made.set_scene(builder.triangles(), builder.parts())
	return made


## Returns the place: one-sided ground, the relief wall with its ledges, and the far wall.
static func place() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-100, -10, -100), Vector3(300, 100, 300))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	var x: float = AT.x - GROUND_X
	var z0: float = AT.z - GROUND_Z
	var z1: float = AT.z + GROUND_Z
	builder.quad(SHADER, Vector3(x, 0, z0), Vector3(AT.x + GROUND_END, 0, z0), Vector3(AT.x + GROUND_END, 0, z1),
			Vector3(x, 0, z1), Vector3.UP)
	for row: int in WALL_ROWS:
		var y0: float = row * WALL_ROW
		var y1: float = (row + 1) * WALL_ROW
		builder.quad(SHADER, Vector3(x, y0, z0), Vector3(x, y0, z1), Vector3(x, y1, z1), Vector3(x, y1, z0), Vector3.RIGHT)
	for foot: float in LEDGE_FEET:
		builder.box(SHADER, Vector3(x - 0.05, foot, z0), Vector3(x + LEDGE_OUT, foot + LEDGE_HIGH, z1), true, 0.0)
	builder.box(SHADER, AT + FAR_LO, AT + FAR_HI, true, 0.0)
	return builder


## Returns the place welded and cut into cells, ready for the light.
static func mesh_of(builder: PlaceBuilder) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, 64.0)
	return mesh


## Returns which part a drawn triangle with corners `a`, `b`, `c` is: "ground", "relief" (the relief
## wall's own face), "ledge" or "far".
static func part_of(a: Vector3, b: Vector3, c: Vector3) -> String:
	var x: float = AT.x - GROUND_X
	if a.y == 0.0 and b.y == 0.0 and c.y == 0.0:
		return "ground"
	if a.x == x and b.x == x and c.x == x:
		return "relief"
	return "far" if minf(a.x, minf(b.x, c.x)) > AT.x else "ledge"


## Returns the x between which the far wall's soft shadow edge lies on the ground: where the highest
## and the lowest sun ray of the spread, from a sample `ray_lift` up, graze the far wall's top.
static func far_edge_band() -> Vector2:
	var lit: PlaceLightKnobs = knobs()
	var drop: float = FAR_HI.y - lit.ray_lift
	var near: float = AT.x + FAR_LO.x - drop / tan(deg_to_rad(SUN_PITCH - lit.sun_spread_degrees))
	var far: float = AT.x + FAR_LO.x - drop / tan(deg_to_rad(SUN_PITCH + lit.sun_spread_degrees))
	return Vector2(near, far)


## Returns a point of the relief wall's face in a ledge's near shadow, on the row of vertices under
## the first ledge.
static func relief_shadow_point() -> Vector3:
	return Vector3(AT.x - GROUND_X, 2.0 * WALL_ROW, AT.z)


## Returns a point of the ground deep in the far wall's shadow.
static func far_shadow_point() -> Vector3:
	return Vector3(AT.x + 7.0, 0.0, AT.z)


## Returns a layout of a bare root with the knobs `own` (name to value, each between 0 and 100).
static func layout(own: Dictionary) -> PlaceLayout:
	var root: Node3D = (load(PlaceLayout.ROOT_SCRIPT_PATH) as GDScript).new() as Node3D
	var rows: Array[PlaceKnob] = []
	for knob_name: Variant in own:
		var knob: PlaceKnob = PlaceKnob.new()
		knob.name = StringName(str(knob_name))
		knob.value = float(own[knob_name])
		knob.min_value = 0.0
		knob.max_value = 100.0
		rows.append(knob)
	root.set(&"knobs", rows)
	var read: PlaceLayout = PlaceLayout.from_root(root, "a test's root")
	root.free()
	return read
