## Place pipeline story 043: stairs and switchbacks rise between two marks at equal risers on the
## builder's worn flights, and terraces step ground up behind battered retaining walls, their levels
## joined only by declared stairs. The navigation tests bake in a scratch `World3D` and map, freed in
## `after_each`, as `place_nav_test.gd` does.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const ROWS: Array[StringName] = [&"kept", &"unworn", &"yielding"]
const FROM: Vector3 = Vector3(2.0, 0.0, 4.0)
## Criterion 1's rise, and a run that holds its 20 steps in two flights and a landing at 0.5 m.
const RISE: float = 3.6
const RUN: float = 11.6
const WIDTH: float = 1.4
const TURNS: int = 3
const NEAR: float = 1e-4
const CELL_SIZE: float = 16.0
const GOAL_TOLERANCE: float = 0.2
const GOAL_RISE: float = 0.4
const SYNC_TICKS: int = 30
## The two terraces of criterion 3: line z, rise and stair position along the line.
const T1_Z: float = 10.0
const T1_RISE: float = 1.8
const T2_RISE: float = 0.9
const LEVEL_DEPTH: float = 3.2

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


# --- criterion 1 ----------------------------------------------------------------------------------

func test_a_3_6_m_rise_has_20_steps_with_risers_equal_within_the_rows_riser_spread() -> void:
	for row: StringName in ROWS:
		# Arrange
		var builder: PlaceBuilder = _builder(_row(row))
		var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
		# Act
		stairs.stairs(builder, FROM, FROM + Vector3(RUN, RISE, 0.0), WIDTH, &"flight")
		# Assert
		var plan: PlaceKitStairs.Plan = stairs.last_plan()
		assert_eq(builder.errors(), PackedStringArray(), "row %s: built" % row)
		if plan == null:
			continue
		assert_eq(plan.step_count(), roundi(RISE / 0.18), "row %s: the step count nearest 3.6 / 0.18" % row)
		var spread: float = _row(row).riser_spread
		for name: StringName in plan.names:
			for r: float in builder.wear_record(name)["risers"]:
				assert_true(absf(r - plan.riser) <= spread + NEAR, "row %s %s: riser %.4f within %.3f of %.4f"
						% [row, name, r, spread, plan.riser])


func test_a_3_6_m_rise_meets_its_target_within_0_02_m_and_splits_by_a_landing_over_12_risers() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"unworn"))
	var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
	var to: Vector3 = FROM + Vector3(RUN, RISE, 0.0)
	# Act
	stairs.stairs(builder, FROM, to, WIDTH, &"flight")
	# Assert
	var plan: PlaceKitStairs.Plan = stairs.last_plan()
	assert_true(plan != null, "built: %s" % [builder.errors()])
	if plan == null:
		return
	var top: float = -INF
	for t: BuilderTriangle in builder.triangles():
		if t.walked_only and t.call_name == &"stair":
			top = maxf(top, maxf(t.a.y, maxf(t.b.y, t.c.y)))
	assert_true(absf(top - to.y) <= 0.02, "the top walked tread is %.4f m, the mark %.2f m" % [top, to.y])
	assert_eq(plan.names.size(), 2, "20 risers over 12 a flight make two flights")
	assert_eq(plan.landing_depths, PackedFloat64Array([1.6]), "one landing 1.6 m deep")
	assert_true(absf(plan.landing_tops[0] - FROM.y - plan.steps[0] * plan.riser) <= NEAR, "the landing is at the first flight's head")


