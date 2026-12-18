## Place pipeline story 033, lead ruling 4 (and story 032's ruling 6, whose stand moved here): the
## test-only place `wood_proving` grows story 032's stand, thinned from nine to six by story 033
## ruling 9 (two of each size, a broadleaf and a birch) and story 033's firs, pines, bare trees and far forms, so the bake's `plants` and
## `overdraw` steps run on real plants. The wood builds clean and in budget with every base on the
## field's ground, the place's bake passes with both steps reporting it, and `terrain_proving`,
## which the stand left, has no plant.
##
## The bake runs once a run, to its own `user://` folder (a second engine process), and its report
## is read.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/wood_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/wood_proving/place.gd"
const PLACE: String = "wood_proving"
const ROOT: String = "user://wood_proving_bake"
## The place the stand left: its layout and script.
const LEFT_LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const LEFT_SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
## The wood: its plants by budget kind, as the layout plants them. Story 032's stand first.
const STAND: Dictionary[StringName, StringName] = {&"great_oak": &"broadleaf.large",
		&"tall_birch": &"birch.large", &"mid_oak": &"broadleaf.medium", &"mid_birch": &"birch.medium",
		&"young_oak": &"broadleaf.small", &"young_birch": &"birch.small",
		&"fir_a": &"fir.medium", &"fir_b": &"fir.large", &"fir_d": &"fir.small",
		&"pine_a": &"pine.large", &"pine_b": &"pine.large", &"pine_c": &"pine.medium",
		&"thorn_a": &"bare.depth5", &"thorn_b": &"bare.depth5", &"crest_thorn": &"bare.depth5", &"stag": &"bare.depth4",
		&"far_fir_a": &"fir.far", &"far_fir_b": &"fir.far", &"far_fir_c": &"fir.far", &"far_pine_a": &"pine.far",
		&"far_pine_b": &"pine.far", &"far_bare_a": &"bare.far", &"far_bare_b": &"bare.far"}
## Story 032's stand was three of each size; story 033 ruling 9 thinned the ring to two of each
## (a broadleaf and a birch) for the bake's time, and to one fir of each size.
const OF_EACH_SIZE: int = 2
## The kinds story 032's sizes are counted among, the size a far form is budgeted as, and the kind
## that carries no card.
const STAND_KINDS: Array[String] = ["broadleaf", "birch"]
const FAR: StringName = &"far"
const BARE: String = "bare."
const FAR_CARDS: int = 2
## The only warnings the place's bake may print, each with its reason (story 032 ruling 16).
const LISTED_WARNINGS: Array[String] = [
	# The ground in full shade under a tree is under the never-black floor: a level-design warning,
	# as gate court's is (story 081) and as `terrain_proving`'s was with the stand.
	"floor under cover: room outside:",
	# The place has no benchmark route (ADR-0013).
	"map: no benchmark route for 'wood_proving'",
	# The cold bake's time against its cap: it depends on the machine, so no test may assert it; the
	# wood's cost is reported in story 033's notes.
	"cold-bake budget:",
]
## The bake's cell side, as `place_bake_knobs.json` ships it, and the base's fit to the ground, metres.
const CELL: float = 64.0
## The place is one cell (story 033 ruling 8): nothing it builds crosses the cell's border.
const CELLS: int = 1
const BASE_FIT: float = 0.05
## The path's ground kind, and the tile the builder's `terrain` gives each ground kind of the wood
## from `place_ground_look.json` (story 033 ruling 12, closed by story 029 ruling 3).
const PATH_GROUND: StringName = &"dirt_road"
const GROUND_TILES: Dictionary[StringName, String] = {
	&"dirt_road": "res://assets/art/world/tiles/ground_dirt_road.png",
	&"grass": "res://assets/art/world/tiles/ground_grass.png",
	&"rock": "res://assets/art/world/tiles/ground_rock.png",
}
## Story 029 ruling 14: the blended ground of the baked cell `BLEND_CELL`. Each group of kinds the
## wood's ground is drawn with, in the look table's order (base, first overlay, second overlay),
## the metres one repeat of each kind's tile covers (`place_ground_look.json`), and the blend
## shader with its three tile parameters and its own sizes for a tile a group does not set.
const BLEND_CELL: String = "0_0"
const BLEND_GROUPS: Array[Array] = [["grass"], ["grass", "dirt_road"], ["rock", "grass"],
		["rock", "grass", "dirt_road"]]
