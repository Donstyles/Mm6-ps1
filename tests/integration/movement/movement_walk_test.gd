## Party movement story 005: Movement's `w4_bodies` step walks the party's cylinder through
## `CylinderWalker` once a frame (GDD rules 1, 2, 4, 5, 12, 22, 24; AC-01, AC-02, AC-07, AC-10,
## AC-14, AC-24 second part, AC-17 last part). Driven a frame at a time by `MovementRig` over the
## plain-shape `MovementTestPlace` (a `FakeWorldQuery`) with a real `MoverRegistry` and walker.
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Frames in 2 s at 60 steps a second.
const TWO_SECONDS: int = 120
## Distances are compared to 2 cm, speeds to 0.05 m/s (QA test cases).
const DISTANCE: float = 0.02
const SPEED: float = 0.05
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)

var _rig: MovementRig


func after_each() -> void:
	if _rig != null:
		_rig.teardown()


func _walk(place: FakeWorldQuery, move: Vector2, frames: int, walk_speed: float = 5.0) -> MovementRig:
	_rig = MovementRig.new(place, Vector3.ZERO, 0.0, walk_speed)
	_rig.input.set_move(move)
	_rig.frames(frames, DT)
	return _rig


# The flat speed over the last frame, m/s.
func _speed_over(rig: MovementRig, frames: int) -> float:
	var before: Vector3 = rig.movement.feet()
	rig.frames(frames, DT)
	var after: Vector3 = rig.movement.feet()
	return Vector2(after.x - before.x, after.z - before.z).length() / (DT * frames)


# ---- AC-01: the body's size -----------------------------------------------------------------

func test_a_gap_of_0_85_m_is_walked_through() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_gap(place, 0.85)
	var rig: MovementRig = _walk(place, FORWARD, TWO_SECONDS)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - MovementTestPlace.LENGTH,
			"through the 0.85 m gap, got %s" % rig.movement.feet())
	assert_eq(rig.faults(), 0)


func test_a_gap_of_0_75_m_stops_the_party() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_gap(place, 0.75)
	var rig: MovementRig = _walk(place, FORWARD, TWO_SECONDS)
	assert_true(rig.movement.feet().z > -MovementTestPlace.NEAR,
			"stopped before the 0.75 m gap, got %s" % rig.movement.feet())


func test_a_roof_at_1_85_m_is_walked_under() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_roof(place, 1.85)
	var rig: MovementRig = _walk(place, FORWARD, TWO_SECONDS)
	assert_true(rig.movement.feet().z < -MovementTestPlace.NEAR - MovementTestPlace.LENGTH,
			"under the 1.85 m roof, got %s" % rig.movement.feet())


func test_a_roof_at_1_75_m_stops_the_party() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_roof(place, 1.75)
	var rig: MovementRig = _walk(place, FORWARD, TWO_SECONDS)
	assert_true(rig.movement.feet().z > -MovementTestPlace.NEAR,
			"stopped by the 1.75 m roof, got %s" % rig.movement.feet())


func test_every_frame_the_registry_holds_the_body_at_its_radius_and_height() -> void:
	_rig = MovementRig.new(MovementTestPlace.flat())
	_rig.input.set_move(FORWARD)
	var party: BearerId = BearerId.party()
	for index: int in 30:
		_rig.frame(DT, ClockView.Level.STOPPED if index % 10 == 5 else ClockView.Level.RUNNING)
		assert_true(_rig.registry.has_body(party), "frame %d: the body is held" % index)
		assert_eq(_rig.registry.radius_of(party), 0.4, "frame %d: radius" % index)
		assert_eq(_rig.registry.height_of(party), 1.8, "frame %d: height" % index)
		assert_eq(_rig.registry.feet_of(party), _rig.movement.feet(), "frame %d: feet" % index)


# ---- AC-02: held with the world -------------------------------------------------------------

func _held_resumes_as_it_was(level: ClockView.Level) -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), Vector2(0.6, -0.8), 60)
	var before: Vector3 = rig.movement.feet()
	rig.frame(DT)
	var last_move: Vector3 = rig.movement.feet() - before
	var held_at: Vector3 = rig.movement.feet()
	var held_velocity: Vector3 = rig.movement.velocity()
	for index: int in TWO_SECONDS:
		rig.frame_with_step(DT, level)
		assert_eq(rig.movement.feet(), held_at, "held frame %d: no motion" % index)
	assert_eq(rig.movement.velocity(), held_velocity, "the speed is kept while held")
	rig.frame(DT)
	var first_move: Vector3 = rig.movement.feet() - held_at
	assert_true(first_move.distance_to(last_move) < 0.000001,
			"the first step after is as the last before: %s vs %s" % [first_move, last_move])


func test_a_stopped_world_holds_the_body_and_it_goes_on_as_it_was() -> void:
	_held_resumes_as_it_was(ClockView.Level.STOPPED)


func test_a_staged_world_holds_the_body_the_same_way() -> void:
	_held_resumes_as_it_was(ClockView.Level.STAGED)


func test_a_step_of_zero_seconds_moves_nothing_and_emits_nothing() -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), FORWARD, 30)
	var heard: Array[String] = []
	rig.movement.footfall.connect(func(kind: StringName) -> void: heard.append(String(kind)))
	rig.movement.left_ground.connect(func() -> void: heard.append("left_ground"))
	var at: Vector3 = rig.movement.feet()
	rig.frame(0.0)
	assert_eq(rig.movement.feet(), at, "no motion")
	assert_eq(heard.size(), 0, "nothing announced")


