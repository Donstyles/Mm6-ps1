## Place pipeline story 037 (lead rulings 1 to 7): a place picks its haze and sky with the layout
## root's `haze_preset`. On the baked `terrain_proving` (`brown_fog`): the manifest's haze figures
## are the preset's and the place's haze colour its `near_colour`; the sky is one dome on the plain
## sky shader with the preset's picture and `horizon_soft`, casting nothing, with no collision, no
## visibility range, in no cell, about every cell and inside the rigs' camera far. Through the
## `build` step on fixtures: a layout with no knob keeps the stand-in haze and no preset, an unknown
## preset fails naming it and the known ones, `--haze-preset` wins over the layout, and a sky whose
## horizon stands more than `sky_haze_gap_max` from the haze's far colour warns. The shipped presets
## do not warn and each sky picture meets its preset's colours.
##
## The bake runs once a run, to its own `user://` folder (a second engine process).
extends "res://tests/support/test_case.gd"

const PLACE: String = "terrain_proving"
const LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const PRESET: String = "brown_fog"
const ROOT: String = "user://place_sky_haze"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "600"
const SHIPPED: PackedStringArray = ["brown_fog", "clear_green", "lilac_valley", "night_blue", "overcast_grey"]
const GAP_FIXTURE: String = "res://tests/support/fixtures/place_haze_presets_gap.json"
const SKY_SHADER: String = "res://src/render/shaders/spatial_env_sky.gdshader"
const SKY_SIZE: Vector2i = Vector2i(256, 128)
## The camera far of the shot rigs (`kit_trees_shot.gd`), which draw the dome as it is saved.
const RIG_FAR: float = 1000.0
## How far a sky picture's top row may stand from the preset's zenith colour and its left edge from
## its right, in steps of 255 (rounding, and one column of soft cloud).
const ZENITH_STEPS: float = 1.5
const WRAP_STEPS: float = 6.0
const EXACT: float = 0.000001


func test_the_baked_manifest_carries_the_presets_figures_and_near_colour() -> void:
	# Arrange
	var preset: PlaceHazePresets.Preset = _shipped(PRESET)
	var manifest: PlaceManifest = _manifest()
	if preset == null or manifest == null:
		return
	# Assert
	assert_eq(_layout_preset(LAYOUT), PRESET, "the committed layout names the preset")
	assert_not_null(manifest.haze)
	assert_almost_eq(manifest.haze.reach, preset.figures.reach, EXACT, "reach")
	assert_almost_eq(manifest.haze.curve, preset.figures.curve, EXACT, "curve")
	assert_almost_eq(manifest.haze.most, preset.figures.most, EXACT, "most")
	assert_eq(manifest.haze.tone_span, preset.figures.tone_span, "tone span")
	assert_eq(manifest.haze.near_colour, preset.figures.near_colour, "near colour")
	assert_eq(manifest.haze.far_colour, preset.figures.far_colour, "far colour")
	assert_eq(manifest.haze_colour, preset.figures.near_colour, "the place's haze colour is the preset's near colour")
	var report: String = FileAccess.get_file_as_string(_bake() + "/report.txt")
	assert_true(report.contains("haze preset: %s;" % PRESET), "the report names the preset")
	assert_false(report.contains("the haze must meet the sky"), "the shipped preset does not warn")


