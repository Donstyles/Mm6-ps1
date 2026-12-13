## Period rendering story 040 (world-structure story 012, lead ruling 2): the render bridge loads every
## shader in `WarmUpSource.SHADERS` on the main thread in `setup` and holds them until `teardown`, so a
## place loaded later through `ThreadedPlaceFiles` finds its shaders already held. Godot 4.7.2 leaks
## one RefCounted per `#include` at exit when a shader is first loaded on a loader thread
## (tests/README.md, "Known leak traps"); the runner fails a run with a leak (exit 3), so the threaded
## test below has no shader hold of its own and the run's exit is its leak check.
##
## The fixture court is baked in a second engine process to `user://`, as
## `tests/integration/world/baked_place_load_test.gd` does; the root is removed in `after_each`.
## The rig's knobs are never read here (the place harness leak trap, tests/README.md).
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://render_bridge_shader_hold"
const PLACE: StringName = &"court"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
## The bake's size classes and navigation figures (as the world test reads them).
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
## The bake's cell side, in metres (`place_bake_knobs.json`).
const CELL_SIZE: float = 64.0
const BAKE_SECONDS: String = "120"
## Frames a threaded load may take before the test gives up (a ceiling, never a count).
const FRAME_LIMIT: int = 600

var _rig: RenderRig = null
var _harness: PlaceHarness = null


func before_each() -> void:
	frame_limit = 2400
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	if _rig != null:
		_rig.free_all()
	_rig = null
	_remove(ROOT)


# Criterion 1 ---------------------------------------------------------------------------------

func test_setup_holds_every_listed_shader_in_list_order() -> void:
	# Arrange
	var before: Array[Shader] = _rig.bridge.held_shaders()
	# Act
	_rig.set_up()
	# Assert
	assert_eq(before.size(), 0, "nothing held before setup")
	var held: Array[Shader] = _rig.bridge.held_shaders()
	var paths: Array[String] = []
	for shader: Shader in held:
		paths.append(shader.resource_path if shader != null else "<null>")
	assert_eq(paths, WarmUpSource.SHADERS, "every listed shader, in the list's order")
	for path: String in WarmUpSource.SHADERS:
		assert_true(ResourceLoader.has_cached(path), "%s is in the resource cache" % path)
	assert_eq(_rig.sink.fault_count(), 0, str(_rig.sink.entries))


# Criterion 2 ---------------------------------------------------------------------------------

func test_baked_court_loaded_threaded_after_setup_reaches_exploring_with_no_shader_hold() -> void:
	# Arrange
	if not _bake():
		return
	_rig.set_up()
	var catalog: PlaceCatalog = _catalog()
	var threaded: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	_harness = PlaceHarness.new(scene_root, _place(catalog.manifest_of(PLACE)), 1, threaded, catalog)
	# Act
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	# Assert
	assert_true(reached, "DONE (Exploring) within %d frames" % FRAME_LIMIT)
	assert_eq(_harness.load_task().failure_text_key(), &"", "no failure: %s" % [_harness.sink.entries])
	assert_eq(threaded.open_count(), 0, "every request taken")
	assert_eq(_rig.bridge.held_shaders().size(), WarmUpSource.SHADERS.size(), "the bridge still holds them")


# Criterion 3 ---------------------------------------------------------------------------------

func test_teardown_releases_every_held_shader() -> void:
	# Arrange
	_rig.set_up()
	var refs: Array[WeakRef] = []
	for shader: Shader in _rig.bridge.held_shaders():
		refs.append(weakref(shader))
	# Act
	_rig.bridge.teardown()
	# Assert
	assert_eq(_rig.bridge.held_shaders().size(), 0, "nothing held after teardown")
	assert_eq(refs.size(), WarmUpSource.SHADERS.size(), "one shader a path was held")
	for i: int in refs.size():
		assert_null(refs[i].get_ref(), "%s freed once the bridge let go" % WarmUpSource.SHADERS[i])


# --- helpers --------------------------------------------------------------------------------------

## Bakes the fixture court to `ROOT/court`; false (with the bake's lines as the failure) when it did
## not write a manifest.
func _bake() -> bool:
	var dir: String = ROOT + "/" + String(PLACE)
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", dir]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the bake failed (%d):\n%s" % [code, "\n".join(out)])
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


func _place(manifest: PlaceManifest) -> TestPlace:
	var nav: PlaceNavBake = _nav()
	var place: TestPlace = TestPlace.new()
	place.place_name = PLACE
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = CELL_SIZE
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	return place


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
