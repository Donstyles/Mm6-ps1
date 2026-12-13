## World queries story 003: `MoverRegistry.clip_move` stops a body's flat move at the first body it
## touches whose heights overlap, then slides the rest once along that body's tangent; the party
## is grown by `grow_party_by` (a barring creature's `bar_gap`), named bodies are ignored, and a
## body is never clipped against itself (ADR-0010 Decision 8, Key Interfaces; Validation 9's
## `clip_move`).
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## The story's moving body and the body in its way.
const MOVER_RADIUS: float = 0.4
const OTHER_RADIUS: float = 0.35
const HEIGHT: float = 1.8
## The story's move: 2 m along +x.
const MOVE: Vector3 = Vector3(2, 0, 0)
## The body in the way stands 1.5 m along the move.
const OTHER_AT: Vector3 = Vector3(1.5, 0, 0)
## A barring creature's gap in the story's case (`bar_gap`, Creature behaviour's knob).
const BAR_GAP: float = 0.3
## Fractions and lengths are compared to within a millimetre (the story's tolerance).
const TOLERANCE: float = 0.001
## Bodies set far off so each query covers fewer squares than there are bodies and is answered
## through the grid, not by walking every body.
const FAR_BODIES: int = 40

var _registry: MoverRegistry
var _out: ClipResult
var _no_ignore: Array[BearerId] = []
var _mover: BearerId = BearerId.for_creature(1)


func before_each() -> void:
	_registry = MoverRegistry.new(ClockView.new(), GRID)
	_out = ClipResult.new()
	for number: int in FAR_BODIES:
		_registry.set_body(BearerId.for_creature(1000 + number), Vector3(500.0 + number, 0, 500.0),
				OTHER_RADIUS, HEIGHT)
	_registry.set_body(_mover, Vector3.ZERO, MOVER_RADIUS, HEIGHT)