func test_the_sky_is_one_plain_dome_that_casts_nothing_and_is_in_no_cell() -> void:
	# Arrange
	var preset: PlaceHazePresets.Preset = _shipped(PRESET)
	var manifest: PlaceManifest = _manifest()
	if preset == null or manifest == null:
		return
	assert_eq(manifest.sky_path, _bake() + "/" + PlaceKitSky.FILE_NAME, "the manifest names the sky beside the cells")
	var scene: PackedScene = ResourceLoader.load(manifest.sky_path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	assert_not_null(scene, "the sky scene loads")
	if scene == null:
		return
	# Act
	var node: Node = scene.instantiate()
	var sky: MeshInstance3D = node as MeshInstance3D
	# Assert: one mesh, nothing under it, no collision.
	assert_not_null(sky, "the sky is a mesh")
	if sky == null:
		node.free()
		return
	assert_eq(sky.name, PlaceKitSky.NODE_NAME)
	assert_eq(sky.get_child_count(), 0, "nothing under the dome: no collision, no light")
	# Plain: the unshaded sky shader with the preset's picture and softness.
	var material: ShaderMaterial = sky.material_override as ShaderMaterial
	assert_not_null(material, "the dome has a shader material")
	if material != null:
		assert_eq(material.shader.resource_path, SKY_SHADER, "the plain sky shader")
		assert_true(material.shader.code.contains("render_mode unshaded"), "the sky shader is unshaded: nothing lights it")
		var picture: Texture2D = material.get_shader_parameter(PlaceKitSky.TEXTURE_PARAMETER) as Texture2D
		assert_not_null(picture, "the dome has a sky picture")
		if picture != null:
			assert_eq(picture.resource_path, preset.sky_texture_path(), "the preset's sky picture")
		assert_almost_eq(float(material.get_shader_parameter(PlaceKitSky.SOFT_PARAMETER)), preset.horizon_soft, EXACT,
				"the preset's horizon_soft")
	assert_eq(sky.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "the dome casts no shadow")
	# Not hidden by distance: no visibility range, about every cell, inside the rigs' far.
	assert_true(sky.visible, "the dome is shown")
	assert_eq(sky.visibility_range_begin, 0.0, "no visibility range begins")
	assert_eq(sky.visibility_range_end, 0.0, "no visibility range ends")
	# The ball's height is pole to pole, exactly twice its radius (its width is a little under, by its segments).
	var radius: float = 0.5 * sky.mesh.get_aabb().size.y
	var farthest: float = 0.0
	for cell: PlaceCell in manifest.cells:
		for corner: int in 8:
			farthest = maxf(farthest, cell.bounds.get_endpoint(corner).distance_to(sky.position))
	assert_true(farthest < radius, "every cell is inside the dome: the farthest corner %s m, the radius %s m" % [farthest, radius])
	assert_almost_eq(radius, PlaceKitSky.radius_of(PlaceKitSky.bounds_of(manifest.cells), _knobs().sky_dome_margin), 0.001,
			"the dome reaches sky_dome_margin past the bounds' far corner")
	assert_true(farthest + radius < RIG_FAR, "a rig's camera far %s m reaches the dome from anywhere in the place (%s m)"
			% [RIG_FAR, farthest + radius])
	assert_eq(_faces_inward(sky.mesh), _faces_inward(FarPicture.dome_mesh()), "wound toward the eye inside, as the far picture's dome")
	# In no cell and no room: the cells hold no mesh on the sky shader, and the sky is no cell's scene.
	for cell: PlaceCell in manifest.cells:
		assert_ne(cell.scene_path, manifest.sky_path, "the sky is not cell %s's scene" % cell.cell_id)
		var cell_scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if cell_scene == null:
			continue
		var cell_root: Node = cell_scene.instantiate()
		assert_eq(_sky_meshes(cell_root), 0, "cell %s holds no sky mesh" % cell.cell_id)
		cell_root.free()
	sky.free()


func test_a_layout_with_no_knob_keeps_the_stand_in_haze_and_has_no_sky() -> void:
	# Arrange
	var context: BakeContext = _context(PlaceHazePresets.FILE)
	var layout: PlaceLayout = _layout("")
	# Act
	var went: bool = PlaceBakeSteps.Shared.take_haze_preset(context, layout)
	var manifest: PlaceManifest = PlaceManifestWriter.manifest_of(context)
	# Assert
	assert_true(went, "the build goes on")
	assert_null(context.haze_preset, "no preset")
	assert_eq(context.place_haze(PlaceManifestWriter.PLACE_HAZE), PlaceManifestWriter.PLACE_HAZE, "the place's haze colour as before")
	assert_eq(manifest.haze.near_colour, PlaceManifestWriter.STAND_IN_HAZE_NEAR)
	assert_eq(manifest.haze.far_colour, PlaceManifestWriter.STAND_IN_HAZE_FAR)
	assert_almost_eq(manifest.haze.reach, PlaceManifestWriter.STAND_IN_HAZE_REACH, EXACT)
	assert_eq(manifest.haze_colour, PlaceManifestWriter.PLACE_HAZE)
	assert_eq(manifest.sky_path, "", "no sky")
	assert_eq(context.report.lines.size(), 0, "the report says nothing of a preset")


func test_the_layouts_preset_fills_the_manifest_and_the_option_wins_over_it() -> void:
	# Arrange
	var context: BakeContext = _context(PlaceHazePresets.FILE)
	var by_option: BakeContext = _context(PlaceHazePresets.FILE)
	by_option.haze_preset_override = "night_blue"
	# Act
	var went: bool = PlaceBakeSteps.Shared.take_haze_preset(context, _layout("lilac_valley"))
	var option_went: bool = PlaceBakeSteps.Shared.take_haze_preset(by_option, _layout("lilac_valley"))
	var manifest: PlaceManifest = PlaceManifestWriter.manifest_of(context)
	# Assert
	var lilac: PlaceHazePresets.Preset = _shipped("lilac_valley")
	assert_true(went and option_went, "both builds go on")
	assert_not_null(context.haze_preset)
	if context.haze_preset == null or by_option.haze_preset == null or lilac == null:
		fail("a preset was not taken")
		return
	assert_eq(context.haze_preset.name, "lilac_valley", "the layout's preset")
	assert_eq(by_option.haze_preset.name, "night_blue", "--haze-preset wins over the layout's")
	assert_eq(manifest.haze.far_colour, lilac.figures.far_colour, "the manifest's far colour is the preset's")
	assert_almost_eq(manifest.haze.reach, lilac.figures.reach, EXACT)
	assert_eq(manifest.haze_colour, lilac.figures.near_colour, "the place's haze colour is the preset's near colour")
	assert_eq(context.place_haze(PlaceManifestWriter.PLACE_HAZE), lilac.figures.near_colour, "the builder's and the haze bake's colour")
	assert_eq(context.report.warnings.size(), 0, "a shipped preset does not warn: %s" % ", ".join(context.report.warnings))


func test_an_unknown_preset_fails_the_build_naming_it_and_the_known_ones() -> void:
	# Arrange
	var context: BakeContext = _context(PlaceHazePresets.FILE)
	# Act
	var went: bool = PlaceBakeSteps.Shared.take_haze_preset(context, _layout("pea_soup"))
	# Assert
	assert_false(went, "the build stops")
	assert_true(context.report.failed(), "the bake fails")
	assert_eq(context.report.errors.size(), 1, "one line: %s" % ", ".join(context.report.errors))
	if context.report.errors.size() == 1:
		var line: String = context.report.errors[0]
		assert_true(line.contains("'pea_soup'"), "the line names the preset: %s" % line)
		assert_true(line.contains(", ".join(SHIPPED)), "the line lists the known presets: %s" % line)


func test_the_bake_warns_when_the_sky_does_not_meet_the_haze() -> void:
	# Arrange: the fixture's presets stand 12 and 13 steps of 255 apart in one channel.
	var met: BakeContext = _context(GAP_FIXTURE)
	var apart: BakeContext = _context(GAP_FIXTURE)
	assert_eq(met.bake_knobs.sky_haze_gap_max, 12, "the shipped knob")
	# Act
	PlaceBakeSteps.Shared.take_haze_preset(met, _layout("gap_of_12"))
	PlaceBakeSteps.Shared.take_haze_preset(apart, _layout("gap_of_13"))
	# Assert
	assert_eq(met.report.warnings.size(), 0, "a gap of 12 does not warn: %s" % ", ".join(met.report.warnings))
	assert_false(apart.report.failed(), "a gap is a warning, not a failure")
	assert_eq(apart.report.warnings.size(), 1, "a gap of 13 warns once")
	if apart.report.warnings.size() == 1:
		assert_true(apart.report.warnings[0].contains("'gap_of_13'") and apart.report.warnings[0].contains("the haze must meet the sky"),
				"the warning names the preset and the rule: %s" % apart.report.warnings[0])


func test_the_shipped_presets_do_not_warn_and_each_sky_picture_meets_its_colours() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped file reads: %s" % ", ".join(problems))
	if presets == null:
		return
	var gap_max: int = _knobs().sky_haze_gap_max
	# Assert
	assert_eq(presets.names(), SHIPPED, "the five presets")
	for preset_name: String in presets.names():
		var preset: PlaceHazePresets.Preset = presets.preset(preset_name, problems)
		assert_eq(preset.sky_haze_warning(gap_max), "", "%s does not warn" % preset_name)
		assert_true(ResourceLoader.exists(preset.sky_texture_path(), "Texture2D"), "%s's sky picture is imported" % preset_name)
		var image: Image = Image.load_from_file(ProjectSettings.globalize_path(preset.sky_texture_path()))
		assert_not_null(image, "%s's sky picture reads" % preset_name)
		if image == null:
			continue
		assert_eq(image.get_size(), SKY_SIZE, "%s's sky picture is 256 by 128" % preset_name)
		var horizon: Color = _row_mean(image, image.get_height() - 1)
		var zenith: Color = _row_mean(image, 0)
		assert_le(_steps(horizon, preset.figures.far_colour), float(gap_max),
				"%s's painted horizon row meets the haze's far colour" % preset_name)
		assert_le(_steps(zenith, preset.sky_zenith), ZENITH_STEPS, "%s's top row is the zenith colour" % preset_name)
		var wrap: float = 0.0
		for y: int in image.get_height():
			wrap = maxf(wrap, _steps(image.get_pixel(0, y), image.get_pixel(image.get_width() - 1, y)))
		assert_le(wrap, WRAP_STEPS, "%s's left edge meets its right" % preset_name)


func _steps(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b))) * PlaceHazePresets.CHANNEL_STEPS


