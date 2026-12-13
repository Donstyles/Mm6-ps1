## World queries story 019: the air step falls exactly (ADR-0010 Decision 4: `t1 = clamp((max -
## v0) / accel, 0, dt)`, drop `v0 t1 + accel t1^2 / 2 + max (dt - t1)`, speed `min(v0 + accel dt,
## max)`); a floor contact with ground on the middle line is the landing, `landed(height, speed)`
## exact at any step length (P4); `cannot_stand` ground is no landing; feet first below the fall-out
## height report `FELL_OUT` (Decision 9); a creature keeps the flat velocity it left with, the party
## takes the handed one. `fall_accel` 22, `fall_speed_max` 30 (`WalkerBodies.party()`).
extends "res://tests/support/test_case.gd"

const FALL_ACCEL: float = 22.0
const FALL_SPEED_MAX: float = 30.0
## The drops and speeds of the criteria are compared to a micrometre.
const EXACT: float = 0.000001

var _world: FakeWorldQuery
var _walker: CylinderWalker
var _events: Array[WalkEvent] = []


func before_each() -> void:
	_world = FakeWorldQuery.new()
	_walker = WalkerBodies.walker(_world)
	_events.clear()


func test_one_step_drops_exactly_from_rest() -> void:
	var state: WalkerState = _in_air(Vector3(0, 100, 0), 0.0)

	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(100.0 - state.feet.y, 0.11, EXACT)
	assert_almost_eq(state.fall_speed, 2.2, EXACT)


func test_a_step_reaching_the_fastest_fall_inside_it_drops_exactly() -> void:
	var state: WalkerState = _in_air(Vector3(0, 100, 0), 29.0)

	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(100.0 - state.feet.y, 2.977273, EXACT)
	assert_almost_eq(state.fall_speed, FALL_SPEED_MAX, EXACT)


func test_a_step_at_the_fastest_fall_drops_its_whole_length() -> void:
	var state: WalkerState = _in_air(Vector3(0, 100, 0), 30.0)

	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(100.0 - state.feet.y, 3.0, EXACT)
	assert_almost_eq(state.fall_speed, FALL_SPEED_MAX, EXACT)


func test_a_5_m_fall_lands_once_with_the_exact_height_and_speed_at_every_step_length() -> void:
	for dt: float in [1.0 / 240.0, 1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]:
		_fall_onto_floor(5.0, dt, &"stone")
		assert_eq(_count(WalkEvent.Kind.LANDED), 1, "one LANDED at dt %f" % dt)
		var landed: WalkEvent = _first(WalkEvent.Kind.LANDED)
		assert_almost_eq(landed.height, 5.0, 0.001, "height at dt %f" % dt)
		assert_almost_eq(landed.speed, 14.832, 0.01, "speed at dt %f" % dt)
		assert_eq(landed.ground_kind, &"stone")


func test_a_20_m_fall_lands_at_the_capped_speed() -> void:
	for dt: float in [1.0 / 240.0, 1.0 / 60.0, 1.0 / 30.0, 0.1, 0.2]:
		var state: WalkerState = _fall_onto_floor(20.0, dt, &"stone")
		assert_eq(_count(WalkEvent.Kind.LANDED), 1, "one LANDED at dt %f" % dt)
		var landed: WalkEvent = _first(WalkEvent.Kind.LANDED)
		assert_almost_eq(landed.height, 20.0, 0.001, "height at dt %f" % dt)
		assert_almost_eq(landed.speed, 29.665, 0.01, "speed at dt %f" % dt)
		assert_eq(state.where, CylinderWalker.Where.ON_GROUND)
		assert_almost_eq(state.feet.y, 0.0, EXACT, "the feet on the floor")
		assert_almost_eq(state.fall_speed, 0.0, EXACT)


func test_a_fall_ending_exactly_at_the_floor_at_a_steps_end_lands_once() -> void:
	_world.add_plane(Plane(Vector3.UP, 0.0), &"stone")
	var state: WalkerState = _in_air(Vector3(0, 0.11, 0), 0.0)

	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)
	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)
	_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.LANDED), 1, "one LANDED")
	assert_almost_eq(_first(WalkEvent.Kind.LANDED).speed, 2.2, 0.001)
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND)


