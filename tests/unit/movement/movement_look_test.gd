## Party movement story 002 (GDD rule 3; formulas 1 and 2; AC-03, AC-28, AC-29): `look` turns and
## tilts the facing by exactly this frame's value. A stick is a rate times the interface step,
## capped at `max_world_step`; a mouse is a distance times `mouse_degrees`; the tilt is held at
## `pitch_limit`; the yaw wraps into [0, 2 pi) with ADR-0017's convention (0 looks along -Z,
## positive turns left). Input's look is screen-shaped: x positive is right, y positive is down.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
## Angles to within 0.1 deg (QA test cases).
const ANGLE_TOLERANCE: float = 0.1
const FRAME_60: float = 1.0 / 60.0
const MAX_WORLD_STEP: float = 0.10
const PITCH_LIMIT: float = 75.0


func _mouse(x: float, y: float) -> LookValue:
	var look: LookValue = LookValue.new()
	look.distance = Vector2(x, y)
	return look


func _stick(x: float, y: float) -> LookValue:
	var look: LookValue = LookValue.new()
	look.rate = Vector2(x, y)
	return look


func _step(yaw_deg: float, pitch_deg: float, look: LookValue, dt: float = FRAME_60) -> Vector2:
	var after: Vector2 = MovementFormulas.look_step(deg_to_rad(yaw_deg), deg_to_rad(pitch_deg), look, dt,
			MAX_WORLD_STEP, Fixtures.knobs(), PITCH_LIMIT)
	return Vector2(rad_to_deg(after.x), rad_to_deg(after.y))


func _change(look: LookValue, dt: float) -> Vector2:
	return MovementFormulas.look_change_deg(look, dt, MAX_WORLD_STEP, Fixtures.knobs())


# ---- AC-03 ------------------------------------------------------------------------------------

func test_the_tilt_is_held_at_the_limit_and_comes_back_by_exactly_the_next_value() -> void:
	# Arrange: 20 deg up is 333.3 units up (written negative), 5 deg down 83.3 units.
	var up: LookValue = _mouse(0.0, -20.0 / 0.06)
	var down: LookValue = _mouse(0.0, 5.0 / 0.06)
	# Act
	var first: Vector2 = _step(0.0, 70.0, up)
	var second: Vector2 = _step(first.x, first.y, down)
	# Assert
	assert_almost_eq(first.y, 75.0, ANGLE_TOLERANCE)
	assert_almost_eq(second.y, 70.0, ANGLE_TOLERANCE)


func test_the_turn_wraps_round_both_ways_into_zero_to_two_pi() -> void:
	# The GDD's turn 350 deg, 20 deg right, gives 10 deg: its turn is counted to the right, ADR-0017's
	# yaw to the left, so that is yaw 10 deg turning right to 350 deg; and back again.
	var right: Vector2 = _step(10.0, 0.0, _mouse(20.0 / 0.06, 0.0))
	var left: Vector2 = _step(350.0, 0.0, _mouse(-20.0 / 0.06, 0.0))
	assert_almost_eq(right.x, 350.0, ANGLE_TOLERANCE)
	assert_almost_eq(left.x, 10.0, ANGLE_TOLERANCE)


func test_the_yaw_stays_inside_zero_to_two_pi_at_its_edges() -> void:
	# Arrange: yaw exactly 0 with no look; yaw just under 2 pi turned a hair left.
	var still: Vector2 = MovementFormulas.look_step(0.0, 0.0, LookValue.new(), FRAME_60,
			MAX_WORLD_STEP, Fixtures.knobs(), PITCH_LIMIT)
	var edge: Vector2 = MovementFormulas.look_step(TAU - 0.0000001, 0.0, _mouse(-0.000001, 0.0), FRAME_60,
			MAX_WORLD_STEP, Fixtures.knobs(), PITCH_LIMIT)
	# Assert
	assert_eq(still.x, 0.0)
	assert_ge(edge.x, 0.0)
	assert_true(edge.x < TAU, "yaw %s is not under 2 pi" % edge.x)


func test_a_tilt_arriving_exactly_at_the_limit_is_kept() -> void:
	# Act: 74 deg up plus 1 deg up.
	var after: Vector2 = _step(0.0, 74.0, _mouse(0.0, -1.0 / 0.06))
	var below: Vector2 = _step(0.0, -74.0, _mouse(0.0, 1.0 / 0.06))
	# Assert
	assert_almost_eq(after.y, 75.0, 0.0001)
	assert_almost_eq(below.y, -75.0, 0.0001)


