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
## Story 079 criterion 2: two 8 m slopes tilted this far toward and away from a sun this high.
const SLOPE_DEGREES: float = 20.0
const SLOPE_RUN: float = 8.0
const SLOPE_SUN_PITCH: float = 30.0
## Story 018 (second rework): a kerb 0.8 m high near the floor's west end, whose shadow's soft edge is
## about 0.1 m wide, and the split's step and least edge.
const KERB_LO: Vector3 = Vector3(34.3, 0, -10)
const KERB_HI: Vector3 = Vector3(35.3, 0.8, 10)
const SHARE_STEP: float = 0.5
const SHARE_LEAST: float = 0.0625
## Story 087 ruling 29: a joint bevel's two facets (the gate court's V joint is about 27 degrees a
## face), the paving fixture's court and the wall it meets, and the tilts read as a slab top and as
## a bevel face.
const BEVEL_DEGREES: float = 27.0
const BEVEL_LOWER_DEGREES: float = 20.0
const PAVING_AREA: Rect2 = Rect2(0.0, 0.0, 12.0, 10.0)
const PAVING_CONTACT: Rect2 = Rect2(-2.0, -2.0, 16.0, 2.0)
const TOP_TILT_MAX: float = 5.0
const BEVEL_TILT: Vector2 = Vector2(20.0, 35.0)
## The ray frame's sweep: 430 steps of 0.01 degrees from 3.9 to 8.2 degrees of tilt, and the most the
## frame's x may turn in one step (story 087 ruling 33: the normalised blend's worst is about 1.55
## degrees, at 30 degrees from the line it flips on; the frame before the blend jumped 150 to 180
## degrees at 8.11).
const FRAME_SWEEP_STEPS: int = 430
const FRAME_STEP_TURN_MAX: float = 2.0
## How near a corner is to a point to be at it, in metres.
const NEAR: float = 1e-5
## Story 087 ruling 38's block with a parapet sunk `SUNK_PARAPET_SINK` m into its top, and the
## least green light a seen paving corner beside it takes (the open sky alone gives about 0.3).
const SUNK_BLOCK_LO: Vector3 = Vector3(10.5, -0.5, -3.5)
const SUNK_BLOCK_HI: Vector3 = Vector3(13.5, 3.0, 3.5)
const SUNK_PARAPET_SINK: float = 0.35
const NEAR_BLACK_GREEN: float = 0.03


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


func test_a_narrow_soft_edge_is_split_finer_until_no_edge_over_the_least_jumps_more_than_the_step() -> void:
	# Arrange: a kerb 0.8 m high on 1 m tiles; its shadow's soft edge (about 0.2 m) is far narrower
	# than sun_share_edge, so at 0.5 m an edge jumps from sun to shade: the vault's staircase (story 018).
	var builder: PlaceBuilder = _shaded_place(1.0, false)
	builder.box(SHADER, KERB_LO, KERB_HI, true, 0.0)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())
	light.bake(mesh, builder.triangles())
	PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, true)
	var coarse: float = PlaceSunSplit.largest_jump(mesh, builder.triangles(), PlaceSunSplit.WALKABLE, SHARE_LEAST, light)
	assert_true(coarse > SHARE_STEP, "at 0.5 m an edge jumps %.2f of s across the kerb's narrow edge" % coarse)
	var shortest_before: float = _shortest_edge(mesh)

	# Act
	var added: int = PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, true, SHARE_STEP, SHARE_LEAST)

	# Assert
	var jump: float = PlaceSunSplit.largest_jump(mesh, builder.triangles(), PlaceSunSplit.WALKABLE, SHARE_LEAST, light)
	assert_true(added > 0, "vertices were added (%d)" % added)
	assert_le(jump, SHARE_STEP + 1e-6, "no walkable edge over %.4f m jumps more than %.2f of s (%.2f)" % [SHARE_LEAST, SHARE_STEP, jump])
	assert_ge(_shortest_edge(mesh), minf(shortest_before, SHARE_LEAST * 0.5) - 1e-6,
			"no edge is cut below half the least")
	assert_le(PlaceSunSplit.longest_change_edge(mesh, builder.triangles(), PlaceSunSplit.WALKABLE), 0.5 + 1e-6,
			"the 0.5 m rule still holds")
	assert_eq(_open_edges_inside(mesh, builder), 0, "no vertex left on another triangle's edge")


func test_a_wide_soft_edge_is_not_split_past_sun_share_edge_by_the_step() -> void:
	# Arrange: the 40 m wall's shadow edge is metres wide, so no 0.5 m edge jumps more than the step.
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var plain: BakeMesh = _cut(builder, CELL)
	var stepped: BakeMesh = _cut(builder, CELL)
	_light(builder, _knobs()).bake(plain, builder.triangles())
	var light: PlaceLightBake = _light(builder, _knobs())
	light.bake(stepped, builder.triangles())

	# Act
	PlaceSunSplit.split(plain, builder.triangles(), _light(builder, _knobs()), 0.5, true)
	PlaceSunSplit.split(stepped, builder.triangles(), light, 0.5, true, SHARE_STEP, SHARE_LEAST)

	# Assert
	assert_eq(stepped.positions.size(), plain.positions.size(), "a wide soft edge adds no vertex for the step")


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