const GROUND_METRES: Dictionary[StringName, float] = {&"dirt_road": 2.0, &"grass": 2.5, &"rock": 3.0}
const BLEND_SHADER_FILE: String = "res://src/render/shaders/spatial_env_blend.gdshader"
const BLEND_TEXTURES: Array[StringName] = [&"base_tex", &"over_tex", &"second_tex"]
const BLEND_OWN_METRES: Vector3 = Vector3(3.0, 2.0, 3.0)
## A share over this is seen, and a `UV2` may stand this far outside 0 to 1.
const SHARE_SEEN: float = 0.1
const SHARE_SLACK: float = 1e-4
## The two faults the wood's first bakes found (story 033 rulings 13 and 14), each a tree alone on
## the wood's ground under a place seed: the small fir whose root crossed open air with every corner
## buried, under the three names that drew such a root, and the great oak at its old place on the
## 26 m ring, whose branch's flat start cap inside the trunk sat at the bury test's tie.
const ROOT_FAULT_SEED: int = 2424
const ROOT_FAULT_NAMES: Array[StringName] = [&"fir_d", &"fir_small", &"little_fir"]
const ROOT_FAULT_AT: Vector2 = Vector2(26.0, 37.5)
const ROOT_FAULT_PARAMS: Dictionary = {"height": 6.0, "spread": 3.0, "tiers": 5}
## A third root case, found when the ring first stood half on the trunk's surface: the bare tree
## `thorn_a`, whose root's inner side joined two ring corners inside the trunk to a knee corner under
## the ground across the open crook between them. The ring stands wholly clear of the trunk.
const CROOK_FAULT_SEED: int = 3333
const CROOK_FAULT_NAME: StringName = &"thorn_a"
const CROOK_FAULT_AT: Vector2 = Vector2(47.5, 38.5)
const CROOK_FAULT_PARAMS: Dictionary = {"height": 9.0, "spread": 9.0, "depth": 5, "thorns": 12}
const CAP_FAULT_SEED: int = 3333
const CAP_FAULT_NAME: StringName = &"great_oak"
const CAP_FAULT_AT: Vector2 = Vector2(25.93, 6.72)
const CAP_FAULT_PARAMS: Dictionary = {"height": 17.0, "spread": 12.0, "density": 0.8}


