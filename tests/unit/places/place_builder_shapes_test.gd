## Place pipeline story 003: the builder's shape calls make closed, outward-wound, seeded solids,
## walls whose tops are never dead level, and cards and sprites that collide with nothing, with
## every random number from `seed_for` (ADR-0001 Decisions 3 and 5; ADR-0002 Decision 5's sprite
## row; the art bible's "no wall top dead level").
extends "res://tests/support/test_case.gd"

## The builder's own source, read for any chance not taken through `seed_for`.
const BUILDER_FILES: Array[String] = ["res://tools/place/builder/place_builder.gd",
		"res://tools/place/builder/builder_triangle.gd", "res://tools/place/builder/shader_table.gd",
		"res://tools/place/builder/place_builder_knobs.gd", "res://tools/place/builder/opening_rect.gd"]
## Calls that draw chance from anywhere but `seed_for`: the pattern of `tools/ci/spine_check.sh`'s
## "chance outside core/chance" check, which reads only `src/`.
const CHANCE_PATTERN: String = "((^|[^_a-zA-Z.])(randf|randi|randf_range|randi_range|randfn|randomize|seed|rand_from_seed)\\(|RandomNumberGenerator\\.new\\(|\\.shuffle\\(|\\.pick_random\\()"
const WALL_FROM: Vector3 = Vector3(0, 0, 0)
const WALL_TO: Vector3 = Vector3(12, 0, 3)
const WALL_HEIGHT: float = 4.0
const WALL_THICK: float = 0.8


# --- closed, outward solids -------------------------------------------------------------------

func test_a_box_is_closed_and_every_triangle_faces_away_from_its_centre() -> void:
	var builder: PlaceBuilder = _builder()
	var lo: Vector3 = Vector3(-1.5, 0, -1)
	var hi: Vector3 = Vector3(1.5, 2, 1)

	var made: int = builder.box(&"spatial_env_baked", lo, hi)

	_assert_closed_and_outward(builder, made, (lo + hi) * 0.5, "box")


func test_a_block_is_closed_and_every_triangle_faces_away_from_its_centre() -> void:
	var builder: PlaceBuilder = _builder()
	var frame: Transform3D = Transform3D(Basis(Vector3(0.3, 1, 0.2).normalized(), 0.7), Vector3(5, 1, -2))

	var made: int = builder.block(&"spatial_env_baked", frame, Vector3(0.6, 0.3, 0.4))

	assert_eq(made, 12, "six faces, two triangles each")
	_assert_closed_and_outward(builder, made, frame.origin, "block")


func test_a_lump_is_closed_and_every_triangle_faces_away_from_its_centre() -> void:
	var builder: PlaceBuilder = _builder()
	var centre: Vector3 = Vector3(3, 0.5, 4)

	var made: int = builder.lump(&"spatial_env_baked", centre, Vector3(1.2, 0.8, 1.0))

	_assert_closed_and_outward(builder, made, centre, "lump")


func test_a_wall_is_closed_and_faces_out() -> void:
	var builder: PlaceBuilder = _builder()

	var made: int = builder.wall(&"spatial_env_baked", &"east_wall", WALL_FROM, WALL_TO,
			WALL_HEIGHT, WALL_THICK)

	assert_ge(made, 100, "a 12 m wall in rows")
	assert_eq(_open_edges(builder.triangles()), 0, "no open edge")
	assert_ge(_signed_volume(builder.triangles()), 12.0 * WALL_THICK * WALL_HEIGHT * 0.8, "outward, with volume")


func test_a_tube_with_both_caps_is_closed_and_faces_out() -> void:
	var builder: PlaceBuilder = _builder()
	var points: PackedVector3Array = PackedVector3Array([Vector3(0, 0, 0), Vector3(0.2, 1.5, 0),
			Vector3(0.6, 3, 0.3)])

	var made: int = builder.tube_path(&"spatial_env_baked", points,
			PackedFloat32Array([0.4, 0.3, 0.2]), 7, true, true)

	assert_eq(made, 7 * 2 * 2 + 7 * 2, "two spans of seven quads, and two caps of seven")
	assert_eq(_open_edges(builder.triangles()), 0, "no open edge")
	assert_ge(_signed_volume(builder.triangles()), 0.3, "outward")


