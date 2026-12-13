## Party movement story 003 (GDD rules 4, 6, 7; formulas 3 and 4; AC-05, AC-06, AC-08, AC-09,
## AC-31, AC-44): the walk's target speed with its floor, the ground factor as the lowest that
## applies, and the flat velocity eased toward the target without passing it. `move` is
## screen-shaped: forwards is y negative.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
## Speeds to within 0.05 m/s, distances to 0.02 m (QA test cases).
const SPEED_TOLERANCE: float = 0.05
const DISTANCE_TOLERANCE: float = 0.02
const FRAME_60: float = 1.0 / 60.0
const WALK: float = 5.0
const FORWARD: Vector2 = Vector2(0.0, -1.0)
const BACK: Vector2 = Vector2(0.0, 1.0)
const RIGHT: Vector2 = Vector2(1.0, 0.0)


func _target(move: Vector2, walk: float = WALK, careful: bool = false, ground: float = 1.0,
		knobs: MovementKnobs = null) -> float:
	var used: MovementKnobs = Fixtures.knobs() if knobs == null else knobs
	return MovementFormulas.target_speed(walk, move, careful, ground, used)


func _ease(velocity: Vector3, move: Vector2, dt: float, careful: bool = false) -> Vector3:
	var knobs: MovementKnobs = Fixtures.knobs()
	var target: Vector3 = MovementFormulas.target_velocity(WALK, move, 0.0, careful, 1.0, knobs)
	return MovementFormulas.ease_velocity(velocity, target, move.length() > 0.0, false, WALK, dt, knobs)


# ---- AC-05 ------------------------------------------------------------------------------------

func test_walking_forwards_follows_the_turn_with_no_upward_part() -> void:
	# Arrange: the view tilted 60 deg up does not enter; only the yaw (30 deg left) does.
	var knobs: MovementKnobs = Fixtures.knobs()
	var yaw: float = deg_to_rad(30.0)
	var velocity: Vector3 = Vector3.ZERO
	# Act
	for step: int in 30:
		var target: Vector3 = MovementFormulas.target_velocity(WALK, FORWARD, yaw, false, 1.0, knobs)
		velocity = MovementFormulas.ease_velocity(velocity, target, true, false, WALK, FRAME_60, knobs)
	# Assert
	var along: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
	assert_almost_eq(velocity.length(), 5.0, SPEED_TOLERANCE)
	assert_almost_eq(velocity.y, 0.0, 0.0000001)
	assert_almost_eq(velocity.normalized().dot(along), 1.0, 0.0001)


# ---- AC-06 ------------------------------------------------------------------------------------

func test_the_target_speed_by_direction_with_no_modifiers() -> void:
	assert_almost_eq(_target(FORWARD), 5.0, SPEED_TOLERANCE)
	assert_almost_eq(_target(RIGHT), 5.0, SPEED_TOLERANCE)
	assert_almost_eq(_target(BACK), 3.75, SPEED_TOLERANCE)
	assert_almost_eq(_target(Vector2(1.0, 1.0).normalized()), 4.12, SPEED_TOLERANCE)
	assert_eq(_target(Vector2.ZERO), 0.0)


func test_the_floor_lifts_the_slowest_walk_to_point_three() -> void:
	# Arrange: the stat at 1.5, straight back, walk_slowly, pressing through in shallow water.
	var ground: float = MovementFormulas.ground_factor(true, true, Fixtures.knobs())
	# Act
	var speed: float = _target(BACK, 1.5, true, ground)
	# Assert: 1.5 x 0.75 x 0.4 x 0.35 = 0.16, lifted to 0.3.
	assert_almost_eq(speed, 0.3, 0.0001)


# ---- AC-44, AC-31 -----------------------------------------------------------------------------

func test_the_floor_at_the_lowest_factors_scales_with_the_stick() -> void:
	# Arrange
	var knobs: MovementKnobs = Fixtures.knobs({"speed_floor": 0.3, "back_factor": 0.5,
			"careful_factor": 0.2, "shove_factor": 0.2})
	var ground: float = MovementFormulas.ground_factor(false, true, knobs)
	# Act
	var full: float = _target(BACK, 1.5, true, ground, knobs)
	var half: float = _target(BACK * 0.5, 1.5, true, ground, knobs)
	var tenth: float = _target(BACK * 0.1, 1.5, true, ground, knobs)
	# Assert: 0.03 lifted to 0.3; the stick scales the floor down.
	assert_almost_eq(full, 0.3, 0.0001)
	assert_almost_eq(half, 0.15, 0.0001)
	assert_almost_eq(tenth, 0.03, 0.0001)
	assert_almost_eq(_target(FORWARD), 5.0, SPEED_TOLERANCE)


