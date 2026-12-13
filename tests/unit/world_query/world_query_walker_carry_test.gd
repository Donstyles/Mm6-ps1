## World queries story 021: motion cut by `pieces_max` (the party's 20) or by a creature's ray cap
## (`probe_rays_max`, 12 ground rays a step, gap rays counted; `BodyKnobs.pieces_max` 0) is carried
## in `WalkerState.carry_over` into the next step's motion, so a move is delayed, never shortened
## (ADR-0010 Decisions 3 and 9, P13; Validation 10). A blocked rest and leaving the ground clear it.
extends "res://tests/support/test_case.gd"

## Positions are compared to a tenth of a millimetre (the story's tolerance).
const TOLERANCE: float = 0.0001
## The party's run plus push (Decision 3's 17 m/s), m/s.
const RUN_AND_PUSH: float = 17.0
## A creature's lunge (P13): 2.5 m over 0.2 s.
const LUNGE_DISTANCE: float = 2.5
const LUNGE_TIME: float = 0.2
## Seconds every lunge run lasts, long enough for any carried rest to be done.
const RUN_TIME: float = 1.0
## The step lengths P13 compares.
const STEP_LENGTHS: Array[float] = [1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]
## P1's stair: 0.4 m risers on 0.6 m treads from x 0.5.
const STAIR_FOOT: float = 0.5
const TREAD: float = 0.6
const RISER: float = 0.4
const RISERS: int = 6

var _world: FakeWorldQuery
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_events.clear()


