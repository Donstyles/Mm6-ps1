## Place pipeline story 024: the height field becomes triangles that follow it, cliffs become walls,
## each face takes its ground kind, a cell over its triangle budget fails, a pass grades its
## approaches so a small path crosses the ridge along it, and the rim closed by a cliff passes the
## outer-bound check. Proved on the test-only fixture place `terrain_proving` (lead ruling 5): its
## committed layout and script are built through the real builder, weld, cell cut, collision and
## navigation steps in this process (as `kit_stairs_test.gd` does); `bake_all` bakes it whole.
## Here because this folder is the one allowed to read `res://assets/`.
extends "res://tests/support/test_case.gd"

## The fixture place's sources.
const LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
## The bake's cell, metres (`place_bake_knobs.json`).
const CELL_SIZE: float = 64.0
## The seed the sample points are drawn from, and how many (criterion 1).
const POINT_SEED: int = 24
const POINTS: int = 1000
## The most the mesh may stand from the field, metres (criterion 1).
const MESH_TOLERANCE: float = 0.25
## How far inside the area's edge the sample points stay, metres.
const POINT_INSET: float = 0.5
## A small budget no cell of the fixture keeps within (criterion 2).
const SMALL_BUDGET: int = 100
## The steepness over which a face is rock, degrees (criterion 3): Movement's `max_slope` (lead ruling 9).
const ROCK_DEG: float = 40.0
## The pass line's ends in plan and its saddle's line (the layout's `saddle`), metres.
const PASS_FROM: Vector2 = Vector2(32.0, 32.0)
const PASS_TO: Vector2 = Vector2(96.0, 32.0)
## How far off the pass's line a path along it may stray, metres: its floor's half width.
const PASS_HALF_FLOOR: float = 2.5
## The step the approach grade is read at along the line, metres.
const GRADE_STEP: float = 0.25
## The scarp's figures (the layout's `scarp`): a point mid-line, its overhang, height and lip.
const SCARP_MID_X: float = 25.0
const SCARP_LINE_Z: float = 50.0
const SCARP_OVERHANG: float = 1.0
## The corner of an area the fixture's size whose west edge stands 0.3 m off the cell border at
## x 0 and whose south edge stands 0.4 m short of the border at z 64, metres (lead ruling 8).
const NEAR_BORDER_X: float = 0.3
const NEAR_BORDER_Z: float = 1.6
## A rim too low for the outer-bound rays at 1 m and 2 m, metres.
const LOW_RIM: float = 0.5
## Navigation as `kit_stairs_test.gd` reads it.
const SYNC_TICKS: int = 30
const GOAL_TOLERANCE: float = 0.3
const GOAL_RISE: float = 0.5

var _collision: PlaceCollisionBake = null
var _world: World3D = null
var _rids: Array[RID] = []


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
		_collision = null
	for rid: RID in _rids:
		NavigationServer3D.free_rid(rid)
	_rids.clear()
	_world = null


# --- criterion 1: the mesh follows the field ----------------------------------------------------

func test_the_mesh_stands_within_a_quarter_metre_of_the_field_at_1000_seeded_points() -> void:
	var field: PlaceHeightField = _field(-1.0, true)
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(field, _area(), [] as Array[PackedVector2Array])
	assert_eq(mesh.problems, PackedStringArray(), "the area meshes")
	var buckets: Dictionary[Vector2i, PackedInt32Array] = _buckets(mesh)
	var draws: PlaceKitDraws = PlaceKitDraws.new(StableHash.stream_seed(POINT_SEED, &"terrain_mesh_test/points"))
	var area: Rect2 = _area().grow(-POINT_INSET)
	var worst: float = 0.0
	var worst_at: Vector3 = Vector3.ZERO
	for k: int in POINTS:
		var x: float = area.position.x + draws.next() * area.size.x
		var z: float = area.position.y + draws.next() * area.size.y
		var p: Vector3 = Vector3(x, field.height(x, z), z)
		var d: float = _distance_to_mesh(mesh, buckets, p)
		if d > worst:
			worst = d
			worst_at = p
	assert_le(worst, MESH_TOLERANCE, "the mesh is within 0.25 m of the field: worst %.3f m at %s" % [worst, worst_at])
	var rows: int = int(_area().size.y / field.knobs().terrain_step)
	assert_true(mesh.rim_from > 2 * rows, "the ground is meshed: %d triangles" % mesh.rim_from)


