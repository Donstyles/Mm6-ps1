## World queries story 035 (a): `MoverRegistry.body_shape` fills a caller-owned `BodyShape` with a
## body's feet, radius and height as last given to `set_body`, in one lookup; with no body it
## answers false and writes zero to every field, so nothing from an earlier call is left
## (ADR-0010 Decision 8, Decision 2's caller-owned records; amendment 2026-12-13 (fourth)).
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## A body's first cylinder in these tests.
const FIRST_FEET: Vector3 = Vector3(1.0, 0.5, 2.0)
const FIRST_RADIUS: float = 0.35
const FIRST_HEIGHT: float = 1.8
## The same body moved and resized.
const MOVED_FEET: Vector3 = Vector3(-3.0, 0.25, -9.5)
const MOVED_RADIUS: float = 0.6
const MOVED_HEIGHT: float = 2.4

var _registry: MoverRegistry
var _shape: BodyShape


func before_each() -> void:
	_registry = MoverRegistry.new(ClockView.new(), GRID)
	_shape = BodyShape.new()


func test_body_shape_reads_the_cylinder_as_last_set() -> void:
	var id: BearerId = BearerId.for_creature(7)
	_registry.set_body(id, FIRST_FEET, FIRST_RADIUS, FIRST_HEIGHT)

	assert_true(_registry.body_shape(id, _shape), "a set body answers true")
	_assert_shape(_shape, FIRST_FEET, FIRST_RADIUS, FIRST_HEIGHT, "as first set")

	_registry.set_body(id, MOVED_FEET, MOVED_RADIUS, MOVED_HEIGHT)

	assert_true(_registry.body_shape(BearerId.for_creature(7), _shape),
			"any BearerId equal to it reads the same body")
	_assert_shape(_shape, MOVED_FEET, MOVED_RADIUS, MOVED_HEIGHT, "after the move, not the stale cylinder")


func test_body_shape_with_no_body_answers_false_and_leaves_nothing_from_before() -> void:
	var id: BearerId = BearerId.hero(2)
	_registry.set_body(id, MOVED_FEET, MOVED_RADIUS, MOVED_HEIGHT)
	_registry.body_shape(id, _shape)

	assert_false(_registry.body_shape(BearerId.for_creature(99), _shape), "never set answers false")
	_assert_shape(_shape, Vector3.ZERO, 0.0, 0.0, "never set, after a full read")

	_registry.body_shape(id, _shape)
	_registry.remove_body(id)

	assert_false(_registry.body_shape(id, _shape), "removed answers false")
	_assert_shape(_shape, Vector3.ZERO, 0.0, 0.0, "removed, after a full read")


func test_body_shape_takes_a_negative_radius_or_height_as_zero() -> void:
	var id: BearerId = BearerId.party()
	_registry.set_body(id, FIRST_FEET, -1.0, -2.0)

	assert_true(_registry.body_shape(id, _shape))
	_assert_shape(_shape, FIRST_FEET, 0.0, 0.0, "negative sizes")


func test_body_shape_answers_what_the_three_single_reads_answer_for_every_body() -> void:
	var ids: Array[BearerId] = [BearerId.party(), BearerId.hero(0), BearerId.hero(3),
			BearerId.for_creature(1), BearerId.for_creature(12), BearerId.for_creature(40)]
	for i: int in ids.size():
		_registry.set_body(ids[i], Vector3(i * 1.7 - 4.0, i * 0.3, 5.0 - i * 2.2),
				0.2 + i * 0.15, 1.0 + i * 0.4)
	_registry.remove_body(ids[4])

	for id: BearerId in ids:
		var has: bool = _registry.body_shape(id, _shape)
		assert_eq(has, _registry.has_body(id), "%s: has a body" % id.describe())
		_assert_shape(_shape, _registry.feet_of(id), _registry.radius_of(id), _registry.height_of(id),
				id.describe())


func test_body_shape_writes_the_callers_record_and_makes_none() -> void:
	var id: BearerId = BearerId.for_creature(3)
	_registry.set_body(id, FIRST_FEET, FIRST_RADIUS, FIRST_HEIGHT)
	var kept: BodyShape = _shape

	_registry.body_shape(id, _shape)
	_registry.set_body(id, MOVED_FEET, MOVED_RADIUS, MOVED_HEIGHT)

	assert_true(_shape == kept, "the caller's record is the one written")
	_assert_shape(_shape, FIRST_FEET, FIRST_RADIUS, FIRST_HEIGHT,
			"a copy: moving the body later does not change an answer already given")


func _assert_shape(shape: BodyShape, feet: Vector3, radius: float, height: float, context: String) -> void:
	assert_eq(shape.feet, feet, "%s: feet" % context)
	assert_eq(shape.radius, radius, "%s: radius" % context)
	assert_eq(shape.height, height, "%s: height" % context)
