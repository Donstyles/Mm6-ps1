## Place pipeline story 041: every kit piece is built through one contract (`PlaceKitPiece.build`)
## and held to a triangle budget; the ashlar wall has irregular seeded courses and stones, larger
## corner stones, leans or bulges within 2 percent of its height, has no straight or level top, is
## bit-identical for one seed, and between two rooms is built once from each side and collides on
## both faces. FAR builds the NEAR form until story 038 (lead ruling 2).
extends "res://tests/support/test_case.gd"

## The story's wall: 12 m long, 3 m high; 0.7 m thick.
const LENGTH: float = 12.0
const HEIGHT: float = 3.0
const THICK: float = 0.7
## The story's figures (acceptance criteria 2 and 3).
const COURSE_LEAST: float = 0.3
const COURSE_MOST: float = 0.5
const JOINT_OFFSET_LEAST: float = 0.15
const OUT_OF_TRUE_SHARE: float = 0.02
## The story's wall budget, triangles per square metre of face.
const WALL_BUDGET: float = 40.0
## The wall figures, as the shipped `kept` row holds them (a fixture, not the file).
const WALL_ROW: Dictionary = {"course_min": 0.3, "course_max": 0.5, "stone_min": 0.55, "stone_max": 1.05,
		"corner_min": 1.1, "corner_max": 1.5, "joint_offset_min": 0.15, "joint_half": 0.01, "bevel": 0.025,
		"face_back": 0.04, "bed_sink": 0.02, "proud_spread": 0.015, "corner_jitter": 0.015, "foot_sink": 0.3,
		"lean_max": 0.01, "bulge_min": 0.003, "bulge_max": 0.01, "out_of_true_max": 0.02, "top_spread": 0.04,
		"top_tilt_max_deg": 3.0, "break_share": 0.2, "break_drop_min": 0.2, "break_drop_max": 0.4,
		"core_step": 1.5, "pier_min": 0.6, "pier_joint_spread": 0.25, "abut_margin": 0.1}
## Seeds tried where one seed could pass by luck.
const SEEDS: Array[int] = [7, 11, 404, 9001, 123456]


func test_course_heights_lie_from_0_3_to_0_5_m_and_never_all_alike() -> void:
	for place_seed: int in SEEDS:
		var layout: AshlarWall.Layout = _laid(place_seed).last_layout()

		var total: float = 0.0
		var distinct: Dictionary[float, bool] = {}
		for h: float in layout.courses:
			assert_ge(h, COURSE_LEAST - 1e-9, "seed %d: a course %.3f m high" % [place_seed, h])
			assert_le(h, COURSE_MOST + 1e-9, "seed %d: a course %.3f m high" % [place_seed, h])
			total += h
			distinct[snappedf(h, 1e-4)] = true
		assert_almost_eq(total, HEIGHT, 1e-9, "seed %d: the courses fill the height" % place_seed)
		assert_true(distinct.size() > 1, "seed %d: course heights vary: %s" % [place_seed, layout.courses])


func test_vertical_joints_in_adjacent_courses_are_offset_by_at_least_0_15_m() -> void:
	for place_seed: int in SEEDS:
		var layout: AshlarWall.Layout = _laid(place_seed).last_layout()

		var least: float = _least_joint_offset(layout)
		assert_ge(least, JOINT_OFFSET_LEAST, "seed %d: least joint offset %.4f m" % [place_seed, least])


func test_corner_stones_are_larger_than_field_stones() -> void:
	for place_seed: int in SEEDS:
		var layout: AshlarWall.Layout = _laid(place_seed).last_layout()

		var corners: int = 0
		for course: int in layout.courses.size():
			var longest_field: float = 0.0
			var shortest_corner: float = INF
			for stone: AshlarWall.Stone in layout.stones:
				if stone.course != course:
					continue
				if stone.corner:
					shortest_corner = minf(shortest_corner, stone.length())
					corners += 1
					assert_eq(stone.face, 0, "a corner stone runs through the wall")
				else:
					longest_field = maxf(longest_field, stone.length())
			assert_true(shortest_corner > longest_field, "seed %d course %d: corner %.2f m, field up to %.2f m"
					% [place_seed, course, shortest_corner, longest_field])
		assert_eq(corners, 2 * layout.courses.size(), "a corner stone at each end of every course")


