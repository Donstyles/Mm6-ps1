## Party movement story 012 (GDD rules 9, 19, 21; formulas 7 and 8; AC-01, AC-11 view part, AC-21
## Logic parts, AC-23, AC-43; ADR-0017 Decisions 1, 2, 9): `PartyViewKeeper` builds the eye pose
## from the feet, facing, tilt and lift; `EyeLift` keeps the lift (step smoothing, the bob, the
## landing dip) on the world clock; `ViewFormulas` holds the pure rules. Step times are passed in.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
## Heights to 0.005 m (QA test cases).
const HEIGHT_TOLERANCE: float = 0.005
const ANGLE_TOLERANCE: float = 0.001
const FRAME_60: float = 1.0 / 60.0
## Smoothing tests step in 0.02 s, so "0.04 s later" is two steps.
const STEP_02: float = 0.02
## The party_walk_speed row's base (movement_stats.json; formula 7's walk_speed_base).
const WALK_SPEED_BASE: float = 5.0
const WALK_SPEED: float = 5.0
const FEET: Vector3 = Vector3(2.0, 3.0, -4.0)

var _sink: RecordingLogSink
var _keeper: PartyViewKeeper
var _lift: EyeLift


func before_each() -> void:
	super()
	_sink = RecordingLogSink.new()
	_keeper = PartyViewKeeper.new(Fixtures.view_knobs(), ClockView.new(), Log.new(_sink))
	_lift = EyeLift.new(Fixtures.view_knobs(), Fixtures.knobs().body)


func _eye(feet: Vector3, yaw: float, pitch: float, lift: float) -> ViewPose:
	_keeper.set_eyes(feet, yaw, pitch, lift, false)
	var pose: ViewPose = ViewPose.new()
	_keeper.eye_pose(pose)
	return pose


func _options(fov: int, bob: bool) -> ViewOptions:
	var options: ViewOptions = ViewOptions.new()
	options.view_fov = fov
	options.view_bob = bob
	return options


# One quiet step of `dt` (no walking) with the bob on or off.
func _still(dt: float, bob: bool = false) -> float:
	return _lift.advance(dt, 0.5, 0.0, WALK_SPEED_BASE, bob)


# ---- AC-01, AC-21: eye height and the bob ------------------------------------------------------

func test_standing_with_bob_off_the_eye_is_eye_height_above_the_feet() -> void:
	var lift: float = _still(FRAME_60, false)
	var pose: ViewPose = _eye(FEET, 0.0, 0.0, lift)
	assert_almost_eq(pose.origin.y - FEET.y, 1.6, HEIGHT_TOLERANCE)
	assert_almost_eq(pose.origin.x, FEET.x, HEIGHT_TOLERANCE)
	assert_almost_eq(pose.origin.z, FEET.z, HEIGHT_TOLERANCE)


func test_standing_with_bob_on_the_eye_is_level_at_eye_height() -> void:
	for i: int in 30:
		_still(FRAME_60, true)
	var pose: ViewPose = _eye(FEET, 0.0, 0.0, _lift.lift())
	assert_almost_eq(pose.origin.y - FEET.y, 1.6, HEIGHT_TOLERANCE)


func test_walking_at_five_the_eye_moves_between_157_and_163_lowest_at_each_footfall() -> void:
	var phase: float = 0.5
	var step_length: float = Fixtures.view_knobs().step_length
	var ground: float = WALK_SPEED * FRAME_60
	var lowest: float = 10.0
	var highest: float = -10.0
	var footfalls: int = 0
	for i: int in 120:
		var due: int = MovementFormulas.footfalls_due(phase, ground, step_length)
		phase = MovementFormulas.step_phase_next(phase, ground, step_length)
		var height: float = _eye(FEET, 0.0, 0.0, _lift.advance(FRAME_60, phase, WALK_SPEED, WALK_SPEED_BASE, true)).origin.y - FEET.y
		lowest = minf(lowest, height)
		highest = maxf(highest, height)
		if due > 0:
			footfalls += 1
			assert_almost_eq(height, 1.57, HEIGHT_TOLERANCE, "lowest at footfall %d" % footfalls)
	assert_eq(footfalls, 7)
	assert_almost_eq(lowest, 1.57, HEIGHT_TOLERANCE)
	assert_almost_eq(highest, 1.63, HEIGHT_TOLERANCE)