# --- criterion 2: the per-cell budget -------------------------------------------------------------

func test_a_cell_over_its_terrain_budget_fails_naming_the_cell_and_the_count() -> void:
	var shipped: PlaceBuilder = _built_fixture()
	assert_eq(shipped.check(), PackedStringArray(), "the fixture keeps within the shipped budget")
	var counts: Dictionary[String, int] = {}
	for t: BuilderTriangle in shipped.triangles():
		if t.call_name != &"terrain":
			continue
		var mid: Vector3 = t.middle()
		var id: String = "%d_%d" % [floori(mid.x / CELL_SIZE), floori(mid.z / CELL_SIZE)]
		counts[id] = counts.get(id, 0) + 1
	assert_eq(counts.size(), 2, "two cells: %s" % counts)

	var row: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitBudgets.FILE))
	((row["budgets"] as Dictionary)["terrain_cell"] as Dictionary)["triangles"] = SMALL_BUDGET
	var problems: PackedStringArray = PackedStringArray()
	var small: PlaceKitBudgets = PlaceKitBudgets.from_dict(row["budgets"], problems)
	assert_eq(problems, PackedStringArray(), "the small budget reads")
	var builder: PlaceBuilder = _builder()
	builder.terrain(&"spatial_env_baked", &"ground", _field(-1.0, false), _area(), small, CELL_SIZE,
			[] as Array[PackedVector2Array], _layout().knob(&"sun_yaw"))
	var lines: PackedStringArray = builder.check()
	assert_eq(lines.size(), 2, "one line a cell: %s" % lines)
	for id: String in counts:
		_has(lines, ["'ground'", "cell %s" % id, "has %d terrain triangles" % counts[id], "%d" % SMALL_BUDGET])


# --- criterion 3: ground kinds --------------------------------------------------------------------

## Story 027: a bed face whose middle lies this near the wade_depth line in depth is not judged here.
const WET_SLACK: float = 0.02


func test_steep_faces_are_rock_gentle_faces_take_their_shapes_tag_and_the_rest_grass() -> void:
	var builder: PlaceBuilder = _built_fixture()
	var field: PlaceHeightField = _field(-1.0, false)
	var saddle: PlaceTerrainShape = _shape_named(field, &"saddle")
	var track: PlaceTerrainRoad = field.roads()[0]
	var counts: Dictionary[StringName, int] = {}
	var wrong: PackedStringArray = PackedStringArray()
	var wade_depth: float = PlaceTerrainWater.read_wade_depth(PlaceTerrainWater.MOVEMENT_FILE, PackedStringArray())
	for t: BuilderTriangle in builder.triangles():
		if t.call_name != &"terrain":
			continue
		var n: Vector3 = (t.c - t.a).cross(t.b - t.a).normalized()
		var steep: bool = rad_to_deg(acos(clampf(n.y, -1.0, 1.0))) > ROCK_DEG
		var mid: Vector3 = t.middle()
		var want: StringName = &"rock" if steep else (&"earth" if saddle.covers(mid.x, mid.z) else &"grass")
		if track.inside(mid.x, mid.z):
			want = track.shape.ground
		# Story 027: the bed under the fixture's pond and river is wade or deep water, cut on the
		# wade_depth line (terrain_water_test proves the cut; a piece beside the line is not judged).
		var wet: float = field.water_depth(mid.x, mid.z, mid.y)
		if wet > 0.0:
			if absf(wet - wade_depth) < WET_SLACK:
				continue
			want = &"deep_water" if wet > wade_depth else &"wade"
		counts[t.ground_kind] = counts.get(t.ground_kind, 0) + 1
		if t.ground_kind != want and wrong.size() < 5:
			wrong.append("%s at %s is %s, not %s" % [t.call_label(), PlaceBuilder.point_text(mid), t.ground_kind, want])
	assert_eq(wrong, PackedStringArray(), "every face takes its kind")
	for kind: StringName in [&"rock", &"earth", &"grass", &"dirt_road"] as Array[StringName]:
		assert_true(counts.get(kind, 0) > 0, "some faces are %s: %s" % [kind, counts])


