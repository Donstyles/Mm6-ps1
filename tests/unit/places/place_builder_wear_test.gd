## Place pipeline story 087: the builder's worn-stone calls `stair`, `paving` and `corner_dirt`, and
## their figures `PlaceWearKnobs`. A flight's risers vary inside `riser_spread` and never pass the
## climb limit less `riser_margin`, sum to the rise and its goings to the run; no riser leans forward
## over the tread below; no tread is level; every walkable face the calls make is at most
## `wear_slope_max_deg` (or steeper than 60 degrees, a wall); the paving fades to its contact's height
## at a wall foot and is never a plane away from it; dirt stays under `dirt_height_max` and is earth;
## the same seed builds the same triangles; a bad knob row is refused by field name.
##
## Every figure is the fixtures' (`PlaceBuilderFixtures.WEAR_LARGEST`, the larger of the shipped
## rows' figures), never the shipped file's.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## Decision 6's walkable ground: normal y above this.
const WALKABLE_Y: float = 0.5
## The fixture flight: 14 risers over 4.2 m, goings of 0.5 m, 2 m wide, rising along +x against +z.
const RISE: float = 4.2
const STEPS: int = 14
const GOING: float = 0.5
const WIDTH: float = 2.0
## The sums' tolerance (story 087, criterion 5).
const SUM_TOLERANCE: float = 0.005
## The fixture paving: a 12 by 10 m court with a wall's foot (its contact) along its south edge.
const COURT: Rect2 = Rect2(0.0, 0.0, 12.0, 10.0)
const WALL: Rect2 = Rect2(-2.0, -2.0, 16.0, 2.0)
const FLOOR_Y: float = 0.0
const NEAR: float = 1e-5
## Ruling 49 (a)'s wander fixture: the world-measure fixture's flight foot, the seeds read and the lip
## backs (the kept row's 0.09 and the fixtures' 0.095).
const WANDER_FOOT: Vector3 = Vector3(20.0, 0.0, 9.0)
const WANDER_SEEDS: Array[int] = [1, 2, 3, 7]
const WANDER_LIP_BACKS: Array[float] = [0.09, 0.095]
## Ruling 53's far-end fixture: the kept row's `lip_wear_band`, how near +x a far-end face turns, and
## how far in front of a drawn corner its line along x starts, metres.
const KEPT_LIP_BAND: float = 0.4
const FAR_END_FACING: float = 0.9
const FAR_END_LOOK: float = 0.1
## Ruling 55's fixture: the kept row's drawn `tread_tilt_max_deg` and a lip shallow enough that no
## hollow fault (b) comes before, and hides, a face in front (d).
const KEPT_TILT_DEG: float = 2.0
## Story 088: how near a tread's cut matches its record (a corner's float rounding), metres.
const SHORT_NEAR: float = 1e-4
## Story 088: the treads differ in length: their cuts span at least this share of `tread_short_max`.
const SHORT_SPREAD_SHARE: float = 0.5
## Story 088: a drawn riser faces down the flight (-x) at least this much; an open-side face out (-z).
const RISER_FACING: float = 0.7
const SIDE_FACING: float = 0.5
## Story 088: a riser's corners lie from its foot line to at most this along the run (its batter).
const RISER_BAT_MAX: float = 0.05
# How far under the tread it stands below an open-side face facing along the flight may reach: the
# side's top row (`row_step` 0.5 in the fixtures), where the riser's open end meets it (story 088 ruling 2).
const SIDE_FOLD_DROP: float = 0.5
const SHALLOW_LIP: float = 0.05
## The dirt fixture's wall: half its thickness, and how far either side of a dirt corner its face is
## looked for, metres (past the 0.34 m warp).
const DIRT_WALL_HALF: float = 0.4
const DIRT_LOOK: float = 1.0


# --- the stair -----------------------------------------------------------------------------------

func test_stair_risers_sum_to_the_rise_and_goings_to_the_run_within_5_mm() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	var record: Dictionary = builder.wear_record(&"flight")
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "the flight is built")
	assert_almost_eq(_sum(record["risers"]), RISE, SUM_TOLERANCE, "the risers sum to the rise")
	assert_almost_eq(_sum(record["goings"]), GOING * STEPS, SUM_TOLERANCE, "the goings sum to the run")


func test_stair_risers_vary_within_riser_spread_and_none_passes_the_climb_limit() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_stair(builder)
	var risers: PackedFloat64Array = builder.wear_record(&"flight")["risers"]
	# Assert
	var low: float = INF
	var high: float = -INF
	for riser: float in risers:
		low = minf(low, riser)
		high = maxf(high, riser)
	assert_le(high, knobs.riser_limit() + NEAR, "no riser over min(step_height, agent_max_climb) less riser_margin")
	assert_le(high - RISE / STEPS, knobs.riser_spread + NEAR, "the largest riser is inside the spread")
	assert_le(RISE / STEPS - low, knobs.riser_spread + NEAR, "the smallest riser is inside the spread")
	assert_ge(high - low, 0.005, "the risers vary")


func test_stair_with_riser_spread_0_has_risers_equal_within_5_mm() -> void:
	# Arrange: story 043's criterion as amended by story 087's lead ruling 2.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	knobs.riser_spread = 0.0
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_stair(builder)
	var risers: PackedFloat64Array = builder.wear_record(&"flight")["risers"]
	# Assert
	for riser: float in risers:
		assert_almost_eq(riser, RISE / STEPS, SUM_TOLERANCE, "every riser equal")


func test_a_riser_spread_past_the_limit_is_refused_by_name() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	knobs.riser_spread = 0.1
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	var made: int = _stair(builder)
	# Assert
	assert_eq(made, 0, "nothing is built")
	assert_eq(builder.errors().size(), 1, "one refusal: %s" % [builder.errors()])
	assert_true(builder.errors().size() == 1 and builder.errors()[0].contains("riser_spread"),
			"the refusal names the knob: %s" % [builder.errors()])


func test_no_riser_face_leans_forward_over_the_tread_below() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	# Assert
	var risers: int = 0
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		var n: Vector3 = t.facing().normalized()
		if absf(n.y) < WALKABLE_Y and n.dot(Vector3.LEFT) > 0.7:
			risers += 1
			assert_ge(n.y, -NEAR, "a riser face at %s leans back or stands plumb" % t.middle())
	assert_ge(risers, STEPS, "every riser has faces")


func test_no_tread_top_is_level() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	# Assert: the treads' up faces (on the walking line, off the lip) are not all dead level.
	var level: int = 0
	var tops: int = 0
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		var n: Vector3 = t.facing().normalized()
		if n.y > 0.9 and absf(t.middle().z - 5.0) < 0.5:
			tops += 1
			if n.y > 1.0 - 1e-7:
				level += 1
	assert_ge(tops, STEPS, "the treads have up faces")
	assert_le(float(level), float(tops) * 0.05, "almost no tread face is dead level")


# --- every face walkable or wall ---------------------------------------------------------------

func test_every_walkable_face_of_stair_paving_and_dirt_is_at_most_wear_slope_max() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_stair(builder)
	_paving(builder)
	builder.corner_dirt(&"foot_dirt", PackedVector3Array([Vector3(0, 0, 0), Vector3(12, 0, 0)]), Vector3.BACK)
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "every call is built")
	var walkable: int = 0
	for t: BuilderTriangle in builder.triangles():
		var n: Vector3 = t.facing().normalized()
		if n.y > WALKABLE_Y:
			walkable += 1
			assert_le(rad_to_deg(acos(n.y)), knobs.wear_slope_max_deg + 0.01,
					"%s's face at %s" % [t.call_name, t.middle()])
	assert_ge(walkable, 100, "the calls made walkable faces")