func test_open_ground_in_full_sun_gives_each_corner_its_sun_keep_in_light_space_rounded_up() -> void:
	# Story 079 criterion 1 (replaces story 008's criterion 4: one place-wide keep within 0.02).
	var builder: PlaceBuilder = _open_floor(true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	assert_eq(mesh.corner_keep.size(), mesh.corners.size(), "one sun_keep a corner")
	var judged: int = 0
	for i: int in mesh.corners.size():
		if mesh.corner_share[i] != 1.0:
			continue
		_meets_keep_line(mesh, i, "open floor corner %d" % i)
		judged += 1
	assert_true(judged > 100, "open ground in full sun judged: %d corners" % judged)


func test_two_slopes_toward_and_away_from_a_30_degree_sun_each_meet_their_own_line_and_differ() -> void:
	# Story 079 criterion 2: one place-wide number could not meet both.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -5), Vector3(60, 20, 20))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	var rise: float = tan(deg_to_rad(SLOPE_DEGREES)) * SLOPE_RUN
	# The sun is low in the west (toward -x): rising toward +x faces it, falling toward +x turns away.
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(0, 0, SLOPE_RUN), Vector3(SLOPE_RUN, rise, SLOPE_RUN),
			Vector3(SLOPE_RUN, rise, 0), Vector3(-sin(deg_to_rad(SLOPE_DEGREES)), cos(deg_to_rad(SLOPE_DEGREES)), 0))
	builder.quad(SHADER, Vector3(40, rise, 0), Vector3(40, rise, SLOPE_RUN), Vector3(40 + SLOPE_RUN, 0, SLOPE_RUN),
			Vector3(40 + SLOPE_RUN, 0, 0), Vector3(sin(deg_to_rad(SLOPE_DEGREES)), cos(deg_to_rad(SLOPE_DEGREES)), 0))
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(SUN_YAW, SLOPE_SUN_PITCH), knobs)
	light.set_scene(builder.triangles(), builder.parts())
	light.bake(mesh, builder.triangles())

	PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var toward: Color = Color(0, 0, 0, 0)
	var away: Color = Color(0, 0, 0, 0)
	for i: int in mesh.corners.size():
		_meets_keep_line(mesh, i, "slope corner %d" % i)
		if mesh.positions[mesh.corners[i]].x < 20.0:
			toward = mesh.corner_keep[i]
		else:
			away = mesh.corner_keep[i]
	var apart: float = maxf(absf(toward.r - away.r), maxf(absf(toward.g - away.g), absf(toward.b - away.b)))
	assert_true(apart > 0.05, "the slopes' keeps differ by %.4f (toward %s, away %s)" % [apart, toward, away])


func test_a_corner_with_no_sun_part_keeps_1_and_one_with_no_sky_part_keeps_one_step_never_0() -> void:
	# Story 079 criterion 3.
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())
	var dark: int = -1
	for i: int in mesh.corners.size():
		if mesh.corner_share[i] == 1.0 and mesh.corner_sun[i].r > 0.0:
			dark = i
			break
	mesh.corner_sky[dark] = Color(0, 0, 0, 1)

	PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var away: int = 0
	for i: int in mesh.corners.size():
		if builder.triangles()[mesh.sources[i / 3]].facing().x > 0.9:
			away += 1
			assert_eq(mesh.corner_sun[i], Color(0, 0, 0, 1), "the wall's east face has no sun part")
			assert_eq(mesh.corner_keep[i], Color(1, 1, 1, 1), "so its sun_keep is 1 in every channel")
	assert_true(away > 0, "the wall's east face was judged")
	var step: float = 1.0 / 255.0
	assert_eq(mesh.corner_keep[dark], Color(step, step, step, 1.0), "no sky part: one step, never 0")
	assert_eq(PlaceSunKeep.corner_keep(Color(0, 0.2, 0, 1), Color(0.5, 0, 0.5, 1)), Color(step, 1.0, step, 1.0),
			"per channel: no sky part one step, no sun part 1")


func test_the_bakes_to_light_is_the_measures_on_a_grid() -> void:
	for k: int in 1001:
		var c: float = float(k) / 1000.0
		assert_almost_eq(PlaceSunKeep.to_light(c), PictureMeasure.to_light(c), 1e-9, "to_light(%.3f)" % c)


func test_a_keep_packs_into_one_float_and_unpacks_exactly_and_0_means_none() -> void:
	for step: int in range(1, 256):
		var keep: Color = Color(step / 255.0, (256 - step) / 255.0, ((step * 7) % 255 + 1) / 255.0, 1.0)
		var packed: float = PlaceSunKeep.pack(keep)
		var stored: PackedFloat32Array = PackedFloat32Array([packed])
		assert_eq(PlaceSunKeep.unpack(stored[0]), keep, "steps %s survive float32" % keep)
	assert_eq(PlaceSunKeep.pack(Color(1, 1, 1, 1)), 255.0 + 256.0 * 255.0 + 65536.0 * 255.0, "all 1: 255 steps each")
	assert_eq(PlaceSunKeep.pack(Color(0, 0, 0, 0)), 0.0, "none written")


func test_shadow_keep_is_the_median_sun_keep_of_open_ground_and_the_report_gives_range_and_clamps() -> void:
	# Story 079 criterion 5: the median per channel, the lower middle on a tie; no spread warning.
	var builder: PlaceBuilder = _shaded_place(2.0, true)
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	_light(builder, knobs).bake(mesh, builder.triangles())

	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)

	var reds: Array[float] = []
	for i: int in mesh.corners.size():
		var tri: BuilderTriangle = builder.triangles()[mesh.sources[i / 3]]
		if tri.facing().y >= 0.9 and mesh.corner_share[i] == 1.0:
			reds.append(mesh.corner_keep[i].r)
	reds.sort()
	assert_true(reds.size() > 10, "open ground in full sun: %d corners" % reds.size())
	assert_eq(tones.open_samples, reds.size(), "every such corner counted")
	assert_almost_eq(tones.shadow_keep.r, reds[(reds.size() - 1) / 2], 1e-9, "the median, lower middle on a tie")
	assert_true(reds[0] < reds[reds.size() - 1], "near the tall wall the keep changes: %s to %s" % [reds[0], reds[reds.size() - 1]])
	_has(tones.lines, ["sun_keep", "open ground", "range"])
	_has(tones.lines, ["clamped at light 1"])
	assert_eq(tones.warnings, PackedStringArray(), "the spread warning is gone")


