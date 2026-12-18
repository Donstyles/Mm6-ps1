## Place pipeline story 030: the kit's waterfall (`PlaceKitWaterfall`, laid by
## `PlaceBuilder.waterfall`). The sheet's top is at the lip and its foot at the pool's surface
## within 0.1 m, in rows that curve out to the bow, its texture in metres; it follows a leaning
## face without cutting it; nothing of it collides; the mist cards are wound to face down the flow,
## not solid, on the plain fall shader, lit at the foot and no taller than a third of the drop or 4
## m; a fall over its triangle budget, over no water, off the surface or over wading water is
## refused by name (criteria 2 and 4; lead rulings 2, 3, 4 and 7).
##
## The fixtures are built with the builder's own `quad` and `pool`: a plumb or a leaning cliff 14
## m high and a pool of deep water at its foot. No physics server and no bake.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const FOOT_WITHIN: float = 0.1
const BOW: float = 0.6
const ROWS: int = 8
const MIST_SHARE: float = 1.0 / 3.0
const MIST_MAX: float = 4.0
const TRIANGLES_MAX: int = 400
const SCROLL_SPEED: float = 3.0
## The fixture: a cliff across x at `CLIFF_Z`, its top at `TOP`, the pool's surface at `SURFACE`.
const SEED: int = 30
const GROUND_SHADER: StringName = &"spatial_env_baked"
const WATER_SHADER: StringName = &"spatial_env_water"
const FALL_SHADER: StringName = &"spatial_env_fall"
const FALL_TILE: String = "res://assets/art/world/tiles/fall.png"
const MIST_TILE: String = "res://assets/art/world/tiles/mist.png"
const CLIFF_Z: float = 30.0
const TOP: float = 14.0
const SURFACE: float = -0.5
const WEST: float = 20.0
const EAST: float = 40.0
const LIP: Vector3 = Vector3(30.0, 14.0, 30.0)
const UPSTREAM: Vector3 = Vector3(30.0, 14.0, 28.0)
const DROP: float = 14.5
const WIDTH: float = 4.0
const POOL_DEPTH: float = 2.0
const POOL_RADIUS: float = 9.0
## How far the leaning cliff's foot stands out from its lip, metres.
const LEAN: float = 3.0
const FIT: float = 1e-3
## How far a face's texture edge may differ from its edge in metres, as a share of the edge.
const UV_STRETCH: float = 0.12


func test_sheet_runs_from_the_lip_to_the_pools_surface_in_rows_that_bow_out() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(0.0)
	# Act
	var made: int = builder.waterfall(&"plumb", _line(), DROP, WIDTH)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the fall is laid clean")
	if not assert_true(made > 0 and builder.falls().size() == 1, "the fall made triangles: %d" % made):
		return
	var plan: PlaceKitWaterfall.Plan = builder.falls()[0]
	var sheet: Array[BuilderTriangle] = _laid(builder, plan, PlaceKitWaterfall.SHEET)
	var top: float = -INF
	var foot: float = INF
	for tri: BuilderTriangle in sheet:
		for p: Vector3 in [tri.a, tri.b, tri.c]:
			top = maxf(top, p.y)
			foot = minf(foot, p.y)
	assert_almost_eq(top, LIP.y, FIT, "the sheet's top is at the lip")
	assert_le(absf(foot - SURFACE), FOOT_WITHIN, "the sheet's foot is within 0.1 m of the pool's surface: %s" % foot)
	assert_le(plan.foot_gap, FOOT_WITHIN, "the foot asked for stood within 0.1 m of the surface")
	assert_eq(plan.profile.size(), ROWS + 1, "the sheet drops in the knob's rows")
	assert_almost_eq(plan.foot.z - CLIFF_Z, BOW, FIT, "off a plumb cliff the foot stands the bow out")
	for k: int in range(1, plan.profile.size()):
		assert_true(plan.profile[k].z > plan.profile[k - 1].z and plan.profile[k].y < plan.profile[k - 1].y,
				"row %d is lower and farther out than the row above" % k)
	# It curves: the middle row is higher than the straight line from lip to foot at its distance out.
	var middle: Vector3 = plan.profile[ROWS / 2]
	var straight: float = lerpf(LIP.y, plan.profile[ROWS].y, (middle.z - CLIFF_Z) / (plan.profile[ROWS].z - CLIFF_Z))
	assert_true(middle.y > straight + 1.0, "the sheet curves out over the straight line: %s over %s" % [middle.y, straight])
	for tri: BuilderTriangle in sheet:
		assert_eq(tri.shader, FALL_SHADER, "a sheet face is drawn by the fall shader")
		assert_eq(tri.tile, FALL_TILE, "with the fall's tile")
		assert_eq(tri.covers.size(), 3, "and carries its cover")
		var corners: Array[Vector3] = [tri.a, tri.b, tri.c]
		for k: int in 3:
			var metres: float = corners[k].distance_to(corners[(k + 1) % 3])
			var drawn: float = tri.uvs[k].distance_to(tri.uvs[(k + 1) % 3])
			assert_le(absf(drawn - metres), metres * UV_STRETCH, "its texture is in metres: an edge of %s m is %s of tile" % [metres, drawn])