# --- the paving ---------------------------------------------------------------------------------

func test_paving_at_its_contact_stays_at_the_contact_height_within_a_joint() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_paving(builder)
	# Assert
	var inside: int = 0
	for t: BuilderTriangle in _made_by(builder, &"paving"):
		for p: Vector3 in [t.a, t.b, t.c]:
			if _contact_distance(p) <= 0.0:
				inside += 1
				assert_le(absf(p.y - FLOOR_Y), knobs.joint_depth + NEAR, "at the wall foot %s" % p)
	assert_ge(inside, 10, "the paving runs under the wall")


func test_paving_away_from_its_contacts_is_never_a_plane() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_paving(builder)
	# Assert: the up faces' corners past `contact_fade` spread in height.
	var low: float = INF
	var high: float = -INF
	for t: BuilderTriangle in _made_by(builder, &"paving"):
		if t.facing().normalized().y < 0.99:
			continue
		for p: Vector3 in [t.a, t.b, t.c]:
			if _contact_distance(p) > knobs.contact_fade:
				low = minf(low, p.y)
				high = maxf(high, p.y)
	assert_ge(high - low, 0.02, "the court rolls and its slabs settle")


func test_a_slab_beside_a_hole_draws_nothing_inside_the_hole() -> void:
	# Arrange: a threshold's hole in the middle of the court, as the gate passage is in the gate court.
	var hole: Rect2 = Rect2(4.0, 3.0, 3.0, 4.0)
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	builder.paving(SHADER, &"court", [COURT] as Array[Rect2], [hole] as Array[Rect2],
			[WALL, hole] as Array[Rect2], FLOOR_Y)
	# Assert: no face's middle, nor that middle moved 5 cm along its normal, is in the hole.
	var paving: Array[BuilderTriangle] = _made_by(builder, &"paving")
	for t: BuilderTriangle in paving:
		var lifted: Vector3 = t.middle() + t.facing().normalized() * 0.05
		for p: Vector3 in [t.middle(), lifted]:
			assert_false(hole.has_point(Vector2(p.x, p.z)), "a paving face at %s is in the hole" % p)
	# And the paving reaches the rim on all four sides: every point 1 cm outside the rim, every 5 cm
	# along it, lies under a drawn (not walked-only) paving face in plan. This replaced "at least 4
	# face middles within 5 cm of the rim", a count of thin faces, not of reach (story 087 ruling 39
	# (d)). Under ruling 39 (a) the roll is held level within `contact_fade` of the hole (a contact),
	# so a slab beside the hole takes the least bevel, `joint_width` / 2 = 0.045 m, where the old
	# fade's slope there widened it (0.048 m at `floor_roll` 0.08, 0.059 m at 0.32). The east sliver
	# (x 7.0 to 7.195) then has its top's edge at x 7.150, and its two rim faces' middles 0.05006 m
	# from the rim, 0.06 mm outside the band: the old fade counted 5, the ruled one 3 at any roll (0
	# included). The check below fails when a square rim edge stands 3 cm back from the hole.
	var sides: Array[Array] = [[hole.position, Vector2(hole.end.x, hole.position.y), Vector2.UP],
			[Vector2(hole.end.x, hole.position.y), hole.end, Vector2.RIGHT],
			[hole.end, Vector2(hole.position.x, hole.end.y), Vector2.DOWN],
			[Vector2(hole.position.x, hole.end.y), hole.position, Vector2.LEFT]]
	var uncovered: PackedVector2Array = PackedVector2Array()
	for side: Array in sides:
		var count: int = roundi(((side[1] as Vector2) - (side[0] as Vector2)).length() / 0.05)
		for k: int in range(1, count):
			var p: Vector2 = (side[0] as Vector2).lerp(side[1], float(k) / count) + (side[2] as Vector2) * 0.01
			var covered: bool = false
			for t: BuilderTriangle in paving:
				if not t.walked_only and _under(p, t):
					covered = true
					break
			if not covered:
				uncovered.append(p)
	assert_eq(uncovered, PackedVector2Array(), "the paving reaches the hole's rim on every side")


func test_corner_dirt_is_earth_and_stays_under_dirt_height_max() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	var made: int = builder.corner_dirt(&"foot_dirt", PackedVector3Array([Vector3(0, 0, 0), Vector3(12, 0, 0)]),
			Vector3.BACK)
	# Assert
	assert_ge(made, 4, "dirt was laid")
	for t: BuilderTriangle in _made_by(builder, &"corner_dirt"):
		assert_eq(t.ground_kind, &"earth", "dirt is earth")
		for p: Vector3 in [t.a, t.b, t.c]:
			assert_le(p.y, knobs.dirt_height_max + NEAR, "dirt at %s" % p)


# --- chance -------------------------------------------------------------------------------------

func test_the_same_seed_builds_the_same_triangles_and_another_seed_does_not() -> void:
	# Arrange
	var first: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 7)
	var again: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 7)
	var other: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 8)
	# Act
	for builder: PlaceBuilder in [first, again, other]:
		_stair(builder)
		_paving(builder)
	# Assert
	assert_eq(_points(first), _points(again), "the same seed builds the same")
	assert_ne(_points(first), _points(other), "another seed builds another")


func test_seed_names_lists_each_call_name() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	_paving(builder)
	builder.corner_dirt(&"foot_dirt", PackedVector3Array([Vector3(0, 0, 0), Vector3(12, 0, 0)]), Vector3.BACK)
	# Assert
	for seed_name: StringName in [&"flight", &"court", &"foot_dirt"]:
		assert_true(builder.seed_names().has(seed_name), "'%s' drew from seed_for" % seed_name)


# --- the knobs ----------------------------------------------------------------------------------

func test_wear_knobs_with_a_missing_field_are_refused_by_name() -> void:
	# Arrange
	var row: Dictionary = PlaceBuilderFixtures.WEAR_LARGEST.duplicate()
	row.erase("joint_depth")
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceWearKnobs = PlaceWearKnobs.from_dict(row, &"kept", problems)
	# Assert
	assert_true(knobs == null, "no knobs")
	assert_true(problems.size() == 1 and problems[0].contains("joint_depth"), "named: %s" % [problems])


func test_wear_knobs_with_an_unknown_or_out_of_range_field_are_refused_by_name() -> void:
	# Arrange
	var row: Dictionary = PlaceBuilderFixtures.WEAR_LARGEST.duplicate()
	row["joint_bevel"] = 1.0
	row["chip_share"] = 1.5
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceWearKnobs = PlaceWearKnobs.from_dict(row, &"kept", problems)
	# Assert
	assert_true(knobs == null, "no knobs")
	assert_eq(problems.size(), 2, "two lines: %s" % [problems])
	assert_true(" ".join(problems).contains("joint_bevel") and " ".join(problems).contains("chip_share"),
			"both named: %s" % [problems])


func test_a_worn_call_with_no_wear_knobs_is_refused() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	# Act
	var made: int = _stair(builder)
	# Assert
	assert_eq(made, 0, "nothing built")
	assert_eq(builder.errors().size(), 1, "one refusal: %s" % [builder.errors()])


# --- helpers ------------------------------------------------------------------------------------

