## World structure story 012: a place written by the real bake loads from disk. The bake's fixture
## court is baked in a second engine process to `user://` (as `place_collision_test.gd` does),
## `PlaceCatalog.load_all` reads that root, and `LoadPlaceTask` loads it through `ThreadedPlaceFiles`
## with the same cell states, chunk bodies, scene nodes and RIDs as through `MemoryPlaceFiles`
## holding the same files read synchronously (ADR-0008 Decisions 3, 7, 11 and 12; Validation 14;
## ADR-0001's baked output).
##
## Threaded loads finish on engine frames: the harness awaits a real physics tick a frame, and
## `FRAME_LIMIT` is a hang guard, never a count (Decision 12). Nothing is written to
## `assets/baked/`; the `user://` root is removed in `after_each` (`tests/run.sh` points `user://`
## at a throwaway folder).
extends "res://tests/support/test_case.gd"

## The bake's root and the place folder in it: the catalog names the place by its folder.
const ROOT: String = "user://baked_place_load"
const PLACE: StringName = &"court"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
## The bake's own size classes and navigation figures (the data file's list until
## `world_nav_classes.json` ships, place-pipeline story 013).
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
## The bake's cell side, in metres (`place_bake_knobs.json`).
const CELL_SIZE: float = 64.0
const BAKE_SECONDS: String = "120"
## Story 012 criterion 2: DONE within 600 frames (a ceiling, never a count).
const FRAME_LIMIT: int = 600
## The cells' shader. Godot 4.7.2 leaks one RefCounted per `#include` (4 here) when a shader is
## first loaded on a loader thread (probed 2026-12-13: a threaded load of the shader alone leaks 4;
## a synchronous load, or a threaded load of a cell with the shader already held, leaks none). The
## game holds its shaders from the render bridge's setup (render story 040); this suite has no bridge, so the threaded tests hold it
## the same way, loaded on the main thread before the place.
const CELL_SHADER: String = "res://src/render/shaders/spatial_env_baked.gdshader"

var _harness: PlaceHarness = null
var _loaded_heard: int = 0
var _held_shader: Resource = null


func before_each() -> void:
	frame_limit = 2400


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	_held_shader = null
	_remove(ROOT)


# Criterion 1 ---------------------------------------------------------------------------------

func test_the_baked_court_read_by_load_all_is_held_with_every_file_present() -> void:
	# Arrange
	if not _bake():
		return
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	# Act
	catalog.load_all(ROOT, report)
	# Assert
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, "no REFUSED: %s" % [report.as_lines()])
	assert_true(catalog.has_place(PLACE), "the court is held")
	var manifest: PlaceManifest = catalog.manifest_of(PLACE)
	if not assert_not_null(manifest, "manifest_of gives the court's manifest"):
		return
	assert_eq(manifest.resource_path, _dir() + "/manifest.res", "loaded from disk")
	assert_true(manifest.cells.size() >= 3, "the court has cells: %d" % manifest.cells.size())
	for cell: PlaceCell in manifest.cells:
		assert_true(FileAccess.file_exists(cell.scene_path), "%s's scene %s exists" % [cell.cell_id, cell.scene_path])
		for chunk: CellChunk in cell.chunks:
			assert_true(FileAccess.file_exists(chunk.path), "%s's chunk %s exists" % [cell.cell_id, chunk.path])


# Criterion 2 ---------------------------------------------------------------------------------

func test_the_baked_court_loads_through_threaded_files_queryable_within_the_frame_limit() -> void:
	# Arrange
	if not _bake():
		return
	var catalog: PlaceCatalog = _catalog()
	var place: TestPlace = _place(catalog.manifest_of(PLACE), false)
	var threaded: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	_held_shader = ResourceLoader.load(CELL_SHADER)
	# Act
	var done: bool = await _load(place, threaded, catalog)
	# Assert
	assert_true(done, "DONE (Exploring) within %d frames" % FRAME_LIMIT)
	var task: LoadPlaceTask = _harness.load_task()
	assert_eq(task.failure_text_key(), &"", "no failure (every probe passed): %s" % [_harness.sink.entries])
	assert_eq(task.steps_done(), task.steps_total(), "every step done")
	for cell: PlaceCell in place.manifest.cells:
		assert_eq(_harness.cells().state_at(_centre(cell)), WorldQuery.CellState.QUERYABLE,
				"%s is QUERYABLE" % cell.cell_id)
	assert_eq(_loaded_heard, 1, "place_loaded announced once")
	assert_eq(threaded.open_count(), 0, "every request taken")


# Criterion 3 ---------------------------------------------------------------------------------

func test_the_baked_court_through_memory_files_equals_the_threaded_run_and_leaves_no_rid() -> void:
	# Arrange
	if not _bake():
		return
	var catalog: PlaceCatalog = _catalog()
	var manifest: PlaceManifest = catalog.manifest_of(PLACE)
	_held_shader = ResourceLoader.load(CELL_SHADER)
	assert_true(await _load(_place(manifest, false), ThreadedPlaceFiles.new(), catalog), "threaded DONE")
	var threaded: Dictionary = _snapshot()
	assert_eq(await _leave(), 0, "leaving the threaded run frees every RID")
	# Act
	assert_true(await _load(_place(manifest, true), null, null), "memory DONE")
	var memory: Dictionary = _snapshot()
	# Assert
	assert_true(int(threaded["rids"]) > 0, "the threaded run holds RIDs: %s" % threaded["rids"])
	assert_eq(memory["states"], threaded["states"], "the cell states")
	assert_eq(memory["bodies"], threaded["bodies"], "chunk bodies per cell")
	assert_eq(memory["nodes"], threaded["nodes"], "the nodes under Place/Cells")
	assert_eq(memory["rids"], threaded["rids"], "live_rid_count()")
	assert_eq(await _leave(), 0, "leaving the memory run frees every RID")


