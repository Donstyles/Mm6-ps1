## Place pipeline story 044: ramparts with a walkway behind a crenellated parapet, the house
## rubble wall's growth for towers (bands of back rooms, stacked loopholes, its push), and the tower
## knobs. The navigation tests bake in a scratch `World3D` and map, freed in `after_each`, with the
## harness of `kit_stairs_test.gd` (`_baked`, `_map`, `_path`).
extends "res://tests/support/test_case.gd"

const STREET: StringName = &"street"
const NEAR: float = 1e-3
const CELL_SIZE: float = 16.0
const GOAL_TOLERANCE: float = 0.2
const GOAL_RISE: float = 0.4
const SYNC_TICKS: int = 30
## The rampart's walkway over its foot, and its line's first point (all its runs inside one cell).
const HEIGHT: float = 5.0
const START: Vector3 = Vector3(1.0, 0.0, 14.5)
## Merlons a run of the U-shaped rampart carries, and a sample step along a parapet, metres.
const MERLONS: int = 6
const SCAN: float = 0.01

## The tower of criteria 1 and 4: the least plan its stairs allow (an arrival strip and a switchback
## of 20 steps along x, two lanes across z), and the keep of criterion 4.
const TOWER_PLAN: Vector2 = Vector2(10.05, 9.5)
const TOWER_HEIGHT: float = 18.0
const FLOORS: int = 5
const KEEP_PLAN: Vector2 = Vector2(16.0, 14.0)
const KEEP_FLOORS: int = 4
const TOWER_BUDGET: int = 6500
const KEEP_BUDGET: int = 15000
## The fixed set of names the silhouette test draws profiles for (lead ruling 9).
const TOWER_NAMES: Array[StringName] = [&"town/watch_a", &"town/watch_b", &"town/watch_c", &"town/watch_d",
		&"town/watch_e", &"town/watch_f"]
## The room check's figures (`place_light_knobs.json`: `room_box_slack`, `room_nudge`).
const ROOM_SLACK: float = 0.5
const ROOM_NUDGE: float = 0.05
## The render knobs holding `room_light_reach_max`.
const RENDER_KNOBS: String = "res://assets/data/render/render_knobs.json"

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


# --- criterion 2: the rampart ---------------------------------------------------------------------

func test_a_rampart_round_two_corners_has_its_walkway_wide_and_its_parapet_1_1_m_over_it() -> void:
	# Arrange
	var k: PlaceKitTowerKnobs = _tower_knobs()
	var walk: float = k.figure(&"rampart", &"walk_width")
	var pt: float = k.figure(&"rampart", &"parapet_thick")
	# Act
	var built: Dictionary = _rampart(walk, _wide_budgets())
	# Assert
	var builder: PlaceBuilder = built["builder"]
	var rampart: PlaceKitRampart = built["rampart"]
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	assert_eq(rampart.runs().size(), 3, "three runs round two corners")
	var ups: Array[BuilderTriangle] = _ups(builder, -INF, INF)
	for i: int in rampart.runs().size():
		var run: PlaceKitRampart.Run = rampart.runs()[i]
		var mid: Vector3 = run.from + run.along * run.length * 0.5
		for depth: float in [pt + 0.02, pt + walk * 0.5, pt + walk - 0.02]:
			var at: float = _top_at(ups, mid - run.out * depth)
			assert_true(absf(at - rampart.walk_y()) <= NEAR, "run %d: the walkway %.2f m in is at %.3f m, not %.3f m"
					% [i, depth, at, rampart.walk_y()])
		var crenel: float = (run.merlons[1] + run.merlons[2]) * 0.5
		var parapet: float = _top_at(ups, run.from + run.along * crenel - run.out * pt * 0.5)
		assert_true(absf(parapet - rampart.walk_y() - 1.1) <= NEAR, "run %d: the parapet stands %.3f m over the walk"
				% [i, parapet - rampart.walk_y()])
	assert_true(walk >= 1.6, "the default walkway %.2f m is at least 1.6 m" % walk)


