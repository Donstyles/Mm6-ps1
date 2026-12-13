## Party movement story 006: steps to `step_height` climbed and descended on the ground, steep
## slopes slid, higher drops fallen with an exact landing, and gaps by the gap rule, at any speed
## and step length (GDD rules 9, 10, 11; formula 5; AC-11 body parts, AC-12, AC-13, AC-30, AC-35,
## AC-36, AC-40). Driven a frame at a time by `MovementRig` over `MovementTestPlace`'s plain shapes
## (a `FakeWorldQuery`), the announcements heard by a recording listener.
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Distances are compared to 2 cm, speeds to 0.05 m/s (QA test cases).
const DISTANCE: float = 0.02
const SPEED: float = 0.05
## `move` straight forward (screen-shaped: y negative is forward), and to the right.
const FORWARD: Vector2 = Vector2(0.0, -1.0)
const RIGHT: Vector2 = Vector2(1.0, 0.0)
## The stat's two figures the criteria name, m/s.
const WALK: float = 5.0
const FAST: float = 9.0
## The GDD's starting body and air figures (movement_tuning.json), read by the criteria.
const SLIDE_SPEED: float = 4.0
const AIR_CONTROL: float = 0.3
const FALL_SPEED_MAX: float = 30.0

var _rig: MovementRig
var _heard: Array[String] = []
var _landings: Array[Vector2] = []


func before_each() -> void:
	_heard.clear()
	_landings.clear()


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO,
		walk_speed: float = WALK) -> MovementRig:
	_rig = MovementRig.new(place, feet, 0.0, walk_speed)
	_rig.movement.left_ground.connect(func() -> void: _heard.append("left_ground"))
	_rig.movement.landed.connect(func(height: float, speed: float) -> void:
		_heard.append("landed")
		_landings.append(Vector2(height, speed)))
	return _rig


func _count(name: String) -> int:
	return _heard.count(name)


func _flat_speed(from: Vector3, to: Vector3, dt: float) -> float:
	return Vector2(to.x - from.x, to.z - from.z).length() / dt


# ---- AC-11: steps -------------------------------------------------------------------------------

func _climbs_the_0_40_step_at_full_speed(dt: float) -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_step(place, 0.40)
	var rig: MovementRig = _start(place)
	rig.input.set_move(FORWARD)
	rig.frames(roundi(0.3 / dt), dt)
	var slowest: float = INF
	for index: int in roundi(1.0 / dt):
		var before: Vector3 = rig.movement.feet()
		rig.frame(dt)
		slowest = minf(slowest, _flat_speed(before, rig.movement.feet(), dt))
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - 1.0,
			"over the step's edge, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.feet().y, 0.40, DISTANCE, "on top of the step")
	assert_ge(slowest, 4.9, "the speed never falls below 4.9 m/s")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)
	assert_eq(_count("left_ground") + _count("landed"), 0, "the step is climbed on the ground")


func test_a_0_40_m_step_is_climbed_at_full_speed() -> void:
	_climbs_the_0_40_step_at_full_speed(DT)


func test_a_0_40_m_step_at_144_steps_a_second_is_climbed_at_full_speed() -> void:
	_climbs_the_0_40_step_at_full_speed(1.0 / 144.0)


func test_a_0_45_m_step_stops_the_party() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_step(place, 0.45)
	var rig: MovementRig = _start(place)
	rig.input.set_move(FORWARD)
	rig.frames(120, DT)
	assert_true(rig.movement.feet().z > -MovementTestPlace.NEAR,
			"stopped at the 0.45 m step, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "still on the floor")


func test_a_0_40_m_step_under_a_roof_2_3_m_above_its_top_is_climbed() -> void:
	# Lead ruling (2026-12-14) on story 006: the roof 2.3 m above the step's top, not 1.0 m.
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_step(place, 0.40)
	MovementTestPlace.add_roof(place, 0.40 + 2.3)
	var rig: MovementRig = _start(place)
	rig.input.set_move(FORWARD)
	rig.frames(90, DT)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - 1.0,
			"on under the roof, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.feet().y, 0.40, DISTANCE, "on top of the step")


func test_a_flight_of_0_40_m_steps_going_down_is_walked_on_the_ground() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flight_down(0.40, 0.5, 5))
	rig.input.set_move(FORWARD)
	rig.frames(120, DT)
	assert_almost_eq(rig.movement.feet().y, -2.0, DISTANCE, "at the foot of the flight")
	assert_eq(_count("left_ground"), 0, "never left the ground")
	assert_eq(_count("landed"), 0, "never landed")


