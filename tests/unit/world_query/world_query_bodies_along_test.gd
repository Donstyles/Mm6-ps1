## World queries story 004: `MoverRegistry.bodies_along` lists every body whose cylinder, grown by
## `pad`, a segment meets, but the shooter, nearest first by entry fraction, ties in bearer order
## (ADR-0010 Decisions 8 and 10, Key Interfaces; Validation 9's `bodies_along` order, ties and
## exclude).
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## A body's radius and height for these tests: a creature of the party's size.
const RADIUS: float = 0.35
const HEIGHT: float = 1.8
## The story's 10 m line, at chest height.
const FROM: Vector3 = Vector3(0, 1, 0)
const TO: Vector3 = Vector3(10, 1, 0)
const LENGTH: float = 10.0
## The story's pad: a shot's radius that reaches a body 0.1 m beside the line.
const SHOT_PAD: float = 0.15
## Fractions are compared to within a tenth of a millimetre over the 10 m line.
const TOLERANCE: float = 0.00001
## Bodies set far off so each query covers fewer squares than there are bodies and is answered
## through the grid, not by walking every body.
const FAR_BODIES: int = 40

var _registry: MoverRegistry
var _ids: Array[BearerId] = []
var _fractions: PackedFloat32Array = PackedFloat32Array()
var _shooter: BearerId = BearerId.hero(1)


func before_each() -> void:
	_registry = MoverRegistry.new(ClockView.new(), GRID)
	for number: int in FAR_BODIES:
		_registry.set_body(BearerId.for_creature(1000 + number), Vector3(500.0 + number, 0, 500.0),
				RADIUS, HEIGHT)
	_registry.set_body(_shooter, Vector3.ZERO, RADIUS, HEIGHT)


func test_bodies_come_nearest_first_with_their_entry_fractions_and_not_the_shooter() -> void:
	_registry.set_body(BearerId.for_creature(1), Vector3(7, 0, 0), RADIUS, HEIGHT)
	_registry.set_body(BearerId.for_creature(2), Vector3(3, 0, 0), RADIUS, HEIGHT)
	_registry.set_body(BearerId.for_creature(3), Vector3(5, 0, 0), RADIUS, HEIGHT)

	_registry.bodies_along(FROM, TO, 0.0, _shooter, _ids, _fractions)

	_assert_ids([BearerId.for_creature(2), BearerId.for_creature(3), BearerId.for_creature(1)],
			"3, 5 and 7 m in order, the shooter left out")
	_assert_fractions([(3 - RADIUS) / LENGTH, (5 - RADIUS) / LENGTH, (7 - RADIUS) / LENGTH],
			"entry at each body's near side")


func test_the_shooter_is_met_at_fraction_0_when_not_excluded() -> void:
	_registry.set_body(BearerId.for_creature(2), Vector3(3, 0, 0), RADIUS, HEIGHT)

	_registry.bodies_along(FROM, TO, 0.0, null, _ids, _fractions)

	_assert_ids([_shooter, BearerId.for_creature(2)], "a line starting inside a body meets it first")
	_assert_fractions([0.0, (3 - RADIUS) / LENGTH], "starting inside counts at 0")


func test_two_bodies_entered_at_the_same_fraction_come_in_bearer_order() -> void:
	# Set in both orders, so the answer cannot come from the order the grid holds them in.
	var orders: Array[PackedInt32Array] = [PackedInt32Array([9, 4]), PackedInt32Array([4, 9])]
	for numbers: PackedInt32Array in orders:
		_registry.remove_body(BearerId.for_creature(4))
		_registry.remove_body(BearerId.for_creature(9))
		for number: int in numbers:
			var side: float = 0.2 if number == 9 else -0.2
			_registry.set_body(BearerId.for_creature(number), Vector3(5, 0, side), RADIUS, HEIGHT)

		_registry.bodies_along(FROM, TO, 0.0, _shooter, _ids, _fractions)

		_assert_ids([BearerId.for_creature(4), BearerId.for_creature(9)], "set %s" % numbers)
		assert_eq(_fractions[0], _fractions[1], "set %s: entered at the same fraction" % numbers)


