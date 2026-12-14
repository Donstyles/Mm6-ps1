## Place pipeline story 010: every vertex's haze colour is `HazeFade.colour_at()` there, the
## triangles near an opening are cut for the fade, no edge beside or above an opening within its
## fade is longer than `haze_fade_edge`, ADR-0002 Criterion 21 (d) holds on the bake's triangles,
## two rooms whose colours differ by over 166 in 255 warn naming the opening, and a travelling
## part carries 0 (ADR-0001 Decisions 6 step 6 and 8, and 13; ADR-0002 Decision 7).
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const BAKE_SCRIPT: String = "res://tools/place/bake/place_bake.gd"
const CELL: float = 64.0
## The render data's start values (`render_knobs.json`): depth, side reach, longest edge.
const BLEND: float = 4.0
const SIDE: float = 1.0
const EDGE: float = 0.25
## ADR-0002 Criterion 21's own figures: depth and side reach 4 m, edges of 0.7 m.
const WIDE_SIDE: float = 4.0
const WIDE_EDGE: float = 0.7
## The dark hall's own haze colour; the open air takes the place's (`PlaceBuilderFixtures.PLACE_HAZE`).
const HALL_HAZE: Color = Color(0.05, 0.05, 0.06, 1.0)
## Criterion 21's tolerances, in 255ths: 2 on a fade, 4 past the bend of two overlapping fades.
const MISS: float = 2.0 / 255.0
const MISS_OVERLAP: float = 4.0 / 255.0
## Slack on lengths and positions, for float32 corners.
const SLACK: float = 1e-4


# --- the formula --------------------------------------------------------------------------------

func test_the_formula_fades_linearly_straight_behind_a_door_and_not_past_its_reach() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var rooms: Array[RoomInfo] = builder.rooms()
	var openings: Array[OpeningInfo] = builder.openings()
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE

	var at_door: Color = HazeFade.colour_at(Vector3(0, 0, 0), 0, rooms, openings, BLEND, SIDE, place)
	var one_in: Color = HazeFade.colour_at(Vector3(0, 0, -1), 0, rooms, openings, BLEND, SIDE, place)
	var deep: Color = HazeFade.colour_at(Vector3(0, 0, -5), 0, rooms, openings, BLEND, SIDE, place)
	var behind: Color = HazeFade.colour_at(Vector3(0, 0, 0.5), 0, rooms, openings, BLEND, SIDE, place)
	var outside: Color = HazeFade.colour_at(Vector3(0, 0, 2), 1, rooms, openings, BLEND, SIDE, place)
	var beside: Color = HazeFade.colour_at(Vector3(1.0, 0, -1), 0, rooms, openings, BLEND, SIDE, place)

	_same(at_door, place, "at the opening's plane the hall takes the day colour")
	_same(one_in, HALL_HAZE.lerp(place, 0.75), "1 m in of a 4 m fade: three quarters day")
	_same(deep, HALL_HAZE, "past haze_blend: the hall's own colour")
	_same(behind, HALL_HAZE, "a hall point behind the opening's plane (d < 0) takes w 0")
	_same(outside, place, "the lighter room keeps its own colour")
	_same(beside, HALL_HAZE.lerp(place, 0.75 * 0.5), "0.5 m beside the frame, 1 m in: 0.75 x 0.5")


func test_two_openings_sum_their_weights_and_divide_by_the_sum_past_1() -> void:
	var builder: PlaceBuilder = _hall([-1.0, 1.0], false)
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE
	var w: float = (1.0 - 0.3 / BLEND) * (1.0 - 0.5 / WIDE_SIDE)

	var between: Color = HazeFade.colour_at(Vector3(0, 0, -0.3), 0, builder.rooms(), builder.openings(),
			BLEND, WIDE_SIDE, place)

	assert_true(2.0 * w > 1.0, "the point is past the bend: sum of w %.3f" % (2.0 * w))
	_same(between, HALL_HAZE + (place - HALL_HAZE) * (2.0 * w) / (2.0 * w), "sum over 1: the day colour")


func test_rooms_of_one_colour_and_a_point_in_no_room_take_their_colour_unfaded() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE

	var nowhere: Color = HazeFade.colour_at(Vector3(0, 0, -1), -1, builder.rooms(), builder.openings(),
			BLEND, SIDE, place)
	var same: Color = HazeFade.colour_at(Vector3(0, 0, -1), 0, builder.rooms(), builder.openings(), BLEND,
			SIDE, HALL_HAZE)

	_same(nowhere, place, "no room: the place's colour")
	_same(same, HALL_HAZE, "equal colours on both sides: no fade")