# ---- AC-14: walls -----------------------------------------------------------------------------

func test_a_long_wall_walked_into_at_45_degrees_is_slid_along_at_3_5() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_long_wall(place, 1.0)
	var rig: MovementRig = _walk(place, Vector2(1.0, -1.0).normalized(), 60)
	var speed: float = _speed_over(rig, 30)
	assert_almost_eq(speed, 3.5, 0.2, "along the wall")
	assert_le(rig.movement.feet().x, 0.6, "never into the wall")


func test_an_inside_corner_left_straight_away_is_left_on_the_next_step() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_corner(place, 1.0, 2.0)
	var into: Vector2 = Vector2(1.0, -1.0).normalized()
	var rig: MovementRig = _walk(place, into, TWO_SECONDS)
	var corner: Vector3 = Vector3(1.0, 0.0, -2.0)
	var stuck_at: float = rig.movement.feet().distance_to(corner)
	rig.input.set_move(-into)
	rig.frame(DT)
	assert_true(rig.movement.feet().distance_to(corner) > stuck_at + 0.001,
			"moved away on the next step: %f then %f" % [stuck_at, rig.movement.feet().distance_to(corner)])


func test_a_thin_wall_in_one_long_fast_step_is_not_passed() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	# The body's front 0.5 m from the 0.05 m wall's near face.
	MovementTestPlace.add_wall_across(place, 0.9, 0.05)
	_rig = MovementRig.new(place, Vector3.ZERO, 0.0, 9.0, {}, 0.20)
	_rig.input.set_move(FORWARD)
	_rig.frame(0.20)
	assert_ge(_rig.movement.feet().z, -0.5 - 0.002, "on the near side, got %s" % _rig.movement.feet())
	assert_true(_rig.movement.feet().z < -0.3, "and it did move up to the wall")


# ---- AC-07: the walking speed is the stat ---------------------------------------------------

func test_a_walk_speed_at_its_lowest_walks_at_1_5() -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), FORWARD, 30, 1.5)
	assert_almost_eq(_speed_over(rig, 30), 1.5, SPEED)


func test_a_walk_speed_at_its_base_walks_at_5() -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), FORWARD, 30)
	assert_almost_eq(_speed_over(rig, 30), 5.0, SPEED)


func test_walk_slowly_pressed_walks_at_the_careful_share_and_released_at_full() -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), FORWARD, 30)
	rig.input.press(&"walk_slowly", 0.5)
	rig.frames(30, DT)
	assert_almost_eq(_speed_over(rig, 30), 2.0, SPEED, "0.4 of 5.0 while held")
	rig.input.release(&"walk_slowly", 1.5)
	rig.frames(30, DT)
	assert_almost_eq(_speed_over(rig, 30), 5.0, SPEED, "full again once released")


# ---- AC-10, AC-24, AC-17 --------------------------------------------------------------------

func test_every_exploring_action_pressed_leaves_the_feet_on_the_floor() -> void:
	_rig = MovementRig.new(MovementTestPlace.flat())
	var stamp: float = 0.0
	for def: ActionDef in InputDefs.defaults():
		if not def.contexts.has(&"exploring"):
			continue
		_rig.input.press(def.id, stamp)
		_rig.frames(5, DT)
		_rig.input.release(def.id, stamp + 0.1)
		_rig.frames(5, DT)
		stamp += 0.2
		assert_eq(_rig.movement.feet().y, 0.0, "%s: no jump" % def.id)
		assert_eq(_rig.movement.where(), CylinderWalker.Where.ON_GROUND, "%s: on the ground" % def.id)


func test_the_view_answers_the_body_as_the_walker_left_it() -> void:
	var rig: MovementRig = _walk(MovementTestPlace.flat(), FORWARD, 30)
	var party: BearerId = BearerId.party()
	assert_eq(rig.movement.feet(), rig.registry.feet_of(party), "feet")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND, "where")
	assert_almost_eq(rig.movement.facing(), 0.0, 0.000001, "facing")
	assert_true(rig.movement.velocity().distance_to(Vector3(0.0, 0.0, -5.0)) < SPEED,
			"velocity, got %s" % rig.movement.velocity())
	var view: PartyBodyView = rig.movement
	assert_eq(view.feet(), rig.movement.feet(), "the same through the narrow base")


func test_a_push_with_move_held_across_it_ends_to_that_side_of_the_push_alone() -> void:
	var across: MovementRig = MovementRig.new(MovementTestPlace.flat())
	var alone: MovementRig = MovementRig.new(MovementTestPlace.flat())
	across.input.set_move(Vector2(1.0, 0.0))
	for rig: MovementRig in [across, alone]:
		rig.frames(10, DT)
		rig.movement.push_sink().push(BearerId.party(), Vector3(0.0, 0.0, -1.0), 6.0)
		rig.frames(50, DT)
	assert_almost_eq(across.movement.feet().z, alone.movement.feet().z, DISTANCE,
			"the push carries the party as far either way")
	assert_true(alone.movement.feet().z < -0.8, "the push moved it, got %s" % alone.movement.feet())
	assert_true(across.movement.feet().x > alone.movement.feet().x + 1.0,
			"to the side `move` holds, got %s" % across.movement.feet())
	across.teardown()
	alone.teardown()
