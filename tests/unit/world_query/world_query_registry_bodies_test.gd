## World queries story 002: `MoverRegistry` holds every body as an upright cylinder in a uniform
## grid and finds the bodies near a point (Hits formula 9's distance) or in a box, in bearer order;
## `nearest_point` is Hits rule 26's place of a hit (ADR-0010 Decision 8, Key Interfaces;
## Validation 9's `bodies_near` and grid borders).
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## A body's radius and height for these tests: a creature of the party's size.
const RADIUS: float = 0.35
const HEIGHT: float = 1.8
## Points are compared to within a millimetre (the story's tolerance).
const TOLERANCE: float = 0.001
## Bodies set far off (beyond every query here) so each query covers fewer squares than there are
## bodies and is answered through the grid, not by walking every body.
const FAR_BODIES: int = 40

var _registry: MoverRegistry
var _out: Array[BearerId] = []


func before_each() -> void:
	_registry = MoverRegistry.new(ClockView.new(), GRID)
	for number: int in FAR_BODIES:
		_registry.set_body(BearerId.for_creature(1000 + number), Vector3(500.0 + number, 0, 500.0),
				RADIUS, HEIGHT)


func test_bearer_order_is_party_then_heroes_by_slot_then_creatures_by_number() -> void:
	var ordered: Array[BearerId] = [BearerId.party(), BearerId.hero(0), BearerId.hero(3),
			BearerId.for_creature(2), BearerId.for_creature(10)]
	for i: int in ordered.size():
		for j: int in ordered.size():
			assert_eq(BearerId.before(ordered[i], ordered[j]), i < j,
					"%s before %s" % [ordered[i].describe(), ordered[j].describe()])


func test_bodies_near_finds_bodies_either_side_of_grid_lines_in_bearer_order() -> void:
	_set_border_bodies()

	_registry.bodies_near(Vector3(4, 0, 0), 0.5, _out)
	_assert_ids(_out, [BearerId.hero(2), BearerId.for_creature(7)], "near (4, 0, 0)")

	_registry.bodies_near(Vector3.ZERO, 1.5, _out)
	_assert_ids(_out, [BearerId.party(), BearerId.for_creature(3)], "near the origin")


func test_bodies_near_measures_to_the_cylinder_not_its_middle() -> void:
	_registry.set_body(BearerId.for_creature(1), Vector3(1.8, 0, 0), RADIUS, HEIGHT)

	_registry.bodies_near(Vector3.ZERO, 1.46, _out)
	_assert_ids(_out, [BearerId.for_creature(1)], "the rim at 1.45 m is within 1.46 m")
	_registry.bodies_near(Vector3.ZERO, 1.44, _out)
	_assert_ids(_out, [], "the rim at 1.45 m is beyond 1.44 m")

	_registry.bodies_near(Vector3(1.8, 3.0, 0), 1.21, _out)
	_assert_ids(_out, [BearerId.for_creature(1)], "the top at 1.8 m is 1.2 m below")
	_registry.bodies_near(Vector3(1.8, 3.0, 0), 1.19, _out)
	_assert_ids(_out, [], "the top is beyond 1.19 m")


func test_bodies_near_looks_into_squares_below_zero() -> void:
	_registry.set_body(BearerId.for_creature(4), Vector3(-1, 0, -1), RADIUS, HEIGHT)

	_registry.bodies_near(Vector3(0.2, 0, 0.2), 1.4, _out)
	_assert_ids(_out, [BearerId.for_creature(4)], "a body in square (-1, -1) only")
	_registry.bodies_near(Vector3(0.2, 0, 0.2), 1.3, _out)
	_assert_ids(_out, [], "out of reach")


