## Place pipeline story 008: sun and sky light and the share of sun `s` are baked at every vertex
## over the whole place, with rays that reach across cells; edges of walkable ground across which
## `s` changes are split to `sun_share_edge`; the light at a cell border is the same on both sides
## and as baked in one piece; and `shadow_keep` and `shade_light` come from open ground (ADR-0001
## Decision 6, steps 4, 5 and 7, "Two tones from the bake"; ADR-0002 asks 1, 2, 6 and 12).
extends "res://tests/support/test_case.gd"

const CELL: float = 64.0
## A cell so large the whole test place is one piece.
const ONE_PIECE: float = 1024.0
## The sun's yaw and pitch, in degrees: from low in the west (-x), so a wall's shadow falls east.
const SUN_YAW: float = 270.0
const SUN_PITCH: float = 40.0
## The shading wall: x 40 to 44, 40 m high, z -20 to 20 (cell 0 of a 64 m grid).
const WALL_LO: Vector3 = Vector3(40, 0, -20)
const WALL_HI: Vector3 = Vector3(44, 40, 20)
## The floor: x 30 to 130, z -10 to 10, crossing the border x = 64.
const FLOOR_X: Vector2 = Vector2(30, 130)
const FLOOR_Z: Vector2 = Vector2(-10, 10)
const SHADER: StringName = &"spatial_env_baked"


# --- the sun's direction ------------------------------------------------------------------------

func test_the_sun_direction_comes_from_yaw_and_pitch_and_is_unit() -> void:
	var west: Vector3 = PlaceLightBake.sun_direction(270.0, 40.0)
	var overhead: Vector3 = PlaceLightBake.sun_direction(0.0, 90.0)
	var north: Vector3 = PlaceLightBake.sun_direction(0.0, 0.0)

	assert_almost_eq(west.length(), 1.0, 1e-6, "unit")
	assert_almost_eq(west.x, -cos(deg_to_rad(40.0)), 1e-6, "yaw 270: toward -x")
	assert_almost_eq(west.y, sin(deg_to_rad(40.0)), 1e-6, "pitch 40 up")
	assert_almost_eq(west.z, 0.0, 1e-6, "no z at yaw 270")
	assert_almost_eq(overhead.y, 1.0, 1e-6, "pitch 90: straight up")
	assert_almost_eq(north.z, -1.0, 1e-6, "yaw 0, pitch 0: toward -z")


# --- the ray scene ------------------------------------------------------------------------------

func test_a_triangle_mesh_ray_hits_a_face_from_the_front_and_from_the_back() -> void:
	# Story 008 ruling 3: rays are cast against `TriangleMesh`, probed on 4.7.2 to hit both faces.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3.UP)
	var light: PlaceLightBake = _light(builder, _knobs())

	assert_true(light.hits(Vector3(0, 1, 0), Vector3(0, -1, 0)), "down onto the front face")
	assert_true(light.hits(Vector3(0, -1, 0), Vector3(0, 1, 0)), "up onto the back face")
	assert_false(light.hits(Vector3(3, 1, 0), Vector3(3, -1, 0)), "beside it: no hit")


# --- light over the whole place -----------------------------------------------------------------

func test_a_wall_in_one_cell_shades_ground_20_m_away_in_the_next_and_open_ground_takes_s_1() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())

	light.bake(mesh, builder.triangles())

	var shaded: PackedFloat32Array = _floor_shares(mesh, builder, Vector2(64, 70))
	var open: PackedFloat32Array = _floor_shares(mesh, builder, Vector2(110, 130))
	assert_true(shaded.size() > 10, "floor vertices 64 to 70 m, in cell 1: %d" % shaded.size())
	assert_true(open.size() > 10, "floor vertices 110 to 130 m: %d" % open.size())
	for s: float in shaded:
		assert_eq(s, 0.0, "ground 20 m past the wall, across the border, has s 0")
	for s: float in open:
		assert_eq(s, 1.0, "open ground has s 1")
	assert_true(light.samples > 0, "light samples counted for the report")


func test_with_a_10_m_ray_the_same_ground_is_lit_so_the_ray_length_is_the_figure() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	knobs.light_ray_length = 10.0
	var light: PlaceLightBake = _light(builder, knobs)

	light.bake(mesh, builder.triangles())

	for s: float in _floor_shares(mesh, builder, Vector2(64, 70)):
		assert_eq(s, 1.0, "the wall is about 26 m along the ray, past a 10 m ray")