func _builder(knobs: PlaceWearKnobs, place_seed: int = 7) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"outside", [AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.set_wear(knobs)
	return builder


func _stair(builder: PlaceBuilder) -> int:
	return builder.stair(SHADER, &"flight", Vector3(20.0, 0.0, 5.0), Vector3.RIGHT, RISE, STEPS, GOING, WIDTH,
			Vector3.BACK)


func _paving(builder: PlaceBuilder) -> int:
	return builder.paving(SHADER, &"court", [COURT] as Array[Rect2], [] as Array[Rect2], [WALL] as Array[Rect2],
			FLOOR_Y)


func _made_by(builder: PlaceBuilder, call_name: StringName) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == call_name:
			out.append(t)
	return out


func _contact_distance(p: Vector3) -> float:
	var at: Vector2 = Vector2(p.x, p.z)
	return at.distance_to(at.clamp(WALL.position, WALL.end))


func _points(builder: PlaceBuilder) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in builder.triangles():
		out.append_array(PackedVector3Array([t.a, t.b, t.c]))
	return out


static func _sum(values: PackedFloat64Array) -> float:
	var total: float = 0.0
	for value: float in values:
		total += value
	return total


# --- the walked surface (story 087 rulings 14 and 16; ADR-0001 Amendment 2026-12-14 (e)) ---------

## The fixture's drawn floor for the walked tests: 0.5 m squares from 0 to 6 m, drawn only.
const DRAWN_STEP: float = 0.5
const DRAWN_SIZE: int = 12
## A wall that shades part of the floor, so the light under the walked quad is not one value.
const SHADE_LO: Vector3 = Vector3(3.0, 0.0, -1.0)
const SHADE_HI: Vector3 = Vector3(3.5, 3.0, 7.0)
## The walked quad's corners stand this far above the drawn floor (under `proxy_above_max`).
const WALKED_LIFT: float = 0.01
## The bake's cell and chunk figures for the fixture.
const CELL: float = 64.0
const CHUNK_CAP: int = 2500
const PLACE_CAP: int = 1000000
## One step of `face_light`, 1 in 255.
const ONE_STEP: int = 1


func test_the_proxy_block_with_a_missing_field_is_refused_by_name() -> void:
	# Arrange
	var block: Dictionary = PlaceBuilderFixtures.WEAR_PROXY.duplicate()
	block.erase("proxy_face_back_max")
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var ok: bool = PlaceWearKnobs.proxy_from_dict(block, PlaceBuilderFixtures.wear_knobs(), problems)
	# Assert
	assert_false(ok, "the block is refused")
	assert_true(" ".join(problems).contains("proxy_face_back_max"), "the missing field is named: %s" % [problems])


func test_the_proxy_block_with_an_unknown_or_negative_field_is_refused_by_name() -> void:
	# Arrange
	var block: Dictionary = PlaceBuilderFixtures.WEAR_PROXY.duplicate()
	block["proxy_above_max"] = -0.01
	block["proxy_sideways"] = 0.1
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var ok: bool = PlaceWearKnobs.proxy_from_dict(block, PlaceBuilderFixtures.wear_knobs(), problems)
	# Assert
	assert_false(ok, "the block is refused")
	var text: String = " ".join(problems)
	assert_true(text.contains("proxy_above_max") and text.contains("proxy_sideways"), "both are named: %s" % [problems])


func test_the_shipped_file_carries_the_rulings_proxy_figures() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems)
	# Assert
	assert_eq(problems, PackedStringArray(), "the file reads")
	assert_almost_eq(knobs.proxy_above_max, 0.015, NEAR, "proxy_above_max (ruling 14)")
	assert_almost_eq(knobs.proxy_below_max, 0.03, NEAR, "proxy_below_max")
	assert_almost_eq(knobs.proxy_hollow_width_max, 0.10, NEAR, "proxy_hollow_width_max")
	assert_almost_eq(knobs.proxy_face_back_max, 0.10, NEAR, "proxy_face_back_max")
	assert_almost_eq(knobs.proxy_tread_tilt_max_deg, 1.0, NEAR, "proxy_tread_tilt_max_deg")
	assert_almost_eq(knobs.proxy_light_reach, 0.10, NEAR, "proxy_light_reach (Amendment (e) 2)")


func test_a_walked_quad_is_walked_only_with_the_current_ground_kind() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	builder.ground(&"earth")
	# Act
	var made: int = builder.walked_quad(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1), Vector3.UP)
	# Assert
	assert_eq(made, 2, "two triangles")
	for tri: BuilderTriangle in builder.triangles():
		assert_true(tri.walked_only and tri.solid, "walked only, and it collides")
		assert_eq(tri.ground_kind, &"earth", "the ground kind from ground()")
		assert_ge(tri.facing().y, 0.99, "it faces toward")
		assert_false(PlaceLightBake.shades(tri, builder.parts()), "not in the light's scene")
		assert_false(PlaceCellWriter.draws(tri), "in no cell mesh")


func test_a_walked_quad_is_in_a_collision_chunk_and_the_nav_faces_and_the_drawn_floor_is_not() -> void:
	# Arrange
	var builder: PlaceBuilder = _walked_place()
	# Act
	var baked: Dictionary = _walked_bake(builder)
	var collision: PlaceCollisionBake = baked["collision"]
	# Assert
	assert_eq(baked["problems"], PackedStringArray(), "the walked light finds the drawn floor")
	var walked: int = 0
	var drawn_floor: int = 0
	for sources: PackedInt32Array in collision.face_sources:
		for s: int in sources:
			var tri: BuilderTriangle = builder.triangles()[s]
			walked += 1 if tri.walked_only else 0
			drawn_floor += 1 if tri.call_name == &"quad" and tri.facing().y > WALKABLE_Y else 0
	assert_ge(walked, 1, "the walked quad is in a collision chunk")
	assert_eq(drawn_floor, 0, "the drawn-only floor is not")
	var faces: PackedVector3Array = PlaceNavBake.ground_faces(builder.triangles())
	assert_true(faces.has(Vector3(1.0, WALKED_LIFT, 1.0)), "the walked quad is in navigation's faces")
	assert_false(faces.has(Vector3(0.0, 0.0, 0.0)), "the drawn-only floor is not")


func test_the_weld_never_splits_a_drawn_triangle_at_a_walked_vertex() -> void:
	# Arrange: a walked vertex lies on a drawn edge's middle.
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(2, 0, 2), Vector3(0, 0, 2), Vector3.UP, false)
	builder.walked_tri(Vector3(1, 0, 0), Vector3(1, 0, -1), Vector3(2, 0, -1), Vector3.UP)
	# Act
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	# Assert
	assert_eq(mesh.triangle_count(), 3, "the drawn quad stays two triangles and the walked one is whole")
	assert_eq(mesh.t_splits, 0, "no T-junction across the two kinds")


func test_the_worn_stairs_drawn_faces_meet_with_no_crack_the_open_edge_check_names() -> void:
	# Arrange: the fixture flight with its line wander (story 087 ruling 40 (d): riser feet split at
	# the riser's columns over tread backs split at their own, and open-side strips of different row
	# counts on one shared column, left 45 cracks 0 to 0.6 mm wide in the gate court's stair).
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	_stair(builder)
	var triangles: Array[BuilderTriangle] = builder.triangles()
	# Act
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	var cracks: PackedStringArray = PackedStringArray()
	for line: String in PlaceOpenEdges.faults(mesh, triangles):
		if line.contains("stair"):
			cracks.append(line)
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "the flight is built")
	assert_eq(cracks.size(), 0, "no crack in the flight's drawn faces: %s" % "\n".join(cracks.slice(0, 5)))