# --- criterion 1: every vertex ------------------------------------------------------------------

func test_every_corner_carries_haze_fade_colour_at_its_vertex_for_its_triangles_room() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var mesh: BakeMesh = _baked(builder, SIDE, EDGE)
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE

	assert_eq(mesh.corner_haze.size(), mesh.corners.size(), "one haze colour a corner")
	var faded: int = 0
	for i: int in mesh.corners.size():
		var room: int = builder.triangles()[mesh.sources[i / 3]].room
		var want: Color = HazeFade.colour_at(mesh.positions[mesh.corners[i]], room, builder.rooms(),
				builder.openings(), BLEND, SIDE, place)
		if mesh.corner_haze[i] != want:
			fail("corner %d at %s: %s, HazeFade gives %s" % [i, mesh.positions[mesh.corners[i]], mesh.corner_haze[i], want])
			return
		if room == 0 and want != HALL_HAZE:
			faded += 1
	assert_true(faded > 20, "hall corners in the fade: %d" % faded)


# --- criterion 2: the cuts and the edges --------------------------------------------------------

func test_no_edge_beside_or_above_the_door_within_its_fade_is_longer_than_haze_fade_edge() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var area_before: float = _area(_cut(builder))
	var mesh: BakeMesh = _baked(builder, SIDE, EDGE)

	var longest: float = 0.0
	var beside: int = 0
	for t: int in mesh.triangle_count():
		if builder.triangles()[mesh.sources[t]].room != 0 or not _beside_or_above(mesh.middle(t), SIDE):
			continue
		beside += 1
		for k: int in 3:
			longest = maxf(longest, mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)))
	assert_true(beside > 50, "hall triangles beside or above the door within the fade: %d" % beside)
	assert_le(longest, EDGE + SLACK, "the longest edge beside or above the door")
	assert_almost_eq(_area(mesh), area_before, 1e-3, "the cuts keep the area")
	assert_true(mesh.haze_vertices > 0, "the cuts' vertices are counted for the report")


func test_straight_behind_the_door_the_fade_planes_alone_make_the_fill_exact() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var mesh: BakeMesh = _baked(builder, SIDE, EDGE)
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE

	for depth: float in [0.25, 1.0, 2.0, 3.5]:
		var p: Vector3 = Vector3(0.2, 0, -depth)
		var want: Color = HazeFade.colour_at(p, 0, builder.rooms(), builder.openings(), BLEND, SIDE, place)
		_near(_filled(mesh, builder, p, Vector3.UP), want, 1e-5, "floor %s m straight behind the door" % depth)


func test_criterion_21_d_the_fill_on_cut_triangles_matches_within_2_and_4_in_255() -> void:
	var builder: PlaceBuilder = _hall([0.0], false)
	var mesh: BakeMesh = _baked(builder, WIDE_SIDE, WIDE_EDGE)
	var place: Color = PlaceBuilderFixtures.PLACE_HAZE

	for x: float in [0.5, 1.5, 3.0]:
		for depth: float in [0.5, 1.5, 3.0]:
			var p: Vector3 = Vector3(0.5 + x, 0, -depth)
			var want: Color = HazeFade.colour_at(p, 0, builder.rooms(), builder.openings(), BLEND, WIDE_SIDE, place)
			_near(_filled(mesh, builder, p, Vector3.UP), want, MISS, "floor %s m beside, %s m in" % [x, depth])
	var corner: Vector3 = Vector3(1.5, 3.0, 0.0)
	var corner_want: Color = HazeFade.colour_at(corner, 0, builder.rooms(), builder.openings(), BLEND, WIDE_SIDE, place)
	_near(_filled(mesh, builder, corner, Vector3.FORWARD), corner_want, MISS, "the wall corner x = y = 1 m")

	var two: PlaceBuilder = _hall([-1.0, 1.0], false)
	var two_mesh: BakeMesh = _baked(two, WIDE_SIDE, WIDE_EDGE)
	var bend: Vector3 = Vector3(0.0, 0, -0.3)
	var bend_want: Color = HazeFade.colour_at(bend, 0, two.rooms(), two.openings(), BLEND, WIDE_SIDE, place)
	_near(_filled(two_mesh, two, bend, Vector3.UP), bend_want, MISS_OVERLAP, "two doors' reaches, past the bend")