func test_a_mover_part_is_left_out_of_the_rays_that_light_everything_else() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, false)
	builder.part("test/lift/wall", &"lift")
	_wall(builder)
	builder.end_part()
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())

	light.bake(mesh, builder.triangles())

	for s: float in _floor_shares(mesh, builder, Vector2(64, 70)):
		assert_eq(s, 1.0, "a mover's wall casts no baked shadow")


# --- split where s changes ----------------------------------------------------------------------

func test_where_s_changes_on_walkable_ground_no_edge_across_it_is_longer_than_sun_share_edge() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())
	light.bake(mesh, builder.triangles())
	var before: float = PlaceSunSplit.longest_change_edge(mesh, builder.triangles(), PlaceSunSplit.WALKABLE)
	var area_before: float = _area(mesh)

	var added: int = PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, true)

	var after: float = PlaceSunSplit.longest_change_edge(mesh, builder.triangles(), PlaceSunSplit.WALKABLE)
	assert_true(before > 0.5, "before: a 2 m tile's edge across the change (%s)" % before)
	assert_true(added > 0, "vertices were added")
	assert_le(after, 0.5 + 1e-6, "after: no walkable edge across a change is over 0.5 m")
	assert_almost_eq(_area(mesh), area_before, 1e-2, "no area lost or gained")
	assert_eq(mesh.corner_share.size(), mesh.corners.size(), "every corner has its s")
	assert_eq(_open_edges_inside(mesh, builder), 0, "no vertex left on another triangle's edge")


func test_splitting_the_other_grounded_edges_leaves_none_across_a_change_over_the_edge() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())
	light.bake(mesh, builder.triangles())
	PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, true)

	PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, false)

	assert_le(PlaceSunSplit.longest_change_edge(mesh, builder.triangles(), PlaceSunSplit.ANY), 0.5 + 1e-6,
			"no grounded edge across a change is over 0.5 m")


# --- no step at a cell border -------------------------------------------------------------------

func test_light_at_every_border_vertex_is_the_same_on_both_sides_and_as_baked_in_one_piece() -> void:
	var builder: PlaceBuilder = _shaded_place(3.0, true)
	var two: BakeMesh = _cut(builder, CELL)
	var one: BakeMesh = _cut(builder, ONE_PIECE)
	_light(builder, _knobs()).bake(two, builder.triangles())
	_light(builder, _knobs()).bake(one, builder.triangles())

	var sides: Dictionary[int, Array] = {}
	for t: int in two.triangle_count():
		var side: int = 0 if two.middle(t).x < CELL else 1
		for k: int in 3:
			var v: int = two.corners[t * 3 + k]
			if two.positions[v].x == CELL and builder.triangles()[two.sources[t]].facing().y > 0.9:
				if not sides.has(v):
					sides[v] = [[], []]
				(sides[v][side] as Array).append(two.corner_light(t * 3 + k))
	var both: int = 0
	for v: int in sides:
		var left: Array = sides[v][0]
		var right: Array = sides[v][1]
		if left.is_empty() or right.is_empty():
			continue
		both += 1
		for c: Color in left + right:
			assert_eq(c, left[0], "border vertex %s: one light on both sides" % two.positions[v])
	assert_true(both > 5, "floor vertices on x = 64 with triangles on both sides: %d" % both)

	var in_one: Dictionary[Vector3, Color] = {}
	for i: int in one.corners.size():
		if builder.triangles()[one.sources[i / 3]].facing().y > 0.9:
			in_one[one.positions[one.corners[i]]] = one.corner_light(i)
	var compared: int = 0
	for i: int in two.corners.size():
		var p: Vector3 = two.positions[two.corners[i]]
		if in_one.has(p) and builder.triangles()[two.sources[i / 3]].facing().y > 0.9:
			compared += 1
			var a: Color = two.corner_light(i)
			var b: Color = in_one[p]
			assert_true(absf(a.r - b.r) < 1e-5 and absf(a.g - b.g) < 1e-5 and absf(a.b - b.b) < 1e-5,
					"%s: %s as two cells, %s as one piece" % [p, a, b])
	assert_true(compared > 100, "floor corners compared: %d" % compared)


# --- the two tones ------------------------------------------------------------------------------