func test_a_rampart_s_merlons_and_crenels_alternate_0_9_m_and_0_6_m_within_5_percent() -> void:
	# Arrange
	var k: PlaceKitTowerKnobs = _tower_knobs()
	var built: Dictionary = _rampart(k.figure(&"rampart", &"walk_width"), _wide_budgets())
	var rampart: PlaceKitRampart = built["rampart"]
	var pt: float = k.figure(&"rampart", &"parapet_thick")
	var parapet: float = rampart.walk_y() + k.figure(&"rampart", &"parapet_height")
	var merlon_top: float = parapet + k.figure(&"rampart", &"merlon_height")
	var ups: Array[BuilderTriangle] = _ups(built["builder"], parapet - 0.05, merlon_top + 0.05)
	# Act: walk each run's parapet, reading merlon (M) and crenel (C) stretches off the tops.
	var merlons: PackedFloat64Array = PackedFloat64Array()
	var crenels: PackedFloat64Array = PackedFloat64Array()
	for run: PlaceKitRampart.Run in rampart.runs():
		var marks: String = ""
		var steps: int = roundi(run.length / SCAN)
		for s: int in steps + 1:
			var y: float = _top_at(ups, run.from + run.along * (s * SCAN) - run.out * pt * 0.5)
			marks += "M" if absf(y - merlon_top) <= NEAR else ("C" if absf(y - parapet) <= NEAR else "N")
		var stretches: Array = _stretches(marks)
		for i: int in stretches.size():
			var mark: String = stretches[i][0]
			var inner: bool = i > 0 and i < stretches.size() - 1
			if mark == "C" and inner:
				crenels.append(float(stretches[i][1]) * SCAN)
			elif mark == "M" and inner and stretches[i - 1][0] == "C" and stretches[i + 1][0] == "C":
				merlons.append(float(stretches[i][1]) * SCAN)
	# Assert
	assert_true(merlons.size() >= 8 and crenels.size() >= 12, "merlons %s and crenels %s were read" % [merlons, crenels])
	for w: float in merlons:
		assert_true(absf(w - 0.9) <= 0.9 * 0.05 + 2.0 * SCAN, "a merlon %.2f m is 0.9 m within 5 percent" % w)
	for w: float in crenels:
		assert_true(absf(w - 0.6) <= 0.6 * 0.05 + 2.0 * SCAN, "a crenel %.2f m is 0.6 m within 5 percent" % w)
	for run: PlaceKitRampart.Run in rampart.runs():
		assert_true(absf(run.stretch - 1.0) <= 0.05, "a run's stretch %.3f is within 5 percent" % run.stretch)


func test_a_medium_path_runs_round_two_corners_on_the_default_2_0_m_walkway() -> void:
	await _medium_path_round(2.0)


func test_a_medium_path_runs_round_two_corners_on_a_1_6_m_walkway() -> void:
	await _medium_path_round(1.6)


func test_a_rampart_refuses_a_walkway_under_1_6_m_a_run_its_crenels_cannot_fit_and_a_slanting_corner() -> void:
	var cases: Array = [
		[{"line": PackedVector3Array([Vector3.ZERO, Vector3(9.9, 0, 0)]), "height": HEIGHT, "walk_width": 1.5},
				"walk_width_min"],
		[{"line": PackedVector3Array([Vector3.ZERO, Vector3(9.15, 0, 0)]), "height": HEIGHT}, "within 5 percent"],
		[{"line": PackedVector3Array([Vector3.ZERO, Vector3(9.9, 0, 0), Vector3(15.0, 0, -5.0)]), "height": HEIGHT},
				"right angles"],
	]
	for case: Array in cases:
		# Arrange
		var builder: PlaceBuilder = _builder()
		var rampart: PlaceKitRampart = PlaceKitRampart.new(_house_knobs(), _tower_knobs(), _wide_budgets())
		# Act
		var made: int = rampart.build(builder, Transform3D.IDENTITY, case[0], PlaceKitPiece.Detail.NEAR, &"bad")
		# Assert
		assert_eq(made, 0, "refused: %s" % case[1])
		_has(builder.check(), str(case[1]))


# --- criterion 4: the budget ----------------------------------------------------------------------