func test_the_cliff_is_a_wall_whose_top_edge_leans_out_by_its_overhang() -> void:
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(_field(-1.0, false), _area(), [] as Array[PackedVector2Array])
	var scarp: PlaceTerrainShape = _shape_named(_field(-1.0, false), &"scarp")
	var top: float = scarp.height + _field(-1.0, false).knobs().cliff_lip
	var leaned: float = INF
	for p: Vector3 in mesh.positions:
		if absf(p.x - SCARP_MID_X) < 0.5 and p.y > top - 0.5 and absf(p.z - SCARP_LINE_Z) < 2.0:
			leaned = minf(leaned, p.z)
	var want: float = SCARP_LINE_Z + scarp.face_run() - SCARP_OVERHANG
	assert_almost_eq(leaned, want, 0.05, "the top edge stands the overhang out past the face's run")
	assert_true(leaned < SCARP_LINE_Z, "past the foot: the face leans out over the low ground")


# --- criteria 4 and 5: the pass's grade and a small path along it ---------------------------------

func test_the_pass_approach_is_graded_within_max_slope_and_a_small_path_crosses_the_ridge_along_it() -> void:
	var field: PlaceHeightField = _field(-1.0, false)
	var knobs: PlaceTerrainKnobs = field.knobs()
	var steepest: float = 0.0
	var filled: float = 0.0
	var x: float = PASS_FROM.x
	while x < PASS_TO.x:
		var rise: float = absf(field.height(x + GRADE_STEP, PASS_FROM.y) - field.height(x, PASS_FROM.y))
		steepest = maxf(steepest, rad_to_deg(atan(rise / GRADE_STEP)))
		filled = maxf(filled, field.fill_at(&"saddle", x - 26.0))
		x += GRADE_STEP
	assert_le(steepest, knobs.max_slope, "along the pass the ground is within max_slope: %.1f degrees" % steepest)
	assert_true(filled > 1.0, "the approach is filled where the ridge's flank was too steep: %.2f m" % filled)

	var builder: PlaceBuilder = _built_fixture()
	var nav: PlaceNavBake = _baked(builder)
	var map: RID = await _map(nav, _class_meshes(nav, &"small"))
	var from: Vector3 = Vector3(PASS_FROM.x, field.height(PASS_FROM.x, PASS_FROM.y), PASS_FROM.y)
	var to: Vector3 = Vector3(PASS_TO.x, field.height(PASS_TO.x, PASS_TO.y), PASS_TO.y)
	var path: PackedVector3Array = _path(map, from, to)
	assert_true(_reached(path, to), "a small path crosses the ridge by the pass: %s" % path)
	var off: float = 0.0
	var high: float = -INF
	for p: Vector3 in path:
		off = maxf(off, absf(p.z - PASS_FROM.y))
		high = maxf(high, p.y)
	assert_le(off, PASS_HALF_FLOOR, "the path keeps to the pass's floor")
	assert_true(high > field.base_height() + 4.0, "the path climbs over the ridge's saddle: %.2f m" % high)


# --- the rim and the outer bound ------------------------------------------------------------------

func test_the_rim_closed_by_a_cliff_passes_the_outer_bound_check_and_a_low_rim_fails_it() -> void:
	_baked(_built_fixture())
	_collision.check_outer_bound(_world.space)
	assert_eq(_collision.errors, PackedStringArray(), "the fixture's rim passes the outer bound")
	_collision.free_bodies()
	_collision = null

	var low: PlaceBuilder = _builder()
	low.terrain(&"spatial_env_baked", &"ground", _field(LOW_RIM, false), _area(), _budgets(), CELL_SIZE,
			[] as Array[PackedVector2Array], _layout().knob(&"sun_yaw"))
	assert_eq(low.check(), PackedStringArray(), "the low rim builds")
	_baked(low)
	_collision.check_outer_bound(_world.space)
	_has(_collision.errors, ["outer bound", "terrain #1"])


