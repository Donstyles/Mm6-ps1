## Place pipeline story 011, the writer itself (from the story 010 builder's draft,
## `production/epics/place-pipeline/drafts/place_cells_written_test.gd.txt`): a cell is a node of
## meshes only, one a room and shader in room then shader order, casting nothing, on its room's
## light layer; corners keep the builder's clockwise front; vertex colour is light / 2 with alpha 0;
## `CUSTOM0` is RGBA float with `s` in r and the corner's haze colour in gba (story 010 ruling 5,
## on rooms with two haze colours); a shader not for places fails naming the call; part triangles
## are left out; a packing flag that does not read back is refused (ADR-0001 Decisions 6 and 7;
## ADR-0002's vertex format; ADR-0020 Decision 1).
##
## Everything is in memory: the bake process and its files are
## `tests/integration/places/place_cells_written_test.gd`.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const CUTOUT: StringName = &"spatial_env_cutout"
## A plain surface (ADR-0002's table): it carries no CUSTOM1 (story 079).
const PLAIN: StringName = &"spatial_env_water"
const CELL_SIZE: float = 64.0
const CELL: Vector2i = Vector2i(-1, 0)
## Everything is built 10 m along z, so it lies in cell (-1, 0).
const AT: Vector3 = Vector3(0, 0, 10)
## The hall's own haze colour; the open air takes the place's (`PlaceBuilderFixtures.PLACE_HAZE`).
const HALL_HAZE: Color = Color(0.05, 0.05, 0.06, 1.0)
## The render data's start values for the haze fade (`render_knobs.json`).
const BLEND: float = 4.0
const SIDE: float = 1.0
const EDGE: float = 0.25
## The light layers given to the hall (room 0) and the open air (room 1) for these tests.
const LAYERS: Array[int] = [2, 3]
## The sky part every corner is given, and the sun part; `s` is (corner % 5) / 4.
const SKY: Color = Color(0.21, 0.33, 0.38, 1.0)
const SUN: Color = Color(0.80, 0.76, 0.66, 1.0)
## A light over 2 in red, clamped to 1 in the vertex colour.
const HOT: Color = Color(2.6, 0.4, 0.2, 1.0)
## Colours read back in 8 bits.
const COLOUR_SLACK: float = PlaceCellWriter.COLOUR_SLACK
const SLACK: float = 1e-6
## A world tile on disk, and the name its mesh takes (story 018, third rework).
const TILE: String = "res://assets/art/world/tiles/paving.png"
const TILE_NAME: String = "paving"


# --- what a cell holds --------------------------------------------------------------------------

func test_a_cell_is_meshes_only_one_per_room_and_shader_in_room_then_shader_order_casting_off() -> void:
	var made: Dictionary = _made(false)
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_eq(writer.problems, PackedStringArray(), "no faults")
	var names: Array[String] = []
	for node: Node in _all(root):
		assert_null(node.get_script(), "no script on %s" % node.name)
		assert_false(node is CollisionObject3D or node is Light3D, "%s is no body and no light" % node.name)
		assert_true(node == root or node is MeshInstance3D, "%s is a mesh" % node.name)
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child as MeshInstance3D
		names.append(String(mi.name))
		assert_eq(mi.owner, root, "%s is owned by the cell, so it is packed" % mi.name)
		assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s casts nothing" % mi.name)
		var room: int = mi.get_meta(&"room")
		assert_eq(mi.layers, 1 << (LAYERS[room] - 1), "%s is on its room's light layer" % mi.name)
		assert_eq(mi.mesh.get_surface_count(), 1, "one surface")
	assert_eq(names, ["room_0_spatial_env_baked", "room_0_spatial_env_cutout", "room_1_spatial_env_baked"] as Array[String],
			"rooms in number order, then shaders in the table's order")
	assert_eq(root.get_child(0).get_meta(&"shader"), SHADER, "the shader is kept as metadata")
	assert_eq(writer.meshes, 3, "three meshes counted")
	root.free()


