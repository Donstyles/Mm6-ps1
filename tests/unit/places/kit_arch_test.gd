## Place pipeline story 042: the round arch has a half-circle soffit rising half its span, an odd
## number of seeded voussoirs with a keystone, and warns under 2.0 m clear at its springing; an
## arcade's bays agree within 3 percent and its columns stand on the ground within 0.05 m;
## `arch_opening` declares a rectangle inside the clear area with unit axes at right angles; arch,
## arcade and column keep their budgets and collide on both faces. Lead ruling 2: an ashlar wall
## takes an arched opening, its courses stopping at the voussoirs and springers, the stones beside
## it dressed; piers and short runs under 2.75 m are laid of dressed stones.
extends "res://tests/support/test_case.gd"

## The story's figures.
const ARCH_SPAN: float = 4.0
const RISE_SHARE: float = 0.01
const CLEAR_LEAST: float = 2.0
const BAY_SHARE: float = 0.03
const GROUND_TOLERANCE: float = 0.05
const AXIS_TOLERANCE: float = 1e-4
const ARCH_BUDGET: int = 600
const COLUMN_BUDGET: int = 200
const ARCADE_BUDGET_PER_BAY: int = 800
const WALL_BUDGET: float = 40.0
const JOINT_OFFSET_LEAST: float = 0.15
## Story 041's shortest wall of two corner stones and a field stone, metres.
const SHORT_RUN: float = 2.75
## The arch figures, as the shipped `kept` row holds them (a fixture, not the file).
const ARCH_ROW: Dictionary = {"voussoir_width": 0.55, "joint_jitter": 0.12, "ring_depth": 0.45,
		"keystone_share": 1.3, "keystone_rise_min": 0.06, "keystone_rise_max": 0.2, "keystone_proud": 0.02,
		"proud_min": 0.005, "proud_max": 0.015, "soffit_segments": 2, "bevel": 0.02, "clear_least": 2.0,
		"rise_tolerance": 0.01, "plinth_height": 0.22, "plinth_share": 1.45, "base_height": 0.12,
		"base_share": 1.25, "drum_min": 0.6, "drum_max": 1.0, "groove_depth": 0.015, "groove_half": 0.02,
		"entasis": 0.08, "capital_height": 0.22, "capital_share": 1.4, "abacus_height": 0.12,
		"abacus_share": 1.5, "sides": 8, "sink": 0.03, "bay_spread": 0.01}
## The wall figures, as the shipped `kept` row holds them.
const WALL_ROW: Dictionary = {"course_min": 0.3, "course_max": 0.5, "stone_min": 0.55, "stone_max": 1.05,
		"corner_min": 1.1, "corner_max": 1.5, "joint_offset_min": 0.15, "joint_half": 0.01, "bevel": 0.025,
		"face_back": 0.04, "bed_sink": 0.02, "proud_spread": 0.015, "corner_jitter": 0.015, "foot_sink": 0.3,
		"lean_max": 0.01, "bulge_min": 0.003, "bulge_max": 0.01, "out_of_true_max": 0.02, "top_spread": 0.04,
		"top_tilt_max_deg": 3.0, "break_share": 0.2, "break_drop_min": 0.2, "break_drop_max": 0.4,
		"core_step": 1.5, "pier_min": 0.6, "pier_joint_spread": 0.25, "abut_margin": 0.1}
## Seeds tried where one seed could pass by luck.
const SEEDS: Array[int] = [7, 11, 404, 9001, 123456]
## The test wall with an opening: 9 m by 6 m, 0.7 m thick, a 3 m arch springing at 2.2 m.
const OPENING_WALL: Dictionary = {"length": 9.0, "height": 6.0, "thick": 0.7,
		"opening": {"at": 4.5, "span": 3.0, "spring": 2.2}}


# --- the arch (criterion 1) ---------------------------------------------------------------------

func test_an_arch_of_span_4_m_has_a_half_circle_soffit_rising_half_its_span() -> void:
	var builder: PlaceBuilder = _builder(7)
	var arch: PlaceKitArch = _arch()

	arch.build(builder, Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "spring": 2.2},
			PlaceKitPiece.Detail.NEAR, &"test_arch")

	var r: float = ARCH_SPAN * 0.5
	var step: int = 1
	while step < 180:
		var angle: float = deg_to_rad(step)
		var d: float = _hit_distance(builder.triangles(), Vector3(0.0, 2.2, 0.0), Vector3(cos(angle), sin(angle), 0.0))
		assert_almost_eq(d, r, RISE_SHARE * r, "the soffit at %d degrees is %.4f m from its centre" % [step, d])
		step += 4
	var rise: float = _hit_distance(builder.triangles(), Vector3(0.0, 2.2, 0.0), Vector3.UP)
	assert_almost_eq(rise, ARCH_SPAN * 0.5, RISE_SHARE * ARCH_SPAN * 0.5, "rise %.4f m, half the span" % rise)


