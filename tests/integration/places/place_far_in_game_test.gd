## Place pipeline story 038, lead ruling 15: the game draws a place's far layers. `terrain_proving`
## is baked in a second engine process to `user://` (it then has a `far.scn` and a `far_path`), read
## by `PlaceCatalog.load_all` and loaded by `LoadPlaceTask` through `ThreadedPlaceFiles` behind a
## real Loading, with a `RenderBridge` set up over the ledger's render view and the harness's
## `WorldViewport` and wired to `place_loaded` as App wires it. After the next `present` the four
## layers stand under the far picture's forms root, each a plain mesh on the one far form material,
## and none is in the world picture. Leaving the place takes them away; a place with no far path
## (the fixture court) loads and draws as before. A `far_path` naming no file, or a scene that is
## not the bake's far scene, fails the load with its key (the in-memory test place; no bake).
##
## Nothing is written to `assets/baked/`; the `user://` root is removed in `after_each`.
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://place_far_in_game"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const FAR_PLACE: StringName = &"terrain_proving"
const PLAIN_PLACE: StringName = &"fixture_court"
## The story's own figures: the proving ground's four layers, nearest first.
const NAMES: PackedStringArray = ["east_ridge", "east_mesa", "east_broken", "east_peaks"]
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
const CELL_SIZE: float = 64.0
## The landmark far forms saved after the layers (story 038, third pass): the ruin's and the far keep's.
const LANDMARK_FORMS: int = 2
const BAKE_SECONDS: String = "600"
## A hang guard, never a count.
const FRAME_LIMIT: int = 2400
## A far path of the in-memory place.
const MEMORY_FAR: String = "res://test_place/far.scn"

var _harness: PlaceHarness = null
var _rig: RenderRig = null
var _bridge_set_up: bool = false


func before_each() -> void:
	frame_limit = 9600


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


func test_a_loaded_place_with_far_layers_has_the_four_under_the_far_picture_and_leaving_takes_them_away() -> void:
	# Arrange
	if not _bake(FAR_PLACE):
		return
	var catalog: PlaceCatalog = _catalog()
	var manifest: PlaceManifest = catalog.manifest_of(FAR_PLACE)
	if not assert_not_null(manifest, "the catalog holds the baked place"):
		return
	assert_eq(manifest.far_path, _dir(FAR_PLACE) + "/far.scn", "the proving ground has a far scene")
	_build(manifest, FAR_PLACE, ThreadedPlaceFiles.new(), catalog)
	var far: FarPicture = _rig.bridge.far_picture()
	_rig.bridge.present(_harness.view)
	assert_null(far.layers(), "before any place the far picture holds no layers")
	# Act
	var done: bool = await _load(FAR_PLACE)
	_rig.bridge.present(_harness.view)
	# Assert
	assert_true(done, "DONE (Exploring): %s" % [_harness.sink.entries])
	assert_eq(_harness.load_task().failure_text_key(), &"", "no failure")
	assert_eq(_harness.load_task().steps_done(), _harness.load_task().steps_total(), "every step done, the far scene's too")
	assert_eq(_harness.place_files.open_count(), 0, "every request taken, the far scene's too")
	var layers: Node3D = far.layers()
	if assert_not_null(layers, "the far picture holds the layers"):
		assert_eq(layers.get_parent(), far.forms_root(), "under the far picture's forms root")
		assert_eq(layers.name, FarPicture.LAYERS_NAME)
		assert_eq(layers.get_child_count(), NAMES.size() + LANDMARK_FORMS, "four layers, then the landmarks' far forms")
		for i: int in mini(layers.get_child_count(), NAMES.size()):
			var mesh: MeshInstance3D = layers.get_child(i) as MeshInstance3D
			if not assert_not_null(mesh, "layer %d is a mesh" % i):
				continue
			assert_eq(String(mesh.name), NAMES[i])
			assert_true(mesh.material_override == far.far_form_material(), "%s draws on the one far form material" % NAMES[i])
			assert_eq(mesh.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "it casts nothing")
			assert_true(mesh.is_visible_in_tree(), "%s is drawn" % NAMES[i])
			assert_true(mesh.get_world_3d() == far.viewport().find_world_3d(), "%s stands in the far world" % NAMES[i])
	for layer_name: String in NAMES:
		assert_eq(_named(far.viewport(), StringName(layer_name)), 1, "%s once in the far picture" % layer_name)
		assert_eq(_named(_harness.viewport, StringName(layer_name)), 1, "and nowhere else under WorldViewport")
	assert_eq(String(LoadPlaceTask.FAR_ROOT), String(PlaceKitFarLayer.NODE_NAME), "the loader's copy of the far root's name")
	assert_eq(FarPicture.LAYERS_NAME, PlaceKitFarLayer.NODE_NAME, "and the far picture's")
	# Act: leave
	var rids: int = await _leave()
	_rig.bridge.present(_harness.view)
	# Assert
	assert_eq(rids, 0, "leaving frees every RID")
	assert_null(far.layers(), "leaving the place takes the layers away")
	assert_eq(far.forms_root().get_child_count(), 0, "nothing left under the forms root")