func test_a_move_stops_where_the_circles_touch() -> void:
	var other: BearerId = BearerId.for_creature(2)
	_registry.set_body(other, OTHER_AT, OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

	assert_almost_eq(_out.fraction, 0.375, TOLERANCE, "stops 0.75 m along a 2 m move")
	assert_true(other.equals(_out.touched), "touched: expected creature 2, got %s" % _name(_out.touched))
	var normal: Vector3 = _normal_at(Vector3.ZERO + MOVE * _out.fraction, OTHER_AT)
	assert_almost_eq(_out.slid_motion.dot(normal), 0.0, TOLERANCE,
			"head on, the slid motion lies along the tangent (none is left across it)")
	assert_almost_eq(_out.slid_motion.length(), 0.0, TOLERANCE, "head on, nothing slides")


func test_the_rest_slides_once_along_the_tangent_at_the_touch() -> void:
	var at: Vector3 = Vector3(1.5, 0, 0.3)
	_registry.set_body(BearerId.for_creature(2), at, OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

	var touch: Vector3 = MOVE * _out.fraction
	assert_almost_eq(touch.distance_to(at), MOVER_RADIUS + OTHER_RADIUS, TOLERANCE,
			"the circles touch at the fraction")
	var normal: Vector3 = _normal_at(touch, at)
	var rest: Vector3 = MOVE * (1.0 - _out.fraction)
	var expected: Vector3 = rest - normal * rest.dot(normal)
	assert_almost_eq(_out.slid_motion.dot(normal), 0.0, TOLERANCE, "nothing across the tangent")
	assert_true(_out.slid_motion.distance_to(expected) <= TOLERANCE,
			"the rest projected on the tangent: expected %s, got %s" % [expected, _out.slid_motion])
	assert_true(_out.slid_motion.length() > 0.1, "an off-centre touch slides")
	assert_true(_out.slid_motion.z < 0.0, "it slides away from the body's side (-z)")


func test_a_body_whose_heights_do_not_overlap_is_passed() -> void:
	_registry.set_body(BearerId.for_creature(2), OTHER_AT + Vector3(0, 2, 0), OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

	_assert_whole()


func test_a_body_named_in_ignore_is_passed() -> void:
	_registry.set_body(BearerId.for_creature(2), OTHER_AT, OTHER_RADIUS, HEIGHT)
	var ignore: Array[BearerId] = [BearerId.for_creature(9), BearerId.for_creature(2)]

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, ignore, 0.0, _out)

	_assert_whole()


func test_a_barring_creature_stops_further_from_the_party_by_grow_party_by() -> void:
	_registry.set_body(BearerId.party(), OTHER_AT, OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)
	var stop_plain: float = MOVE.length() * _out.fraction
	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, BAR_GAP, _out)
	var stop_barring: float = MOVE.length() * _out.fraction

	assert_almost_eq(stop_plain - stop_barring, BAR_GAP, TOLERANCE,
			"stops 0.3 m further from the party (%f against %f)" % [stop_barring, stop_plain])
	assert_true(BearerId.party().equals(_out.touched), "touched the party, got %s" % _name(_out.touched))


func test_grow_party_by_grows_no_body_but_the_party() -> void:
	_registry.set_body(BearerId.hero(0), OTHER_AT, OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, BAR_GAP, _out)

	assert_almost_eq(_out.fraction, 0.375, TOLERANCE, "a hero's body is not grown")


func test_a_body_is_never_clipped_against_itself() -> void:
	_registry.set_body(_mover, OTHER_AT, MOVER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)
	_assert_whole()

	_registry.remove_body(_mover)
	_registry.set_body(BearerId.party(), OTHER_AT, MOVER_RADIUS, HEIGHT)
	_registry.clip_move(BearerId.party(), Vector3.ZERO, MOVE, _no_ignore, BAR_GAP, _out)
	_assert_whole()


func test_the_first_body_touched_is_the_one_answered() -> void:
	_registry.set_body(BearerId.for_creature(2), Vector3(1.8, 0, 0), OTHER_RADIUS, HEIGHT)
	_registry.set_body(BearerId.for_creature(3), Vector3(1.2, 0, 0), OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

	assert_almost_eq(_out.fraction, 0.225, TOLERANCE, "stops at the nearer body")
	assert_true(BearerId.for_creature(3).equals(_out.touched),
			"touched: expected creature 3, got %s" % _name(_out.touched))


func test_two_bodies_touched_at_once_answer_the_first_in_bearer_order() -> void:
	# Set in both orders, so the answer cannot come from the order the grid holds them in.
	var orders: Array[PackedInt32Array] = [PackedInt32Array([5, 4]), PackedInt32Array([4, 5])]
	for ids: PackedInt32Array in orders:
		_registry.remove_body(BearerId.for_creature(4))
		_registry.remove_body(BearerId.for_creature(5))
		for number: int in ids:
			var side: float = 0.3 if number == 5 else -0.3
			_registry.set_body(BearerId.for_creature(number), Vector3(1.5, 0, side), OTHER_RADIUS,
					HEIGHT)

		_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

		assert_true(BearerId.for_creature(4).equals(_out.touched),
				"set %s: touched: expected creature 4, got %s" % [ids, _name(_out.touched)])


func test_a_body_across_a_grid_line_is_found() -> void:
	var start: Vector3 = Vector3(3.0, 0, -0.5)
	_registry.set_body(BearerId.for_creature(2), Vector3(4.5, 0, -0.5), OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, start, MOVE, _no_ignore, 0.0, _out)

	assert_almost_eq(_out.fraction, 0.375, TOLERANCE, "the body is in the squares x 1, z -1")


func test_a_body_already_touched_stops_a_move_into_it_but_not_one_away() -> void:
	var start: Vector3 = OTHER_AT - Vector3(MOVER_RADIUS + OTHER_RADIUS - 0.01, 0, 0)
	_registry.set_body(BearerId.for_creature(2), OTHER_AT, OTHER_RADIUS, HEIGHT)

	_registry.clip_move(_mover, start, MOVE, _no_ignore, 0.0, _out)
	assert_almost_eq(_out.fraction, 0.0, TOLERANCE, "pressed into: no progress")
	assert_almost_eq(_out.slid_motion.length(), 0.0, TOLERANCE, "head on: no slide")

	_registry.clip_move(_mover, start, -MOVE, _no_ignore, 0.0, _out)
	_assert_whole()


func test_out_is_cleared_before_it_is_filled() -> void:
	_out.fraction = 0.5
	_out.slid_motion = Vector3.ONE
	_out.touched = BearerId.for_creature(50)

	_registry.clip_move(_mover, Vector3.ZERO, MOVE, _no_ignore, 0.0, _out)

	_assert_whole()


func _assert_whole() -> void:
	assert_almost_eq(_out.fraction, 1.0, TOLERANCE, "the move is whole")
	assert_null(_out.touched, "nothing touched, got %s" % _name(_out.touched))
	assert_eq(_out.slid_motion, Vector3.ZERO, "nothing left to slide")


# The flat direction from the other body's middle to the mover's at the touch.
func _normal_at(mover_feet: Vector3, other_feet: Vector3) -> Vector3:
	var flat: Vector3 = mover_feet - other_feet
	flat.y = 0.0
	return flat.normalized()


func _name(id: BearerId) -> String:
	return "null" if id == null else id.describe()