func test_a_walked_quads_face_light_is_the_drawn_surfaces_light_under_it_within_1_in_255() -> void:
	# Arrange
	var builder: PlaceBuilder = _walked_place()
	# Act
	var baked: Dictionary = _walked_bake(builder)
	var mesh: BakeMesh = baked["mesh"]
	var collision: PlaceCollisionBake = baked["collision"]
	# Assert
	var checked: int = 0
	var varied: Dictionary[int, bool] = {}
	for c: int in collision.chunks.size():
		var faces: PackedVector3Array = collision.shapes[c].get_faces()
		for f: int in collision.face_sources[c].size():
			if not builder.triangles()[collision.face_sources[c][f]].walked_only:
				continue
			for k: int in 3:
				var p: Vector3 = faces[f * 3 + k]
				var want: PackedByteArray = _drawn_light_at(mesh, builder.triangles(), Vector3(p.x, 0.0, p.z))
				var got: PackedByteArray = collision.chunks[c].face_light.slice((f * 3 + k) * 4, (f * 3 + k) * 4 + 4)
				assert_eq(want.size(), 4, "a drawn corner under (%.2f, %.2f)" % [p.x, p.z])
				for ch: int in 4:
					assert_le(absi(int(got[ch]) - int(want[ch])), ONE_STEP, "channel %d at (%.2f, %.2f)" % [ch, p.x, p.z])
				varied[int(got[0])] = true
				checked += 1
	assert_ge(checked, 1, "walked corners were checked")
	assert_ge(varied.size(), 2, "the light under the walked quad is not one value (the wall shades part)")


func test_a_walked_corner_with_no_drawn_surface_under_it_fails_by_call_and_position() -> void:
	# Arrange: the walked quad runs 1 m past the drawn floor.
	var builder: PlaceBuilder = _walked_place(Vector2(DRAWN_STEP * DRAWN_SIZE + 1.0, 5.0))
	# Act
	var baked: Dictionary = _walked_bake(builder)
	# Assert
	var text: String = " ".join(baked["problems"])
	var label: String = builder.triangles().back().call_label()
	assert_true(text.contains(label) and text.contains("7.00"), "the call (%s) and the position are named: %s" % [label, text])


# A drawn-only floor of 0.5 m squares, a shading wall, and one walked quad from (1, 1) to `far`
# (corners on the drawn grid) `WALKED_LIFT` above it.
func _walked_place(far: Vector2 = Vector2(5.0, 5.0)) -> PlaceBuilder:
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	for i: int in DRAWN_SIZE:
		for j: int in DRAWN_SIZE:
			var x: float = i * DRAWN_STEP
			var z: float = j * DRAWN_STEP
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + DRAWN_STEP, 0, z), Vector3(x + DRAWN_STEP, 0, z + DRAWN_STEP),
					Vector3(x, 0, z + DRAWN_STEP), Vector3.UP, false)
	builder.box(SHADER, SHADE_LO, SHADE_HI, true, 0.0)
	builder.walked_quad(Vector3(1, WALKED_LIFT, 1), Vector3(far.x, WALKED_LIFT, 1), Vector3(far.x, WALKED_LIFT, far.y),
			Vector3(1, WALKED_LIFT, far.y), Vector3.UP)
	return builder


# Welds, cuts and lights `builder`'s triangles, gives the walked corners their light, and builds
# collision: {mesh, collision, problems}.
func _walked_bake(builder: PlaceBuilder) -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL)
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(135.0, 30.0),
			PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems))
	light.set_scene(triangles, builder.parts())
	light.bake(mesh, triangles)
	PlaceWalkedLight.fill(mesh, triangles, PlaceBuilderFixtures.wear_knobs().proxy_light_reach,
			PlaceBuilderFixtures.wear_knobs().proxy_face_back_max, problems)
	var collision: PlaceCollisionBake = PlaceCollisionBake.new(CELL, CHUNK_CAP, PLACE_CAP, PlaceBuilderFixtures.ground_kinds())
	collision.build(mesh, triangles)
	return {"mesh": mesh, "collision": collision, "problems": problems}


# The `face_light` bytes of the drawn floor's corner at `p` (rgb light halved, a `s`), or empty.
func _drawn_light_at(mesh: BakeMesh, triangles: Array[BuilderTriangle], p: Vector3) -> PackedByteArray:
	for i: int in mesh.corners.size():
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if tri.walked_only or tri.call_name != &"quad" or mesh.positions[mesh.corners[i]].distance_to(p) > NEAR:
			continue
		var l: Color = mesh.corner_light(i)
		return PackedByteArray([roundi(minf(l.r * 0.5, 1.0) * 255.0), roundi(minf(l.g * 0.5, 1.0) * 255.0),
				roundi(minf(l.b * 0.5, 1.0) * 255.0), roundi(mesh.corner_share[i] * 255.0)])
	return PackedByteArray()


# --- the walked flight, the walked floor and drawn-only detail (story 087 rulings 17 to 20) -------

## A walked tread's normals agree within this (one plane a tread; the line wander moves corners in
## plan by up to `line_wander`, which on a 1 degree tread moves a height by under 1 mm).
const PLANE_DEG: float = 0.2
## A walked riser is plumb: its normal's y at most this.
const PLUMB_Y: float = 1e-3
## Edge keys: positions rounded to this, metres.
const KEY_STEP: float = 1e-4


func test_the_stairs_drawn_faces_are_drawn_only_and_its_walked_flight_collides() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	# Assert
	var walked: int = 0
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		if t.walked_only:
			walked += 1
		else:
			assert_false(t.solid, "a drawn stair face at %s is drawn only" % t.middle())
	assert_ge(walked, STEPS * 4, "the walked flight has treads, risers and a side")


func test_each_walked_tread_is_one_plane_tilted_at_most_proxy_tread_tilt_max() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_stair(builder)
	var risers: PackedFloat64Array = builder.wear_record(&"flight")["risers"]
	# Assert
	var normals: Dictionary[int, Vector3] = {}
	var tilted: int = 0
	for t: BuilderTriangle in _walked_walkable(builder, &"stair"):
		var n: Vector3 = t.facing().normalized()
		assert_le(rad_to_deg(acos(n.y)), knobs.proxy_tread_tilt_max_deg + 0.01, "a walked tread at %s" % t.middle())
		tilted += 1 if n.y < 1.0 - 1e-9 else 0
		var tread: int = _tread_of(risers, t.middle().y)
		if not normals.has(tread):
			normals[tread] = n
		assert_le(rad_to_deg(normals[tread].angle_to(n)), PLANE_DEG, "tread %d is one plane at %s" % [tread, t.middle()])
	assert_eq(normals.size(), STEPS, "every tread has a walked top")
	assert_ge(tilted, 1, "the walked treads keep a small tilt")


func test_each_walked_riser_is_plumb_on_its_drawn_risers_foot_line() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_stair(builder)
	# Assert
	var risers: int = 0
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		var n: Vector3 = t.facing().normalized()
		if t.walked_only and n.dot(Vector3.LEFT) > 0.7:
			risers += 1
			assert_le(absf(n.y), PLUMB_Y, "a walked riser at %s is plumb" % t.middle())
	assert_ge(risers, STEPS * 2, "every riser has walked faces")


func test_the_worn_stair_and_paving_fit_their_walked_surface() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	_stair(builder)
	_paving(builder)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "both calls are built")
	assert_eq(fit["faults"], PackedStringArray(), "the drawn stone fits the walked surface")
	assert_eq((fit["lines"] as PackedStringArray).size(), 2, "one report line a call: %s" % [fit["lines"]])


