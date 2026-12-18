## Place pipeline story 036: the kit's cart (`PlaceCart`), well (`PlaceWell`), crates (`PlaceCrate`)
## and shrine pier (`PlaceShrine`). Every prop reads its size from the scale-giver table and a
## script that hands a scale-giver a scale, size, width, height or length is refused by name; a
## well has a shaft 3 m deep cut into the ground with deep water at its foot and a ring that
## collides; a crate stack and a cart collide on both faces within budget; a shrine's niche is 0.9
## by 1.4 m (lead rulings 1 to 7).
##
## The fixture is one 64 m cell of level ground laid with the builder's own `terrain`. No physics
## server and no bake: the builder's triangles are read.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const SCALE: Dictionary[StringName, float] = {&"door_width": 1.2, &"door_height": 2.3, &"stair_riser": 0.18,
		&"stair_tread": 0.32, &"fence_height": 1.1, &"cart_length": 3.0, &"cart_bed_width": 1.4,
		&"cart_wheel_width": 1.1, &"well_ring_width": 1.4, &"well_ring_height": 0.9, &"crate_edge": 0.8,
		&"shrine_niche_width": 0.9, &"shrine_niche_height": 1.4}
const NOTED: Array[String] = ["door", "stair"]
const SHAFT_DEPTH: float = 3.0
const WATER_DEPTH: float = 0.5
const GIVERS: Array[StringName] = [&"cart", &"well", &"crate", &"shrine"]
const REFUSED: Array[String] = ["scale", "size", "width", "height", "length"]
const REFUSAL: String = "a scale-giver is built at the kingdom's size"
## The budgets as they ship, and what each piece makes.
const BUDGETS: Dictionary[StringName, int] = {&"crate": 12, &"crate_stack": 48, &"cart": 180, &"well": 160, &"shrine": 96}
const CRATE_TRIANGLES: int = 12
const CART_TRIANGLES: int = 160
const WHEEL_TRIANGLES: int = 32
## One wheel: two discs of 8 and a tyre of 8 quads.
const WHEEL_ALL_TRIANGLES: int = 32
const WELL_TRIANGLES: int = 140
const WELL_WATER_TRIANGLES: int = 10
const SHRINE_TRIANGLES: int = 81
const IRON: String = "res://assets/art/world/tiles/iron.png"
const DEEP: StringName = &"deep_water"
## The fixture.
const SEED: int = 36
const AREA: Rect2 = Rect2(1.0, 1.0, 62.0, 62.0)
const CELL: float = 64.0
const SPOT: Vector3 = Vector3(20.3, 0.0, 30.7)
const FIT: float = 1e-3
## Stack names, enough for the seed to draw every count from 1 to 4.
const STACKS: int = 24


func test_shipped_tables_read_the_confirmed_scale_givers_their_notes_and_the_props_budgets() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped files read clean")
	if not assert_true(scale != null and props != null and budgets != null, "each table reads"):
		return
	for field: StringName in SCALE:
		assert_almost_eq(float(scale.get(field)), SCALE[field], FIT, "scale-giver %s" % field)
	for giver: String in NOTED:
		assert_true(scale.notes.has(giver), "the table notes the deliberate difference of the %s" % giver)
	assert_almost_eq(props.rows[PlaceKitPropKnobs.WELL].n(&"shaft_depth"), SHAFT_DEPTH, FIT, "a well's shaft is 3 m deep")
	for kind: StringName in BUDGETS:
		assert_eq(budgets.limit(kind, 1.0), BUDGETS[kind], "the budget of a %s" % kind)