func test_the_wall_leans_or_bulges_by_at_most_2_percent_of_its_height() -> void:
	for place_seed: int in SEEDS:
		var bent: PlaceBuilder = _builder(place_seed)
		var wall: AshlarWall = _wall()
		wall.build(bent, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")
		var true_builder: PlaceBuilder = _builder(place_seed)
		var true_wall: AshlarWall = AshlarWall.new(_true_knobs(), _budgets(WALL_BUDGET))
		true_wall.build(true_builder, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")

		var a: Array[BuilderTriangle] = bent.triangles()
		var b: Array[BuilderTriangle] = true_builder.triangles()
		assert_eq(a.size(), b.size(), "the same stones, bent and true")
		var most: float = 0.0
		for i: int in mini(a.size(), b.size()):
			for pair: Array in [[a[i].a, b[i].a], [a[i].b, b[i].b], [a[i].c, b[i].c]]:
				var off: Vector3 = (pair[0] as Vector3) - (pair[1] as Vector3)
				assert_almost_eq(Vector2(off.x, off.y).length(), 0.0, 1e-9, "bent only along the normal")
				most = maxf(most, absf(off.z))
		assert_le(most, OUT_OF_TRUE_SHARE * HEIGHT + 1e-9, "seed %d: %.4f m out of true" % [place_seed, most])
		assert_true(most > 1e-3, "seed %d: the wall leans or bulges (%.4f m)" % [place_seed, most])


func test_no_top_edge_is_dead_straight_or_level() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var wall: AshlarWall = _wall()
		wall.build(builder, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")

		# Each top stone's highest point, on the front half and on the back.
		for side: float in [1.0, -1.0]:
			var tops: PackedVector3Array = _stone_tops(builder.triangles(), wall.last_layout(), side)
			assert_true(tops.size() >= 10, "every top stone is sampled")
			var heights: PackedFloat64Array = PackedFloat64Array()
			for p: Vector3 in tops:
				heights.append(p.y)
			assert_true(_spread(heights) > 0.02, "seed %d: the top is not level" % place_seed)
			assert_true(_off_line(tops, true) > 0.01, "seed %d: the top is not straight in elevation" % place_seed)
			assert_true(_off_line(tops, false) > 0.001, "seed %d: the top is not straight in plan" % place_seed)


func test_one_seed_builds_a_bit_identical_wall_and_another_seed_does_not() -> void:
	var first: PlaceBuilder = _builder(7)
	var second: PlaceBuilder = _builder(7)
	var other: PlaceBuilder = _builder(8)
	for builder: PlaceBuilder in [first, second, other]:
		_wall().build(builder, Transform3D(Basis(Vector3.UP, 0.4), Vector3(3, 1, -2)), _params(),
				PlaceKitPiece.Detail.NEAR, &"test_wall")

	assert_true(_same(first.triangles(), second.triangles()), "one seed, one wall, bit for bit")
	assert_false(_same(first.triangles(), other.triangles()), "another seed lays another wall")
	assert_true(first.seed_names().has(&"test_wall/layout"), "the layout's chance is from seed_for")
	assert_true(first.seed_names().has(&"test_wall/true"), "the lean's chance is from seed_for")


func test_a_wall_between_two_rooms_is_built_once_from_each_side_and_collides_on_both_faces() -> void:
	var builder: PlaceBuilder = _builder(7)
	builder.room(&"hall")
	var params: Dictionary = _params()
	params["room_front"] = &"south"
	params["room_back"] = &"north"

	var wall: AshlarWall = _wall()

	var made: int = wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")

	assert_eq(builder.errors().size(), 0, "no problem: %s" % [builder.errors()])
	assert_eq(builder.current_room(), &"hall", "the room current before is current after")
	var south: int = _room_index(builder, &"south")
	var north: int = _room_index(builder, &"north")
	var counts: Dictionary[int, int] = {south: 0, north: 0}
	for t: BuilderTriangle in builder.triangles():
		assert_true(t.solid, "every triangle collides")
		assert_true(counts.has(t.room), "every triangle is laid in one of the two rooms")
		if not counts.has(t.room):
			continue
		counts[t.room] += 1
		var middle: Vector3 = t.middle()
		var z: float = middle.z - wall.out_of_true(middle.x, middle.y)
		if t.room == south:
			assert_ge(z, -1e-4, "the south room's triangles are the wall's south half")
		else:
			assert_le(z, 1e-4, "the north room's triangles are the wall's north half")
	assert_eq(counts[south] + counts[north], made, "built once: every triangle in one room")
	assert_true(counts[south] > 0 and counts[north] > 0, "built from each side")
	for side: float in [1.0, -1.0]:
		var room: int = south if side > 0.0 else north
		var x: float = 0.15
		while x < LENGTH:
			var y: float = 0.1
			while y < HEIGHT - 0.6:
				var hit: BuilderTriangle = _first_hit(builder.triangles(), Vector3(x, y, side * 3.0),
						Vector3(0, 0, -side))
				assert_not_null(hit, "a ray at (%.2f, %.2f) from z %.0f hits the wall" % [x, y, side])
				if hit != null:
					assert_eq(hit.room, room, "the face a room sees is laid in that room")
					assert_true(hit.facing().z * side > 0.0, "it faces the room, so it collides from there")
				y += 0.37
			x += 0.53


func test_a_piece_over_its_budget_fails_check_naming_the_piece_and_its_count() -> void:
	var builder: PlaceBuilder = _builder(7)
	var wall: AshlarWall = AshlarWall.new(_knobs(), _budgets(1.0))

	var made: int = wall.build(builder, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")

	var problems: PackedStringArray = builder.check()
	assert_eq(problems.size(), 1, "one problem: %s" % [problems])
	if problems.size() == 1:
		assert_true(problems[0].contains("'test_wall'"), "it names the piece: %s" % problems[0])
		assert_true(problems[0].contains("%d triangles" % made), "it gives the count: %s" % problems[0])
		assert_true(problems[0].contains("budget of 72"), "it gives the budget: %s" % problems[0])


func test_the_12_m_wall_alone_or_between_rooms_is_within_40_triangles_a_square_metre_of_face() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var wall: AshlarWall = _wall()

		var made: int = wall.build(builder, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")

		assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
		assert_eq(made, builder.triangles().size(), "the count is every triangle laid")
		assert_le(made / wall.measure(_params()), WALL_BUDGET, "seed %d: %d triangles" % [place_seed, made])
		var between: PlaceBuilder = _builder(place_seed)
		var params: Dictionary = _params()
		params["room_front"] = &"south"
		params["room_back"] = &"north"
		var halves: int = _wall().build(between, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")
		assert_eq(between.check().size(), 0, "no problem between two rooms: %s" % [between.check()])
		assert_le(halves / wall.measure(params), WALL_BUDGET, "seed %d between rooms: %d" % [place_seed, halves])


func test_far_detail_builds_the_near_form_until_story_038() -> void:
	var near: PlaceBuilder = _builder(7)
	var far: PlaceBuilder = _builder(7)

	_wall().build(near, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")
	_wall().build(far, Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.FAR, &"test_wall")

	assert_true(_same(near.triangles(), far.triangles()), "FAR is the NEAR form, bit for bit")


func test_a_wall_too_short_or_naming_one_room_is_refused_by_check() -> void:
	var builder: PlaceBuilder = _builder(7)
	var short: Dictionary = _params()
	short["length"] = 0.4
	var one_room: Dictionary = _params()
	one_room["room_front"] = &"south"

	assert_eq(_wall().build(builder, Transform3D.IDENTITY, short, PlaceKitPiece.Detail.NEAR, &"short"), 0, "too short")
	assert_eq(_wall().build(builder, Transform3D.IDENTITY, one_room, PlaceKitPiece.Detail.NEAR, &"half"), 0, "one room")
	assert_eq(builder.check().size(), 2, "two problems: %s" % [builder.check()])
	assert_eq(builder.triangles().size(), 0, "nothing laid")


func test_a_wall_met_by_another_walls_end_lays_no_joint_within_its_width_and_margin_in_any_course() -> void:
	# Story 026 lead ruling 11: a bonded T. The second wall's start abuts a face too, so its
	# abutted position is measured from the face it meets, as an opening's `at` is.
	var margin: float = _knobs().abut_margin
	for place_seed: int in SEEDS:
		for start_in: float in [0.0, THICK * 0.5]:
			var wall: AshlarWall = _wall()
			var builder: PlaceBuilder = _builder(place_seed)
			var params: Dictionary = _params()
			params["abutted"] = [{"at": 4.8, "thick": THICK}, {"at": 8.1, "thick": 0.5}]
			params["abut_start"] = start_in > 0.0
			wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")
			var layout: AshlarWall.Layout = wall.last_layout()

			var what: String = "seed %d, start run in %.2f m" % [place_seed, start_in]
			assert_eq(builder.check().size(), 0, "%s: built clean: %s" % [what, builder.check()])
			for meet: Array in [[4.8, THICK], [8.1, 0.5]]:
				var keep: float = float(meet[1]) * 0.5 + margin
				var nearest: float = INF
				for faces: Array[PackedFloat64Array] in [layout.front_joints, layout.back_joints]:
					for joints: PackedFloat64Array in faces:
						for j: float in joints:
							nearest = minf(nearest, absf(j - (float(meet[0]) + start_in)))
				assert_ge(nearest, keep - 1e-6, "%s: the nearest joint to the T at %.2f m is %.4f m off"
						% [what, meet[0], nearest])
			var least: float = _least_joint_offset(layout)
			assert_ge(least, JOINT_OFFSET_LEAST, "%s: least joint offset %.4f m" % [what, least])


func test_an_abutted_position_past_the_walls_ends_or_with_no_thickness_is_refused_by_check() -> void:
	var builder: PlaceBuilder = _builder(7)
	var cases: Array = [[{"at": 0.2, "thick": THICK}], [{"at": LENGTH - 0.3, "thick": THICK}],
			[{"at": 5.0, "thick": 0.0}]]

	for i: int in cases.size():
		var params: Dictionary = _params()
		params["abutted"] = cases[i]
		assert_eq(_wall().build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR,
				StringName("abutted_%d" % i)), 0, "case %d is refused" % i)
	assert_eq(builder.check().size(), cases.size(), "one problem each: %s" % [builder.check()])
	assert_eq(builder.triangles().size(), 0, "nothing laid")


func test_the_shipped_budgets_and_wall_row_read_clean_with_the_story_figures() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)

	assert_eq(problems.size(), 0, "read clean: %s" % [problems])
	if budgets == null or knobs == null:
		return
	var expected: Dictionary = {&"wall": 40, &"arch": 600, &"column": 200, &"stair_step": 360, &"tower": 6500,
			&"keep": 15000, &"rampart": 800, &"small_house": 1200, &"medium_house": 2500,
			&"large_house": 4500, &"bridge_arch_span": 3000}
	for kind: StringName in expected:
		assert_eq(budgets.triangles_per(kind), float(expected[kind]), "%s's budget" % kind)
	assert_eq(budgets.per(&"wall"), &"square_metre_of_face", "a wall is budgeted by its face")
	assert_eq(budgets.per(&"rampart"), &"ten_metres", "a rampart by its length")
	assert_eq(knobs.course_min, COURSE_LEAST, "course heights from 0.3 m")
	assert_eq(knobs.course_max, COURSE_MOST, "to 0.5 m")
	assert_ge(knobs.joint_offset_min, JOINT_OFFSET_LEAST, "joints offset 0.15 m")
	assert_le(knobs.out_of_true_max, OUT_OF_TRUE_SHARE, "out of true up to 2 percent")


func test_a_bad_wall_row_or_budget_is_refused_naming_the_field() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var row: Dictionary = WALL_ROW.duplicate()
	row["lean_max"] = 0.015
	row.erase("bevel")
	row["mortar"] = 1

	assert_null(PlaceKitWallKnobs.from_dict(row, &"kept", problems), "refused")
	var text: String = "\n".join(problems)
	assert_true(text.contains("'bevel' is missing"), text)
	assert_true(text.contains("'mortar' is not a knob"), text)
	problems.clear()
	row = WALL_ROW.duplicate()
	row["lean_max"] = 0.015
	assert_null(PlaceKitWallKnobs.from_dict(row, &"kept", problems), "lean and bulge over 2 percent")
	assert_true("\n".join(problems).contains("'out_of_true_max'"), "\n".join(problems))
	problems.clear()
	assert_null(PlaceKitBudgets.from_dict({"wall": {"triangles": 0, "per": "metre"}}, problems), "bad budgets")
	text = "\n".join(problems)
	assert_true(text.contains("'wall' 'triangles' is 0"), text)
	assert_true(text.contains("'wall' 'per' is not one of"), text)
	assert_true(text.contains("'arch' is missing"), text)


# --- helpers ------------------------------------------------------------------------------------

func _knobs() -> PlaceKitWallKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.from_dict(WALL_ROW, &"kept", problems)
	assert_eq(problems.size(), 0, "the fixture row is sound: %s" % [problems])
	return knobs


# The fixture row with no lean and no bulge, set by hand (the reader refuses a bulge of 0).
func _true_knobs() -> PlaceKitWallKnobs:
	var knobs: PlaceKitWallKnobs = _knobs()
	knobs.lean_max = 0.0
	knobs.bulge_min = 0.0
	knobs.bulge_max = 0.0
	return knobs


func _budgets(wall: float) -> PlaceKitBudgets:
	var rows: Dictionary = {}
	for kind: StringName in PlaceKitBudgets.KINDS:
		rows[String(kind)] = {"triangles": 1000, "per": "piece"}
	rows["wall"] = {"triangles": wall, "per": "square_metre_of_face"}
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, problems)
	assert_eq(problems.size(), 0, "the fixture budgets are sound: %s" % [problems])
	return budgets


func _wall() -> AshlarWall:
	return AshlarWall.new(_knobs(), _budgets(WALL_BUDGET))


func _params() -> Dictionary:
	return {"length": LENGTH, "height": HEIGHT, "thick": THICK}


func _laid(place_seed: int) -> AshlarWall:
	var wall: AshlarWall = _wall()
	wall.build(_builder(place_seed), Transform3D.IDENTITY, _params(), PlaceKitPiece.Detail.NEAR, &"test_wall")
	return wall


func _builder(place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	var everywhere: AABB = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))
	builder.room(&"yard", [everywhere] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"south", [AABB(Vector3(-1, -1, 0), Vector3(14, 5, 5))] as Array[AABB])
	builder.room(&"north", [AABB(Vector3(-1, -1, -5), Vector3(14, 5, 5))] as Array[AABB])
	builder.room(&"hall", [AABB(Vector3(20, -1, 0), Vector3(4, 4, 4))] as Array[AABB])
	builder.room(&"yard")
	builder.ground(&"stone")
	return builder


func _room_index(builder: PlaceBuilder, room_name: StringName) -> int:
	var rooms: Array[RoomInfo] = builder.rooms()
	for i: int in rooms.size():
		if rooms[i].name == room_name:
			return i
	return -1


# The least distance between a vertical joint and any joint in the course below on the same face.
func _least_joint_offset(layout: AshlarWall.Layout) -> float:
	var least: float = INF
	for faces: Array[PackedFloat64Array] in [layout.front_joints, layout.back_joints]:
		for c: int in range(1, faces.size()):
			for j: float in faces[c]:
				for below: float in faces[c - 1]:
					least = minf(least, absf(j - below))
	return least


# Each top-course stone's highest vertex on the `side` half, away from its joints, as (x, y, z).
func _stone_tops(triangles: Array[BuilderTriangle], layout: AshlarWall.Layout, side: float) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for stone: AshlarWall.Stone in layout.stones:
		if stone.course != layout.courses.size() - 1:
			continue
		var best: Vector3 = Vector3(0, -INF, 0)
		for t: BuilderTriangle in triangles:
			for p: Vector3 in [t.a, t.b, t.c]:
				if p.z * side >= THICK * 0.25 and p.x > stone.x0 + 0.02 and p.x < stone.x1 - 0.02 and p.y > best.y:
					best = p
		out.append(best)
	return out


func _spread(values: PackedFloat64Array) -> float:
	var lo: float = INF
	var hi: float = -INF
	for v: float in values:
		lo = minf(lo, v)
		hi = maxf(hi, v)
	return hi - lo


# The largest distance of a point of `points` from the straight line through its first and last,
# in elevation (y against x) or in plan (z against x).
func _off_line(points: PackedVector3Array, elevation: bool) -> float:
	var first: Vector3 = points[0]
	var last: Vector3 = points[points.size() - 1]
	var most: float = 0.0
	for p: Vector3 in points:
		var u: float = (p.x - first.x) / (last.x - first.x)
		var on: float = lerpf(first.y, last.y, u) if elevation else lerpf(first.z, last.z, u)
		most = maxf(most, absf((p.y if elevation else p.z) - on))
	return most


func _same(a: Array[BuilderTriangle], b: Array[BuilderTriangle]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if a[i].a != b[i].a or a[i].b != b[i].b or a[i].c != b[i].c or a[i].room != b[i].room:
			return false
	return true


# The nearest solid triangle the ray from `from` along `dir` meets, or null.
func _first_hit(triangles: Array[BuilderTriangle], from: Vector3, dir: Vector3) -> BuilderTriangle:
	var best: BuilderTriangle = null
	var best_d: float = INF
	for t: BuilderTriangle in triangles:
		if not t.solid:
			continue
		if minf(t.a.x, minf(t.b.x, t.c.x)) > from.x or maxf(t.a.x, maxf(t.b.x, t.c.x)) < from.x:
			continue
		if minf(t.a.y, minf(t.b.y, t.c.y)) > from.y or maxf(t.a.y, maxf(t.b.y, t.c.y)) < from.y:
			continue
		var at: Variant = Geometry3D.ray_intersects_triangle(from, dir, t.a, t.b, t.c)
		if at == null:
			continue
		var d: float = from.distance_to(at as Vector3)
		if d < best_d:
			best_d = d
			best = t
	return best