func test_open_ground_in_full_sun_gives_shadow_keep_rounded_up_never_darker_and_within_0_02() -> void:
	var builder: PlaceBuilder = _open_floor(true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var sun_up: float = _sun().y
	var sky: Color = knobs.sky_colour()
	var sun: Color = knobs.sun_colour()
	var ratios: Array[float] = [sky.r / (sky.r + sun.r * sun_up), sky.g / (sky.g + sun.g * sun_up),
			sky.b / (sky.b + sun.b * sun_up)]
	var keep: Array[float] = [tones.shadow_keep.r, tones.shadow_keep.g, tones.shadow_keep.b]
	for c: int in 3:
		assert_almost_eq(keep[c], ceilf(ratios[c] * 255.0) / 255.0, 1e-6, "channel %d: ratio rounded up to 1/255" % c)
		assert_ge(keep[c], ratios[c], "a mover's full shadow is never darker than the baked shadow")
		assert_le(keep[c] - ratios[c], 0.02, "and within 0.02 of it")
	assert_true(tones.open_samples > 0, "open ground counted")
	assert_le(tones.spread, 0.02, "flat open ground: no spread to speak of")
	assert_eq(tones.warnings, PackedStringArray(), "no warning")


func test_a_spread_of_the_ratio_over_0_02_on_open_ground_warns() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	assert_true(tones.spread > 0.02, "ground near the tall wall sees less sky: spread %s" % tones.spread)
	_has(tones.warnings, ["spread", "0.02"])


func test_shade_light_is_the_median_light_of_open_ground_with_s_0() -> void:
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var reds: Array[float] = []
	for i: int in mesh.corners.size():
		var tri: BuilderTriangle = builder.triangles()[mesh.sources[i / 3]]
		if tri.facing().y >= 0.9 and mesh.corner_share[i] == 0.0:
			reds.append(mesh.corner_light(i).r)
	reds.sort()
	assert_true(reds.size() > 10, "open ground in shade: %d corners" % reds.size())
	assert_eq(tones.shade_samples, reds.size(), "every such corner counted")
	assert_almost_eq(tones.shade_light.r, reds[(reds.size() - 1) / 2], 1e-6, "the median, lower middle on a tie")


func test_a_place_with_no_open_ground_takes_the_defaults_and_the_report_says_so() -> void:
	var builder: PlaceBuilder = _open_floor(false)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var grey: float = knobs.shadow_keep_default
	assert_eq(tones.shadow_keep, Color(grey, grey, grey, 1.0), "shadow_keep takes the default")
	var shade: float = knobs.shade_light_default
	assert_eq(tones.shade_light, Color(shade, shade, shade, 1.0), "shade_light takes the default")
	_has(tones.lines, ["no open ground", "shadow_keep", "default"])
	_has(tones.lines, ["no open ground", "shade_light", "default"])


# --- the bounce (story 018) ----------------------------------------------------------------------

func test_a_wall_turned_from_the_sun_takes_the_grounds_bounce_and_open_ground_is_unchanged() -> void:
	# A 2 m block, 4 m high, on a 40 by 40 m floor; the western sun leaves its east face in shade.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -25), Vector3(50, 30, 50))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.box(SHADER, Vector3(20, 0, -4), Vector3(22, 4, 4), true, 0.0)
	for i: int in 20:
		for k: int in 20:
			var x: float = i * 2.0
			var z: float = -20.0 + k * 2.0
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + 2, 0, z), Vector3(x + 2, 0, z + 2), Vector3(x, 0, z + 2),
					Vector3.UP)
	var without: BakeMesh = _cut(builder, CELL)
	var with_bounce: BakeMesh = _cut(builder, CELL)
	var row: Dictionary = _knobs_row()
	row["bounce_albedo"] = 0.3
	var bounce: PlaceLightBake = _light(builder, PlaceLightKnobs.from_dict(row, PackedStringArray()))

	_light(builder, _knobs()).bake(without, builder.triangles())
	bounce.bake(with_bounce, builder.triangles())

	var wall_corners: int = 0
	var floor_corners: int = 0
	var least_gain: float = INF
	for i: int in without.corners.size():
		var tri: BuilderTriangle = builder.triangles()[without.sources[i / 3]]
		var p: Vector3 = without.positions[without.corners[i]]
		if tri.facing().is_equal_approx(Vector3.RIGHT) and p.y > 0.25:
			wall_corners += 1
			least_gain = minf(least_gain, with_bounce.corner_sky[i].g - without.corner_sky[i].g)
			assert_eq(with_bounce.corner_share[i], 0.0, "the block's east face is turned from the western sun")
		elif tri.facing().is_equal_approx(Vector3.UP) and p.x <= 10.0:
			floor_corners += 1
			assert_eq(with_bounce.corner_sky[i], without.corner_sky[i], "open ground facing up has no ray below the horizon")
	assert_true(wall_corners > 0 and floor_corners > 0, "wall corners %d, floor corners %d" % [wall_corners, floor_corners])
	# A vertical face sends about half its rays below the horizon, and the floor stops them.
	assert_true(least_gain >= bounce.bounce_light().g * 0.3,
			"every corner of the turned face gains at least 0.3 of the bounce: least gain %.4f, bounce %.4f"
			% [least_gain, bounce.bounce_light().g])


