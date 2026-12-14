## Place pipeline story 090, lead ruling 6: the builder's `slab` is a wall (or floor) between two
## rooms. Its two broad faces are laid one in each named room, each facing out of the slab into its
## room, in squares of `row_step`; its rims are not drawn, and the current room is left as it was.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## A slab 0.6 m thick across x, 2 m along z and 3 m high: its west face in the hall, its east in the
## yard.
const LO: Vector3 = Vector3(4.0, 0.0, 1.0)
const HI: Vector3 = Vector3(4.6, 3.0, 3.0)


func test_each_broad_face_is_laid_in_its_own_room_facing_into_it() -> void:
	var builder: PlaceBuilder = _builder()

	var made: int = builder.slab(SHADER, LO, HI, Vector3.RIGHT, &"hall", &"yard")

	assert_true(made > 0, "the slab made triangles")
	assert_eq(builder.errors().size(), 0, "no refusal: %s" % [builder.errors()])
	var hall: int = _room_index(builder, &"hall")
	var yard: int = _room_index(builder, &"yard")
	var counts: Dictionary[int, int] = {hall: 0, yard: 0}
	for t: BuilderTriangle in builder.triangles():
		var n: Vector3 = t.facing()
		if t.room == hall:
			assert_almost_eq(t.middle().x, LO.x, 1e-6, "the hall's face is the slab's west face")
			assert_true(n.x < -0.99, "the hall's face looks west, into the hall")
		elif t.room == yard:
			assert_almost_eq(t.middle().x, HI.x, 1e-6, "the yard's face is the slab's east face")
			assert_true(n.x > 0.99, "the yard's face looks east, into the yard")
		else:
			assert_true(false, "a triangle in neither named room")
			continue
		counts[t.room] += 1
	assert_eq(counts[hall], counts[yard], "both faces are cut alike")
	assert_eq(counts[hall] + counts[yard], made, "only the two broad faces are drawn")


func test_faces_are_cut_in_row_step_squares() -> void:
	var builder: PlaceBuilder = _builder()

	var made: int = builder.slab(SHADER, LO, HI, Vector3.RIGHT, &"hall", &"yard")

	# 2 m along z by 3 m up in 0.5 m squares: 4 by 6 squares, two triangles each, on each face.
	assert_eq(made, 2 * 4 * 6 * 2, "row_step squares on both faces")


func test_a_floor_slab_lays_its_underside_below_and_its_top_above() -> void:
	var builder: PlaceBuilder = _builder()
	var hall: int = _room_index(builder, &"hall")

	builder.slab(SHADER, Vector3(0, -0.8, 0), Vector3(2, 0, 2), Vector3.UP, &"hall", &"yard")

	for t: BuilderTriangle in builder.triangles():
		if t.room == hall:
			assert_true(t.facing().y < -0.99, "the room below sees the underside")
		else:
			assert_true(t.facing().y > 0.99, "the room above sees the top")


func test_the_current_room_is_kept() -> void:
	var builder: PlaceBuilder = _builder()
	builder.room(&"hall")

	builder.slab(SHADER, LO, HI, Vector3.RIGHT, &"cellar", &"yard")
	builder.quad(SHADER, Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)

	var last: BuilderTriangle = builder.triangles()[-1]
	assert_eq(last.room, _room_index(builder, &"hall"), "the quad after the slab is in the hall")


func test_an_unknown_room_a_bad_axis_or_an_empty_slab_is_refused() -> void:
	var builder: PlaceBuilder = _builder()

	assert_eq(builder.slab(SHADER, LO, HI, Vector3.RIGHT, &"hall", &"attic"), 0, "unknown room")
	assert_eq(builder.slab(SHADER, LO, HI, Vector3(1, 1, 0).normalized(), &"hall", &"yard"), 0, "bad axis")
	assert_eq(builder.slab(SHADER, HI, LO, Vector3.RIGHT, &"hall", &"yard"), 0, "empty slab")
	assert_eq(builder.errors().size(), 3, "three refusals: %s" % [builder.errors()])
	assert_eq(builder.triangles().size(), 0, "nothing drawn")


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	var everywhere: AABB = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))
	builder.room(&"yard", [everywhere] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"hall", [AABB(Vector3(0, -1, 0), Vector3(4, 4, 4))] as Array[AABB])
	builder.room(&"cellar", [AABB(Vector3(0, -4, 0), Vector3(4, 3, 4))] as Array[AABB])
	builder.room(&"yard")
	builder.ground(&"stone")
	return builder


func _room_index(builder: PlaceBuilder, room_name: StringName) -> int:
	var rooms: Array[RoomInfo] = builder.rooms()
	for i: int in rooms.size():
		if rooms[i].name == room_name:
			return i
	return -1