func test_wading_and_pressing_through_take_the_lowest_factor_not_the_product() -> void:
	# Arrange
	var knobs: MovementKnobs = Fixtures.knobs()
	# Act
	var both: float = _target(FORWARD, WALK, false, MovementFormulas.ground_factor(true, true, knobs))
	# Assert: 5.0 x 0.35 = 1.75, not 5.0 x 0.35 x 0.6 = 1.05.
	assert_almost_eq(both, 1.75, SPEED_TOLERANCE)
	assert_almost_eq(MovementFormulas.ground_factor(true, false, knobs), 0.6, 0.0001)
	assert_almost_eq(MovementFormulas.ground_factor(false, false, knobs), 1.0, 0.0001)
	assert_almost_eq(_target(FORWARD, WALK, true, 0.6), 1.2, SPEED_TOLERANCE)


# ---- AC-08 ------------------------------------------------------------------------------------

func test_starting_takes_eight_steps_and_stopping_five_within_a_quarter_metre() -> void:
	# Arrange
	var velocity: Vector3 = Vector3.ZERO
	var first_full: int = -1
	var speeds: Array[float] = []
	# Act: press fully forwards
	for step: int in 12:
		velocity = _ease(velocity, FORWARD, FRAME_60)
		speeds.append(velocity.length())
		if first_full < 0 and velocity.length() >= 5.0 - 0.0001:
			first_full = step + 1
	# Act: let go
	var stood: int = -1
	var travelled: float = 0.0
	for step: int in 10:
		velocity = _ease(velocity, Vector2.ZERO, FRAME_60)
		travelled += velocity.length() * FRAME_60
		if stood < 0 and velocity.length() == 0.0:
			stood = step + 1
	# Assert
	assert_almost_eq(speeds[0], 0.69, SPEED_TOLERANCE)
	assert_eq(first_full, 8)
	assert_true(stood >= 1 and stood <= 5, "stood on step %d" % stood)
	assert_le(travelled, 0.25 + DISTANCE_TOLERANCE)


func test_turning_about_from_full_speed_reaches_full_speed_back_within_point_two_two() -> void:
	# Arrange
	var velocity: Vector3 = Vector3(0.0, 0.0, -5.0)
	var elapsed: float = 0.0
	# Act
	while elapsed < 0.5 and not velocity.is_equal_approx(Vector3(0.0, 0.0, 3.75)):
		velocity = _ease(velocity, BACK, FRAME_60)
		elapsed += FRAME_60
	# Assert
	assert_true(velocity.is_equal_approx(Vector3(0.0, 0.0, 3.75)), str(velocity))
	assert_le(elapsed, 0.22)


func test_one_long_step_lands_on_the_target_and_never_passes_it() -> void:
	# Act: 0.10 s at 41.7 m/s each second would add 4.17, and 0.5 s would add 20.8.
	var short: Vector3 = _ease(Vector3.ZERO, FORWARD, 0.10)
	var long: Vector3 = _ease(Vector3.ZERO, FORWARD, 0.5)
	var reversed: Vector3 = _ease(Vector3(0.0, 0.0, -5.0), BACK, 0.5)
	# Assert
	assert_almost_eq(short.length(), 4.17, SPEED_TOLERANCE)
	assert_true(long.is_equal_approx(Vector3(0.0, 0.0, -5.0)), str(long))
	assert_true(reversed.is_equal_approx(Vector3(0.0, 0.0, 3.75)), str(reversed))


func test_a_step_of_zero_changes_nothing() -> void:
	# Act
	var velocity: Vector3 = _ease(Vector3(1.0, 0.0, -2.0), FORWARD, 0.0)
	# Assert
	assert_eq(velocity, Vector3(1.0, 0.0, -2.0))


func test_in_the_air_the_rate_is_cut_by_air_control() -> void:
	# Arrange
	var knobs: MovementKnobs = Fixtures.knobs()
	var target: Vector3 = MovementFormulas.target_velocity(WALK, FORWARD, 0.0, false, 1.0, knobs)
	# Act
	var velocity: Vector3 = MovementFormulas.ease_velocity(Vector3.ZERO, target, true, true, WALK, FRAME_60, knobs)
	# Assert: 0.69 x 0.3
	assert_almost_eq(velocity.length(), 0.208, 0.005)


# ---- AC-09 ------------------------------------------------------------------------------------

func test_walking_slowly_is_two_and_one_with_half_a_stick_and_full_again_within_accel_time() -> void:
	# Arrange
	var velocity: Vector3 = Vector3.ZERO
	# Act
	for step: int in 30:
		velocity = _ease(velocity, FORWARD, FRAME_60, true)
	var slow: float = velocity.length()
	var half: float = _target(FORWARD * 0.5, WALK, true)
	var elapsed: float = 0.0
	while elapsed < 1.0 and velocity.length() < 5.0 - 0.0001:
		velocity = _ease(velocity, FORWARD, FRAME_60, false)
		elapsed += FRAME_60
	# Assert
	assert_almost_eq(slow, 2.0, SPEED_TOLERANCE)
	assert_almost_eq(half, 1.0, SPEED_TOLERANCE)
	assert_le(elapsed, 0.12 + 0.0001)