func test_a_3_6_m_rise_leaves_no_riser_over_0_4_m_in_the_rule_25_report() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	_floor(builder, Vector3(0, 0, 0), Vector3(15.9, 0, 8))
	var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
	stairs.stairs(builder, FROM, FROM + Vector3(RUN, RISE, 0.0), WIDTH, &"flight")
	# The mass the flights' backs run into (toward -z), laid by the place, over 2 m above the head. Its
	# face is at the stair's back edge, so the whole worn back tuck runs into it (a face 0.3 m back,
	# 5 cm inside the tuck, left a slot to the floor where the worn edge strayed past it).
	builder.box(SHADER, Vector3(FROM.x - 0.5, -0.3, FROM.z - WIDTH * 0.5 - 1.2), Vector3(FROM.x + RUN + 0.5, RISE + 2.2,
			FROM.z - WIDTH * 0.5), true, 0.0)
	# Act: the report reads the flights' treads and risers against the whole place's collision. A
	# free-standing stair's sides and its landings' sides are ledges 0.4 to 2.0 m high, which rule 25
	# rightly lists as risers; the place guards those with the masses it lays, not the stair.
	var nav: PlaceNavBake = _baked(builder)
	var steps: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == &"stair" and absf(t.facing().normalized().z) < 0.5:
			steps.append(t)
	var report: PlaceRule25Report = PlaceRule25Report.new(nav)
	report.run(steps, _collision, _collision.cells, CELL_SIZE, _world.space)
	# Assert
	assert_true(steps.size() > 0, "the flights' treads and risers are read")
	for line: String in report.lines:
		assert_false(line.begins_with("rule 25: riser"), "no riser over 0.4 m: %s" % line)
		assert_false(line.begins_with("rule 25: slope"), "no slope over 40 degrees: %s" % line)


func test_a_stair_whose_run_is_too_short_for_its_steps_is_refused_naming_going_min() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
	# Act
	stairs.stairs(builder, FROM, FROM + Vector3(5.0, RISE, 0.0), WIDTH, &"steep")
	# Assert
	var problems: PackedStringArray = builder.check()
	assert_eq(problems.size(), 1, "one problem: %s" % [problems])
	if problems.size() == 1:
		assert_true(problems[0].contains("kit stair 'steep'") and problems[0].contains("going_min"), problems[0])


# --- criterion 2 ----------------------------------------------------------------------------------

func test_a_switchback_of_3_turns_reverses_on_landings_at_least_1_6_m_deep() -> void:
	for row: StringName in ROWS:
		# Arrange
		var builder: PlaceBuilder = _builder(_row(row))
		var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
		# Act
		stairs.switchback(builder, FROM, _switchback_to(), WIDTH, TURNS, &"zigzag")
		# Assert
		var plan: PlaceKitStairs.Plan = stairs.last_plan()
		assert_eq(builder.check(), PackedStringArray(), "row %s: built" % row)
		if plan == null:
			continue
		assert_eq(plan.names.size(), TURNS + 1, "row %s: four flights" % row)
		assert_eq(plan.landing_depths.size(), TURNS, "row %s: a landing at each turn" % row)
		for depth: float in plan.landing_depths:
			assert_true(depth >= 1.6 - NEAR, "row %s: a landing %.2f m deep" % [row, depth])
		for i: int in plan.names.size() - 1:
			assert_true(plan.alongs[i].dot(plan.alongs[i + 1]) < -1.0 + NEAR, "row %s: flight %d reverses" % [row, i + 1])
		# The landings' own top faces are at least 1.6 m deep along the run. A plinth's top shares a
		# landing's height and lies over the flights' runs, so only faces beyond the runs are counted.
		var deepest: Dictionary[float, Vector2] = {}
		var run_lo: float = FROM.x
		var run_hi: float = FROM.x + plan.runs[0]
		for t: BuilderTriangle in builder.triangles():
			var mid_x: float = (t.a.x + t.b.x + t.c.x) / 3.0
			if t.call_name == &"quad" and t.facing().y > 0.99 and (mid_x < run_lo or mid_x > run_hi):
				var y: float = snappedf(t.a.y, 0.001)
				var span: Vector2 = deepest.get(y, Vector2(INF, -INF))
				for p: Vector3 in [t.a, t.b, t.c]:
					span = Vector2(minf(span.x, p.x), maxf(span.y, p.x))
				deepest[y] = span
		for top: float in plan.landing_tops:
			var span: Vector2 = deepest.get(snappedf(top, 0.001), Vector2.ZERO)
			assert_true(span.y - span.x >= 1.6 - NEAR, "row %s: the landing at %.2f m is %.2f m deep"
					% [row, top, span.y - span.x])


