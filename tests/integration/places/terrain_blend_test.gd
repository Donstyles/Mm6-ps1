## Place pipeline story 029: ground kinds blend softly into each other. Across a road on grass the
## road's share falls from 1 to 0 over `blend_width`, shares sum to 1 at every corner, no corner and
## no triangle carries more than three kinds, each terrain triangle keeps its face's kind for
## collision and takes its tile from `place_ground_look.json`, and a kind with no row or no texture file
## fails the terrain naming the kind. Here because this folder is the one allowed to read
## `res://assets/` (the look table and its tiles).
extends "res://tests/support/test_case.gd"

const SEED: int = 29
## The blend's width, metres (`place_bake_knobs.json`), and the look table.
const BLEND_WIDTH: float = 1.5
## The road: a straight strip along x through z 0, metres.
const ROAD_WIDTH: float = 4.0
const ROAD_FROM: Vector3 = Vector3(-40, 0, 0)
const ROAD_TO: Vector3 = Vector3(40, 0, 0)
const AREA: Rect2 = Rect2(-48.0, -32.0, 96.0, 64.0)
const CELL_SIZE: float = 64.0
## Corners nearer the road's ends or the rim than this are left out of the fall's reading, metres.
const END_CLEAR: float = 8.0
const RIM_CLEAR: float = 4.0
## How far a share may stand from the straight fall (the ground beside the road is not quite
## flat, and the fall is measured in space), and how far shares may stand from summing to 1.
const FALL_TOLERANCE: float = 0.05
const SUM_TOLERANCE: float = 1e-5
## A corner this near the strip's edge stands on it, metres.
const ON_EDGE: float = 1e-3
const ROAD: StringName = &"dirt_road"
const GRASS: StringName = &"grass"
const BLEND_SHADER: StringName = &"spatial_env_blend"
## Four kinds about one corner, for the three-kind cap.
const FAN_KINDS: Array[StringName] = [&"grass", &"dirt_road", &"rock", &"earth"]
## Where the ground tiles are, the start of their file names, and story 033's road tile (ruling 12).
const TILES_DIR: String = "res://assets/art/world/tiles"
const GROUND_TILE_PREFIX: String = "ground_"
const OLD_ROAD_TILE: String = "res://assets/art/world/tiles/dirt_path.png"
## A texture path with no file.
const NO_FILE: String = "res://assets/art/world/tiles/no_such_ground_tile.png"


func test_across_a_road_on_grass_the_roads_share_falls_from_1_to_0_over_blend_width_and_shares_sum_to_1() -> void:
	# Arrange
	var field: PlaceHeightField = _field()
	var road: PlaceTerrainRoad = field.roads()[0]
	var half: float = road.half_width()
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(field, AREA, [] as Array[PackedVector2Array])
	assert_eq(mesh.problems, PackedStringArray(), "the area meshes")
	# Act
	var blend: PlaceGroundBlend = PlaceGroundBlend.build(mesh.positions, mesh.triangles, mesh.kinds, BLEND_WIDTH)
	# Assert
	var used: Dictionary[int, bool] = {}
	for i: int in mesh.triangles:
		used[i] = true
	var read: int = 0
	var on_edge: int = 0
	var worst: float = 0.0
	for v: int in used:
		var kinds: Array[StringName] = blend.kinds_at(v)
		var total: float = 0.0
		for kind: StringName in kinds:
			total += blend.share(v, kind)
		if absf(total - 1.0) > SUM_TOLERANCE or kinds.is_empty() or kinds.size() > PlaceGroundBlend.MOST:
			fail("corner %d at %s carries %s summing to %f" % [v, mesh.positions[v], kinds, total])
			return
		var p: Vector3 = mesh.positions[v]
		if absf(p.x) > ROAD_TO.x - END_CLEAR or absf(p.z) > AREA.end.y - RIM_CLEAR:
			continue
		var inside: float = half - float(road.shape.line_frame(p.x, p.z)[2])
		var wanted: float = clampf(0.5 + inside / BLEND_WIDTH, 0.0, 1.0)
		var got: float = blend.share(v, ROAD)
		worst = maxf(worst, absf(got - wanted))
		read += 1
		if absf(inside) < ON_EDGE:
			on_edge += 1
			assert_almost_eq(got, 0.5, SUM_TOLERANCE, "a corner on the road's edge is half road (at %s)" % p)
		elif inside >= BLEND_WIDTH * 0.5:
			assert_almost_eq(got, 1.0, SUM_TOLERANCE, "half a blend_width inside, the ground is all road (at %s)" % p)
		elif inside <= -BLEND_WIDTH * 0.5:
			assert_almost_eq(got, 0.0, SUM_TOLERANCE, "half a blend_width outside, no road is left (at %s)" % p)
		if failures.size() > 5:
			return
	assert_true(read > 1000 and on_edge > 100, "the fall was read at %d corners, %d of them on the road's edge" % [read, on_edge])
	assert_le(worst, FALL_TOLERANCE, "the road's share follows 0.5 + inside / blend_width at every corner; worst %f" % worst)