# ---- AC-12, AC-36: slopes -----------------------------------------------------------------------

func test_a_40_degree_slope_is_climbed_at_5_along_it() -> void:
	var rig: MovementRig = _start(MovementTestPlace.slope_up(40.0, 3.0))
	rig.input.set_move(FORWARD)
	rig.frames(30, DT)
	var climbed: int = 0
	for index: int in 60:
		var before: Vector3 = rig.movement.feet()
		rig.frame(DT)
		var now: Vector3 = rig.movement.feet()
		if before.y > 0.05 and now.y < 2.9:
			climbed += 1
			assert_almost_eq(before.distance_to(now) / DT, WALK, SPEED, "frame %d along the slope" % index)
		assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND, "frame %d on ground" % index)
	assert_ge(climbed, 11, "frames wholly on the slope")


func _gains_no_height_on_45(move: Vector2) -> void:
	var rig: MovementRig = _start(MovementTestPlace.slope_up(45.0, 3.0))
	rig.input.set_move(move)
	for index: int in 180:
		rig.frame(DT)
		assert_le(rig.movement.feet().y, 0.01, "frame %d: no height gained" % index)


func test_a_45_degree_slope_walked_up_at_an_angle_gains_no_height() -> void:
	_gains_no_height_on_45(Vector2(0.6, -0.8))


func test_a_45_degree_slope_with_move_held_straight_up_it_gains_no_height() -> void:
	_gains_no_height_on_45(FORWARD)


# Walks off the 3 m top onto the 45 degree slope; once Sliding, `move` is `during`. Fills
# `speeds` with the speed along the slope of every frame wholly in the slide; returns where it
# stood once it reached the floor.
func _slide_off_the_ledge(during: Vector2, speeds: Array[float], across: Array[float]) -> Vector3:
	var rig: MovementRig = _start(MovementTestPlace.slope_down(45.0, 3.0, 0.0), Vector3(0.0, 3.0, 0.0))
	rig.input.set_move(FORWARD)
	for index: int in 240:
		var before: Vector3 = rig.movement.feet()
		var was: CylinderWalker.Where = rig.movement.where()
		if was == CylinderWalker.Where.SLIDING:
			rig.input.set_move(during)
		rig.frame(DT)
		var now: Vector3 = rig.movement.feet()
		if was == CylinderWalker.Where.SLIDING:
			if rig.movement.where() == CylinderWalker.Where.SLIDING:
				speeds.append(Vector2(now.y - before.y, now.z - before.z).length() / DT)
			across.append(absf(now.x - before.x) / DT)
			if rig.movement.where() == CylinderWalker.Where.ON_GROUND:
				return now
	return rig.movement.feet()


func test_walking_off_a_ledge_onto_a_45_degree_slope_slides_at_4_and_stands_at_its_foot() -> void:
	var speeds: Array[float] = []
	var across: Array[float] = []
	var stood: Vector3 = _slide_off_the_ledge(Vector2.ZERO, speeds, across)
	assert_ge(speeds.size(), 11, "frames wholly in the slide")
	for index: int in speeds.size():
		assert_almost_eq(speeds[index], SLIDE_SPEED, SPEED, "slide frame %d along the slope" % index)
	assert_almost_eq(stood.y, 0.0, DISTANCE, "on the floor")
	assert_eq(_rig.movement.where(), CylinderWalker.Where.ON_GROUND, "stands at the foot")
	assert_eq(_count("left_ground") + _count("landed"), 0, "slid on, never fell")


func test_move_held_sideways_in_a_slide_moves_across_at_most_1_5_and_ends_0_5_to_that_side() -> void:
	var speeds: Array[float] = []
	var across: Array[float] = []
	var straight: Vector3 = _slide_off_the_ledge(Vector2.ZERO, speeds, across)
	_rig.teardown()
	across.clear()
	var sideways: Vector3 = _slide_off_the_ledge(RIGHT, speeds, across)
	for index: int in across.size():
		assert_le(across[index], WALK * AIR_CONTROL + SPEED, "slide frame %d across" % index)
	assert_ge(sideways.x - straight.x, 0.5, "ends at least 0.5 m to the right: %s vs %s"
			% [sideways, straight])


