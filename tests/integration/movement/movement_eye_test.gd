## Party movement story 012b: Movement drives the eye. It owns one `PartyViewKeeper` and one
## `EyeLift`, answers `view_keeper()`, hands `view_bob` from `set_options` to the lift, and every
## `w4_bodies` step, running or held, calls `set_eyes` with the feet, facing, tilt and the lift's
## `advance` (0 while held); the walker's STEPPED_UP feeds `note_rise`, LANDED `note_landing`
## (GDD `design/gdd/party-movement-and-camera.md` rules 9 and 19; formulas 7 and 8; AC-11 view
## part, AC-43). Lead rulings (after build): STEPPED_DOWN feeds `note_rise(-drop)`; `view_bob` is
## on before the first options. Driven a frame at a time by `MovementRig` over `MovementTestPlace`'s plain shapes.
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Heights are compared to a tenth of a millimetre.
const TOLERANCE: float = 0.0001
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The riser the story names, m.
const RISER: float = 0.4
## A ledge high enough that its landing (about 21 m/s) dips more than the bob's height.
const LEDGE: float = 10.0
## A bob sampled a frame at a time reaches its depth to within this, m.
const BOB_SAMPLED: float = 0.002
## The dip must go at least this far below the deepest bob, m (formula 8 gives about 0.078 here).
const DIP_MARGIN: float = 0.01
## The one tread of the flight walked down, m (any longer than a frame's walk).
const TREAD: float = 2.0
## The picture's height handed with the options, whole degrees (any in the row's range).
const FOV: int = 60
## Story 012's bound (AC-11's view part): the eye moves at most a quarter of `step_height` a frame.
const STEP_SHARE_MAX: float = 0.25

var _rig: MovementRig
var _pose: ViewPose = ViewPose.new()


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(place: FakeWorldQuery, view_bob: bool, feet: Vector3 = Vector3.ZERO) -> MovementRig:
	_rig = MovementRig.new(place, feet)
	var options: ViewOptions = ViewOptions.new()
	options.view_fov = FOV
	options.view_bob = view_bob
	_rig.movement.set_options(options)
	return _rig


func _eye_height() -> float:
	return float(MovementRig.VIEW_ROW["eye_height"])


func _bob_height() -> float:
	return float(MovementRig.VIEW_ROW["bob_height"])


# The eye's lift this frame: its height over the feet less `eye_height`.
func _lift() -> float:
	_rig.movement.view_keeper().eye_pose(_pose)
	return _pose.origin.y - _rig.movement.feet().y - _eye_height()


func test_a_movement_answers_the_same_view_keeper_every_time() -> void:
	_start(MovementTestPlace.flat(), true)

	var keeper: PartyViewKeeper = _rig.movement.view_keeper()

	assert_not_null(keeper, "a keeper is owned")
	assert_true(keeper == _rig.movement.view_keeper(), "the same keeper each time")


func test_a_running_step_sets_the_eyes_at_the_feet_facing_and_tilt() -> void:
	_start(MovementTestPlace.flat(), false)
	_rig.input.set_move(FORWARD)
	_rig.input.set_look(Vector2(0.5, 0.25), Vector2.ZERO)

	_rig.frames(10, DT)

	_rig.movement.view_keeper().eye_pose(_pose)
	var expected: Vector3 = _rig.movement.feet() + Vector3.UP * _eye_height()
	assert_true(_pose.origin.is_equal_approx(expected), "the eye over the feet, got %s" % _pose.origin)
	assert_almost_eq(_pose.yaw, _rig.movement.facing(), TOLERANCE, "the facing")
	assert_almost_eq(_pose.pitch, _rig.movement.tilt(), TOLERANCE, "the tilt")
	assert_true(_rig.movement.facing() != 0.0 and _rig.movement.tilt() != 0.0, "the look turned")


func test_a_held_step_sets_the_eyes_with_the_lift_held() -> void:
	_start(MovementTestPlace.flat(), true)
	_rig.input.set_move(FORWARD)
	_rig.frames(20, DT)
	var held_lift: float = _lift()
	var moved_to: Vector3 = Vector3(3.0, 0.0, 1.0)

	_rig.movement.start_at(moved_to, 0.0)
	_rig.frames(5, DT, ClockView.Level.STAGED)

	_rig.movement.view_keeper().eye_pose(_pose)
	assert_true(held_lift != 0.0, "the walk bobbed the eye")
	var expected: Vector3 = moved_to + Vector3.UP * (_eye_height() + held_lift)
	assert_true(_pose.origin.is_equal_approx(expected),
			"held: the eye over the new feet, the lift held, got %s want %s" % [_pose.origin, expected])


func test_view_bob_on_from_set_options_bobs_the_eye_on_a_flat_walk() -> void:
	_start(MovementTestPlace.flat(), true)
	_rig.input.set_move(FORWARD)

	var lowest: float = 0.0
	for index: int in 40:
		_rig.frame(DT)
		lowest = minf(lowest, _lift())

	assert_almost_eq(lowest, -_bob_height(), BOB_SAMPLED, "the bob reaches its depth at a footfall")