# --- criterion 3: the warning -------------------------------------------------------------------

func test_two_rooms_170_apart_in_a_channel_warn_naming_the_opening() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"cellar", [AABB(Vector3(-4, 0, -8), Vector3(8, 4, 8))] as Array[AABB], Color(0.1, 0.1, 0.1, 1))
	builder.room(&"vault", [AABB(Vector3(-4, 0, 0), Vector3(8, 4, 8))] as Array[AABB],
			Color(0.1 + 170.0 / 255.0, 0.1, 0.1, 1))
	builder.room(&"cell", [AABB(Vector3(-4, 0, 8), Vector3(8, 4, 8))] as Array[AABB],
			Color(0.1 + 160.0 / 255.0, 0.1, 0.1, 1))
	builder.opening(&"cellar", &"vault", PlaceBuilderFixtures.opening_rect(Vector3(0, 1, 0)))
	builder.opening(&"cell", &"cellar", PlaceBuilderFixtures.opening_rect(Vector3(0, 1, 8)))

	var lines: PackedStringArray = _haze(builder, SIDE, EDGE).warnings()

	assert_eq(lines.size(), 1, "one opening over 166: %s" % lines)
	_has(lines, ["opening #1", "'cellar'", "'vault'", "170", "red", "166"])


# --- criterion 4: a travelling part -------------------------------------------------------------

func test_a_part_that_travels_carries_0_in_its_haze_colour_and_is_not_cut() -> void:
	var builder: PlaceBuilder = _hall([0.0], true)
	var before: int = _part_triangles(_cut(builder), builder)
	var mesh: BakeMesh = _baked(builder, SIDE, EDGE)

	var cage: int = 0
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = builder.triangles()[mesh.sources[t]]
		if tri.part < 0:
			continue
		cage += 1
		for k: int in 3:
			assert_eq(mesh.corner_haze[t * 3 + k], Color(0, 0, 0, 0), "a travelling part's corner")
	assert_true(before > 0, "the cage is built: %d triangles" % before)
	assert_eq(cage, before, "the cage's triangles, uncut though it stands in the fade")


# --- the bake's steps ---------------------------------------------------------------------------

func test_the_bake_runs_the_haze_cuts_and_the_haze_colour_in_decision_6_order() -> void:
	# The bake is loaded by path, not named by class: naming `PlaceBake` here leaks its scripts at
	# exit when this suite follows the cell writer's (tests/README.md, the `PlaceBake.steps()` trap).
	var bake: Object = load(BAKE_SCRIPT)
	var names: Array[StringName] = []
	for step: Object in bake.call("steps"):
		names.append(step.call("step_name"))

	assert_eq(bake.call("check_order", bake.call("steps")), PackedStringArray(), "no order fault")
	assert_true(names.has(&"haze_cuts") and names.has(&"haze_colour"), "both haze steps run: %s" % [names])
	assert_true(names.find(&"haze_cuts") < names.find(&"sun_split_other"), "step 6 before step 7")


# --- helpers ------------------------------------------------------------------------------------

## A dark hall (room 0) x -6 to 6, z -8 to 0, 4 m high, whose wall on z = 0 faces into it with a
## door 1 m by 2 m centred at each x of `doors`, onto the open air (room 1) and its floor; a lift
## cage that travels hanging 0.05 m over the floor 0.5 m in when `with_cage` (sharing no edge with
## the floor, so only a cut aimed at it could split it).
func _hall(doors: Array[float], with_cage: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(-6, 0, -8), Vector3(12, 4, 8))] as Array[AABB], HALL_HAZE)
	builder.room(&"outside", [AABB(Vector3(-10, -1, 0), Vector3(20, 10, 10))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	for x: float in doors:
		var rect: OpeningRect = PlaceBuilderFixtures.opening_rect(Vector3(x, 1, 0))
		rect.normal = Vector3(0, 0, -1)
		builder.opening(&"hall", &"outside", rect)
	builder.ground(&"stone")
	builder.room(&"hall")
	builder.quad(SHADER, Vector3(-6, 0, -8), Vector3(6, 0, -8), Vector3(6, 0, 0), Vector3(-6, 0, 0), Vector3.UP)
	var from: float = -6.0
	for x: float in doors:
		_wall_piece(builder, from, x - 0.5, 0.0, 4.0)
		_wall_piece(builder, x - 0.5, x + 0.5, 2.0, 4.0)
		from = x + 0.5
	_wall_piece(builder, from, 6.0, 0.0, 4.0)
	if with_cage:
		builder.part("test/lift/cage", &"lift", false, true)
		builder.box(SHADER, Vector3(-0.4, 0.05, -1.3), Vector3(0.4, 2, -0.5), true, 0.0)
		builder.end_part()
	builder.room(&"outside")
	builder.quad(SHADER, Vector3(-6, 0, 0), Vector3(6, 0, 0), Vector3(6, 0, 6), Vector3(-6, 0, 6), Vector3.UP)
	return builder


func _wall_piece(builder: PlaceBuilder, x0: float, x1: float, y0: float, y1: float) -> void:
	builder.quad(SHADER, Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x0, y1, 0),
			Vector3.FORWARD)


func _haze(builder: PlaceBuilder, side: float, edge: float) -> PlaceHazeBake:
	return PlaceHazeBake.new(builder.rooms(), builder.openings(), builder.parts(),
			PlaceBuilderFixtures.PLACE_HAZE, BLEND, side, edge)


func _cut(builder: PlaceBuilder) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, CELL)
	return mesh


