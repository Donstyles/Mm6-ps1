## Place pipeline story 009: every lit triangle's room is checked against the game's own
## `room_at()` at its middle nudged along its normal, a vertex past its room's boxes grown by
## `room_box_slack` is reported, rooms take light layers 2 to 19 by ADR-0002 Decision 12's sharing
## rule in declared order, more than 18 fails, and each cell's room extents are what `room_at`
## reads (ADR-0001 Decision 12; ADR-0002 Decision 12 and Validation Criterion 24).
extends "res://tests/support/test_case.gd"

const CELL: float = 64.0
const SHADER: StringName = &"spatial_env_baked"
## The figures the region fixture is coloured with (story 009, criterion 2).
const SLACK: float = 0.5
const NUDGE: float = 0.05


# --- a triangle's room against room_at ----------------------------------------------------------

func test_a_floor_built_under_a_that_lies_inside_bs_box_fails_naming_the_call_and_both_rooms() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(0, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.room(&"vault", [AABB(Vector3(20, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.room(&"hall")
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(22, 0, 2), Vector3(24, 0, 2), Vector3(24, 0, 4), Vector3(22, 0, 4), Vector3.UP)
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()

	PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)

	_has(errors, ["quad #1", "'hall'", "'vault'"])
	assert_eq(errors.size(), 1, "one line for the call, not one per triangle: %s" % errors)


func test_a_wall_built_once_from_each_side_passes() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"west", [AABB(Vector3(0, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.room(&"east", [AABB(Vector3(10.2, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.ground(&"stone")
	builder.room(&"west")
	builder.vrows(SHADER, Vector3(10, 0, 0), Vector3(10, 0, 10), 0.0, 4.0, Vector3.LEFT, true, 0.0)
	builder.room(&"east")
	builder.vrows(SHADER, Vector3(10.2, 0, 0), Vector3(10.2, 0, 10), 0.0, 4.0, Vector3.RIGHT, true, 0.0)
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()

	PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)

	assert_eq(errors, PackedStringArray(), "each face is tested inside the room it faces")
	assert_eq(warnings, PackedStringArray(), "and lies within its room's boxes")


func test_a_floor_whose_middle_is_in_a_but_runs_2_m_past_its_boxes_is_reported_naming_call_and_vertex() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(0, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(2, 0, 2), Vector3(4, 0, 2), Vector3(4, 0, 4), Vector3(2, 0, 4), Vector3.UP)
	builder.quad(SHADER, Vector3(4, 0, 2), Vector3(12, 0, 2), Vector3(12, 0, 4), Vector3(4, 0, 4), Vector3.UP)
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()

	PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)

	assert_eq(errors, PackedStringArray(), "its middles are in the hall")
	_has(warnings, ["quad #2", "(11.", "'hall'", "room_box_slack"])
	for line: String in warnings:
		assert_false(line.contains("quad #1"), "the floor inside its box is not reported")


func test_a_lit_triangle_whose_middle_is_in_no_room_is_reported() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(0, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(30, 0, 2), Vector3(32, 0, 2), Vector3(32, 0, 4), Vector3(30, 0, 4), Vector3.UP)
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()

	PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)

	assert_eq(errors, PackedStringArray(), "no room is reported, not failed")
	_has(warnings, ["quad #1", "no room"])


func test_an_overlap_of_two_rooms_above_room_overlap_warn_is_reported_and_the_open_air_is_not_counted() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-50, -1, -50), Vector3(100, 20, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.room(&"hall", [AABB(Vector3(0, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.room(&"porch", [AABB(Vector3(9, 0, 0), Vector3(4, 4, 10))] as Array[AABB])

	var lines: PackedStringArray = PlaceRooms.overlaps(builder.rooms(), 0.5)

	assert_eq(lines.size(), 1, "hall and porch only: %s" % lines)
	_has(lines, ["'hall'", "'porch'", "40.00"])


# --- light layers -------------------------------------------------------------------------------

func test_the_region_of_20_houses_takes_5_layers_at_r_10_and_each_house_is_too_near_its_eight_neighbours() -> void:
	var builder: PlaceBuilder = _region()
	var problems: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()

	var needed: int = PlaceRoomLayers.colour(builder.rooms(), builder.openings(), 10.0, SLACK, problems, lines)

	assert_eq(needed, 5, "4 for the houses, 1 for the open air")
	assert_eq(problems, PackedStringArray(), "it fits in 18")
	var near: Array[Vector2i] = PlaceRoomLayers.too_near_pairs(builder.rooms(), builder.openings(), 10.0, SLACK)
	for row: int in 4:
		for col: int in 5:
			var house: int = 1 + row * 5 + col
			var count: int = 0
			for pair: Vector2i in near:
				if (pair.x == house or pair.y == house) and pair.x != 0 and pair.y != 0:
					count += 1
					var other: int = pair.y if pair.x == house else pair.x
					var dr: int = absi((other - 1) / 5 - row)
					var dc: int = absi((other - 1) % 5 - col)
					assert_true(dr <= 1 and dc <= 1, "house %d is too near only its neighbours, not %d" % [house, other])
			var expected: int = (mini(row + 1, 3) - maxi(row - 1, 0) + 1) * (mini(col + 1, 4) - maxi(col - 1, 0) + 1) - 1
			assert_eq(count, expected, "house %d is too near each of its %d neighbours" % [house, expected])
	for pair: Vector2i in near:
		var a: RoomInfo = builder.rooms()[pair.x]
		var b: RoomInfo = builder.rooms()[pair.y]
		assert_ne(a.layer, b.layer, "too-near rooms %s and %s never share a layer" % [a.name, b.name])
	for room: RoomInfo in builder.rooms():
		assert_true(room.layer >= 2 and room.layer <= 6, "%s on layer %d" % [room.name, room.layer])
	_has(lines, ["layers", "5"])


func test_the_region_at_r_50_fails_needing_21() -> void:
	var builder: PlaceBuilder = _region()
	var problems: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()

	var needed: int = PlaceRoomLayers.colour(builder.rooms(), builder.openings(), 50.0, SLACK, problems, lines)

	assert_eq(needed, 21, "every pair is too near")
	_has(problems, ["21", "18"])


func test_the_same_sources_give_the_same_layers_in_declared_order() -> void:
	var first: PlaceBuilder = _region()
	var second: PlaceBuilder = _region()

	PlaceRoomLayers.colour(first.rooms(), first.openings(), 10.0, SLACK, PackedStringArray(), PackedStringArray())
	PlaceRoomLayers.colour(second.rooms(), second.openings(), 10.0, SLACK, PackedStringArray(), PackedStringArray())

	var a: PackedInt32Array = PackedInt32Array()
	var b: PackedInt32Array = PackedInt32Array()
	for room: RoomInfo in first.rooms():
		a.append(room.layer)
	for room: RoomInfo in second.rooms():
		b.append(room.layer)
	assert_eq(a, b, "same layers")
	assert_eq(a[0], 2, "the first declared room takes the lowest layer")


## Story 009b: the ADR-0002 amendment of 2026-12-14's counter-example. A light in the hall W can
## carry X's layer through the vestibule P (chained masks), and W touches Z, so X and Z are too near
## although d(P, Z) = 12 m >= R + S, the old clause (ii)'s whole test.
func test_a_room_reached_through_a_vestibule_is_too_near_a_room_against_the_far_hall_wall() -> void:
	var builder: PlaceBuilder = _vestibule()
	var rooms: Array[RoomInfo] = builder.rooms()
	var problems: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()

	var near: Array[Vector2i] = PlaceRoomLayers.too_near_pairs(rooms, builder.openings(), 10.0, SLACK)
	PlaceRoomLayers.colour(rooms, builder.openings(), 10.0, SLACK, problems, lines)

	assert_true(PlaceRoomLayers.room_distance(rooms[2], rooms[0]) >= 10.0 + SLACK, "d(P, Z) = 12 m: old (ii) passes")
	assert_true(PlaceRoomLayers.room_distance(rooms[3], rooms[0]) >= 10.0 + SLACK, "d(X, Z) = 13 m: (i) holds")
	assert_true(near.has(Vector2i(0, 3)), "X and Z too near under the chained-mask rule: %s" % [near])
	assert_ne(rooms[0].layer, rooms[3].layer, "Z and X on different layers")
	assert_eq(problems, PackedStringArray(), "it fits in 18")
	_has(lines, ["too near", "'z'-'x'"])


func test_a_null_room_light_reach_max_refuses_a_place_of_more_than_one_room_by_name() -> void:
	var builder: PlaceBuilder = _region()
	var problems: PackedStringArray = PackedStringArray()

	PlaceRoomLayers.colour(builder.rooms(), builder.openings(), -1.0, SLACK, problems, PackedStringArray())

	_has(problems, ["room_light_reach_max"])


func test_a_slanted_doorway_is_measured_from_its_rectangle() -> void:
	var opening: OpeningInfo = OpeningInfo.new()
	opening.centre = Vector3(0, 1, 0)
	opening.normal = Vector3(1, 0, 1).normalized()
	opening.axis_u = Vector3(1, 0, -1).normalized()
	opening.axis_v = Vector3.UP
	opening.half_u = 1.0
	opening.half_v = 1.0
	var box: AABB = AABB(Vector3(5, 0, -1), Vector3(2, 2, 2))

	var d: float = PlaceRoomLayers.opening_box_distance(opening, box)

	# The rectangle's end nearest the box is at (0.7071, 1, -0.7071); the box's face is x = 5.
	assert_almost_eq(d, 5.0 - sqrt(0.5), 1e-3, "least distance from the slanted rectangle")


# --- room extents per cell ----------------------------------------------------------------------

func test_a_cell_inside_one_room_holds_that_room() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"cave", [AABB(Vector3(-10, -5, -10), Vector3(200, 30, 200))] as Array[AABB])

	var rooms: CellRooms = PlaceRooms.cell_rooms(builder.rooms(), Rect2(0, 0, CELL, CELL))

	assert_eq(rooms.single_room, 0, "the cave")
	assert_eq(rooms.boxes.size(), 0, "no boxes kept")
	assert_eq(RoomAt.in_cell(rooms, Vector3(30, 2, 30)), 0, "room_at answers the room")


func test_a_shared_cell_holds_clipped_boxes_and_a_column_index_that_room_at_reads() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-100, -1, -100), Vector3(300, 20, 300))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.room(&"hall", [AABB(Vector3(10, 0, 10), Vector3(10, 4, 10))] as Array[AABB])
	builder.room(&"bridge", [AABB(Vector3(60, 0, 30), Vector3(10, 4, 4))] as Array[AABB])

	var rooms: CellRooms = PlaceRooms.cell_rooms(builder.rooms(), Rect2(0, 0, CELL, CELL))

	assert_eq(rooms.single_room, -1, "shared")
	assert_eq(rooms.column_count, Vector2i(8, 8), "8 m columns over 64 m")
	assert_eq(rooms.column_origin, Vector2(0, 0), "from the square's corner")
	assert_eq(rooms.column_starts.size(), 65, "one start a column and one past the last")
	assert_true(rooms.boxes.has(AABB(Vector3(60, 0, 30), Vector3(4, 4, 4))), "the bridge clipped at x = 64: %s" % [rooms.boxes])
	assert_true(rooms.boxes.has(AABB(Vector3(0, -1, 0), Vector3(64, 20, 64))), "the open air clipped to the square")
	assert_eq(rooms.box_rooms[rooms.box_rooms.size() - 1], 0, "the open air's box is last")
	var column: int = 1 * 8 + 1
	var listed: PackedInt32Array = rooms.column_boxes.slice(rooms.column_starts[column], rooms.column_starts[column + 1])
	var hall_box: int = rooms.boxes.find(AABB(Vector3(10, 0, 10), Vector3(10, 4, 10)))
	assert_true(listed.has(hall_box), "column (1, 1) lists the hall's box")
	assert_eq(RoomAt.in_cell(rooms, Vector3(15, 1, 15)), 1, "in the hall: the hall, though the open air was declared first")
	assert_eq(RoomAt.in_cell(rooms, Vector3(40, 1, 40)), 0, "in the street: the open air")
	assert_eq(RoomAt.in_cell(rooms, Vector3(62, 1, 32)), 2, "on the bridge, in this cell")
	assert_eq(RoomAt.in_cell(rooms, Vector3(40, 50, 40)), -1, "above every box: no room")


# --- helpers ------------------------------------------------------------------------------------

## Story 009's region: the open air, then 20 houses of 10 by 10 by 4 m on a 20 m grid, 5 by 4,
## each with one 1 by 2 m door on its +z face onto the open air.
func _region() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-10, -1, -10), Vector3(120, 12, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	for row: int in 4:
		for col: int in 5:
			var lo: Vector3 = Vector3(col * 20.0, 0.0, row * 20.0)
			var house: StringName = StringName("house_%d_%d" % [row, col])
			builder.room(house, [AABB(lo, Vector3(10, 4, 10))] as Array[AABB])
			var door: OpeningRect = OpeningRect.new()
			door.centre = lo + Vector3(5, 1, 10)
			door.normal = Vector3(0, 0, -1)
			door.axis_u = Vector3(1, 0, 0)
			door.axis_v = Vector3(0, 1, 0)
			door.half_u = 0.5
			door.half_v = 1.0
			builder.opening(house, &"outside", door)
	return builder


## The amendment's counter-example, in declared order Z, W, P, X: a hall W 12 m across (x 0 to 12),
## room Z against its west wall, a vestibule P 1 m deep against its east wall joined by a doorway at
## x = 12, and room X beyond P through opening o at x = 13. Z has no opening.
func _vestibule() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"z", [AABB(Vector3(-4, 0, 0), Vector3(4, 4, 10))] as Array[AABB])
	builder.room(&"w", [AABB(Vector3(0, 0, 0), Vector3(12, 4, 10))] as Array[AABB])
	builder.room(&"p", [AABB(Vector3(12, 0, 0), Vector3(1, 4, 10))] as Array[AABB])
	builder.room(&"x", [AABB(Vector3(13, 0, 0), Vector3(10, 4, 10))] as Array[AABB])
	builder.opening(&"w", &"p", _door_at_x(12.0))
	builder.opening(&"p", &"x", _door_at_x(13.0))
	return builder


## A 1 by 2 m doorway in the plane x = `x`, centred at z = 5.
func _door_at_x(x: float) -> OpeningRect:
	var door: OpeningRect = OpeningRect.new()
	door.centre = Vector3(x, 1, 5)
	door.normal = Vector3(1, 0, 0)
	door.axis_u = Vector3(0, 0, 1)
	door.axis_v = Vector3(0, 1, 0)
	door.half_u = 0.5
	door.half_v = 1.0
	return door


func _has(lines: PackedStringArray, parts: Array[String]) -> void:
	for line: String in lines:
		var all: bool = true
		for part: String in parts:
			all = all and line.contains(part)
		if all:
			return
	fail("no line holds all of %s in %s" % [parts, lines])
