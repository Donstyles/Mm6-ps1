## Place pipeline story 037, lead rulings 10 and 11: the game draws a place's sky. The fixture court
## is baked in a second engine process to `user://` with `--haze-preset brown_fog` (it then has a
## `sky.scn` and a `sky_path`), read by `PlaceCatalog.load_all` and loaded by `LoadPlaceTask` through
## `ThreadedPlaceFiles` behind a real Loading, with a `RenderBridge` set up over the ledger's render
## view and the harness's `WorldViewport` and wired to `place_loaded` as App wires it. After the
## next `present` the far picture's dome carries the preset's picture and `horizon_soft`, the world
## picture's sky mesh shows the far picture, and the place's own dome is in no tree (one dome, not
## two). Leaving the place, or loading one baked with no preset, brings the dome's defaults back
## and takes the world sky mesh away. A `sky_path` naming no file, or a scene that is not a sky,
## fails the load with its key (the in-memory test place; no bake).
##
## Nothing is written to `assets/baked/`; the `user://` root is removed in `after_each`.
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://place_sky_in_game"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
## The place baked with a preset, and the same sources baked with none.
const SKY_PLACE: StringName = &"court_sky"
const PLAIN_PLACE: StringName = &"court_plain"
const PRESET: String = "brown_fog"
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
const CELL_SIZE: float = 64.0
const BAKE_SECONDS: String = "120"
## A hang guard, never a count.
const FRAME_LIMIT: int = 600
const EXACT: float = 0.000001
const SKY_TEX: StringName = &"sky_tex"
const HORIZON_SOFT: StringName = &"horizon_soft"
## A sky path of the in-memory place.
const MEMORY_SKY: String = "res://test_place/sky.scn"

var _harness: PlaceHarness = null
var _rig: RenderRig = null
var _bridge_set_up: bool = false


func before_each() -> void:
	frame_limit = 4800


func after_each() -> void:
	if _rig != null:
		if _bridge_set_up:
			_rig.bridge.teardown()
		_rig.free_all()
	_rig = null
	_bridge_set_up = false
	if _harness != null:
		_harness.teardown()
	_harness = null
	_remove(ROOT)


func test_a_loaded_place_with_a_sky_is_drawn_by_the_far_picture_and_leaving_clears_it() -> void:
	# Arrange
	var preset: PlaceHazePresets.Preset = _shipped(PRESET)
	if preset == null or not _bake(SKY_PLACE, PRESET):
		return
	var catalog: PlaceCatalog = _catalog()
	var manifest: PlaceManifest = catalog.manifest_of(SKY_PLACE)
	if not assert_not_null(manifest, "the catalog holds the baked place"):
		return
	assert_eq(manifest.sky_path, _dir(SKY_PLACE) + "/sky.scn", "the fixture has a sky")
	_build(manifest, SKY_PLACE, ThreadedPlaceFiles.new(), catalog)
	var far: FarPicture = _rig.bridge.far_picture()
	_rig.bridge.present(_harness.view)
	assert_null(_far_parameter(SKY_TEX), "before any place the dome shows its default")
	assert_false(far.is_world_sky_shown(), "before any place the world picture has no sky mesh")
	# Act
	var done: bool = await _load(SKY_PLACE)
	_rig.bridge.present(_harness.view)
	# Assert
	assert_true(done, "DONE (Exploring): %s" % [_harness.sink.entries])
	assert_eq(_harness.load_task().failure_text_key(), &"", "no failure")
	assert_eq(_harness.load_task().steps_done(), _harness.load_task().steps_total(), "every step done, the sky's too")
	assert_eq(_harness.place_files.open_count(), 0, "every request taken, the sky's too")
	assert_eq(_rig.bridge.recorded_place(), SKY_PLACE, "the bridge heard place_loaded")
	var carried: Texture2D = _far_parameter(SKY_TEX) as Texture2D
	if assert_not_null(carried, "the far picture's dome carries a picture"):
		assert_eq(carried.resource_path, preset.sky_texture_path(), "the preset's painted sky")
	var soft: Variant = _far_parameter(HORIZON_SOFT)
	if soft is float:
		assert_almost_eq(float(soft), preset.horizon_soft, EXACT, "the preset's horizon_soft")
	else:
		fail("the far picture's dome carries no horizon_soft: %s" % [soft])
	assert_true(far.is_world_sky_shown(), "the world picture draws the far picture")
	var world_sky: MeshInstance3D = far.world_sky()
	if assert_not_null(world_sky, "the world sky mesh"):
		assert_eq(world_sky.get_parent(), _harness.viewport, "under WorldViewport")
		assert_true(world_sky.material_override == far.world_sky_material(), "on the far picture's world sky material")
		assert_eq(world_sky.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "it casts nothing")
	# One dome, not two: the place's own dome is in no tree.
	assert_eq(_named(_harness.viewport, PlaceSky.NODE_NAME), 0, "the place's own dome is not added")
	assert_eq(_on_sky_shader(_harness.viewport), 1, "one mesh on the sky shader: the far picture's dome")
	assert_eq(PlaceSky.NODE_NAME, PlaceKitSky.NODE_NAME, "the loader's copy of the dome's name")
	assert_eq(PlaceSky.TEXTURE_PARAMETER, PlaceKitSky.TEXTURE_PARAMETER)
	assert_eq(PlaceSky.SOFT_PARAMETER, PlaceKitSky.SOFT_PARAMETER)
	# Act: leave
	var rids: int = await _leave()
	_rig.bridge.present(_harness.view)
	# Assert
	assert_eq(rids, 0, "leaving frees every RID")
	assert_null(_far_parameter(SKY_TEX), "leaving the place takes the picture back")
	assert_null(_far_parameter(HORIZON_SOFT), "and the softness")
	assert_false(far.is_world_sky_shown(), "and the world sky mesh")
	assert_eq(_named(_harness.viewport, FarPicture.WORLD_SKY_NAME), 0, "no WorldSky left in the tree")