func _row_mean(image: Image, y: int) -> Color:
	var sum: Vector3 = Vector3.ZERO
	for x: int in image.get_width():
		var pixel: Color = image.get_pixel(x, y)
		sum += Vector3(pixel.r, pixel.g, pixel.b)
	sum /= float(image.get_width())
	return Color(sum.x, sum.y, sum.z, 1.0)


# 1 when the mesh's first face with any area has its winding normal toward the mesh's middle, else -1.
func _faces_inward(mesh: Mesh) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for i: int in range(0, indices.size() - 2, 3):
		var a: Vector3 = points[indices[i]]
		var normal: Vector3 = (points[indices[i + 1]] - a).cross(points[indices[i + 2]] - a)
		if normal.length() > EXACT:
			return 1 if normal.dot((a + points[indices[i + 1]] + points[indices[i + 2]]) / 3.0) < 0.0 else -1
	return 0


func _sky_meshes(node: Node) -> int:
	var count: int = 0
	var mesh: MeshInstance3D = node as MeshInstance3D
	if mesh != null and mesh.mesh != null:
		var materials: Array[Material] = [mesh.material_override]
		for surface: int in mesh.mesh.get_surface_count():
			materials.append(mesh.mesh.surface_get_material(surface))
		for material: Material in materials:
			var shaded: ShaderMaterial = material as ShaderMaterial
			if shaded != null and shaded.shader != null and shaded.shader.resource_path == SKY_SHADER:
				count += 1
	for child: Node in node.get_children():
		count += _sky_meshes(child)
	return count