func test_a_body_moved_across_a_grid_line_is_found_in_its_new_square_only() -> void:
	_set_border_bodies()

	_registry.set_body(BearerId.for_creature(7), Vector3(-3.0, 0, 0), RADIUS, HEIGHT)

	_registry.bodies_near(Vector3(4, 0, 0), 0.5, _out)
	_assert_ids(_out, [BearerId.hero(2)], "gone from its old square")
	_registry.bodies_near(Vector3(-3, 0, 0), 0.5, _out)
	_assert_ids(_out, [BearerId.for_creature(7)], "found once in its new square")
	_registry.bodies_near(Vector3.ZERO, 100.0, _out)
	_assert_ids(_out, [BearerId.party(), BearerId.hero(2), BearerId.for_creature(3),
			BearerId.for_creature(7)], "every body once, whatever the reach")


func test_a_body_is_named_by_equals_not_by_instance() -> void:
	_registry.set_body(BearerId.for_creature(7), Vector3(1, 0, 1), RADIUS, HEIGHT)
	_registry.set_body(BearerId.for_creature(7), Vector3(9, 0, 9), RADIUS, HEIGHT)

	_registry.bodies_near(Vector3.ZERO, 100.0, _out)
	_assert_ids(_out, [BearerId.for_creature(7)], "one body")
	_registry.bodies_near(Vector3(9, 0, 9), 0.5, _out)
	_assert_ids(_out, [BearerId.for_creature(7)], "one body, found through the grid")
	_registry.bodies_near(Vector3(1, 0, 1), 0.5, _out)
	_assert_ids(_out, [], "the second set_body moved it")


func test_a_removed_body_is_found_nowhere() -> void:
	_set_border_bodies()

	_registry.remove_body(BearerId.for_creature(7))
	_registry.remove_body(BearerId.for_creature(99))

	_registry.bodies_near(Vector3(4, 0, 0), 0.5, _out)
	_assert_ids(_out, [BearerId.hero(2)], "near its old place")
	_registry.bodies_near(Vector3.ZERO, 100.0, _out)
	_assert_ids(_out, [BearerId.party(), BearerId.hero(2), BearerId.for_creature(3)], "anywhere")
	_registry.bodies_in_box(AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100)), _out)
	_assert_ids(_out, [BearerId.party(), BearerId.hero(2), BearerId.for_creature(3)], "in any box")
	var to: Vector3 = Vector3(5, 1, 0)
	assert_eq(_registry.nearest_point(BearerId.for_creature(7), to), to,
			"a body not held answers the point asked")


func test_out_is_cleared_before_it_is_filled() -> void:
	_set_border_bodies()
	_out.append(BearerId.for_creature(50))

	_registry.bodies_near(Vector3(40, 0, 40), 0.5, _out)
	_assert_ids(_out, [], "bodies_near with nothing near")
	_out.append(BearerId.for_creature(50))
	_registry.bodies_in_box(AABB(Vector3(40, 0, 40), Vector3.ONE), _out)
	_assert_ids(_out, [], "bodies_in_box with nothing inside")


func test_nearest_point_is_on_the_cylinder_nearest_the_point() -> void:
	var id: BearerId = BearerId.for_creature(1)
	_registry.set_body(id, Vector3.ZERO, RADIUS, HEIGHT)

	_assert_point(_registry.nearest_point(id, Vector3(2, 1, 0)), Vector3(RADIUS, 1, 0), "the side")
	_assert_point(_registry.nearest_point(id, Vector3(0, 5, 2)), Vector3(0, HEIGHT, RADIUS),
			"the top rim")
	_assert_point(_registry.nearest_point(id, Vector3(0.1, -2, 0)), Vector3(0.1, 0, 0), "the bottom")
	_assert_point(_registry.nearest_point(id, Vector3(0.1, 1, 0.1)), Vector3(0.1, 1, 0.1),
			"a point inside is its own nearest point (formula 9: distance 0)")


