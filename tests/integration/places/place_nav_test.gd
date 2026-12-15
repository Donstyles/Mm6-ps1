## Place pipeline story 013: one navigation mesh per cell and size class, baked from the cell's
## collision builder triangles and its neighbours' within the border rule (`filter_baking_aabb`
## the square grown by `agent_radius` plus one `cell_size`, and `border_size` that border), so it
## reaches the square's edge where ground goes on and joins its neighbour's on one map; class
## figures that are not whole steps fail; a polygon with no collision under it fails naming cell,
## class and map square; and the rule-25 report lists passages, risers and slopes and fails a bad
## arrival (ADR-0001 Decision 15; ADR-0010 Decision 12).
##
## Each test builds in memory (builder, weld, cut, collision), casts in a scratch `World3D` whose
## bodies are freed in `after_each`, and joins meshes on a scratch navigation map freed there too.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## A small place cell, so the fixtures cross a border quickly.
const CELL_SIZE: float = 16.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
## How near a path's end must come to its goal: across, and up or down (the mesh stands 0.25 m
## above the floor at cell_height 0.125, measured in story 013; ADR-0010's `creature_step`).
const GOAL_TOLERANCE: float = 0.2
const GOAL_RISE: float = 0.4
## Physics ticks to wait for a map to take its regions.
const SYNC_TICKS: int = 30

var _world: World3D = null
var _collision: PlaceCollisionBake = null
var _rids: Array[RID] = []


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
	_collision = null
	for rid: RID in _rids:
		NavigationServer3D.free_rid(rid)
	_rids.clear()
	_world = null


# --- the data and the figures -------------------------------------------------------------------

func test_the_shipped_classes_are_adr_0010s_four_and_their_figures_are_whole_steps() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var nav: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, problems)

	assert_eq(problems, PackedStringArray(), "the file reads")
	if nav == null:
		return
	var names: Array[StringName] = []
	for c: NavClass in nav.classes:
		names.append(c.name)
	assert_eq(names, [&"small", &"medium", &"large", &"huge"] as Array[StringName], "four classes in order")
	assert_eq(nav.cell_size, 0.125, "cell_size 0.125")
	assert_eq(nav.cell_height, 0.125, "cell_height 0.125")
	assert_eq(nav.check(), PackedStringArray(), "every figure a whole number of steps")


func test_a_class_figure_that_is_not_a_whole_number_of_0_125_steps_fails_the_bake_naming_class_and_figure() -> void:
	var nav: PlaceNavBake = _nav()
	nav.classes[1].agent_radius = 0.3
	nav.classes[2].agent_max_climb = 0.4

	var problems: PackedStringArray = nav.check()

	_has(problems, ["medium", "agent_radius", "0.3"])
	_has(problems, ["large", "agent_max_climb", "0.4"])


func test_a_nav_cell_size_that_is_not_an_exact_binary_fraction_fails() -> void:
	var nav: PlaceNavBake = _nav()
	nav.cell_size = 0.1

	_has(nav.check(), ["cell_size", "0.1"])


# --- the border rule ----------------------------------------------------------------------------

func test_a_flat_floor_across_two_cells_reaches_each_squares_edge_for_every_class_and_a_path_crosses_on_one_map() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	_floor(builder, Vector3(0, 0, 0), Vector3(32, 0, 8))
	var nav: PlaceNavBake = _baked(builder)
	assert_eq(nav.errors, PackedStringArray(), "no faults")

	for k: int in nav.classes.size():
		var c: NavClass = nav.classes[k]
		var west: NavigationMesh = nav.mesh_of(Vector2i(0, 0), k)
		var east: NavigationMesh = nav.mesh_of(Vector2i(1, 0), k)
		assert_true(west != null and east != null, "%s: both cells have a mesh" % c.name)
		if west == null or east == null:
			continue
		var w: Vector2 = _x_range(west)
		var e: Vector2 = _x_range(east)
		assert_true(w.y >= CELL_SIZE - nav.cell_size - 1e-4, "%s: the west mesh reaches x = 16 within one cell_size (to %s)" % [c.name, w.y])
		assert_true(e.x <= CELL_SIZE + nav.cell_size + 1e-4, "%s: the east mesh reaches x = 16 within one cell_size (from %s)" % [c.name, e.x])
		assert_true(absf(w.x - c.agent_radius) <= nav.cell_size + 1e-4, "%s: at the real edge x = 0 it stops a radius short (%s)" % [c.name, w.x])
		var map: RID = await _map(nav, [west, east] as Array[NavigationMesh])
		var path: PackedVector3Array = _path(map, Vector3(12, 0, 4), Vector3(20, 0, 4))
		assert_true(path.size() >= 2 and _reached(path, Vector3(20, 0, 4)),
				"%s: a path crosses the border on one map: %s" % [c.name, path])