func test_the_median_takes_the_lower_middle_of_an_even_count() -> void:
	assert_eq(PlaceShadowTones.lower_middle(PackedFloat64Array([0.4, 0.1, 0.3, 0.2])), 0.2, "of four, the second")
	assert_eq(PlaceShadowTones.lower_middle(PackedFloat64Array([0.5, 0.1, 0.3])), 0.3, "of three, the middle")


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


func test_paving_in_the_open_under_a_one_sided_overhanging_top_beside_a_leaning_wall_is_not_buried() -> void:
	# Story 087 ruling 38: a corner whose up ray meets an overhanging top from behind is buried only
	# when most of its rays meet faces from behind too; here they see the sky or the wall's front.
	var builder: PlaceBuilder = _paving_place(0.0, 10.0)
	builder.quad(SHADER, Vector3(6, 0, -5), Vector3(6, 0, 5), Vector3(5.2, 4, 5), Vector3(5.2, 4, -5),
			Vector3(-1, 0.2, 0))
	builder.quad(SHADER, Vector3(3.5, 4, -5), Vector3(5.2, 4, -5), Vector3(5.2, 4, 5), Vector3(3.5, 4, 5), Vector3.UP)
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())
	var under: Vector3 = Vector3(4.5, _knobs().ray_lift, 0)
	assert_true(light.hits(under, under + Vector3.UP * 10.0), "the up ray meets the overhanging top")

	light.bake(mesh, builder.triangles())

	assert_false(light.is_buried(under), "paving in the open under the overhang is not buried")
	var seen: int = 0
	for i: int in mesh.corners.size():
		var p: Vector3 = mesh.positions[mesh.corners[i]]
		if p.y == 0.0 and p.x > 3.6 and p.x < 5.1 and absf(p.z) < 4.0:
			seen += 1
			assert_eq(light.raw_buried[i], 0, "the paving corner at %s under the overhang is not buried" % p)
	assert_true(seen > 0, "paving corners under the overhang: %d" % seen)


func test_paving_inside_a_closed_block_under_a_sunk_parapets_foot_is_buried() -> void:
	# Story 087 ruling 38: the up ray from inside the rampart first meets the parapet's sunk foot, a
	# face from the front, yet the corner is inside closed masonry.
	var builder: PlaceBuilder = _sunk_parapet_place()
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())

	light.bake(mesh, builder.triangles())

	assert_true(light.is_buried(Vector3(12, _knobs().ray_lift, 0)), "inside the block under the parapet is buried")
	var under_foot: Vector3 = Vector3(12, SUNK_BLOCK_HI.y - SUNK_PARAPET_SINK - _knobs().ray_lift, 0)
	assert_true(light.is_buried(under_foot), "just under the parapet's sunk foot, inside the block, is buried")
	var inside: int = 0
	for i: int in mesh.corners.size():
		var p: Vector3 = mesh.positions[mesh.corners[i]]
		if p.y == 0.0 and p.x > 10.9 and p.x < 13.1 and absf(p.z) < 0.4:
			inside += 1
			assert_eq(light.raw_buried[i], 1, "the paving corner at %s under the parapet's foot is buried" % p)
	assert_true(inside > 0, "paving corners under the parapet's foot: %d" % inside)


func test_no_seen_paving_corner_beside_a_closed_block_under_a_sunk_parapet_is_near_black() -> void:
	# Story 087 ruling 38: a corner inside the block called open drew its black into the paving
	# triangles that cross the block's foot. Every corner of a paving triangle with a corner outside
	# the block must take light.
	var builder: PlaceBuilder = _sunk_parapet_place()
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())

	light.bake(mesh, builder.triangles())

	var seen: int = 0
	for t: int in mesh.triangle_count():
		var corners: Array[Vector3] = [mesh.positions[mesh.corners[t * 3]], mesh.positions[mesh.corners[t * 3 + 1]],
				mesh.positions[mesh.corners[t * 3 + 2]]]
		if builder.triangles()[mesh.sources[t]].facing().y < 0.9 or corners[0].y != 0.0:
			continue
		var outside: bool = false
		for p: Vector3 in corners:
			outside = outside or p.x < SUNK_BLOCK_LO.x or p.x > SUNK_BLOCK_HI.x or absf(p.z) > SUNK_BLOCK_HI.z
		if not outside:
			continue
		for k: int in 3:
			var i: int = t * 3 + k
			seen += 1
			var g: float = mesh.corner_sky[i].g + mesh.corner_sun[i].g * mesh.corner_share[i]
			assert_true(g > NEAR_BLACK_GREEN, "the seen paving corner at %s takes light (green %.3f)" % [corners[k], g])
	assert_true(seen > 0, "seen paving corners: %d" % seen)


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


# --- story 080: the split at a quarter of its cost, the light reused by hash -------------------