func test_bodies_in_box_finds_a_body_whose_rim_only_touches_the_box() -> void:
	var id: BearerId = BearerId.for_creature(1)
	_registry.set_body(id, Vector3.ZERO, RADIUS, HEIGHT)

	_registry.bodies_in_box(AABB(Vector3(RADIUS, 0.5, -0.5), Vector3.ONE), _out)
	_assert_ids(_out, [id], "a box touching the rim")
	_registry.bodies_in_box(AABB(Vector3(RADIUS + 0.01, 0.5, -0.5), Vector3.ONE), _out)
	_assert_ids(_out, [], "a box 1 cm off the rim")
	var corner: float = RADIUS * sqrt(0.5) + 0.01
	_registry.bodies_in_box(AABB(Vector3(corner, 0.5, corner), Vector3.ONE), _out)
	_assert_ids(_out, [], "a box off the rim at its corner: the body is round, not square")
	_registry.bodies_in_box(AABB(Vector3(-0.5, HEIGHT + 0.01, -0.5), Vector3.ONE), _out)
	_assert_ids(_out, [], "a box above the top")
	_registry.bodies_in_box(AABB(Vector3(-0.5, HEIGHT, -0.5), Vector3.ONE), _out)
	_assert_ids(_out, [id], "a box resting on the top")


func test_bodies_in_box_lists_bodies_in_bearer_order_across_squares() -> void:
	_set_border_bodies()

	_registry.bodies_in_box(AABB(Vector3(-0.5, 0, -0.5), Vector3(5, 1, 2)), _out)
	_assert_ids(_out, [BearerId.party(), BearerId.hero(2), BearerId.for_creature(3),
			BearerId.for_creature(7)], "every body in the box, once each")
	_registry.bodies_in_box(AABB(Vector3(3.5, 0, -0.5), Vector3(0.45, 1, 1)), _out)
	_assert_ids(_out, [BearerId.hero(2), BearerId.for_creature(7)],
			"a box on the 4 m line reaches the rim of the body past it")


# The story's four bodies either side of the grid lines at x = 0 and x = 4, set out of bearer
# order so the answers' order is the registry's work.
func _set_border_bodies() -> void:
	_registry.set_body(BearerId.for_creature(7), Vector3(3.9, 0, 0), RADIUS, HEIGHT)
	_registry.set_body(BearerId.for_creature(3), Vector3(-0.1, 0, -0.1), RADIUS, HEIGHT)
	_registry.set_body(BearerId.hero(2), Vector3(4.1, 0, 0), RADIUS, HEIGHT)
	_registry.set_body(BearerId.party(), Vector3(1, 0, 1), RADIUS, HEIGHT)


func _assert_ids(actual: Array[BearerId], expected: Array[BearerId], context: String) -> void:
	var same: bool = actual.size() == expected.size()
	for i: int in mini(actual.size(), expected.size()):
		same = same and actual[i].equals(expected[i])
	assert_true(same, "%s: expected %s, got %s" % [context, _names(expected), _names(actual)])


func _assert_point(actual: Vector3, expected: Vector3, context: String) -> void:
	assert_true(actual.distance_to(expected) <= TOLERANCE,
			"%s: expected %s, got %s" % [context, expected, actual])


func _names(ids: Array[BearerId]) -> String:
	var names: PackedStringArray = PackedStringArray()
	for id: BearerId in ids:
		names.append(id.describe())
	return "[%s]" % ", ".join(names)


## Hits story 010 (AC-09) and 027 read a body's cylinder back: as last set, or nothing once removed.
func test_a_body_reads_back_as_last_set_and_reads_as_absent_once_removed() -> void:
	var id: BearerId = BearerId.for_creature(7)
	_registry.set_body(id, Vector3(1.0, 0.5, 2.0), RADIUS, HEIGHT)
	_registry.set_body(id, Vector3(3.0, 0.25, -1.0), 0.6, 2.4)

	assert_true(_registry.has_body(id))
	assert_eq(_registry.feet_of(id), Vector3(3.0, 0.25, -1.0))
	assert_eq(_registry.radius_of(id), 0.6)
	assert_eq(_registry.height_of(id), 2.4)
	assert_true(_registry.has_body(BearerId.for_creature(7)), "any BearerId equal to it reads the same body")

	_registry.remove_body(id)

	assert_false(_registry.has_body(id))
	assert_eq(_registry.feet_of(id), Vector3.ZERO)
	assert_eq(_registry.radius_of(id), 0.0)
	assert_eq(_registry.height_of(id), 0.0)