func test_a_slope_and_a_0_375_m_step_across_a_border_are_crossed_by_every_class() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	# Strip A, z 0 to 8: flat to x = 12, up 2 m to x = 20 (14 degrees), flat on.
	_floor(builder, Vector3(0, 0, 0), Vector3(12, 0, 8))
	builder.quad(SHADER, Vector3(12, 0, 0), Vector3(20, 2, 0), Vector3(20, 2, 8), Vector3(12, 0, 8), Vector3.UP)
	_floor(builder, Vector3(20, 2, 0), Vector3(32, 2, 8))
	# Strip B, z 12 to 20: a 0.375 m step at the border x = 16.
	_floor(builder, Vector3(0, 0, 12), Vector3(16, 0, 20))
	builder.quad(SHADER, Vector3(16, 0, 12), Vector3(16, 0.375, 12), Vector3(16, 0.375, 20), Vector3(16, 0, 20), Vector3(-1, 0, 0))
	_floor(builder, Vector3(16, 0.375, 12), Vector3(32, 0.375, 20))
	var nav: PlaceNavBake = _baked(builder)
	assert_eq(nav.errors, PackedStringArray(), "no faults")

	for k: int in nav.classes.size():
		var c: NavClass = nav.classes[k]
		var map: RID = await _map(nav, [nav.mesh_of(Vector2i(0, 0), k), nav.mesh_of(Vector2i(1, 0), k),
				nav.mesh_of(Vector2i(0, 1), k), nav.mesh_of(Vector2i(1, 1), k)] as Array[NavigationMesh])
		var slope_goal: Vector3 = Vector3(22, 2, 4)
		var slope: PackedVector3Array = _path(map, Vector3(10, 0, 4), slope_goal)
		assert_true(slope.size() >= 2 and _reached(slope, slope_goal),
				"%s: a path up the slope across the border: %s" % [c.name, slope])
		var step_goal: Vector3 = Vector3(20, 0.375, 16)
		var step: PackedVector3Array = _path(map, Vector3(12, 0, 16), step_goal)
		assert_true(step.size() >= 2 and _reached(step, step_goal),
				"%s: a path up the 0.375 m step at the border: %s" % [c.name, step])


# --- floor sealed in a solid (story 013b, story 013 ruling 9) ------------------------------------

func test_a_closed_0_5_m_platform_and_a_closed_5_m_block_hold_no_class_polygon_under_them_and_the_nearest_point_is_outside() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	_floor(builder, Vector3(0, 0, 0), Vector3(16, 0, 16))
	builder.box(SHADER, Vector3(2, 0, 2), Vector3(6, 0.5, 6), true, 0.0)
	builder.box(SHADER, Vector3(8, 0, 8), Vector3(15, 5, 15), true, 0.0)
	var nav: PlaceNavBake = _baked(builder)
	assert_eq(nav.errors, PackedStringArray(), "no faults")
	var solids: Array[AABB] = [AABB(Vector3(2, 0, 2), Vector3(4, 0.5, 4)), AABB(Vector3(8, 0, 8), Vector3(7, 5, 7))]

	for k: int in nav.classes.size():
		var c: NavClass = nav.classes[k]
		var mesh: NavigationMesh = nav.mesh_of(Vector2i(0, 0), k)
		if mesh == null:
			fail("%s: no mesh" % c.name)
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		for p: int in mesh.get_polygon_count():
			var centre: Vector3 = Vector3.ZERO
			for i: int in mesh.get_polygon(p):
				centre += vertices[i]
			centre /= float(mesh.get_polygon(p).size())
			for solid: AABB in solids:
				assert_false(_inside(solid, centre), "%s: polygon %d at %s is sealed in %s" % [c.name, p, centre, solid])
		var map: RID = await _map(nav, [mesh] as Array[NavigationMesh])
		for solid: AABB in solids:
			var middle: Vector3 = Vector3(solid.get_center().x, 0, solid.get_center().z)
			var nearest: Vector3 = NavigationServer3D.map_get_closest_point(map, middle)
			assert_false(_inside(solid, nearest), "%s: the nearest point to %s is %s, inside the solid" % [c.name, middle, nearest])


# --- walkable floor has collision ---------------------------------------------------------------

