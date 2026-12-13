## Party movement story 011 (GDD rule 17; TR-movement-012): safe ground's ring. A placing sets safe
## ground and its facing at once and the count to 0; each step ending On ground adds its length to
## the count and keeps the feet and facing; while the count is at least `safe_ground_time` safe
## ground is the point the feet were `safe_ground_time` earlier, with that facing; a break (any
## other state, or a `cannot_stand` kind) sets the count to 0 and leaves safe ground where it was.
## The ring is made once, sized from `safe_ground_time` and the shortest step, and never grows.
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
## One step at 60, 30 and 144 steps a second, s.
const DT: float = 1.0 / 60.0
const DT_30: float = 1.0 / 30.0
const DT_144: float = 1.0 / 144.0
## A walk's speed, m/s (the stat's starting figure).
const SPEED: float = 5.0
## Where the walks start, and their facing.
const START: Vector3 = Vector3(1.0, 0.0, 2.0)
const FACING: float = 0.5
## The story's tolerance for two step rates, m (QA test cases), and the arithmetic's own.
const RATE_TOLERANCE: float = 0.1
const EXACT: float = 0.0005
const ANGLE: float = 0.0001
## The starting knobs this suite reads (movement_tuning.json).
const SAFE_GROUND_TIME: float = 1.0
const MAX_SLOPE_DEG: float = 40.0


func _ring() -> SafeGround:
	var knobs: MovementKnobs = Fixtures.knobs()
	return SafeGround.new(knobs.safe_ground_time, knobs.body.max_slope_deg)


# Where a straight walk from START along -Z at SPEED is after `time` seconds.
func _walked(time: float) -> Vector3:
	return START + Vector3.FORWARD * SPEED * time


# Walks `ring` straight on from `time` for `seconds` in steps of `dt`; answers the time reached.
func _walk(ring: SafeGround, time: float, seconds: float, dt: float) -> float:
	var steps: int = roundi(seconds / dt)
	var now: float = time
	for index: int in steps:
		now += dt
		ring.stand(_walked(now), FACING, dt)
	return now


# ---- rule 17: placing ---------------------------------------------------------------------------

func test_a_placing_sets_safe_ground_and_its_facing_at_once() -> void:
	# Arrange
	var ring: SafeGround = _ring()
	# Act
	ring.place(START, FACING + TAU)
	# Assert
	assert_true(ring.feet().is_equal_approx(START), "safe ground is the placed point")
	assert_almost_eq(ring.facing(), FACING, ANGLE, "with the placed facing, wrapped")
	assert_almost_eq(ring.count(), 0.0, EXACT, "the count is 0")


# ---- rule 17: the count -------------------------------------------------------------------------

func test_ground_stood_under_safe_ground_time_leaves_safe_ground_where_it_was() -> void:
	# Arrange
	var ring: SafeGround = _ring()
	var placed: Vector3 = Vector3(-3.0, 1.0, 0.0)
	ring.place(placed, 0.0)
	ring.break_stretch()
	# Act: a new stretch, its first step kept at count 0, then 59 more of 1/60 s
	ring.stand(_walked(0.0), FACING, DT)
	var now: float = _walk(ring, 0.0, 59.0 * DT, DT)
	# Assert
	assert_true(now < SAFE_GROUND_TIME, "under safe_ground_time")
	assert_true(ring.feet().is_equal_approx(placed), "safe ground not moved, got %s" % ring.feet())


func test_ground_stood_exactly_safe_ground_time_makes_its_first_point_safe() -> void:
	# Arrange
	var ring: SafeGround = _ring()
	ring.place(Vector3(-3.0, 1.0, 0.0), 0.0)
	ring.break_stretch()
	ring.stand(_walked(0.0), FACING, DT)
	_walk(ring, 0.0, 59.0 * DT, DT)
	# Act: the 60th step of 1/60 s brings the count to exactly safe_ground_time
	_walk(ring, 59.0 * DT, DT, DT)
	# Assert
	assert_true(ring.feet().distance_to(_walked(0.0)) < EXACT,
			"safe ground is the stretch's first point, got %s" % ring.feet())
	assert_almost_eq(ring.facing(), FACING, ANGLE, "with its facing")


func test_safe_ground_trails_safe_ground_time_behind_a_straight_walk() -> void:
	# Arrange
	var ring: SafeGround = _ring()
	ring.place(START, FACING)
	# Act
	var now: float = _walk(ring, 0.0, 8.0, DT)
	# Assert
	var expected: Vector3 = _walked(now - SAFE_GROUND_TIME)
	assert_true(ring.feet().distance_to(expected) < EXACT,
			"5.0 m back, got %s want %s" % [ring.feet(), expected])