## Story 087 ruling 49 (a): at the fixtures' full `line_wander` (0.10 m), the stair's drawn stone keeps
## to ADR-0001 (e) on every seed: the lip's hollow stays under `proxy_hollow_width_max` (b) and no drawn
## face stands in front of its walked face (d). Read at both lip backs the shipped rows use (0.09 and
## the fixtures' 0.095), on the world-measure fixture's flight (foot at z 9), where seeds 1 and 3 showed
## both faults on ruling 48's run.
func test_the_stair_at_full_line_wander_keeps_its_hollows_narrow_and_no_face_in_front() -> void:
	for lip_back: float in WANDER_LIP_BACKS:
		for place_seed: int in WANDER_SEEDS:
			# Arrange
			var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
			knobs.lip_wear_back = lip_back
			var builder: PlaceBuilder = _builder(knobs, place_seed)
			builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
			# Act
			var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
			# Assert
			assert_eq(builder.errors(), PackedStringArray(), "the flight builds (seed %d, lip back %.3f)" % [place_seed, lip_back])
			assert_eq(fit["faults"], PackedStringArray(), "the drawn stair fits its walked surface (seed %d, lip back %.3f)"
					% [place_seed, lip_back])


## Story 087 ruling 53: at the kept row's `lip_wear_band` (0.4) the top tread's walked columns start
## further from its open edge, and the walked far end's open bay below them runs on a longer chord
## than the drawn far end's columns between them. Every drawn far-end corner, at every row from the
## sunk foot up, stands no more than proxy fit's `FRONT_SLACK` in front of the walked far end, read
## along the run (seed 2 showed 0.0055 m on ruling 53's run).
func test_the_stairs_far_end_stands_on_its_walked_far_end_at_every_row_with_the_kept_band() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
		knobs.lip_wear_band = KEPT_LIP_BAND
		var builder: PlaceBuilder = _builder(knobs, place_seed)
		builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		# Act
		var walked_end: Array[BuilderTriangle] = []
		var drawn_end: Array[BuilderTriangle] = []
		for t: BuilderTriangle in _made_by(builder, &"stair"):
			if t.facing().normalized().dot(Vector3.RIGHT) < FAR_END_FACING or t.middle().x < WANDER_FOOT.x + STEPS * GOING - FAR_END_LOOK:
				continue
			(walked_end if t.walked_only else drawn_end).append(t)
		# Assert
		assert_eq(builder.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		assert_ge(walked_end.size(), 1, "the walked far end is found (seed %d)" % place_seed)
		assert_ge(drawn_end.size(), 1, "the drawn far end is found (seed %d)" % place_seed)
		var worst: float = -INF
		var worst_at: Vector3 = Vector3.ZERO
		for t: BuilderTriangle in drawn_end:
			for p: Vector3 in [t.a, t.b, t.c]:
				var front: float = _in_front_along_x(p, walked_end)
				if front > worst:
					worst = front
					worst_at = p
		assert_le(worst, PlaceProxyFit.FRONT_SLACK, "the drawn far end at %s stands %.4f m in front of the walked one (seed %d)"
				% [worst_at, worst, place_seed])


## Story 087 ruling 55: on the kept row at `lip_wear_band` 0.4 and a drawn tilt of 2.0, seed 1's
## flight drew a face at tread 7's open edge, by the riser above, 0.059 m in front of its walked face
## (proxy fit (d)), at every lip from 0.062 m down to 0.010 m. On every seed of the wander fixture the
## kept row's flight fits its walked surface, the lip set shallow so no hollow fault hides a (d).
func test_the_kept_rows_flight_at_the_kept_band_and_tilt_draws_no_face_in_front_on_any_seed() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems)
		knobs.lip_wear_band = KEPT_LIP_BAND
		knobs.tread_tilt_max_deg = KEPT_TILT_DEG
		knobs.lip_wear_depth = SHALLOW_LIP
		var builder: PlaceBuilder = _builder(knobs, place_seed)
		builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		# Act
		var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
		# Assert
		assert_eq(problems, PackedStringArray(), "the kept row reads")
		assert_eq(builder.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		assert_eq(fit["faults"], PackedStringArray(), "the kept row's drawn stair fits its walked surface (seed %d)" % place_seed)


## Story 088 criterion 2 (ADR-0001 (e)): `tread_short_max` cuts the drawn treads only. On every seed of
## the wander fixture, the walked flight built at the fixtures' largest `tread_short_max` is the walked
## flight built at 0, corner for corner: the walked treads stay full length.
func test_the_walked_flight_is_the_same_at_any_tread_short_max() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var full_knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
		full_knobs.tread_short_max = 0.0
		var full: PlaceBuilder = _builder(full_knobs, place_seed)
		var cut: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), place_seed)
		# Act
		for builder: PlaceBuilder in [full, cut]:
			builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		# Assert
		assert_true(PlaceBuilderFixtures.wear_knobs().tread_short_max > 0.0, "the fixtures cut treads short")
		assert_eq(cut.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		var was: PackedVector3Array = _walked_corners(full, &"stair", false)
		var now: PackedVector3Array = _walked_corners(cut, &"stair", false)
		assert_eq(now.size(), was.size(), "as many walked corners (seed %d)" % place_seed)
		var worst: float = 0.0
		var worst_at: Vector3 = Vector3.ZERO
		for k: int in mini(was.size(), now.size()):
			if was[k].distance_to(now[k]) > worst:
				worst = was[k].distance_to(now[k])
				worst_at = was[k]
		assert_le(worst, NEAR, "the walked corner at %s moved %.4f m (seed %d)" % [worst_at, worst, place_seed])


## Story 088 criterion 3: at the fixtures' largest `tread_short_max`, each drawn tread's open edge is
## its full-length edge cut short by its own figure in the record, never by more than
## `tread_short_max`, and the figures differ; every open-edge corner of every tread is a corner of the
## open side, and every riser's open end (its top, and its foot above the first) is a corner of the
## open side within the weld. Read with no line wander, so a tread's open edge runs along x.
func test_each_tread_ends_at_its_own_length_and_the_open_side_and_riser_ends_follow_it() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var full_knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
		full_knobs.line_wander = 0.0
		full_knobs.tread_short_max = 0.0
		var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
		knobs.line_wander = 0.0
		var full: PlaceBuilder = _builder(full_knobs, place_seed)
		var cut: PlaceBuilder = _builder(knobs, place_seed)
		# Act
		for builder: PlaceBuilder in [full, cut]:
			builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		# Assert
		assert_eq(cut.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		var record: Dictionary = cut.wear_record(&"flight")
		var short: PackedFloat64Array = record["short"]
		var fronts: PackedFloat64Array = PackedFloat64Array([0.0])
		for going: float in record["goings"]:
			fronts.append(fronts[fronts.size() - 1] + going)
		var was: PackedFloat64Array = _open_z(full, fronts)
		var now: PackedFloat64Array = _open_z(cut, fronts)
		assert_eq(short.size(), STEPS, "one figure a tread (seed %d)" % place_seed)
		var least: float = INF
		var most: float = -INF
		for i: int in mini(short.size(), STEPS):
			least = minf(least, short[i])
			most = maxf(most, short[i])
			assert_le(short[i], knobs.tread_short_max + NEAR, "tread %d's cut is inside tread_short_max (seed %d)" % [i, place_seed])
			assert_almost_eq(now[i] - was[i], short[i], SHORT_NEAR, "tread %d ends at its own length (seed %d)" % [i, place_seed])
		assert_ge(most - least, knobs.tread_short_max * SHORT_SPREAD_SHARE, "the treads differ in length (seed %d)" % place_seed)
		var side: Dictionary[Vector3i, bool] = {}
		var risers: Array[PackedVector3Array] = []
		for i: int in STEPS:
			risers.append(PackedVector3Array())
		for t: BuilderTriangle in _made_by(cut, &"stair"):
			if t.walked_only:
				continue
			var n: Vector3 = t.facing().normalized()
			if n.dot(Vector3.FORWARD) > SIDE_FACING:
				for p: Vector3 in [t.a, t.b, t.c]:
					side[Vector3i((p / PlaceWeld.LEAST).round())] = true
			elif n.dot(Vector3.LEFT) > RISER_FACING:
				for p: Vector3 in [t.a, t.b, t.c]:
					var i: int = _riser_of(fronts, p.x - WANDER_FOOT.x)
					if i >= 0:
						risers[i].append(p)
		for p: Vector3 in _open_corners(cut, fronts, now):
			assert_true(_on_side(side, p), "the tread's open corner at %s is a corner of the open side (seed %d)" % [p, place_seed])
		for i: int in STEPS:
			var top: Vector3 = Vector3.INF
			var low: Vector3 = Vector3.INF
			for p: Vector3 in risers[i]:
				var at_foot: bool = absf(p.x - WANDER_FOOT.x - fronts[i]) < SHORT_NEAR
				if at_foot and p.z < low.z:
					low = p
				elif not at_foot and p.z < top.z:
					top = p
			assert_true(top != Vector3.INF and _on_side(side, top), "riser %d's open top %s meets the open side (seed %d)" % [i, top, place_seed])
			if i > 0:
				assert_true(low != Vector3.INF and _on_side(side, low), "riser %d's open foot %s meets the open side (seed %d)" % [i, low, place_seed])


## Story 088 criterion 1, in the builder: at the fixtures' largest `tread_short_max`, on every seed of
## the wander fixture, the flight's drawn faces leave no crack the open-edge check names and the drawn
## stair fits its walked surface (ADR-0001 (e), every rule).
func test_the_flight_at_the_largest_tread_short_max_has_no_crack_and_fits_on_every_seed() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
		var builder: PlaceBuilder = _builder(knobs, place_seed)
		builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		var triangles: Array[BuilderTriangle] = builder.triangles()
		# Act
		var cracks: PackedStringArray = PackedStringArray()
		for line: String in PlaceOpenEdges.faults(PlaceWeld.weld(triangles), triangles):
			if line.contains("stair"):
				cracks.append(line)
		var fit: Dictionary = PlaceProxyFit.check(triangles, knobs)
		# Assert
		assert_eq(builder.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		assert_eq(cracks, PackedStringArray(), "no crack in the flight (seed %d)" % place_seed)
		assert_eq(fit["faults"], PackedStringArray(), "the drawn stair fits its walked surface (seed %d)" % place_seed)


## Story 088 ruling 2: where a cut tread's open-side strip meets its neighbour's, the open side
## steps by the difference of their cuts. Below the strip's top row that step is lofted along the run,
## so no drawn face facing along the flight (a sliver 0.011 to 0.018 m across, sky-lit darker than the
## side, a dark hairline from the court) runs down the open side more than `SIDE_FOLD_DROP` under the
## tread it stands below. Risers, chip ends and the far end are not on the open side's face.
func test_no_open_side_face_facing_along_the_flight_runs_down_below_its_treads_top_row() -> void:
	for place_seed: int in WANDER_SEEDS:
		# Arrange
		var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), place_seed)
		# Act
		builder.stair(SHADER, &"flight", WANDER_FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK)
		# Assert
		assert_eq(builder.errors(), PackedStringArray(), "the flight builds (seed %d)" % place_seed)
		var record: Dictionary = builder.wear_record(&"flight")
		var fronts: PackedFloat64Array = PackedFloat64Array([0.0])
		for going: float in record["goings"]:
			fronts.append(fronts[fronts.size() - 1] + going)
		var tops: PackedFloat64Array = PackedFloat64Array()
		for riser: float in record["risers"]:
			tops.append((tops[tops.size() - 1] if tops.size() > 0 else 0.0) + riser)
		var worst: float = 0.0
		var at: Vector3 = Vector3.ZERO
		for t: BuilderTriangle in _made_by(builder, &"stair"):
			var n: Vector3 = t.facing().normalized()
			if t.walked_only or absf(n.x) <= SIDE_FACING or absf(n.y) >= WALKABLE_Y:
				continue
			var u: float = t.middle().x - WANDER_FOOT.x
			if u >= fronts[STEPS] - RISER_BAT_MAX:
				continue
			var i: int = 0
			while i < STEPS and fronts[i + 1] <= u:
				i += 1
			var floor_y: float = tops[i - 1] if i > 0 else -WornStone.STAIR_SINK
			if floor_y - t.middle().y > worst:
				worst = floor_y - t.middle().y
				at = t.middle()
		assert_le(worst, SIDE_FOLD_DROP, "no face along the flight runs down the open side, deepest %.3f m under its tread at %s (seed %d)" % [worst, at, place_seed])


# Each tread's drawn open edge: the least z of its drawn walkable corners, a tread's corners being those
# along the run past its riser's foot line up to its back edge (`fronts` from the foot).
func _open_z(builder: PlaceBuilder, fronts: PackedFloat64Array) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	out.resize(STEPS)
	out.fill(INF)
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		if t.walked_only or t.facing().normalized().y <= WALKABLE_Y:
			continue
		for p: Vector3 in [t.a, t.b, t.c]:
			var i: int = _tread_along(fronts, p.x - WANDER_FOOT.x)
			if i >= 0:
				out[i] = minf(out[i], p.z)
	return out


# The drawn walkable corners on each tread's open edge (`open_z`).
func _open_corners(builder: PlaceBuilder, fronts: PackedFloat64Array, open_z: PackedFloat64Array) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in _made_by(builder, &"stair"):
		if t.walked_only or t.facing().normalized().y <= WALKABLE_Y:
			continue
		for p: Vector3 in [t.a, t.b, t.c]:
			var i: int = _tread_along(fronts, p.x - WANDER_FOOT.x)
			if i >= 0 and absf(p.z - open_z[i]) < SHORT_NEAR:
				out.append(p)
	return out


# The tread a drawn walkable corner `u` along the run lies on, or -1.
static func _tread_along(fronts: PackedFloat64Array, u: float) -> int:
	for i: int in fronts.size() - 1:
		if u > fronts[i] + NEAR and u <= fronts[i + 1] + NEAR:
			return i
	return -1


# The riser a drawn riser corner `u` along the run belongs to (its foot line to its batter), or -1.
static func _riser_of(fronts: PackedFloat64Array, u: float) -> int:
	for i: int in fronts.size() - 1:
		if u >= fronts[i] - NEAR and u <= fronts[i] + RISER_BAT_MAX:
			return i
	return -1


static func _on_side(side: Dictionary[Vector3i, bool], p: Vector3) -> bool:
	return side.has(Vector3i((p / PlaceWeld.LEAST).round()))


# How far drawn corner `p` stands in front (+x) of the walked faces `walked` on its line along x, or
# -INF when the line meets none.
static func _in_front_along_x(p: Vector3, walked: Array[BuilderTriangle]) -> float:
	var front: float = -INF
	var from: Vector3 = p + Vector3.RIGHT * FAR_END_LOOK
	for t: BuilderTriangle in walked:
		var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.LEFT, t.a, t.b, t.c)
		if hit != null:
			front = maxf(front, p.x - (hit as Vector3).x)
	return front


