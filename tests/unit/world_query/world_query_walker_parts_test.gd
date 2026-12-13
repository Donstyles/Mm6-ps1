## World queries story 022: the walker's share of parts (ADR-0010 Decision 6 step 2, Decisions 3, 4
## and 7; Movement rule 16). A body `ON_MOVER` is carried by its part's motion (`now *
## before.inverse() * feet`, the facing turned by the part's yaw, wrapped), by a sweep excluding the
## part; parts that moved into the unlifted body push it in `part_id` order, each by its flat
## displacement at the body's middle plus 2 mm; a part moving up or down onto the body, and a carry
## or push that cannot be made, are reported through the walker's `BlockReporter`, the body left
## where it was and the step's walk not made. A body on a part moves with `MASK_WORLD`. Run on a
## `FakeWorldQuery` with a real `MoverRegistry` and its `PartMover`; the test plays the parts'
## owner, and one helper moves both the registry's transform and the fake's box.
extends "res://tests/support/test_case.gd"

## Positions are compared to a tenth of a millimetre (the story's tolerance).
const TOLERANCE: float = 0.0001
## One world step.
const STEP: float = 1.0 / 60.0
## The push's clearance past the part's displacement (Decision 6: 2 mm).
const PUSH_CLEARANCE: float = 0.002
## The party's fall acceleration and fastest fall (`WalkerBodies.party()`), for formula 5.
const FALL_ACCEL: float = 22.0
const FALL_SPEED_MAX: float = 30.0
const LIFT: StringName = &"lift"
const PLATFORM: StringName = &"platform"

var _world: FakeWorldQuery
var _clocks: ClockView
var _writer: ClockWriter
var _registry: MoverRegistry
var _mover: PartMover
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []
## Each part's box relative to its transform's origin (the fake's boxes do not turn).
var _local: Dictionary[StringName, AABB] = {}
## Server bodies made for the parts, freed in `after_each`.
var _bodies: Array[RID] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_registry = MoverRegistry.new(_clocks, WalkerBodies.GRID)
	_mover = _registry.take_part_mover()
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()
	_local.clear()
	_bodies.clear()


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()


func test_the_party_on_a_rising_lift_ends_every_step_on_its_top() -> void:
	_add_part(LIFT, AABB(Vector3(-2, -1, -2), Vector3(4, 1, 4)), Transform3D.IDENTITY)
	var state: WalkerState = _on_part(Vector3(0.5, 0, 0.3), LIFT)

	for frame: int in range(1, 61):
		_next_frame()
		var top: float = 6.0 * STEP * float(frame)
		_place(LIFT, Transform3D(Basis.IDENTITY, Vector3(0, top, 0)))
		_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		assert_almost_eq(state.feet.y, top, TOLERANCE, "step %d ends on the lift's top" % frame)
		assert_eq(state.where, CylinderWalker.Where.ON_MOVER, "step %d still rides" % frame)
	assert_almost_eq(state.feet.x, 0.5, TOLERANCE, "a straight lift does not move the feet flat")


func test_a_sliding_turning_platform_carries_the_feet_and_turns_the_facing_wrapped() -> void:
	_add_part(PLATFORM, AABB(Vector3(-15, -1, -15), Vector3(30, 1, 30)), Transform3D.IDENTITY)
	var state: WalkerState = _on_part(Vector3(2, 0, 1), PLATFORM)
	state.facing = 5.5
	var previous: Transform3D = Transform3D.IDENTITY

	for frame: int in range(1, 61):
		_next_frame()
		var share: float = float(frame) / 60.0
		var now: Transform3D = Transform3D(Basis(Vector3.UP, share * PI * 0.5), Vector3(6.0 * share, 0, 0))
		_place(PLATFORM, now)
		var expected: Vector3 = now * (previous.affine_inverse() * state.feet)
		_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		assert_true(state.feet.distance_to(expected) <= TOLERANCE,
				"step %d: feet %s, carried to %s" % [frame, state.feet, expected])
		previous = now

	assert_almost_eq(state.facing, fposmod(5.5 + PI * 0.5, TAU), TOLERANCE,
			"the facing turned by pi/2 and wrapped past 2 pi")
	assert_true(state.facing >= 0.0 and state.facing < TAU, "facing stays in [0, 2 pi)")