func test_bob_off_the_eye_stays_at_eye_height_while_walking_and_landing() -> void:
	var phase: float = 0.5
	var ground: float = WALK_SPEED * FRAME_60
	for i: int in 60:
		phase = MovementFormulas.step_phase_next(phase, ground, 1.5)
		if i == 20:
			_lift.note_landing(30.0)
		var height: float = _eye(FEET, 0.0, 0.0, _lift.advance(FRAME_60, phase, WALK_SPEED, WALK_SPEED_BASE, false)).origin.y - FEET.y
		assert_almost_eq(height, 1.6, HEIGHT_TOLERANCE, "frame %d" % i)


# ---- AC-21: formula 8, the landing dip -----------------------------------------------------------

func test_formula_8_gives_dips_of_0_0035_and_012() -> void:
	var view: ViewKnobs = Fixtures.view_knobs()
	var fall_max: float = Fixtures.knobs().body.fall_speed_max
	assert_almost_eq(ViewFormulas.land_dip(3.6, view.dip_start_speed, fall_max, view.land_dip_max), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(ViewFormulas.land_dip(11.5, view.dip_start_speed, fall_max, view.land_dip_max), 0.035, HEIGHT_TOLERANCE)
	assert_almost_eq(ViewFormulas.land_dip(30.0, view.dip_start_speed, fall_max, view.land_dip_max), 0.12, HEIGHT_TOLERANCE)


func test_the_dip_goes_down_straight_over_a_quarter_and_is_gone_at_dip_time() -> void:
	assert_almost_eq(ViewFormulas.dip_at(0.12, 0.025, 0.2), 0.06, HEIGHT_TOLERANCE)
	assert_almost_eq(ViewFormulas.dip_at(0.12, 0.05, 0.2), 0.12, HEIGHT_TOLERANCE)
	assert_almost_eq(ViewFormulas.dip_at(0.12, 0.125, 0.2), 0.06, HEIGHT_TOLERANCE)
	assert_almost_eq(ViewFormulas.dip_at(0.12, 0.2, 0.2), 0.0, HEIGHT_TOLERANCE)
	# Through the lift: a 30 m/s landing is 0.12 m down at 0.05 s and gone at 0.2 s.
	_lift.note_landing(30.0)
	_still(STEP_02, true)
	var at_quarter: float = 0.0
	for i: int in 10:
		var lift: float = _still(0.005, true)
		if i == 9:
			at_quarter = lift
	assert_almost_eq(at_quarter, -0.12, HEIGHT_TOLERANCE)
	for i: int in 15:
		_still(0.01, true)
	assert_almost_eq(_lift.lift(), 0.0, HEIGHT_TOLERANCE)


# ---- AC-43, AC-11: step smoothing --------------------------------------------------------------

func test_two_rises_of_02_give_a_gap_of_03_falling_straight_to_zero_at_008() -> void:
	_lift.note_rise(0.2)
	_still(STEP_02)
	_still(STEP_02)
	_lift.note_rise(0.2)
	var at_second: float = _still(STEP_02)
	_still(STEP_02)
	var half: float = _still(STEP_02)
	_still(STEP_02)
	var end: float = _still(STEP_02)
	assert_almost_eq(at_second, -0.3, HEIGHT_TOLERANCE)
	assert_almost_eq(half, -0.15, HEIGHT_TOLERANCE)
	assert_almost_eq(end, 0.0, HEIGHT_TOLERANCE)


func test_two_rises_of_03_give_04_not_045() -> void:
	_lift.note_rise(0.3)
	_still(STEP_02)
	_still(STEP_02)
	_lift.note_rise(0.3)
	var at_second: float = _still(STEP_02)
	for i: int in 4:
		_still(STEP_02)
	assert_almost_eq(at_second, -0.4, HEIGHT_TOLERANCE)
	assert_almost_eq(_lift.lift(), 0.0, HEIGHT_TOLERANCE)


func test_a_rise_then_a_drop_of_03_give_015_the_other_way() -> void:
	_lift.note_rise(0.3)
	_still(STEP_02)
	_still(STEP_02)
	_lift.note_rise(-0.3)
	var at_drop: float = _still(STEP_02)
	for i: int in 4:
		_still(STEP_02)
	assert_almost_eq(at_drop, 0.15, HEIGHT_TOLERANCE)
	assert_almost_eq(_lift.lift(), 0.0, HEIGHT_TOLERANCE)


func test_a_040_riser_at_60_steps_a_second_moves_the_eye_at_most_010_a_frame() -> void:
	for rise: float in [0.4, -0.4]:
		_lift.reset()
		var feet: Vector3 = FEET
		var last: float = _eye(feet, 0.0, 0.0, _still(FRAME_60)).origin.y
		var biggest: float = 0.0
		for i: int in 12:
			if i == 1:
				feet.y += rise
				_lift.note_rise(rise)
			var now: float = _eye(feet, 0.0, 0.0, _still(FRAME_60)).origin.y
			biggest = maxf(biggest, absf(now - last))
			last = now
		assert_le(biggest, 0.10, "riser %s" % rise)
		assert_almost_eq(last - feet.y, 1.6, HEIGHT_TOLERANCE)


# ---- QA edge cases -----------------------------------------------------------------------------

func test_a_landing_during_a_smoothing_gap_adds_both() -> void:
	_lift.note_rise(0.2)
	_lift.note_landing(30.0)
	_still(0.01, true)
	var lift: float = _still(0.05, true)
	# The gap: 0.2 x (1 - 0.05 / 0.08) = 0.075 below; the dip at 0.05 s: 0.12 below.
	assert_almost_eq(lift, -0.195, HEIGHT_TOLERANCE)


func test_bob_switched_off_mid_dip_ends_the_dip_at_once() -> void:
	_lift.note_landing(30.0)
	_still(0.03, true)
	var off: float = _still(0.01, false)
	var on_again: float = _still(0.01, true)
	assert_almost_eq(off, 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(on_again, 0.0, HEIGHT_TOLERANCE)


func test_a_held_world_keeps_bob_dip_and_gap_where_they_are() -> void:
	_lift.note_rise(0.2)
	_lift.note_landing(30.0)
	var phase: float = 0.1
	var before: float = _lift.advance(0.02, phase, WALK_SPEED, WALK_SPEED_BASE, true)
	var held: float = 0.0
	for i: int in 5:
		held = _lift.advance(0.0, phase, 0.0, WALK_SPEED_BASE, true)
	assert_ne(before, 0.0)
	assert_almost_eq(held, before, 0.0001)


# ---- AC-23: the view line, the shown pose, the picture's height ------------------------------

func test_the_view_line_at_the_eyes_points_level_ahead_and_30_up() -> void:
	var level: ViewPose = _eye(FEET, 0.0, 0.0, 0.0)
	var up: ViewPose = _eye(FEET, 0.0, deg_to_rad(30.0), 0.0)
	assert_almost_eq(level.forward().distance_to(Vector3(0.0, 0.0, -1.0)), 0.0, ANGLE_TOLERANCE)
	assert_almost_eq(rad_to_deg(asin(up.forward().y)), 30.0, 0.1)
	assert_almost_eq(up.forward().x, 0.0, ANGLE_TOLERANCE)


func test_the_eye_yaw_is_wrapped_into_zero_to_two_pi() -> void:
	var pose: ViewPose = _eye(FEET, -0.1, 0.2, 0.0)
	assert_almost_eq(pose.yaw, TAU - 0.1, ANGLE_TOLERANCE)
	assert_almost_eq(pose.pitch, 0.2, ANGLE_TOLERANCE)


func test_with_no_lease_the_shown_pose_is_the_eye_pose_at_the_eyes() -> void:
	var eye: ViewPose = _eye(FEET, 1.0, -0.2, 0.05)
	var shown: ViewPose = ViewPose.new()
	_keeper.shown_pose(shown)
	assert_true(_keeper.at_eyes())
	assert_almost_eq(shown.origin.distance_to(eye.origin), 0.0, HEIGHT_TOLERANCE)
	assert_almost_eq(shown.yaw, eye.yaw, ANGLE_TOLERANCE)
	assert_almost_eq(shown.pitch, eye.pitch, ANGLE_TOLERANCE)


func test_fov_before_options_is_minus_one_with_one_fault_on_the_first_call_only() -> void:
	var first: float = _keeper.fov_deg()
	var second: float = _keeper.fov_deg()
	assert_eq(first, -1.0)
	assert_eq(second, -1.0)
	assert_eq(_sink.fault_count(), 1)


func test_fov_is_the_handed_view_fov() -> void:
	_keeper.set_options(_options(75, true))
	assert_eq(_keeper.fov_deg(), 75.0)
	assert_eq(_sink.fault_count(), 0)