func test_a_rampart_is_within_its_shipped_800_triangles_per_10_m() -> void:
	# Arrange: a straight 10 m run 6 m high, and the U round two corners.
	var straight: PlaceBuilder = _builder()
	var one: PlaceKitRampart = PlaceKitRampart.new(_house_knobs(), _tower_knobs(), _budgets())
	# Act
	var count: int = one.build(straight, Transform3D.IDENTITY, {"line": PackedVector3Array([Vector3(0, 0, 0),
			Vector3(9.9, 0, 0)]), "height": 6.0}, PlaceKitPiece.Detail.NEAR, &"straight")
	var built: Dictionary = _rampart(2.0, _budgets())
	# Assert
	var per_ten: float = count / 0.99
	assert_eq(straight.check(), PackedStringArray(), "a straight 9.9 m run builds within its budget")
	assert_true(per_ten <= 800.0, "a straight run makes %d triangles, %.0f per 10 m, within 800" % [count, per_ten])
	var u: PlaceKitRampart = built["rampart"]
	var length: float = u.measure(_u_params(2.0)) * 10.0
	assert_eq((built["builder"] as PlaceBuilder).check(), PackedStringArray(), "the U builds within its budget")
	assert_true(u.last_count() <= 80.0 * length, "the U makes %d triangles over %.1f m, %.0f per 10 m"
			% [u.last_count(), length, u.last_count() * 10.0 / length])


# --- the tower knobs ------------------------------------------------------------------------------

func test_the_shipped_tower_knobs_read_clean_and_a_bad_field_is_refused_by_name() -> void:
	# Arrange
	var k: PlaceKitTowerKnobs = _tower_knobs()
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitTowerKnobs.FILE))
	(top["rampart"] as Dictionary)["parapet_height"] = 0.0
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var bad: PlaceKitTowerKnobs = PlaceKitTowerKnobs.from_dict(top, problems)
	# Assert
	assert_true(k != null and k.figure(&"rampart", &"walk_width") == 2.0 and k.figure(&"rampart", &"walk_width_min") == 1.6
			and k.figure(&"rampart", &"parapet_height") == 1.1 and k.figure(&"rampart", &"merlon_width") == 0.9
			and k.figure(&"rampart", &"crenel_width") == 0.6 and k.figure(&"rampart", &"crenel_fit") == 0.05
			and k.figure(&"profile", &"silhouette_differ_min") == 0.3 and k.figure(&"tower", &"head_lip") == 0.15,
			"the story's figures")
	assert_true(bad == null, "a parapet with no height is refused")
	_has(problems, "'rampart' 'parapet_height'")


# --- the rubble wall's growth (lead ruling 6) -----------------------------------------------------

func test_a_rubble_wall_accepts_loopholes_stacked_in_one_column_and_leaves_both_open() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house_knobs(), _budgets())
	var holes: Array = [{"at": 1.5, "width": 0.25, "sill": 1.0, "head": 1.8}, {"at": 1.5, "width": 0.25, "sill": 2.6,
			"head": 3.4}]
	# Act
	var made: int = wall.build(builder, Transform3D.IDENTITY, {"length": 3.0, "height": 4.5, "thick": 0.8,
			"openings": holes}, PlaceKitPiece.Detail.NEAR, &"stacked")
	# Assert
	assert_true(made > 0, "two loopholes stacked in one column build: %s" % [builder.check()])
	assert_eq(builder.check(), PackedStringArray(), "and build clean")
	assert_eq(wall.opening_rects().size(), 2, "with two openings")
	for t: BuilderTriangle in builder.triangles():
		var m: Vector3 = t.middle()
		for h: Dictionary in holes:
			var inside: bool = m.x > 1.375 + NEAR and m.x < 1.625 - NEAR and m.y > float(h["sill"]) + NEAR \
					and m.y < float(h["head"]) - NEAR
			assert_false(inside and absf(t.facing().z) > 0.9 and absf(m.z) >= 0.3,
					"no face closes the loophole from %.1f m at %s" % [h["sill"], m])