func test_any_list_of_looks_moves_the_facing_by_exactly_each_frames_value() -> void:
	# Arrange: mixed sticks and mice; nothing carries into a later frame.
	var looks: Array[LookValue] = [_stick(1.0, 0.0), _mouse(100.0, -50.0), LookValue.new(),
			_stick(-0.5, 0.8), _mouse(-3000.0, 0.0), _stick(0.0, -1.0), LookValue.new()]
	var dts: Array[float] = [FRAME_60, 0.033, 0.25, FRAME_60, 0.0, 0.2, FRAME_60]
	var yaw: float = 30.0
	var pitch: float = 0.0
	for index: int in looks.size():
		# Act
		var change: Vector2 = _change(looks[index], dts[index])
		var after: Vector2 = _step(yaw, pitch, looks[index], dts[index])
		# Assert: the turn is before less the change to the right, wrapped; the tilt only clamped.
		assert_almost_eq(after.x, fposmod(yaw - change.x, 360.0), 0.001, "frame %d turn" % index)
		assert_almost_eq(after.y, clampf(pitch + change.y, -PITCH_LIMIT, PITCH_LIMIT), 0.001, "frame %d tilt" % index)
		if looks[index].rate == Vector2.ZERO and looks[index].distance == Vector2.ZERO:
			assert_eq(after, Vector2(fposmod(yaw, 360.0), pitch), "frame %d: no look, no change" % index)
		yaw = after.x
		pitch = after.y


# ---- AC-28 ------------------------------------------------------------------------------------

func test_a_full_push_right_at_sixty_frames_turns_three_degrees_a_frame() -> void:
	# Act
	var change: Vector2 = _change(_stick(1.0, 0.0), FRAME_60)
	var after: Vector2 = _step(90.0, 0.0, _stick(1.0, 0.0))
	# Assert
	assert_almost_eq(change.x, 3.0, ANGLE_TOLERANCE)
	assert_almost_eq(after.x, 87.0, ANGLE_TOLERANCE)


func test_a_two_second_frame_turns_only_eighteen_degrees() -> void:
	# Act: the frame counts no longer than max_world_step, 0.10 s.
	var change: Vector2 = _change(_stick(1.0, 0.0), 2.0)
	# Assert
	assert_almost_eq(change.x, 18.0, ANGLE_TOLERANCE)


func test_sensitivity_three_turns_five_hundred_forty_degrees_in_a_second() -> void:
	# Arrange: the sensitivity is already in the rate (Input story 014).
	var total: float = 0.0
	# Act
	for frame: int in 60:
		total += _change(_stick(3.0, 0.0), FRAME_60).x
	# Assert
	assert_almost_eq(total, 540.0, ANGLE_TOLERANCE)


func test_a_centred_stick_turns_nothing_and_a_full_push_up_tilts_one_ten_a_second() -> void:
	# Act
	var centred: Vector2 = _change(LookValue.new(), FRAME_60)
	var tilt: float = 0.0
	for frame: int in 60:
		tilt += _change(_stick(0.0, -1.0), FRAME_60).y
	# Assert
	assert_eq(centred, Vector2.ZERO)
	assert_almost_eq(tilt, 110.0, ANGLE_TOLERANCE)


func test_a_negative_interface_step_is_taken_as_zero() -> void:
	# Act
	var change: Vector2 = _change(_stick(1.0, 1.0), -0.5)
	# Assert
	assert_eq(change, Vector2.ZERO)


# ---- AC-29 ------------------------------------------------------------------------------------

func test_thirty_six_units_turn_two_point_one_six_degrees() -> void:
	# Act
	var change: Vector2 = _change(_mouse(36.0, 0.0), FRAME_60)
	# Assert
	assert_almost_eq(change.x, 2.16, 0.001)


func test_six_thousand_units_in_one_frame_turn_a_whole_circle() -> void:
	# Act: applied whole, in the frame it arrives, whatever the frame's length.
	var change: Vector2 = _change(_mouse(6000.0, 0.0), 2.0)
	var after: Vector2 = _step(45.0, 0.0, _mouse(6000.0, 0.0))
	# Assert
	assert_almost_eq(change.x, 360.0, ANGLE_TOLERANCE)
	assert_almost_eq(after.x, 45.0, ANGLE_TOLERANCE)


func test_the_same_six_hundred_units_in_one_frame_or_ten_turn_the_same() -> void:
	# Act
	var once: Vector2 = _step(0.0, 0.0, _mouse(600.0, 0.0))
	var yaw: float = 0.0
	for frame: int in 10:
		yaw = _step(yaw, 0.0, _mouse(60.0, 0.0), 0.001 * float(frame + 1)).x
	# Assert
	assert_almost_eq(once.x, 324.0, ANGLE_TOLERANCE)
	assert_almost_eq(yaw, once.x, 0.001)