func test_a_place_without_a_sky_loaded_after_one_with_a_sky_restores_the_default() -> void:
	# Arrange
	if not _bake(SKY_PLACE, PRESET) or not _bake(PLAIN_PLACE, ""):
		return
	var catalog: PlaceCatalog = _catalog()
	var plain: PlaceManifest = catalog.manifest_of(PLAIN_PLACE)
	if not assert_not_null(plain, "the catalog holds the plain place"):
		return
	assert_eq(plain.sky_path, "", "the plain place has no sky")
	_build(catalog.manifest_of(SKY_PLACE), SKY_PLACE, ThreadedPlaceFiles.new(), catalog)
	var far: FarPicture = _rig.bridge.far_picture()
	assert_true(await _load(SKY_PLACE), "the place with a sky loads")
	_rig.bridge.present(_harness.view)
	assert_not_null(_far_parameter(SKY_TEX), "the sky is carried first")
	assert_true(far.is_world_sky_shown())
	# Act: the plain place replaces it behind one Loading
	var leave: LoadingTask = _harness.world().leave_place_task(PLAIN_PLACE)
	_harness.request_loading([leave] as Array[LoadingTask], [_harness.load_task_for(PLAIN_PLACE)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	_rig.bridge.present(_harness.view)
	# Assert
	assert_true(reached, "the plain place loads: %s" % [_harness.sink.entries])
	assert_eq(_rig.bridge.recorded_place(), PLAIN_PLACE, "the bridge heard the second place_loaded")
	assert_null(_far_parameter(SKY_TEX), "the dome shows its default picture again")
	assert_null(_far_parameter(HORIZON_SOFT), "and its default softness")
	assert_false(far.is_world_sky_shown(), "the world picture shows the clear colour as before")
	assert_eq(_named(_harness.viewport, FarPicture.WORLD_SKY_NAME), 0, "no WorldSky in the tree")


func test_a_sky_path_naming_a_scene_that_is_not_a_sky_fails_the_load_with_wrong_type() -> void:
	# Arrange
	var place: TestPlace = TestPlaceMaker.make()
	place.manifest.sky_path = MEMORY_SKY
	place.resources[MEMORY_SKY] = TestPlaceMaker.empty_scene("Sky")
	_harness = PlaceHarness.new(scene_root, place, 1)
	# Act
	_harness.launch([_harness.load_task_for(place.place_name)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	# Assert
	assert_false(reached, "the load does not reach Exploring")
	assert_eq(_harness.load_task().failure_text_key(), &"sys.loading.wrong_type", "the load fails: %s" % [_harness.sink.entries])
	assert_null(_harness.ledger.render_view().sky_texture(), "no sky is held")


func test_a_sky_path_naming_no_file_fails_the_load_with_file_failed() -> void:
	# Arrange
	var place: TestPlace = TestPlaceMaker.make()
	place.manifest.sky_path = MEMORY_SKY
	_harness = PlaceHarness.new(scene_root, place, 1)
	# Act
	_harness.launch([_harness.load_task_for(place.place_name)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	# Assert
	assert_false(reached, "the load does not reach Exploring")
	assert_eq(_harness.load_task().failure_text_key(), &"sys.loading.file_failed", "the load fails: %s" % [_harness.sink.entries])


# --- helpers --------------------------------------------------------------------------------------

func _dir(place: StringName) -> String:
	return ROOT + "/" + String(place)


## Bakes the fixture court to `ROOT/<place>` under `preset` (`""`: none); false, with the bake's
## lines as the failure, when it wrote no manifest.
func _bake(place: StringName, preset: String) -> bool:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _dir(place)]
	if preset != "":
		args.append_array(["--haze-preset", preset] as Array[String])
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(_dir(place) + "/manifest.res"):
		fail("the bake of %s failed (%d):\n%s" % [place, code, "\n".join(out)])
		return false
	return true


func _shipped(preset_name: String) -> PlaceHazePresets.Preset:
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	var preset: PlaceHazePresets.Preset = presets.preset(preset_name, problems) if presets != null else null
	if preset == null:
		fail("the shipped presets do not read: %s" % ", ".join(problems))
	return preset


func _nav() -> PlaceNavBake:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	assert_eq(problems, PackedStringArray(), "the nav knobs read")
	return nav


func _catalog() -> PlaceCatalog:
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav().classes, Log.new(RecordingLogSink.new()))
	catalog.load_all(ROOT, report)
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, "no REFUSED: %s" % [report.as_lines()])
	return catalog


## The harness over `catalog` and `files`, and a render bridge set up as App sets it up: over the
## ledger's render view and the harness's `WorldViewport`, hearing `place_loaded`.
func _build(manifest: PlaceManifest, place_name: StringName, files: PlaceFiles, catalog: PlaceCatalog) -> void:
	var nav: PlaceNavBake = _nav()
	var place: TestPlace = TestPlace.new()
	place.place_name = place_name
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = CELL_SIZE
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	_harness = PlaceHarness.new(scene_root, place, 1, files, catalog)
	_rig = RenderRig.new()
	_rig.bridge.setup(_rig.knobs, _rig.view, _rig.view_knobs, _harness.ledger.render_view(), _harness.viewport,
			_rig.picture, _rig.fx_lights_max, _rig.logger)
	_bridge_set_up = true
	_harness.world().place_loaded.connect(_rig.bridge._on_place_loaded)


func _load(place_name: StringName) -> bool:
	_harness.launch([_harness.load_task_for(place_name)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	return reached


## Leaves the held place; answers `live_rid_count()` after, or -1 when Exploring did not follow.
func _leave() -> int:
	var leave: LoadingTask = _harness.world().leave_place_task(&"elsewhere")
	_harness.request_loading([leave] as Array[LoadingTask], [] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	if not reached:
		return -1
	return _harness.world().live_rid_count()


## What the far picture's dome's material holds for `parameter`; null is the shader's default.
func _far_parameter(parameter: StringName) -> Variant:
	var material: ShaderMaterial = _rig.bridge.far_picture().sky().material_override as ShaderMaterial
	return material.get_shader_parameter(parameter)


## How many nodes under `root` are named `node_name`.
func _named(root: Node, node_name: StringName) -> int:
	return root.find_children(String(node_name), "", true, false).size()


## How many meshes under `root` draw with the plain sky shader.
func _on_sky_shader(root: Node) -> int:
	var count: int = 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var material: ShaderMaterial = (node as MeshInstance3D).material_override as ShaderMaterial
		if material != null and material.shader != null and material.shader.resource_path == PlaceKitSky.SHADER:
			count += 1
	return count


## Removes the folder at `path` and everything under it, file by file.
func _remove(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_remove(path + "/" + sub)
	for file_name: String in dir.get_files():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + file_name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
