## Place pipeline story 030, lead rulings 3, 6 and 8: the test-only place `fall_proving` on real
## bake output. The place builds clean with its fall's foot on deep water; it bakes to one cell;
## and in the baked cell the fall shows (the lesson of story 027's fix): the sheet's mesh and the
## mist's each have their material with its texture, tile size, scroll and render priority, and
## their corners are lit by the bake (never black) and carry their cover. A fall moved off the
## pool fails the place's check by name.
##
## The bake runs once a run, to its own `user://` folder (a second engine process), and its report
## and cell scene are read.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/fall_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/fall_proving/place.gd"
const PLACE: String = "fall_proving"
const ROOT: String = "user://fall_proving_bake"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
const CELLS: int = 1
const CELL: String = "0_0"
const FALL: StringName = &"gorge_fall"
const FALL_SHADER: StringName = &"spatial_env_fall"
const FALL_TILE: String = "res://assets/art/world/tiles/fall.png"
const MIST_TILE: String = "res://assets/art/world/tiles/mist.png"
const DEEP: StringName = &"deep_water"
## The story's own figures: the exact numbers are the point.
const FOOT_WITHIN: float = 0.1
const WADE_DEPTH: float = 0.5
const TRIANGLES_MAX: int = 400
const SCROLL_SPEED: float = 3.0
## The ruling's shape of the place: a cliff about 14 m high, a fall about 4 m wide.
const DROP_RANGE: Vector2 = Vector2(11.0, 16.0)
const WIDTH_RANGE: Vector2 = Vector2(3.5, 4.5)
## A lit corner's vertex colour has a channel over this (a black corner has none), and a mesh that
## shows has a corner whose cover is over `COVER_MIN`.
const LIT_MIN: float = 0.04
const COVER_MIN: float = 0.5
const FIT: float = 1e-3


func test_the_place_builds_clean_with_its_falls_foot_on_deep_water_within_a_tenth_of_a_metre() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the place builds clean")
	assert_true(builder.is_test_only(), "the place is test-only")
	if not assert_eq(builder.falls().size(), 1, "the place has one fall"):
		return
	var plan: PlaceKitWaterfall.Plan = builder.falls()[0]
	var drop: float = (place.get(&"fall_drops") as Dictionary)[FALL]
	assert_eq(plan.fall_name, FALL, "the fall is the layout's")
	assert_true(drop >= DROP_RANGE.x and drop <= DROP_RANGE.y, "the fall drops about 14 m: %s" % drop)
	assert_le(plan.foot_gap, FOOT_WITHIN, "its foot is within 0.1 m of the pool's surface: %s" % plan.foot_gap)
	assert_almost_eq(plan.surface, float(place.get(&"pool_surface")), FIT, "the surface found is the pool's")
	assert_true(plan.pool_depth > WADE_DEPTH, "the water under the foot is deeper than a wade: %s m" % plan.pool_depth)
	var water: BuilderTriangle = PlaceKitWaterfall._water_under(builder.triangles(), plan.foot.x, plan.foot.z)
	if assert_not_null(water, "a water surface lies under the foot"):
		assert_eq(water.ground_kind, DEEP, "and it is deep water")
		assert_true(water.solid, "which collides, as story 027 rules")
	var count: int = 0
	var lo: Vector3 = Vector3(INF, INF, INF)
	var hi: Vector3 = -lo
	for tri: BuilderTriangle in builder.triangles():
		if not tri.is_fall():
			continue
		count += 1
		assert_false(PlaceCollisionBake.collides(tri), "no face of the fall collides")
		if tri.tile == FALL_TILE:
			for p: Vector3 in [tri.a, tri.b, tri.c]:
				lo = lo.min(p)
				hi = hi.max(p)
	assert_true(count > 0 and count <= TRIANGLES_MAX, "the fall is within its %d triangles: %d" % [TRIANGLES_MAX, count])
	assert_le(absf(lo.y - plan.surface), FOOT_WITHIN, "the sheet's lowest corner is at the pool's surface: %s" % lo.y)


