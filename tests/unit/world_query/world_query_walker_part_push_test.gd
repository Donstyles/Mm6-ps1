## World queries story 023: creatures pushed by parts (ADR-0010 Decision 6 step 3).
## `CylinderWalker.push_by_part` pushes one creature's body out of the parts that moved into it this
## frame: no part moved, no work and no query; a creature whose cylinder does not meet a moved
## part's box (moved by its transform now and grown by its motion) is not asked about; one that
## does is tested with `overlap`, pushed by each part's flat displacement at its middle plus 2 mm
## by a sweep excluding that part, the push clipped by `MoverRegistry.clip_move` against other
## bodies, and an `overlap` after. A part moving up or down onto it, a push that meets anything, and
## a push that leaves it inside the part are reported through `BlockReporter`, the creature left
## where it was. Run on a `FakeWorldQuery` with a real `MoverRegistry` and its `PartMover`; the
## test plays the parts' owner and one helper moves the registry's transform and the fake's box.
extends "res://tests/support/test_case.gd"

## Positions are compared to a tenth of a millimetre (story 022's tolerance).
const TOLERANCE: float = 0.0001
## One world step.
const STEP: float = 1.0 / 60.0
## The push's clearance past the part's displacement (Decision 6: 2 mm).
const PUSH_CLEARANCE: float = 0.002
## The criterion's creature (r 0.375, h 2.0).
const CREATURE_RADIUS: float = 0.375
const CREATURE_HEIGHT: float = 2.0
## The door's swing into the creature, flat, m (the criterion's 0.2 m).
const SWING: float = 0.2
## The door: a slab 0.1 m thick, 2.2 m tall and 2 m wide, its face at its origin's x.
const DOOR: StringName = &"door"
const DOOR_BOX: AABB = AABB(Vector3(-0.1, 0.0, -1.0), Vector3(0.1, 2.2, 2.0))
const LIFT: StringName = &"lift"
const LIFT_BOX: AABB = AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 1.0, 2.0))
## How many creature bodies criterion 1 enters.
const CROWD: int = 24

var _world: FakeWorldQuery
var _clocks: ClockView
var _writer: ClockWriter
var _registry: MoverRegistry
var _mover: PartMover
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []
var _local: Dictionary[StringName, AABB] = {}
var _bodies: Array[RID] = []
## The test's own overlap's part list.
var _scratch_parts: Array[StringName] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_clocks = ClockView.new()
	_writer = ClockWriter.new(_clocks)
	_registry = MoverRegistry.new(_clocks, WalkerBodies.GRID)
	_mover = _registry.take_part_mover()
	var body: BodyKnobs = WalkerBodies.creature()
	body.radius = CREATURE_RADIUS
	body.height = CREATURE_HEIGHT
	_walker = WalkerBodies.walker(_world, body, _registry)
	_events.clear()
	_local.clear()
	_bodies.clear()


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()


func test_no_part_moved_makes_no_query_for_24_creatures_and_moves_none() -> void:
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), true)
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))
	var states: Array[WalkerState] = []
	for number: int in CROWD:
		# The first stands where the door swung last frame: only "moved this frame" keeps it out.
		states.append(_creature(number + 1, Vector3(1.0 * float(number), 0.0, 0.0)))
	_next_frame()
	_world.clear_log()

	for state: WalkerState in states:
		_walker.push_by_part(state, _events)

	assert_eq([_world.rays, _world.sweeps, _world.overlaps, _world.grounds, _world.ground_rays],
			[0, 0, 0, 0, 0], "no part moved this frame: no query of any kind")
	for number: int in CROWD:
		assert_eq(states[number].feet, Vector3(1.0 * float(number), 0.0, 0.0), "creature %d not moved" % number)
		assert_eq(_registry.feet_of(states[number].id), states[number].feet, "its registry body not moved")
	assert_eq(_events.size(), 0, "no event")


