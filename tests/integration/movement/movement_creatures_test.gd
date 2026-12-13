## Party movement story 009: a creature is solid to the party, then pressed through after
## `shove_delay` at `shove_factor`; a barring creature is always a wall; standing inside a creature
## eases the party out on the ground; a creature's top is no landing, the party slides off toward
## where it came from and the fall height runs on; with no room, `returned(stuck)` (GDD rule 14;
## AC-16, AC-32, AC-41, AC-42's movement part). Driven a frame at a time by `MovementRig` over
## `MovementTestPlace`'s plain shapes, creatures as `MoverRegistry` bodies, the barring mark from a
## `FakeBarringView`.
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## Distances are compared to 2 cm, speeds to 0.05 m/s (QA test cases).
const DISTANCE: float = 0.02
const SPEED: float = 0.05
## A fall height is compared to 5 cm (AC-42).
const HEIGHT: float = 0.05
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The stat's figure the criteria name, m/s, and a slower walk for the drops that must land near.
const WALK: float = 5.0
const SLOW: float = 2.0
## The starting knobs the criteria read (movement_tuning.json).
const SHOVE_DELAY: float = 0.25
const SHOVE_FACTOR: float = 0.35
const ACCEL_TIME: float = 0.12
const BODY_RADIUS: float = 0.4
## The stand-in creature: 1.0 m across, the party's height (AC-16).
const CREATURE_RADIUS: float = 0.5
const CREATURE_HEIGHT: float = 1.8
## AC-41 and AC-42's creature: 3.2 m tall, 2.0 m across.
const TALL: float = 3.2
const TALL_RADIUS: float = 1.0

var _rig: MovementRig
var _heard: Array[String] = []
var _landings: Array[Vector2] = []
var _pressed: Array[BearerId] = []
var _returned: Array[StringName] = []


func before_each() -> void:
	_heard.clear()
	_landings.clear()
	_pressed.clear()
	_returned.clear()


func after_each() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _start(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO,
		walk_speed: float = WALK) -> MovementRig:
	_rig = MovementRig.new(place, feet, 0.0, walk_speed)
	_rig.movement.left_ground.connect(func() -> void: _heard.append("left_ground"))
	_rig.movement.landed.connect(func(height: float, speed: float) -> void:
		_heard.append("landed")
		_landings.append(Vector2(height, speed)))
	_rig.movement.pressed_through.connect(func(creature: BearerId) -> void:
		_heard.append("pressed_through")
		_pressed.append(creature))
	_rig.movement.returned.connect(func(cause: StringName) -> void:
		_heard.append("returned")
		_returned.append(cause))
	return _rig


func _flat_speed(from: Vector3, to: Vector3) -> float:
	return Vector2(to.x - from.x, to.z - from.z).length() / DT


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# Walks forward off the place's top until the feet rest on a creature's top `top` m up In the air,
# then lets go of `move`; runs on until `seconds` have passed since leaving the ground. Answers the
# feet seen on the top (Vector3.INF when the top was never met).
func _drop_onto_top(rig: MovementRig, top: float, seconds: float) -> Vector3:
	rig.input.set_move(FORWARD)
	var on_top: Vector3 = Vector3.INF
	var left_at: int = -1
	for index: int in roundi(6.0 / DT):
		rig.frame(DT)
		var feet: Vector3 = rig.movement.feet()
		if left_at < 0 and rig.movement.where() == CylinderWalker.Where.IN_AIR:
			left_at = index
		if on_top == Vector3.INF and rig.movement.where() == CylinderWalker.Where.IN_AIR \
				and absf(feet.y - top) < 0.01:
			on_top = feet
			rig.input.set_move(Vector2.ZERO)
		if left_at >= 0 and float(index - left_at) * DT >= seconds:
			break
	return on_top


# ---- AC-16: solid at first, then pressed through ------------------------------------------------

