## Party movement story 012b (lead ruling 2 of story 012): the walker appends a `STEPPED_UP` walk
## event for each step-up on the ground, carrying its rise, so Movement can feed
## `EyeLift.note_rise` (GDD rule 9). A slope's own climb is no step: walking a walkable ramp gives
## none, onto it, along it or off its top. Lead ruling 2 (after build): a step down a riser
## appends `STEPPED_DOWN`, its `rise` the drop (positive); a slope walked down gives none.
extends "res://tests/support/test_case.gd"

## Rises are compared to a tenth of a millimetre (story 018's tolerance).
const TOLERANCE: float = 0.0001
## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## The walk the story names, m/s along +X.
const WALK: Vector3 = Vector3(5.0, 0.0, 0.0)
## Where the riser or the ramp begins, m along +X.
const FOOT: float = 2.0
## P1's stair (ADR-0010 P1 probe): 0.4 m risers on 0.6 m treads.
const RISER: float = 0.4
const TREAD: float = 0.6
const RISERS: int = 5
## The walkable slope the criterion names, degrees, and how far it runs, m.
const SLOPE_DEG: float = 40.0
const RAMP_RUN: float = 4.0

var _world: FakeWorldQuery
var _registry: MoverRegistry
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	_registry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	_walker = WalkerBodies.walker(_world, null, _registry)
	_events.clear()


func test_a_0_4_m_riser_walked_on_ground_gives_one_stepped_up_of_0_4() -> void:
	_world.add_box(AABB(Vector3(FOOT, 0, -3), Vector3(8, RISER, 6)), &"stone")
	var state: WalkerState = _walk_frames(60)

	assert_almost_eq(state.feet.y, RISER, TOLERANCE, "the party is on the step")
	var ups: Array[WalkEvent] = _of(WalkEvent.Kind.STEPPED_UP)
	assert_eq(ups.size(), 1, "one STEPPED_UP")
	if ups.size() == 1:
		assert_almost_eq(ups[0].rise, RISER, TOLERANCE, "its rise is the riser's")


func test_a_stair_of_five_risers_gives_five_stepped_ups_each_of_a_riser() -> void:
	for k: int in range(1, RISERS + 1):
		_world.add_box(AABB(Vector3(FOOT + TREAD * (k - 1), 0, -3), Vector3(TREAD, RISER * k, 6)), &"stone")
	_world.add_box(AABB(Vector3(FOOT + TREAD * RISERS, 0, -3), Vector3(4, RISER * RISERS, 6)), &"stone")
	_walk_frames(90)

	var ups: Array[WalkEvent] = _of(WalkEvent.Kind.STEPPED_UP)
	assert_eq(ups.size(), RISERS, "one STEPPED_UP a riser")
	for event: WalkEvent in ups:
		assert_almost_eq(event.rise, RISER, TOLERANCE, "each rise is a riser")


func test_a_40_degree_slope_walked_to_its_top_gives_no_stepped_up() -> void:
	var top: float = RAMP_RUN * tan(deg_to_rad(SLOPE_DEG))
	var normal: Vector3 = Vector3(-sin(deg_to_rad(SLOPE_DEG)), cos(deg_to_rad(SLOPE_DEG)), 0)
	_world.add_plane(Plane(normal, normal.dot(Vector3(FOOT, 0, 0))), &"stone", 1,
			AABB(Vector3(FOOT, -1.0, -3), Vector3(RAMP_RUN, top + 1.0, 6)))
	_world.add_box(AABB(Vector3(FOOT + RAMP_RUN, 0, -3), Vector3(8, top, 6)), &"stone")
	var state: WalkerState = _walk_frames(120)

	assert_almost_eq(state.feet.y, top, TOLERANCE, "on the top")
	assert_eq(_of(WalkEvent.Kind.STEPPED_UP).size(), 0, "a slope's climb is no step")


func test_a_flat_walk_gives_no_stepped_up() -> void:
	_walk_frames(30)

	assert_eq(_of(WalkEvent.Kind.STEPPED_UP).size(), 0)


func test_a_0_4_m_riser_walked_down_on_ground_gives_one_stepped_down_of_0_4() -> void:
	_world.add_box(AABB(Vector3(-4, 0, -3), Vector3(4 + FOOT, RISER, 6)), &"stone")
	var state: WalkerState = _walk_frames(60, Vector3(0, RISER, 0))

	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "the party is on the floor below")
	assert_eq(_of(WalkEvent.Kind.LEFT_GROUND).size(), 0, "walked down on the ground")
	var downs: Array[WalkEvent] = _of(WalkEvent.Kind.STEPPED_DOWN)
	assert_eq(downs.size(), 1, "one STEPPED_DOWN")
	if downs.size() == 1:
		assert_almost_eq(downs[0].rise, RISER, TOLERANCE, "its rise holds the drop")
	assert_eq(_of(WalkEvent.Kind.STEPPED_UP).size(), 0, "no STEPPED_UP")


func test_a_40_degree_slope_walked_down_gives_no_stepped_down() -> void:
	var top: float = RAMP_RUN * tan(deg_to_rad(SLOPE_DEG))
	var normal: Vector3 = Vector3(sin(deg_to_rad(SLOPE_DEG)), cos(deg_to_rad(SLOPE_DEG)), 0)
	_world.add_box(AABB(Vector3(-4, 0, -3), Vector3(4 + FOOT, top, 6)), &"stone")
	_world.add_plane(Plane(normal, normal.dot(Vector3(FOOT, top, 0))), &"stone", 1,
			AABB(Vector3(FOOT, -1.0, -3), Vector3(RAMP_RUN, top + 1.0, 6)))
	var state: WalkerState = _walk_frames(120, Vector3(0, top, 0))

	assert_almost_eq(state.feet.y, 0.0, TOLERANCE, "on the floor below")
	assert_eq(_of(WalkEvent.Kind.LEFT_GROUND).size(), 0, "walked down on the ground")
	assert_eq(_of(WalkEvent.Kind.STEPPED_DOWN).size(), 0, "a slope's descent is no step")


# `count` frames of `WALK` from `from` (the origin by default), On ground; every event kept.
func _walk_frames(count: int, from: Vector3 = Vector3.ZERO) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(from)
	for index: int in count:
		_walker.step(state, WALK, DT, WorldQuery.MASK_BODY, _events)
	return state


func _of(kind: WalkEvent.Kind) -> Array[WalkEvent]:
	var found: Array[WalkEvent] = []
	for event: WalkEvent in _events:
		if event.kind == kind:
			found.append(event)
	return found