func test_a_door_swinging_0_2_m_into_a_creature_pushes_it_by_the_swing_plus_2_mm_in_3_queries() -> void:
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), true)
	var pushed: WalkerState = _creature(1, Vector3.ZERO)
	var far: WalkerState = _creature(2, Vector3(0.0, 0.0, 6.0))
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))
	_world.clear_log()

	_walker.push_by_part(pushed, _events)

	var expected: Vector3 = Vector3(SWING + PUSH_CLEARANCE, 0.0, 0.0)
	assert_true(pushed.feet.distance_to(expected) <= TOLERANCE,
			"the feet moved by the swing plus 2 mm, got %s" % pushed.feet)
	assert_eq([_world.overlaps, _world.sweeps, _world.grounds, _world.rays], [2, 1, 0, 0],
			"exactly 3 queries: overlap, sweep, overlap")
	assert_eq(_walker.queries_last_step, 3, "the walker counts the same 3 (story 024)")
	assert_true(_world.sweep_motions[0].distance_to(expected) <= TOLERANCE, "the one sweep is the push")
	assert_false(_world.overlap(pushed.feet, CREATURE_RADIUS, CREATURE_HEIGHT, WorldQuery.MASK_BODY, _scratch_parts),
			"the overlap after is false")
	assert_eq(_registry.feet_of(pushed.id), pushed.feet, "the registry's body follows the push")
	assert_false(_mover.take_blocked(DOOR), "nothing reported")

	_world.clear_log()
	_walker.push_by_part(far, _events)

	assert_eq([_world.overlaps, _world.sweeps, _world.grounds, _world.rays], [0, 0, 0, 0],
			"a creature not touching the door's box: 0 queries")
	assert_eq(_walker.queries_last_step, 0, "and the walker counts none")
	assert_eq(far.feet, Vector3(0.0, 0.0, 6.0), "and it is not moved")


func test_a_still_creature_never_walked_is_pushed_like_an_active_one() -> void:
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), true)
	# Still: a body in the registry, its walker never stepped, standing in no particular state.
	var still: WalkerState = _creature(3, Vector3.ZERO)
	still.where = CylinderWalker.Where.IN_AIR
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))

	_walker.push_by_part(still, _events)

	assert_true(still.feet.distance_to(Vector3(SWING + PUSH_CLEARANCE, 0.0, 0.0)) <= TOLERANCE,
			"pushed as an Active creature is, got %s" % still.feet)


func test_a_push_toward_a_creature_0_1_m_behind_is_clipped_against_it() -> void:
	# The door starts 0.15 m off, so its swing reaches 0.05 m into the creature.
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS - 0.15), true)
	var pushed: WalkerState = _creature(1, Vector3.ZERO)
	var behind: WalkerState = _creature(2, Vector3(2.0 * CREATURE_RADIUS + 0.1, 0.0, 0.0))
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS - 0.15 + SWING))

	_walker.push_by_part(pushed, _events)

	assert_true(pushed.feet.distance_to(Vector3(0.1, 0.0, 0.0)) <= TOLERANCE,
			"the push stops where the two cylinders touch, got %s" % pushed.feet)
	var gap: float = Vector2(behind.feet.x - pushed.feet.x, behind.feet.z - pushed.feet.z).length()
	assert_true(gap >= 2.0 * CREATURE_RADIUS - 0.000001, "no two cylinders overlap, centres %f apart" % gap)
	assert_eq(_registry.feet_of(pushed.id), pushed.feet, "the registry holds the clipped feet")
	assert_false(_mover.take_blocked(DOOR), "clear of the door after the clipped push: no report")


func test_a_clipped_push_that_leaves_the_creature_in_the_door_is_reported_and_not_made() -> void:
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), true)
	var pushed: WalkerState = _creature(1, Vector3.ZERO)
	_creature(2, Vector3(2.0 * CREATURE_RADIUS + 0.1, 0.0, 0.0))
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))
	_world.clear_log()

	_walker.push_by_part(pushed, _events)

	assert_eq(pushed.feet, Vector3.ZERO, "the creature stays where it was")
	assert_eq(_registry.feet_of(pushed.id), Vector3.ZERO, "and so does its registry body")
	assert_eq([_world.overlaps, _world.sweeps], [2, 1], "overlap, sweep, overlap")
	assert_eq(_blocked_parts(), [DOOR], "one BLOCKED_PART for the door")
	assert_true(_mover.take_blocked(DOOR), "the door is reported blocked")


