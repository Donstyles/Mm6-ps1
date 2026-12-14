## Place-pipeline story 085 (lead rulings 6 and 7): the walker's stop rule (ADR-0010 amendment of
## 2026-12-14, seventh). Jolt's `cast_motion` leaves out a body the shape overlaps or touches at its
## start, and a baked chunk is one body holding a wall and its floor; a walker that ends a lift or
## a wall slide at a cast's exact safe fraction leaves the body touching, and its next cast passes
## the whole chunk. `FakeWorldQuery` holds that rule (`body`, `start_touch`), and every test here
## sets its `skin` to 0 (it stops at the exact contact, as Jolt does) and `start_touch` to 1e-6,
## unless it says otherwise. Every lift or wall stop must end one walker `skin` clear.
extends "res://tests/support/test_case.gd"

## The walker's `skin` (`world_collision_knobs.json`'s shipped value, read by `WalkerBodies`).
const SKIN: float = 0.001
## A start this near a face counts as touching it (the fake's `start_touch`).
const START_TOUCH: float = 0.000001
## Positions after a stop are compared to this, m.
const TOLERANCE: float = 0.000001
## The wall plane x = 2, facing -x; one body with the floor.
const WALL: Plane = Plane(Vector3(-1, 0, 0), -2.0)
## Where the feet's x would be with the body touching that wall.
const WALL_LINE: float = 2.0 - WalkerBodies.RADIUS
## The four step lengths a slide is run at, s.
const STEP_LENGTHS: Array[float] = [1.0 / 30.0, 1.0 / 60.0, 1.0 / 120.0, 1.0 / 240.0]
## The slide's speed, m/s, and how long it runs, s.
const SPEED: float = 5.0
const RUN_TIME: float = 1.0
## How far past the wall face the case 4 test scripts every hit's rest point, m (the rampart's
## readings were 2.7 to 9 mm).
const FAR_REST_POINT: float = 0.003
## The one body every chunk shape here belongs to.
const CHUNK: StringName = &"chunk"

var _world: FakeWorldQuery
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_fresh()


# A fresh fake (skin 0, start_touch 1e-6) with the floor in the chunk body, and a fresh walker.
func _fresh() -> void:
	_world = FakeWorldQuery.new()
	_world.skin = 0.0
	_world.start_touch = START_TOUCH
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone", 1, AABB(), CHUNK)
	_walker = WalkerBodies.walker(_world)
	_events.clear()


# --- (a) A wall and its floor in one body, slid along at 45 degrees --------------------------

func test_a_wall_and_its_floor_in_one_body_slid_along_at_45_degrees_are_never_walked_into() -> void:
	var velocity: Vector3 = Vector3(1.0, 0.0, -1.0).normalized() * SPEED
	for dt: float in STEP_LENGTHS:
		_fresh()
		_world.add_plane(WALL, &"", 1, AABB(), CHUNK)
		var state: WalkerState = WalkerBodies.on_ground(Vector3(1.0, 0.0, 0.0))
		var most_x: float = -INF
		var stuck: int = 0
		var steps: int = roundi(RUN_TIME / dt)
		for index: int in steps:
			_events.clear()
			_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)
			most_x = maxf(most_x, state.feet.x)
			stuck += _stuck_events()

		assert_le(most_x, WALL_LINE,
				"at %.5f s a step: x never passes the wall less the radius, most %f" % [dt, most_x])
		assert_almost_eq(state.feet.z, velocity.z * RUN_TIME, 0.001,
				"at %.5f s a step: the along-wall motion is kept, got z %f" % [dt, state.feet.z])
		assert_eq(stuck, 0, "at %.5f s a step: no STUCK event" % dt)


# --- (a2) A rest point off the stopping contact (world queries story 036, case 4) -------------