func test_the_wood_builds_every_plant_the_layout_names_in_budget_with_every_trunk_foot_under_the_ground() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	place.call(&"build", builder, layout)
	var field: PlaceHeightField = place.get(&"field") as PlaceHeightField
	var names: Array[StringName] = builder.plant_names()
	var kinds: Array[StringName] = builder.plant_kinds()
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), names, kinds, budgets, CELL)
	# Assert
	assert_eq(problems, PackedStringArray())
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	assert_eq(lines, PackedStringArray(), "every tree and cell is in budget")
	assert_eq(names.size(), STAND.size(), "the stand's trees: %s" % [names])
	var path_triangles: int = 0
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == &"terrain":
			assert_eq(t.tile, GROUND_TILES.get(t.ground_kind, "no tile listed"), "each ground kind is drawn with its own tile (at %s, %s)" % [t.a, t.ground_kind])
			path_triangles += 1 if t.ground_kind == PATH_GROUND else 0
	assert_true(path_triangles > 0, "the path has ground of its own kind: %d triangles" % path_triangles)
	for t: BuilderTriangle in builder.triangles():
		for p: Vector3 in [t.a, t.b, t.c]:
			if p.x < 0.0 or p.x > CELL or p.z < 0.0 or p.z > CELL:
				fail("%s's %s reaches %s, outside the one cell of %s m" % [names[t.plant] if t.plant >= 0 else &"the ground", t.call_name, p, CELL])
				return
	var sizes: Dictionary[StringName, int] = {}
	for i: int in names.size():
		assert_eq(kinds[i], STAND.get(names[i], &""), "%s is the kind and size the layout plants" % names[i])
		if STAND_KINDS.has(String(kinds[i]).get_slice(".", 0)):
			sizes[PlaceKitBudgets.size_of(kinds[i])] = sizes.get(PlaceKitBudgets.size_of(kinds[i]), 0) + 1
	for size: StringName in [&"small", &"medium", &"large"]:
		assert_eq(sizes.get(size, 0), OF_EACH_SIZE, "story 032's trees of size %s" % size)
	for row: PlaceLayout.MarkRow in layout.marks():
		var plant: int = names.find(row.name)
		if plant < 0:
			continue
		# The trunk is the plant's first tube: its lowest corners lie under the field, no gap.
		var at: Vector3 = row.transform.origin
		var ground: float = field.height(at.x, at.z)
		var trunk_call: int = -1
		var lowest: Vector3 = Vector3(0.0, INF, 0.0)
		var solid: int = 0
		var cards: int = 0
		var is_far: bool = PlaceKitBudgets.size_of(kinds[plant]) == FAR
		for t: BuilderTriangle in builder.triangles():
			if t.plant != plant:
				continue
			if t.call_name == &"card":
				cards += 1
				assert_false(t.solid, "%s: a card collides with nothing" % row.name)
			if t.call_name != &"tube_path":
				continue
			if trunk_call < 0:
				trunk_call = t.call_number
			if t.call_number == trunk_call:
				solid += 1 if t.solid else 0
				for p: Vector3 in [t.a, t.b, t.c]:
					if p.y < lowest.y:
						lowest = p
		if is_far:
			assert_eq(cards, FAR_CARDS * 2, "%s, a far form, is two cards" % row.name)
			assert_eq(trunk_call, -1, "%s, a far form, has no trunk" % row.name)
			continue
		assert_true(solid > 0, "%s has a trunk that collides" % row.name)
		assert_eq(cards > 0, not String(kinds[plant]).begins_with(BARE), "%s has cards unless it is a bare tree: %d" % [row.name, cards])
		assert_true(lowest.y < field.height(lowest.x, lowest.z) - BASE_FIT, "%s: its trunk's foot at %s is under the ground (%.3f)"
				% [row.name, lowest, field.height(lowest.x, lowest.z)])
		assert_true(lowest.y > ground - 2.0, "%s: its trunk starts near its own ground (%.3f), at %.3f" % [row.name, ground, lowest.y])


func test_the_places_bake_passes_with_the_plants_and_overdraw_steps_reporting_the_wood() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var plants: String = ""
	var overdraw: String = ""
	for line: String in report.split("\n"):
		if line.contains("plants: "):
			plants = line
		if line.contains("overdraw: "):
			overdraw = line
	# Assert
	var warnings: int = 0
	for line: String in report.split("\n"):
		if not line.begins_with("Warning: "):
			continue
		warnings += 1
		var listed: bool = false
		for head: String in LISTED_WARNINGS:
			listed = listed or line.begins_with("Warning: " + head)
		assert_true(listed, "a warning the list names with its reason: %s" % line)
	assert_true(warnings > 0, "the report's warnings were read: %d" % warnings)
	assert_true(plants.contains("plants: %d;" % STAND.size()), "the plants step counts the stand: '%s'" % plants)
	assert_true(report.contains("Line: cells: %d cells;" % CELLS), "the place bakes to %d cell: the cut step's line and the cells step's are in\n%s"
			% [CELLS, "\n".join(Array(report.split("\n")).filter(func(line: String) -> bool: return line.contains(" cells")))])
	assert_false(report.contains("plants: none"), "the plants step no longer finds nothing")
	var deepest: RegEx = RegEx.create_from_string("overdraw: (\\d+) cards from (\\d+) eyes .*deepest ray (\\d+) ")
	var found: RegExMatch = deepest.search(overdraw)
	if not assert_not_null(found, "the overdraw step reports its deepest ray: '%s'" % overdraw):
		return
	assert_true(int(found.get_string(1)) > 0 and int(found.get_string(2)) > 0, "it cast at cards from eyes: '%s'" % overdraw)
	assert_le(int(found.get_string(3)), budgets.overdraw_depth_max(), "the deepest ray: '%s'" % overdraw)


