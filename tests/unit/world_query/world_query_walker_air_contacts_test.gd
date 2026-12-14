## World queries story 020: contacts in the air (ADR-0010 Decisions 3 and 4; Validation 6 on the
## fake). A foot on a lip is carried outward at `slide_speed` until clear, then falls, its height
## counted from where the fall began; a wall in the air is first a step-up try (within
## `step_height`, with room, not `cannot_stand`); a creature's top (read from the registry) stops
## the feet, keeps the body In the air and carries it toward `last_ground`, STUCK when that carry
## is stopped over the creature; a step runs at most 4 walk or air rounds.
extends "res://tests/support/test_case.gd"

const TOLERANCE: float = 0.0001
## `slide_speed` as `WalkerBodies.party()` sets it.
const SLIDE_SPEED: float = 4.0
const DT: float = 1.0 / 60.0
const RADIUS: float = 0.4

var _world: FakeWorldQuery
var _registry: MoverRegistry
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()


func test_a_foot_on_a_lip_is_carried_clear_at_slide_speed_then_falls() -> void:
	_world.add_box(AABB(Vector3(-5, 0, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.05, 1.0, 0))
	var left_at: int = -1
	var carry_ended_at: int = -1
	var before: Vector3 = state.feet

	for index: int in 90:
		before = state.feet
		_walker.step(state, Vector3(1, 0, 0), DT, WorldQuery.MASK_BODY, _events)
		if left_at < 0 and _count(WalkEvent.Kind.LEFT_GROUND) == 1:
			left_at = index
			continue
		if left_at < 0 or carry_ended_at >= 0:
			continue
		if state.feet.y < 1.0 - TOLERANCE:
			carry_ended_at = index
			continue
		if state.feet.x < WalkerBodies.RADIUS:
			assert_almost_eq(state.feet.y, 1.0, TOLERANCE, "step %d: on the lip at y 1" % index)
			assert_almost_eq((state.feet.x - before.x) / DT, SLIDE_SPEED, 0.01, "step %d: carried at 4 m/s" % index)

	assert_true(left_at >= 0, "the body left the ground")
	assert_eq(_count(WalkEvent.Kind.LEFT_GROUND), 1, "LEFT_GROUND once")
	assert_true(carry_ended_at >= 0, "the carry ended and the fall began")
	assert_le((carry_ended_at - left_at) * DT, 0.1 + DT, "within 0.1 s of the middle passing the edge")
	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "it landed once")
	assert_almost_eq(_first(WalkEvent.Kind.LANDED).height, 1.0, 0.001, "from where the fall began")
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE)


func test_a_wall_in_the_air_within_step_height_is_stepped_up_onto() -> void:
	_world.add_box(AABB(Vector3(0.41, -1, -3), Vector3(2, 2.3, 6)), &"stone")
	var state: WalkerState = _in_air(Vector3(0, 1.0, 0))

	_walker.step(state, Vector3(3, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "the step-up try is a landing")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)
	assert_almost_eq(state.feet.y, 1.3, TOLERANCE, "on the box's top")
	assert_true(state.feet.x > 0.41, "over the box, x %f" % state.feet.x)


func test_a_wall_over_step_height_in_the_air_is_slid_down() -> void:
	_world.add_box(AABB(Vector3(0.41, -1, -3), Vector3(2, 2.5, 6)), &"stone")
	var state: WalkerState = _in_air(Vector3(0, 1.0, 0))

	_walker.step(state, Vector3(3, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LANDED), 0, "no step up 0.5 m")
	assert_eq(state.where, CylinderWalker.Where.IN_AIR)
	assert_le(state.feet.x, 0.011, "stopped at the face")
	assert_true(state.feet.y < 1.0, "and still falling")


func test_a_cannot_stand_top_in_the_air_is_not_stepped_up_onto() -> void:
	_world.add_box(AABB(Vector3(0.41, -1, -3), Vector3(2, 2.3, 6)), &"deep_water")
	var state: WalkerState = _in_air(Vector3(0, 1.0, 0))

	_walker.step(state, Vector3(3, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LANDED), 0)
	assert_eq(_count(WalkEvent.Kind.CANNOT_STAND), 0)
	assert_eq(state.where, CylinderWalker.Where.IN_AIR)
	assert_le(state.feet.x, 0.011)