func test_a_fall_moved_off_the_pool_fails_the_places_check_naming_the_fall() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	var line: PackedVector3Array = (place.get(&"fall_lines") as Dictionary)[FALL]
	var drop: float = (place.get(&"fall_drops") as Dictionary)[FALL]
	var aside: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in line:
		aside.append(p + Vector3(-12.0, 0.0, 0.0))
	# Act: the same fall 12 m west, where the cliff's foot is dry; and one 0.5 m short of the pool.
	builder.waterfall(&"dry_fall", aside, drop, 4.0)
	builder.waterfall(&"short_fall", line, drop - 0.5, 4.0)
	# Assert
	var dry: bool = false
	var short: bool = false
	for problem: String in builder.check():
		dry = dry or (problem.contains("waterfall 'dry_fall'") and (problem.contains("over no water") or problem.contains("not deep water")))
		short = short or (problem.contains("waterfall 'short_fall'") and problem.contains("off the water's surface"))
	assert_true(dry, "a fall over dry ground is refused by name: %s" % [builder.check()])
	assert_true(short, "a fall 0.5 m short of the surface is refused by name: %s" % [builder.check()])
	assert_eq(builder.falls().size(), 1, "and neither is laid")


func test_the_bake_passes_to_one_cell_and_the_baked_fall_has_its_material_and_lit_corners() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitFallKnobs = PlaceKitFallKnobs.read_file(PlaceKitFallKnobs.FILE, problems)
	# Act
	var dir: String = _bake()
	if dir.is_empty() or not assert_not_null(knobs, "the fall's knobs read: %s" % [problems]):
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var scene: PackedScene = ResourceLoader.load(dir + "/" + CELL + "/cell.scn", "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	# Assert
	assert_true(report.contains("Line: cells: %d cells;" % CELLS), "the place bakes to one cell")
	assert_false(report.contains("Error:"), "the bake's report has no error")
	if not assert_not_null(scene, "cell %s loads" % CELL):
		return
	var cell: Node = scene.instantiate()
	var sheet: MeshInstance3D = null
	var mist: MeshInstance3D = null
	for node: Node in cell.find_children("*", "MeshInstance3D", true, false):
		if node.get_meta(&"shader", &"") != FALL_SHADER:
			continue
		if node.get_meta(&"tile", "") == FALL_TILE:
			sheet = node as MeshInstance3D
		elif node.get_meta(&"tile", "") == MIST_TILE:
			mist = node as MeshInstance3D
	if assert_not_null(sheet, "the cell has the sheet's mesh, drawn by the fall shader with the fall's tile"):
		var material: ShaderMaterial = sheet.mesh.surface_get_material(0) as ShaderMaterial
		if assert_not_null(material, "the sheet has a material"):
			var texture: Texture2D = material.get_shader_parameter(&"fall_tex") as Texture2D
			assert_true(texture != null and texture.resource_path == FALL_TILE, "its texture is the fall's tile, not the shader's white")
			assert_eq(material.get_shader_parameter(&"tile_metres"), knobs.tile_metres(), "its tile size is the knobs'")
			assert_almost_eq(float(material.get_shader_parameter(&"scroll_speed")), SCROLL_SPEED, FIT, "it scrolls at 3 m a second")
			assert_eq(material.render_priority, RenderPriorities.FALL, "it is drawn after water, as a fall")
			assert_true((material.shader.code as String).contains("global uniform float world_time"), "its shader reads world_time")
		_assert_lit(sheet, "the sheet")
	if assert_not_null(mist, "the cell has the mist's mesh, drawn by the fall shader with the mist's tile"):
		var material: ShaderMaterial = mist.mesh.surface_get_material(0) as ShaderMaterial
		if assert_not_null(material, "the mist has a material"):
			var texture: Texture2D = material.get_shader_parameter(&"fall_tex") as Texture2D
			assert_true(texture != null and texture.resource_path == MIST_TILE, "its texture is the mist's tile")
			assert_eq(material.get_shader_parameter(&"tile_metres"), Vector2.ONE, "its tile runs once over the card")
			var scroll: Variant = material.get_shader_parameter(&"scroll_speed")
			assert_true(scroll == null or float(scroll) == 0.0, "it does not scroll: %s" % [scroll])
			assert_eq(material.render_priority, RenderPriorities.MIST, "it is drawn after falls, as mist")
		_assert_lit(mist, "the mist")
	cell.free()


# Every corner of `node`'s mesh is lit (no black corner), and some corner's cover shows.
func _assert_lit(node: MeshInstance3D, what: String) -> void:
	var arrays: Array = node.mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	if not assert_true(colours.size() > 0, "%s has vertex colours" % what):
		return
	var black: int = 0
	var most: float = 0.0
	for colour: Color in colours:
		if maxf(colour.r, maxf(colour.g, colour.b)) < LIT_MIN:
			black += 1
		most = maxf(most, colour.a)
	assert_eq(black, 0, "%s: no corner of %d is black" % [what, colours.size()])
	assert_true(most > COVER_MIN, "%s: its cover shows (the most is %s)" % [what, most])


# Bakes the place once a run; returns its folder, or "" after failing the test.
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