func test_a_switchback_of_3_turns_has_no_two_flights_overlapping_in_plan() -> void:
	for row: StringName in ROWS:
		# Arrange
		var builder: PlaceBuilder = _builder(_row(row))
		var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
		# Act
		stairs.switchback(builder, FROM, _switchback_to(), WIDTH, TURNS, &"zigzag")
		# Assert: each flight's drawn and walked faces, as a band across the lanes (z).
		var bands: Dictionary[int, Vector2] = {}
		for t: BuilderTriangle in builder.triangles():
			if t.call_name != &"stair":
				continue
			var band: Vector2 = bands.get(t.call_number, Vector2(INF, -INF))
			for p: Vector3 in [t.a, t.b, t.c]:
				band = Vector2(minf(band.x, p.z), maxf(band.y, p.z))
			bands[t.call_number] = band
		assert_eq(bands.size(), TURNS + 1, "row %s: four flights" % row)
		for i: int in range(1, bands.size()):
			assert_true(bands[i].y < bands[i + 1].x, "row %s: flight %d ends at z %.3f before flight %d starts at %.3f"
					% [row, i, bands[i].y, i + 1, bands[i + 1].x])


func test_a_small_path_climbs_a_switchback_of_3_turns() -> void:
	# Arrange: the ground, the switchback, and a head floor beyond the last flight.
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	_floor(builder, Vector3(0, 0, 0), Vector3(15.9, 0, 15.9))
	var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
	var to: Vector3 = _switchback_to()
	stairs.switchback(builder, FROM, to, WIDTH, TURNS, &"zigzag")
	builder.box(SHADER, Vector3(FROM.x - 2.0, -0.3, to.z - WIDTH * 0.5), Vector3(FROM.x, RISE, to.z + WIDTH * 0.5 + 0.35), true, 0.0)
	assert_eq(builder.check(), PackedStringArray(), "built")
	# Act
	var nav: PlaceNavBake = _baked(builder)
	var map: RID = await _map(nav, _class_meshes(nav, &"small"))
	var goal: Vector3 = Vector3(FROM.x - 1.0, RISE, to.z)
	var path: PackedVector3Array = _path(map, Vector3(FROM.x - 1.0, 0.0, FROM.z), goal)
	# Assert
	assert_true(_reached(path, goal), "a small path climbs from the foot to the head: %s" % [path])


# --- criterion 3 ----------------------------------------------------------------------------------