func test_a_polygon_with_no_collision_within_0_5_m_below_fails_naming_cell_class_and_map_square() -> void:
	var walked: PlaceBuilder = PlaceBuilderFixtures.builder()
	_floor(walked, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(walked, Vector3(20, 0, 0), Vector3(28, 0, 8))
	var solid: PlaceBuilder = PlaceBuilderFixtures.builder()
	_floor(solid, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_collision = _made(solid)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var nav: PlaceNavBake = _nav()
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]

	nav.bake(walked.triangles(), _collision, cells, CELL_SIZE, _world.space)

	_has(nav.errors, ["cell 1_0", "small", "map square 1,0", "0.5 m"])
	_has(nav.errors, ["cell 1_0", "huge", "map square 1,0"])
	for line: String in nav.errors:
		assert_false(line.contains("cell 0_0"), "the floor with collision passes: %s" % line)


# --- rule 25, reported --------------------------------------------------------------------------

func test_a_0_9_m_passage_a_0_5_m_riser_and_a_45_degree_slope_are_each_listed() -> void:
	var builder: PlaceBuilder = _rule25_place()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space)

	_has(report.lines, ["passage", "0.90 m wide"])
	_has(report.lines, ["riser", "0.50 m"])
	_has(report.lines, ["slope", "45.0 degrees"])
	var passages: int = 0
	for line: String in report.lines:
		if line.contains("riser"):
			assert_false(line.contains("3.00 m"), "a 3 m wall is no riser: %s" % line)
		if line.contains("passage"):
			passages += 1
	assert_eq(passages, 1, "one passage: the floor sealed under the platform is none: %s" % [report.lines])


func test_a_ledge_end_tucked_into_a_mass_is_no_riser_and_the_open_0_5_m_platform_still_is() -> void:
	# Arrange: the rule-25 fixture, and a 0.6 m ledge whose end face (its own call) stands 3 cm inside
	# a 2.5 m mass whose foot is under the floor. The end's outer sample lies inside the mass, and its
	# ray down finds the floor: before ruling 5 that read as a 0.6 m riser.
	var builder: PlaceBuilder = _rule25_place()
	builder.box(SHADER, Vector3(7.97, -0.3, 1), Vector3(9, 2.5, 4), true, 0.0)
	_floor(builder, Vector3(6, 0.6, 2), Vector3(8, 0.6, 3))
	builder.quad(SHADER, Vector3(8, 0, 2), Vector3(8, 0, 3), Vector3(8, 0.6, 3), Vector3(8, 0.6, 2), Vector3.RIGHT)
	var tucked: String = builder.triangles()[-1].call_label()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	# Act
	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space)

	# Assert
	_has(report.lines, ["riser", "0.50 m"])
	for line: String in report.lines:
		assert_false(line.contains("riser") and line.contains("%s at" % tucked), "the tucked end is no riser: %s" % line)


func test_an_arrival_on_a_part_on_a_cannot_stand_kind_or_without_room_for_the_cylinder_fails_and_a_good_one_passes() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(12, 0, 4))
	builder.ground(&"deep_water")
	_floor(builder, Vector3(0, 0, 6), Vector3(4, 0, 10))
	builder.ground(&"stone")
	builder.box(SHADER, Vector3(8, 1.2, 0), Vector3(12, 1.5, 4), true, 0.0)
	builder.part("test/lift/cage", &"lift")
	builder.box(SHADER, Vector3(4, 0, 6), Vector3(6, 0.5, 8), true, 0.0)
	builder.end_part()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())
	var arrivals: Array[PlacementInfo] = [_arrival("good", Vector3(2, 0, 2)), _arrival("on_part", Vector3(5, 0.5, 7)),
			_arrival("in_water", Vector3(2, 0, 8)), _arrival("low", Vector3(10, 0, 2))]

	var faults: PackedStringArray = report.check_arrivals(arrivals, _collision, [&"deep_water"] as Array[StringName], _world.space)

	_has(faults, ["on_part", "part"])
	_has(faults, ["in_water", "deep_water"])
	_has(faults, ["low", "0.4 by 1.8 m"])
	for line: String in faults:
		assert_false(line.contains("'good'"), "the arrival on open stone passes: %s" % line)


# --- rule 25: gaps and kinds (story 013c) ---------------------------------------------------------