func test_an_arch_has_an_odd_number_of_voussoirs_with_a_wider_proud_keystone_at_its_crown() -> void:
	for place_seed: int in SEEDS:
		var arch: PlaceKitArch = _arch()
		arch.build(_builder(place_seed), Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "spring": 2.2},
				PlaceKitPiece.Detail.NEAR, &"test_arch")

		var ring: PlaceKitArch.Ring = arch.last_ring()
		var n: int = ring.stones.size()
		assert_eq(n % 2, 1, "seed %d: %d voussoirs, an odd number" % [place_seed, n])
		assert_eq(ring.key, floori((n - 1) * 0.5), "the keystone is the middle voussoir")
		assert_almost_eq(ring.joints[ring.key] - PI * 0.5, PI * 0.5 - ring.joints[ring.key + 1], 1e-9,
				"the keystone stands square on the crown")
		var key_width: float = ring.joints[ring.key] - ring.joints[ring.key + 1]
		var key_height: float = _top(ring.stones[ring.key])
		for i: int in n:
			if i == ring.key:
				continue
			assert_true(ring.joints[i] - ring.joints[i + 1] < key_width, "seed %d: the keystone is the widest" % place_seed)
			assert_true(ring.proud[i] < ring.proud[ring.key], "seed %d: the keystone is the proudest" % place_seed)
			assert_true(_top(ring.stones[i]) < key_height, "seed %d: the keystone stands highest" % place_seed)
		assert_almost_eq(_bottom(ring.stones[0]), 2.2, 1e-5, "the left springer is bedded on the springing")
		assert_almost_eq(_bottom(ring.stones[n - 1]), 2.2, 1e-5, "the right springer is bedded on the springing")


func test_an_arch_under_2_m_clear_at_its_springing_warns_and_one_at_2_m_does_not() -> void:
	var low: PlaceBuilder = _builder(7)
	var fair: PlaceBuilder = _builder(7)

	_arch().build(low, Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "spring": 1.8},
			PlaceKitPiece.Detail.NEAR, &"low_arch")
	_arch().build(fair, Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "spring": CLEAR_LEAST},
			PlaceKitPiece.Detail.NEAR, &"fair_arch")

	assert_eq(low.warnings().size(), 1, "one warning: %s" % [low.warnings()])
	if low.warnings().size() == 1:
		assert_true(low.warnings()[0].contains("'low_arch'") and low.warnings()[0].contains("1.80 m"), low.warnings()[0])
	assert_eq(low.check().size(), 0, "a warning, not a fault: %s" % [low.check()])
	assert_true(low.triangles().size() > 0, "the low arch is built")
	assert_eq(fair.warnings().size(), 0, "2.0 m clear: no warning: %s" % [fair.warnings()])


func test_a_rise_that_is_not_half_the_span_is_refused() -> void:
	var builder: PlaceBuilder = _builder(7)

	var made: int = _arch().build(builder, Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "rise": 1.9},
			PlaceKitPiece.Detail.NEAR, &"flat_arch")
	var round_made: int = _arch().build(builder, Transform3D.IDENTITY, {"span": ARCH_SPAN, "thick": 0.7, "rise": 2.01},
			PlaceKitPiece.Detail.NEAR, &"round_arch")

	assert_eq(made, 0, "a rise of 1.9 m over a 4 m span is refused")
	assert_true(round_made > 0, "a rise of 2.01 m is round within 1 percent")
	assert_eq(builder.check().size(), 1, "one problem: %s" % [builder.check()])


func test_one_seed_builds_a_bit_identical_arch_and_another_seed_moves_its_joints() -> void:
	var first: PlaceBuilder = _builder(7)
	var second: PlaceBuilder = _builder(7)
	var other: PlaceBuilder = _builder(8)
	var arches: Array[PlaceKitArch] = [_arch(), _arch(), _arch()]
	var builders: Array[PlaceBuilder] = [first, second, other]

	for i: int in 3:
		arches[i].build(builders[i], Transform3D(Basis(Vector3.UP, 0.4), Vector3(3, 1, -2)),
				{"span": ARCH_SPAN, "thick": 0.7}, PlaceKitPiece.Detail.NEAR, &"test_arch")

	assert_true(_same(first.triangles(), second.triangles()), "one seed, one arch, bit for bit")
	assert_true(arches[0].last_ring().joints != arches[2].last_ring().joints, "another seed moves the joints")
	assert_true(first.seed_names().has(&"test_arch/ring"), "the joints' chance is from seed_for")
	var far: PlaceBuilder = _builder(7)
	_arch().build(far, Transform3D(Basis(Vector3.UP, 0.4), Vector3(3, 1, -2)), {"span": ARCH_SPAN, "thick": 0.7},
			PlaceKitPiece.Detail.FAR, &"test_arch")
	assert_true(_same(first.triangles(), far.triangles()), "FAR builds the NEAR form until story 038")


# --- the arcade (criterion 2) -------------------------------------------------------------------