func test_corners_keep_the_builders_clockwise_front_and_every_triangle_is_drawn_once() -> void:
	var made: Dictionary = _made(false)
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	var mesh: BakeMesh = made["mesh"]
	var triangles: Array[BuilderTriangle] = made["triangles"]
	var count: int = 0
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var group: PackedInt32Array = _group(made, mi.get_meta(&"room"), mi.get_meta(&"shader"))
		assert_eq(index.size(), group.size() * 3, "%s: three indices a triangle" % mi.name)
		for j: int in mini(group.size(), index.size() / 3):
			var a: Vector3 = verts[index[j * 3]]
			var b: Vector3 = verts[index[j * 3 + 1]]
			var c: Vector3 = verts[index[j * 3 + 2]]
			assert_eq([a, b, c], [mesh.corner(group[j], 0), mesh.corner(group[j], 1), mesh.corner(group[j], 2)],
					"%s triangle %d: the corners copied straight" % [mi.name, j])
			var facing: Vector3 = (c - a).cross(b - a)
			assert_true(facing.dot(triangles[mesh.sources[group[j]]].facing()) > 0.0,
					"%s triangle %d faces the builder's front" % [mi.name, j])
		count += group.size()
	assert_eq(count, (made["list"] as PackedInt32Array).size(), "every triangle of the cell, once")
	assert_eq(writer.drawn, count, "counted")
	root.free()


# --- the vertex format --------------------------------------------------------------------------

func test_vertex_colour_is_light_halved_with_alpha_0_and_custom0_r_is_s_and_light_over_2_clamps() -> void:
	var made: Dictionary = _made(false)
	var mesh: BakeMesh = made["mesh"]
	var hot: int = (made["list"] as PackedInt32Array)[0] * 3
	mesh.corner_sky[hot] = HOT
	mesh.corner_share[hot] = 0.0
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	for child: Node in root.get_children():
		var mi: MeshInstance3D = child
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var group: PackedInt32Array = _group(made, mi.get_meta(&"room"), mi.get_meta(&"shader"))
		for j: int in group.size():
			for k: int in 3:
				var i: int = group[j] * 3 + k
				var v: int = index[j * 3 + k]
				var light: Color = mesh.corner_light(i)
				var want: Color = Color(minf(light.r / 2.0, 1.0), minf(light.g / 2.0, 1.0), minf(light.b / 2.0, 1.0), 0.0)
				_near(colours[v], want, COLOUR_SLACK, "%s corner %d: colour light / 2, alpha 0" % [mi.name, i])
				assert_almost_eq(custom[v * 4], mesh.corner_share[i], SLACK, "%s corner %d: CUSTOM0.r is s" % [mi.name, i])
	assert_eq(writer.clipped, 1, "the one corner with light over 2 is counted")
	var first: Array = (root.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)
	assert_almost_eq((first[Mesh.ARRAY_COLOR] as PackedColorArray)[0].r, 1.0, COLOUR_SLACK, "clamped to 1")
	root.free()


func test_custom0_gba_is_each_corners_haze_colour_on_rooms_with_two_haze_colours() -> void:
	var made: Dictionary = _made(false)
	var mesh: BakeMesh = made["mesh"]
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	var hall_seen: bool = false
	var day_seen: bool = false
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var group: PackedInt32Array = _group(made, mi.get_meta(&"room"), mi.get_meta(&"shader"))
		for j: int in group.size():
			for k: int in 3:
				var i: int = group[j] * 3 + k
				var v: int = index[j * 3 + k]
				var gba: Color = Color(custom[v * 4 + 1], custom[v * 4 + 2], custom[v * 4 + 3], 1.0)
				var haze: Color = mesh.corner_haze[i]
				_near(gba, Color(haze.r, haze.g, haze.b, 1.0), SLACK, "%s corner %d: CUSTOM0.gba is its haze" % [mi.name, i])
				hall_seen = hall_seen or _same_rgb(gba, HALL_HAZE)
				day_seen = day_seen or _same_rgb(gba, PlaceBuilderFixtures.PLACE_HAZE)
	assert_true(hall_seen, "the hall's own dark haze is written")
	assert_true(day_seen, "the open air's place haze is written")
	root.free()


