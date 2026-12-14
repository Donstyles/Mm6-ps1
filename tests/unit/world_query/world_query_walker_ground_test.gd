## World queries story 018: each piece's ground decides (ADR-0010 Decision 3 step 2c, Decisions 5
## and 7; Validation 10): walkable ground sets the feet; a `cannot_stand` kind and steep ground
## more than 0.01 m above the feet are walls (the piece undone, the walk ends); steep ground not
## above sets the body down Sliding, whose motion is the fall line at `slide_speed x normal.y` plus
## `air_control` of the across part; no ground puts it In the air and hands the rest of the step
## to the air step; a gap narrower than the radius is ground by the gap rule. The walker writes the
## body and its ground back to the registry at the end of `step` (EPIC lead ruling 2).
extends "res://tests/support/test_case.gd"

## Heights on treads and floors are compared to a tenth of a millimetre (the story's tolerance).
const TOLERANCE: float = 0.0001
## P1's stair (ADR-0010 P1 probe): five 0.4 m risers on 0.6 m treads from x 2, then a 2.0 m top.
const STAIR_FOOT: float = 2.0
const TREAD: float = 0.6
const RISER: float = 0.4
const RISERS: int = 5
## `skin`'s shipped value (`world_collision_knobs.json`): the fake's sweep stops a skin short of
## its contact, and the walker's stop rule sets the body a skin back (ADR-0010 amendment of
## 2026-12-14, seventh).
const SKIN: float = 0.001
## `slide_speed` and `air_control` as `WalkerBodies.party()` sets them (movement GDD).
const SLIDE_SPEED: float = 4.0
const AIR_CONTROL: float = 0.3

var _world: FakeWorldQuery
var _registry: MoverRegistry
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()