func test_an_arcade_of_6_bays_has_bay_widths_within_3_percent() -> void:
	var differ: bool = false
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var arcade: PlaceKitArcade = _arcade()

		arcade.build(builder, Transform3D.IDENTITY, _arcade_params(0.0), PlaceKitPiece.Detail.NEAR, &"test_arcade")

		var widths: PackedFloat64Array = arcade.last_widths()
		var columns: PackedVector3Array = arcade.last_columns()
		assert_eq(widths.size(), 6, "six bays")
		assert_eq(columns.size(), 7, "seven columns")
		var lo: float = INF
		var hi: float = 0.0
		for i: int in widths.size():
			lo = minf(lo, widths[i])
			hi = maxf(hi, widths[i])
			assert_almost_eq(columns[i].distance_to(columns[i + 1]), widths[i], 1e-6, "a bay is axis to axis")
		assert_le((hi - lo) / (18.0 / 6.0), BAY_SHARE, "seed %d: bays from %.4f to %.4f m" % [place_seed, lo, hi])
		differ = differ or hi - lo > 1e-6
		for p: Vector3 in columns:
			var middle: Vector3 = _foot_middle(builder.triangles(), p, 0.45)
			assert_almost_eq(middle.x, p.x, 1e-3, "seed %d: a column's plinth stands at %.3f" % [place_seed, p.x])
	assert_true(differ, "the bays are seeded, not all even")


func test_the_columns_of_an_arcade_on_sloping_ground_stand_on_it_within_0_05_m() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var arcade: PlaceKitArcade = _arcade()

		arcade.build(builder, Transform3D.IDENTITY, _arcade_params(0.9), PlaceKitPiece.Detail.NEAR, &"test_arcade")

		assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
		for p: Vector3 in arcade.last_columns():
			assert_almost_eq(p.y, 0.9 * p.x / 18.0, 1e-6, "the column's foot is the ground there")
			var lowest: float = INF
			for t: BuilderTriangle in builder.triangles():
				for v: Vector3 in [t.a, t.b, t.c]:
					if Vector2(v.x - p.x, v.z - p.z).length() < 0.7:
						lowest = minf(lowest, v.y)
			assert_almost_eq(lowest, p.y, GROUND_TOLERANCE, "seed %d: the column at %.2f stands %.3f m from the ground"
					% [place_seed, p.x, lowest - p.y])


# --- the opening (criterion 3) ------------------------------------------------------------------

func test_arch_opening_declares_a_rectangle_inside_the_clear_area_with_unit_axes_at_right_angles() -> void:
	var builder: PlaceBuilder = _builder(7)
	var frame: Transform3D = Transform3D(Basis(Vector3.UP, 0.7), Vector3(5, 1, -3))
	var arch: PlaceKitArch = _arch()
	arch.build(builder, frame, {"span": 3.0, "thick": 0.7, "spring": 2.2}, PlaceKitPiece.Detail.NEAR, &"test_arch")

	var rect: OpeningRect = arch.arch_opening(&"south", &"north")

	assert_not_null(rect, "a rectangle")
	assert_eq(builder.errors().size(), 0, "declared clean: %s" % [builder.errors()])
	assert_eq(builder.openings().size(), 1, "one opening declared")
	if rect == null:
		return
	_assert_square(rect)
	_assert_inside(builder.triangles(), rect, frame, arch.last_ring(), "the arch")
	assert_true(rect.half_u * rect.half_v * 4.0 > 0.8 * 3.0 * 2.2, "the rectangle fills most of the clear area")


# --- budgets and collision (criterion 4) --------------------------------------------------------

func test_arch_arcade_and_column_are_within_budget_alone_and_between_rooms() -> void:
	for place_seed: int in SEEDS:
		for rooms: Dictionary in [{}, {"room_front": &"south", "room_back": &"north"}]:
			var builder: PlaceBuilder = _builder(place_seed)
			var arch_params: Dictionary = {"span": ARCH_SPAN, "thick": 0.7, "spring": 2.2}
			var column_params: Dictionary = {"height": 3.0, "radius": 0.3}
			var arcade_params: Dictionary = _arcade_params(0.0)
			arch_params.merge(rooms)
			column_params.merge(rooms)
			arcade_params.merge(rooms)

			var arch: int = _arch().build(builder, Transform3D.IDENTITY, arch_params, PlaceKitPiece.Detail.NEAR, &"a")
			var column: int = PlaceKitColumn.new(_arch_knobs(), _budgets()).build(builder,
					Transform3D(Basis(), Vector3(8, 0, 0)), column_params, PlaceKitPiece.Detail.NEAR, &"c")
			var arcade: int = _arcade().build(builder, Transform3D(Basis(), Vector3(0, 0, 20)), arcade_params,
					PlaceKitPiece.Detail.NEAR, &"r")

			assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
			assert_true(arch > 0 and column > 0 and arcade > 0, "all three built")
			assert_le(arch, ARCH_BUDGET, "seed %d %s: the arch made %d triangles" % [place_seed, rooms, arch])
			assert_le(column, COLUMN_BUDGET, "seed %d %s: the column made %d triangles" % [place_seed, rooms, column])
			assert_le(arcade, ARCADE_BUDGET_PER_BAY * 6, "seed %d %s: the arcade made %d triangles" % [place_seed, rooms, arcade])
			assert_eq(arch + column + arcade, builder.triangles().size(), "the counts are every triangle laid")