## The gate court's rampart (place-pipeline story 087): the cast stopped at a crease the body
## touched, but the rest info named a point on a quad's inner diagonal mm off the cylinder, so the
## stop rule read a gap of a skin or more, set nothing back and left the body touching; the next
## cast passed the chunk. Here every hit's rest point is scripted 3 mm deeper than the wall face.
func test_a_45_degree_slide_whose_rest_point_reads_3_mm_off_the_wall_never_walks_into_it() -> void:
	var velocity: Vector3 = Vector3(1.0, 0.0, -1.0).normalized() * SPEED
	for dt: float in STEP_LENGTHS:
		_fresh()
		_world.add_plane(WALL, &"", 1, AABB(), CHUNK)
		_world.add_far_rest_point(AABB(Vector3(-10.0, -10.0, -10.0), Vector3(20.0, 20.0, 20.0)),
				Vector3(FAR_REST_POINT, 0.0, 0.0))
		var state: WalkerState = WalkerBodies.on_ground(Vector3(1.0, 0.0, 0.0))
		var most_x: float = -INF
		var stuck: int = 0
		var steps: int = roundi(RUN_TIME / dt)
		for index: int in steps:
			_events.clear()
			_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)
			most_x = maxf(most_x, state.feet.x)
			stuck += _stuck_events()

		assert_le(most_x, WALL_LINE - SKIN + TOLERANCE,
				"at %.5f s a step: x stays a skin off the wall, most %f" % [dt, most_x])
		assert_almost_eq(state.feet.z, velocity.z * RUN_TIME, 0.001,
				"at %.5f s a step: the along-wall motion is kept, got z %f" % [dt, state.feet.z])
		assert_eq(stuck, 0, "at %.5f s a step: no STUCK event" % dt)


# --- (b) A blocked lift ends a skin under what blocked it -------------------------------------

func test_a_blocked_lift_is_its_fraction_of_step_height_less_a_skin() -> void:
	# The up cast starts at y = skin with its top at skin + height; the roof is 0.2 m above that,
	# so the cast's safe fraction is 0.5.
	var roof_low: float = SKIN + WalkerBodies.HEIGHT + 0.2
	_world.add_box(AABB(Vector3(-5.0, roof_low, -5.0), Vector3(10.0, 1.0, 10.0)), &"", 1, CHUNK)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1.0, 0.0, 0.0), 0.05, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(_world.sweep_fractions[0], 0.5, TOLERANCE, "set-up: the up cast's fraction")
	assert_almost_eq(_lift_of_first_piece(), 0.5 * WalkerBodies.STEP_HEIGHT - SKIN, TOLERANCE,
			"the lift is fraction x step_height - skin")


func test_a_clear_lift_is_the_whole_step_height() -> void:
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1.0, 0.0, 0.0), 0.05, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(_lift_of_first_piece(), WalkerBodies.STEP_HEIGHT, TOLERANCE,
			"a clear up cast lifts by step_height")


func test_a_lift_blocked_within_a_skin_is_not_below_zero() -> void:
	var roof_low: float = SKIN + WalkerBodies.HEIGHT + 0.0005
	_world.add_box(AABB(Vector3(-5.0, roof_low, -5.0), Vector3(10.0, 1.0, 10.0)), &"", 1, CHUNK)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1.0, 0.0, 0.0), 0.05, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(_lift_of_first_piece(), 0.0, TOLERANCE, "the lift is floored at 0")


# --- (c) A 30 degree wall contact: a skin off the face, the along-wall distance exact ---------

func test_after_a_30_degree_wall_contact_the_feet_are_a_skin_off_the_face_with_the_whole_along_wall_part() -> void:
	_world.add_plane(WALL, &"", 1, AABB(), CHUNK)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(1.21, 0.0, 0.0))
	var velocity: Vector3 = Vector3(0.5, 0.0, -sqrt(3.0) / 2.0) * SPEED
	var dt: float = 0.2

	_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, WALL_LINE - SKIN, TOLERANCE,
			"a skin off the face along its normal, got x %f" % state.feet.x)
	assert_almost_eq(state.feet.z, velocity.z * dt, TOLERANCE,
			"z is the motion's along-wall part, got z %f" % state.feet.z)
	assert_eq(_walker.pieces_undone_last_step, 0)
	assert_eq(_stuck_events(), 0, "no STUCK event")


# --- (d) A cast that starts within a skin of its face -------------------------------------------

func test_a_cast_starting_0_4_mm_off_the_face_is_set_out_to_a_skin_along_the_normal() -> void:
	_world.add_plane(WALL, &"", 1, AABB(), CHUNK)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(WALL_LINE - 0.0004, 0.0, 0.0))
	var velocity: Vector3 = Vector3(0.5, 0.0, -sqrt(3.0) / 2.0) * SPEED
	var dt: float = 0.02

	_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)

	assert_eq(_world.up_sweeps(), 1, "set-up: one piece")
	assert_almost_eq(state.feet.x, WALL_LINE - SKIN, TOLERANCE,
			"set out to a skin along the normal, got x %f" % state.feet.x)
	assert_almost_eq(state.feet.z, velocity.z * dt, TOLERANCE,
			"the along-wall part is kept, got z %f" % state.feet.z)