# The real bake's finding ---------------------------------------------------------------------

func test_a_part_with_no_files_fails_the_load_with_file_failed() -> void:
	# Arrange: the bake refuses a part with no files (place-pipeline story 014), so one in a
	# manifest is a fault of the files, not a part to leave out
	var place: TestPlace = TestPlaceMaker.make()
	var bare: PlacePart = PlacePart.new()
	bare.id = &"test_place/part/no_files"
	place.manifest.parts.append(bare)
	# Act
	await _load(place, null, null, &"test_place")
	# Assert
	assert_eq(_harness.load_task().failure_text_key(), &"sys.loading.file_failed", "the load fails: %s" % [_harness.sink.entries])


func test_the_baked_courts_part_is_entered_with_its_box() -> void:
	# Arrange: place-pipeline story 014 writes each part's files and its box in its own frame
	if not _bake():
		return
	var catalog: PlaceCatalog = _catalog()
	var manifest: PlaceManifest = catalog.manifest_of(PLACE)
	_held_shader = ResourceLoader.load(CELL_SHADER)
	# Act
	var done: bool = await _load(_place(manifest, false), ThreadedPlaceFiles.new(), catalog)
	# Assert
	assert_true(done, "DONE (Exploring)")
	assert_eq(manifest.parts.size(), 1, "the cage")
	var part: PlacePart = manifest.parts[0]
	assert_true(part.local_box.has_volume(), "the bake gives its box: %s" % part.local_box)
	assert_eq(_harness.ledger.part_count(), 1, "the cage is loaded")
	assert_eq(_harness.registry.part_box(part.id), part.local_box, "entered through add_part with its box")


# --- helpers --------------------------------------------------------------------------------------

func _dir() -> String:
	return ROOT + "/" + String(PLACE)


## Bakes the fixture court to `ROOT/court`; false (with the bake's lines as the failure) when it
## did not write a manifest.
func _bake() -> bool:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _dir()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(_dir() + "/manifest.res"):
		fail("the bake failed (%d):\n%s" % [code, "\n".join(out)])
		return false
	return true


func _nav_classes() -> Array[NavClass]:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	assert_eq(problems, PackedStringArray(), "the nav knobs read")
	return nav.classes if nav != null else ([] as Array[NavClass])


func _catalog() -> PlaceCatalog:
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	catalog.load_all(ROOT, report)
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, "no REFUSED: %s" % [report.as_lines()])
	return catalog


## The court as a `TestPlace`; with `read_files`, every file its manifest names read synchronously
## into `resources` (for `MemoryPlaceFiles`).
func _place(manifest: PlaceManifest, read_files: bool) -> TestPlace:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	var place: TestPlace = TestPlace.new()
	place.place_name = PLACE
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = CELL_SIZE
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	if read_files:
		var paths: PackedStringArray = PackedStringArray()
		for cell: PlaceCell in manifest.cells:
			paths.append(cell.scene_path)
			for chunk: CellChunk in cell.chunks:
				paths.append(chunk.path)
			paths.append_array(cell.nav_paths)
		for part: PlacePart in manifest.parts:
			paths.append(part.shape_path)
			paths.append(part.scene_path)
		for path: String in paths:
			if path != "":
				place.resources[path] = ResourceLoader.load(path)
	return place


## Builds a harness for `place` (with `given_files` and `given_catalog` when not null), launches its
## load of `place_name` into Exploring and steps until there, at most `FRAME_LIMIT` frames.
func _load(place: TestPlace, given_files: PlaceFiles, given_catalog: PlaceCatalog,
		place_name: StringName = PLACE) -> bool:
	if _harness != null:
		_harness.teardown()
	_loaded_heard = 0
	_harness = PlaceHarness.new(scene_root, place, 1, given_files, given_catalog)
	_harness.world().place_loaded.connect(_on_place_loaded)
	_harness.launch([_harness.load_task_for(place_name)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	return reached


func _on_place_loaded(_place_name: StringName) -> void:
	_loaded_heard += 1


## Leaves the held place through a Loading of its `LeavePlaceTask`; answers `live_rid_count()`
## after, or -1 when Exploring did not follow.
func _leave() -> int:
	var leave: LoadingTask = _harness.world().leave_place_task(&"elsewhere")
	_harness.request_loading([leave] as Array[LoadingTask], [] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	if not reached:
		return -1
	return _harness.world().live_rid_count()


func _snapshot() -> Dictionary:
	var states: Array[String] = []
	var bodies: Array[String] = []
	for cell: PlaceCell in _harness.place.manifest.cells:
		var ready: Array[bool] = []
		for size_class: int in _harness.nav_maps.class_count():
			ready.append(_harness.cells().nav_ready_at(_centre(cell), size_class))
		states.append("%s %s %s" % [cell.cell_id, _harness.cells().state_at(_centre(cell)), ready])
		bodies.append("%s %d" % [cell.cell_id, _harness.ledger.bodies_of(cell.cell_id).size()])
	var nodes: Array[String] = []
	var place_node: Node3D = _harness.ledger.place_node
	if place_node != null and place_node.has_node(^"Cells"):
		for child: Node in place_node.get_node(^"Cells").get_children():
			nodes.append(String(child.name))
	return {"states": states, "bodies": bodies, "nodes": nodes, "rids": _harness.world().live_rid_count()}


func _centre(cell: PlaceCell) -> Vector3:
	return Vector3(cell.square.get_center().x, 0.0, cell.square.get_center().y)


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