func test_ground_run_in_under_a_closed_block_takes_its_open_neighbours_light_never_black() -> void:
	# Story 018 rework: paving run in under a wall sampled black inside it, and the triangles that
	# cross the wall's foot drew that black out into the seen paving as a row of dark ticks.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -25), Vector3(50, 30, 50))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.box(SHADER, Vector3(10.5, -0.5, -3.5), Vector3(12.5, 3, 3.5), true, 0.0)
	for i: int in 20:
		for k: int in 10:
			var x: float = i * 1.0
			var z: float = -5.0 + k * 1.0
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + 1, 0, z), Vector3(x + 1, 0, z + 1), Vector3(x, 0, z + 1),
					Vector3.UP)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())

	light.bake(mesh, builder.triangles())

	var under: int = 0
	for i: int in mesh.corners.size():
		var p: Vector3 = mesh.positions[mesh.corners[i]]
		if builder.triangles()[mesh.sources[i / 3]].facing().y < 0.9 or p.y != 0.0:
			continue
		if p.x > 10.6 and p.x < 12.4 and absf(p.z) < 3.0:
			under += 1
			assert_true(mesh.corner_sky[i].g > 0.0, "the ground under the block at %s is not black" % p)
	assert_true(under > 0, "ground corners under the block: %d" % under)
	assert_true(light.buried_corners > 0 and light.filled_corners > 0,
			"buried %d, filled %d" % [light.buried_corners, light.filled_corners])
	assert_true(light.is_buried(Vector3(11.5, 0.06, 0)), "inside the block is buried")
	assert_false(light.is_buried(Vector3(5, 0.06, 0)), "open ground is not")


# --- the figures --------------------------------------------------------------------------------

func test_the_shipped_light_knobs_read_and_a_bad_one_fails_by_name() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var shipped: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	assert_not_null(shipped, "the shipped file reads: %s" % problems)
	if shipped != null:
		assert_eq(shipped.light_ray_length, 90.0, "rays reach 90 m (ADR-0001 Decision 6)")
		assert_eq(shipped.sun_share_edge, 0.5, "sun_share_edge 0.5 m to start")
		assert_eq(shipped.room_box_slack, 0.5, "room_box_slack 0.5 m to start")

	var row: Dictionary = _knobs_row()
	row["sun_rays"] = 2.5
	var bad: PackedStringArray = PackedStringArray()
	assert_null(PlaceLightKnobs.from_dict(row, bad), "half a ray is refused")
	_has(bad, ["sun_rays"])


# --- helpers ------------------------------------------------------------------------------------

func _sun() -> Vector3:
	return PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH)


func _knobs_row() -> Dictionary:
	return {"light_ray_length": 90.0, "ray_lift": 0.06, "sun_rays": 10, "sun_spread_degrees": 5.0,
			"sky_rays": 20, "smooth_degrees": 50.0, "sky_red": 0.30, "sky_green": 0.33, "sky_blue": 0.38,
			"bounce_albedo": 0.0, "sun_red": 0.80, "sun_green": 0.76, "sun_blue": 0.66, "sun_share_edge": 0.5,
			"shadow_spread_warn": 0.02, "shadow_keep_default": 0.32, "shade_light_default": 0.3,
			"room_box_slack": 0.5, "room_nudge": 0.05}


func _knobs() -> PlaceLightKnobs:
	return PlaceLightKnobs.from_dict(_knobs_row(), PackedStringArray())


func _light(builder: PlaceBuilder, knobs: PlaceLightKnobs) -> PlaceLightBake:
	var light: PlaceLightBake = PlaceLightBake.new(_sun(), knobs)
	light.set_scene(builder.triangles(), builder.parts())
	return light


func _cut(builder: PlaceBuilder, cell_size: float) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, cell_size)
	return mesh