func test_arch_arcade_and_column_collide_on_both_faces() -> void:
	var builder: PlaceBuilder = _builder(7)
	var rooms: Dictionary = {"room_front": &"south", "room_back": &"north"}
	var arch: PlaceKitArch = _arch()
	var arch_params: Dictionary = {"span": ARCH_SPAN, "thick": 0.7, "spring": 2.2}
	arch_params.merge(rooms)
	var column_params: Dictionary = {"height": 3.0, "radius": 0.3}
	column_params.merge(rooms)
	var arcade: PlaceKitArcade = _arcade()
	var arcade_params: Dictionary = _arcade_params(0.0)
	arcade_params.merge(rooms)

	arch.build(builder, Transform3D.IDENTITY, arch_params, PlaceKitPiece.Detail.NEAR, &"a")
	PlaceKitColumn.new(_arch_knobs(), _budgets()).build(builder, Transform3D(Basis(), Vector3(8, 0, 0)),
			column_params, PlaceKitPiece.Detail.NEAR, &"c")
	arcade.build(builder, Transform3D(Basis(), Vector3(-30, 0, 0)), arcade_params, PlaceKitPiece.Detail.NEAR, &"r")

	assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
	var targets: PackedVector2Array = PackedVector2Array()
	var ring: PlaceKitArch.Ring = arch.last_ring()
	for step: int in range(5, 180, 10):
		var angle: float = deg_to_rad(step)
		targets.append(Vector2(cos(angle), sin(angle)) * (ring.radius + ring.depth * 0.5) + Vector2(0.0, 2.2))
	for y: float in [0.1, 0.4, 1.0, 1.7, 2.4, 2.9]:
		for x: float in [-0.2, 0.0, 0.2]:
			targets.append(Vector2(8.0 + x, y))
	for p: Vector3 in arcade.last_columns():
		for y: float in [0.1, 1.2, 2.5]:
			targets.append(Vector2(p.x, y))
	targets.append(Vector2(-30.0 + 1.5, 2.6 + 1.05 + 0.2))
	for side: float in [1.0, -1.0]:
		var room: int = _room_index(builder, &"south" if side > 0.0 else &"north")
		for p: Vector2 in targets:
			var hit: BuilderTriangle = _hit_z(builder.triangles(), p.x, p.y, side)
			assert_not_null(hit, "a ray at (%.2f, %.2f) from z %.0f hits" % [p.x, p.y, side])
			if hit != null:
				assert_true(hit.solid, "it collides")
				assert_true(hit.facing().z * side > 0.0, "it faces the ray's side at (%.2f, %.2f)" % [p.x, p.y])
				assert_eq(hit.room, room, "it is laid in the room on that side")


# --- the wall's arched opening (lead ruling 2) ---------------------------------------------------

func test_a_wall_with_an_arched_opening_is_solid_round_it_and_open_through_it() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var wall: AshlarWall = _wall()
		var params: Dictionary = OPENING_WALL.duplicate(true)
		params["room_front"] = &"south"
		params["room_back"] = &"north"

		wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")
		var rect: OpeningRect = wall.arch_opening(&"south", &"north")

		assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
		_assert_solid_and_open(builder, wall, place_seed)
		assert_not_null(rect, "the wall's arch declares its opening")
		if rect != null:
			_assert_square(rect)
			_assert_inside(builder.triangles(), rect, Transform3D(Basis(), Vector3(4.5, 0, 0)),
					wall.last_layout().ring, "the wall")


func test_courses_stop_at_the_springing_and_the_keystone_and_no_stone_reaches_into_the_ring() -> void:
	for place_seed: int in SEEDS:
		var wall: AshlarWall = _wall()
		wall.build(_builder(place_seed), Transform3D.IDENTITY, OPENING_WALL, PlaceKitPiece.Detail.NEAR, &"test_wall")

		var layout: AshlarWall.Layout = wall.last_layout()
		assert_true(_has(layout.bottoms, layout.spring), "seed %d: a course starts at the springing" % place_seed)
		assert_true(_has(layout.bottoms, layout.key_top), "seed %d: a course starts on the keystone" % place_seed)
		assert_almost_eq(_top(layout.voussoirs[layout.ring.key]), layout.key_top, 1e-5, "the keystone's top is that bed")
		for stone: AshlarWall.Stone in layout.stones:
			if stone.y0 >= layout.key_top - 1e-9:
				continue
			for p: Vector2 in _outline(stone):
				assert_false(_in_opening(layout, p, 1e-5), "seed %d: a stone of course %d reaches into the ring at %s"
						% [place_seed, stone.course, p])
		for c: int in layout.courses.size():
			var y0: float = layout.bottoms[c]
			var y1: float = y0 + layout.courses[c]
			if y0 < layout.spring - 1e-9 or y0 >= layout.key_top - 1e-9:
				continue
			var met: int = 0
			for stone: AshlarWall.Stone in layout.stones:
				if stone.course == c and stone.squared:
					for edge: PackedVector2Array in [layout.left_edge, layout.right_edge]:
						if _touches(stone.shape, _edge_x(edge, y0), y0) and _touches(stone.shape, _edge_x(edge, y1), y1):
							met += 1
			assert_eq(met, 2, "seed %d: course %d's stones meet the ring on both sides" % [place_seed, c])