func test_the_split_working_only_what_a_round_changed_leaves_what_baking_every_corner_each_round_leaves() -> void:
	# Arrange: a kerb (a narrow soft edge, the finer step) and a block run in under the ground (buried
	# corners filled from their neighbours), on 1 m tiles; one copy split as story 018 split, baking
	# every corner again after each round, one with PlaceSunSplit.split.
	var builder: PlaceBuilder = _kerb_and_block_place()
	var old_mesh: BakeMesh = _cut(builder, CELL)
	var new_mesh: BakeMesh = _cut(builder, CELL)
	var old_light: PlaceLightBake = _light(builder, _knobs())
	var new_light: PlaceLightBake = _light(builder, _knobs())
	old_light.bake(old_mesh, builder.triangles())
	new_light.bake(new_mesh, builder.triangles())
	assert_true(new_light.buried_corners > 0 and new_light.filled_corners > 0,
			"the fixture has buried corners filled from their neighbours: %d, %d"
			% [new_light.buried_corners, new_light.filled_corners])

	# Act: the walkable split, then every other grounded edge, as steps 5 and 7 run them.
	var old_walkable: int = _split_baking_every_round(old_mesh, builder.triangles(), old_light, true)
	var new_walkable: int = PlaceSunSplit.split(new_mesh, builder.triangles(), new_light, 0.5, true, SHARE_STEP, SHARE_LEAST)
	var old_other: int = _split_baking_every_round(old_mesh, builder.triangles(), old_light, false)
	var new_other: int = PlaceSunSplit.split(new_mesh, builder.triangles(), new_light, 0.5, false, SHARE_STEP, SHARE_LEAST)

	# Assert
	assert_true(old_walkable > 0 and old_other > 0, "both splits add vertices: %d, %d" % [old_walkable, old_other])
	assert_eq([new_walkable, new_other], [old_walkable, old_other], "the same vertices added")
	assert_true(new_mesh.positions == old_mesh.positions, "the same vertices")
	assert_true(new_mesh.corners == old_mesh.corners, "the same triangles, in the same order")
	assert_true(new_mesh.sources == old_mesh.sources, "the same builder triangles")
	assert_eq(_differing_corners(new_mesh, old_mesh), 0, "the same s, sky and sun at every corner")
	assert_eq([new_light.samples, new_light.rays], [old_light.samples, old_light.rays], "the same samples and rays")
	assert_true(new_light.has_state_for(new_mesh), "the light's corner state is the split mesh's")