## Welded, cut at cells, cut for the haze and coloured.
func _baked(builder: PlaceBuilder, side: float, edge: float) -> BakeMesh:
	var mesh: BakeMesh = _cut(builder)
	var haze: PlaceHazeBake = _haze(builder, side, edge)
	assert_true(haze.cut(mesh, builder.triangles()) >= 0, "the haze cuts end within their rounds")
	haze.colour(mesh, builder.triangles())
	return mesh


## True for a point of the hall (door at x 0) within the fade's reach and beside or above the door.
func _beside_or_above(p: Vector3, side: float) -> bool:
	var d: float = -p.z
	var x: float = absf(p.x) - 0.5
	var y: float = absf(p.y - 1.0) - 1.0
	return d >= 0.0 and d < BLEND and x < side and y < side and (x > 0.0 or y > 0.0)


## The haze colour the hall's triangles' straight fill gives at `p`, on a face looking `facing`.
func _filled(mesh: BakeMesh, builder: PlaceBuilder, p: Vector3, facing: Vector3) -> Color:
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = builder.triangles()[mesh.sources[t]]
		if tri.room != 0 or tri.part >= 0 or tri.facing().dot(facing) < 0.99:
			continue
		var a: Vector3 = mesh.corner(t, 0)
		var b: Vector3 = mesh.corner(t, 1)
		var c: Vector3 = mesh.corner(t, 2)
		if absf((p - a).dot(tri.facing())) > SLACK:
			continue
		var w: Vector3 = Geometry3D.get_triangle_barycentric_coords(p, a, b, c)
		if w.x < -SLACK or w.y < -SLACK or w.z < -SLACK:
			continue
		return mesh.corner_haze[t * 3] * w.x + mesh.corner_haze[t * 3 + 1] * w.y + mesh.corner_haze[t * 3 + 2] * w.z
	fail("no hall triangle facing %s holds %s" % [facing, p])
	return Color(0, 0, 0, 0)


func _part_triangles(mesh: BakeMesh, builder: PlaceBuilder) -> int:
	var count: int = 0
	for t: int in mesh.triangle_count():
		if builder.triangles()[mesh.sources[t]].part >= 0:
			count += 1
	return count


func _area(mesh: BakeMesh) -> float:
	var total: float = 0.0
	for t: int in mesh.triangle_count():
		total += 0.5 * (mesh.corner(t, 1) - mesh.corner(t, 0)).cross(mesh.corner(t, 2) - mesh.corner(t, 0)).length()
	return total


func _same(actual: Color, expected: Color, message: String) -> void:
	_near(actual, expected, 1e-5, message)


func _near(actual: Color, expected: Color, tolerance: float, message: String) -> void:
	var worst: float = maxf(absf(actual.r - expected.r), maxf(absf(actual.g - expected.g), absf(actual.b - expected.b)))
	assert_true(worst <= tolerance, "%s: %s against %s, off by %.5f (tolerance %.5f)" % [message, actual, expected, worst, tolerance])


func _has(lines: PackedStringArray, parts: Array[String]) -> void:
	for line: String in lines:
		var all: bool = true
		for part: String in parts:
			all = all and line.contains(part)
		if all:
			return
	fail("no line holds all of %s in %s" % [parts, lines])