func test_the_stones_beside_an_opening_are_dressed_and_longer_than_field_stones() -> void:
	for place_seed: int in SEEDS:
		var wall: AshlarWall = _wall()
		wall.build(_builder(place_seed), Transform3D.IDENTITY, OPENING_WALL, PlaceKitPiece.Detail.NEAR, &"test_wall")

		var layout: AshlarWall.Layout = wall.last_layout()
		for c: int in layout.courses.size():
			if layout.bottoms[c] >= layout.key_top - 1e-9:
				continue
			var longest_field: float = 0.0
			var beside: Array[AshlarWall.Stone] = [null, null]
			for stone: AshlarWall.Stone in layout.stones:
				if stone.course != c:
					continue
				if stone.face != 0:
					longest_field = maxf(longest_field, stone.length())
				elif stone.x1 <= layout.at and (beside[0] == null or stone.x1 > beside[0].x1):
					beside[0] = stone
				elif stone.x0 >= layout.at and (beside[1] == null or stone.x0 < beside[1].x0):
					beside[1] = stone
			for stone: AshlarWall.Stone in beside:
				assert_not_null(stone, "seed %d course %d: a stone each side" % [place_seed, c])
				if stone == null:
					continue
				assert_true(stone.corner, "seed %d course %d: the stone beside the opening is dressed" % [place_seed, c])
				assert_true(stone.length() > longest_field, "seed %d course %d: %.2f m beside, field up to %.2f m"
						% [place_seed, c, stone.length(), longest_field])


func test_a_wall_with_an_opening_keeps_its_joint_offsets_and_budget_between_rooms() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var wall: AshlarWall = _wall()
		var params: Dictionary = OPENING_WALL.duplicate(true)
		params["room_front"] = &"south"
		params["room_back"] = &"north"

		var made: int = wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")

		assert_eq(builder.check().size(), 0, "no problem: %s" % [builder.check()])
		var least: float = _least_joint_offset(wall.last_layout())
		assert_ge(least, JOINT_OFFSET_LEAST, "seed %d: least joint offset %.4f m" % [place_seed, least])
		assert_le(made / wall.measure(params), WALL_BUDGET, "seed %d: %d triangles" % [place_seed, made])


func test_piers_and_short_runs_under_2_75_m_are_laid_of_dressed_stones_and_collide() -> void:
	for place_seed: int in SEEDS:
		for length: float in [0.9, 2.2, 3.4]:
			var builder: PlaceBuilder = _builder(place_seed)
			var wall: AshlarWall = _wall()
			var params: Dictionary = {"length": length, "height": 3.0, "thick": 0.7, "room_front": &"south",
					"room_back": &"north"}

			var made: int = wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"pier")

			assert_eq(builder.check().size(), 0, "a %.1f m pier is laid: %s" % [length, builder.check()])
			for stone: AshlarWall.Stone in wall.last_layout().stones:
				assert_true(stone.squared and stone.face == 0, "a pier is dressed stones through the wall")
				assert_le(stone.length(), WALL_ROW["corner_max"] + 1e-9, "no pier stone over a corner stone's length")
			assert_ge(_least_joint_offset(wall.last_layout()), JOINT_OFFSET_LEAST, "seed %d: pier joints offset" % place_seed)
			assert_le(made / wall.measure(params), WALL_BUDGET, "seed %d: a %.1f m pier's budget" % [place_seed, length])
			for side: float in [1.0, -1.0]:
				var x: float = 0.06
				while x < length - 0.05:
					var y: float = 0.1
					while y < 2.4:
						assert_not_null(_hit_z(builder.triangles(), x, y, side), "a pier is solid at (%.2f, %.2f)" % [x, y])
						y += 0.23
					x += 0.17
		var beside: PlaceBuilder = _builder(place_seed)
		var short_wall: AshlarWall = _wall()
		var short_params: Dictionary = {"length": 7.0, "height": 6.0, "thick": 0.7, "room_front": &"south",
				"room_back": &"north", "opening": {"at": 2.8, "span": 2.0, "spring": 2.2}}
		short_wall.build(beside, Transform3D.IDENTITY, short_params, PlaceKitPiece.Detail.NEAR, &"short_run")
		assert_eq(beside.check().size(), 0, "a short run beside an opening is laid: %s" % [beside.check()])
		var squared_below: bool = false
		for stone: AshlarWall.Stone in short_wall.last_layout().stones:
			squared_below = squared_below or (stone.squared and stone.y1 <= 2.2 + 1e-9 and stone.x1 < 2.0)
		assert_true(squared_below, "the 1.8 m run under the springing is dressed stones")
		_assert_solid_and_open(beside, short_wall, place_seed)