func test_an_ordinary_creature_stops_the_party_for_shove_delay_then_is_pressed_through_at_1_75() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	var creature: BearerId = rig.add_creature(1, Vector3(0.0, 0.0, -2.0), CREATURE_RADIUS,
			CREATURE_HEIGHT)
	var touch: float = -2.0 + CREATURE_RADIUS + BODY_RADIUS
	rig.input.set_move(FORWARD)
	var touched_at: int = -1
	var passed_at: int = -1
	var left_at: int = -1
	var full_at: int = -1
	var slowest_inside: float = INF
	var fastest_inside: float = 0.0
	for index: int in roundi(4.0 / DT):
		var before: Vector3 = rig.movement.feet()
		rig.frame(DT)
		var feet: Vector3 = rig.movement.feet()
		var speed: float = _flat_speed(before, feet)
		if touched_at < 0 and feet.z <= touch + 0.001:
			touched_at = index
		if touched_at >= 0 and passed_at < 0 and feet.z < touch - 0.001:
			passed_at = index
		if before.z < -1.7 and feet.z > -2.3:
			slowest_inside = minf(slowest_inside, speed)
			fastest_inside = maxf(fastest_inside, speed)
		if left_at < 0 and feet.z < -2.0 - CREATURE_RADIUS - BODY_RADIUS:
			left_at = index
		if left_at >= 0 and full_at < 0 and speed >= WALK - SPEED:
			full_at = index
	assert_true(touched_at >= 0 and passed_at >= 0 and left_at >= 0 and full_at >= 0,
			"touched %d, passed %d, left %d, full %d" % [touched_at, passed_at, left_at, full_at])
	var held: float = float(passed_at - touched_at) * DT
	assert_ge(held, SHOVE_DELAY - DT, "stopped for shove_delay, got %.3f s" % held)
	assert_le(held, SHOVE_DELAY + 3.0 * DT, "stopped for shove_delay, got %.3f s" % held)
	assert_almost_eq(slowest_inside, WALK * SHOVE_FACTOR, SPEED, "the slowest speed inside it")
	assert_almost_eq(fastest_inside, WALK * SHOVE_FACTOR, SPEED, "the fastest speed inside it")
	assert_eq(_pressed.size(), 1, "pressed through once")
	if _pressed.size() == 1:
		assert_true(_pressed[0].equals(creature), "with that creature")
	assert_le(float(full_at - left_at) * DT, ACCEL_TIME + DT, "full speed within accel_time")


func test_stopping_before_shove_delay_starts_the_count_again() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.add_creature(1, Vector3(0.0, 0.0, -2.0), CREATURE_RADIUS, CREATURE_HEIGHT)
	var touch: float = -2.0 + CREATURE_RADIUS + BODY_RADIUS
	rig.input.set_move(FORWARD)
	rig.frames(roundi(0.2 / DT), DT)
	var walked_into: float = 0.0
	for round_index: int in 3:
		rig.input.set_move(Vector2.ZERO)
		rig.frames(roundi(0.2 / DT), DT)
		rig.input.set_move(FORWARD)
		rig.frames(roundi(0.15 / DT), DT)
		walked_into += 0.15
	assert_ge(rig.movement.feet().z, touch - 0.001,
			"never passed after %.2f s walked into it in short tries" % walked_into)
	assert_eq(_pressed.size(), 0, "nothing pressed through")


func test_two_creatures_met_together_are_each_pressed_through_once_at_one_shove_factor() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	var left: BearerId = rig.add_creature(1, Vector3(-CREATURE_RADIUS, 0.0, -2.0), CREATURE_RADIUS,
			CREATURE_HEIGHT)
	var right: BearerId = rig.add_creature(2, Vector3(CREATURE_RADIUS, 0.0, -2.0), CREATURE_RADIUS,
			CREATURE_HEIGHT)
	rig.input.set_move(FORWARD)
	var slowest_inside: float = INF
	for index: int in roundi(4.0 / DT):
		var before: Vector3 = rig.movement.feet()
		rig.frame(DT)
		if before.z < -1.8 and rig.movement.feet().z > -2.2:
			slowest_inside = minf(slowest_inside, _flat_speed(before, rig.movement.feet()))
	assert_true(rig.movement.feet().z < -3.0, "through both, got %s" % rig.movement.feet())
	assert_eq(_pressed.size(), 2, "each pressed through once")
	if _pressed.size() == 2:
		assert_true(_pressed[0].equals(left) or _pressed[1].equals(left), "the left one")
		assert_true(_pressed[0].equals(right) or _pressed[1].equals(right), "the right one")
	assert_almost_eq(slowest_inside, WALK * SHOVE_FACTOR, SPEED, "shove_factor applies once")


func test_six_creatures_in_a_closed_ring_are_left_within_3_s() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	for index: int in 6:
		var angle: float = TAU * float(index) / 6.0
		rig.add_creature(index + 1, Vector3(-sin(angle), 0.0, -cos(angle)), CREATURE_RADIUS,
				CREATURE_HEIGHT)
	rig.input.set_move(FORWARD)
	rig.frames(roundi(3.0 / DT), DT)
	var out: float = _flat_distance(rig.movement.feet(), Vector3.ZERO)
	assert_ge(out, 1.0 + CREATURE_RADIUS + BODY_RADIUS - 0.01, "outside the ring, got %.3f" % out)


func test_a_barring_creature_walked_at_for_10_s_is_not_passed() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	var creature: BearerId = rig.add_creature(1, Vector3(0.0, 0.0, -2.0), CREATURE_RADIUS,
			CREATURE_HEIGHT)
	rig.barring.mark(creature)
	rig.input.set_move(FORWARD)
	rig.frames(roundi(10.0 / DT), DT)
	assert_ge(rig.movement.feet().z, -2.0 + CREATURE_RADIUS + BODY_RADIUS - 0.001,
			"not passed, got %s" % rig.movement.feet())
	assert_eq(_pressed.size(), 0, "nothing pressed through")