func test_a_rubble_wall_lays_its_back_face_in_each_band_of_back_rooms() -> void:
	# Arrange: two floors behind the wall, the street current.
	var builder: PlaceBuilder = _builder()
	builder.room(&"floor0", [AABB(Vector3(0, 0, -4.4), Vector3(4, 3, 4))] as Array[AABB], Color(0.2, 0.2, 0.2, 1))
	builder.room(&"floor1", [AABB(Vector3(0, 3, -4.4), Vector3(4, 3, 4))] as Array[AABB], Color(0.3, 0.3, 0.3, 1))
	builder.room(STREET)
	var wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(_house_knobs(), _budgets())
	# Act
	var made: int = wall.build(builder, Transform3D.IDENTITY, {"length": 4.0, "height": 7.0, "thick": 0.8,
			"back_rooms": [{"room": "floor0", "top": 3.0}, {"room": "floor1", "top": 6.0}]},
			PlaceKitPiece.Detail.NEAR, &"banded")
	# Assert
	assert_true(made > 0, "built: %s" % [builder.errors()])
	assert_eq(builder.errors(), PackedStringArray(), "no refusal")
	var want: Array[StringName] = [&"floor0", &"floor1", STREET]
	var seen: Dictionary = {}
	for t: BuilderTriangle in builder.triangles():
		if t.facing().z > -0.9 or absf(t.middle().z + 0.4) > NEAR:
			continue
		var band: int = 0 if t.middle().y < 3.0 else (1 if t.middle().y < 6.0 else 2)
		var room: StringName = builder.rooms()[t.room].name
		assert_eq(room, want[band], "a back face at %.2f m is in %s" % [t.middle().y, want[band]])
		seen[band] = true
	assert_eq(seen.size(), 3, "the back face is laid in both floors and the street over them")
	assert_eq(builder.current_room(), STREET, "the street is current after")


# --- criterion 1: a tower's floors are rooms joined by its stairs --------------------------------

func test_a_5_floor_tower_has_each_floor_a_room_ending_at_its_inner_faces() -> void:
	# Arrange
	var built: Dictionary = _tower(TOWER_NAMES[0], &"lean", _budgets())
	var builder: PlaceBuilder = built["builder"]
	var tower: PlaceKitTower = built["tower"]
	# Act
	var inner: Rect2 = tower.inner_rect()
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	assert_eq(tower.floor_rooms().size(), FLOORS, "a room a floor")
	assert_almost_eq(inner.size.x, TOWER_PLAN.x - 2.0 * _tower_knobs().figure(&"tower", &"wall_thick"), NEAR,
			"the inner faces stand a wall's thickness in")
	for k: int in FLOORS:
		var room: RoomInfo = builder.rooms()[_room_index(builder, tower.floor_rooms()[k])]
		var lo: Vector2 = Vector2(INF, INF)
		var hi: Vector2 = Vector2(-INF, -INF)
		for box: AABB in room.boxes:
			lo = Vector2(minf(lo.x, box.position.x), minf(lo.y, box.position.z))
			hi = Vector2(maxf(hi.x, box.end.x), maxf(hi.y, box.end.z))
		assert_true(lo.distance_to(inner.position) <= NEAR and hi.distance_to(inner.end) <= NEAR,
				"floor %d's boxes run %s to %s, the inner faces %s to %s" % [k, lo, hi, inner.position, inner.end])
	assert_eq(PlaceRooms.overlaps(builder.rooms(), 0.0), PackedStringArray(), "no two floors' boxes overlap")