func test_a_creatures_top_holds_the_feet_and_carries_the_body_off_toward_its_last_ground() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_registry.set_body(BearerId.for_creature(1), Vector3.ZERO, 0.5, 1.0)
	var state: WalkerState = _in_air(Vector3(0, 3.0, 0))
	state.last_ground = Vector3(2, 0, 0)
	var on_top_steps: int = 0
	var last_x: float = 0.0

	for index: int in 120:
		_walker.step(state, Vector3.ZERO, DT, WorldQuery.MASK_BODY, _events)
		if absf(state.feet.y - 1.0) <= TOLERANCE:
			on_top_steps += 1
			assert_eq(state.where, CylinderWalker.Where.IN_AIR, "step %d: In the air on the top" % index)
			assert_eq(_count(WalkEvent.Kind.LANDED), 0, "step %d: no LANDED on the top" % index)
			assert_ge(state.feet.x, last_x, "step %d: carried toward last_ground" % index)
			last_x = state.feet.x

	assert_true(on_top_steps > 0, "the feet stopped on the top at y 1.0")
	assert_eq(_count(WalkEvent.Kind.ON_CREATURE_TOP), 1, "ON_CREATURE_TOP once")
	assert_eq(_count(WalkEvent.Kind.STUCK), 0)
	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "it fell off and landed")
	assert_almost_eq(_first(WalkEvent.Kind.LANDED).height, 3.0, 0.001, "from where the fall began")
	assert_ge(state.feet.x, 0.9, "off the creature")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)


func test_a_carry_off_a_creature_stopped_by_a_wall_is_stuck() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(0.45, 1.0, -3), Vector3(1, 3, 6)), &"stone")
	_registry.set_body(BearerId.for_creature(1), Vector3.ZERO, 0.5, 1.0)
	var state: WalkerState = _in_air(Vector3(0, 3.0, 0))
	state.last_ground = Vector3(2, 0, 0)

	for index: int in 60:
		_walker.step(state, Vector3.ZERO, DT, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.ON_CREATURE_TOP), 1)
	assert_true(_count(WalkEvent.Kind.STUCK) >= 1, "the carry is stopped over the creature: STUCK")
	assert_eq(_count(WalkEvent.Kind.LANDED), 0)
	assert_almost_eq(state.feet.y, 1.0, TOLERANCE, "still on the top")


func test_a_stuck_from_a_stopped_creature_top_carry_is_marked_on_creature_top() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(0.45, 1.0, -3), Vector3(1, 3, 6)), &"stone")
	_registry.set_body(BearerId.for_creature(1), Vector3.ZERO, 0.5, 1.0)
	var state: WalkerState = _in_air(Vector3(0, 3.0, 0))
	state.last_ground = Vector3(2, 0, 0)

	for index: int in 60:
		_walker.step(state, Vector3.ZERO, DT, WorldQuery.MASK_BODY, _events)

	assert_true(_count(WalkEvent.Kind.STUCK) >= 1, "set-up: the carry is stopped over the creature")
	for event: WalkEvent in _events:
		if event.kind == WalkEvent.Kind.STUCK:
			assert_true(event.on_creature_top, "every STUCK here is the creature top's")
		else:
			assert_false(event.on_creature_top, "only a STUCK carries the flag, not %d" % event.kind)


func test_a_step_runs_at_most_four_rounds_and_ends_valid() -> void:
	_world = FlickeringGround.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_walker = WalkerBodies.walker(_world, null, _registry)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(9, 0, 0), 0.2, WorldQuery.MASK_BODY, _events)

	assert_eq(_walker.rounds_last_step, 4, "the walk and air rounds stop at 4")
	assert_true(_count(WalkEvent.Kind.LEFT_GROUND) >= 2, "set-up: the scene turns walk to air repeatedly")
	var parts: Array[StringName] = []
	assert_false(_world.overlap(state.feet, WalkerBodies.RADIUS, WalkerBodies.HEIGHT,
			WorldQuery.MASK_BODY, parts), "the body ends inside no shape")


## A floor whose middle-line ground is missing on every other `ground_at`: each walk piece over it
## leaves the ground and each air contact lands, so the step turns walk to air without end.
class FlickeringGround:
	extends FakeWorldQuery

	var _asks: int = 0

	func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
			along: Vector3, out: GroundHit) -> bool:
		_asks += 1
		var found: bool = super.ground_at(at, top, bottom, gap_radius, along, out)
		if _asks % 2 == 1:
			out.found = false
			return false
		return found


func test_a_1_2_m_gap_with_a_far_floor_0_08_m_lower_is_crossed() -> void:
	# Party movement story 006, lead ruling 1: the step-up try's forward cast reaches the middle
	# a radius past the contact, whatever the step's remaining motion.
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(1.2, -3, -3), Vector3(5, 2.92, 6)), &"stone")
	_world.add_plane(Plane(Vector3.UP, -3.0), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.5, 0, 0))

	for index: int in 60:
		_walker.step(state, Vector3(5, 0, 0), DT, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.y, -0.08, TOLERANCE, "on the far floor, got %s" % state.feet)
	assert_true(state.feet.x > 1.6, "across, got %s" % state.feet)
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)


