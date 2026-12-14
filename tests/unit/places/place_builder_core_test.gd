## Place pipeline story 002: `PlaceBuilder` keys chance by name with `seed_for`, records each
## triangle under a room, a shader and a ground kind, and refuses a bad call by its method and
## count (ADR-0001 Decisions 5, 8 and 12; ADR-0002 Decision 5's shader table).
extends "res://tests/support/test_case.gd"

const KEEP_BOX: AABB = AABB(Vector3(-4, 0, -4), Vector3(8, 5, 8))
const AIR_BOX: AABB = AABB(Vector3(-50, -5, -50), Vector3(100, 60, 100))
const KEEP_HAZE: Color = Color(0.2, 0.22, 0.25, 1.0)
## A world tile on disk (story 018, third rework: a triangle carries its tile's path).
const TILE: String = "res://assets/art/world/tiles/paving.png"


# --- seed_for -----------------------------------------------------------------------------------

func test_seed_for_agrees_across_builders_and_a_global_reseed() -> void:
	var first: int = PlaceBuilderFixtures.builder(7).seed_for(&"east_wall")
	var second: int = PlaceBuilderFixtures.builder(7).seed_for(&"east_wall")
	seed(424242)
	randi()
	var third: int = PlaceBuilderFixtures.builder(7).seed_for(&"east_wall")

	assert_eq(second, first, "two builders")
	assert_eq(third, first, "after the global generator was reseeded")
	assert_eq(first, StableHash.stream_seed(7, &"east_wall"), "the place seed and the name")


func test_seed_for_differs_by_name_and_by_place_seed() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)

	assert_ne(builder.seed_for(&"west_wall"), builder.seed_for(&"east_wall"), "another name")
	assert_ne(PlaceBuilderFixtures.builder(8).seed_for(&"east_wall"), builder.seed_for(&"east_wall"),
			"another place seed")


# --- rooms, the check and the haze colour --------------------------------------------------------

func test_a_lit_triangle_with_no_room_fails_the_check_by_call_count_and_middle() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	for i: int in 11:
		builder.quad(&"spatial_env_water", Vector3(i, 0, 0), Vector3(i + 1, 0, 0),
				Vector3(i + 1, 0, 1), Vector3(i, 0, 1), Vector3.UP)
	builder.quad(&"spatial_env_baked", Vector3(0, 2, 0), Vector3(2, 2, 0), Vector3(2, 2, 2),
			Vector3(0, 2, 2), Vector3.UP)

	var problems: PackedStringArray = builder.check()

	assert_eq(builder.errors().size(), 0, "no call was refused")
	assert_eq(problems.size(), 1, "one call fails: " + str(problems))
	if problems.size() == 1:
		assert_true(problems[0].begins_with("quad #12: "), problems[0])
		assert_true(problems[0].contains("no room"), problems[0])
		var middle: Vector3 = builder.triangles()[22].middle()
		assert_true(problems[0].contains(PlaceBuilder.point_text(middle)), problems[0])


func test_lit_triangles_under_a_room_pass_the_check() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	builder.ground(&"stone")
	builder.quad(&"spatial_env_baked", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.UP)

	assert_eq(builder.check().size(), 0, str(builder.check()))


func test_a_plain_triangle_with_no_room_takes_the_place_haze_colour() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.quad(&"spatial_env_water", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.UP)
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	builder.quad(&"spatial_env_water", Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1),
			Vector3(0, 1, 1), Vector3.UP)

	var tris: Array[BuilderTriangle] = builder.triangles()

	assert_eq(tris[0].room, -1, "built with no room")
	assert_eq(builder.haze_colour_of(tris[0]), PlaceBuilderFixtures.PLACE_HAZE, "the place's colour")
	assert_eq(tris[2].room, 0, "built in the keep")
	assert_eq(builder.haze_colour_of(tris[2]), KEEP_HAZE, "the keep's own colour")
	assert_eq(builder.check().size(), 0, "a plain triangle needs no room")


func test_the_open_air_takes_the_place_haze_colour() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"air", [AIR_BOX] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"grass")
	builder.quad(&"spatial_env_baked", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.UP)

	assert_eq(builder.haze_colour_of(builder.triangles()[0]), PlaceBuilderFixtures.PLACE_HAZE)
	assert_true(builder.rooms()[0].open_air)
	assert_false(builder.rooms()[0].own_haze)