func test_a_5_floor_tower_joins_each_floor_to_the_next_by_an_opening_its_stair_passes() -> void:
	# Arrange
	var built: Dictionary = _tower(TOWER_NAMES[0], &"broken", _budgets())
	var builder: PlaceBuilder = built["builder"]
	var tower: PlaceKitTower = built["tower"]
	# Act
	var plans: Array[PlaceKitStairs.Plan] = tower.stair_plans()
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	assert_eq(plans.size(), FLOORS, "a switchback a storey")
	for k: int in FLOORS:
		var below: int = _room_index(builder, tower.floor_rooms()[k])
		var above: int = _room_index(builder, tower.floor_rooms()[k + 1] if k < FLOORS - 1 else STREET)
		var found: Array[OpeningInfo] = []
		for info: OpeningInfo in builder.openings():
			if info.room_a == below and info.room_b == above:
				found.append(info)
		assert_eq(found.size(), 1, "one opening from floor %d up" % k)
		if found.size() != 1:
			continue
		var o: OpeningInfo = found[0]
		var plan: PlaceKitStairs.Plan = plans[k]
		assert_true(o.normal.is_equal_approx(Vector3.DOWN), "floor %d's opening is level, facing down into it" % k)
		assert_almost_eq(o.centre.y, tower.floor_tops()[k + 1], NEAR, "floor %d's opening is at the next floor's top" % k)
		assert_almost_eq(plan.head.y, o.centre.y, NEAR, "floor %d's stair heads at the opening" % k)
		var width: float = _tower_knobs().figure(&"tower", &"stair_width")
		for f: int in plan.feet.size():
			var across: Vector3 = Vector3.UP.cross(plan.alongs[f]) * width * 0.5
			for p: Vector3 in [plan.feet[f] + across, plan.feet[f] - across, plan.feet[f] + plan.alongs[f] * plan.runs[f] + across,
					plan.feet[f] + plan.alongs[f] * plan.runs[f] - across]:
				assert_true(absf(p.x - o.centre.x) <= o.half_u + NEAR and absf(p.z - o.centre.z) <= o.half_v + NEAR,
						"floor %d: flight %d's corner %s passes through the opening" % [k, f, p])


func test_a_5_floor_tower_puts_every_lit_triangle_in_its_room() -> void:
	for profile: StringName in PlaceKitTower.PROFILES:
		# Arrange
		var built: Dictionary = _tower(TOWER_NAMES[1], profile, _budgets())
		var builder: PlaceBuilder = built["builder"]
		var errors: PackedStringArray = PackedStringArray()
		var warnings: PackedStringArray = PackedStringArray()
		# Act
		PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), 64.0, ROOM_SLACK, ROOM_NUDGE, errors,
				warnings)
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "%s: built clean" % profile)
		assert_eq(errors, PackedStringArray(), "%s: no lit triangle in another room" % profile)
		assert_eq(warnings, PackedStringArray(), "%s: no lit triangle in no room or past its boxes" % profile)


# --- criterion 3: top profiles ---------------------------------------------------------------------

func test_towers_naming_distinct_profiles_differ_by_the_silhouette_measure() -> void:
	# Arrange
	var least: float = _tower_knobs().figure(&"profile", &"silhouette_differ_min")
	var lines: Array[Array] = []
	# Act
	for profile: StringName in PlaceKitTower.PROFILES:
		lines.append(_silhouette(_tower(TOWER_NAMES[2], profile, _budgets())))
	# Assert
	for i: int in lines.size():
		for j: int in range(i + 1, lines.size()):
			var differ: float = PlaceKitSilhouette.difference(lines[i] as Array[PackedFloat64Array],
					lines[j] as Array[PackedFloat64Array])
			assert_true(differ > least, "%s and %s differ by %.3f m, over %.2f m" % [PlaceKitTower.PROFILES[i],
					PlaceKitTower.PROFILES[j], differ, least])


# Lead ruling 9: over a fixed set of names, towers whose drawn profiles differ differ by the measure;
# two names drawing one profile may not, and the spread over every pair is in the message.
func test_towers_of_a_fixed_set_of_names_differ_by_the_silhouette_measure_with_the_spread_reported() -> void:
	# Arrange
	var least: float = _tower_knobs().figure(&"profile", &"silhouette_differ_min")
	var kinds: Array[StringName] = []
	var lines: Array[Array] = []
	# Act
	for tower_name: StringName in TOWER_NAMES:
		var built: Dictionary = _tower(tower_name, &"", _budgets())
		kinds.append((built["tower"] as PlaceKitTower).profile())
		lines.append(_silhouette(built))
	# Assert
	var distinct: Dictionary = {}
	var low: float = INF
	var high: float = 0.0
	var spread: PackedStringArray = PackedStringArray()
	for i: int in lines.size():
		distinct[kinds[i]] = true
		for j: int in range(i + 1, lines.size()):
			var differ: float = PlaceKitSilhouette.difference(lines[i] as Array[PackedFloat64Array],
					lines[j] as Array[PackedFloat64Array])
			spread.append("%s %s-%s %s %.3f" % [TOWER_NAMES[i], kinds[i], TOWER_NAMES[j], kinds[j], differ])
			if kinds[i] == kinds[j]:
				continue
			low = minf(low, differ)
			high = maxf(high, differ)
	assert_true(distinct.size() >= 2, "the names draw more than one profile: %s" % [kinds])
	assert_true(low > least, ("every pair of the names drawing distinct profiles differs over %.2f m: least %.3f,"
			+ " most %.3f; every pair: %s") % [least, low, high, ", ".join(spread)])