func test_a_stair_of_step_height_risers_is_walked_up_tread_by_tread() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	for k: int in range(1, RISERS + 1):
		_world.add_box(AABB(Vector3(STAIR_FOOT + TREAD * (k - 1), 0, -3), Vector3(TREAD, RISER * k, 6)), &"stone")
	_world.add_box(AABB(Vector3(STAIR_FOOT + TREAD * RISERS, 0, -3), Vector3(4, RISER * RISERS, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	for index: int in 12:
		_walker.step(state, Vector3(7, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
		assert_almost_eq(state.feet.y, _stair_height(state.feet.x), TOLERANCE,
				"step %d: the feet on the tread under x %f" % [index, state.feet.x])
		assert_eq(_walker.pieces_undone_last_step, 0, "step %d: no piece undone" % index)
		assert_eq(state.where, CylinderWalker.Where.ON_GROUND)

	assert_eq(_count(WalkEvent.Kind.LEFT_GROUND), 0, "never left the ground")
	assert_true(state.feet.x > STAIR_FOOT + TREAD * RISERS, "the top is reached, x %f" % state.feet.x)


func test_a_riser_over_step_height_ends_the_walk_on_the_lower_floor() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(STAIR_FOOT, 0, -3), Vector3(2, 0.45, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(1.0, 0, 0))

	_walker.step(state, Vector3(7, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_walker.pieces_undone_last_step, 1)
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "the feet stay on the lower floor")
	assert_almost_eq(state.feet.x, STAIR_FOOT - WalkerBodies.RADIUS - 1.5 * SKIN, 0.5 * SKIN + TOLERANCE)


func test_a_40_degree_ramp_is_walked_to_its_top_on_ground() -> void:
	var top: float = 4.0 * tan(deg_to_rad(40.0))
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_add_ramp(STAIR_FOOT, STAIR_FOOT + 4.0, 0.0, 40.0)
	_world.add_box(AABB(Vector3(STAIR_FOOT + 4.0, 0, -3), Vector3(8, top, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	for index: int in 20:
		_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
		assert_eq(_walker.pieces_undone_last_step, 0, "step %d: no piece undone" % index)
		assert_eq(state.where, CylinderWalker.Where.ON_GROUND, "step %d: on ground" % index)

	assert_almost_eq(state.feet.y, top, TOLERANCE, "on the top")


func test_a_45_degree_ramp_met_from_below_is_a_wall_within_a_piece_of_its_foot() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_add_ramp(STAIR_FOOT, STAIR_FOOT + 10.0, 0.0, 45.0)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.05, 0, 0))

	for index: int in 5:
		_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "the feet stay on the floor")
	assert_le(state.feet.x, STAIR_FOOT)
	assert_ge(state.feet.x, STAIR_FOOT - WalkerBodies.GROUND_PROBE_STEP, "at most one piece short")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)


func test_stepping_off_a_top_onto_a_50_degree_slope_slides_down_the_fall_line() -> void:
	var run: float = 2.0 / tan(deg_to_rad(50.0))
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(-4, 0, -3), Vector3(4, 2.0, 6)), &"stone")
	var normal: Vector3 = Vector3(sin(deg_to_rad(50.0)), cos(deg_to_rad(50.0)), 0)
	_world.add_plane(Plane(normal, normal.dot(Vector3(0, 2.0, 0))), &"stone", 1,
			AABB(Vector3(0, -1, -3), Vector3(run, 3.5, 6)))
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.1, 2.0, 0))

	_walker.step(state, Vector3(2, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
	assert_eq(state.where, CylinderWalker.Where.SLIDING, "set down on the steep slope: Sliding")
	var from: Vector3 = state.feet
	for index: int in 5:
		_walker.step(state, Vector3(2, 0, 1), 0.1, WorldQuery.MASK_BODY, _events)
		assert_eq(state.where, CylinderWalker.Where.SLIDING, "step %d: still Sliding" % index)

	var down_speed: float = (state.feet.x - from.x) / 0.5
	var across_speed: float = (state.feet.z - from.z) / 0.5
	assert_almost_eq(down_speed, SLIDE_SPEED * cos(deg_to_rad(50.0)), 0.01, "4 x cos 50 down the fall line")
	assert_almost_eq(across_speed, AIR_CONTROL * 1.0, 0.01, "0.3 of the across part")


func test_cannot_stand_ground_level_with_the_feet_is_a_wall_not_a_fall() -> void:
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(6, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(1, -1, -3), Vector3(4, 1, 6)), &"deep_water")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(0.55, 0, 0))

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_walker.pieces_undone_last_step, 1, "the piece onto deep water is undone")
	assert_true(state.feet.distance_to(Vector3(0.95, 0, 0)) <= TOLERANCE,
			"the feet stay on the last stone, got %s" % state.feet)
	assert_eq(state.ground.ground_kind, &"stone")
	assert_eq(_events.size(), 0, "a wall, not a fall: no event")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)


func test_a_gap_narrower_than_the_radius_is_crossed_on_ground_by_the_gap_rule() -> void:
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(0.25, -1, -3), Vector3(5, 1, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.35, 0, 0))

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
	var over_gap: bool = state.ground.by_gap
	var over_at: float = state.feet.x
	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_true(over_gap, "the piece over the gap stood by the gap rule (x %f)" % over_at)
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)
	assert_false(state.ground.by_gap, "past the gap the middle line finds ground again")
	assert_eq(_count(WalkEvent.Kind.LEFT_GROUND), 0)
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE)


func test_a_wide_gap_walked_onto_from_its_edge_leaves_the_ground_once() -> void:
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	_world.add_box(AABB(Vector3(0.5, -1, -3), Vector3(5, 1, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.35, 0, 0))

	_walker.step(state, Vector3(5, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LEFT_GROUND), 1, "LEFT_GROUND once")
	assert_eq(state.where, CylinderWalker.Where.IN_AIR)
	assert_almost_eq(_walker.air_time_last_step, 0.02, 0.0000001, "one fifth of the step is the air step's")
	assert_almost_eq(state.highest_feet, 0.0, TOLERANCE, "the fall counts from the height it walked")
	# Stories 019 and 020's air step then runs those 0.02 s: the foot is on the lip, so the body is
	# carried on at `slide_speed` (4 m/s) from the leaving piece's 0.05, with no fall speed.
	assert_almost_eq(state.feet.x, 0.05 + 4.0 * 0.02, 0.005, "the leaving piece at 0.05, then carried")
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "resting on the lip")
	assert_almost_eq(state.fall_speed, 0.0, TOLERANCE)