func test_each_triangle_records_its_room_shader_ground_kind_part_and_call() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	builder.ground(&"wood")
	builder.part("gate_court/door/east", &"door", true)
	builder.quad(&"spatial_env_baked", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0),
			Vector3(0, 1, 0), Vector3.BACK)
	builder.end_part()
	builder.ground(&"stone")
	builder.quad(&"spatial_env_baked", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.UP)

	var tris: Array[BuilderTriangle] = builder.triangles()

	assert_eq(tris.size(), 4, "two triangles a quad")
	assert_eq(tris[0].room, 0)
	assert_eq(tris[0].shader, &"spatial_env_baked")
	assert_eq(tris[0].ground_kind, &"wood")
	assert_eq(tris[0].part, 0, "made inside the part")
	assert_eq(tris[0].call_label(), "quad #1")
	assert_eq(tris[3].ground_kind, &"stone")
	assert_eq(tris[3].part, -1, "made after end_part")
	assert_eq(tris[3].call_label(), "quad #2")
	assert_eq(builder.parts().size(), 1)
	assert_eq(builder.parts()[0].id, &"gate_court/door/east")
	assert_eq(builder.parts()[0].style, PlacePart.Style.BAKED, "shades = true is a baked part")
	assert_eq(builder.parts()[0].start_room, 0)
	assert_eq(builder.call_count(&"quad"), 2)
	assert_eq(builder.check().size(), 0, str(builder.check()))


func test_a_quad_faces_the_way_it_is_told() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.quad(&"spatial_env_water", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.UP)
	builder.quad(&"spatial_env_water", Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1),
			Vector3(0, 0, 1), Vector3.DOWN)

	var tris: Array[BuilderTriangle] = builder.triangles()

	for i: int in 2:
		assert_true(tris[i].facing().is_equal_approx(Vector3.UP), "up: %s" % tris[i].facing())
		assert_true(tris[i + 2].facing().is_equal_approx(Vector3.DOWN), "down: %s" % tris[i + 2].facing())


# --- refusals ---------------------------------------------------------------------------------

func test_a_shader_not_in_the_table_or_none_is_refused_by_name() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	var made_bad: int = builder.quad(&"spatial_env_marble", Vector3.ZERO, Vector3.RIGHT,
			Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)
	var made_none: int = builder.quad(&"", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1),
			Vector3.BACK, Vector3.UP)
	var made_figure: int = builder.quad(&"spatial_char_mover", Vector3.ZERO, Vector3.RIGHT,
			Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)

	var errors: PackedStringArray = builder.errors()

	assert_eq(made_bad + made_none + made_figure, 0, "nothing built")
	assert_eq(builder.triangles().size(), 0)
	assert_eq(errors.size(), 3, str(errors))
	if errors.size() == 3:
		assert_true(errors[0].begins_with("quad #1: ") and errors[0].contains("spatial_env_marble"), errors[0])
		assert_true(errors[1].begins_with("quad #2: ") and errors[1].contains("no shader"), errors[1])
		assert_true(errors[2].begins_with("quad #3: ") and errors[2].contains("spatial_char_mover"), errors[2])
	assert_eq(builder.check(), errors, "the check repeats every refusal")


func test_a_ground_kind_not_in_the_list_is_refused_by_name() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	builder.ground(&"lava")
	builder.quad(&"spatial_env_water", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK,
			Vector3.UP)

	var errors: PackedStringArray = builder.errors()

	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].begins_with("ground #2: ") and errors[0].contains("lava"), errors[0])
	assert_eq(builder.triangles()[0].ground_kind, &"stone", "the refused kind did not take hold")


func test_a_tile_is_recorded_on_every_triangle_after_it_until_cleared_and_a_non_texture_is_refused() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.tile(TILE)
	builder.quad(&"spatial_env_water", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)
	builder.tile("res://assets/art/world/tiles/no_such_tile.png")
	builder.quad(&"spatial_env_water", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)
	builder.tile("")
	builder.quad(&"spatial_env_water", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)

	var tris: Array[BuilderTriangle] = builder.triangles()
	var errors: PackedStringArray = builder.errors()

	assert_eq(tris.size(), 6, "two triangles a quad")
	assert_eq(tris[0].tile, TILE, "the tile is recorded")
	assert_eq(tris[3].tile, TILE, "a refused tile does not take hold")
	assert_eq(tris[5].tile, "", "cleared by an empty path")
	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].begins_with("tile #2: ") and errors[0].contains("no_such_tile"), errors[0])


func test_a_second_open_air_room_is_refused_by_name() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"air", [AIR_BOX] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"sky", [AIR_BOX] as Array[AABB], Color(0, 0, 0, 0), true)

	var errors: PackedStringArray = builder.errors()

	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].begins_with("room #2: ") and errors[0].contains("open air"), errors[0])
	assert_eq(builder.rooms().size(), 1, "the second was not declared")