# --- criterion 4: budgets --------------------------------------------------------------------------

func test_a_tower_shell_is_within_6500_and_a_keep_within_15000_with_their_stairs_counted_apart() -> void:
	for profile: StringName in PlaceKitTower.PROFILES:
		# Arrange
		var builder: PlaceBuilder = _tower_builder()
		var keep: PlaceKitKeep = PlaceKitKeep.new(_house_knobs(), _tower_knobs(), _stair_knobs(), _budgets())
		# Act
		var tower_built: Dictionary = _tower(TOWER_NAMES[0], profile, _budgets())
		var keep_count: int = keep.keep(builder, Vector3.ZERO, KEEP_PLAN, KEEP_FLOORS, &"castle/keep", {"profile": profile})
		# Assert
		var tower: PlaceKitTower = tower_built["tower"]
		assert_eq((tower_built["builder"] as PlaceBuilder).check(), PackedStringArray(), "%s tower: built clean" % profile)
		assert_true(int(tower_built["count"]) <= TOWER_BUDGET, "%s tower: a shell of %d triangles (stairs %d apart), within %d"
				% [profile, tower_built["count"], tower.stair_triangles(), TOWER_BUDGET])
		assert_true(tower.stair_triangles() > 0, "%s tower: its stairs are laid and counted apart" % profile)
		assert_eq(builder.check(), PackedStringArray(), "%s keep: built clean" % profile)
		assert_true(keep_count > 0 and keep_count <= KEEP_BUDGET, "%s keep: a shell of %d triangles (stairs %d apart), within %d"
				% [profile, keep_count, keep.stair_triangles(), KEEP_BUDGET])


# --- the keep's light layers -----------------------------------------------------------------------

func test_a_keep_needs_a_light_layer_a_floor_and_at_most_18() -> void:
	# Arrange
	var floors: int = int(_tower_knobs().figure(&"keep", &"floors_max"))
	var bare: PlaceBuilder = _tower_builder()
	var builder: PlaceBuilder = _tower_builder()
	var keep: PlaceKitKeep = PlaceKitKeep.new(_house_knobs(), _tower_knobs(), _stair_knobs(), _wide_budgets())
	keep.keep(builder, Vector3.ZERO, KEEP_PLAN, floors, &"castle/keep", {"profile": "stepped"})
	var problems: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	# Act
	var needed: int = PlaceRoomLayers.colour(builder.rooms(), builder.openings(), _light_reach(), ROOM_SLACK, problems, lines)
	var base: int = PlaceRoomLayers.colour(bare.rooms(), bare.openings(), _light_reach(), ROOM_SLACK, PackedStringArray(),
			PackedStringArray())
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	assert_eq(problems, PackedStringArray(), "the layers are given")
	assert_eq(needed - base, floors, "the keep's %d floors take a layer each: %s" % [floors, lines])
	assert_true(needed <= PlaceRoomLayers.LAYER_COUNT, "%d layers, at most %d" % [needed, PlaceRoomLayers.LAYER_COUNT])


# --- refusals --------------------------------------------------------------------------------------