func test_two_terraces_have_levels_at_least_3_m_deep_and_a_shallower_level_is_refused() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	# Act
	var plans: Array[PlaceKitTerrace.Plan] = _two_terraces(builder, true)
	var shallow: PlaceKitTerrace = PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets())
	shallow.terrace(builder, Vector3(0, 0, 30), Vector3(12, 0, 30), T1_RISE, &"shallow", {"depth": 2.9})
	# Assert
	for plan: PlaceKitTerrace.Plan in plans:
		assert_true(plan.depth >= 3.0, "a level %.2f m deep" % plan.depth)
	var level_one: float = (T1_Z - plans[0].top_back) - (plans[1].origin.z)
	assert_true(level_one >= 3.0 - NEAR, "level one runs %.2f m from wall to wall" % level_one)
	var lines: PackedStringArray = builder.check()
	assert_eq(lines.size(), 1, "only the shallow terrace is refused: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].contains("kit terrace 'shallow'") and lines[0].contains("level_depth_min"), lines[0])


func test_each_retaining_walls_height_equals_its_level_difference_within_0_05_m() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	# Act
	var plans: Array[PlaceKitTerrace.Plan] = _two_terraces(builder, true)
	# Assert: the earth's top over the line against the courses laid. A stair's cheek (the upper
	# terrace's stands on level one) is not the earth.
	for plan: PlaceKitTerrace.Plan in plans:
		var earth_top: float = -INF
		for t: BuilderTriangle in builder.triangles():
			if _in_a_cheek(plans, (t.a + t.b + t.c) / 3.0):
				continue
			if t.call_name == &"quad" and t.facing().y > 0.99 and absf(t.a.z - plan.origin.z) < 30.0:
				if t.a.z < plan.origin.z - plan.top_back + NEAR and t.a.z > plan.origin.z - plan.top_back - plan.depth - NEAR:
					earth_top = maxf(earth_top, t.a.y)
		for wall: AshlarWall in plan.walls:
			var courses: float = 0.0
			for c: float in wall.last_layout().courses:
				courses += c
			assert_true(absf(courses - (earth_top - plan.origin.y)) <= 0.05,
					"a wall %.3f m high for a level difference of %.3f m" % [courses, earth_top - plan.origin.y])


func test_a_retaining_wall_leans_back_by_its_5_degree_batter_from_data() -> void:
	# Arrange: one wall battered as shipped and the same wall plumb, from the same seed and name.
	var battered: PlaceBuilder = _builder(_row(&"kept"))
	var plumb: PlaceBuilder = _builder(_row(&"kept"))
	var knobs: PlaceKitStairKnobs = _stair_knobs()
	var a: Vector3 = Vector3(0, 0, T1_Z)
	var b: Vector3 = Vector3(8, 0, T1_Z)
	# Act
	PlaceKitTerrace.new(knobs, _wall_knobs(), _budgets()).retaining_wall(battered, a, b, T1_RISE, &"bank")
	PlaceKitTerrace.new(knobs, _wall_knobs(), _budgets()).retaining_wall(plumb, a, b, T1_RISE, &"bank", {"batter_deg": 0.0})
	# Assert: every point stands back (toward -z) by its height times tan 5 degrees.
	assert_eq(knobs.batter_deg, 5.0, "the shipped batter")
	var lean: float = tan(deg_to_rad(knobs.batter_deg))
	var one: Array[BuilderTriangle] = battered.triangles()
	var two: Array[BuilderTriangle] = plumb.triangles()
	assert_eq(one.size(), two.size(), "the same stones")
	var worst: float = 0.0
	for i: int in mini(one.size(), two.size()):
		for k: int in 3:
			var p: Vector3 = [one[i].a, one[i].b, one[i].c][k]
			var q: Vector3 = [two[i].a, two[i].b, two[i].c][k]
			worst = maxf(worst, absf((p.z - q.z) + (q.y - a.y) * lean) + absf(p.x - q.x) + absf(p.y - q.y))
	assert_true(worst <= NEAR, "every point leans back by its height times tan 5 degrees (worst %.6f m)" % worst)


func test_a_retaining_wall_lays_its_front_face_only() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(_row(&"kept"))
	var terrace: PlaceKitTerrace = PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets())
	# Act
	terrace.retaining_wall(builder, Vector3(0, 0, T1_Z), Vector3(8, 0, T1_Z), T1_RISE, &"bank")
	# Assert: no point lies behind the wall's middle, once its batter and its lean and bulge are taken off.
	var plan: PlaceKitTerrace.Plan = terrace.last_plan()
	var wall: AshlarWall = plan.walls[0]
	var lean: float = tan(deg_to_rad(plan.batter_deg))
	var behind: float = 0.0
	for t: BuilderTriangle in builder.triangles():
		for p: Vector3 in [t.a, t.b, t.c]:
			var local: Vector3 = plan.frames[0].affine_inverse() * p
			var z: float = local.z + local.y * lean - wall.out_of_true(local.x, local.y)
			behind = minf(behind, z)
	assert_true(behind >= -NEAR, "nothing is laid behind the wall's middle (%.4f m)" % behind)
	assert_eq(builder.check(), PackedStringArray(), "built")