func test_a_wall_too_short_beside_its_opening_or_too_low_over_it_is_refused() -> void:
	var builder: PlaceBuilder = _builder(7)
	var near_end: Dictionary = OPENING_WALL.duplicate(true)
	near_end["opening"]["at"] = 1.5
	var low: Dictionary = OPENING_WALL.duplicate(true)
	low["height"] = 4.3
	var too_short: Dictionary = {"length": 0.4, "height": 3.0, "thick": 0.7}

	assert_eq(_wall().build(builder, Transform3D.IDENTITY, near_end, PlaceKitPiece.Detail.NEAR, &"near_end"), 0, "near the end")
	assert_eq(_wall().build(builder, Transform3D.IDENTITY, low, PlaceKitPiece.Detail.NEAR, &"low"), 0, "too low over it")
	assert_eq(_wall().build(builder, Transform3D.IDENTITY, too_short, PlaceKitPiece.Detail.NEAR, &"stub"), 0, "under pier_min")
	assert_eq(AshlarWall.new(_wall_knobs(), _budgets()).build(builder, Transform3D.IDENTITY, OPENING_WALL,
			PlaceKitPiece.Detail.NEAR, &"no_figures"), 0, "no arch figures")
	assert_eq(builder.check().size(), 4, "four problems: %s" % [builder.check()])
	assert_eq(builder.triangles().size(), 0, "nothing laid")


# --- the data -----------------------------------------------------------------------------------

func test_an_abutted_position_reaching_into_the_openings_ring_is_refused() -> void:
	# Story 026 lead ruling 11: another wall's end may not meet this wall within its arch's ring.
	var builder: PlaceBuilder = _builder(7)
	var params: Dictionary = OPENING_WALL.duplicate(true)
	params["abutted"] = [{"at": 6.6, "thick": 0.7}]

	assert_eq(_wall().build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"t_in_ring"), 0,
			"refused")
	assert_eq(builder.check().size(), 1, "one problem: %s" % [builder.check()])
	assert_true(" ".join(builder.check()).contains("ring"), "it names the ring: %s" % [builder.check()])
	assert_eq(builder.triangles().size(), 0, "nothing laid")


func test_the_shipped_arch_knobs_and_budgets_read_clean_with_the_story_figures() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var wall: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)

	assert_eq(problems.size(), 0, "read clean: %s" % [problems])
	if knobs == null or budgets == null or wall == null:
		return
	assert_eq(knobs.clear_least, CLEAR_LEAST, "an arch warns under 2.0 m clear")
	assert_le(knobs.rise_tolerance, RISE_SHARE, "a round arch rises half its span within 1 percent")
	assert_le(2.0 * knobs.bay_spread, BAY_SHARE, "bays agree within 3 percent")
	assert_le(knobs.sink, GROUND_TOLERANCE, "a column stands on the ground within 0.05 m")
	assert_eq(budgets.triangles_per(&"arch"), float(ARCH_BUDGET), "the arch's budget")
	assert_eq(budgets.triangles_per(&"column"), float(COLUMN_BUDGET), "the column's budget")
	assert_eq(budgets.triangles_per(&"arcade"), float(ARCADE_BUDGET_PER_BAY), "the arcade's budget")
	assert_eq(budgets.per(&"arcade"), &"bay", "an arcade is budgeted by the bay")
	assert_true(wall.pier_min < SHORT_RUN, "piers under 2.75 m are laid")


func test_a_bad_arch_row_is_refused_naming_the_field() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var row: Dictionary = ARCH_ROW.duplicate()
	row["sides"] = 7
	row["keystone_share"] = 0.9
	row["capital_share"] = 1.6

	assert_null(PlaceKitArchKnobs.from_dict(row, &"kept", problems), "refused")
	var text: String = "\n".join(problems)
	assert_true(text.contains("'sides' is not an even whole number"), text)
	assert_true(text.contains("'keystone_share' is under 1"), text)
	assert_true(text.contains("'capital_share' is over 'abacus_share'"), text)
	problems.clear()
	row = ARCH_ROW.duplicate()
	row.erase("bevel")
	row["mortar"] = 1
	assert_null(PlaceKitArchKnobs.from_dict(row, &"kept", problems), "a missing and an unknown field")
	text = "\n".join(problems)
	assert_true(text.contains("'bevel' is missing"), text)
	assert_true(text.contains("'mortar' is not a knob"), text)


# --- helpers ------------------------------------------------------------------------------------

func _arch_knobs() -> PlaceKitArchKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.from_dict(ARCH_ROW, &"kept", problems)
	assert_eq(problems.size(), 0, "the fixture arch row is sound: %s" % [problems])
	return knobs


func _wall_knobs() -> PlaceKitWallKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.from_dict(WALL_ROW, &"kept", problems)
	assert_eq(problems.size(), 0, "the fixture wall row is sound: %s" % [problems])
	return knobs