func test_a_break_sets_the_count_to_0_so_a_ledge_crossed_in_half_a_second_is_not_safe() -> void:
	# Arrange: 2 s on the floor makes a floor point safe
	var ring: SafeGround = _ring()
	ring.place(START, FACING)
	var now: float = _walk(ring, 0.0, 2.0, DT)
	var floor_point: Vector3 = ring.feet()
	# Act: in the air, then 0.5 s across a ledge 1 m down, then in the air again
	ring.break_stretch()
	var ledge: Vector3 = _walked(now) + Vector3.DOWN
	for index: int in 30:
		ring.stand(ledge + Vector3.FORWARD * SPEED * DT * float(index), FACING, DT)
	ring.break_stretch()
	# Assert
	assert_true(ring.feet().is_equal_approx(floor_point), "safe ground stays on the floor")
	assert_almost_eq(ring.count(), 0.0, EXACT, "the count is 0 after the break")


# ---- QA test cases: step rates, risers, tiny steps, facing --------------------------------------

func test_a_step_length_change_mid_walk_at_30_and_144_gives_the_same_safe_point() -> void:
	# Arrange
	var steady: SafeGround = _ring()
	var slow_then_fast: SafeGround = _ring()
	var fast_then_slow: SafeGround = _ring()
	steady.place(START, FACING)
	slow_then_fast.place(START, FACING)
	fast_then_slow.place(START, FACING)
	# Act
	_walk(steady, 0.0, 8.0, DT)
	_walk(slow_then_fast, _walk(slow_then_fast, 0.0, 4.0, DT_30), 4.0, DT_144)
	_walk(fast_then_slow, _walk(fast_then_slow, 0.0, 7.5, DT_144), 0.5, DT_30)
	# Assert
	assert_le(slow_then_fast.feet().distance_to(steady.feet()), RATE_TOLERANCE,
			"30 then 144: %s, 60: %s" % [slow_then_fast.feet(), steady.feet()])
	assert_le(fast_then_slow.feet().distance_to(steady.feet()), RATE_TOLERANCE,
			"144 then 30: %s, 60: %s" % [fast_then_slow.feet(), steady.feet()])


func test_a_riser_between_two_kept_points_gives_one_of_them_never_a_point_in_the_air() -> void:
	# Arrange: kept every 0.3 s, a 0.3 m riser between the second and third points
	var ring: SafeGround = _ring()
	var low: Vector3 = Vector3(0.0, 0.0, -0.15)
	var high: Vector3 = Vector3(0.0, 0.3, -0.3)
	ring.place(Vector3.ZERO, FACING)
	ring.stand(low, FACING, 0.3)
	ring.stand(high, FACING, 0.3)
	ring.stand(Vector3(0.0, 0.3, -0.45), FACING, 0.3)
	ring.stand(Vector3(0.0, 0.3, -0.6), FACING, 0.3)
	# Act: the count is 1.5 s, safe ground 0.5 s in, between `low` (0.3 s) and `high` (0.6 s)
	ring.stand(Vector3(0.0, 0.3, -0.75), FACING, 0.3)
	# Assert
	assert_true(ring.feet().is_equal_approx(high), "the nearer kept point, got %s" % ring.feet())


func test_steps_far_shorter_than_the_shortest_step_never_overflow_the_ring() -> void:
	# Arrange
	var ring: SafeGround = _ring()
	var capacity: int = ring.capacity()
	ring.place(START, FACING)
	var most: int = 0
	# Act: 3 s of 1 ms steps
	var now: float = 0.0
	for index: int in 3000:
		now += 0.001
		ring.stand(_walked(now), FACING, 0.001)
		most = maxi(most, ring.kept())
	# Assert
	assert_le(float(most), float(capacity), "never more kept than the ring holds")
	assert_eq(ring.capacity(), capacity, "the ring never grows")
	assert_le(ring.feet().distance_to(_walked(now - SAFE_GROUND_TIME)), SPEED * SafeGround.SHORTEST_STEP,
			"within one shortest step's walk, got %s" % ring.feet())


func test_the_facing_is_kept_the_short_way_across_0() -> void:
	# Arrange: turning steadily left from 6.0 rad through 0 while walking
	var ring: SafeGround = _ring()
	var turn_rate: float = 0.6
	ring.place(START, 6.0)
	# Act
	var now: float = 0.0
	for index: int in 90:
		now += DT
		ring.stand(_walked(now), MovementFormulas.wrap_yaw(6.0 + turn_rate * now), DT)
	# Assert
	var expected: float = MovementFormulas.wrap_yaw(6.0 + turn_rate * (now - SAFE_GROUND_TIME))
	assert_almost_eq(ring.facing(), expected, 0.001, "the facing then")
	assert_true(ring.facing() >= 0.0 and ring.facing() < TAU, "in [0, 2 pi)")