func test_two_terraces_join_only_by_the_stairs_the_script_declared() -> void:
	# Arrange: the same two terraces, the upper one with its stair and without.
	var reached: Array[bool] = []
	for declared: bool in [true, false]:
		var builder: PlaceBuilder = _builder(_row(&"kept"))
		_floor(builder, Vector3(0, 0, T1_Z), Vector3(12, 0, 15.9))
		var plans: Array[PlaceKitTerrace.Plan] = _two_terraces(builder, declared)
		assert_eq(builder.check(), PackedStringArray(), "built, stair %s" % declared)
		# Act
		var nav: PlaceNavBake = _baked(builder)
		var map: RID = await _map(nav, _class_meshes(nav, &"small"))
		var start: Vector3 = Vector3(6.0, 0.0, 15.0)
		var level_one: Vector3 = Vector3(6.0, T1_RISE, plans[1].origin.z + 1.5)
		var level_two: Vector3 = Vector3(6.0, T1_RISE + T2_RISE, plans[1].origin.z - plans[1].top_back - 1.5)
		assert_true(_reached(_path(map, start, level_one), level_one), "level one is reached by its stair (stair %s)" % declared)
		var two_path: PackedVector3Array = _path(map, Vector3(level_one.x, T1_RISE, level_one.z), level_two)
		reached.append(_reached(two_path, level_two))
		assert_true(reached[-1] == declared, "stair %s: the path from level one toward level two ends at %s"
				% [declared, two_path[two_path.size() - 1] if two_path.size() > 0 else Vector3.INF])
		after_each()
	# Assert
	assert_eq(reached, [true, false] as Array[bool], "level two is reached with its stair and not without")


# --- criterion 4 ----------------------------------------------------------------------------------

func test_every_step_is_within_its_shipped_stair_step_budget_on_every_wear_row() -> void:
	for row: StringName in ROWS:
		# Arrange
		var builder: PlaceBuilder = _builder(_row(row))
		var problems: PackedStringArray = PackedStringArray()
		var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
		var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), budgets)
		# Act
		var made: int = stairs.stairs(builder, FROM, FROM + Vector3(RUN, RISE, 0.0), WIDTH, &"flight")
		# Assert
		var steps: int = stairs.last_plan().step_count() if stairs.last_plan() != null else 1
		var allowed: float = budgets.triangles_per(PlaceKitStairs.KIND) if budgets != null else 0.0
		assert_true(made > 0 and float(made) / steps <= allowed, "row %s: %d triangles over %d steps, %.1f a step against %.0f"
				% [row, made, steps, float(made) / steps, allowed])
		assert_eq(builder.check(), PackedStringArray(), "row %s: %d triangles over %d steps, %.1f a step against %.0f"
				% [row, made, steps, float(made) / steps, allowed])


func test_every_step_collides_on_its_tread_and_its_riser() -> void:
	for row: StringName in ROWS:
		# Arrange
		var builder: PlaceBuilder = _builder(_row(row))
		var stairs: PlaceKitStairs = PlaceKitStairs.new(_stair_knobs(), _budgets())
		# Act
		stairs.stairs(builder, FROM, FROM + Vector3(RUN, RISE, 0.0), WIDTH, &"flight")
		# Assert: over each step's middle a solid tread faces up, and before it a solid riser faces down the run.
		var plan: PlaceKitStairs.Plan = stairs.last_plan()
		if plan == null:
			assert_true(false, "row %s: built: %s" % [row, builder.errors()])
			continue
		for f: int in plan.names.size():
			var goings: PackedFloat64Array = builder.wear_record(plan.names[f])["goings"]
			var u: float = 0.0
			for i: int in plan.steps[f]:
				var x: float = plan.feet[f].x + u + goings[i] * 0.5
				var riser_x: float = plan.feet[f].x + u
				u += goings[i]
				var tread: bool = false
				var riser: bool = false
				for t: BuilderTriangle in builder.triangles():
					if not t.solid or t.call_name != &"stair":
						continue
					var n: Vector3 = t.facing()
					var lo: float = minf(t.a.x, minf(t.b.x, t.c.x))
					var hi: float = maxf(t.a.x, maxf(t.b.x, t.c.x))
					tread = tread or (n.y > 0.9 and lo <= x and hi >= x)
					riser = riser or (n.x < -0.9 and absf((lo + hi) * 0.5 - riser_x) < 0.1)
				assert_true(tread and riser, "row %s flight %d step %d: tread %s, riser %s" % [row, f, i, tread, riser])