func test_a_fall_onto_cannot_stand_ground_is_no_landing() -> void:
	var state: WalkerState = _fall_onto_floor(5.0, 0.1, &"deep_water")

	assert_eq(_count(WalkEvent.Kind.LANDED), 0, "no LANDED, so no fall harm")
	assert_eq(_count(WalkEvent.Kind.CANNOT_STAND), 1, "returned with cannot_stand")
	assert_almost_eq(state.feet.y, 0.0, 0.001, "the feet rest at the contact")


func test_feet_first_below_the_fall_out_height_report_fell_out_once() -> void:
	_world.fall_out = -10.0
	var state: WalkerState = _in_air(Vector3.ZERO, 0.0)
	var fell_at: int = -1

	for index: int in 40:
		var before: float = state.feet.y
		_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)
		if fell_at < 0 and _count(WalkEvent.Kind.FELL_OUT) == 1:
			fell_at = index
			assert_ge(before, -10.0, "the step that reports it started above the height")
			assert_true(state.feet.y < -10.0, "and ended below it")

	assert_true(fell_at >= 0, "FELL_OUT was reported")
	assert_eq(_count(WalkEvent.Kind.FELL_OUT), 1, "once")


func test_with_no_place_held_nothing_falls_out() -> void:
	var state: WalkerState = _in_air(Vector3.ZERO, 0.0)

	for index: int in 40:
		_walker.step(state, Vector3.ZERO, 0.1, WorldQuery.MASK_BODY, _events)

	assert_eq(_count(WalkEvent.Kind.FELL_OUT), 0)
	assert_true(state.feet.y < -50.0, "it fell a long way")


func test_a_creature_keeps_the_flat_velocity_it_left_the_ground_with() -> void:
	var body: BodyKnobs = WalkerBodies.party()
	body.steer_in_air = false
	_walker = WalkerBodies.walker(_world, body)
	_world.add_box(AABB(Vector3(-5, -1, -3), Vector3(5, 1, 6)), &"stone")
	var state: WalkerState = WalkerBodies.on_ground(Vector3(-0.05, 0, 0))

	_walker.step(state, Vector3(3, 0, 0), 0.1, WorldQuery.MASK_BODY, _events)
	assert_eq(state.where, CylinderWalker.Where.IN_AIR, "set-up: it left the edge")
	# Story 020: the foot on the lip is carried clear first; measure once it falls free.
	for index: int in 20:
		if state.feet.y < -0.5:
			break
		_walker.step(state, Vector3(0, 0, 5), 0.1, WorldQuery.MASK_BODY, _events)
	assert_true(state.feet.y < -0.5, "set-up: it fell clear of the edge")
	for index: int in 4:
		var from: Vector3 = state.feet
		_walker.step(state, Vector3(0, 0, 5), 0.1, WorldQuery.MASK_BODY, _events)
		assert_almost_eq(state.feet.x - from.x, 0.3, 0.0001, "step %d: 3 m/s along x kept" % index)
		assert_almost_eq(state.feet.z - from.z, 0.0, 0.0001, "step %d: the handed velocity is not used" % index)


func test_the_party_moves_in_the_air_by_the_handed_velocity() -> void:
	var state: WalkerState = _in_air(Vector3(0, 100, 0), 0.0)

	_walker.step(state, Vector3(0, 0, 5), 0.1, WorldQuery.MASK_BODY, _events)

	assert_almost_eq(state.feet.z, 0.5, 0.0001)
	assert_almost_eq(state.feet.x, 0.0, 0.0001)


func _in_air(feet: Vector3, fall_speed: float) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(feet)
	state.where = CylinderWalker.Where.IN_AIR
	state.fall_speed = fall_speed
	state.highest_feet = feet.y
	return state


# A fresh world with a floor at y 0 of `kind`; the body falls from `height` at rest until it lands
# or 10 s pass. The events of that fall are in `_events`.
func _fall_onto_floor(height: float, dt: float, kind: StringName) -> WalkerState:
	_world = FakeWorldQuery.new()
	_world.add_plane(Plane(Vector3.UP, 0.0), kind)
	_walker = WalkerBodies.walker(_world)
	_events.clear()
	var state: WalkerState = _in_air(Vector3(0, height, 0), 0.0)
	var steps: int = ceili(10.0 / dt)
	for index: int in steps:
		_walker.step(state, Vector3.ZERO, dt, WorldQuery.MASK_BODY, _events)
		if state.where != CylinderWalker.Where.IN_AIR:
			break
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