func test_a_3_m_fall_onto_a_45_degree_slope_lands_once_at_first_touch_and_not_again() -> void:
	var place: FakeWorldQuery = MovementTestPlace.slope_down(45.0, 3.0, 0.0)
	var on_slope: Vector3 = Vector3(0.0, 1.5, -MovementTestPlace.NEAR - 1.5)
	var rig: MovementRig = _start(place, on_slope + Vector3.UP * 3.0)
	var touched: int = -1
	for index: int in 180:
		rig.frame(DT)
		if touched < 0 and _count("landed") > 0:
			touched = index
			assert_ne(rig.movement.where(), CylinderWalker.Where.IN_AIR, "landed at the touch")
	assert_eq(_count("landed"), 1, "one landing")
	assert_almost_eq(_landings[0].x, 3.0, 0.45, "from about 3 m (the cylinder touches uphill first)")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND, "slid down and stands")
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "on the floor")


# ---- AC-13: falls -------------------------------------------------------------------------------

func test_walking_off_a_3_m_ledge_leaves_the_ground_and_lands_once_exactly() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(3.0), Vector3(0.0, 3.0, 0.0))
	rig.input.set_move(FORWARD)
	rig.frames(120, DT)
	assert_eq(_count("left_ground"), 1, "left the ground once")
	assert_eq(_count("landed"), 1, "landed once")
	assert_eq(_heard.find("left_ground"), 0, "left the ground before landing")
	assert_almost_eq(_landings[0].x, 3.0, 0.05, "height")
	assert_almost_eq(_landings[0].y, 11.5, 0.3, "speed")
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "on the floor")


func test_a_60_m_drop_never_falls_faster_than_30() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(60.0), Vector3(0.0, 60.0, 0.0))
	rig.input.set_move(FORWARD)
	var fastest: float = 0.0
	for index: int in 300:
		rig.frame(DT)
		fastest = maxf(fastest, -rig.movement.velocity().y)
	assert_eq(_count("landed"), 1, "landed")
	assert_le(fastest, FALL_SPEED_MAX + 0.001, "the fall speed is never above 30 m/s")
	assert_almost_eq(_landings[0].y, FALL_SPEED_MAX, SPEED, "landed at the fastest fall")


# The flat speed lost in one frame after `move` is let go at full walk, on the floor or in the air.
func _speed_lost_letting_go(in_air: bool) -> float:
	var rig: MovementRig = _start(MovementTestPlace.ledge(60.0), Vector3(0.0, 60.0, 0.0))
	rig.input.set_move(FORWARD)
	rig.frames(20, DT)
	if in_air:
		while rig.movement.where() != CylinderWalker.Where.IN_AIR:
			rig.frame(DT)
		rig.frames(15, DT)
	assert_eq(rig.movement.where(),
			CylinderWalker.Where.IN_AIR if in_air else CylinderWalker.Where.ON_GROUND)
	var before: float = Vector2(rig.movement.velocity().x, rig.movement.velocity().z).length()
	rig.input.set_move(Vector2.ZERO)
	rig.frame(DT)
	var after: float = Vector2(rig.movement.velocity().x, rig.movement.velocity().z).length()
	rig.teardown()
	return before - after


func test_move_in_the_air_changes_the_speed_at_0_3_of_the_floor_rate() -> void:
	var on_floor: float = _speed_lost_letting_go(false)
	var in_air: float = _speed_lost_letting_go(true)
	assert_ge(on_floor, 0.1, "the floor rate is measured")
	assert_almost_eq(in_air / on_floor, AIR_CONTROL, 0.01, "air %f, floor %f" % [in_air, on_floor])


# ---- AC-30, AC-35: gaps and edges --------------------------------------------------------------

func _walk_at_gap(width: float, walk_speed: float = WALK) -> MovementRig:
	var rig: MovementRig = _start(MovementTestPlace.floor_gap(width, 3.0), Vector3.ZERO, walk_speed)
	rig.input.set_move(FORWARD)
	return rig


func test_a_0_3_m_gap_is_crossed_without_leaving_the_ground() -> void:
	var rig: MovementRig = _walk_at_gap(0.3)
	rig.frames(120, DT)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - 2.0, "crossed, got %s" % rig.movement.feet())
	assert_eq(_count("left_ground"), 0, "never left the ground")


func test_a_0_28_m_gap_is_always_ground() -> void:
	var rig: MovementRig = _walk_at_gap(0.28)
	rig.frames(120, DT)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - 2.0, "crossed, got %s" % rig.movement.feet())
	assert_eq(_count("left_ground"), 0, "never left the ground")