func test_a_scale_table_with_a_bad_note_or_a_missing_prop_figure_is_refused_naming_it() -> void:
	# Arrange
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceScaleGivers.FILE))
	var bad_note: Dictionary = top.duplicate(true)
	bad_note["notes"]["plough"] = "not a scale-giver"
	var no_edge: Dictionary = top.duplicate(true)
	no_edge["crate"].erase("edge")
	var first: PackedStringArray = PackedStringArray()
	var second: PackedStringArray = PackedStringArray()
	# Act
	var noted: PlaceScaleGivers = PlaceScaleGivers.from_dict(bad_note, first)
	var edged: PlaceScaleGivers = PlaceScaleGivers.from_dict(no_edge, second)
	# Assert
	assert_null(noted, "a note on no scale-giver is refused")
	assert_true(first.size() == 1 and first[0].contains("plough"), "naming it: %s" % first)
	assert_null(edged, "a table with no crate edge is refused")
	assert_true(second.size() == 1 and second[0].contains("crate 'edge'"), "naming it: %s" % second)


func test_a_scale_giver_handed_a_scale_size_width_height_or_length_is_refused_by_name_and_builds_nothing() -> void:
	for giver: StringName in GIVERS:
		for key: String in REFUSED:
			# Arrange
			var builder: PlaceBuilder = _ground()
			var before: int = builder.triangles().size()
			# Act
			var made: int = _piece(giver).build(builder, Transform3D(Basis(), SPOT), {key: 2.0}, PlaceKitPiece.Detail.NEAR, &"big")
			# Assert
			var lines: PackedStringArray = builder.check()
			assert_eq(made, 0, "a %s handed '%s' builds nothing" % [giver, key])
			assert_eq(builder.triangles().size(), before, "and lays no triangle")
			assert_true(lines.size() == 1 and lines[0].contains("kit %s 'big'" % giver) and lines[0].contains("'%s'" % key)
					and lines[0].contains(REFUSAL), "a %s handed '%s' is refused by name: %s" % [giver, key, lines])
	for key: String in REFUSED:
		assert_true(PlaceKitPiece.scale_refusal(&"fence", &"north", {key: 2.0}).contains("kit fence 'north'"),
				"a fence handed '%s' is refused by name" % key)
	assert_eq(PlaceKitPiece.scale_refusal(&"headstone", &"grave", {"scale": 2.0}), "", "a piece that is no scale-giver is not")
	assert_eq(PlaceKitPiece.scale_refusal(&"cart", &"wain", {"broken": true}), "", "a cart's own flag is not a size")


func test_crates_stand_in_stacks_of_one_to_four_by_seed_each_eight_tenths_of_a_metre_colliding_within_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var crates: PlaceCrate = _piece(&"crate") as PlaceCrate
	var counts: Dictionary[int, int] = {}
	# Act and assert
	for i: int in STACKS:
		var from: int = builder.triangles().size()
		var made: int = crates.build(builder, Transform3D(Basis(), SPOT + Vector3(2.5 * float(i % 8), 0.0, 3.0 * float(i / 8))),
				{}, PlaceKitPiece.Detail.NEAR, StringName("stack_%d" % i))
		var count: int = crates.last_frames().size()
		counts[count] = counts.get(count, 0) + 1
		assert_true(count >= 1 and count <= 4, "stack %d has %d crates, 1 to 4" % [i, count])
		assert_eq(made, count * CRATE_TRIANGLES, "stack %d: 12 triangles a crate" % i)
		for n: int in count:
			var size: Vector3 = _extent(builder, from + n * CRATE_TRIANGLES, from + (n + 1) * CRATE_TRIANGLES, crates.last_frames()[n])
			assert_true(size.is_equal_approx(Vector3.ONE * SCALE[&"crate_edge"]), "stack %d crate %d is 0.8 m on every edge: %s" % [i, n, size])
		for t: int in range(from, builder.triangles().size()):
			assert_true(builder.triangles()[t].solid, "stack %d: every crate face collides" % i)
	assert_eq(counts.size(), 4, "the seed draws every count from 1 to 4: %s" % counts)
	assert_eq(builder.check(), PackedStringArray(), "every stack is within budget")
	var asked: int = crates.build(builder, Transform3D(Basis(), SPOT + Vector3(0, 0, 12)), {"count": 4}, PlaceKitPiece.Detail.NEAR, &"four")
	assert_eq(asked, 4 * CRATE_TRIANGLES, "a count asked for is built")
	crates.build(builder, Transform3D(Basis(), SPOT), {"count": 5}, PlaceKitPiece.Detail.NEAR, &"five")
	assert_true(builder.check().size() == 1 and builder.check()[0].contains("'five'"), "a count over 4 is refused: %s" % builder.check())