func test_a_part_that_moved_last_frame_but_not_this_one_does_not_carry() -> void:
	_add_part(PLATFORM, AABB(Vector3(-15, -1, -15), Vector3(30, 1, 30)), Transform3D.IDENTITY)
	var state: WalkerState = _on_part(Vector3(2, 0, 1), PLATFORM)
	_next_frame()
	_place(PLATFORM, Transform3D(Basis.IDENTITY, Vector3(0.1, 0, 0)))
	_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
	var after_move: Vector3 = state.feet
	_next_frame()
	_world.clear_log()

	_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)

	assert_eq(state.feet, after_move, "PartMotion.moved false: no carry")
	assert_eq(_world.sweeps, _world.up_sweeps(), "no carry sweep is asked")


func test_a_lift_rising_into_a_roof_is_blocked_reported_once_and_the_step_makes_no_walk() -> void:
	_world.add_plane(Plane(Vector3.DOWN, -2.5), &"stone")
	_add_part(LIFT, AABB(Vector3(-2, -1, -2), Vector3(4, 1, 4)), Transform3D(Basis.IDENTITY, Vector3(0, 0.65, 0)))
	var state: WalkerState = _on_part(Vector3(0.5, 0.65, 0.3), LIFT)
	_next_frame()
	_place(LIFT, Transform3D(Basis.IDENTITY, Vector3(0, 0.75, 0)))
	_world.clear_log()

	_walker.step(state, Vector3(3, 0, 0), STEP, WorldQuery.MASK_BODY, _events)

	assert_true(state.feet.distance_to(Vector3(0.5, 0.65, 0.3)) <= TOLERANCE,
			"the feet stay where they were, got %s" % state.feet)
	assert_eq(_world.grounds, 0, "the step makes no walk")
	assert_eq(_world.sweeps, 1, "only the carry's sweep (straight up): no piece is started")
	assert_eq(_blocked_parts(), [LIFT], "one BLOCKED_PART for the lift")
	assert_true(_mover.take_blocked(LIFT), "the owner takes the report")
	assert_false(_mover.take_blocked(LIFT), "the report was made once")


func test_two_parts_push_in_part_id_order_each_along_its_flat_displacement_plus_2_mm() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_add_part(&"b_block", AABB(Vector3(0, 0, -1), Vector3(1, 2, 2)), Transform3D(Basis.IDENTITY, Vector3(0.42, 0, 0)))
	_add_part(&"a_door", AABB(Vector3(-1, 0, -1), Vector3(2, 2, 1)), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.42)))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_next_frame()
	_place(&"b_block", Transform3D(Basis.IDENTITY, Vector3(0.37, 0, 0)))
	_place(&"a_door", Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.39)))
	_world.clear_log()

	_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)

	var door_push: int = _sweep_index(Vector3(0, 0, 0.03 + PUSH_CLEARANCE))
	var block_push: int = _sweep_index(Vector3(-0.05 - PUSH_CLEARANCE, 0, 0))
	assert_true(door_push >= 0 and block_push >= 0, "each part pushes along its own flat displacement")
	assert_true(door_push < block_push, "a_door pushes before b_block (part_id order)")
	assert_true(state.feet.distance_to(Vector3(-0.052, 0, 0.032)) <= TOLERANCE,
			"both pushes are made, got %s" % state.feet)
	assert_eq(_blocked_parts(), [], "neither push is blocked")


func test_a_part_moving_down_onto_the_head_is_reported_without_a_push_sweep() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_add_part(&"press", AABB(Vector3(-1, 0, -1), Vector3(2, 0.5, 2)), Transform3D(Basis.IDENTITY, Vector3(0, 1.85, 0)))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_next_frame()
	# Down 0.1 m and 0.02 m sideways: mostly down, so no sideways push is tried.
	_place(&"press", Transform3D(Basis.IDENTITY, Vector3(0.02, 1.75, 0)))
	_world.clear_log()

	_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)

	assert_eq(_world.sweeps, 0, "no push sweep (the narrower reading) and no walk")
	assert_eq(_blocked_parts(), [&"press"], "the part is reported blocked")
	assert_true(_mover.take_blocked(&"press"))
	assert_eq(state.feet, Vector3.ZERO, "the body stays")