func test_a_2_m_gap_between_two_floors_with_nothing_below_is_one_gap_candidate_and_gaps_with_floor_below_or_over_3_5_m_are_none() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(4, 0, 4))
	_floor(builder, Vector3(6, 0, 0), Vector3(10, 0, 4))
	_floor(builder, Vector3(0, 0, 8), Vector3(4, 0, 12))
	_floor(builder, Vector3(6, 0, 8), Vector3(10, 0, 12))
	_floor(builder, Vector3(4, -1, 8), Vector3(6, -1, 12))
	_floor(builder, Vector3(0, 0, 16), Vector3(4, 0, 20))
	_floor(builder, Vector3(8, 0, 16), Vector3(12, 0, 20))
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space)

	var gaps: PackedStringArray = PackedStringArray()
	for line: String in report.lines:
		if line.contains("gap"):
			gaps.append(line)
	assert_eq(gaps.size(), 1, "one gap candidate: %s" % [gaps])
	_has(gaps, ["gap candidate", "2.00 m", "quad #1", "quad #2", "(4.00, 0.00, 0.00)", "(4.00, 0.00, 4.00)", "(6.00, 0.00, 0.00)", "(6.00, 0.00, 4.00)"])


func test_a_carrying_part_whose_top_holds_no_1_6_m_disc_is_named_with_the_largest_disc_and_one_that_holds_it_is_not() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(16, 0, 10))
	builder.part("test/lift/small", &"lift")
	builder.box(SHADER, Vector3(2, 0, 2), Vector3(3.2, 0.5, 4), true, 0.0)
	builder.end_part()
	builder.part("test/lift/big", &"lift")
	builder.box(SHADER, Vector3(8, 0, 2), Vector3(10, 0.5, 4), true, 0.0)
	builder.end_part()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space, builder.parts())

	_has(report.lines, ["ridden top", "1.6 m", "test/lift/small", "box #1", "1.20 m"])
	for line: String in report.lines:
		assert_false(line.contains("test/lift/big"), "the 2 m top holds the disc: %s" % line)


func test_a_4_m_gap_from_a_parts_top_is_a_gap_candidate_and_4_m_between_two_floors_is_none() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(4, 0, 3))
	_floor(builder, Vector3(8, 0, 0), Vector3(12, 0, 3))
	_floor(builder, Vector3(8, 0, 8), Vector3(12, 0, 12))
	builder.part("test/bridge/deck", &"bridge")
	builder.box(SHADER, Vector3(0, -0.5, 8), Vector3(4, 0, 12), true, 0.0)
	builder.end_part()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space, builder.parts())

	var gaps: PackedStringArray = PackedStringArray()
	for line: String in report.lines:
		if line.contains("gap"):
			gaps.append(line)
	assert_eq(gaps.size(), 1, "one gap candidate, the part's: %s" % [gaps])
	_has(gaps, ["gap candidate", "4.00 m", "quad #3 edge (8.00, 0.00, 8.00)-(8.00, 0.00, 12.00) to box #1"])


func test_a_walkable_face_with_no_ground_kind_is_named_by_its_builder_call() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	_floor(builder, Vector3(0, 0, 0), Vector3(4, 0, 4))
	builder.ground(&"stone")
	_floor(builder, Vector3(4, 0, 0), Vector3(8, 0, 4))
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var report: PlaceRule25Report = PlaceRule25Report.new(_nav())

	report.run(builder.triangles(), _collision, [Vector2i(0, 0)] as Array[Vector2i], CELL_SIZE, _world.space)

	_has(report.lines, ["no ground kind", "quad #1"])
	for line: String in report.lines:
		assert_false(line.contains("no ground kind") and line.contains("quad #3"), "the stone floor has its kind: %s" % line)


func test_the_reports_lines_are_the_same_on_two_runs_and_grouped_in_a_fixed_order() -> void:
	var runs: Array[PackedStringArray] = []
	for i: int in 2:
		var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
		_floor(builder, Vector3(0, 0, -6), Vector3(4, 0, -2))
		_rule25_into(builder)
		var collision: PlaceCollisionBake = _made(builder)
		var world: World3D = World3D.new()
		collision.add_bodies(world.space)
		var report: PlaceRule25Report = PlaceRule25Report.new(_nav())
		report.run(builder.triangles(), collision, [Vector2i(0, 0), Vector2i(0, -1)] as Array[Vector2i], CELL_SIZE, world.space)
		collision.free_bodies()
		runs.append(report.lines)

	assert_eq(runs[0], runs[1], "the same lines in the same order")
	var groups: PackedStringArray = PackedStringArray()
	for line: String in runs[0]:
		for word: String in ["the mesh", "slope", "riser", "passage", "gap candidate", "no ground kind"]:
			if line.begins_with("rule 25: " + word) and (groups.is_empty() or groups[groups.size() - 1] != word):
				groups.append(word)
	assert_eq(groups, PackedStringArray(["the mesh", "slope", "riser", "passage", "gap candidate", "no ground kind"]),
			"each kind of line once, in the fixed order: %s" % [runs[0]])