func test_the_pavings_drawn_slabs_are_drawn_only_and_its_walked_floor_is_one_surface() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_paving(builder)
	# Assert: every walked edge is shared by two walked triangles or lies on the court's outer edge.
	var uses: Dictionary[String, int] = {}
	var walked: Array[BuilderTriangle] = []
	for t: BuilderTriangle in _made_by(builder, &"paving"):
		if not t.walked_only:
			assert_false(t.solid, "a drawn slab face at %s is drawn only" % t.middle())
			continue
		walked.append(t)
		for pair: Array in [[t.a, t.b], [t.b, t.c], [t.c, t.a]]:
			var key: String = _edge_key(pair[0], pair[1])
			uses[key] = uses.get(key, 0) + 1
	assert_ge(walked.size(), 100, "the paving has a walked floor")
	for t: BuilderTriangle in walked:
		for pair: Array in [[t.a, t.b], [t.b, t.c], [t.c, t.a]]:
			if uses[_edge_key(pair[0], pair[1])] == 1:
				assert_true(_on_court_edge(pair[0]) and _on_court_edge(pair[1]),
						"the walked edge %s to %s is shared or on the court's edge" % [pair[0], pair[1]])


func test_the_walked_floor_meets_its_contact_exactly_and_no_walked_face_passes_wear_slope_max() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_paving(builder)
	# Assert
	var inside: int = 0
	for t: BuilderTriangle in _walked_walkable(builder, &"paving"):
		assert_le(rad_to_deg(acos(t.facing().normalized().y)), knobs.wear_slope_max_deg + 0.01, "at %s" % t.middle())
		for p: Vector3 in [t.a, t.b, t.c]:
			if _contact_distance(p) <= 0.0:
				inside += 1
				assert_almost_eq(p.y, FLOOR_Y, NEAR, "the walked floor at the wall foot %s" % p)
	assert_ge(inside, 10, "the walked floor runs under the wall")