func test_an_opening_whose_axes_are_not_unit_or_square_is_refused_by_name() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"air", [AIR_BOX] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	var long_normal: OpeningRect = PlaceBuilderFixtures.opening_rect()
	long_normal.normal = Vector3(0, 0, 1.001)
	var short_u: OpeningRect = PlaceBuilderFixtures.opening_rect()
	short_u.axis_u = Vector3(0.999, 0, 0)
	var slanted_v: OpeningRect = PlaceBuilderFixtures.opening_rect()
	slanted_v.axis_v = Vector3(0, 1, 0.01).normalized()
	var near_enough: OpeningRect = PlaceBuilderFixtures.opening_rect()
	near_enough.normal = Vector3(0, 0, 1.00005)

	builder.opening(&"keep", &"air", long_normal)
	builder.opening(&"keep", &"air", short_u)
	builder.opening(&"keep", &"air", slanted_v)
	builder.opening(&"keep", &"air", near_enough, "gate_court/door/east")

	var errors: PackedStringArray = builder.errors()

	assert_eq(errors.size(), 3, str(errors))
	if errors.size() == 3:
		assert_true(errors[0].begins_with("opening #1: "), errors[0])
		assert_true(errors[1].begins_with("opening #2: "), errors[1])
		assert_true(errors[2].begins_with("opening #3: "), errors[2])
	assert_eq(builder.openings().size(), 1, "only the one within 1e-4")
	if builder.openings().size() == 1:
		var info: OpeningInfo = builder.openings()[0]
		assert_eq(info.room_a, 1, "keep")
		assert_eq(info.room_b, 0, "air")
		assert_eq(info.door, "gate_court/door/east")
		assert_eq(info.half_v, 1.0)


func test_an_opening_to_an_undeclared_room_is_refused_by_name() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	builder.opening(&"keep", &"cellar", PlaceBuilderFixtures.opening_rect())

	assert_eq(builder.errors().size(), 1)
	if builder.errors().size() == 1:
		assert_true(builder.errors()[0].begins_with("opening #1: ") and builder.errors()[0].contains("cellar"),
				builder.errors()[0])


# --- room() again -------------------------------------------------------------------------------

func test_room_by_name_alone_makes_the_declared_room_current_and_declares_nothing() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"keep", [KEEP_BOX] as Array[AABB], KEEP_HAZE)
	builder.room(&"hall", [AABB(Vector3(4, 0, -4), Vector3(6, 4, 8))] as Array[AABB])
	builder.room(&"keep")
	builder.quad(&"spatial_env_water", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK,
			Vector3.UP)

	assert_eq(builder.rooms().size(), 2, "nothing new declared")
	assert_eq(builder.rooms()[0].boxes, [KEEP_BOX] as Array[AABB], "the keep kept its boxes")
	assert_eq(builder.triangles()[0].room, 0, "the keep is current")
	assert_eq(builder.errors().size(), 0, str(builder.errors()))
	assert_eq(builder.call_count(&"room"), 3)


func test_room_by_an_unknown_name_alone_or_declared_twice_is_refused() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"cellar")
	builder.room(&"keep", [KEEP_BOX] as Array[AABB])
	builder.room(&"keep", [KEEP_BOX] as Array[AABB])

	var errors: PackedStringArray = builder.errors()

	assert_eq(errors.size(), 2, str(errors))
	if errors.size() == 2:
		assert_true(errors[0].begins_with("room #1: ") and errors[0].contains("cellar"), errors[0])
		assert_true(errors[1].begins_with("room #3: ") and errors[1].contains("keep"), errors[1])
	assert_eq(builder.rooms().size(), 1)


func test_a_part_left_open_or_closed_twice_is_named() -> void:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.end_part()
	builder.part("gate_court/lift/east", &"lift")
	builder.part("gate_court/lift/west", &"lift")

	var problems: PackedStringArray = builder.check()

	assert_eq(problems.size(), 3, str(problems))
	if problems.size() == 3:
		assert_true(problems[0].begins_with("end_part #1: "), problems[0])
		assert_true(problems[1].begins_with("part #2: "), problems[1])
		assert_true(problems[2].begins_with("part #1: ") and problems[2].contains("never ended"), problems[2])
	assert_eq(builder.parts()[0].style, PlacePart.Style.MOVER, "mover is the default")


# --- the shader table ---------------------------------------------------------------------------

func test_the_shader_table_holds_adr_0002s_rows_and_kinds() -> void:
	assert_eq(PlaceShaderTable.names().size(), 12, "ADR-0002 Decision 5's twelve shaders")
	assert_true(PlaceShaderTable.is_grounded(&"spatial_env_baked"))
	assert_true(PlaceShaderTable.is_grounded(&"spatial_env_sprite"))
	assert_false(PlaceShaderTable.is_grounded(&"spatial_env_water"))
	assert_false(PlaceShaderTable.is_grounded(&"spatial_fx_glow"))
	assert_true(PlaceShaderTable.has_shader(&"spatial_fx_card_mix"))
	assert_false(PlaceShaderTable.for_places(&"spatial_fx_card_mix"), "a fight card is not a place's")
	assert_true(PlaceShaderTable.for_places(&"spatial_env_cutout"))
	assert_false(PlaceShaderTable.has_shader(&"spatial_env_marble"))