func test_nothing_of_a_fall_collides_and_it_has_strands_and_a_run_in() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(0.0)
	# Act
	builder.waterfall(&"plumb", _line(), DROP, WIDTH)
	# Assert
	var count: int = 0
	for tri: BuilderTriangle in builder.triangles():
		if not tri.is_fall():
			continue
		count += 1
		assert_false(tri.solid, "a fall's face is not solid")
		assert_false(PlaceCollisionBake.collides(tri), "and the collision bake leaves it out")
		assert_false(PlaceShaderTable.is_grounded(tri.shader), "it is a plain surface")
		assert_false(PlaceOpenEdges.drawn(tri), "and it is open by nature to the open-edge check")
	if not assert_true(builder.falls().size() == 1, "the fall is laid"):
		return
	var plan: PlaceKitWaterfall.Plan = builder.falls()[0]
	assert_eq(count, plan.faces.size(), "every face planned is laid")
	assert_eq(plan.count(PlaceKitWaterfall.STRAND), 2 * ROWS * 2, "two side strands of the sheet's rows")
	assert_true(plan.count(PlaceKitWaterfall.RUN_IN) > 0, "a run-in over the lip")
	assert_le(float(count), float(TRIANGLES_MAX), "within the fall's budget")


func test_sheet_follows_a_leaning_face_and_never_cuts_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(LEAN)
	# Act
	builder.waterfall(&"leaning", _line(), DROP, WIDTH)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the fall is laid clean")
	if not assert_true(builder.falls().size() == 1, "the fall is laid"):
		return
	var plan: PlaceKitWaterfall.Plan = builder.falls()[0]
	for k: int in range(1, plan.profile.size()):
		var p: Vector3 = plan.profile[k]
		var face_z: float = CLIFF_Z + LEAN * (TOP - p.y) / (TOP - SURFACE + 1.0)
		assert_true(p.z > face_z, "row %d stands off the leaning face: %s past %s" % [k, p.z, face_z])
	assert_true(plan.foot.z > CLIFF_Z + LEAN * 0.9, "the foot stands out past the face's foot: %s" % plan.foot.z)


func test_mist_cards_face_down_the_flow_unlit_by_their_own_and_no_taller_than_a_third_of_the_drop() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(0.0)
	# Act
	builder.waterfall(&"plumb", _line(), DROP, WIDTH)
	var short: PlaceBuilder = _fixture(0.0, 5.5)
	short.waterfall(&"short", PackedVector3Array([Vector3(30.0, 5.5, 28.0), Vector3(30.0, 5.5, 30.0)]), 6.0, WIDTH)
	# Assert
	if not assert_true(builder.falls().size() == 1 and short.falls().size() == 1, "both falls are laid: %s" % [short.check()]):
		return
	var plan: PlaceKitWaterfall.Plan = builder.falls()[0]
	var mist: Array[BuilderTriangle] = _laid(builder, plan, PlaceKitWaterfall.MIST)
	assert_true(mist.size() == 2 or mist.size() == 4, "one or two mist cards: %d faces" % mist.size())
	var tallest: float = -INF
	for tri: BuilderTriangle in mist:
		assert_true(tri.facing().dot(plan.flow) > 0.0, "a mist card is wound to face the eye down the flow: %s" % tri.facing())
		assert_false(tri.solid, "it is not solid")
		assert_eq(tri.shader, FALL_SHADER, "it is drawn with the plain blend shader")
		assert_false(PlaceShaderTable.is_grounded(tri.shader), "which is plain")
		assert_eq(tri.tile, MIST_TILE, "with the mist's tile")
		assert_true(tri.foot_lit, "it is lit by the bake at the foot")
		assert_almost_eq(tri.foot.y, SURFACE, FIT, "read at the pool's surface")
		for p: Vector3 in [tri.a, tri.b, tri.c]:
			tallest = maxf(tallest, p.y - SURFACE)
	assert_almost_eq(plan.mist_height, MIST_MAX, FIT, "a 14.5 m fall's mist is held to 4 m")
	assert_le(tallest, MIST_MAX + FIT, "no card stands taller")
	assert_almost_eq(short.falls()[0].mist_height, 6.0 * MIST_SHARE, 0.01, "a 6 m fall's mist is a third of its drop")
	var none: PlaceBuilder = _fixture(0.0)
	none.waterfall(&"bare", _line(), DROP, WIDTH, {"mist": false})
	assert_eq(none.falls()[0].count(PlaceKitWaterfall.MIST), 0, "'mist' false leaves the mist out")