func test_steep_ground_exactly_a_centimetre_up_is_set_down_sliding_not_a_wall() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.ground_script = _steep_ground(0.01)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(state.where, CylinderWalker.Where.SLIDING, "0.01 m up is not more than 0.01 m")
	assert_almost_eq(state.feet.y, 0.01, TOLERANCE)
	assert_eq(_walker.pieces_undone_last_step, 0)


func test_steep_ground_more_than_a_centimetre_up_is_a_wall() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.ground_script = _steep_ground(0.0101)
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(1, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)
	assert_eq(state.feet, Vector3.ZERO, "the piece is undone")
	assert_eq(_walker.pieces_undone_last_step, 1)


func test_the_body_and_its_ground_are_written_back_at_the_end_of_the_step() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)

	_walker.step(state, Vector3(3, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)

	var party: BearerId = BearerId.party()
	assert_true(_registry.has_body(party), "the body is in the registry")
	assert_eq(_registry.feet_of(party), state.feet)
	assert_almost_eq(_registry.radius_of(party), WalkerBodies.RADIUS, TOLERANCE)
	var ground: GroundHit = GroundHit.new()
	assert_true(_registry.ground_view().last_ground_of(party, ground))
	assert_eq(ground.ground_kind, &"grass")
	assert_eq(state.last_ground, state.feet, "last_ground follows the feet on ground")


# Lead ruling 1 of party movement story 005: a roof with a real front face, its underside under
# `height + step_height`, is walked under. The lifted body meets the front face; the unlifted sweep
# (from the feet plus `skin`) passes under it and is kept, as it moves further.
func _walk_under_roof(underside: float) -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(2.0, underside, -3.0), Vector3(4.0, 1.0, 6.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	for index: int in 30:
		_walker.step(state, Vector3(5, 0, 0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)
	assert_true(state.feet.x > 2.4, "under the %.2f m roof's front face, got %s" % [underside, state.feet])
	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "still on the floor")
	assert_eq(_count(WalkEvent.Kind.STUCK), 0, "never stuck")


func test_a_roof_with_a_front_face_at_1_85_m_is_walked_under() -> void:
	_walk_under_roof(1.85)


func test_a_roof_with_a_front_face_at_2_0_m_is_walked_under() -> void:
	_walk_under_roof(2.0)


func test_a_roof_with_a_front_face_at_1_75_m_still_stops_the_body() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_world.add_box(AABB(Vector3(2.0, 1.75, -3.0), Vector3(4.0, 1.0, 6.0)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3.ZERO)
	for index: int in 30:
		_walker.step(state, Vector3(5, 0, 0), 1.0 / 60.0, WorldQuery.MASK_BODY, _events)
	assert_true(state.feet.x < 1.61, "stopped at the 1.75 m roof's face, got %s" % state.feet)

# The bounded 1 m wide ramp of `degrees` rising along +x from `x0` (at `y0`) to `x1`.
func _add_ramp(x0: float, x1: float, y0: float, degrees: float) -> void:
	var normal: Vector3 = Vector3(-sin(deg_to_rad(degrees)), cos(deg_to_rad(degrees)), 0)
	var rise: float = (x1 - x0) * tan(deg_to_rad(degrees))
	_world.add_plane(Plane(normal, normal.dot(Vector3(x0, y0, 0))), &"stone", 1,
			AABB(Vector3(x0, y0 - 1.0, -3), Vector3(x1 - x0, rise + 1.0, 6)))


func _stair_height(x: float) -> float:
	if x < STAIR_FOOT:
		return 0.0
	return RISER * mini(RISERS, floori((x - STAIR_FOOT) / TREAD) + 1)


func _steep_ground(height: float) -> GroundHit:
	var hit: GroundHit = GroundHit.new()
	hit.found = true
	hit.height = height
	hit.normal = Vector3(sin(deg_to_rad(50.0)), cos(deg_to_rad(50.0)), 0)
	hit.ground_kind = &"stone"
	return hit


func _count(kind: WalkEvent.Kind) -> int:
	var count: int = 0
	for event: WalkEvent in _events:
		if event.kind == kind:
			count += 1
	return count