func test_a_place_without_a_far_path_loads_and_the_far_picture_holds_no_layers() -> void:
	# Arrange
	if not _bake(PLAIN_PLACE, SOURCES):
		return
	var catalog: PlaceCatalog = _catalog()
	var manifest: PlaceManifest = catalog.manifest_of(PLAIN_PLACE)
	if not assert_not_null(manifest, "the catalog holds the baked place"):
		return
	assert_eq(manifest.far_path, "", "the fixture court has no far scene")
	_build(manifest, PLAIN_PLACE, ThreadedPlaceFiles.new(), catalog)
	# Act
	var done: bool = await _load(PLAIN_PLACE)
	_rig.bridge.present(_harness.view)
	# Assert
	assert_true(done, "DONE (Exploring): %s" % [_harness.sink.entries])
	assert_null(_harness.ledger.render_view().far_forms(), "the view answers no far forms")
	assert_null(_rig.bridge.far_picture().layers(), "the far picture holds no layers")
	assert_eq(_rig.bridge.far_picture().forms_root().get_child_count(), 0)


func test_a_far_path_naming_a_scene_that_is_not_a_far_scene_fails_the_load_with_wrong_type() -> void:
	# Arrange
	var place: TestPlace = TestPlaceMaker.make()
	place.manifest.far_path = MEMORY_FAR
	place.resources[MEMORY_FAR] = TestPlaceMaker.empty_scene("Sky")
	_harness = PlaceHarness.new(scene_root, place, 1)
	# Act
	_harness.launch([_harness.load_task_for(place.place_name)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	# Assert
	assert_false(reached, "the load does not reach Exploring")
	assert_eq(_harness.load_task().failure_text_key(), &"sys.loading.wrong_type", "the load fails: %s" % [_harness.sink.entries])
	assert_null(_harness.ledger.render_view().far_forms(), "no far forms are held")


func test_a_far_path_naming_no_file_fails_the_load_with_file_failed() -> void:
	# Arrange
	var place: TestPlace = TestPlaceMaker.make()
	place.manifest.far_path = MEMORY_FAR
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


## Bakes `place` from its own sources to `ROOT/<place>`, or the fixture court when `sources` is
## given; false, with the bake's lines as the failure, when it wrote no manifest.
func _bake(place: StringName, sources: String = "") -> bool:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", String(place), "--out", _dir(place)]
	if sources != "":
		args.append_array(["--source-dir", sources] as Array[String])
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(_dir(place) + "/manifest.res"):
		fail("the bake of %s failed (%d):\n%s" % [place, code, "\n".join(out)])
		return false
	return true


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


## How many nodes under `root` are named `node_name`.
func _named(root: Node, node_name: StringName) -> int:
	return root.find_children(String(node_name), "", true, false).size()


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