func test_every_shape_call_reports_its_triangle_count() -> void:
	var builder: PlaceBuilder = _builder()
	var counts: Array[int] = [
		builder.quad(&"spatial_env_baked", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP),
		builder.tri(&"spatial_env_baked", Vector3.ZERO, Vector3.RIGHT, Vector3.BACK, Vector3.UP),
		builder.vrows(&"spatial_env_baked", Vector3.ZERO, Vector3(2, 0, 0), 0.0, 1.6, Vector3.BACK),
		builder.box(&"spatial_env_baked", Vector3.ZERO, Vector3.ONE),
		builder.block(&"spatial_env_baked", Transform3D.IDENTITY, Vector3.ONE * 0.5),
		builder.lump(&"spatial_env_baked", Vector3.ZERO, Vector3.ONE),
		builder.tube_path(&"spatial_env_baked", PackedVector3Array([Vector3.ZERO, Vector3.UP]),
				PackedFloat32Array([0.2, 0.2]), 5),
		builder.wall(&"spatial_env_baked", &"north_wall", Vector3.ZERO, Vector3(3, 0, 0), 2.0, 0.6),
		builder.card(&"spatial_env_cutout", Vector3.ZERO, Vector3.RIGHT * 0.5, Vector3.UP),
		builder.sprite(&"spatial_env_sprite", Vector3.UP, 1.5),
	]
	var total: int = 0
	for count: int in counts:
		assert_true(count > 0, "every call made triangles: %s" % [counts])
		total += count

	assert_eq(total, builder.triangles().size(), "the counts add up to what was built")
	assert_eq(counts[0], 2, "quad")
	assert_eq(counts[1], 1, "tri")
	assert_eq(counts[2], 4 * 4 * 2, "vrows: four 0.5 m columns by four rows (0, 0.5, 1.0, 1.5, 1.6)")
	assert_eq(counts[8], 2, "card")
	assert_eq(counts[9], 2, "sprite")
	assert_eq(builder.errors().size(), 0, str(builder.errors()))


# --- the wall's seeded top ------------------------------------------------------------------

func test_a_wall_is_bit_identical_for_one_seed_and_differs_for_another() -> void:
	var first: PackedByteArray = _wall_bytes(7)
	var second: PackedByteArray = _wall_bytes(7)
	var other: PackedByteArray = _wall_bytes(8)

	assert_eq(second, first, "one seed, bit-identical")
	assert_ne(other, first, "another seed differs")


func test_a_walls_top_spreads_at_least_wall_top_wobble_from_the_shipped_data() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBuilderKnobs = PlaceBuilderKnobs.read_file(PlaceBuilderKnobs.FILE, problems)
	assert_not_null(knobs, str(problems))
	if knobs == null:
		return
	for place_seed: int in [7, 8, 9, 10]:
		var builder: PlaceBuilder = PlaceBuilder.new(place_seed, PlaceBuilderFixtures.PLACE_HAZE,
				PlaceBuilderFixtures.ground_kinds(), knobs)
		builder.wall(&"spatial_env_baked", &"east_wall", WALL_FROM, WALL_TO, WALL_HEIGHT, WALL_THICK)

		var spread: float = _top_spread(builder.triangles())

		assert_true(knobs.wall_top_wobble > 0.0, "the shipped wobble is above 0")
		assert_ge(spread, knobs.wall_top_wobble - 1e-5, "seed %d: the top is not dead level" % place_seed)


func test_a_short_wall_still_has_a_wobbling_top() -> void:
	var builder: PlaceBuilder = _builder()
	builder.wall(&"spatial_env_baked", &"stub", Vector3.ZERO, Vector3(0.3, 0, 0), 1.0, 0.4)

	assert_ge(_top_spread(builder.triangles()), PlaceBuilderFixtures.knobs().wall_top_wobble - 1e-5)


func test_a_wall_with_a_foot_row_has_one_row_at_it_and_none_between_it_and_its_sunk_foot() -> void:
	# Story 018 rework: a wall whose first row above the ground fell anywhere from just under it to
	# 0.13 m up drew its sunk foot's black into the seen face; with `foot_row` it has a row there.
	var builder: PlaceBuilder = _builder()
	var foot_row: float = 0.12
	var sink: float = PlaceBuilderFixtures.knobs().wall_foot_sink

	builder.wall(&"spatial_env_baked", &"east_wall", WALL_FROM, WALL_TO, WALL_HEIGHT, WALL_THICK, true, 1.0, foot_row)

	var at_row: int = 0
	var between: int = 0
	for t: BuilderTriangle in builder.triangles():
		for y: float in [t.a.y, t.b.y, t.c.y]:
			if absf(y - foot_row) < 1e-5:
				at_row += 1
			elif y > -sink + 1e-5 and y < foot_row - 1e-5:
				between += 1
	assert_true(at_row > 0, "corners on the foot row: %d" % at_row)
	assert_eq(between, 0, "corners between the sunk foot and the foot row")


func test_a_walls_top_wobble_given_replaces_the_shipped_spread() -> void:
	var builder: PlaceBuilder = _builder()
	var wobble: float = 0.35

	builder.wall(&"spatial_env_baked", &"parapet", WALL_FROM, WALL_TO, 1.1, 0.5, true, 1.0, 0.12, wobble)

	assert_almost_eq(_top_spread(builder.triangles()), wobble, 1e-4, "the top's spread is the wobble given")