func test_a_3_4_m_party_step_moves_2_m_and_carries_1_4_m() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	walker.step(state, Vector3(RUN_AND_PUSH, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, 2.0, TOLERANCE, "20 pieces of 0.1 m are walked")
	assert_true(state.carry_over.distance_to(Vector3(1.4, 0, 0)) <= TOLERANCE,
			"the cut 1.4 m is carried along the move, got %s" % state.carry_over)
	assert_eq(_world.grounds, WalkerBodies.PIECES_MAX, "the walk stops at pieces_max pieces")


func test_the_carried_rest_is_walked_on_a_still_next_step_and_cleared() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	walker.step(state, Vector3(RUN_AND_PUSH, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)
	_world.clear_log()

	walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_true(state.feet.distance_to(Vector3(3.4, 0, 0)) <= TOLERANCE,
			"the feet move the carried 1.4 m, got %s" % state.feet)
	assert_eq(state.carry_over, Vector3.ZERO, "nothing is left to carry")
	assert_eq(_world.grounds, 14, "the 1.4 m rest is 14 pieces")


func test_the_same_3_4_m_in_0_1_s_steps_carries_nothing_and_ends_at_the_same_place() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var long: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	walker.step(long, Vector3(RUN_AND_PUSH, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)
	walker.step(long, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)
	var short: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	for index: int in 2:
		walker.step(short, Vector3(RUN_AND_PUSH, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
		assert_eq(short.carry_over, Vector3.ZERO, "17 pieces a step are under the cap (step %d)" % index)

	assert_true(short.feet.distance_to(long.feet) <= TOLERANCE,
			"the end is the same at both step lengths: %s and %s" % [short.feet, long.feet])


func test_a_step_of_exactly_20_pieces_carries_nothing() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	walker.step(state, Vector3(20, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, 2.0, TOLERANCE)
	assert_true(state.carry_over.length() <= TOLERANCE,
			"a 2.0 m step is exactly 20 pieces, nothing cut, got %s" % state.carry_over)
	assert_eq(_world.grounds, WalkerBodies.PIECES_MAX)


func test_a_creature_lunge_on_a_floor_ends_at_the_same_place_at_every_step_length() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")

	var ends: Array[Vector3] = []
	for dt: float in STEP_LENGTHS:
		ends.append(_lunge(dt)["feet"])

	for index: int in ends.size():
		assert_true(ends[index].distance_to(Vector3(LUNGE_DISTANCE, 0, 0)) <= TOLERANCE,
				"at %.4f s steps the lunge ends at (2.5, 0, 0), got %s" % [STEP_LENGTHS[index], ends[index]])


func test_a_creature_lunge_up_stairs_ends_at_the_same_place_at_every_step_length() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_stairs()

	var ends: Array[Vector3] = []
	for dt: float in STEP_LENGTHS:
		ends.append(_lunge(dt)["feet"])

	for index: int in ends.size():
		assert_true(ends[index].distance_to(ends[0]) <= TOLERANCE,
				"at %.4f s steps the lunge ends where it does at 1/60 s: %s and %s"
				% [STEP_LENGTHS[index], ends[index], ends[0]])
	assert_true(ends[0].distance_to(Vector3(LUNGE_DISTANCE, RISER * 4.0, 0)) <= TOLERANCE,
			"the lunge ends 2.5 m on, on the fourth tread, got %s" % ends[0])


func test_a_creature_lunge_is_capped_in_2_frames_at_long_steps_and_done_late() -> void:
	for on_stairs: bool in [false, true]:
		_world = FakeWorldQuery.new()
		_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
		if on_stairs:
			_stairs()
		var where: String = "on the stairs" if on_stairs else "on the floor"

		var tenth: Dictionary = _lunge(0.1)
		var fifth: Dictionary = _lunge(0.2)
		var sixtieth: Dictionary = _lunge(1.0 / 60.0)
		var thirtieth: Dictionary = _lunge(1.0 / 30.0)

		assert_eq(tenth["capped"], 2, "capped in 2 frames at 0.1 s %s" % where)
		assert_eq(fifth["capped"], 2, "capped in 2 frames at 0.2 s %s" % where)
		assert_eq(sixtieth["capped"], 0, "never capped at 1/60 s %s" % where)
		assert_eq(thirtieth["capped"], 0, "never capped at 1/30 s %s" % where)
		assert_almost_eq(tenth["done"], 0.3, TOLERANCE, "done after 0.3 s in 0.1 s frames %s" % where)
		assert_almost_eq(fifth["done"], 0.6, TOLERANCE, "done after 0.6 s in 0.2 s frames %s" % where)


func test_no_creature_lunge_step_makes_more_than_12_ground_rays() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_stairs()
	var cap: int = WalkerBodies.collision().probe_rays_max

	for dt: float in STEP_LENGTHS:
		var run: Dictionary = _lunge(dt)
		assert_le(run["rays_most"], cap, "at most %d ground rays a step at %.4f s" % [cap, dt])
	assert_eq(_lunge(0.2)["rays_most"], cap, "a capped step uses the whole ray cap")


func test_a_creatures_gap_pieces_count_5_rays_each_and_the_rest_is_carried() -> void:
	# A slot 2 cm wide under the middle line all along the move: every middle ray misses and the
	# across pair finds the floor (the fake casts 4 rays; the walker counts the worst, 5).
	_world.add_box(AABB(Vector3(-5, -1, -5), Vector3(10, 1, 4.99)), &"stone")
	_world.add_box(AABB(Vector3(-5, -1, 0.01), Vector3(10, 1, 4.99)), &"stone")
	var walker: CylinderWalker = WalkerBodies.walker(_world, WalkerBodies.creature())
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	# 1.0 m: 10 pieces, under the 12-piece bound, so only the ray count cuts it.
	walker.step(state, Vector3(LUNGE_DISTANCE / LUNGE_TIME, 0, 0), 0.08, WorldQuery.MASK_BODY, _events)

	assert_eq(_world.grounds, 3, "12 rays at 5 a gap piece: 3 pieces are started")
	assert_le(_world.ground_rays, WalkerBodies.collision().probe_rays_max, "the fake's tally stays under the cap")
	assert_almost_eq(state.feet.x, 0.3, TOLERANCE, "three 0.1 m pieces are walked")
	assert_true(state.carry_over.distance_to(Vector3(0.7, 0, 0)) <= TOLERANCE,
			"the rest of the 1.0 m is carried, got %s" % state.carry_over)


func test_a_carried_rest_meeting_a_wall_stops_there_and_is_cleared() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_world.add_box(AABB(Vector3(2.9, 0, -3), Vector3(1, 3, 6)), &"stone")
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	walker.step(state, Vector3(RUN_AND_PUSH, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, 2.9 - WalkerBodies.RADIUS, 0.002, "the rest stops at the wall")
	assert_eq(state.carry_over, Vector3.ZERO, "a blocked rest is not carried again")
	var stopped: Vector3 = state.feet
	walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)
	assert_eq(state.feet, stopped, "a still step after the block does not move")


func test_leaving_the_ground_clears_the_carried_rest() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass", 1, AABB(Vector3(-5, -1, -5), Vector3(7.5, 2, 10)))
	var walker: CylinderWalker = WalkerBodies.walker(_world)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	walker.step(state, Vector3(RUN_AND_PUSH, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)
	assert_true(state.carry_over.length() > 1.0, "a rest is carried before the edge")

	walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(state.where, CylinderWalker.Where.IN_AIR, "the rest walks off the edge")
	assert_eq(state.carry_over, Vector3.ZERO, "leaving the ground clears the carried rest")


# P1's stair across the lunge, on the floor the caller added (or none).
func _stairs() -> void:
	for k: int in range(1, RISERS + 1):
		_world.add_box(AABB(Vector3(STAIR_FOOT + TREAD * (k - 1), 0, -3),
				Vector3(TREAD * float(RISERS - k + 1) + 4.0, RISER * k, 6)), &"stone")


# A creature's 2.5 m lunge over 0.2 s at step length `dt`, then still steps to `RUN_TIME`, from x 0
# on a fresh walker: its end feet, how many steps were cut ("capped"), the time at the end of the
# first step after the lunge with nothing carried ("done"), and the most ground rays one step cast.
func _lunge(dt: float) -> Dictionary:
	var walker: CylinderWalker = WalkerBodies.walker(_world, WalkerBodies.creature())
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	var lunge_steps: int = roundi(LUNGE_TIME / dt)
	var velocity: Vector3 = Vector3(LUNGE_DISTANCE / LUNGE_TIME, 0, 0)
	var capped: int = 0
	var done: float = -1.0
	var rays_most: int = 0
	for index: int in roundi(RUN_TIME / dt):
		var rays_before: int = _world.ground_rays
		walker.step(state, velocity if index < lunge_steps else Vector3.ZERO, dt,
				WorldQuery.MASK_BODY, _events)
		rays_most = maxi(rays_most, _world.ground_rays - rays_before)
		if state.carry_over.length_squared() > 0.0:
			capped += 1
		elif done < 0.0 and index >= lunge_steps - 1:
			done = float(index + 1) * dt
	return {"feet": state.feet, "capped": capped, "done": done, "rays_most": rays_most}