func test_every_surface_carries_normals_and_custom0_as_rgba_float() -> void:
	var made: Dictionary = _made(false)
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	var normals: PackedVector3Array = made["normals"]
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child
		var format: int = mi.mesh.surface_get_format(0)
		assert_true(format & Mesh.ARRAY_FORMAT_NORMAL != 0, "%s has normals" % mi.name)
		assert_eq((format >> Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) & Mesh.ARRAY_FORMAT_CUSTOM_MASK,
				Mesh.ARRAY_CUSTOM_RGBA_FLOAT, "%s: CUSTOM0 RGBA float" % mi.name)
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var group: PackedInt32Array = _group(made, mi.get_meta(&"room"), mi.get_meta(&"shader"))
		var first: Vector3 = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)[index[0]]
		assert_true(first.distance_to(normals[group[0] * 3]) < PlaceCellWriter.NORMAL_SLACK,
				"%s: the corner's normal (%s against %s)" % [mi.name, first, normals[group[0] * 3]])
	root.free()


func test_grounded_surfaces_carry_custom1_r_float_unpacking_to_each_corners_sun_keep_and_plain_carry_none() -> void:
	# Story 079 criterion 4: `sun_keep` packed in CUSTOM1 as R float, read back exactly.
	var made: Dictionary = _made(false, false, true)
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_eq(writer.problems, PackedStringArray(), "no faults")
	var mesh: BakeMesh = made["mesh"]
	var grounded: int = 0
	var plain: int = 0
	for child: Node in root.get_children():
		var mi: MeshInstance3D = child
		var shader: StringName = mi.get_meta(&"shader")
		var format: int = mi.mesh.surface_get_format(0)
		var custom1: int = (format >> Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) & Mesh.ARRAY_FORMAT_CUSTOM_MASK
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		if not PlaceShaderTable.is_grounded(shader):
			plain += 1
			assert_eq(format & Mesh.ARRAY_FORMAT_CUSTOM1, 0, "%s: a plain surface carries no CUSTOM1" % mi.name)
			continue
		grounded += 1
		assert_true(format & Mesh.ARRAY_FORMAT_CUSTOM1 != 0, "%s carries CUSTOM1" % mi.name)
		assert_eq(custom1, Mesh.ARRAY_CUSTOM_R_FLOAT, "%s: CUSTOM1 as R float" % mi.name)
		var packed: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM1]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var group: PackedInt32Array = _group(made, mi.get_meta(&"room"), shader)
		assert_eq(packed.size(), (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), "%s: one keep a vertex" % mi.name)
		for n: int in group.size() * 3:
			var corner: int = group[n / 3] * 3 + n % 3
			assert_eq(PlaceSunKeep.unpack(packed[index[n]]), mesh.corner_keep[corner],
					"%s corner %d: the bake's sun_keep exactly" % [mi.name, corner])
	assert_true(grounded >= 2 and plain >= 1, "grounded %d and plain %d surfaces judged" % [grounded, plain])
	root.free()


func test_a_corner_with_no_sun_keep_writes_0() -> void:
	var made: Dictionary = _made(false)
	(made["mesh"] as BakeMesh).corner_keep.clear()
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_eq(writer.problems, PackedStringArray(), "no faults")
	for child: Node in root.get_children():
		var packed: PackedFloat32Array = (child as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM1]
		assert_false(packed.is_empty(), "%s carries CUSTOM1" % child.name)
		for value: float in packed:
			assert_eq(value, 0.0, "%s: none written, the shader takes shadow_keep" % child.name)
	root.free()


# --- faults -------------------------------------------------------------------------------------

func test_a_triangle_naming_a_shader_not_for_places_fails_naming_the_shader_and_the_call() -> void:
	var made: Dictionary = _made(false)
	var mesh: BakeMesh = made["mesh"]
	var triangles: Array[BuilderTriangle] = made["triangles"]
	var bad: BuilderTriangle = triangles[mesh.sources[(made["list"] as PackedInt32Array)[0]]]
	bad.shader = &"spatial_char_mover"
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_eq(writer.problems.size(), 1, "one fault: %s" % writer.problems)
	if writer.problems.size() == 1:
		assert_true(writer.problems[0].contains("'spatial_char_mover'"), "names the shader: " + writer.problems[0])
		assert_true(writer.problems[0].contains(bad.call_label()), "names the call: " + writer.problems[0])
	root.free()