func test_the_baked_cell_carries_each_ground_groups_shares_in_uv2_and_its_blend_material_the_groups_tiles_and_sizes() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	# Act
	var scene: PackedScene = load("%s/%s/cell.scn" % [dir, BLEND_CELL]) as PackedScene
	if not assert_not_null(scene, "cell %s of the baked wood loads" % BLEND_CELL):
		return
	var root: Node = scene.instantiate()
	var found: Dictionary[String, MeshInstance3D] = {}
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if node.has_meta(&"blend"):
			found["+".join(node.get_meta(&"blend") as PackedStringArray)] = node as MeshInstance3D
	# Assert
	var wanted: Array[String] = []
	for group: Array in BLEND_GROUPS:
		wanted.append("+".join(PackedStringArray(group)))
	var got: Array[String] = []
	got.assign(found.keys())
	wanted.sort()
	got.sort()
	assert_eq(got, wanted, "the cell's blended ground is drawn in these groups of kinds")
	for group: Array in BLEND_GROUPS:
		var kinds: PackedStringArray = PackedStringArray(group)
		var key: String = "+".join(kinds)
		if not found.has(key):
			continue
		var mesh: Mesh = found[key].mesh
		var material: ShaderMaterial = mesh.surface_get_material(0) as ShaderMaterial
		if not assert_not_null(material, "%s has a shader material" % key):
			continue
		assert_eq(material.shader.resource_path, BLEND_SHADER_FILE, "%s is drawn with the blend shader" % key)
		var metres: Vector3 = material.get_shader_parameter(&"tile_metres")
		for n: int in BLEND_TEXTURES.size():
			var texture: Texture2D = material.get_shader_parameter(BLEND_TEXTURES[n]) as Texture2D
			if n < kinds.size():
				assert_eq(texture.resource_path if texture != null else "", GROUND_TILES[StringName(kinds[n])],
						"%s: %s is %s's tile" % [key, BLEND_TEXTURES[n], kinds[n]])
				assert_almost_eq(metres[n], GROUND_METRES[StringName(kinds[n])], SHARE_SLACK,
						"%s: tile_metres[%d] is %s's tile size" % [key, n, kinds[n]])
			else:
				assert_null(texture, "%s: %s is not set" % [key, BLEND_TEXTURES[n]])
				assert_almost_eq(metres[n], BLEND_OWN_METRES[n], SHARE_SLACK, "%s: tile_metres[%d] is the shader's own" % [key, n])
		var uv2: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		assert_true(uv2.size() >= 3, "%s carries UV2 at its %d corners" % [key, uv2.size()])
		var most: Vector3 = Vector3.ZERO
		var between: int = 0
		for at: Vector2 in uv2:
			if at.x < -SHARE_SLACK or at.y < -SHARE_SLACK or at.x > 1.0 + SHARE_SLACK or at.y > 1.0 + SHARE_SLACK:
				fail("%s: a UV2 of %s is outside 0 to 1" % [key, at])
				break
			var shares: Vector3 = PlaceGroundBlend.shares_of(at)
			most = most.max(shares)
			if shares.x > SHARE_SLACK and shares.x < 1.0 - SHARE_SLACK:
				between += 1
		for n: int in BLEND_TEXTURES.size():
			if n < kinds.size():
				assert_true(most[n] > SHARE_SEEN, "%s: %s has a share somewhere in the group" % [key, kinds[n]])
			else:
				assert_almost_eq(most[n], 0.0, SHARE_SLACK, "%s: no corner gives a share to tile %d, which the group has not" % [key, n])
		if kinds.size() == 1:
			assert_eq(between, 0, "%s: every corner is all %s" % [key, kinds[0]])
		else:
			assert_true(between > 0, "%s: corners between all and none carry the fall" % key)
		if kinds.size() == 2:
			assert_almost_eq(most.x, 1.0, SHARE_SLACK, "%s: the fall reaches all %s" % [key, kinds[0]])
			assert_almost_eq(most.y, 1.0, SHARE_SLACK, "%s: the fall reaches all %s" % [key, kinds[1]])
	root.free()