func test_fall_over_its_triangle_budget_is_refused_by_name_and_lays_nothing() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(0.0)
	var before: int = builder.triangles().size()
	# Act
	var made: int = builder.waterfall(&"greedy", _line(), DROP, WIDTH, {"rows": 80})
	# Assert
	assert_eq(made, 0, "nothing is made")
	assert_eq(builder.triangles().size(), before, "nothing is laid")
	assert_true(_names(builder.check(), "waterfall 'greedy'", "over the %d a waterfall may lay" % TRIANGLES_MAX),
			"the refusal names the fall and the budget: %s" % [builder.check()])


func test_fall_whose_foot_is_off_the_pool_is_refused_by_name() -> void:
	# Arrange: no pool; a pool 0.3 m under the foot; a pool of wading water.
	var dry: PlaceBuilder = _fixture(0.0, TOP, false)
	var high: PlaceBuilder = _fixture(0.0)
	var wade: PlaceBuilder = _fixture(0.0)
	for tri: BuilderTriangle in wade.triangles():
		if tri.is_water():
			tri.ground_kind = &"wade"
	var near: PlaceBuilder = _fixture(0.0)
	# Act
	dry.waterfall(&"dry", _line(), DROP, WIDTH)
	high.waterfall(&"high", _line(), DROP - 0.3, WIDTH)
	wade.waterfall(&"shallow", _line(), DROP, WIDTH)
	near.waterfall(&"near", _line(), DROP - 0.08, WIDTH)
	# Assert
	assert_true(_names(dry.check(), "waterfall 'dry'", "over no water"), "no pool: %s" % [dry.check()])
	assert_true(_names(high.check(), "waterfall 'high'", "0.30 m off the water's surface"), "off the surface: %s" % [high.check()])
	assert_true(_names(wade.check(), "waterfall 'shallow'", "not deep water"), "wading water: %s" % [wade.check()])
	assert_eq(near.check(), PackedStringArray(), "a foot 0.08 m off the surface is let by")
	for builder: PlaceBuilder in [dry, high, wade]:
		assert_eq(builder.falls().size(), 0, "a refused fall lays nothing")


func test_bad_line_drop_width_or_param_is_refused_by_name() -> void:
	# Arrange
	var cases: Array[Array] = [
		[PackedVector3Array([LIP]), DROP, WIDTH, {}, "two or more"],
		[PackedVector3Array([LIP, LIP]), DROP, WIDTH, {}, "no length in plan"],
		[PackedVector3Array([UPSTREAM - Vector3.UP, LIP]), DROP, WIDTH, {}, "water runs downhill"],
		[_line(), 0.0, WIDTH, {}, "both above 0"],
		[_line(), DROP, -1.0, {}, "both above 0"],
		[_line(), DROP, WIDTH, {"height": 3.0}, "param 'height'"],
		[_line(), DROP, WIDTH, {"mist": 1.0}, "param 'mist'"],
	]
	for row: Array in cases:
		var builder: PlaceBuilder = _fixture(0.0)
		# Act
		var made: int = builder.waterfall(&"wrong", row[0], row[1], row[2], row[3])
		# Assert
		assert_eq(made, 0, "refused: %s" % row[4])
		assert_true(_names(builder.check(), "waterfall 'wrong'", row[4]), "the refusal says '%s': %s" % [row[4], builder.check()])