# --- lead ruling 8: terrain stands inside its cells ----------------------------------------------

func test_an_area_edge_within_half_a_metre_of_a_cell_border_is_refused_naming_the_edge_and_the_border() -> void:
	var builder: PlaceBuilder = _builder()
	var area: Rect2 = Rect2(NEAR_BORDER_X, NEAR_BORDER_Z, 126.0, 62.0)
	var made: int = builder.terrain(&"spatial_env_baked", &"ground", _field(-1.0, false), area, _budgets(), CELL_SIZE)
	assert_eq(made, 0, "nothing is laid")
	var lines: PackedStringArray = builder.check()
	assert_eq(lines.size(), 2, "one line an edge: %s" % lines)
	_has(lines, ["'ground'", "west edge", "x 0.30", "cell border x 0.00", "0.50 m"])
	_has(lines, ["'ground'", "south edge", "z 63.60", "cell border z 64.00", "0.50 m"])


# --- helpers --------------------------------------------------------------------------------------

# The fixture's `AREA`: two cells less a metre all round.
func _area() -> Rect2:
	return Rect2(1.0, 1.0, 126.0, 62.0)


func _layout() -> PlaceLayout:
	return PlaceLayout.read(LAYOUT)


func _budgets() -> PlaceKitBudgets:
	return PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())


func _builder() -> PlaceBuilder:
	var layout: PlaceLayout = _layout()
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-2, -10, -2), Vector3(132, 50, 68))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	return builder


# The fixture built by its own script.
func _built_fixture() -> PlaceBuilder:
	var layout: PlaceLayout = _layout()
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	assert_true(builder.is_test_only(), "the fixture is a test place")
	return builder


# The fixture's field from its layout; `rim` above 0 replaces `rim_height`; `flat_cliffs` takes the
# overhang off every cliff, as the field (which ignores it) stands.
func _field(rim: float, flat_cliffs: bool) -> PlaceHeightField:
	var layout: PlaceLayout = _layout()
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	if rim > 0.0:
		knobs.rim_height = rim
	var seeds: Callable = func(seed_name: StringName) -> int: return StableHash.stream_seed(layout.place_seed(), seed_name)
	var shapes: Array[PlaceTerrainShape] = PlaceHeightField.shapes_from_layout(layout, knobs, seeds, problems)
	assert_eq(problems, PackedStringArray(), "the fixture's shapes read")
	if flat_cliffs:
		for shape: PlaceTerrainShape in shapes:
			shape.overhang = 0.0
	return PlaceHeightField.new(shapes, knobs, 0.0, seeds)


func _shape_named(field: PlaceHeightField, shape_name: StringName) -> PlaceTerrainShape:
	for shape: PlaceTerrainShape in field.shapes():
		if shape.shape_name == shape_name:
			return shape
	fail("no shape '%s'" % shape_name)
	return null


# The ground triangles in 1 m plan buckets by their plan bounds.
func _buckets(mesh: PlaceTerrainMesh) -> Dictionary[Vector2i, PackedInt32Array]:
	var out: Dictionary[Vector2i, PackedInt32Array] = {}
	for t: int in mesh.rim_from:
		var c: PackedVector3Array = mesh.corners(t)
		var lo: Vector2i = Vector2i(floori(minf(c[0].x, minf(c[1].x, c[2].x))), floori(minf(c[0].z, minf(c[1].z, c[2].z))))
		var hi: Vector2i = Vector2i(floori(maxf(c[0].x, maxf(c[1].x, c[2].x))), floori(maxf(c[0].z, maxf(c[1].z, c[2].z))))
		for bx: int in range(lo.x, hi.x + 1):
			for bz: int in range(lo.y, hi.y + 1):
				var key: Vector2i = Vector2i(bx, bz)
				var list: PackedInt32Array = out.get(key, PackedInt32Array())
				list.append(t)
				out[key] = list
	return out