func test_where_four_kinds_meet_a_corner_keeps_its_three_heaviest_and_each_triangle_at_most_three() -> void:
	# Arrange: four triangles about the origin, each its own kind.
	var positions: PackedVector3Array = PackedVector3Array([Vector3.ZERO, Vector3(4, 0, 0), Vector3(0, 0, 4),
			Vector3(-4, 0, 0), Vector3(0, 0, -4)])
	var triangles: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 1])
	var look: PlaceGroundLook = _look()
	# Act
	var blend: PlaceGroundBlend = PlaceGroundBlend.build(positions, triangles, FAN_KINDS, BLEND_WIDTH)
	# Assert
	assert_eq(blend.kinds_at(0), FAN_KINDS.slice(0, 3), "the middle corner keeps three of its four kinds")
	for kind: StringName in blend.kinds_at(0):
		assert_almost_eq(blend.share(0, kind), 1.0 / 3.0, SUM_TOLERANCE, "each kept kind has a third")
	for t: int in FAN_KINDS.size():
		var lay: PlaceGroundBlend.Lay = blend.lay(t, look)
		assert_true(lay.kinds.size() <= PlaceGroundBlend.MOST and lay.kinds.has(FAN_KINDS[t]),
				"triangle %d of %s is drawn with %s: at most three kinds, its own among them" % [t, FAN_KINDS[t], lay.kinds])
		for c: int in 3:
			var shares: Vector3 = PlaceGroundBlend.shares_of(lay.uv2[c])
			assert_almost_eq(shares.x + shares.y + shares.z, 1.0, SUM_TOLERANCE, "the UV2 of triangle %d corner %d reads back to shares summing to 1" % [t, c])
			for n: int in 3:
				assert_almost_eq(shares[n], lay.shares[c * 3 + n], SUM_TOLERANCE, "triangle %d corner %d kind %d: the UV2 carries its share" % [t, c, n])
		for n: int in lay.kinds.size() - 1:
			assert_true(look.order(lay.kinds[n]) < look.order(lay.kinds[n + 1]), "the kinds are in the look table's order: %s" % [lay.kinds])


func test_the_builders_terrain_draws_each_face_blended_with_its_kinds_tile_and_keeps_its_kind_for_collision() -> void:
	# Arrange
	var field: PlaceHeightField = _field()
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(field, AREA, [] as Array[PackedVector2Array])
	var look: PlaceGroundLook = _look()
	var builder: PlaceBuilder = _builder()
	# Act: the current tile is not the ground's (ruling 3).
	builder.tile("res://assets/art/world/tiles/timber.png")
	var made: int = builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _budgets(), CELL_SIZE,
			[] as Array[PackedVector2Array], 0.0)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the terrain builds clean")
	assert_eq(made, mesh.triangle_count(), "one builder triangle a face of the mesh")
	var both: int = 0
	for t: int in mini(made, builder.triangles().size()):
		var tri: BuilderTriangle = builder.triangles()[t]
		if tri.ground_kind != mesh.kinds[t] or tri.shader != BLEND_SHADER or tri.tile != look.texture(mesh.kinds[t]):
			fail("triangle %d: kind %s (the face's %s), shader %s, tile %s" % [t, tri.ground_kind, mesh.kinds[t], tri.shader, tri.tile])
			return
		if tri.blend_kinds.size() > PlaceGroundBlend.MOST or not tri.blend_kinds.has(String(tri.ground_kind)) \
				or tri.weights.size() != 3 or tri.blend_tiles.size() != tri.blend_kinds.size():
			fail("triangle %d of %s is drawn with %s, weights %s" % [t, tri.ground_kind, tri.blend_kinds, tri.weights])
			return
		for n: int in tri.blend_kinds.size():
			if tri.blend_tiles[n] != look.texture(StringName(tri.blend_kinds[n])) \
					or not is_equal_approx(tri.blend_metres[n], look.tile_metres(StringName(tri.blend_kinds[n]))):
				fail("triangle %d: kind %s is drawn with %s at %f m" % [t, tri.blend_kinds[n], tri.blend_tiles[n], tri.blend_metres[n]])
				return
		if tri.blend_kinds == PackedStringArray([String(GRASS), String(ROAD)]):
			both += 1
	assert_true(both > 100, "%d triangles along the road's edges carry grass under road" % both)