func test_view_bob_off_from_set_options_keeps_the_eye_level_on_a_flat_walk() -> void:
	_start(MovementTestPlace.flat(), false)
	_rig.input.set_move(FORWARD)

	for index: int in 40:
		_rig.frame(DT)
		assert_almost_eq(_lift(), 0.0, TOLERANCE, "frame %d: level" % index)


func test_a_0_4_m_riser_leaves_the_eye_behind_by_the_rise_in_its_frame() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_step(place, RISER)
	_start(place, false)
	_rig.input.set_move(FORWARD)

	var risen_lift: float = 1.0
	for index: int in 60:
		var before: float = _rig.movement.feet().y
		_rig.frame(DT)
		if _rig.movement.feet().y - before > RISER * 0.5:
			risen_lift = _lift()

	assert_almost_eq(_rig.movement.feet().y, RISER, TOLERANCE, "on the step")
	assert_almost_eq(risen_lift, -RISER, TOLERANCE, "the eye left behind by the rise")
	assert_almost_eq(_lift(), 0.0, TOLERANCE, "smoothed away")


func test_a_0_4_m_riser_at_5_m_s_moves_the_eye_at_most_a_quarter_step_a_frame() -> void:
	var place: FakeWorldQuery = MovementTestPlace.flat()
	MovementTestPlace.add_step(place, RISER)
	_start(place, true)
	_rig.input.set_move(FORWARD)
	var bound: float = _rig.knobs.body.step_height * STEP_SHARE_MAX

	var worst: float = 0.0
	_rig.frame(DT)
	_rig.movement.view_keeper().eye_pose(_pose)
	var last: float = _pose.origin.y
	for index: int in 60:
		_rig.frame(DT)
		_rig.movement.view_keeper().eye_pose(_pose)
		worst = maxf(worst, absf(_pose.origin.y - last))
		last = _pose.origin.y

	assert_almost_eq(_rig.movement.feet().y, RISER, TOLERANCE, "on the step")
	assert_true(worst <= bound, "the eye moved %f in a frame, bound %f" % [worst, bound])


func test_a_hard_landing_dips_the_eye_below_the_bob() -> void:
	_start(MovementTestPlace.ledge(LEDGE), true, Vector3(0.0, LEDGE, 0.0))
	_rig.input.set_move(FORWARD)
	var landings: Array[float] = []
	_rig.movement.landed.connect(func(height: float, speed: float) -> void: landings.append(speed))

	var lowest: float = 0.0
	for index: int in 180:
		_rig.frame(DT)
		if not landings.is_empty():
			lowest = minf(lowest, _lift())

	assert_eq(landings.size(), 1, "one landing")
	assert_true(lowest < -_bob_height() - DIP_MARGIN, "the dip goes below the bob, lowest %f" % lowest)


func test_view_bob_is_on_before_the_first_options() -> void:
	_rig = MovementRig.new(MovementTestPlace.flat())
	_rig.input.set_move(FORWARD)

	var lowest: float = 0.0
	for index: int in 40:
		_rig.frame(DT)
		lowest = minf(lowest, _lift())

	assert_almost_eq(lowest, -_bob_height(), BOB_SAMPLED, "the bob is shown with no options yet")


func test_a_0_4_m_riser_walked_down_leaves_the_eye_above_by_the_drop_in_its_frame() -> void:
	_start(MovementTestPlace.flight_down(RISER, TREAD, 1), false)
	_rig.input.set_move(FORWARD)
	var heard_left: Array[bool] = []
	_rig.movement.left_ground.connect(func() -> void: heard_left.append(true))

	var dropped_lift: float = -1.0
	for index: int in 60:
		var before: float = _rig.movement.feet().y
		_rig.frame(DT)
		if before - _rig.movement.feet().y > RISER * 0.5:
			dropped_lift = _lift()

	assert_almost_eq(_rig.movement.feet().y, -RISER, TOLERANCE, "on the floor below")
	assert_true(heard_left.is_empty(), "walked down on the ground")
	assert_almost_eq(dropped_lift, RISER, TOLERANCE, "the eye left above by the drop")
	assert_almost_eq(_lift(), 0.0, TOLERANCE, "smoothed away")


func test_a_0_4_m_riser_walked_down_at_5_m_s_moves_the_eye_at_most_a_quarter_step_a_frame() -> void:
	_start(MovementTestPlace.flight_down(RISER, TREAD, 1), true)
	_rig.input.set_move(FORWARD)
	var bound: float = _rig.knobs.body.step_height * STEP_SHARE_MAX

	var worst: float = 0.0
	_rig.frame(DT)
	_rig.movement.view_keeper().eye_pose(_pose)
	var last: float = _pose.origin.y
	for index: int in 60:
		_rig.frame(DT)
		_rig.movement.view_keeper().eye_pose(_pose)
		worst = maxf(worst, absf(_pose.origin.y - last))
		last = _pose.origin.y

	assert_almost_eq(_rig.movement.feet().y, -RISER, TOLERANCE, "on the floor below")
	assert_true(worst <= bound, "the eye moved %f in a frame, bound %f" % [worst, bound])