func test_part_triangles_are_left_out_of_the_cell_and_counted() -> void:
	var made: Dictionary = _made(true)
	var writer: PlaceCellWriter = _writer(made)

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_true(writer.parts_left > 0, "the cage's triangles are left out: %d" % writer.parts_left)
	assert_eq(writer.drawn + writer.parts_left, (made["list"] as PackedInt32Array).size(), "the rest are drawn")
	var indices: int = 0
	for child: Node in root.get_children():
		indices += ((child as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
	assert_eq(indices / 3, writer.drawn, "the meshes hold no part triangle")
	root.free()


func test_a_packing_flag_that_moves_the_uvs_is_refused_and_the_chosen_flags_read_back() -> void:
	var made: Dictionary = _made(false, true)
	var refused: PlaceCellWriter = _writer(made, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	var chosen: PlaceCellWriter = _writer(made)

	var a: Node3D = refused.cell_node(CELL, made["list"])
	var b: Node3D = chosen.cell_node(CELL, made["list"])

	assert_true(refused.problems.size() > 0, "ARRAY_FLAG_COMPRESS_ATTRIBUTES is refused")
	if refused.problems.size() > 0:
		var line: String = refused.problems[0]
		assert_true(line.contains("packing flags %d" % Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES), "names the flag: " + line)
		assert_true(line.contains("UV moved"), "names the UVs read back: " + line)
	assert_eq(chosen.problems, PackedStringArray(), "PACK_FLAGS reads back")
	assert_eq(PlaceCellWriter.PACK_FLAGS, 0, "no packing flag is chosen")
	a.free()
	b.free()


# --- the materials ------------------------------------------------------------------------------

func test_the_store_gives_one_material_a_shader_and_texture_and_refuses_a_texture_with_no_file() -> void:
	var store: PlaceMaterialsStore = PlaceMaterialsStore.new()
	var tile: Texture2D = load("res://assets/art/world/tiles/paving.png") as Texture2D

	var plain: ShaderMaterial = store.material(SHADER)
	var again: ShaderMaterial = store.material(SHADER)
	var tiled: ShaderMaterial = store.material(SHADER, tile)
	var tiled_again: ShaderMaterial = store.material(SHADER, tile)

	assert_true(plain == again, "one material for the shader")
	assert_true(tiled == tiled_again, "one material for the shader and texture")
	assert_false(plain == tiled, "another for another texture")
	assert_eq(store.count(), 2, "two held")
	assert_eq(plain.shader.resource_path, PlaceMaterialsStore.SHADER_PATH % SHADER, "the production shader")
	assert_eq(tiled.get_shader_parameter(PlaceMaterialsStore.TEXTURE_PARAMETER), tile, "the texture is named")
	assert_true(PlaceMaterialsStore.file_name(SHADER, tile).begins_with("spatial_env_baked__paving_"), "its file name")
	# A card shader reads `card_tex`, which the texture must be set on (story 032 ruling 14), and
	# every shader the table knows declares the parameter its texture goes to.
	var leaf: Texture2D = load("res://assets/art/world/foliage/leafcard.png") as Texture2D
	for card_shader: StringName in PlaceMaterialsStore.CARD_SHADERS:
		var card: ShaderMaterial = store.material(card_shader, leaf)
		assert_eq(card.get_shader_parameter(&"card_tex"), leaf, "%s takes its texture on card_tex" % card_shader)
		assert_eq(card.get_shader_parameter(PlaceMaterialsStore.TEXTURE_PARAMETER), null, "%s has no albedo_tex" % card_shader)
	for shader: StringName in PlaceMaterialsStore.CARD_SHADERS + ([SHADER] as Array[StringName]):
		var code: String = (load(PlaceMaterialsStore.SHADER_PATH % shader) as Shader).code
		assert_true(code.contains("uniform sampler2D %s " % PlaceMaterialsStore.texture_parameter(shader)),
				"%s declares the %s its texture is set on" % [shader, PlaceMaterialsStore.texture_parameter(shader)])

	var loose: PlaceMaterialsStore = PlaceMaterialsStore.new()
	var image: Image = Image.create(2, 2, false, Image.FORMAT_RGBA8)
	loose.material(SHADER, ImageTexture.create_from_image(image))
	var faults: PackedStringArray = loose.save("user://never_written")
	assert_eq(faults.size(), 1, "a texture with no file is refused: %s" % faults)
	assert_false(DirAccess.dir_exists_absolute("user://never_written"), "and nothing is written")


func test_a_tiles_triangles_are_their_own_mesh_after_the_untiled_one_drawn_with_the_stores_material_for_that_texture() -> void:
	var made: Dictionary = _made(false, false, false, true)
	var store: PlaceMaterialsStore = PlaceMaterialsStore.new()
	var writer: PlaceCellWriter = PlaceCellWriter.new(made["mesh"], made["triangles"], made["rooms"], made["normals"],
			store, PlaceCellWriter.PACK_FLAGS)
	var texture: Texture2D = load(TILE) as Texture2D

	var root: Node3D = writer.cell_node(CELL, made["list"])

	assert_eq(writer.problems, PackedStringArray(), "no faults")
	var names: Array[String] = []
	for child: Node in root.get_children():
		names.append(String(child.name))
	assert_eq(names, ["room_0_spatial_env_baked", "room_0_spatial_env_baked__" + TILE_NAME, "room_0_spatial_env_cutout",
			"room_1_spatial_env_baked"] as Array[String], "room, then shader, then tile with none first")
	var tiled: MeshInstance3D = root.get_node("room_0_spatial_env_baked__" + TILE_NAME) as MeshInstance3D
	var plain: MeshInstance3D = root.get_node("room_0_spatial_env_baked") as MeshInstance3D
	if tiled != null and plain != null:
		assert_eq(tiled.get_meta(&"tile", ""), TILE, "the tiled mesh names its tile")
		assert_false(plain.has_meta(&"tile"), "an untiled mesh names none")
		assert_eq(tiled.mesh.get_faces().size(), 6, "the tiled quad's two triangles, and only those")
		assert_true(tiled.mesh.surface_get_material(0) == store.material(SHADER, texture), "the store's material for the texture")
		assert_eq((tiled.mesh.surface_get_material(0) as ShaderMaterial).get_shader_parameter(PlaceMaterialsStore.TEXTURE_PARAMETER),
				texture, "drawn with the tile")
		assert_true(plain.mesh.surface_get_material(0) == store.material(SHADER), "the untiled mesh keeps the shader's own material")
	root.free()


# --- helpers ------------------------------------------------------------------------------------

## The hall (room 0, its own dark haze) with a door onto the open air (room 1), a cut-out panel in
## the hall, the cage part when `with_cage`, and, when `wide`, the open air's floor in 4 m tiles
## out to 60 m, whose texture coordinates in metres a 16-bit packing moves. Welded, cut at 64 m,
## lit with fixed figures, hazed. Every triangle lies in cell (-1, 0).
func _made(with_cage: bool, wide: bool = false, with_pool: bool = false, tiled: bool = false) -> Dictionary:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(AT + Vector3(-6, 0, -8), Vector3(12, 4, 8))] as Array[AABB], HALL_HAZE)
	builder.room(&"outside", [AABB(AT + Vector3(-62, -1, 0), Vector3(62, 10, 40))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	var rect: OpeningRect = PlaceBuilderFixtures.opening_rect(AT + Vector3(-3, 1, 0))
	rect.normal = Vector3(0, 0, -1)
	builder.opening(&"hall", &"outside", rect)
	builder.ground(&"stone")
	builder.room(&"hall")
	builder.quad(SHADER, AT + Vector3(-6, 0, -8), AT + Vector3(-1, 0, -8), AT + Vector3(-1, 0, 0), AT + Vector3(-6, 0, 0), Vector3.UP)
	builder.quad(SHADER, AT + Vector3(-6, 0, 0), AT + Vector3(-3.5, 0, 0), AT + Vector3(-3.5, 3, 0), AT + Vector3(-6, 3, 0), Vector3.FORWARD)
	builder.quad(CUTOUT, AT + Vector3(-5, 0, -6), AT + Vector3(-2, 0, -6), AT + Vector3(-2, 2, -6), AT + Vector3(-5, 2, -6), Vector3.BACK)
	if tiled:
		builder.tile(TILE)
		builder.quad(SHADER, AT + Vector3(-5, 0, -7), AT + Vector3(-4, 0, -7), AT + Vector3(-4, 1, -7), AT + Vector3(-5, 1, -7), Vector3.BACK)
		builder.tile("")
	if with_cage:
		builder.part("test/lift/cage", &"lift", false, true)
		builder.box(SHADER, AT + Vector3(-4, 0.05, -4), AT + Vector3(-3, 2, -3), true, 0.0)
		builder.end_part()
	builder.room(&"outside")
	if with_pool:
		builder.quad(PLAIN, AT + Vector3(-12, 0.1, 1), AT + Vector3(-9, 0.1, 1), AT + Vector3(-9, 0.1, 4),
				AT + Vector3(-12, 0.1, 4), Vector3.UP)
	var reach: float = 60.0 if wide else 6.0
	var step: float = 4.0 if wide else 5.0
	var x: float = -1.0 - reach
	while x < -1.0:
		builder.quad(SHADER, AT + Vector3(x, 0, 0.5), AT + Vector3(minf(x + step, -1.0), 0, 0.5),
				AT + Vector3(minf(x + step, -1.0), 0, 6), AT + Vector3(x, 0, 6), Vector3.UP)
		x += step
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	mesh.corner_keep.resize(count)
	for i: int in count:
		mesh.corner_share[i] = float(i % 5) / 4.0
		mesh.corner_sky[i] = SKY
		mesh.corner_sun[i] = SUN
		# A different keep at every corner (story 079), so a vertex shared wrongly would show.
		mesh.corner_keep[i] = Color(float(i % 255 + 1) / 255.0, float((i * 3) % 255 + 1) / 255.0, float((i * 7) % 255 + 1) / 255.0, 1.0)
	PlaceHazeBake.new(builder.rooms(), builder.openings(), builder.parts(), PlaceBuilderFixtures.PLACE_HAZE,
			BLEND, SIDE, EDGE).colour(mesh, triangles)
	var rooms: Array[RoomInfo] = builder.rooms()
	for r: int in rooms.size():
		rooms[r].layer = LAYERS[r]
	var lists: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, CELL_SIZE)
	assert_eq(lists.keys(), [CELL], "the fixture lies in one cell")
	return {"mesh": mesh, "triangles": triangles, "rooms": rooms, "list": lists.get(CELL, PackedInt32Array()),
			"normals": PlaceCellWriter.corner_normals(mesh, triangles, null)}


func _writer(made: Dictionary, flags: int = PlaceCellWriter.PACK_FLAGS) -> PlaceCellWriter:
	return PlaceCellWriter.new(made["mesh"], made["triangles"], made["rooms"], made["normals"],
			PlaceMaterialsStore.new(), flags)


## The cell's triangles of `room` and `shader`, not of a part, in the cell's order.
func _group(made: Dictionary, room: int, shader: StringName) -> PackedInt32Array:
	var mesh: BakeMesh = made["mesh"]
	var triangles: Array[BuilderTriangle] = made["triangles"]
	var out: PackedInt32Array = PackedInt32Array()
	for t: int in made["list"]:
		var source: BuilderTriangle = triangles[mesh.sources[t]]
		if source.room == room and source.shader == shader and source.part < 0:
			out.append(t)
	return out


func _near(got: Color, want: Color, slack: float, message: String) -> void:
	var off: float = maxf(maxf(absf(got.r - want.r), absf(got.g - want.g)), maxf(absf(got.b - want.b), absf(got.a - want.a)))
	assert_true(off <= slack, "%s: %s against %s" % [message, got, want])


func _same_rgb(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 1e-4 and absf(a.g - b.g) < 1e-4 and absf(a.b - b.b) < 1e-4


func _all(node: Node) -> Array[Node]:
	var out: Array[Node] = [node]
	for child: Node in node.get_children():
		out.append_array(_all(child))
	return out