func test_a_walked_floor_face_past_wear_slope_max_is_refused_by_name() -> void:
	# Arrange
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	knobs.wear_slope_max_deg = 2.0
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_paving(builder)
	# Assert
	var text: String = " ".join(builder.errors())
	assert_true(text.contains("wear_slope_max_deg") and text.contains("court"), "refused by name: %s" % text)


func test_the_walked_floor_is_the_roll_alone_whatever_the_slabs_settle_sink_or_break() -> void:
	# Arrange: the same court with every slab figure at 0.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var still: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	still.slab_settle = 0.0
	still.slab_tilt_max_deg = 0.0
	still.sunk_share = 0.0
	still.broken_share = 0.0
	var worn: PlaceBuilder = _builder(knobs)
	var plain: PlaceBuilder = _builder(still)
	# Act
	_paving(worn)
	_paving(plain)
	# Assert (ruling 31): no per-slab point, no joint; the walked floor does not see the slabs.
	var a: PackedVector3Array = _walked_corners(worn, &"paving")
	var b: PackedVector3Array = _walked_corners(plain, &"paving")
	assert_eq(a.size(), b.size(), "the same walked floor")
	for k: int in mini(a.size(), b.size()):
		assert_le(a[k].distance_to(b[k]), NEAR, "walked corner %d at %s" % [k, a[k]])


func test_the_walked_floor_is_a_regular_row_step_grid_over_the_court() -> void:
	# Arrange
	var step: float = PlaceBuilderFixtures.knobs().row_step
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	_paving(builder)
	# Assert: the court's edges are on the grid, so every corner sits on a multiple of row_step.
	for p: Vector3 in _walked_corners(builder, &"paving"):
		assert_almost_eq(fposmod(p.x - COURT.position.x + step * 0.5, step), step * 0.5, NEAR * 10, "x of %s" % p)
		assert_almost_eq(fposmod(p.z - COURT.position.y + step * 0.5, step), step * 0.5, NEAR * 10, "z of %s" % p)
	var cells: int = roundi(COURT.size.x / step) * roundi(COURT.size.y / step)
	assert_eq(_walked_walkable(builder, &"paving").size(), 2 * cells, "two triangles a grid cell")


func test_drawn_slabs_settle_inside_the_proxy_limits_and_the_record_gives_the_clamped_figures() -> void:
	# Arrange: settle past the limits and every slab sunk past proxy_below_max.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	knobs.slab_settle = 0.04
	knobs.sunk_share = 1.0
	knobs.sunk_depth = 0.08
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_paving(builder)
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	var record: Dictionary = builder.wear_record(&"court")
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "built")
	assert_eq(fit["faults"], PackedStringArray(), "every drawn top fits the walked roll")
	assert_almost_eq(float(record["sunk_depth"]), knobs.proxy_below_max, NEAR, "sunk_depth clamped to proxy_below_max")
	assert_ge(int(record["settle_shrunk"]), 1, "the fit shrank some slab's settle: %s" % [record])
	for figures: Dictionary in (fit["worst"] as Dictionary).values():
		assert_le(figures["above"], knobs.proxy_above_max + 1e-4, "above")
		assert_le(figures["below"], knobs.proxy_below_max + 1e-4, "below")


func test_the_walked_flights_open_side_is_one_straight_line_in_plan() -> void:
	# Arrange: no line wander, so the line is straight in the world too.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	knobs.line_wander = 0.0
	var builder: PlaceBuilder = _builder(knobs)
	# Act
	_stair(builder)
	# Assert (ruling 31): the open edge of every walked tread on one line, no per-tread column.
	var open: Dictionary[int, Vector3] = {}
	for p: Vector3 in _walked_corners(builder, &"stair", true):
		var key: int = roundi(p.x / KEY_STEP)
		if not open.has(key) or p.z < open[key].z:
			open[key] = p
	var keys: Array[int] = open.keys()
	keys.sort()
	var first: Vector3 = open[keys[0]]
	var last: Vector3 = open[keys[keys.size() - 1]]
	assert_ge(keys.size(), STEPS + 1, "every tread has an open edge")
	for key: int in keys:
		var p: Vector3 = open[key]
		var on_line: float = lerpf(first.z, last.z, (p.x - first.x) / (last.x - first.x))
		assert_almost_eq(p.z, on_line, 1e-4, "the open corner at %s is on the line" % p)


func test_corner_dirt_is_drawn_only() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	# Act
	builder.corner_dirt(&"foot_dirt", PackedVector3Array([Vector3(0, 0, 0), Vector3(12, 0, 0)]), Vector3.BACK)
	# Assert
	var dirt: Array[BuilderTriangle] = _made_by(builder, &"corner_dirt")
	assert_ge(dirt.size(), 4, "dirt was laid")
	for t: BuilderTriangle in dirt:
		assert_false(t.solid or t.walked_only, "dirt at %s is drawn only" % t.middle())


func test_corner_dirt_lays_its_line_corners_in_front_of_a_warped_walls_drawn_face() -> void:
	# Arrange: a wall warped at full strength whose court face's unwarped line is z = 0 (story 087
	# ruling 37: dirt on the unwarped line lay up to the warp inside the wall, and the light bake
	# called its corners buried).
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs())
	builder.wall(SHADER, &"fixture_wall", Vector3(0, 0, -DIRT_WALL_HALF), Vector3(12, 0, -DIRT_WALL_HALF), 3.0,
			DIRT_WALL_HALF * 2.0, true, 1.0, 0.12)
	var faces: Array[BuilderTriangle] = []
	var most_out: float = -INF
	for t: BuilderTriangle in _made_by(builder, &"wall"):
		if t.facing().z > 0.5:
			faces.append(t)
			for p: Vector3 in [t.a, t.b, t.c]:
				if p.y >= 0.0 and p.y <= 0.12:
					most_out = maxf(most_out, p.z)
	# Act
	builder.corner_dirt(&"foot_dirt", PackedVector3Array([Vector3(0, 0, 0), Vector3(12, 0, 0)]), Vector3.BACK)
	var line: PackedVector3Array = builder.wear_record(&"foot_dirt").get("line", PackedVector3Array())
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "the wall and the dirt are built")
	assert_true(most_out > 0.01, "the warp brings the wall's face out past its unwarped line somewhere (%.3f m)" % most_out)
	assert_ge(line.size(), 4, "dirt was laid")
	for p: Vector3 in line:
		var from: Vector3 = p + Vector3.BACK * DIRT_LOOK
		var nearest: float = INF
		for t: BuilderTriangle in faces:
			var hit: Variant = Geometry3D.segment_intersects_triangle(from, p + Vector3.FORWARD * DIRT_LOOK, t.a, t.b, t.c)
			if hit != null:
				nearest = minf(nearest, from.distance_to(hit as Vector3))
		assert_true(nearest < INF, "the wall's face lies behind the dirt corner %s" % p)
		assert_true(nearest - DIRT_LOOK > 0.0, "the dirt corner %s stands in the open, %.3f m in front of the wall's drawn face" % [p, nearest - DIRT_LOOK])