# --- (e) An inner corner and a gap narrower than the body, each in one body -------------------

func test_a_45_degree_inner_corner_in_one_body_is_never_passed_and_no_step_ends_overlapping() -> void:
	# The wall x = 2 and a wall at 45 degrees to it meeting at (2, -1): the wedge x < 2, x + z > 1.
	var slant_normal: Vector3 = Vector3(1.0, 0.0, 1.0).normalized()
	var slant: Plane = Plane(slant_normal, slant_normal.dot(Vector3(2.0, 0.0, -1.0)))
	var velocity: Vector3 = Vector3(2.0, 0.0, -3.0).normalized() * SPEED
	for dt: float in STEP_LENGTHS:
		_fresh()
		_world.add_plane(WALL, &"", 1, AABB(), CHUNK)
		_world.add_plane(slant, &"", 1, AABB(), CHUNK)
		var state: WalkerState = WalkerBodies.on_ground(Vector3(1.0, 0.0, 1.5))
		var nearest: float = INF
		var overlapping: int = 0
		var stuck: int = 0
		for index: int in roundi(RUN_TIME / dt):
			_events.clear()
			_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)
			nearest = minf(nearest, minf(WALL.distance_to(state.feet), slant.distance_to(state.feet)))
			overlapping += 1 if _overlaps_at(state.feet) else 0
			stuck += _stuck_events()

		assert_ge(nearest, WalkerBodies.RADIUS,
				"at %.5f s a step: neither wall is passed, nearest %f" % [dt, nearest])
		assert_eq(overlapping, 0, "at %.5f s a step: no step ends overlapping" % dt)
		assert_eq(stuck, 0, "at %.5f s a step: no STUCK event" % dt)


func test_a_gap_of_0_79_m_between_two_boxes_in_one_body_is_never_passed_and_no_step_ends_overlapping() -> void:
	# Boxes x -3 to 0 and x 0.79 to 3.79, z -3 to 0; the body is 0.8 m across.
	var gap_start: float = 0.79
	for velocity: Vector3 in [Vector3(0.0, 0.0, -SPEED), Vector3(0.6, 0.0, -SPEED)]:
		for dt: float in STEP_LENGTHS:
			_fresh()
			_world.add_box(AABB(Vector3(-3.0, 0.0, -3.0), Vector3(3.0, 2.0, 3.0)), &"", 1, CHUNK)
			_world.add_box(AABB(Vector3(gap_start, 0.0, -3.0), Vector3(3.0, 2.0, 3.0)), &"", 1, CHUNK)
			var state: WalkerState = WalkerBodies.on_ground(Vector3(gap_start / 2.0, 0.0, 1.0))
			var least_z: float = INF
			var overlapping: int = 0
			var stuck: int = 0
			for index: int in roundi(RUN_TIME / dt):
				_events.clear()
				_walker.step(state, velocity, dt, WorldQuery.MASK_BODY, _events)
				least_z = minf(least_z, state.feet.z)
				overlapping += 1 if _overlaps_at(state.feet) else 0
				stuck += _stuck_events()

			var run: String = "%s at %.5f s a step" % [velocity, dt]
			assert_true(least_z > 0.0, "%s: the gap is never entered, least z %f" % [run, least_z])
			assert_eq(overlapping, 0, "%s: no step ends overlapping" % run)
			assert_eq(stuck, 0, "%s: no STUCK event" % run)


# The first piece's lift: its lifted sweep starts at the feet plus skin plus the lift.
func _lift_of_first_piece() -> float:
	for index: int in _world.sweep_motions.size():
		var motion: Vector3 = _world.sweep_motions[index]
		if motion.x != 0.0 or motion.z != 0.0:
			return _world.sweep_starts[index].y - SKIN
	return -1.0


func _overlaps_at(feet: Vector3) -> bool:
	var parts: Array[StringName] = []
	return _world.overlap(feet + Vector3.UP * SKIN, WalkerBodies.RADIUS, WalkerBodies.HEIGHT,
			WorldQuery.MASK_BODY, parts)


func _stuck_events() -> int:
	var count: int = 0
	for event: WalkEvent in _events:
		if event.kind == WalkEvent.Kind.STUCK:
			count += 1
	return count