func test_a_0_5_m_gap_walked_onto_from_its_edge_leaves_the_ground_at_the_edge() -> void:
	# ADR-0010 Decision 5's P4 figure (0.5 m never ground); the QA case's 0.4 m is ground for a
	# middle any way past the edge (its forward gap ray is then on the far floor).
	var rig: MovementRig = _walk_at_gap(0.5)
	var left_at: Vector3 = Vector3.INF
	for index: int in 120:
		rig.frame(DT)
		if left_at == Vector3.INF and _count("left_ground") > 0:
			left_at = rig.movement.feet()
	assert_ne(left_at, Vector3.INF, "left the ground")
	assert_le(left_at.z, -MovementTestPlace.NEAR, "the middle past the edge, got %s" % left_at)
	assert_ge(left_at.z, -MovementTestPlace.NEAR - 0.1, "within one piece of the edge, got %s" % left_at)


func test_a_1_2_m_gap_is_crossed() -> void:
	var rig: MovementRig = _walk_at_gap(1.2)
	rig.frames(120, DT)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - 2.0, "crossed, got %s" % rig.movement.feet())
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "on the far side's floor")


func test_a_2_0_m_gap_is_fallen_into() -> void:
	# Lead ruling 6 (2026-12-14): AC-30's third gap is 2.0 m (a pit meant to be fallen into).
	var rig: MovementRig = _walk_at_gap(2.0)
	rig.frames(120, DT)
	assert_almost_eq(rig.movement.feet().y, -3.0, DISTANCE, "in the pit, got %s" % rig.movement.feet())


func test_a_3_5_m_gap_with_the_stat_at_9_and_a_push_of_8_at_the_edge_is_fallen_into() -> void:
	var rig: MovementRig = _walk_at_gap(3.5, FAST)
	var pushed: bool = false
	for index: int in 120:
		if not pushed and rig.movement.feet().z <= -MovementTestPlace.NEAR + 0.2:
			rig.movement.push_sink().push(BearerId.party(), Vector3(0.0, 0.0, -1.0), 8.0)
			pushed = true
		rig.frame(DT)
	assert_true(pushed, "pushed at the edge")
	assert_almost_eq(rig.movement.feet().y, -3.0, DISTANCE, "in the pit, got %s" % rig.movement.feet())


func test_standing_0_05_m_inside_a_ledges_edge_for_10_s_with_no_input_does_not_move() -> void:
	var at: Vector3 = Vector3(0.0, 3.0, -MovementTestPlace.NEAR + 0.05)
	var rig: MovementRig = _start(MovementTestPlace.ledge(3.0), at)
	rig.frames(600, DT)
	assert_eq(rig.movement.feet(), at, "not moved")
	assert_eq(_heard.size(), 0, "nothing announced")


# ---- AC-40: the same at any step length -----------------------------------------------------------

func _walk_off(place: FakeWorldQuery, top: float, walk_speed: float, dt: float) -> String:
	_heard.clear()
	var rig: MovementRig = _start(place, Vector3(0.0, top, 0.0), walk_speed)
	rig.input.set_move(FORWARD)
	rig.frames(ceili(2.0 / dt), dt)
	var label: String = "%.1f m/s, step %.4f s, feet %s" % [walk_speed, dt, rig.movement.feet()]
	rig.teardown()
	_rig = null
	assert_le(rig.movement.feet().z, -MovementTestPlace.NEAR - 3.0, "walked off: " + label)
	return label


func _every_way(make: Callable, top: float, falls: bool) -> void:
	var ways: Array[Vector2] = [Vector2(WALK, 1.0 / 30.0), Vector2(WALK, 1.0 / 60.0),
			Vector2(WALK, 1.0 / 144.0), Vector2(FAST, 1.0 / 30.0), Vector2(FAST, 1.0 / 60.0),
			Vector2(FAST, 1.0 / 144.0), Vector2(FAST, 0.20)]
	for way: Vector2 in ways:
		var label: String = _walk_off(make.call(), top, way.x, way.y)
		var expected: int = 1 if falls else 0
		assert_eq(_count("left_ground"), expected, "left_ground: " + label)
		assert_eq(_count("landed"), expected, "landed: " + label)


func test_a_sheer_0_5_m_ledge_leaves_the_ground_and_lands_at_every_speed_and_step() -> void:
	_every_way(func() -> FakeWorldQuery: return MovementTestPlace.ledge(0.5), 0.5, true)


func test_a_sheer_0_4_m_ledge_never_leaves_the_ground_at_any_speed_and_step() -> void:
	_every_way(func() -> FakeWorldQuery: return MovementTestPlace.ledge(0.4), 0.4, false)


func test_a_40_degree_slope_3_m_long_never_leaves_the_ground_at_any_speed_and_step() -> void:
	var drop: float = 3.0 * sin(deg_to_rad(40.0))
	_every_way(func() -> FakeWorldQuery: return MovementTestPlace.slope_down(40.0, drop, 0.0), drop, false)
