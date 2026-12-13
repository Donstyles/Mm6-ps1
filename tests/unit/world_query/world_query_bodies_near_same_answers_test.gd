## World queries story 035 (b): `bodies_near` answers the same ids in the same order as its first
## meaning, over a varied set of bodies (ADR-0010 Decision 8; story 002's criteria). The reference
## is that meaning written over public calls only: every body whose nearest point
## (`nearest_point`, Hits rule 26's arithmetic, the same as story 002's distance) is within
## `reach` of the centre, in bearer order (`BearerId.before`). The bodies are set in a scrambled
## order, sit on and off grid lines and below zero, have radii from 0 to more than two squares and
## heights from 0, and are moved and removed between asks; the asks use reach 0, negative, exact
## edge distances and reaches wide enough that every body is walked in place of the grid.
extends "res://tests/support/test_case.gd"

## The registry's grid side: `registry_grid`'s default (ADR-0010 Decision 8).
const GRID: float = 4.0
## Creature numbers, given in this scrambled order so set order is not bearer order.
const CREATURE_NUMBERS: Array[int] = [17, 3, 250, 9, 1, 64, 2, 33, 120, 5, 48, 7, 11, 90, 26, 4,
		300, 13, 71, 8]
## The radii and heights the bodies cycle through: zero, a party-sized body, wider than a square.
const RADII: Array[float] = [0.35, 0.0, 1.2, 0.5, 9.0, 0.4, 2.0]
const HEIGHTS: Array[float] = [1.8, 0.0, 4.0, 1.2, 2.5]
## Centres asked from: on grid lines and corners, inside squares, below zero, above and below
## the bodies' heights.
const CENTRES: Array[Vector3] = [Vector3.ZERO, Vector3(4, 0, 0), Vector3(-4, 1, -4),
		Vector3(0.2, 0.9, -0.5), Vector3(-7.3, -2.0, 3.1), Vector3(11.9, 5.0, -12.1),
		Vector3(2.0, 3.0, 2.0), Vector3(-0.001, 0.5, 8.0), Vector3(15.5, 0.0, 15.5),
		Vector3(-13.0, 9.0, -1.0)]
## Reaches asked, in metres: none, negative, small, a burst's (5 m plus `Hits.NEAR_PAD`), and wide
## enough that the asked squares outnumber the bodies (every body walked).
const REACHES: Array[float] = [-1.0, 0.0, 0.5, 1.46, 3.0, 5.001, 7.5, 12.0, 40.0, 500.0]

var _registry: MoverRegistry
var _ids: Array[BearerId] = []
var _out: Array[BearerId] = []
var _expected: Array[BearerId] = []
var _mismatches: int = 0


func before_each() -> void:
	_registry = MoverRegistry.new(ClockView.new(), GRID)
	_ids.clear()
	for number: int in CREATURE_NUMBERS:
		_ids.append(BearerId.for_creature(number))
	_ids.insert(5, BearerId.hero(3))
	_ids.insert(9, BearerId.party())
	_ids.insert(2, BearerId.hero(0))
	_ids.insert(14, BearerId.hero(2))
	_ids.append(BearerId.hero(1))
	for i: int in _ids.size():
		_registry.set_body(_ids[i], _feet_for(i), RADII[i % RADII.size()],
				HEIGHTS[i % HEIGHTS.size()])


func test_bodies_near_answers_as_the_reference_at_every_centre_and_reach() -> void:
	_compare_all("as set")

	assert_eq(_mismatches, 0, "asks that differ from the reference")


func test_bodies_near_answers_as_the_reference_after_moves_and_removals() -> void:
	for i: int in range(0, _ids.size(), 3):
		_registry.set_body(_ids[i], _feet_for(i + 7) + Vector3(0.5, -0.25, 1.5),
				RADII[(i + 2) % RADII.size()], HEIGHTS[(i + 1) % HEIGHTS.size()])
	for i: int in range(1, _ids.size(), 5):
		_registry.remove_body(_ids[i])
	_compare_all("after moves and removals")

	for i: int in range(1, _ids.size(), 5):
		_registry.set_body(_ids[i], _feet_for(i + 3), RADII[i % RADII.size()], HEIGHTS[0])
	_compare_all("after the removed are set again")

	assert_eq(_mismatches, 0, "asks that differ from the reference")


func test_bodies_near_takes_a_body_exactly_at_its_edge() -> void:
	var edges: int = 0
	for centre: Vector3 in CENTRES:
		for id: BearerId in _ids:
			var edge: float = _registry.nearest_point(id, centre).distance_to(centre)
			_compare(centre, edge, "edge of %s" % id.describe())
			if _has(_out, id):
				edges += 1

	assert_eq(edges, CENTRES.size() * _ids.size(), "every body is taken at its own edge distance")
	assert_eq(_mismatches, 0, "asks that differ from the reference")


func test_bodies_near_clears_what_was_in_out_and_answers_the_same_twice() -> void:
	_out.append(BearerId.for_creature(5000))
	_registry.bodies_near(CENTRES[3], REACHES[5], _out)
	var first: Array[BearerId] = _out.duplicate()
	_registry.bodies_near(CENTRES[3], REACHES[5], _out)

	_reference(CENTRES[3], REACHES[5], _expected)
	assert_eq(_names(first), _names(_expected), "first ask")
	assert_eq(_names(_out), _names(_expected), "the same ask again")
	assert_false(_has(_out, BearerId.for_creature(5000)), "what was in `out` is cleared")


# A spread of feet: some on grid lines and corners, some below zero, the rest scattered by a
# fixed pattern (no random source, so every run is the same).
func _feet_for(i: int) -> Vector3:
	match i % 6:
		0:
			return Vector3(GRID * ((i % 5) - 2), 0.0, GRID * ((i % 3) - 1))
		1:
			return Vector3(-GRID * (i % 4) - 0.35, -1.5, GRID * 2.0)
	var x: float = fmod(i * 7.31, 30.0) - 15.0
	var z: float = fmod(i * 4.77 + 3.0, 30.0) - 15.0
	var y: float = fmod(i * 0.83, 4.0) - 1.0
	return Vector3(x, y, z)


func _compare_all(context: String) -> void:
	for centre: Vector3 in CENTRES:
		for reach: float in REACHES:
			_compare(centre, reach, context)


func _compare(centre: Vector3, reach: float, context: String) -> void:
	_registry.bodies_near(centre, reach, _out)
	_reference(centre, reach, _expected)
	if _names(_out) == _names(_expected):
		return
	_mismatches += 1
	if _mismatches <= 5:
		fail("%s, centre %s, reach %s: expected %s, got %s" % [context, centre, reach,
				_names(_expected), _names(_out)])


# The first meaning of `bodies_near`, over public calls: within reach of the nearest point, in
# bearer order.
func _reference(centre: Vector3, reach: float, out: Array[BearerId]) -> void:
	out.clear()
	for id: BearerId in _ids:
		if _registry.has_body(id) and _registry.nearest_point(id, centre).distance_to(centre) <= reach:
			out.append(id)
	out.sort_custom(BearerId.before)


static func _has(ids: Array[BearerId], id: BearerId) -> bool:
	for each: BearerId in ids:
		if each.equals(id):
			return true
	return false


static func _names(ids: Array[BearerId]) -> String:
	var names: PackedStringArray = PackedStringArray()
	for id: BearerId in ids:
		names.append(id.describe())
	return "[%s]" % ", ".join(names)