func test_a_small_firs_root_that_crosses_open_air_has_open_corners_and_no_face_is_left_unfilled() -> void:
	for plant_name: StringName in ROOT_FAULT_NAMES:
		# Arrange, Act
		var lines: PackedStringArray = _lone_tree_faults(ROOT_FAULT_SEED, &"fir", plant_name, ROOT_FAULT_AT, ROOT_FAULT_PARAMS)
		# Assert
		assert_eq(lines, PackedStringArray(), "the small fir '%s' with place seed %d lights every seen face" % [plant_name, ROOT_FAULT_SEED])


func test_a_bare_trees_root_ring_stands_clear_of_its_trunk_and_no_face_across_the_crook_is_left_unfilled() -> void:
	# Arrange, Act
	var lines: PackedStringArray = _lone_tree_faults(CROOK_FAULT_SEED, &"bare", CROOK_FAULT_NAME, CROOK_FAULT_AT, CROOK_FAULT_PARAMS)
	# Assert
	assert_eq(lines, PackedStringArray(), "the bare tree '%s' with place seed %d lights every seen face" % [CROOK_FAULT_NAME, CROOK_FAULT_SEED])


func test_the_great_oaks_branch_start_inside_its_trunk_is_no_unfilled_face_at_its_old_place() -> void:
	# Arrange, Act
	var lines: PackedStringArray = _lone_tree_faults(CAP_FAULT_SEED, &"broadleaf", CAP_FAULT_NAME, CAP_FAULT_AT, CAP_FAULT_PARAMS)
	# Assert
	assert_eq(lines, PackedStringArray(), "the great oak with place seed %d at %s lights every seen face" % [CAP_FAULT_SEED, CAP_FAULT_AT])


func test_terrain_proving_which_the_stand_left_has_no_plant() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LEFT_LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(LEFT_SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "terrain_proving builds clean")
	assert_true(builder.triangles().size() > 0)
	assert_eq(builder.plant_names(), [] as Array[StringName], "terrain_proving is back to its baseline: no plant")
	for row: PlaceLayout.MarkRow in layout.marks():
		assert_false(row.meta.has("plant"), "mark %s plants nothing" % row.name)


# The light step's unfilled faces for one tree alone on the wood's ground: the wood's layout read
# for its ground, a builder of `place_seed`, the ground laid as the place lays it and plant
# `plant_name` of `kind` at `at` with `params`, welded and lit. A line a fault; a build problem is
# a line too.
func _lone_tree_faults(place_seed: int, kind: StringName, plant_name: StringName, at: Vector2, params: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(place_seed, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(),
			PlaceBuilderFixtures.knobs())
	var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var light_knobs: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	if not problems.is_empty():
		return problems
	var field: PlaceHeightField = PlaceHeightField.new(PlaceHeightField.shapes_from_layout(layout, terrain, builder.seed_for, problems),
			terrain, 0.0, builder.seed_for)
	builder.room(&"outside", [AABB(Vector3(-2.0, -10.0, -2.0), Vector3(68.0, 50.0, 68.0))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.terrain(&"spatial_env_baked", &"ground", field, Rect2(1.0, 1.0, 62.0, 62.0), budgets, CELL, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	var spec: PlacePlantSpec = PlacePlantSpec.new(kind, plant_name, params)
	spec.ground = field.height
	PlacePlantSpec.plant(builder, Transform3D(Basis.IDENTITY, Vector3(at.x, field.height(at.x, at.y), at.y)), spec)
	if not builder.check().is_empty():
		return builder.check()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(float(layout.knob(&"sun_yaw")),
			float(layout.knob(&"sun_pitch"))), light_knobs)
	light.set_scene(triangles, builder.parts())
	light.bake(mesh, triangles)
	return light.unfilled_faults(mesh, triangles)


# The fixture baked to `ROOT` by a second engine process, once a run; "" (failing) when it failed.
func _bake() -> String:
	var dir: String = ROOT + "/" + PLACE
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", ProjectSettings.globalize_path(dir)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