func test_a_push_into_a_wall_leaves_the_body_reports_the_part_and_no_overlap_remains() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_world.add_box(AABB(Vector3(-1.42, 0, -2), Vector3(1, 3, 4)), &"stone")
	_add_part(&"b_block", AABB(Vector3(0, 0, -1), Vector3(1, 2, 2)), Transform3D(Basis.IDENTITY, Vector3(0.43, 0, 0)))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_next_frame()
	_place(&"b_block", Transform3D(Basis.IDENTITY, Vector3(0.38, 0, 0)))

	_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
	if _mover.take_blocked(&"b_block"):
		_place(&"b_block", _mover.frame_start_xform(&"b_block"))
	else:
		fail("the pushing part was not reported blocked")

	assert_eq(state.feet, Vector3.ZERO, "the body stays")
	assert_eq(_blocked_parts(), [&"b_block"])
	var parts: Array[StringName] = []
	assert_false(_world.overlap(state.feet, WalkerBodies.RADIUS, WalkerBodies.HEIGHT, WorldQuery.MASK_BODY, parts),
			"after the owner settles, the body overlaps nothing")


func test_a_body_only_wall_is_passed_on_a_part_and_stops_a_body_on_the_ground() -> void:
	_world.add_box(AABB(Vector3(1.0, -0.5, -3), Vector3(0.1, 3, 6)), &"", 3)
	_add_part(PLATFORM, AABB(Vector3(-15, -1, -15), Vector3(30, 1, 30)), Transform3D.IDENTITY)
	var rider: WalkerState = _on_part(Vector3(0.3, 0, 0), PLATFORM)
	for frame: int in range(1, 13):
		_next_frame()
		_place(PLATFORM, Transform3D(Basis.IDENTITY, Vector3(0.1 * float(frame), 0, 0)))
		_walker.step(rider, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
	assert_almost_eq(rider.feet.x, 1.5, TOLERANCE, "ON_MOVER: carried through the wall's line (MASK_WORLD)")

	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	world.add_box(AABB(Vector3(1.0, -0.5, -3), Vector3(0.1, 3, 6)), &"", 3)
	var walker: CylinderWalker = WalkerBodies.walker(world)
	var walker_state: WalkerState = WalkerBodies.on_ground(Vector3(0.3, 0, 0))
	for frame: int in 12:
		walker.step(walker_state, Vector3(6, 0, 0), STEP, WorldQuery.MASK_BODY, _events)
	assert_true(walker_state.feet.x < 1.0 - WalkerBodies.RADIUS + TOLERANCE,
			"ON_GROUND: the same wall stops it (MASK_BODY), got %s" % walker_state.feet)


func test_landing_on_a_lift_moving_down_takes_its_speed_off_the_landing_speed() -> void:
	_add_part(LIFT, AABB(Vector3(-2, -1, -2), Vector3(4, 1, 4)), Transform3D.IDENTITY)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.5, 1.0, 0))
	state.where = CylinderWalker.Where.IN_AIR
	var landed: WalkEvent = null
	var expected: float = 0.0
	for frame: int in range(1, 61):
		_next_frame()
		_place(LIFT, Transform3D(Basis.IDENTITY, Vector3(0, -2.0 * STEP * float(frame), 0)))
		var v0: float = state.fall_speed
		var y0: float = state.feet.y
		_events.clear()
		_walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		for event: WalkEvent in _events:
			if event.kind == WalkEvent.Kind.LANDED:
				landed = event
				expected = minf(sqrt(v0 * v0 + 2.0 * FALL_ACCEL * (y0 - state.feet.y)), FALL_SPEED_MAX) - 2.0
		if landed != null:
			break

	assert_not_null(landed, "the party lands on the lift")
	if landed != null:
		assert_almost_eq(landed.speed, expected, 0.01, "formula 5's speed less the lift's 2 m/s")
	assert_eq(state.where, CylinderWalker.Where.ON_MOVER, "landed on a part: on a mover")
	assert_eq(state.part_under, LIFT)