## The open air over the floor, the floor in `tile` m squares, and the wall when `with_wall`.
func _shaded_place(tile: float, with_wall: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(0, -5, -30), Vector3(140, 60, 60))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	if with_wall:
		_wall(builder)
	var x: float = FLOOR_X.x
	while x < FLOOR_X.y - 1e-6:
		var x1: float = minf(x + tile, FLOOR_X.y)
		var z: float = FLOOR_Z.x
		while z < FLOOR_Z.y - 1e-6:
			var z1: float = minf(z + tile, FLOOR_Z.y)
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x1, 0, z), Vector3(x1, 0, z1), Vector3(x, 0, z1),
					Vector3.UP)
			z = z1
		x = x1
	return builder


func _wall(builder: PlaceBuilder) -> void:
	var lo: Vector3 = WALL_LO
	var hi: Vector3 = WALL_HI
	builder.quad(SHADER, Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(hi.x, hi.y, lo.z), Vector3.RIGHT)
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z),
			Vector3(lo.x, hi.y, lo.z), Vector3.LEFT)
	builder.quad(SHADER, Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(lo.x, hi.y, hi.z), Vector3.BACK)
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z),
			Vector3(lo.x, hi.y, lo.z), Vector3.FORWARD)
	builder.quad(SHADER, Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(lo.x, hi.y, hi.z), Vector3.UP)


## A flat 20 by 20 m floor in 2 m squares under one room, the open air when `open_air`.
func _open_floor(open_air: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"floor_room", [AABB(Vector3(-1, -1, -1), Vector3(22, 10, 22))] as Array[AABB],
			Color(0, 0, 0, 0), open_air)
	builder.ground(&"stone")
	for i: int in 10:
		for k: int in 10:
			var x: float = i * 2.0
			var z: float = k * 2.0
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + 2, 0, z), Vector3(x + 2, 0, z + 2),
					Vector3(x, 0, z + 2), Vector3.UP)
	return builder


## The `s` of every floor corner with x in `span` and |z| under 5 m.
func _floor_shares(mesh: BakeMesh, builder: PlaceBuilder, span: Vector2) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	for i: int in mesh.corners.size():
		var p: Vector3 = mesh.positions[mesh.corners[i]]
		if builder.triangles()[mesh.sources[i / 3]].facing().y < 0.9:
			continue
		if p.y == 0.0 and p.x >= span.x and p.x <= span.y and absf(p.z) < 5.0:
			out.append(mesh.corner_share[i])
	return out


func _area(mesh: BakeMesh) -> float:
	var total: float = 0.0
	for t: int in mesh.triangle_count():
		total += 0.5 * (mesh.corner(t, 1) - mesh.corner(t, 0)).cross(mesh.corner(t, 2) - mesh.corner(t, 0)).length()
	return total


## Floor vertices lying strictly inside another floor triangle's edge (a T-junction).
func _open_edges_inside(mesh: BakeMesh, builder: PlaceBuilder) -> int:
	var used: Dictionary[int, bool] = {}
	for t: int in mesh.triangle_count():
		if builder.triangles()[mesh.sources[t]].facing().y > 0.9:
			for k: int in 3:
				used[mesh.corners[t * 3 + k]] = true
	var by_cell: Dictionary[Vector2i, PackedInt32Array] = {}
	for v: int in used:
		var key: Vector2i = Vector2i(int(floor(mesh.positions[v].x)), int(floor(mesh.positions[v].z)))
		if not by_cell.has(key):
			by_cell[key] = PackedInt32Array()
		by_cell[key].append(v)
	var found: int = 0
	for t: int in mesh.triangle_count():
		if builder.triangles()[mesh.sources[t]].facing().y <= 0.9:
			continue
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			var a: Vector3 = mesh.positions[i]
			var b: Vector3 = mesh.positions[j]
			var lo: Vector2i = Vector2i(int(floor(minf(a.x, b.x))), int(floor(minf(a.z, b.z))))
			var hi: Vector2i = Vector2i(int(floor(maxf(a.x, b.x))), int(floor(maxf(a.z, b.z))))
			for cx: int in range(lo.x, hi.x + 1):
				for cz: int in range(lo.y, hi.y + 1):
					for v: int in by_cell.get(Vector2i(cx, cz), PackedInt32Array()):
						if v == i or v == j:
							continue
						var p: Vector3 = mesh.positions[v]
						var along: float = (p - a).dot(b - a) / (b - a).length_squared()
						if along > 1e-6 and along < 1.0 - 1e-6 and (a + (b - a) * along).distance_to(p) < 1e-5:
							found += 1
	return found


func _has(lines: PackedStringArray, parts: Array[String]) -> void:
	for line: String in lines:
		var all: bool = true
		for part: String in parts:
			all = all and line.contains(part)
		if all:
			return
	fail("no line holds all of %s in %s" % [parts, lines])