func test_a_level_1_2_m_gap_is_crossed_at_5() -> void:
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(1.2, -3, -3), Vector3(5, 3, 6)), &"stone")
	_world.add_plane(Plane(Vector3.UP, -3.0), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.5, 0, 0))

	for index: int in 60:
		_walker.step(state, Vector3(5, 0, 0), DT, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "on the far floor, got %s" % state.feet)
	assert_true(state.feet.x > 1.6, "across, got %s" % state.feet)


func test_crossing_a_1_2_m_gap_no_step_moves_further_than_the_faster_of_walk_and_slide() -> void:
	# Party movement story 006, lead ruling 5: the step-up's reach finds far ground only; the body
	# moves on by the step's own motion and the lip carry, never a free jump.
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(1.2, -3, -3), Vector3(5, 3, 6)), &"stone")
	_world.add_plane(Plane(Vector3.UP, -3.0), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.5, 0, 0))
	var most: float = maxf(5.0, SLIDE_SPEED) * DT + WalkerBodies.collision().skin

	for index: int in 60:
		var before: Vector3 = state.feet
		_walker.step(state, Vector3(5, 0, 0), DT, WorldQuery.MASK_BODY, _events)
		var moved: float = Vector2(state.feet.x - before.x, state.feet.z - before.z).length()
		assert_le(moved, most, "step %d moved %f in plan" % [index, moved])

	assert_true(state.feet.x > 1.6, "across, got %s" % state.feet)
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "on the far floor")
	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "one landing")


func test_a_fall_onto_a_45_degree_face_lands_once_at_first_touch_sliding() -> void:
	# Party movement story 006, lead ruling 2: the rim touches first; ground is asked down the
	# middle line to the contact less radius x tan(slope).
	var normal: Vector3 = Vector3(-sin(PI / 4.0), cos(PI / 4.0), 0)
	_world.add_plane(Plane(normal, 0.0), &"stone", 1, AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)))
	_world.add_plane(Plane(Vector3.UP, -3.0), &"stone")
	var state: WalkerState = _in_air(Vector3(0, 3.0, 0))
	var touched: bool = false

	for index: int in 120:
		var was_above: float = state.feet.y
		_walker.step(state, Vector3.ZERO, DT, WorldQuery.MASK_BODY, _events)
		if not touched and _count(WalkEvent.Kind.LANDED) == 1:
			touched = true
			assert_ge(was_above, RADIUS, "landed in the step the rim touched")
			assert_eq(state.where, CylinderWalker.Where.SLIDING, "Sliding on the steep face")
			assert_almost_eq(state.feet.y, state.feet.x, 0.001, "the feet on the face at the middle")
			assert_almost_eq(_first(WalkEvent.Kind.LANDED).height, 3.0, 0.001, "from 3 m to the middle's ground at the touch")

	assert_true(touched, "landed")
	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "one landing; none when the slide ends")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND, "stands on the floor")
	assert_almost_eq(state.feet.y, -3.0, TOLERANCE)


func test_a_steep_edge_contact_over_a_drop_is_a_lip_not_a_landing_on_the_ground_below() -> void:
	# World queries story 026 (P4, the 1.0 m gap at 1/120 s): a slab's top edge met in the air
	# answers a steep normal (y 0.1086 measured on Jolt), so its landing depth reaches 3.7 m; the
	# floor 3 m below the middle is walkable, not that face's ground. A lip: no landing, the body
	# rests on the edge In the air and is carried outward (Decision 4).
	var normal: Vector3 = Vector3(-0.994082, 0.108628, 0.0).normalized()
	var edge: Vector3 = Vector3(1.0, 0.0, 0.0)
	_world.add_plane(Plane(normal, normal.dot(edge)), &"stone", 1,
			AABB(Vector3(0.95, -0.1, -3.0), Vector3(0.1, 0.1, 6.0)))
	_world.add_plane(Plane(Vector3.UP, -3.0), &"stone")
	var state: WalkerState = _in_air(Vector3(0.55, -0.02, 0.0))
	state.fall_speed = 1.1
	state.highest_feet = 0.0
	state.last_ground = Vector3.ZERO

	_walker.step(state, Vector3(5, 0, 0), DT, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LANDED), 0, "no landing on the floor 3 m below")
	assert_eq(state.where, CylinderWalker.Where.IN_AIR, "still In the air, on the lip")
	assert_true(state.feet.y > -0.1, "rests at the edge, got %s" % state.feet)
	assert_true(state.feet.x > 0.55, "carried outward, got %s" % state.feet)


func _in_air(feet: Vector3) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(feet)
	state.where = CylinderWalker.Where.IN_AIR
	state.highest_feet = feet.y
	return state


func _count(kind: WalkEvent.Kind) -> int:
	var count: int = 0
	for event: WalkEvent in _events:
		if event.kind == kind:
			count += 1
	return count


func _first(kind: WalkEvent.Kind) -> WalkEvent:
	for event: WalkEvent in _events:
		if event.kind == kind:
			return event
	return WalkEvent.new()