func test_a_wall_behind_with_no_room_reports_the_door_once_and_the_creature_stays() -> void:
	_world.add_box(AABB(Vector3(CREATURE_RADIUS + 0.05, 0.0, -2.0), Vector3(1.0, 3.0, 4.0)), &"stone")
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), true)
	var pushed: WalkerState = _creature(1, Vector3.ZERO)
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))

	_walker.push_by_part(pushed, _events)

	assert_eq(pushed.feet, Vector3.ZERO, "the creature stays where it was")
	assert_eq(_registry.feet_of(pushed.id), Vector3.ZERO, "and so does its registry body")
	assert_eq(_blocked_parts(), [DOOR], "report_blocked(&\"door\") once, as one BLOCKED_PART")
	assert_true(_mover.take_blocked(DOOR), "the owner takes the report")
	assert_false(_mover.take_blocked(DOOR), "the report was made once")


func test_a_lift_rising_under_a_creature_is_reported_and_the_creature_not_moved() -> void:
	_add_part(LIFT, LIFT_BOX, Transform3D.IDENTITY, true)
	var standing: WalkerState = _creature(1, Vector3.ZERO)
	_next_frame()
	_place(LIFT, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 0.0)))
	_world.clear_log()

	_walker.push_by_part(standing, _events)

	assert_eq(standing.feet, Vector3.ZERO, "the creature is not moved")
	assert_eq(_world.sweeps, 0, "a part moving up onto a body is not swept")
	assert_eq(_blocked_parts(), [LIFT], "one BLOCKED_PART for the lift")
	assert_true(_mover.take_blocked(LIFT), "the lift is reported blocked (the narrower reading)")


func test_a_moved_part_entered_with_no_box_is_tested_by_overlap_for_every_creature() -> void:
	_add_part(DOOR, DOOR_BOX, _door_at(-CREATURE_RADIUS), false)
	var far: WalkerState = _creature(1, Vector3(0.0, 0.0, 6.0))
	_next_frame()
	_place(DOOR, _door_at(-CREATURE_RADIUS + SWING))
	_world.clear_log()

	_walker.push_by_part(far, _events)

	assert_eq([_world.overlaps, _world.sweeps], [1, 0], "no box: one overlap, nothing to push")
	assert_eq(far.feet, Vector3(0.0, 0.0, 6.0), "not moved")


# The door's transform with its face (the slab's +x side) at `face_x`.
func _door_at(face_x: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(face_x, 0.0, 0.0))


# Enters a part with its box relative to `xform`'s origin, on a server body made here; `boxed`
# gives the registry its box (else it is entered with none).
func _add_part(part_id: StringName, local: AABB, xform: Transform3D, boxed: bool) -> void:
	var body: RID = PhysicsServer3D.body_create()
	_bodies.append(body)
	_registry.registrar().add_part(part_id, body, xform, local if boxed else AABB())
	_local[part_id] = local
	_world.add_part(part_id, AABB(local.position + xform.origin, local.size))


# The owner's move: the registry's transform and the fake's box together.
func _place(part_id: StringName, xform: Transform3D) -> void:
	_mover.move_part(part_id, xform)
	var local: AABB = _local[part_id]
	_world.move_part(part_id, AABB(local.position + xform.origin, local.size))


func _next_frame() -> void:
	_writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)


# A creature standing on the ground at `feet`, its body in the registry.
func _creature(number: int, feet: Vector3) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(feet)
	state.id = BearerId.for_creature(number)
	_registry.set_body(state.id, feet, CREATURE_RADIUS, CREATURE_HEIGHT)
	return state


# The parts of this test's BLOCKED_PART events, in order.
func _blocked_parts() -> Array[StringName]:
	var parts: Array[StringName] = []
	for event: WalkEvent in _events:
		if event.kind == WalkEvent.Kind.BLOCKED_PART:
			parts.append(event.part_id)
	return parts
