## World queries story 016: `CylinderWalker` walks flat ground in pieces of at most
## `ground_probe_step` (`n = clamp(ceil(length / ground_probe_step), 1, pieces_max)`), each piece
## lifted by an up cast whose safe fraction gives the lift (less under a roof), and the stuck test
## is an overlap of the body lifted by the step's first up cast (ADR-0010 Decision 3, Key
## Interfaces; Validation 10). Party knobs: `WalkerBodies` (the movement GDD's starting values).
extends "res://tests/support/test_case.gd"

## Positions are compared to a tenth of a millimetre (the story's tolerance).
const TOLERANCE: float = 0.0001
## The middle line's ray ends this far below the old feet less `step_height` (Decision 3 step 2c).
const BELOW_STEP: float = 0.01
## The up cast starts `skin` above the feet, so the lifted bottom is the feet plus skin plus lift.
const SKIN: float = 0.001

var _world: FakeWorldQuery
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_walker = WalkerBodies.walker(_world)
	_events.clear()


func test_a_0_9_m_move_is_nine_pieces_each_up_cast_swept_and_grounded() -> void:
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(9, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_true(state.feet.distance_to(Vector3(0.9, 0, 0)) <= TOLERANCE,
			"feet end at (0.9, 0, 0), got %s" % state.feet)
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)
	assert_true(state.ground.found, "the last piece's ground is kept")
	assert_eq(state.ground.ground_kind, &"grass")
	assert_eq(_events.size(), 0, "a clear walk appends no event")
	assert_eq(_world.up_sweeps(), 9, "an exact multiple of ground_probe_step is 9 pieces, not 10")
	assert_eq(_world.up_casts, 9, "each up cast is the motion-only up cast (story 026b)")
	assert_eq(_world.sweeps - _world.up_sweeps(), 9, "one lifted sweep a piece")
	assert_eq(_world.grounds, 9, "one ground_at a piece")
	assert_eq(_world.overlaps, 2, "the stuck and push overlaps, once a step (story 022)")


func test_a_short_move_is_one_piece() -> void:
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(5, 0, 0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.x, 5.0 / 60.0, TOLERANCE)
	assert_eq([_world.up_sweeps(), _world.sweeps - _world.up_sweeps(), _world.grounds, _world.overlaps],
			[1, 1, 1, 2])


func test_a_still_step_is_one_piece_of_length_zero() -> void:
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.3, 0, -0.2))

	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(state.feet, Vector3(0.3, 0, -0.2), "the feet do not move")
	assert_eq(_world.grounds, 1, "ground is asked once")
	assert_eq(_world.up_sweeps(), 1, "the one piece has its up cast")
	assert_true(state.ground.found)


func test_every_ground_ask_runs_from_the_lifted_bottom_to_below_a_step() -> void:
	_world.add_plane(Plane(Vector3.DOWN, -2.0))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(9, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	var lifts: PackedFloat64Array = _lifts()
	assert_eq(_world.grounds, lifts.size(), "one ground ask a piece")
	for index: int in _world.grounds:
		assert_almost_eq(_world.ground_tops[index], 0.0 + SKIN + lifts[index], TOLERANCE,
				"ground ask %d starts at the lifted bottom: the feet plus skin plus the lift" % index)
		assert_almost_eq(_world.ground_bottoms[index], 0.0 - WalkerBodies.STEP_HEIGHT - BELOW_STEP,
				TOLERANCE, "ground ask %d ends 0.41 below the piece's starting feet" % index)
		assert_almost_eq(_world.ground_gap_radii[index], WalkerBodies.RADIUS, TOLERANCE,
				"ground ask %d uses the gap rule at the body's radius" % index)


func test_a_roof_at_two_metres_lowers_the_lift_and_does_not_stop_the_walk() -> void:
	_world.add_plane(Plane(Vector3.DOWN, -2.0))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(10, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	var lifts: PackedFloat64Array = _lifts()
	assert_eq(lifts.size(), 10)
	for lift: float in lifts:
		assert_true(lift > 0.19 and lift < 0.2, "under a 2.0 m roof the lift is 0.19 to 0.2, got %f" % lift)
	assert_true(state.feet.distance_to(Vector3(1.0, 0, 0)) <= TOLERANCE,
			"the walk ends 1.0 m on, got %s" % state.feet)
	assert_eq(_events.size(), 0)


func test_with_no_roof_every_lift_is_a_whole_step_height() -> void:
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(10, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	for lift: float in _lifts():
		assert_almost_eq(lift, WalkerBodies.STEP_HEIGHT, TOLERANCE)


func test_a_stair_nose_under_the_unlifted_base_is_not_stuck() -> void:
	_world.add_box(AABB(Vector3(0.3, 0.0, -1.0), Vector3(1.0, 0.05, 2.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	var parts: Array[StringName] = []
	assert_true(_world.overlap(Vector3.ZERO, WalkerBodies.RADIUS, WalkerBodies.HEIGHT,
			WorldQuery.MASK_BODY, parts), "set-up: the unlifted cylinder overlaps the nose")
	_world.clear_log()

	_walker.step(state, Vector3(1, 0, 0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.STUCK), 0, "the lift clears a stair nose")


func test_a_box_through_the_body_at_head_height_is_stuck_once_a_step() -> void:
	_world.add_box(AABB(Vector3(0.2, 1.0, -1.0), Vector3(1.0, 0.2, 2.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.STUCK), 1, "exactly one STUCK for the step")
	assert_eq(_world.overlaps, 2, "the stuck test is one of the step's two overlaps (stuck, push)")


func test_a_stuck_from_being_held_in_a_block_is_not_marked_on_creature_top() -> void:
	_world.add_box(AABB(Vector3(0.2, 1.0, -1.0), Vector3(1.0, 0.2, 2.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.STUCK), 1, "set-up: held in the block, one STUCK")
	for event: WalkEvent in _events:
		assert_false(event.on_creature_top, "the stuck test's STUCK is not the creature top's")


func test_a_low_roof_shortens_the_lift_and_is_not_stuck() -> void:
	_world.add_plane(Plane(Vector3.DOWN, -1.85))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.STUCK), 0, "a roof at 1.85 m lowers the lift; no STUCK")
	var lifts: PackedFloat64Array = _lifts()
	assert_true(lifts[0] < 0.05 and lifts[0] > 0.04, "the lift is 0.05 m less skin, got %f" % lifts[0])


func test_the_stuck_overlap_reuses_the_first_up_cast() -> void:
	_world.add_plane(Plane(Vector3.DOWN, -2.0))
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(3, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_world.up_sweeps(), 3, "one up cast a piece, none extra for the stuck test")
	assert_eq(_world.overlaps, 2, "the stuck and push overlaps")


# Each up cast's lift in order: its safe fraction times `step_height` (Decision 3 step 2a).
func _lifts() -> PackedFloat64Array:
	var lifts: PackedFloat64Array = PackedFloat64Array()
	for index: int in _world.sweep_motions.size():
		var motion: Vector3 = _world.sweep_motions[index]
		if motion.x == 0.0 and motion.z == 0.0 and motion.y > 0.0:
			var fraction: float = _world.sweep_fractions[index]
			# The stop rule (ADR-0010 amendment of 2026-12-14, seventh): a blocked lift ends a skin
			# under what blocked it, not below 0.
			lifts.append(motion.y if fraction >= 1.0 else maxf(fraction * motion.y - SKIN, 0.0))
	return lifts


func _count(kind: WalkEvent.Kind) -> int:
	var count: int = 0
	for event: WalkEvent in _events:
		if event.kind == kind:
			count += 1
	return count