func _knobs() -> PlaceBakeKnobs:
	return PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, PackedStringArray())


func _context(presets_path: String) -> BakeContext:
	var context: BakeContext = BakeContext.new()
	context.bake_knobs = _knobs()
	context.haze_presets_path = presets_path
	return context


# A layout of a bare root, its `haze_preset` metadata `preset` (none when empty).
func _layout(preset: String) -> PlaceLayout:
	var root: Node3D = (load(PlaceLayout.ROOT_SCRIPT_PATH) as GDScript).new() as Node3D
	if not preset.is_empty():
		root.set_meta(PlaceHazePresets.KNOB, preset)
	var layout: PlaceLayout = PlaceLayout.from_root(root, "a test's root")
	root.free()
	return layout


func _layout_preset(path: String) -> String:
	return str(PlaceLayout.read(path).root_meta().get(PlaceHazePresets.KNOB, ""))


func _shipped(preset_name: String) -> PlaceHazePresets.Preset:
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	var preset: PlaceHazePresets.Preset = presets.preset(preset_name, problems) if presets != null else null
	if preset == null:
		fail("the shipped presets do not read: %s" % ", ".join(problems))
	return preset


func _manifest() -> PlaceManifest:
	var dir: String = _bake()
	if dir.is_empty():
		return null
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if manifest == null:
		fail("no manifest in %s" % dir)
	return manifest


# Bakes the place once a run (a second engine process) and returns its folder, "" when it failed.
func _bake() -> String:
	var dir: String = ProjectSettings.globalize_path(ROOT + "/" + PLACE)
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", dir]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