func test_cart_is_three_metres_long_with_its_bed_and_wheels_at_the_tables_sizes_and_collides_on_both_faces_within_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var carts: PlaceCart = _piece(&"cart") as PlaceCart
	var from: int = builder.triangles().size()
	# Act
	var made: int = carts.build(builder, Transform3D(Basis(), SPOT), {}, PlaceKitPiece.Detail.NEAR, &"wain")
	# Assert
	var pose: Transform3D = carts.last_pose()
	var all: Vector3 = _extent(builder, from, from + made, pose)
	var bed: Vector3 = _extent(builder, from, from + 12, pose)
	assert_eq(builder.check(), PackedStringArray(), "the cart builds clean, within budget")
	assert_eq(made, CART_TRIANGLES, "the cart's triangles")
	assert_almost_eq(all.x, SCALE[&"cart_length"], FIT, "the cart is 3.0 m from tail to shaft tips")
	assert_almost_eq(bed.z, SCALE[&"cart_bed_width"], FIT, "its bed is 1.4 m across")
	# The wheels are the cart's last triangles; a wheel is measured across its corners, through the axle.
	var across: float = 0.0
	for p: Vector3 in _corners(builder, from + made - 2 * WHEEL_ALL_TRIANGLES, from + made):
		var own: Vector3 = pose.affine_inverse() * p
		across = maxf(across, 2.0 * Vector2(own.x, own.y).length())
	assert_almost_eq(across, SCALE[&"cart_wheel_width"], FIT, "its wheels are 1.1 m across")
	assert_eq(carts.last_wheels(), 2, "a whole cart has two wheels")
	var low: float = INF
	var faces: Dictionary[Vector3i, int] = {}
	var iron: int = 0
	for t: int in range(from, from + made):
		var tri: BuilderTriangle = builder.triangles()[t]
		assert_true(tri.solid, "every cart face collides")
		low = minf(low, minf(tri.a.y, minf(tri.b.y, tri.c.y)))
		iron += 1 if tri.tile == IRON else 0
		if t < from + 36:
			var way: Vector3i = Vector3i((pose.basis.inverse() * tri.facing()).round())
			faces[way] = faces.get(way, 0) + 1
	assert_eq(faces.size(), 6, "the bed and its side boards collide on both faces, every way: %s" % faces)
	assert_eq(iron, WHEEL_TRIANGLES, "the tyres are iron: 16 triangles a wheel")
	assert_true(absf(low - SPOT.y) < 0.06, "the cart rests on the ground: its lowest point is %s over it" % (low - SPOT.y))


func test_broken_cart_has_one_wheel_and_one_seed_builds_one_cart() -> void:
	# Arrange
	var carts: PlaceCart = _piece(&"cart") as PlaceCart
	var builds: Array[PackedVector3Array] = []
	var wheels: Array[int] = []
	# Act
	for broken: bool in [true, true, false]:
		var builder: PlaceBuilder = _ground()
		var from: int = builder.triangles().size()
		carts.build(builder, Transform3D(Basis(), SPOT), {"broken": broken}, PlaceKitPiece.Detail.NEAR, &"wain")
		builds.append(_corners(builder, from, builder.triangles().size()))
		wheels.append(carts.last_wheels())
		assert_eq(builder.check(), PackedStringArray(), "the cart builds clean")
	# Assert
	assert_eq(builds[0], builds[1], "one seed, one broken cart")
	assert_eq(wheels, [1, 1, 2] as Array[int], "a broken cart has lost a wheel")
	assert_eq(builds[0].size(), (CART_TRIANGLES - WHEEL_ALL_TRIANGLES) * 3, "and its triangles")
	assert_ne(builds[0], builds[2], "a broken cart is not the whole one")