# The story's budgets; every other kind generous.
func _budgets() -> PlaceKitBudgets:
	var rows: Dictionary = {}
	for kind: StringName in PlaceKitBudgets.KINDS:
		rows[String(kind)] = {"triangles": 100000, "per": "piece"}
	rows["wall"] = {"triangles": WALL_BUDGET, "per": "square_metre_of_face"}
	rows["arch"] = {"triangles": ARCH_BUDGET, "per": "piece"}
	rows["column"] = {"triangles": COLUMN_BUDGET, "per": "piece"}
	rows["arcade"] = {"triangles": ARCADE_BUDGET_PER_BAY, "per": "bay"}
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, problems)
	assert_eq(problems.size(), 0, "the fixture budgets are sound: %s" % [problems])
	return budgets


func _arch() -> PlaceKitArch:
	return PlaceKitArch.new(_arch_knobs(), _budgets())


func _arcade() -> PlaceKitArcade:
	return PlaceKitArcade.new(_arch_knobs(), _budgets())


func _wall() -> AshlarWall:
	return AshlarWall.new(_wall_knobs(), _budgets(), _arch_knobs())


# Six bays along 18 m of ground rising `rise` metres, columns 2.6 m high and 0.3 m round.
func _arcade_params(rise: float) -> Dictionary:
	return {"line": [Vector3(0, 0, 0), Vector3(18, rise, 0)], "bays": 6, "height": 2.6, "radius": 0.3}


func _builder(place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	var everywhere: AABB = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))
	builder.room(&"yard", [everywhere] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"south", [AABB(Vector3(-40, -1, 0), Vector3(80, 9, 5))] as Array[AABB])
	builder.room(&"north", [AABB(Vector3(-40, -1, -5), Vector3(80, 9, 5))] as Array[AABB])
	builder.room(&"yard")
	builder.ground(&"stone")
	return builder


func _room_index(builder: PlaceBuilder, room_name: StringName) -> int:
	var rooms: Array[RoomInfo] = builder.rooms()
	for i: int in rooms.size():
		if rooms[i].name == room_name:
			return i
	return -1


# The opening's rectangle has unit axes at right angles.
func _assert_square(rect: OpeningRect) -> void:
	for axis: Vector3 in [rect.normal, rect.axis_u, rect.axis_v]:
		assert_almost_eq(axis.length(), 1.0, AXIS_TOLERANCE, "a unit axis: %s" % axis)
	assert_almost_eq(rect.normal.dot(rect.axis_u), 0.0, AXIS_TOLERANCE, "normal and u at right angles")
	assert_almost_eq(rect.normal.dot(rect.axis_v), 0.0, AXIS_TOLERANCE, "normal and v at right angles")
	assert_almost_eq(rect.axis_u.dot(rect.axis_v), 0.0, AXIS_TOLERANCE, "u and v at right angles")


# Every point of `rect` lies in the clear area of `ring` standing in `frame`, and a ray along its
# normal through any of them meets nothing.
func _assert_inside(triangles: Array[BuilderTriangle], rect: OpeningRect, frame: Transform3D,
		ring: PlaceKitArch.Ring, what: String) -> void:
	var back: Transform3D = frame.affine_inverse()
	for i: int in 9:
		for j: int in 9:
			var p: Vector3 = rect.centre + rect.axis_u * rect.half_u * (i / 4.0 - 1.0) \
					+ rect.axis_v * rect.half_v * (j / 4.0 - 1.0)
			var local: Vector3 = back * p
			assert_almost_eq(local.z, 0.0, 1e-6, "%s: the rectangle is in the arch's plane" % what)
			var clear: bool = local.y >= -1e-6 and ((local.y <= ring.spring and absf(local.x) <= ring.radius + 1e-6)
					or Vector2(local.x, local.y - ring.spring).length() <= ring.inner + 1e-6)
			assert_true(clear, "%s: the rectangle's point %s is in the clear area" % [what, local])
			var lifted: Vector3 = p + rect.axis_v * (0.002 if j == 0 else 0.0)
			assert_true(_hit_distance(triangles, lifted - rect.normal * 3.0, rect.normal) > 6.0,
					"%s: nothing stands in the opening at %s" % [what, local])


# A ray grid over the wall from each side: it meets the wall, in that side's room and facing it,
# everywhere outside the arched opening, and passes through its clear area.
func _assert_solid_and_open(builder: PlaceBuilder, wall: AshlarWall, place_seed: int) -> void:
	var layout: AshlarWall.Layout = wall.last_layout()
	for side: float in [1.0, -1.0]:
		var room: int = _room_index(builder, &"south" if side > 0.0 else &"north")
		var x: float = 0.12
		while x < layout.length - 0.05:
			var y: float = 0.1
			while y < layout.height - 0.6:
				var p: Vector2 = Vector2(x, y)
				var hit: BuilderTriangle = _hit_z(builder.triangles(), x, y, side)
				if _in_clear(layout, p, 0.03):
					assert_null(hit, "seed %d: the opening is clear at (%.2f, %.2f)" % [place_seed, x, y])
				elif not _in_clear(layout, p, -0.03):
					assert_not_null(hit, "seed %d: the wall is solid at (%.2f, %.2f) from z %.0f" % [place_seed, x, y, side])
					if hit != null:
						assert_eq(hit.room, room, "the face a room sees is laid in it")
						assert_true(hit.facing().z * side > 0.0, "it faces that room at (%.2f, %.2f)" % [x, y])
				y += 0.29
			x += 0.31