# ---- AC-32: standing inside a creature ---------------------------------------------------------

func test_standing_still_inside_a_creature_0_5_m_from_a_ledge_is_eased_out_on_the_ground() -> void:
	var start: Vector3 = Vector3(0.0, 1.0, -MovementTestPlace.NEAR + 0.5)
	var rig: MovementRig = _start(MovementTestPlace.ledge(1.0), start)
	var middle: Vector3 = start + Vector3(0.0, 0.0, 0.2)
	rig.add_creature(1, middle, CREATURE_RADIUS, CREATURE_HEIGHT)
	rig.frames(roundi(2.0 / DT), DT)
	var apart: float = _flat_distance(rig.movement.feet(), middle)
	assert_ge(apart, CREATURE_RADIUS + BODY_RADIUS - 0.01, "no longer overlaps, got %.3f" % apart)
	assert_almost_eq(rig.movement.feet().y, 1.0, DISTANCE, "still on the top")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)
	assert_eq(_heard.count("left_ground"), 0, "never left the ground")


# ---- AC-16, AC-41, AC-42: a creature's top -------------------------------------------------------

func test_walking_off_a_1_m_ledge_onto_a_creature_slides_off_toward_the_ledge_onto_the_floor() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(1.0), Vector3(0.0, 1.0, 0.0))
	var middle: Vector3 = Vector3(0.0, 0.0, -3.5)
	rig.add_creature(1, middle, CREATURE_RADIUS, 0.5)
	var on_top: Vector3 = _drop_onto_top(rig, 0.5, 2.0)
	assert_true(on_top != Vector3.INF, "came down on the creature's top")
	var feet: Vector3 = rig.movement.feet()
	assert_almost_eq(feet.y, 0.0, DISTANCE, "on the floor within 2 s")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)
	assert_true(feet.z > middle.z + CREATURE_RADIUS + BODY_RADIUS - 0.01
			and feet.z < -MovementTestPlace.NEAR, "between the ledge and the creature, got %s" % feet)
	assert_eq(_heard.count("landed"), 1, "one landing")
	if _landings.size() == 1:
		assert_almost_eq(_landings[0].x, 1.0, HEIGHT, "the whole height")


func test_a_landing_on_the_far_half_of_a_barring_creature_ends_on_the_road_on_the_banks_side() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(5.0), Vector3(0.0, 5.0, 0.0))
	var middle: Vector3 = Vector3(0.0, 0.0, -4.0)
	rig.barring.mark(rig.add_creature(1, middle, TALL_RADIUS, TALL))
	var on_top: Vector3 = _drop_onto_top(rig, TALL, 3.0)
	assert_true(on_top != Vector3.INF and on_top.z < middle.z,
			"came down on the far half of its top, got %s" % on_top)
	var feet: Vector3 = rig.movement.feet()
	assert_almost_eq(feet.y, 0.0, DISTANCE, "on the road")
	assert_true(feet.z > middle.z + TALL_RADIUS and feet.z < -MovementTestPlace.NEAR,
			"on the bank's side, got %s" % feet)
	assert_eq(_heard, ["left_ground", "landed"] as Array[String], "nothing announced at the top")
	if _landings.size() == 1:
		assert_almost_eq(_landings[0].x, 5.0, HEIGHT, "one landing at 5 m")


func test_a_barring_creature_against_the_banks_foot_returns_the_party_stuck_with_no_landing() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(5.0), Vector3(0.0, 5.0, 0.0), SLOW)
	var middle: Vector3 = Vector3(0.0, 0.0, -MovementTestPlace.NEAR - TALL_RADIUS)
	rig.barring.mark(rig.add_creature(1, middle, TALL_RADIUS, TALL))
	var on_top: Vector3 = _drop_onto_top(rig, TALL, 2.0)
	assert_true(on_top != Vector3.INF, "came down on the creature's top")
	assert_eq(_returned, [&"stuck"] as Array[StringName], "returned with stuck once")
	assert_eq(_heard.count("landed"), 0, "no landing")
	assert_almost_eq(rig.movement.feet().y, 5.0, DISTANCE, "back on the bank")
	assert_eq(rig.movement.where(), CylinderWalker.Where.ON_GROUND)


func test_a_drop_from_10_5_m_onto_a_3_2_m_creature_lands_once_at_10_5() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(10.5), Vector3(0.0, 10.5, 0.0), SLOW)
	rig.add_creature(1, Vector3(0.0, 0.0, -4.5), TALL_RADIUS, TALL)
	var on_top: Vector3 = _drop_onto_top(rig, TALL, 3.0)
	assert_true(on_top != Vector3.INF, "came down on the creature's top")
	assert_almost_eq(rig.movement.feet().y, 0.0, DISTANCE, "on the floor")
	assert_eq(_heard.count("landed"), 1, "one landing")
	if _landings.size() == 1:
		assert_almost_eq(_landings[0].x, 10.5, HEIGHT, "the whole height, not 7.3")