# The distance from `p` to the nearest ground triangle within a metre of it in plan; INF when none.
func _distance_to_mesh(mesh: PlaceTerrainMesh, buckets: Dictionary[Vector2i, PackedInt32Array], p: Vector3) -> float:
	var best: float = INF
	var seen: Dictionary[int, bool] = {}
	for bx: int in range(floori(p.x) - 1, floori(p.x) + 2):
		for bz: int in range(floori(p.z) - 1, floori(p.z) + 2):
			for t: int in buckets.get(Vector2i(bx, bz), PackedInt32Array()):
				if seen.has(t):
					continue
				seen[t] = true
				var c: PackedVector3Array = mesh.corners(t)
				best = minf(best, p.distance_to(_closest_on_triangle(p, c[0], c[1], c[2])))
	return best


# The point of triangle a, b, c nearest `p` (Ericson, Real-Time Collision Detection 5.1.5).
static func _closest_on_triangle(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab: Vector3 = b - a
	var ac: Vector3 = c - a
	var ap: Vector3 = p - a
	var d1: float = ab.dot(ap)
	var d2: float = ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a
	var bp: Vector3 = p - b
	var d3: float = ab.dot(bp)
	var d4: float = ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b
	var vc: float = d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))
	var cp: Vector3 = p - c
	var d5: float = ab.dot(cp)
	var d6: float = ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c
	var vb: float = d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))
	var va: float = d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var denom: float = 1.0 / (va + vb + vc)
	return a + ab * (vb * denom) + ac * (vc * denom)


# Welds, cuts into cells, makes collision (its bodies in a fresh world) and navigation, as the bake.
func _baked(builder: PlaceBuilder) -> PlaceNavBake:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	_collision = PlaceCollisionBake.new(CELL_SIZE, 2500, 1000000, PlaceBuilderFixtures.ground_kinds())
	_collision.build(mesh, triangles)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var nav: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, PackedStringArray())
	nav.bake(triangles, _collision, _collision.cells, CELL_SIZE, _world.space)
	return nav


func _class_meshes(nav: PlaceNavBake, class_name_value: StringName) -> Array[NavigationMesh]:
	var out: Array[NavigationMesh] = []
	for k: int in nav.classes.size():
		if nav.classes[k].name == class_name_value:
			for cell: Vector2i in _collision.cells:
				var mesh: NavigationMesh = nav.mesh_of(cell, k)
				if mesh != null:
					out.append(mesh)
	return out


func _map(nav: PlaceNavBake, meshes: Array[NavigationMesh]) -> RID:
	var map: RID = NavigationServer3D.map_create()
	_rids.append(map)
	NavigationServer3D.map_set_cell_size(map, nav.cell_size)
	NavigationServer3D.map_set_cell_height(map, nav.cell_height)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_active(map, true)
	for mesh: NavigationMesh in meshes:
		var region: RID = NavigationServer3D.region_create()
		_rids.append(region)
		NavigationServer3D.region_set_use_async_iterations(region, false)
		NavigationServer3D.region_set_map(region, map)
		NavigationServer3D.region_set_transform(region, Transform3D.IDENTITY)
		NavigationServer3D.region_set_navigation_mesh(region, mesh)
	var before: int = NavigationServer3D.map_get_iteration_id(map)
	for i: int in SYNC_TICKS:
		await physics_frames(1)
		if NavigationServer3D.map_get_iteration_id(map) > before:
			break
	return map


func _path(map: RID, from: Vector3, to: Vector3) -> PackedVector3Array:
	var query: NavigationPathQueryParameters3D = NavigationPathQueryParameters3D.new()
	query.map = map
	query.start_position = from
	query.target_position = to
	var result: NavigationPathQueryResult3D = NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(query, result)
	return result.path


func _reached(path: PackedVector3Array, goal: Vector3) -> bool:
	if path.size() < 2:
		return false
	var end: Vector3 = path[path.size() - 1]
	return Vector2(end.x - goal.x, end.z - goal.z).length() <= GOAL_TOLERANCE and absf(end.y - goal.y) <= GOAL_RISE


func _has(lines: PackedStringArray, parts: Array) -> void:
	for line: String in lines:
		var all_in: bool = true
		for part: String in parts:
			if not line.contains(part):
				all_in = false
		if all_in:
			return
	fail("no line holds %s: %s" % [parts, lines])