# True when `p` (wall elevation) is inside the opening's clear area shrunk by `margin`.
static func _in_clear(layout: AshlarWall.Layout, p: Vector2, margin: float) -> bool:
	var r: float = layout.ring.inner if margin > 0.0 else layout.ring.radius
	var x: float = p.x - layout.at
	if p.y < 0.0:
		return false
	if p.y <= layout.ring.spring:
		return absf(x) < r - margin
	return Vector2(x, p.y - layout.ring.spring).length() < r - margin


# True when `p` lies inside the opening and its ring (between the ring's edges) by more than `margin`.
static func _in_opening(layout: AshlarWall.Layout, p: Vector2, margin: float) -> bool:
	if p.y > layout.spring + margin and p.y < layout.key_top - margin:
		return p.x > _edge_x(layout.left_edge, p.y) + margin and p.x < _edge_x(layout.right_edge, p.y) - margin
	if p.y > margin and p.y < layout.spring - margin:
		return absf(p.x - layout.at) < layout.ring.radius - margin
	return false


static func _edge_x(edge: PackedVector2Array, y: float) -> float:
	for i: int in edge.size() - 1:
		if y <= edge[i + 1].y + 1e-12:
			return lerpf(edge[i].x, edge[i + 1].x, (y - edge[i].y) / maxf(edge[i + 1].y - edge[i].y, 1e-12))
	return edge[edge.size() - 1].x


static func _touches(outline: PackedVector2Array, x: float, y: float) -> bool:
	for p: Vector2 in outline:
		if p.distance_to(Vector2(x, y)) < 1e-4:
			return true
	return false


static func _outline(stone: AshlarWall.Stone) -> PackedVector2Array:
	if stone.squared:
		return stone.shape
	return PackedVector2Array([Vector2(stone.x0, stone.y0), Vector2(stone.x1, stone.y0), Vector2(stone.x1, stone.y1),
			Vector2(stone.x0, stone.y1)])


static func _has(values: PackedFloat64Array, value: float) -> bool:
	for v: float in values:
		if absf(v - value) < 1e-9:
			return true
	return false


static func _top(outline: PackedVector2Array) -> float:
	var most: float = -INF
	for p: Vector2 in outline:
		most = maxf(most, p.y)
	return most


static func _bottom(outline: PackedVector2Array) -> float:
	var least: float = INF
	for p: Vector2 in outline:
		least = minf(least, p.y)
	return least


# The middle of the vertices under the ground within `reach` of `p` across it: a plinth's foot.
static func _foot_middle(triangles: Array[BuilderTriangle], p: Vector3, reach: float) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	for t: BuilderTriangle in triangles:
		for v: Vector3 in [t.a, t.b, t.c]:
			if v.y < p.y - 1e-3 and Vector2(v.x - p.x, v.z - p.z).length() < reach:
				sum += v
				count += 1
	return sum / maxi(count, 1)


# The least distance between a vertical joint and any joint in the course below.
static func _least_joint_offset(layout: AshlarWall.Layout) -> float:
	var least: float = INF
	for faces: Array[PackedFloat64Array] in [layout.front_joints, layout.back_joints]:
		for c: int in range(1, faces.size()):
			for j: float in faces[c]:
				for below: float in faces[c - 1]:
					least = minf(least, absf(j - below))
	return least


static func _same(a: Array[BuilderTriangle], b: Array[BuilderTriangle]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		if a[i].a != b[i].a or a[i].b != b[i].b or a[i].c != b[i].c or a[i].room != b[i].room:
			return false
	return true


# The distance along `dir` (unit) from `from` to the nearest triangle, or INF.
static func _hit_distance(triangles: Array[BuilderTriangle], from: Vector3, dir: Vector3) -> float:
	var best: float = INF
	for t: BuilderTriangle in triangles:
		var at: Variant = Geometry3D.ray_intersects_triangle(from, dir, t.a, t.b, t.c)
		if at != null:
			best = minf(best, from.distance_to(at as Vector3))
	return best


# The nearest solid triangle a ray from z = 3 `side` toward the wall at (`x`, `y`) meets, or null.
static func _hit_z(triangles: Array[BuilderTriangle], x: float, y: float, side: float) -> BuilderTriangle:
	var from: Vector3 = Vector3(x, y, side * 3.0)
	var best: BuilderTriangle = null
	var best_d: float = INF
	for t: BuilderTriangle in triangles:
		if not t.solid:
			continue
		if minf(t.a.x, minf(t.b.x, t.c.x)) > x or maxf(t.a.x, maxf(t.b.x, t.c.x)) < x:
			continue
		if minf(t.a.y, minf(t.b.y, t.c.y)) > y or maxf(t.a.y, maxf(t.b.y, t.c.y)) < y:
			continue
		var at: Variant = Geometry3D.ray_intersects_triangle(from, Vector3(0, 0, -side), t.a, t.b, t.c)
		if at == null:
			continue
		var d: float = from.distance_to(at as Vector3)
		if d < best_d:
			best_d = d
			best = t
	return best