func test_a_body_beside_the_line_is_met_only_within_the_pad() -> void:
	var id: BearerId = BearerId.for_creature(2)
	_registry.set_body(id, Vector3(5, 0, RADIUS + 0.1), RADIUS, HEIGHT)

	_registry.bodies_along(FROM, TO, 0.0, _shooter, _ids, _fractions)
	_assert_ids([], "0.1 m beside the line, pad 0")

	_registry.bodies_along(FROM, TO, SHOT_PAD, _shooter, _ids, _fractions)
	_assert_ids([id], "0.1 m beside the line, pad 0.15")
	var grown: float = RADIUS + SHOT_PAD
	var half_chord: float = sqrt(grown * grown - (RADIUS + 0.1) * (RADIUS + 0.1))
	_assert_fractions([(5 - half_chord) / LENGTH], "entry through the grown side")


func test_a_body_whose_height_band_the_line_passes_over_is_missed() -> void:
	_registry.set_body(BearerId.for_creature(2), Vector3(5, 0, 0), RADIUS, HEIGHT)
	var over: Vector3 = Vector3(0, HEIGHT + 0.2, 0)

	_registry.bodies_along(FROM + over, TO + over, 0.0, _shooter, _ids, _fractions)
	_assert_ids([], "0.2 m over its top")
	_registry.bodies_along(FROM + over, TO + over, SHOT_PAD, _shooter, _ids, _fractions)
	_assert_ids([], "0.2 m over its top, pad 0.15")


func test_a_line_coming_down_enters_through_the_grown_top() -> void:
	var id: BearerId = BearerId.for_creature(2)
	_registry.set_body(id, Vector3(5, 0, 0), RADIUS, HEIGHT)
	var from: Vector3 = Vector3(5, 3, 0)
	var to: Vector3 = Vector3(5, 0, 0.1)

	_registry.bodies_along(from, to, 0.0, _shooter, _ids, _fractions)
	_assert_ids([id], "down through the top")
	_assert_fractions([(3 - HEIGHT) / 3.0], "entry at the top")

	_registry.bodies_along(from, to, SHOT_PAD, _shooter, _ids, _fractions)
	_assert_fractions([(3 - HEIGHT - SHOT_PAD) / 3.0], "entry at the top grown by the pad")


func test_a_body_reached_only_by_the_pad_across_a_grid_line_is_met() -> void:
	var id: BearerId = BearerId.for_creature(2)
	_registry.set_body(id, Vector3(5, 0, 4.4), RADIUS, HEIGHT)
	var along: Vector3 = Vector3(0, 0, 3.9)

	_registry.bodies_along(FROM + along, TO + along, 0.0, _shooter, _ids, _fractions)
	_assert_ids([], "0.15 m beside the line, in the next square")
	_registry.bodies_along(FROM + along, TO + along, 0.2, _shooter, _ids, _fractions)
	_assert_ids([id], "met through the padded box's squares")


func test_outs_are_cleared_before_they_are_filled() -> void:
	_ids.append(BearerId.for_creature(50))
	_fractions.append(0.5)

	_registry.bodies_along(FROM + Vector3(0, 0, 20), TO + Vector3(0, 0, 20), 0.0, _shooter, _ids,
			_fractions)

	_assert_ids([], "nothing on the line")
	assert_eq(_fractions.size(), 0, "no fractions")


func _assert_ids(expected: Array[BearerId], context: String) -> void:
	var same: bool = _ids.size() == expected.size()
	for i: int in mini(_ids.size(), expected.size()):
		same = same and _ids[i].equals(expected[i])
	assert_true(same, "%s: expected %s, got %s" % [context, _names(expected), _names(_ids)])
	assert_eq(_fractions.size(), _ids.size(), "%s: one fraction a body" % context)


func _assert_fractions(expected: Array[float], context: String) -> void:
	assert_eq(_fractions.size(), expected.size(), "%s: how many" % context)
	for i: int in mini(_fractions.size(), expected.size()):
		assert_almost_eq(_fractions[i], expected[i], TOLERANCE, "%s [%d]" % [context, i])


func _names(ids: Array[BearerId]) -> String:
	var names: PackedStringArray = PackedStringArray()
	for id: BearerId in ids:
		names.append(id.describe())
	return "[%s]" % ", ".join(names)