func test_shipped_knobs_read_and_a_scroll_that_jumps_at_the_clocks_wrap_is_refused() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitFallKnobs = PlaceKitFallKnobs.read_file(PlaceKitFallKnobs.FILE, problems)
	# Assert
	if not assert_true(knobs != null and problems.is_empty(), "the shipped file reads: %s" % [problems]):
		return
	assert_almost_eq(knobs.n("fall_bow"), BOW, FIT, "fall_bow")
	assert_eq(knobs.whole("fall_rows"), ROWS, "fall_rows")
	assert_almost_eq(knobs.n("fall_scroll_speed"), SCROLL_SPEED, FIT, "fall_scroll_speed")
	assert_eq(knobs.whole("fall_triangles_max"), TRIANGLES_MAX, "fall_triangles_max")
	assert_almost_eq(knobs.mist_height(30.0), MIST_MAX, FIT, "mist_height_max")
	assert_almost_eq(knobs.mist_height(3.0), 3.0 * MIST_SHARE, 0.001, "mist_height_share")
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitFallKnobs.FILE))
	(top["knobs"] as Dictionary)["fall_tile_metres_down"] = 5.5
	var faults: PackedStringArray = PackedStringArray()
	assert_null(PlaceKitFallKnobs.from_dict(top, faults), "a tile 5.5 m down under 3 m a second is refused")
	assert_true(_names(faults, "fall_scroll_speed", "world_time wraps"), "naming the wrap: %s" % [faults])
	(top["knobs"] as Dictionary).erase("fall_bow")
	faults = PackedStringArray()
	assert_null(PlaceKitFallKnobs.from_dict(top, faults), "a file with no fall_bow is refused")
	assert_true(_names(faults, "'fall_bow'", "missing"), "naming the field: %s" % [faults])


# --- helpers ------------------------------------------------------------------------------------

# A builder with a cliff `top` high across x at `CLIFF_Z`, its foot `lean` metres out, the ground
# behind its top, and (with `pool`) a pool of deep water at its foot.
func _fixture(lean: float, top: float = TOP, pool: bool = true) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(),
			PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(0, -10, 0), Vector3(64, 40, 64))] as Array[AABB], Color(0, 0, 0, 0), true)
	var under: float = SURFACE - 1.0
	builder.quad(GROUND_SHADER, Vector3(WEST, top, CLIFF_Z - 12.0), Vector3(EAST, top, CLIFF_Z - 12.0),
			Vector3(EAST, top, CLIFF_Z), Vector3(WEST, top, CLIFF_Z), Vector3.UP)
	builder.quad(GROUND_SHADER, Vector3(WEST, top, CLIFF_Z), Vector3(EAST, top, CLIFF_Z),
			Vector3(EAST, under, CLIFF_Z + lean), Vector3(WEST, under, CLIFF_Z + lean), Vector3(0.0, 0.2, 1.0))
	if pool:
		var problems: PackedStringArray = PackedStringArray()
		var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
		var rim: PackedVector3Array = PackedVector3Array()
		for k: int in 8:
			var turn: float = TAU * float(k) / 8.0
			rim.append(Vector3(30.0 + cos(turn) * POOL_RADIUS, SURFACE, CLIFF_Z + 5.0 + sin(turn) * POOL_RADIUS))
		builder.pool(WATER_SHADER, &"plunge", rim, POOL_DEPTH, terrain)
	return builder


func _line() -> PackedVector3Array:
	return PackedVector3Array([UPSTREAM, LIP])


# The builder's triangles that `plan`'s faces of `piece` became: a fall's faces are laid in the
# plan's order, the last triangles the builder holds.
func _laid(builder: PlaceBuilder, plan: PlaceKitWaterfall.Plan, piece: StringName) -> Array[BuilderTriangle]:
	var all: Array[BuilderTriangle] = builder.triangles()
	var first: int = all.size() - plan.faces.size()
	var out: Array[BuilderTriangle] = []
	for i: int in plan.faces.size():
		if plan.faces[i].piece == piece:
			out.append(all[first + i])
	return out


# True when one line of `lines` holds both `a` and `b`.
func _names(lines: PackedStringArray, a: String, b: String) -> bool:
	for line: String in lines:
		if line.contains(a) and line.contains(b):
			return true
	return false