func test_the_shipped_stair_knobs_read_clean_and_a_bad_field_is_refused_naming_it() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	var bad: PackedStringArray = PackedStringArray()
	var rows: Dictionary = {}
	for field: StringName in PlaceKitStairKnobs.fields():
		rows[String(field)] = 1.0
	rows["landing_depth"] = 1.2
	rows["landing_depth_min"] = 1.6
	rows["riser"] = 0.5
	rows["riser_max"] = 0.4
	PlaceKitStairKnobs.from_dict(rows, bad)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped file reads clean")
	assert_true(knobs != null and knobs.riser == 0.18 and knobs.landing_depth_min == 1.6 and knobs.batter_deg == 5.0,
			"the story's figures")
	assert_eq(bad.size(), 2, "the riser and the landing are refused: %s" % [bad])


# --- helpers --------------------------------------------------------------------------------------

func _builder(knobs: PlaceWearKnobs) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	builder.room(&"outside", [AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.set_wear(knobs)
	return builder


func _row(row_name: StringName) -> PlaceWearKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, row_name, problems)
	assert_eq(problems, PackedStringArray(), "row %s reads" % row_name)
	return knobs


func _stair_knobs() -> PlaceKitStairKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the stair knobs read")
	return knobs


func _wall_knobs() -> PlaceKitWallKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)
	assert_eq(problems, PackedStringArray(), "the wall row reads")
	return knobs


# Budgets wide enough that only the criterion under test can fail a check.
func _budgets() -> PlaceKitBudgets:
	var rows: Dictionary = {}
	for kind: StringName in PlaceKitBudgets.KINDS:
		rows[String(kind)] = {"triangles": 100000, "per": "piece"}
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, problems)
	assert_eq(problems.size(), 0, "the fixture budgets are sound: %s" % [problems])
	return budgets


# The switchback's target: three lanes over along +z, at the first flight's foot line, 3.6 m up.
func _switchback_to() -> Vector3:
	var k: PlaceKitStairKnobs = _stair_knobs()
	return FROM + Vector3(0.0, RISE, TURNS * (WIDTH + k.flight_gap))


# Terrace one along z = T1_Z with its stair at x 9; terrace two on its level, behind it, with its
# stair at x 3 when `declared`. Returns their plans.
func _two_terraces(builder: PlaceBuilder, declared: bool) -> Array[PlaceKitTerrace.Plan]:
	var one: PlaceKitTerrace = PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets())
	one.terrace(builder, Vector3(0, 0, T1_Z), Vector3(12, 0, T1_Z), T1_RISE, &"lower",
			{"depth": LEVEL_DEPTH, "stairs": [{"at": 9.0, "width": WIDTH}]})
	var z2: float = T1_Z - one.last_plan().top_back - LEVEL_DEPTH
	var two: PlaceKitTerrace = PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets())
	two.terrace(builder, Vector3(0, T1_RISE, z2), Vector3(12, T1_RISE, z2), T2_RISE, &"upper",
			{"depth": LEVEL_DEPTH, "base": 0.0, "stairs": [{"at": 3.0, "width": WIDTH}] if declared else []})
	return [one.last_plan(), two.last_plan()] as Array[PlaceKitTerrace.Plan]


# True when `point` lies within any of `plans`' stair cheeks, their faces included.
func _in_a_cheek(plans: Array[PlaceKitTerrace.Plan], point: Vector3) -> bool:
	for plan: PlaceKitTerrace.Plan in plans:
		var p: Vector3 = point - plan.origin
		var local: Vector3 = Vector3(p.dot(plan.along), p.y, p.dot(plan.out))
		for i: int in range(0, plan.cheeks.size(), 2):
			if AABB(plan.cheeks[i], plan.cheeks[i + 1] - plan.cheeks[i]).grow(NEAR).has_point(local):
				return true
	return false


func _floor(builder: PlaceBuilder, lo: Vector3, hi: Vector3) -> void:
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(lo.x, lo.y, hi.z), Vector3.UP)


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