# --- cards and sprites -----------------------------------------------------------------------

func test_a_sprite_is_wound_with_its_front_face_to_the_eye() -> void:
	var builder: PlaceBuilder = _builder()
	builder.sprite(&"spatial_env_sprite", Vector3(1, 2, 3), 1.5, 0.4)

	var tris: Array[BuilderTriangle] = builder.triangles()

	assert_eq(tris.size(), 2)
	for t: BuilderTriangle in tris:
		assert_eq(t.offsets.size(), 3, "a corner offset each")
		var a: Vector3 = Vector3(t.offsets[0].x, t.offsets[0].y, 0.0)
		var b: Vector3 = Vector3(t.offsets[1].x, t.offsets[1].y, 0.0)
		var c: Vector3 = Vector3(t.offsets[2].x, t.offsets[2].y, 0.0)
		var view_normal: Vector3 = (c - a).cross(b - a).normalized()
		assert_true(view_normal.is_equal_approx(Vector3(0, 0, 1)), "view-space normal %s" % view_normal)
		assert_eq(t.a, Vector3(1, 2, 3), "every corner sits at the centre")
		assert_false(t.solid, "a sprite collides with nothing")
		assert_almost_eq(t.offsets[0].length(), 1.5 * 0.5 * sqrt(2.0), 1e-5, "the size is its full width")


func test_cards_and_unsolid_calls_make_non_colliding_triangles() -> void:
	var builder: PlaceBuilder = _builder()
	builder.card(&"spatial_env_cutout", Vector3(2, 0, 2), Vector3(0.6, 0, 0), Vector3(0, 1.8, 0))
	var card_end: int = builder.triangles().size()
	builder.box(&"spatial_env_baked", Vector3.ZERO, Vector3.ONE, false)
	builder.quad(&"spatial_env_baked", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK,
			Vector3.UP, false)
	builder.lump(&"spatial_env_baked", Vector3(4, 0, 0), Vector3.ONE * 0.5, false)
	builder.wall(&"spatial_env_baked", &"ghost", Vector3.ZERO, Vector3(2, 0, 0), 1.0, 0.4, false)
	var unsolid_end: int = builder.triangles().size()
	builder.box(&"spatial_env_baked", Vector3.ZERO, Vector3.ONE)

	var tris: Array[BuilderTriangle] = builder.triangles()

	assert_eq(card_end, 2, "a card is one quad")
	for i: int in unsolid_end:
		assert_false(tris[i].solid, "%s collides" % tris[i].call_label())
	for i: int in range(unsolid_end, tris.size()):
		assert_true(tris[i].solid, "a solid box collides")
	assert_true(tris[0].facing().is_equal_approx(Vector3(0, 0, 1)), "the card faces right x up")


# --- chance only from seed_for --------------------------------------------------------------

func test_every_shape_draws_chance_only_from_seed_for() -> void:
	seed(1)
	var first: PlaceBuilder = _every_shape()
	seed(987654321)
	randi()
	randf()
	var second: PlaceBuilder = _every_shape()

	assert_eq(_bytes(second.triangles()), _bytes(first.triangles()),
			"the global generator changed nothing")
	assert_true(first.seed_names().has(&"lintel_wall"), "the wall asked seed_for for its name")
	assert_true(first.seed_names().size() >= 2, "the shared noise is keyed by seed_for too")
	var pattern: RegEx = RegEx.create_from_string(CHANCE_PATTERN)
	assert_not_null(pattern.search("x = randf()"), "the pattern finds a chance call")
	assert_null(pattern.search("StableHash.stream_seed(1, n)"), "and not a seed made by name")
	for file: String in BUILDER_FILES:
		var text: String = FileAccess.get_file_as_string(file)
		assert_true(text.length() > 0, "read " + file)
		for line: String in text.split("\n"):
			assert_null(pattern.search(line), "%s: %s" % [file, line])


func test_the_shipped_knobs_file_reads_with_no_problem() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var knobs: PlaceBuilderKnobs = PlaceBuilderKnobs.read_file(PlaceBuilderKnobs.FILE, problems)

	assert_not_null(knobs)
	assert_eq(problems.size(), 0, str(problems))


func test_a_bad_knobs_row_is_refused_by_field() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var row: Dictionary = {"row_step": 0.5, "warp_reach": "far", "warp_frequency": 0.13,
			"grain_frequency": 1.0, "wall_top_wobble": 0.0, "wall_foot_sink": 0.6, "block_knock": 0.1,
			"lump_rough": 0.4, "colour": 3}

	var knobs: PlaceBuilderKnobs = PlaceBuilderKnobs.from_dict(row, problems)

	assert_null(knobs)
	var text: String = "\n".join(problems)
	assert_eq(problems.size(), 4, text)
	assert_true(text.contains("'warp_reach' is not a number"), text)
	assert_true(text.contains("'wall_top_wobble' is 0"), text)
	assert_true(text.contains("'tube_rough' is missing"), text)
	assert_true(text.contains("'colour' is not a knob"), text)