func test_the_light_inputs_hash_changes_with_a_knob_the_sun_or_a_triangle_and_returns_when_changed_back() -> void:
	# Arrange
	var builder: PlaceBuilder = _kerb_and_block_place()
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	var first: String = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	var seen: Dictionary[String, String] = {}

	# Act: each input changed, the hash taken, then changed back.
	knobs.sky_rays += 1
	seen["a knob"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	knobs.sky_rays -= 1
	seen["the knob back"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	seen["the sun"] = _inputs_hash(builder, knobs, SUN_YAW + 1.0, mesh)
	seen["the sun back"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	var triangle: BuilderTriangle = builder.triangles()[0]
	triangle.a += Vector3(0, 0.01, 0)
	seen["a triangle"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	triangle.a -= Vector3(0, 0.01, 0)
	seen["the triangle back"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	var kind: StringName = triangle.ground_kind
	triangle.ground_kind = &"wood"
	seen["a ground kind"] = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	triangle.ground_kind = kind

	# Assert
	assert_eq(first.length(), 64, "a SHA-256 in hex: " + first)
	for change: String in ["a knob", "the sun", "a triangle", "a ground kind"]:
		assert_ne(seen[change], first, "%s changes the hash" % change)
	for back: String in ["the knob back", "the sun back", "the triangle back"]:
		assert_eq(seen[back], first, "%s gives the first hash again" % back)


func test_a_cache_file_of_another_format_or_damaged_is_refused_with_its_reason_and_a_whole_one_reads() -> void:
	# Arrange
	var whole: PackedByteArray = PlaceLightCache.encode({"format": PlaceLightCache.FORMAT, "entries": {
			"light": {"key": "k"}}})
	var older: PackedByteArray = whole.duplicate()
	older.encode_u32(4, PlaceLightCache.FORMAT - 1)
	var flipped: PackedByteArray = whole.duplicate()
	flipped[whole.size() - 3] = flipped[whole.size() - 3] ^ 0x5A
	var cases: Dictionary[String, PackedByteArray] = {"older format": older, "a flipped byte": flipped,
			"cut short": whole.slice(0, whole.size() - 5), "empty": PackedByteArray(), "not a cache": "abcdefgh".to_utf8_buffer()}

	# Act and assert
	for label: String in cases:
		var why: PackedStringArray = PackedStringArray()
		var data: Variant = PlaceLightCache.decode(cases[label], why)
		assert_true(data == null and why.size() == 1, "%s is refused: %s" % [label, why])
	var older_why: PackedStringArray = PackedStringArray()
	PlaceLightCache.decode(older, older_why)
	assert_true(older_why.size() == 1 and older_why[0].contains("format %d" % (PlaceLightCache.FORMAT - 1)),
			"the older format is named: %s" % older_why)
	var read_why: PackedStringArray = PackedStringArray()
	var cache: PlaceLightCache = PlaceLightCache.new()
	cache.take_data(PlaceLightCache.decode(whole, read_why))
	var found: PackedStringArray = PackedStringArray()
	assert_true(read_why.is_empty() and cache.refused.is_empty(), "a whole file reads: %s %s" % [read_why, cache.refused])
	assert_false(cache.entry(&"light", "k", found).is_empty(), "with its entry under its key")
	var other_key: PackedStringArray = PackedStringArray()
	assert_true(cache.entry(&"light", "other", other_key).is_empty() and other_key.size() == 1,
			"and none under another key: %s" % other_key)


func test_data_of_an_older_format_or_damaged_is_refused_and_every_entry_answers_why() -> void:
	# Arrange
	var cases: Dictionary[String, Variant] = {"older format": {"format": PlaceLightCache.FORMAT - 1, "entries": {}},
			"no entries": {"format": PlaceLightCache.FORMAT}, "not a dictionary": PackedByteArray([1, 2, 3]),
			"a float format": {"format": float(PlaceLightCache.FORMAT), "entries": {}}}

	# Act and assert
	for label: String in cases:
		var cache: PlaceLightCache = PlaceLightCache.new()
		cache.take_data(cases[label])
		var why: PackedStringArray = PackedStringArray()
		assert_false(cache.refused.is_empty(), "%s is refused" % label)
		assert_true(cache.entry(&"light", "k", why).is_empty() and why.size() == 1 and why[0] == cache.refused,
				"%s: no entry, with the reason: %s" % [label, why])


func test_a_kept_entry_puts_the_split_mesh_and_light_back_and_a_damaged_one_changes_nothing() -> void:
	# Arrange: an entry kept after the walkable split, put back on the mesh and light before it.
	var builder: PlaceBuilder = _kerb_and_block_place()
	var mesh: BakeMesh = _cut(builder, CELL)
	var light: PlaceLightBake = _light(builder, _knobs())
	light.bake(mesh, builder.triangles())
	var before: BakeMesh = _copy(mesh)
	var added: int = PlaceSunSplit.split(mesh, builder.triangles(), light, 0.5, true, SHARE_STEP, SHARE_LEAST)
	var kept: Dictionary = PlaceLightCache.entry_of(mesh, light, {"added": added, "longest": 0.5, "jump": 0.5})
	var damaged: Dictionary[String, Dictionary] = {}
	damaged["no sky"] = _without(kept, "sky")
	damaged["a short share"] = kept.duplicate()
	damaged["a short share"]["share"] = (kept["share"] as PackedFloat32Array).slice(1)
	damaged["a corner past the vertices"] = kept.duplicate()
	var corners: PackedInt32Array = (kept["corners"] as PackedInt32Array).duplicate()
	corners[0] = (kept["positions"] as PackedVector3Array).size()
	damaged["a corner past the vertices"]["corners"] = corners
	damaged["damaged samples"] = kept.duplicate()
	damaged["damaged samples"]["samples"] = _without(kept["samples"], "normal")
	damaged["sources of another count"] = kept.duplicate()
	damaged["sources of another count"]["sources"] = (kept["sources"] as PackedInt32Array).slice(1)

	# Act and assert: each damaged entry is refused and leaves the mesh and the light as they were.
	for label: String in damaged:
		var target: BakeMesh = _copy(before)
		var fresh: PlaceLightBake = _light(builder, _knobs())
		assert_false(PlaceLightCache.take(damaged[label], target, fresh), "%s is refused" % label)
		assert_true(target.corners == before.corners and target.positions == before.positions,
				"%s leaves the mesh as it was" % label)
		assert_eq(fresh.samples, 0, "%s leaves the light as it was" % label)
	var restored: BakeMesh = _copy(before)
	var restored_light: PlaceLightBake = _light(builder, _knobs())
	var round_trip: Variant = PlaceLightCache.decode(PlaceLightCache.encode({"format": PlaceLightCache.FORMAT,
			"entries": {"sun_split_walkable": kept}}), PackedStringArray())
	var through_file: Dictionary = (round_trip as Dictionary)["entries"]["sun_split_walkable"]
	assert_true(PlaceLightCache.take(through_file, restored, restored_light), "a whole entry, through the file's bytes, is taken")
	assert_true(restored.positions == mesh.positions and restored.corners == mesh.corners and restored.sources == mesh.sources,
			"the split mesh is put back")
	assert_eq(_differing_corners(restored, mesh), 0, "with its light at every corner")
	assert_eq([restored_light.samples, restored_light.rays], [light.samples, light.rays], "and the light's counts")
	assert_true(restored_light.has_state_for(restored), "and its corner state, so a later split starts from it")


func test_each_step_line_gives_seconds_and_seconds_per_10000_output_triangles_and_the_count() -> void:
	# Arrange
	var report: BakeReport = BakeReport.new()
	report.add_step(&"light", 2500000)
	report.add_step(&"sun_split_walkable", 1000000)

	# Act
	var before_any: String = report.step_line(0)
	report.add_output_triangles("cells", 40000)
	report.add_output_triangles("parts", 10000)
	report.add_output_triangles("cells", 0)
	var lines: PackedStringArray = report.text().split("\n")

	# Assert
	assert_eq(before_any, "Step light: 2.500 s; no output triangles to divide by", "no triangles: no rate")
	assert_eq(report.output_triangle_count(), 50000, "cells and parts")
	assert_true(lines.has("Step light: 2.500 s; 0.5000 s per 10,000 output triangles"), "the light's line: %s" % lines)
	assert_true(lines.has("Step sun_split_walkable: 1.000 s; 0.2000 s per 10,000 output triangles"), "the split's line")
	assert_true(lines.has("Output triangles: 50000 (drawn: cells 40000, parts 10000)"), "the count it divides by")
	assert_true(lines.has("Steps in all: 3.500 s; 0.7000 s per 10,000 output triangles"), "the steps in all")


# --- smoothing groups and the ray frame (story 087 ruling 29) --------------------------------------

func test_a_joint_bevel_does_not_bend_a_slab_tops_normal_and_smooths_only_among_its_own_faces() -> void:
	# Arrange: a flat slab top meeting a joint bevel of two facets (27 and 20 degrees) at x = 1.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1), Vector3.UP)
	var tops: int = builder.triangles().size()
	var mid: Vector3 = Vector3(1.1, -0.1 * tan(deg_to_rad(BEVEL_DEGREES)), 0)
	var foot: Vector3 = mid + Vector3(0.1, -0.1 * tan(deg_to_rad(BEVEL_LOWER_DEGREES)), 0)
	builder.quad(SHADER, Vector3(1, 0, 0), mid, mid + Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3.UP)
	builder.quad(SHADER, mid, foot, foot + Vector3(0, 0, 1), mid + Vector3(0, 0, 1), Vector3.UP)
	var triangles: Array[BuilderTriangle] = builder.triangles()
	for k: int in range(tops, triangles.size()):
		triangles[k].smooth_group = BuilderTriangle.SMOOTH_JOINT
	var light: PlaceLightBake = PlaceLightBake.new(_sun(), _knobs())
	var rim: PackedInt32Array = _triangles_at(triangles, Vector3(1, 0, 0))
	var crease: PackedInt32Array = _triangles_at(triangles, mid)
	var top: int = _first_with_group(triangles, rim, 0)
	var bevel: int = _first_with_group(triangles, rim, BuilderTriangle.SMOOTH_JOINT)
	var upper: int = _first_facing(triangles, crease, BEVEL_DEGREES)
	var upper_facing: Vector3 = triangles[upper].facing()

	# Act
	var top_normal: Vector3 = light.normal_at(triangles, rim, top)
	var bevel_normal: Vector3 = light.normal_at(triangles, rim, bevel)
	var crease_normal: Vector3 = light.normal_at(triangles, crease, upper)

	# Assert
	assert_true(top >= 0 and bevel >= 0 and upper >= 0, "the rim has a top and a bevel; the crease has the upper facet")
	assert_eq(top_normal, Vector3.UP, "the slab top keeps its own facing at its rim: %s" % top_normal)
	assert_almost_eq(bevel_normal.angle_to(upper_facing), 0.0, 1e-5,
			"the bevel at the rim is not bent toward the top: %s against %s" % [bevel_normal, upper_facing])
	assert_true(crease_normal.angle_to(upper_facing) > deg_to_rad(1.0),
			"the bevel's facets smooth among themselves: %s against %s" % [crease_normal, upper_facing])


func test_the_light_inputs_hash_changes_with_a_triangles_smoothing_group_and_returns_when_changed_back() -> void:
	# Arrange
	var builder: PlaceBuilder = _kerb_and_block_place()
	var mesh: BakeMesh = _cut(builder, CELL)
	var knobs: PlaceLightKnobs = _knobs()
	var first: String = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	var triangle: BuilderTriangle = builder.triangles()[0]

	# Act
	triangle.smooth_group = BuilderTriangle.SMOOTH_JOINT
	var grouped: String = _inputs_hash(builder, knobs, SUN_YAW, mesh)
	triangle.smooth_group = 0
	var back: String = _inputs_hash(builder, knobs, SUN_YAW, mesh)

	# Assert
	assert_ne(grouped, first, "a smoothing group changes the hash")
	assert_eq(back, first, "the group back gives the first hash again")
	assert_eq(PlaceLightCache.FORMAT, 8, "the cache format is bumped (story 093, rulings 6 and 8: the bury test's rule changed and the samples hold the last fill round's), so a cache of the old format is refused")


func test_worn_pavings_joint_bevels_are_in_the_joint_group_and_its_slab_tops_are_not() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.set_wear(PlaceBuilderFixtures.wear_knobs())

	# Act
	builder.paving(SHADER, &"court", [PAVING_AREA] as Array[Rect2], [] as Array[Rect2],
			[PAVING_CONTACT] as Array[Rect2], 0.0)

	# Assert
	var joint: int = 0
	var bevels: int = 0
	var wrong: Array[String] = []
	for t: BuilderTriangle in builder.triangles():
		var tilt: float = rad_to_deg(t.facing().angle_to(Vector3.UP))
		if t.smooth_group == BuilderTriangle.SMOOTH_JOINT:
			joint += 1
			if t.walked_only or t.call_name != &"paving":
				wrong.append("a joint triangle not drawn by paving at %s" % t.middle())
		if t.walked_only or t.call_name != &"paving":
			continue
		if tilt < TOP_TILT_MAX and t.smooth_group != 0:
			wrong.append("a slab top in group %d at %s" % [t.smooth_group, t.middle()])
		if tilt > BEVEL_TILT.x and tilt < BEVEL_TILT.y:
			bevels += 1
			if t.smooth_group != BuilderTriangle.SMOOTH_JOINT:
				wrong.append("a %.1f degree bevel face in group %d at %s" % [tilt, t.smooth_group, t.middle()])
	assert_true(joint > 0 and bevels > 0, "joint triangles %d, bevel faces %d" % [joint, bevels])
	assert_eq(wrong.size(), 0, "first: %s" % [wrong.slice(0, 5)])


func test_the_ray_frame_is_todays_on_flat_ground_and_steep_faces_exactly() -> void:
	# Arrange: tilts at or under 4 degrees took the RIGHT-based frame, and over 8.11 the UP-based one.
	var cases: Array[Vector3] = []
	for tilt: float in [0.0, 0.5, 2.0, 3.99, 4.0, 8.2, 10.0, 27.0, 45.0, 80.0, 90.0]:
		for azimuth: float in [0.0, 37.0, 90.0, 180.0, 251.0]:
			cases.append(_tilted(tilt, azimuth))
			cases.append(-_tilted(tilt, azimuth))
	var differ: Array[String] = []

	# Act
	for n: Vector3 in cases:
		var helper: Vector3 = Vector3.UP if absf(n.y) < 0.99 else Vector3.RIGHT
		var x: Vector3 = helper.cross(n).normalized()
		var today: Basis = Basis(x, n, n.cross(x).normalized())
		var frame: Basis = PlaceLightBake._frame(n)
		if frame != today:
			differ.append("%s: %s against %s" % [n, frame, today])

	# Assert
	assert_eq(differ.size(), 0, "first: %s" % [differ.slice(0, 3)])


func test_the_ray_frame_turns_smoothly_from_4_to_8_1_degrees_of_tilt() -> void:
	# Arrange: tilt swept in 0.01 degree steps, up and down facing, at azimuths 30 to 330 degrees from
	# the normal leaning toward +x (an up-facing normal leaning toward +x, and a down-facing one toward
	# -x, is where the two frames' tangents are opposite: no turn of one into the other is continuous
	# there, so that one direction is left out; see the notes at `PlaceLightBake._frame`).
	var worst: float = 0.0
	var at: String = ""

	# Act
	for side: float in [1.0, -1.0]:
		for azimuth: float in range(30, 331, 30):
			var before: Basis = PlaceLightBake._frame(_tilted(3.9, azimuth) * side)
			for k: int in range(1, FRAME_SWEEP_STEPS + 1):
				var n: Vector3 = _tilted(3.9 + 0.01 * k, azimuth) * side
				var frame: Basis = PlaceLightBake._frame(n)
				var turn: float = rad_to_deg(frame.x.angle_to(before.x))
				if turn > worst:
					worst = turn
					at = "tilt %.2f, azimuth %d, side %d" % [3.9 + 0.01 * k, azimuth, side]
				assert_almost_eq(frame.y.angle_to(n), 0.0, 1e-5, "y is the normal")
				before = frame

	# Assert
	assert_true(worst < FRAME_STEP_TURN_MAX, "the frame turns at most %.3f degrees a 0.01 degree step (%s)" % [worst, at])


# --- helpers ------------------------------------------------------------------------------------

## The indices of the triangles with a corner at `p`, ascending.
func _triangles_at(triangles: Array[BuilderTriangle], p: Vector3) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for k: int in triangles.size():
		var t: BuilderTriangle = triangles[k]
		if t.a.distance_to(p) < NEAR or t.b.distance_to(p) < NEAR or t.c.distance_to(p) < NEAR:
			out.append(k)
	return out


## The first of `list` in smoothing group `group`, or -1.
func _first_with_group(triangles: Array[BuilderTriangle], list: PackedInt32Array, group: int) -> int:
	for k: int in list:
		if triangles[k].smooth_group == group:
			return k
	return -1


## The first of `list` tilted `degrees` from up (within half a degree), or -1.
func _first_facing(triangles: Array[BuilderTriangle], list: PackedInt32Array, degrees: float) -> int:
	for k: int in list:
		if absf(rad_to_deg(triangles[k].facing().angle_to(Vector3.UP)) - degrees) < 0.5:
			return k
	return -1


## A unit normal tilted `tilt` degrees from up, leaning toward `azimuth` degrees from +x round to +z.
func _tilted(tilt: float, azimuth: float) -> Vector3:
	var t: float = deg_to_rad(tilt)
	var a: float = deg_to_rad(azimuth)
	return Vector3(sin(t) * cos(a), cos(t), sin(t) * sin(a))


func _sun() -> Vector3:
	return PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH)


func _knobs_row() -> Dictionary:
	return {"light_ray_length": 90.0, "ray_lift": 0.06, "sun_rays": 10, "sun_spread_degrees": 5.0,
			"sky_rays": 20, "smooth_degrees": 50.0, "sky_red": 0.30, "sky_green": 0.33, "sky_blue": 0.38,
			"bounce_albedo": 0.0, "sun_red": 0.80, "sun_green": 0.76, "sun_blue": 0.66, "sun_share_edge": 0.5,
			"sun_share_step": 0.5, "sun_share_least": 0.0625, "shadow_keep_default": 0.32, "shade_light_default": 0.3,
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


func _shortest_edge(mesh: BakeMesh) -> float:
	var shortest: float = INF
	for t: int in mesh.triangle_count():
		for k: int in 3:
			shortest = minf(shortest, mesh.corner(t, k).distance_to(mesh.corner(t, (k + 1) % 3)))
	return shortest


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


## Story 079's line at corner `i`: per channel `sun_keep` is ceil(255 x to_light(min(sky, 1)) /
## to_light(min(sky + sun, 1))) / 255 (1 with no sun part, one step with no sky part), so a mover's full
## shadow there is never darker than the corner's sky part and within one step of the full light over it.
func _meets_keep_line(mesh: BakeMesh, i: int, label: String) -> void:
	var sky: Color = mesh.corner_sky[i]
	var sun: Color = mesh.corner_sun[i]
	var keep: Color = mesh.corner_keep[i]
	for c: int in 3:
		var part: float = PictureMeasure.to_light(minf(sky[c], 1.0))
		var whole: float = PictureMeasure.to_light(minf(sky[c] + sun[c], 1.0))
		if sun[c] <= 0.0:
			assert_eq(keep[c], 1.0, "%s channel %d: no sun part, keep 1" % [label, c])
			continue
		var want: float = maxf(ceilf(255.0 * part / whole), 1.0) / 255.0
		assert_almost_eq(keep[c], want, 1e-6, "%s channel %d: rounded up to 1/255" % [label, c])
		assert_ge(keep[c] * whole, part - 1e-12, "%s channel %d: never darker than the sky part" % [label, c])
		assert_true(keep[c] * whole - part < whole / 255.0 or part <= 0.0,
				"%s channel %d: within one step of the full light over it" % [label, c])


func _has(lines: PackedStringArray, parts: Array[String]) -> void:
	for line: String in lines:
		var all: bool = true
		for part: String in parts:
			all = all and line.contains(part)
		if all:
			return
	fail("no line holds all of %s in %s" % [parts, lines])


## Story 080: a kerb 0.8 m high near the floor's west end, a block run 0.5 m in under the ground, and
## a pillar west of the block whose shadow's sides cross the block's west face (the second split's
## targets), on 1 m tiles over x 30 to 60.
func _kerb_and_block_place() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(0, -5, -30), Vector3(140, 60, 60))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.box(SHADER, KERB_LO, KERB_HI, true, 0.0)
	builder.box(SHADER, Vector3(45.5, -0.5, -3.5), Vector3(47.5, 3, 3.5), true, 0.0)
	builder.box(SHADER, Vector3(43, 0, -1), Vector3(44, 5, 1), true, 0.0)
	for i: int in range(30, 60):
		for k: int in range(-10, 10):
			builder.quad(SHADER, Vector3(i, 0, k), Vector3(i + 1, 0, k), Vector3(i + 1, 0, k + 1), Vector3(i, 0, k + 1),
					Vector3.UP)
	return builder


## The open air over 1 m paving squares from x `x0` to `x1` and z -5 to 5.
func _paving_place(x0: float, x1: float) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -25), Vector3(50, 30, 50))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	for i: int in range(int(x0), int(x1)):
		for k: int in range(-5, 5):
			builder.quad(SHADER, Vector3(i, 0, k), Vector3(i + 1, 0, k), Vector3(i + 1, 0, k + 1), Vector3(i, 0, k + 1),
					Vector3.UP)
	return builder


## Paving run in under a closed block whose top a 1 m parapet is sunk into, as the gate court's
## rampart and parapet are.
func _sunk_parapet_place() -> PlaceBuilder:
	var builder: PlaceBuilder = _paving_place(6.0, 18.0)
	builder.box(SHADER, SUNK_BLOCK_LO, SUNK_BLOCK_HI, true, 0.0)
	builder.box(SHADER, Vector3(SUNK_BLOCK_LO.x, SUNK_BLOCK_HI.y - SUNK_PARAPET_SINK, -0.5),
			Vector3(SUNK_BLOCK_HI.x, SUNK_BLOCK_HI.y + 1.5, 0.5), true, 0.0)
	return builder


## Story 018's split, copied as it was before story 080: every round bakes every corner again.
func _split_baking_every_round(mesh: BakeMesh, triangles: Array[BuilderTriangle], light: PlaceLightBake,
		walkable: bool) -> int:
	var added: int = 0
	for round_number: int in PlaceSunSplit.MAX_ROUNDS:
		var marked: Dictionary[Vector2i, int] = {}
		for t: int in mesh.triangle_count():
			if not PlaceSunSplit._target(triangles[mesh.sources[t]], walkable):
				continue
			for k: int in 3:
				var i: int = mesh.corners[t * 3 + k]
				var j: int = mesh.corners[t * 3 + (k + 1) % 3]
				var change: float = absf(mesh.corner_share[t * 3 + k] - mesh.corner_share[t * 3 + (k + 1) % 3])
				var length: float = mesh.positions[i].distance_to(mesh.positions[j])
				var steep: bool = change > SHARE_STEP and length > SHARE_LEAST and not light.vertex_buried(i) \
						and not light.vertex_buried(j)
				if (change > 0.0 and length > 0.5) or steep:
					marked[PlaceSunSplit._key(i, j)] = -1
		if marked.is_empty():
			return added
		PlaceSunSplit.close_longest(mesh, marked)
		var keys: Array[Vector2i] = []
		for key: Vector2i in marked:
			keys.append(key)
		keys.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
		for key: Vector2i in keys:
			marked[key] = mesh.positions.size()
			var lo: Vector3 = mesh.positions[key.x]
			var hi: Vector3 = mesh.positions[key.y]
			mesh.positions.append(Vector3((float(lo.x) + float(hi.x)) * 0.5, (float(lo.y) + float(hi.y)) * 0.5,
					(float(lo.z) + float(hi.z)) * 0.5))
			added += 1
		var corners: PackedInt32Array = PackedInt32Array()
		var sources: PackedInt32Array = PackedInt32Array()
		for t: int in mesh.triangle_count():
			var pieces: Array[PackedInt32Array] = []
			PlaceSunSplit.refine(mesh.corners.slice(t * 3, t * 3 + 3), marked, mesh.positions, pieces)
			for piece: PackedInt32Array in pieces:
				corners.append_array(piece)
				sources.append(mesh.sources[t])
		mesh.corners = corners
		mesh.sources = sources
		light.bake(mesh, triangles)
	return -1


## Corners whose `s`, sky or sun differ between `a` and `b` (all of them when the counts differ).
func _differing_corners(a: BakeMesh, b: BakeMesh) -> int:
	if a.corners.size() != b.corners.size():
		return maxi(a.corners.size(), b.corners.size())
	var found: int = 0
	for i: int in a.corners.size():
		if a.corner_share[i] != b.corner_share[i] or a.corner_sky[i] != b.corner_sky[i] or a.corner_sun[i] != b.corner_sun[i]:
			found += 1
	return found


func _inputs_hash(builder: PlaceBuilder, knobs: PlaceLightKnobs, yaw: float, mesh: BakeMesh) -> String:
	return PlaceLightCache.inputs_hash(builder.triangles(), builder.parts(), knobs, yaw, SUN_PITCH, mesh)


## A copy of `mesh`'s vertices, triangles and corner light.
func _copy(mesh: BakeMesh) -> BakeMesh:
	var out: BakeMesh = BakeMesh.new()
	out.positions = mesh.positions.duplicate()
	out.corners = mesh.corners.duplicate()
	out.sources = mesh.sources.duplicate()
	out.corner_share = mesh.corner_share.duplicate()
	out.corner_sky = mesh.corner_sky.duplicate()
	out.corner_sun = mesh.corner_sun.duplicate()
	return out


func _without(entry: Dictionary, field: String) -> Dictionary:
	var out: Dictionary = entry.duplicate()
	out.erase(field)
	return out