func test_stepping_off_a_part_moving_at_3_keeps_its_speed_in_the_air() -> void:
	_add_part(PLATFORM, AABB(Vector3(-3, -1, -2), Vector3(3, 1, 4)), Transform3D.IDENTITY)
	var state: WalkerState = _on_part(Vector3(-0.2, 0, 0), PLATFORM)
	var left: bool = false
	for frame: int in range(1, 31):
		_next_frame()
		_place(PLATFORM, Transform3D(Basis.IDENTITY, Vector3(3.0 * STEP * float(frame), 0, 0)))
		_events.clear()
		_walker.step(state, Vector3(5, 0, 0), STEP, WorldQuery.MASK_BODY, _events)
		if state.where == CylinderWalker.Where.IN_AIR:
			left = true
			break
	assert_true(left, "the party walks off the platform's edge")
	assert_true(state.carried.distance_to(Vector3(3, 0, 0)) <= TOLERANCE,
			"carried holds the part's 3 m/s, got %s" % state.carried)
	_next_frame()
	_world.clear_log()

	_walker.step(state, Vector3(5, 0, 0), STEP, WorldQuery.MASK_BODY, _events)

	# The air step's first cast is its whole motion (a lip carry may follow, at `slide_speed`).
	assert_true(_world.sweeps > 0, "the air step casts its motion")
	assert_almost_eq(_world.sweep_motions[0].x, (5.0 + 3.0) * STEP, TOLERANCE,
			"the air step's flat motion is the steered 5 m/s plus the carried 3 m/s")


func test_query_counts_add_two_overlaps_a_carry_sweep_and_a_push_sweep() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var ground: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	_walker.step(ground, Vector3(3, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
	assert_eq([_world.overlaps, _world.up_sweeps(), _world.sweeps - _world.up_sweeps(), _world.grounds],
			[2, 3, 3, 3], "on open floor: stuck and push overlaps, then 3 queries a piece")

	_add_part(PLATFORM, AABB(Vector3(-15, -1, -15), Vector3(30, 1, 30)), Transform3D(Basis.IDENTITY, Vector3(0, 0, 20)))
	var rider: WalkerState = _on_part(Vector3(0, 0, 20), PLATFORM)
	_next_frame()
	_place(PLATFORM, Transform3D(Basis.IDENTITY, Vector3(0.05, 0, 20)))
	_world.clear_log()
	_walker.step(rider, Vector3(3, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
	assert_eq([_world.overlaps, _world.up_sweeps(), _world.sweeps - _world.up_sweeps(), _world.grounds],
			[2, 3, 4, 3], "on a moved part: one more sweep, the carry")

	_add_part(&"b_block", AABB(Vector3(0, 0, -1), Vector3(1, 2, 2)), Transform3D(Basis.IDENTITY, Vector3(0.72, 0, 0)))
	var pushed: WalkerState = WalkerBodies.on_ground(Vector3(0.3, 0, 0))
	_next_frame()
	_place(&"b_block", Transform3D(Basis.IDENTITY, Vector3(0.68, 0, 0)))
	_world.clear_log()
	_walker.step(pushed, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
	assert_eq([_world.overlaps, _world.up_sweeps(), _world.sweeps - _world.up_sweeps(), _world.grounds],
			[2, 1, 1, 1], "a pushing part: its sweep (the fake's sweep stands for the sweep and its rest info)")


# Enters a part with its box relative to `xform`'s origin, on a server body made here.
func _add_part(part_id: StringName, local: AABB, xform: Transform3D) -> void:
	var body: RID = PhysicsServer3D.body_create()
	_bodies.append(body)
	_registry.registrar().add_part(part_id, body, xform)
	_local[part_id] = local
	_world.add_part(part_id, AABB(local.position + xform.origin, local.size))


# The owner's move: the registry's transform and the fake's box together.
func _place(part_id: StringName, xform: Transform3D) -> void:
	_mover.move_part(part_id, xform)
	var local: AABB = _local[part_id]
	_world.move_part(part_id, AABB(local.position + xform.origin, local.size))


func _next_frame() -> void:
	_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)


func _on_part(feet: Vector3, part_id: StringName) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(feet)
	state.where = CylinderWalker.Where.ON_MOVER
	state.part_under = part_id
	return state


# The parts of this test's BLOCKED_PART events, in order.
func _blocked_parts() -> Array[StringName]:
	var parts: Array[StringName] = []
	for event: WalkEvent in _events:
		if event.kind == WalkEvent.Kind.BLOCKED_PART:
			parts.append(event.part_id)
	return parts


# The index of the first logged sweep whose motion is `motion` within the tolerance; -1 when none.
func _sweep_index(motion: Vector3) -> int:
	for index: int in _world.sweep_motions.size():
		if _world.sweep_motions[index].distance_to(motion) <= TOLERANCE:
			return index
	return -1