func test_a_tower_refuses_a_plan_too_small_for_its_stairs_too_many_floors_and_an_unknown_profile() -> void:
	# Arrange
	var small: PlaceBuilder = _tower_builder()
	var tall: PlaceBuilder = _tower_builder()
	var odd: PlaceBuilder = _tower_builder()
	var tower: PlaceKitTower = PlaceKitTower.new(_house_knobs(), _tower_knobs(), _stair_knobs(), _budgets())
	var most: int = int(_tower_knobs().figure(&"tower", &"floors_max"))
	# Act
	var made_small: int = tower.tower(small, Vector3.ZERO, Vector2(7, 7), 0.0, 2, &"stub")
	var made_tall: int = tower.tower(tall, Vector3.ZERO, TOWER_PLAN, 0.0, most + 1, &"spire")
	var made_odd: int = tower.tower(odd, Vector3.ZERO, TOWER_PLAN, 0.0, 2, &"odd", {"profile": "domed"})
	# Assert
	assert_eq(made_small + made_tall + made_odd, 0, "nothing is laid")
	_has(small.check(), "too small")
	_has(tall.check(), "floors_max")
	_has(odd.check(), "'domed'")


# --- helpers --------------------------------------------------------------------------------------

func _medium_path_round(walk: float) -> void:
	# Arrange
	var built: Dictionary = _rampart(walk, _wide_budgets())
	var builder: PlaceBuilder = built["builder"]
	var rampart: PlaceKitRampart = built["rampart"]
	assert_eq(builder.check(), PackedStringArray(), "built clean at %.1f m" % walk)
	var runs: Array[PlaceKitRampart.Run] = rampart.runs()
	var pt: float = _tower_knobs().figure(&"rampart", &"parapet_thick")
	var first: PlaceKitRampart.Run = runs[0]
	var last: PlaceKitRampart.Run = runs[runs.size() - 1]
	var lift: Vector3 = Vector3(0.0, rampart.walk_y() - START.y, 0.0)
	var from: Vector3 = first.from + first.along * 1.2 - first.out * (pt + walk * 0.5) + lift
	var goal: Vector3 = last.from + last.along * (last.length - 1.2) - last.out * (pt + walk * 0.5) + lift
	# Act
	var nav: PlaceNavBake = _baked(builder)
	var map: RID = await _map(nav, _class_meshes(nav, &"medium"))
	var path: PackedVector3Array = _path(map, from, goal)
	# Assert
	assert_true(_reached(path, goal), "a medium path runs round both corners on a %.1f m walkway: %s" % [walk, path])


# A rampart round two corners turning inward, each run carrying `MERLONS` merlons at their widths.
func _u_params(walk: float) -> Dictionary:
	var k: PlaceKitTowerKnobs = _tower_knobs()
	var span: float = MERLONS * k.figure(&"rampart", &"merlon_width") + (MERLONS - 1) * k.figure(&"rampart", &"crenel_width")
	var butt: float = span + k.figure(&"rampart", &"parapet_thick")
	var p1: Vector3 = START + Vector3(span, 0, 0)
	var p2: Vector3 = p1 + Vector3(0, 0, -butt)
	return {"line": PackedVector3Array([START, p1, p2, p2 + Vector3(-butt, 0, 0)]), "height": HEIGHT, "walk_width": walk}


func _rampart(walk: float, budgets: PlaceKitBudgets) -> Dictionary:
	var builder: PlaceBuilder = _builder()
	var rampart: PlaceKitRampart = PlaceKitRampart.new(_house_knobs(), _tower_knobs(), budgets)
	rampart.build(builder, Transform3D.IDENTITY, _u_params(walk), PlaceKitPiece.Detail.NEAR, &"curtain")
	return {"builder": builder, "rampart": rampart}


# The up-facing triangles of `builder` whose corners all lie from `lo` to `hi` high.
func _ups(builder: PlaceBuilder, lo: float, hi: float) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.facing().y > 0.5 and minf(t.a.y, minf(t.b.y, t.c.y)) >= lo and maxf(t.a.y, maxf(t.b.y, t.c.y)) <= hi:
			out.append(t)
	return out