# --- helpers ----------------------------------------------------------------------------------

func _builder(place_seed: int = 7) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"keep", [AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))] as Array[AABB])
	builder.ground(&"stone")
	return builder


func _every_shape() -> PlaceBuilder:
	var builder: PlaceBuilder = _builder()
	builder.quad(&"spatial_env_baked", Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3.UP)
	builder.tri(&"spatial_env_baked", Vector3.ZERO, Vector3.RIGHT, Vector3.BACK, Vector3.UP)
	builder.vrows(&"spatial_env_baked", Vector3(0, 0, 3), Vector3(3, 0, 3), 0.0, 2.0, Vector3.BACK)
	builder.box(&"spatial_env_baked", Vector3(4, 0, 0), Vector3(6, 1, 2))
	builder.block(&"spatial_env_baked", Transform3D(Basis(), Vector3(8, 0.3, 0)), Vector3(0.5, 0.3, 0.4))
	builder.lump(&"spatial_env_baked", Vector3(10, 0.5, 0), Vector3(1, 0.7, 0.9))
	builder.tube_path(&"spatial_env_baked", PackedVector3Array([Vector3(12, 0, 0), Vector3(12.3, 2, 0)]),
			PackedFloat32Array([0.3, 0.2]), 6, true)
	builder.wall(&"spatial_env_baked", &"lintel_wall", Vector3(0, 0, 6), Vector3(9, 0, 7), 3.0, 0.7)
	builder.card(&"spatial_env_cutout", Vector3(14, 0, 0), Vector3(0.5, 0, 0), Vector3(0, 1, 0))
	builder.sprite(&"spatial_env_sprite", Vector3(14, 2, 0), 1.2, 0.3)
	return builder


func _wall_bytes(place_seed: int) -> PackedByteArray:
	var builder: PlaceBuilder = _builder(place_seed)
	builder.wall(&"spatial_env_baked", &"east_wall", WALL_FROM, WALL_TO, WALL_HEIGHT, WALL_THICK)
	return _bytes(builder.triangles())


func _bytes(tris: Array[BuilderTriangle]) -> PackedByteArray:
	var corners: PackedVector3Array = PackedVector3Array()
	var offsets: PackedVector2Array = PackedVector2Array()
	for t: BuilderTriangle in tris:
		corners.append_array(PackedVector3Array([t.a, t.b, t.c]))
		offsets.append_array(t.offsets)
	return var_to_bytes([corners, offsets])


# The height spread of the wall's top: the corners of its up-facing triangles.
func _top_spread(tris: Array[BuilderTriangle]) -> float:
	var low: float = INF
	var high: float = -INF
	for t: BuilderTriangle in tris:
		if t.facing().y < 0.5:
			continue
		for y: float in [t.a.y, t.b.y, t.c.y]:
			low = minf(low, y)
			high = maxf(high, y)
	return high - low


func _assert_closed_and_outward(builder: PlaceBuilder, made: int, centre: Vector3, what: String) -> void:
	var tris: Array[BuilderTriangle] = builder.triangles()
	assert_eq(made, tris.size(), "%s reports its triangle count" % what)
	assert_true(made >= 12, "%s made triangles (%d)" % [what, made])
	var inward: int = 0
	for t: BuilderTriangle in tris:
		if t.facing().dot(t.middle() - centre) <= 0.0:
			inward += 1
	assert_eq(inward, 0, "%s: triangles facing the centre" % what)
	assert_eq(_open_edges(tris), 0, "%s: open edges" % what)
	assert_true(_signed_volume(tris) > 0.0, "%s: outward volume" % what)


# Counts edges not matched by the same edge run the other way in another triangle.
func _open_edges(tris: Array[BuilderTriangle]) -> int:
	var edges: Dictionary[String, int] = {}
	for t: BuilderTriangle in tris:
		var corners: Array[Vector3] = [t.a, t.b, t.c]
		for i: int in 3:
			var key: String = "%s>%s" % [corners[i], corners[(i + 1) % 3]]
			edges[key] = edges.get(key, 0) + 1
	var open: int = 0
	for key: String in edges:
		var ends: PackedStringArray = key.split(">")
		var back: String = "%s>%s" % [ends[1], ends[0]]
		if edges.get(back, 0) != edges[key]:
			open += 1
	return open


# The volume the triangles close, positive when they face out (front faces clockwise from the front).
func _signed_volume(tris: Array[BuilderTriangle]) -> float:
	var volume: float = 0.0
	for t: BuilderTriangle in tris:
		volume += t.a.dot(t.c.cross(t.b)) / 6.0
	return volume