# --- helpers ------------------------------------------------------------------------------------

## The shipped navigation data, as a fresh object a test may change.
func _nav() -> PlaceNavBake:
	return PlaceNavBake.read_file(PlaceNavBake.FILE, PackedStringArray())


## Builds collision for `builder`, adds its bodies to a scratch world, and bakes every class for
## the cells the collision holds.
func _baked(builder: PlaceBuilder) -> PlaceNavBake:
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var nav: PlaceNavBake = _nav()
	nav.bake(builder.triangles(), _collision, _collision.cells, CELL_SIZE, _world.space)
	return nav


func _made(builder: PlaceBuilder) -> PlaceCollisionBake:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	var collision: PlaceCollisionBake = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX,
			PlaceBuilderFixtures.ground_kinds())
	collision.build(mesh, triangles)
	return collision


## A floor from `lo` to `hi` (corners in x and z, `lo.y` and `hi.y` its two edges' heights along x).
func _floor(builder: PlaceBuilder, lo: Vector3, hi: Vector3) -> void:
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(lo.x, lo.y, hi.z), Vector3.UP)


## The rule-25 fixture in cell 0_0: a 16 by 10 m floor; two 3 m walls 0.3 m thick leaving a 0.9 m
## gap at z 4.55 to 5.45; a 0.5 m platform at x 11 to 14; and a 45 degree ramp at z 12 to 15.
func _rule25_place() -> PlaceBuilder:
	return _rule25_into(PlaceBuilderFixtures.builder())


## Adds `_rule25_place`'s floor, walls, platform and ramp to `builder` and returns it.
func _rule25_into(builder: PlaceBuilder) -> PlaceBuilder:
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(16, 0, 10))
	builder.box(SHADER, Vector3(4, 0, 0), Vector3(4.3, 3, 4.55), true, 0.0)
	builder.box(SHADER, Vector3(4, 0, 5.45), Vector3(4.3, 3, 10), true, 0.0)
	builder.box(SHADER, Vector3(11, 0, 2), Vector3(14, 0.5, 8), true, 0.0)
	builder.quad(SHADER, Vector3(1, 0, 12), Vector3(4, 0, 12), Vector3(4, 3, 15), Vector3(1, 3, 15), Vector3(0, 1, -1))
	return builder


func _arrival(id: String, at: Vector3) -> PlacementInfo:
	var info: PlacementInfo = PlacementInfo.new()
	info.id = id
	info.kind = &"arrival"
	info.arrival = true
	info.transform = Transform3D(Basis.IDENTITY, at)
	return info


## The least and greatest x of a mesh's vertices.
func _x_range(mesh: NavigationMesh) -> Vector2:
	var lo: float = INF
	var hi: float = -INF
	for v: Vector3 in mesh.get_vertices():
		lo = minf(lo, v.x)
		hi = maxf(hi, v.x)
	return Vector2(lo, hi)


## A fresh map at the bake's cell figures holding `meshes`, synced; freed in `after_each`.
func _map(nav: PlaceNavBake, meshes: Array[NavigationMesh]) -> RID:
	var map: RID = NavigationServer3D.map_create()
	_rids.append(map)
	NavigationServer3D.map_set_cell_size(map, nav.cell_size)
	NavigationServer3D.map_set_cell_height(map, nav.cell_height)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_active(map, true)
	for mesh: NavigationMesh in meshes:
		if mesh == null:
			continue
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


## True when `point` is inside `solid` seen from above and below its top.
func _inside(solid: AABB, point: Vector3) -> bool:
	return point.x > solid.position.x and point.x < solid.end.x and point.z > solid.position.z \
			and point.z < solid.end.z and point.y < solid.end.y


## True when `path` ends within GOAL_TOLERANCE across and GOAL_RISE up or down of `goal`.
func _reached(path: PackedVector3Array, goal: Vector3) -> bool:
	if path.size() < 2:
		return false
	var end: Vector3 = path[path.size() - 1]
	return Vector2(end.x - goal.x, end.z - goal.z).length() <= GOAL_TOLERANCE and absf(end.y - goal.y) <= GOAL_RISE


func _has(lines: PackedStringArray, parts: Array[String]) -> void:
	for line: String in lines:
		var all: bool = true
		for part: String in parts:
			all = all and line.contains(part)
		if all:
			return
	fail("no line holds all of %s in %s" % [parts, lines])