func test_a_kind_with_no_row_or_no_texture_file_fails_the_terrain_naming_the_kind() -> void:
	# Arrange: the shipped table without the road's row, then with the road's texture file missing.
	var rows: Array = _rows()
	var without: Array = rows.filter(func(row: Dictionary) -> bool: return row["kind"] != String(ROAD))
	var missing: Array = rows.duplicate(true)
	for row: Dictionary in missing:
		if row["kind"] == String(ROAD):
			row["texture"] = NO_FILE
	var wanted: Array[String] = ["ground kind 'dirt_road' has no row in place_ground_look.json",
			"ground kind 'dirt_road': its texture file %s is missing" % NO_FILE]
	var tables: Array = [without, missing]
	for n: int in tables.size():
		var problems: PackedStringArray = PackedStringArray()
		var look: PlaceGroundLook = PlaceGroundLook.from_rows(tables[n], problems)
		assert_eq(problems, PackedStringArray(), "the table reads")
		var builder: PlaceBuilder = _builder()
		builder.set_ground_look(look, BLEND_WIDTH)
		# Act
		var made: int = builder.terrain(&"spatial_env_baked", &"ground", _field(), AREA, _budgets(), CELL_SIZE,
				[] as Array[PackedVector2Array], 0.0)
		# Assert
		assert_eq(made, 0, "nothing is laid")
		var lines: PackedStringArray = builder.check()
		assert_true(lines.size() == 1 and lines[0].ends_with(wanted[n]), "the bake fails naming the kind: %s" % [lines])


func test_the_shipped_table_has_a_row_and_a_texture_file_for_every_ground_kind_and_the_knob_is_1_5() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var look: PlaceGroundLook = PlaceGroundLook.read_file(PlaceGroundLook.FILE, problems)
	var kinds: Array[StringName] = PlaceBake.read_ground_kinds(PlaceBake.GROUND_KINDS_PATH, problems)
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the files read")
	if look == null or knobs == null:
		return
	var refused_tint: PackedStringArray = PackedStringArray()
	assert_true(kinds.size() >= 9, "the world lists %d ground kinds" % kinds.size())
	assert_eq(look.problems_for(kinds), PackedStringArray(), "every ground kind has a row and its texture's file")
	# Ruling 12: the rows are the world's ground kinds, no more and no fewer (the order is the table's own).
	var listed: Array[String] = []
	var rowed: Array[String] = []
	for kind: StringName in kinds:
		listed.append(String(kind))
	for kind: StringName in look.kinds():
		rowed.append(String(kind))
	listed.sort()
	rowed.sort()
	assert_eq(rowed, listed, "the table's rows are the kinds of world_ground_kinds.json")
	# Ruling 12: every ground tile on disk is a row's (ruling 11: and a row carries no tint).
	var drawn: Array[String] = []
	for file: String in DirAccess.get_files_at(TILES_DIR):
		if file.begins_with(GROUND_TILE_PREFIX) and file.ends_with(".png"):
			drawn.append(TILES_DIR.path_join(file))
	var named: Array[String] = []
	for kind: StringName in look.kinds():
		if not named.has(look.texture(kind)):
			named.append(look.texture(kind))
	drawn.sort()
	named.sort()
	assert_eq(drawn, named, "every ground tile in %s is a row's texture" % TILES_DIR)
	assert_false(FileAccess.file_exists(OLD_ROAD_TILE), "story 033's dirt_path.png is gone")
	assert_null(PlaceGroundLook.from_rows([{"kind": "grass", "texture": "res://x.png", "tile_metres": 2.0,
			"tint": [1.0, 1.0, 1.0]}], refused_tint), "a row with a tint is refused")
	assert_eq(refused_tint, PackedStringArray(["ground_look: row 0: 'tint' is not a field"]))
	assert_eq(knobs.blend_width, BLEND_WIDTH, "blend_width")
	var refused: PackedStringArray = PackedStringArray()
	assert_null(PlaceGroundLook.from_rows([{"kind": "grass", "texture": "res://x.png", "tile_metres": 0.0}], refused), "a tile of no size is refused")
	assert_eq(refused, PackedStringArray(["ground_look: kind 'grass': 'tile_metres' is not a number above 0"]))


func _rows() -> Array:
	var json: JSON = JSON.new()
	assert_eq(json.parse(FileAccess.get_file_as_string(PlaceGroundLook.FILE)), OK, "place_ground_look.json parses")
	return (json.data as Dictionary)["rows"]


func _look() -> PlaceGroundLook:
	return PlaceGroundLook.read_file(PlaceGroundLook.FILE, PackedStringArray())


func _knobs() -> PlaceTerrainKnobs:
	return PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, PackedStringArray())


func _budgets() -> PlaceKitBudgets:
	return PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())


func _seeds() -> Callable:
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(SEED, seed_name)


# Open ground with one straight dirt road along x.
func _field() -> PlaceHeightField:
	var problems: PackedStringArray = PackedStringArray()
	var road: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"lane", PackedVector3Array([ROAD_FROM, ROAD_TO]),
			{"shape": "road", "width": ROAD_WIDTH, "ground": String(ROAD)}, _knobs(), _seeds(), problems)
	assert_eq(problems, PackedStringArray(), "the road builds clean")
	return PlaceHeightField.new([road] as Array[PlaceTerrainShape], _knobs(), 0.0, _seeds())


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(),
			PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-50, -20, -34), Vector3(100, 80, 68))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	return builder