func test_well_has_a_three_metre_shaft_cut_into_the_ground_deep_water_at_its_foot_and_a_ring_that_collides() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var area_before: float = _terrain_area(builder)
	var wells: PlaceWell = _piece(&"well") as PlaceWell
	# Act
	var made: int = wells.build(builder, Transform3D(Basis(), SPOT), {}, PlaceKitPiece.Detail.NEAR, &"yard_well")
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the well builds clean, within budget")
	assert_eq(made, WELL_TRIANGLES, "the well's triangles")
	var outline: PackedVector2Array = wells.last_outline()
	var hole: float = 0.0
	for k: int in outline.size():
		hole += 0.5 * absf((outline[k] - Vector2(SPOT.x, SPOT.z)).cross(outline[(k + 1) % outline.size()] - Vector2(SPOT.x, SPOT.z)))
	assert_almost_eq(area_before - _terrain_area(builder), hole, 1e-3, "the ground has a hole the shaft's size, %s square metres" % hole)
	var stone_from: int = -1
	var rims: int = 0
	for t: int in builder.triangles().size():
		var tri: BuilderTriangle = builder.triangles()[t]
		if tri.call_name != &"terrain":
			stone_from = t if stone_from < 0 else stone_from
			continue
		assert_false(Geometry2D.point_is_inside_triangle(Vector2(SPOT.x, SPOT.z), Vector2(tri.a.x, tri.a.z), Vector2(tri.b.x, tri.b.z),
				Vector2(tri.c.x, tri.c.z)), "no ground lies over the shaft's middle")
		for p: Vector3 in [tri.a, tri.b, tri.c]:
			rims += 1 if outline.has(Vector2(p.x, p.z)) else 0
	assert_true(rims >= outline.size() * 2, "the ground's rim meets the lining at the shaft's corners: %d corners" % rims)
	var lo: float = INF
	var hi: float = -INF
	var wide: float = 0.0
	var water: int = 0
	for t: int in range(stone_from, builder.triangles().size()):
		var tri: BuilderTriangle = builder.triangles()[t]
		assert_true(tri.solid, "the ring, the lining and the water all collide")
		if tri.is_water():
			water += 1
			assert_eq(tri.ground_kind, DEEP, "the water is deep water")
			assert_almost_eq(tri.a.y, SPOT.y - SHAFT_DEPTH + WATER_DEPTH, FIT, "the water lies at the shaft's foot")
			assert_eq(tri.depths, PackedFloat32Array([WATER_DEPTH, WATER_DEPTH, WATER_DEPTH]), "and carries its depth")
			continue
		for p: Vector3 in [tri.a, tri.b, tri.c]:
			lo = minf(lo, p.y)
			hi = maxf(hi, p.y)
			wide = maxf(wide, 2.0 * Vector2(p.x - SPOT.x, p.z - SPOT.z).length())
	assert_eq(water, WELL_WATER_TRIANGLES, "the water's faces")
	assert_almost_eq(SPOT.y - lo, SHAFT_DEPTH, FIT, "the shaft is 3 m deep")
	assert_almost_eq(hi - SPOT.y, SCALE[&"well_ring_height"], FIT, "the ring stands 0.9 m over the ground")
	assert_true(wide <= SCALE[&"well_ring_width"] + FIT and wide > SCALE[&"well_ring_width"] - 0.05, "the ring is 1.4 m across: %s" % wide)


