## World queries story 022b: the lip carry keeps a mover's speed (Movement rule 16: the mover's
## speed is kept while In the air; ADR-0010 Decision 4's foot on a lip). A body resting on a part's
## lip with a kept `carried` speed is moved each carry step by the flat motion (the handed walk plus
## `carried`, which already holds the mover's speed) over the carry's time, `flat * (asked /
## slide_speed)` (lead ruling, option c), so the lip frames read the fall's flat speed; "outward"
## is the flat motion, not `feet - last_ground` (a stale world point on a part), and the carry still
## ends when `need` is covered. A still lip (no `carried`) is unchanged:
## story 020's lip tests in `world_query_walker_air_contacts_test.gd` guard it. Run on a
## `FakeWorldQuery` with a real `MoverRegistry`.
extends "res://tests/support/test_case.gd"

## Positions are compared to a tenth of a millimetre.
const TOLERANCE: float = 0.0001
const DT: float = 1.0 / 60.0
## `slide_speed` as `WalkerBodies.party()` sets it, m/s.
const SLIDE_SPEED: float = 4.0
## The platform of party movement story 010's walk-off test: 16 m along X, 4 m along Z, top at 0.
const PLATFORM: StringName = &"platform"
const PLATFORM_BOX: AABB = AABB(Vector3(-8.0, -1.0, -2.0), Vector3(16.0, 1.0, 4.0))
## The speed kept from the platform sliding along +X, m/s.
const KEPT: Vector3 = Vector3(3.0, 0.0, 0.0)
## The walk handed In the air: 5 m/s forward-left, as story 010's input (-1, -1).
const WALK: Vector3 = Vector3(-3.5355339, 0.0, -3.5355339)
## Where the middle rests past the platform's -Z edge (the foot still on its lip), m.
const PAST_EDGE: float = 0.05
## A stale last ground far behind and to the side (where the party last stood on still ground).
const STALE_GROUND: Vector3 = Vector3(6.0, 0.0, 5.0)
## The floor far below the platform.
const FLOOR_Y: float = -3.0

var _world: FakeWorldQuery
var _registry: MoverRegistry
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()
	_world.add_part(PLATFORM, PLATFORM_BOX, &"stone")
	_world.add_plane(Plane(Vector3.UP, FLOOR_Y), &"stone")


func test_a_carry_step_on_a_sliding_parts_lip_moves_by_the_flat_motion_walk_plus_kept_speed() -> void:
	var state: WalkerState = _on_the_lip()
	var from: Vector3 = state.feet

	_walker.step(state, WALK, DT, WorldQuery.MASK_BODY, _events)

	var asked: float = SLIDE_SPEED * DT
	var expected: Vector3 = from + (WALK + KEPT) * (asked / SLIDE_SPEED)
	assert_eq(state.where, CylinderWalker.Where.IN_AIR, "still on the lip, In the air")
	assert_almost_eq(state.fall_speed, 0.0, TOLERANCE, "no fall speed while carried")
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "resting at the lip's height")
	assert_almost_eq(state.feet.x, expected.x, TOLERANCE, "x: the walk's plus the kept 3 m/s's")
	assert_almost_eq(state.feet.z, expected.z, TOLERANCE, "z: the walk's")
	assert_eq(state.carried, KEPT, "the kept speed is still kept")


func test_on_a_parts_lip_with_a_kept_speed_outward_is_the_flat_motion_not_from_last_ground() -> void:
	var state: WalkerState = _on_the_lip()
	var from: Vector3 = state.feet

	_walker.step(state, WALK, DT, WorldQuery.MASK_BODY, _events)

	var carry: Vector3 = state.feet - from
	carry.y = 0.0
	assert_almost_eq(carry.length(), (WALK + KEPT).length() * DT, TOLERANCE,
			"the flat motion's speed over the step")
	assert_almost_eq(carry.normalized().dot(_flat_unit(WALK + KEPT)), 1.0, TOLERANCE,
			"outward along the flat motion")
	assert_true(carry.normalized().dot(_flat_unit(from - STALE_GROUND)) < 0.99,
			"not away from the stale last ground")


func test_the_lip_frames_move_at_the_falls_flat_speed_and_the_carry_ends_in_a_fall() -> void:
	var state: WalkerState = _on_the_lip()
	var carried_steps: int = 0
	var lip_speeds: Array[Vector2] = []
	var fall_speed_flat: Vector2 = Vector2.ZERO

	for index: int in 30:
		var before: Vector3 = state.feet
		_walker.step(state, WALK, DT, WorldQuery.MASK_BODY, _events)
		var flat: Vector2 = Vector2(state.feet.x - before.x, state.feet.z - before.z) / DT
		if state.fall_speed <= 0.0:
			carried_steps += 1
			lip_speeds.append(flat)
		else:
			fall_speed_flat = flat
			break

	assert_true(carried_steps > 1, "carried over more than one step (%d)" % carried_steps)
	assert_true(carried_steps <= 7, "the carry ends within 0.1 s and a step (%d)" % carried_steps)
	for index: int in lip_speeds.size() - 1:
		assert_almost_eq(lip_speeds[index].x, WALK.x + KEPT.x, 0.01, "lip step %d: x as the fall's" % index)
		assert_almost_eq(lip_speeds[index].y, WALK.z + KEPT.z, 0.01, "lip step %d: z as the fall's" % index)
	assert_true(state.fall_speed > 0.0, "then falls")
	assert_true(fall_speed_flat.distance_to(Vector2(WALK.x + KEPT.x, WALK.z + KEPT.z)) < 0.01,
			"falling at the walk plus the kept speed, %s" % fall_speed_flat)
	assert_eq(state.carried, KEPT, "keeping the mover's speed")


# The party In the air resting on the platform's -Z lip, its middle `PAST_EDGE` past the edge,
# keeping the platform's speed, its last ground a stale world point.
func _on_the_lip() -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.0, 0.0, PLATFORM_BOX.position.z - PAST_EDGE))
	state.where = CylinderWalker.Where.IN_AIR
	state.fall_speed = 0.0
	state.carried = KEPT
	state.last_ground = STALE_GROUND
	return state


# The flat unit direction of `motion`.
func _flat_unit(motion: Vector3) -> Vector3:
	return Vector3(motion.x, 0.0, motion.z).normalized()