func test_proxy_fit_fails_drawn_stone_above_its_walked_floor_naming_call_position_and_distance() -> void:
	# Arrange: a drawn-only floor 3 cm over its walked floor.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	builder.quad(SHADER, Vector3(0, 0.03, 0), Vector3(1, 0.03, 0), Vector3(1, 0.03, 1), Vector3(0, 0.03, 1), Vector3.UP, false)
	builder.walked_quad(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1), Vector3.UP)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	# Assert
	var text: String = " ".join(fit["faults"])
	assert_true(text.contains(builder.triangles()[0].call_label()) and text.contains("above") and text.contains("0.030")
			and text.contains("(1.00, 0.03, 1.00)"), "named: %s" % text)


func test_proxy_fit_fails_a_drawn_riser_in_front_of_its_walked_riser() -> void:
	# Arrange: the drawn face stands 5 cm in front of (toward -x of) the walked one.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	builder.quad(SHADER, Vector3(0.95, 0, 0), Vector3(0.95, 0, 1), Vector3(0.95, 0.3, 1), Vector3(0.95, 0.3, 0), Vector3.LEFT, false)
	builder.walked_quad(Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 0.3, 1), Vector3(1, 0.3, 0), Vector3.LEFT)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	# Assert
	var text: String = " ".join(fit["faults"])
	assert_true(text.contains("in front") and text.contains("0.050"), "named: %s" % text)


func test_proxy_fit_passes_a_drawn_side_behind_a_stepped_walked_side_it_lies_across() -> void:
	# Arrange (ruling 32): a walked side straight in plan to x 1, then bending 0.1 m toward the front
	# (-z) to x 2, as the walked open side bends at a riser; a drawn face across the bend lies 0.01 to
	# 0.02 m behind the walked surface at every corner, yet well in front of either walked piece's
	# infinite plane at its far corners.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	builder.quad(SHADER, Vector3(0.5, 0, 0.01), Vector3(1.9, 0, -0.07), Vector3(1.9, 1, -0.07), Vector3(0.5, 1, 0.01),
			Vector3.FORWARD, false)
	builder.walked_quad(Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0), Vector3.FORWARD)
	builder.walked_quad(Vector3(1, 0, 0), Vector3(2, 0, -0.1), Vector3(2, 1, -0.1), Vector3(1, 1, 0), Vector3.FORWARD)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	# Assert
	assert_eq(fit["faults"], PackedStringArray(), "measured against the walked surface, not a plane")
	for figures: Dictionary in (fit["worst"] as Dictionary).values():
		assert_almost_eq(float(figures["face_back"]), 0.015, 0.006, "the drawn face stands 1 to 2 cm back")


func test_proxy_fit_fails_a_walked_floor_whose_pieces_do_not_share_an_edge() -> void:
	# Arrange: a T-junction, the vertex (1, 0, 1) in the middle of the lower piece's edge.
	var knobs: PlaceWearKnobs = PlaceBuilderFixtures.wear_knobs()
	var builder: PlaceBuilder = _builder(knobs)
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(2, 0, 2), Vector3(0, 0, 2), Vector3.UP, false)
	builder.walked_quad(Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(2, 0, 1), Vector3(0, 0, 1), Vector3.UP)
	builder.walked_quad(Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 2), Vector3(0, 0, 2), Vector3.UP)
	builder.walked_quad(Vector3(1, 0, 1), Vector3(2, 0, 1), Vector3(2, 0, 2), Vector3(1, 0, 2), Vector3.UP)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	# Assert
	var text: String = " ".join(fit["faults"])
	assert_true(text.contains("one surface") and text.contains("(1.00, 0.00, 1.00)"), "named: %s" % text)


func test_proxy_fit_runs_after_build_and_before_collision() -> void:
	# Arrange: the bake reached through its loaded script (tests/README.md, the steps() trap).
	var bake: Object = load("res://tools/place/bake/place_bake.gd")
	# Act
	var order: Array = bake.get(&"ORDER")
	var names: Array[StringName] = []
	for step: Object in bake.call(&"steps"):
		names.append(step.call(&"step_name"))
	# Assert
	assert_true(order.find(&"proxy_fit") > order.find(&"build"), "after build")
	assert_true(order.find(&"proxy_fit") < order.find(&"collision"), "before collision")
	assert_true(names.has(&"proxy_fit"), "the bake runs it")


func _walked_walkable(builder: PlaceBuilder, call_name: StringName) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in _made_by(builder, call_name):
		if t.walked_only and t.facing().normalized().y > WALKABLE_Y:
			out.append(t)
	return out


# True when plan point `p` lies under triangle `t` in plan, its edges counted (within 0.1 mm).
static func _under(p: Vector2, t: BuilderTriangle) -> bool:
	var a: Vector2 = Vector2(t.a.x, t.a.z)
	var b: Vector2 = Vector2(t.b.x, t.b.z)
	var c: Vector2 = Vector2(t.c.x, t.c.z)
	if Geometry2D.point_is_inside_triangle(p, a, b, c):
		return true
	for edge: PackedVector2Array in [PackedVector2Array([a, b]), PackedVector2Array([b, c]), PackedVector2Array([c, a])]:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, edge[0], edge[1])) < NEAR * 10.0:
			return true
	return false


# The corners of `call_name`'s walked triangles (walkable ones only when `walkable`), in order.
func _walked_corners(builder: PlaceBuilder, call_name: StringName, walkable: bool = true) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in _walked_walkable(builder, call_name) if walkable else _made_by(builder, call_name):
		if t.walked_only:
			out.append_array(PackedVector3Array([t.a, t.b, t.c]))
	return out


# The tread whose top is nearest height `y`, from the risers (a walked tread tilts at most 1 degree,
# far under half a riser across the flight).
static func _tread_of(risers: PackedFloat64Array, y: float) -> int:
	var top: float = 0.0
	var best: int = 0
	var best_d: float = INF
	for i: int in risers.size():
		top += risers[i]
		if absf(y - top) < best_d:
			best_d = absf(y - top)
			best = i
	return best


static func _edge_key(a: Vector3, b: Vector3) -> String:
	var ka: Vector3i = Vector3i((a / KEY_STEP).round())
	var kb: Vector3i = Vector3i((b / KEY_STEP).round())
	return "%s|%s" % [ka, kb] if str(ka) < str(kb) else "%s|%s" % [kb, ka]


static func _on_court_edge(p: Vector3) -> bool:
	return absf(p.x - COURT.position.x) < NEAR * 10 or absf(p.x - COURT.end.x) < NEAR * 10 \
			or absf(p.z - COURT.position.y) < NEAR * 10 or absf(p.z - COURT.end.y) < NEAR * 10