# The height of the highest of `ups` over `p` in plan, or -INF.
func _top_at(ups: Array[BuilderTriangle], p: Vector3) -> float:
	var best: float = -INF
	var q: Vector2 = Vector2(p.x, p.z)
	for t: BuilderTriangle in ups:
		var a: Vector2 = Vector2(t.a.x, t.a.z)
		var b: Vector2 = Vector2(t.b.x, t.b.z)
		var c: Vector2 = Vector2(t.c.x, t.c.z)
		var area: float = (b - a).cross(c - a)
		if absf(area) < 1e-9:
			continue
		var u: float = (b - q).cross(c - q) / area
		var v: float = (c - q).cross(a - q) / area
		var w: float = 1.0 - u - v
		if u >= -1e-6 and v >= -1e-6 and w >= -1e-6:
			best = maxf(best, t.a.y * u + t.b.y * v + t.c.y * w)
	return best


# `marks` as [mark, length] stretches of one letter.
func _stretches(marks: String) -> Array:
	var out: Array = []
	for i: int in marks.length():
		if out.is_empty() or out[out.size() - 1][0] != marks[i]:
			out.append([marks[i], 0])
		out[out.size() - 1][1] += 1
	return out


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	builder.room(STREET, [AABB(Vector3(-60, -10, -60), Vector3(120, 50, 120))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder


func _house_knobs() -> PlaceKitHouseKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped house knobs read clean")
	return knobs


func _tower_knobs() -> PlaceKitTowerKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTowerKnobs = PlaceKitTowerKnobs.read_file(PlaceKitTowerKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped tower knobs read clean")
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read clean")
	return budgets


# Budgets wide enough that only the criterion under test can fail a check.
func _wide_budgets() -> PlaceKitBudgets:
	var rows: Dictionary = {}
	for kind: StringName in PlaceKitBudgets.KINDS:
		rows[String(kind)] = {"triangles": 100000, "per": "piece"}
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, problems)
	assert_eq(problems.size(), 0, "the fixture budgets are sound: %s" % [problems])
	return budgets


func _has(lines: PackedStringArray, part: String) -> void:
	var found: bool = false
	for line: String in lines:
		found = found or line.contains(part)
	assert_true(found, "a line names '%s': %s" % [part, lines])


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


func _tower_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = _builder()
	var problems: PackedStringArray = PackedStringArray()
	var wear: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems)
	assert_eq(problems, PackedStringArray(), "the kept wear row reads")
	builder.set_wear(wear)
	return builder


# Builds tower `tower_name` (`profile`, or drawn when empty) at the origin. Returns the builder, the
# tower and its count.
func _tower(tower_name: StringName, profile: StringName, budgets: PlaceKitBudgets) -> Dictionary:
	var builder: PlaceBuilder = _tower_builder()
	var tower: PlaceKitTower = PlaceKitTower.new(_house_knobs(), _tower_knobs(), _stair_knobs(), budgets)
	var params: Dictionary = {} if profile == &"" else {"profile": profile}
	var count: int = tower.tower(builder, Vector3.ZERO, TOWER_PLAN, TOWER_HEIGHT, FLOORS, tower_name, params)
	return {"builder": builder, "tower": tower, "count": count}


# The four top profiles of a built tower, about its ground's middle (lead ruling 3).
func _silhouette(built: Dictionary) -> Array[PackedFloat64Array]:
	var step: float = _tower_knobs().figure(&"profile", &"silhouette_step")
	return PlaceKitSilhouette.profiles((built["builder"] as PlaceBuilder).triangles(), Vector3.ZERO,
			maxf(TOWER_PLAN.x, TOWER_PLAN.y) * 0.5 + 1.0, step)


func _stair_knobs() -> PlaceKitStairKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped stair knobs read clean")
	return knobs


func _light_reach() -> float:
	var top: Variant = JSON.parse_string(FileAccess.get_file_as_string(RENDER_KNOBS))
	for value: Variant in (top as Dictionary).values():
		if typeof(value) == TYPE_DICTIONARY and (value as Dictionary).has("room_light_reach_max"):
			return float((value as Dictionary)["room_light_reach_max"])
	return -1.0


func _room_index(builder: PlaceBuilder, room_name: StringName) -> int:
	for i: int in builder.rooms().size():
		if builder.rooms()[i].name == room_name:
			return i
	return -1