func test_shrine_niche_is_nine_tenths_by_one_point_four_metres_in_a_pier_that_collides_within_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var shrines: PlaceShrine = _piece(&"shrine") as PlaceShrine
	var from: int = builder.triangles().size()
	# Act
	var made: int = shrines.build(builder, Transform3D(Basis(Vector3.UP, 0.7), SPOT), {}, PlaceKitPiece.Detail.NEAR, &"wayside")
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the pier builds clean, within budget")
	assert_eq(made, SHRINE_TRIANGLES, "the pier's triangles")
	var inverse: Transform3D = shrines.last_frame().affine_inverse()
	var back: float = INF
	for t: int in range(from, from + made):
		var tri: BuilderTriangle = builder.triangles()[t]
		assert_true(tri.solid, "every pier face collides")
		if (shrines.last_frame().basis.inverse() * tri.facing()).z > 0.99:
			back = minf(back, (inverse * tri.a).z)
	var niche: AABB = AABB()
	var first: bool = true
	for t: int in range(from, from + made):
		var tri: BuilderTriangle = builder.triangles()[t]
		if (shrines.last_frame().basis.inverse() * tri.facing()).z < 0.99 or absf((inverse * tri.a).z - back) > FIT:
			continue
		for p: Vector3 in [tri.a, tri.b, tri.c]:
			niche = AABB(inverse * p, Vector3.ZERO) if first else niche.expand(inverse * p)
			first = false
	assert_almost_eq(niche.size.x, SCALE[&"shrine_niche_width"], FIT, "the niche is 0.9 m wide")
	assert_almost_eq(niche.size.y, SCALE[&"shrine_niche_height"], FIT, "and 1.4 m tall to its crown")
	assert_true(back > -0.35 and back < 0.35, "the niche is a recess in the pier: its back at %s" % back)


func _piece(giver: StringName) -> PlaceKitPiece:
	var problems: PackedStringArray = PackedStringArray()
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped tables read")
	if giver == &"cart":
		return PlaceCart.new(props, scale, budgets)
	if giver == &"crate":
		return PlaceCrate.new(props, scale, budgets)
	if giver == &"shrine":
		return PlaceShrine.new(props, scale, budgets)
	return PlaceWell.new(props, scale, budgets, terrain)


# The size, along `frame`'s axes, of the box round the corners of triangles `from` to `to`.
func _extent(builder: PlaceBuilder, from: int, to: int, frame: Transform3D) -> Vector3:
	var inverse: Transform3D = frame.affine_inverse()
	var corners: PackedVector3Array = _corners(builder, from, to)
	var box: AABB = AABB(inverse * corners[0], Vector3.ZERO)
	for p: Vector3 in corners:
		box = box.expand(inverse * p)
	return box.size


func _corners(builder: PlaceBuilder, from: int, to: int) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for t: int in range(from, to):
		out.append_array([builder.triangles()[t].a, builder.triangles()[t].b, builder.triangles()[t].c])
	return out


# The plan area of the ground's triangles, square metres.
func _terrain_area(builder: PlaceBuilder) -> float:
	var area: float = 0.0
	for tri: BuilderTriangle in builder.triangles():
		if tri.call_name == &"terrain":
			area += 0.5 * absf((Vector2(tri.b.x, tri.b.z) - Vector2(tri.a.x, tri.a.z)).cross(Vector2(tri.c.x, tri.c.z) - Vector2(tri.a.x, tri.a.z)))
	return area


# One cell of level ground.
func _ground() -> PlaceBuilder:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var seeds: Callable = func(seed_name: StringName) -> int: return StableHash.stream_seed(SEED, seed_name)
	var field: PlaceHeightField = PlaceHeightField.new([] as Array[PlaceTerrainShape], knobs, 0.0, seeds)
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-4, -20, -4), Vector3(72, 60, 72))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.terrain(&"spatial_env_baked", &"ground", field, AREA, budgets, CELL, [] as Array[PackedVector2Array], 135.0)
	assert_eq(builder.check(), PackedStringArray(), "the fixture's ground builds clean")
	return builder
