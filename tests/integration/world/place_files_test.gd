## World structure story 003: `PlaceFiles` gives the loader its files. `MemoryPlaceFiles` answers
## at once; `ThreadedPlaceFiles` loads on threads without ever blocking; every request is taken
## exactly once (ADR-0008 Decision 7, Guideline 5, Key Interfaces `PlaceFiles`).
##
## The threaded tests write three small resources to `user://` (`tests/run.sh` points `user://` at
## a throwaway folder), await engine frames until each leaves `IN_FLIGHT` and assert a frame
## ceiling, never a count (Decision 12). Files are removed in `after_each`.
extends "res://tests/support/test_case.gd"

## A hang guard, not a speed check: the run's load decides how many frames a threaded load takes,
## so a test that counts them is not deterministic. 1,800 frames is half a minute at 60.
const FRAME_CEILING: int = 1800
## Where the threaded tests write their files.
const FOLDER: String = "user://place_files_test/"
const MISSING: String = "user://place_files_test/never_written.res"

var _written: Array[String] = []


func after_each() -> void:
	for path: String in _written:
		DirAccess.remove_absolute(path)
	_written.clear()
	DirAccess.remove_absolute(FOLDER)


# Writes three small resources of three classes and returns their paths, in order.
func _write_three() -> Array[String]:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.0, 2.0, 3.0)
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.vertices = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.BACK])
	mesh.add_polygon(PackedInt32Array([0, 1, 2]))
	var nav_class: NavClass = NavClass.new()
	nav_class.name = &"party"
	nav_class.agent_radius = 0.4
	var rows: Array = [[FOLDER + "shape.res", shape], [FOLDER + "nav.res", mesh],
			[FOLDER + "class.tres", nav_class]]
	var paths: Array[String] = []
	for row: Array in rows:
		assert_eq(ResourceSaver.save(row[1], row[0]), OK, "wrote %s" % row[0])
		_written.append(row[0])
		paths.append(row[0])
	return paths


func test_memory_files_answer_loaded_at_once_and_each_request_is_taken_once() -> void:
	# Arrange
	var files: MemoryPlaceFiles = MemoryPlaceFiles.new()
	var shape: BoxShape3D = BoxShape3D.new()
	var mesh: NavigationMesh = NavigationMesh.new()
	files.add_resource("res://a/shape.res", shape)
	files.add_resource("res://a/nav.res", mesh)
	var progress: Array[float] = [0.0]
	# Act
	files.request("res://a/shape.res")
	files.request("res://a/nav.res")
	# Assert
	assert_eq(files.open_count(), 2)
	assert_eq(files.status("res://a/shape.res", progress), PlaceFiles.Status.LOADED, "shape loaded")
	assert_eq(progress[0], 1.0, "shape progress")
	progress[0] = 0.0
	assert_eq(files.status("res://a/nav.res", progress), PlaceFiles.Status.LOADED, "nav loaded")
	assert_eq(progress[0], 1.0, "nav progress")
	assert_true(is_same(files.take("res://a/shape.res"), shape), "same shape object")
	assert_eq(files.open_count(), 1)
	assert_true(is_same(files.take("res://a/nav.res"), mesh), "same mesh object")
	assert_eq(files.open_count(), 0)


func test_memory_files_never_added_path_fails_and_takes_null() -> void:
	var files: MemoryPlaceFiles = MemoryPlaceFiles.new()
	var progress: Array[float] = [0.0]
	files.request("res://a/none.res")
	assert_eq(files.status("res://a/none.res", progress), PlaceFiles.Status.FAILED)
	assert_eq(files.open_count(), 1, "a failed request is open until taken")
	assert_null(files.take("res://a/none.res"))
	assert_eq(files.open_count(), 0)


func test_memory_files_path_requested_twice_must_be_taken_twice() -> void:
	# Arrange
	var files: MemoryPlaceFiles = MemoryPlaceFiles.new()
	var shape: BoxShape3D = BoxShape3D.new()
	files.add_resource("res://a/shape.res", shape)
	var progress: Array[float] = [0.0]
	# Act
	files.request("res://a/shape.res")
	files.request("res://a/shape.res")
	# Assert
	assert_eq(files.status("res://a/shape.res", progress), PlaceFiles.Status.LOADED, "first")
	assert_true(is_same(files.take("res://a/shape.res"), shape), "first take")
	assert_eq(files.open_count(), 1)
	assert_eq(files.status("res://a/shape.res", progress), PlaceFiles.Status.LOADED, "second")
	assert_true(is_same(files.take("res://a/shape.res"), shape), "second take")
	assert_eq(files.open_count(), 0)
	assert_null(files.take("res://a/shape.res"), "a take with no request open gives null")
	assert_eq(files.open_count(), 0, "and does not go below 0")


func test_memory_files_status_writes_progress_into_an_empty_array() -> void:
	var files: MemoryPlaceFiles = MemoryPlaceFiles.new()
	files.add_resource("res://a/shape.res", BoxShape3D.new())
	files.request("res://a/shape.res")
	var progress: Array[float] = []
	files.status("res://a/shape.res", progress)
	assert_eq(progress, [1.0] as Array[float])
	files.take("res://a/shape.res")


func test_threaded_files_load_three_written_resources_without_blocking() -> void:
	# Arrange
	var paths: Array[String] = _write_three()
	var classes: Array[String] = ["BoxShape3D", "NavigationMesh", "Resource"]
	var files: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	for path: String in paths:
		files.request(path)
	assert_eq(files.open_count(), 3)
	var progress: Array[float] = [0.0]
	# Act: poll once a frame until every path left IN_FLIGHT
	var waited: int = 0
	var settled: bool = false
	while not settled and waited <= FRAME_CEILING:
		settled = true
		for path: String in paths:
			# Never blocking is proved from the source by test_src_world_has_no_sub_threads_and_one_guarded_get,
			# not by a clock, which a loaded machine can push past any bound.
			var status: PlaceFiles.Status = files.status(path, progress)
			if status == PlaceFiles.Status.IN_FLIGHT:
				settled = false
		if not settled:
			await frames(1)
			waited += 1
	# Assert
	assert_le(waited, FRAME_CEILING, "settled within %d frames" % FRAME_CEILING)
	for index: int in paths.size():
		assert_eq(files.status(paths[index], progress), PlaceFiles.Status.LOADED, paths[index])
		assert_eq(progress[0], 1.0, "progress of %s" % paths[index])
		var taken: Resource = files.take(paths[index])
		assert_not_null(taken, paths[index])
		if taken != null:
			assert_true(taken.is_class(classes[index]), "%s is a %s" % [paths[index], classes[index]])
	assert_true(files.take(paths[2]) == null, "nothing left to take")
	assert_eq(files.open_count(), 0)


func test_threaded_files_written_class_comes_back() -> void:
	var paths: Array[String] = _write_three()
	var files: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	files.request(paths[2])
	var progress: Array[float] = [0.0]
	var waited: int = 0
	while files.status(paths[2], progress) == PlaceFiles.Status.IN_FLIGHT and waited <= FRAME_CEILING:
		await frames(1)
		waited += 1
	assert_le(waited, FRAME_CEILING, "settled within %d frames" % FRAME_CEILING)
	var status: PlaceFiles.Status = files.status(paths[2], progress)
	var taken: Resource = files.take(paths[2])
	assert_eq(status, PlaceFiles.Status.LOADED, "loaded after %d frames" % waited)
	assert_true(taken is NavClass, "a NavClass, got %s with script %s" % [taken,
			taken.get_script() if taken != null else null])
	if taken is NavClass:
		assert_eq((taken as NavClass).name, &"party")


func test_threaded_files_missing_path_fails_and_takes_null() -> void:
	# Arrange
	var files: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	var progress: Array[float] = [0.0]
	# Act
	files.request(MISSING)
	# Assert
	assert_eq(files.open_count(), 1)
	assert_eq(files.status(MISSING, progress), PlaceFiles.Status.FAILED)
	assert_eq(progress[0], 1.0, "a failure is finished")
	assert_null(files.take(MISSING))
	assert_eq(files.open_count(), 0)


func test_threaded_files_same_path_twice_in_flight_needs_two_takes() -> void:
	# Arrange
	var paths: Array[String] = _write_three()
	var files: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	var progress: Array[float] = [0.0]
	# Act: both requests in the same call, so the second joins the first in flight
	files.request(paths[0])
	files.request(paths[0])
	var waited: int = 0
	while files.status(paths[0], progress) == PlaceFiles.Status.IN_FLIGHT and waited <= FRAME_CEILING:
		await frames(1)
		waited += 1
	# Assert
	assert_le(waited, FRAME_CEILING)
	assert_eq(files.open_count(), 2)
	var first: Resource = files.take(paths[0])
	assert_not_null(first, "first take")
	assert_eq(files.open_count(), 1, "one request still open")
	assert_eq(files.status(paths[0], progress), PlaceFiles.Status.LOADED, "still loaded for the second")
	var second: Resource = files.take(paths[0])
	assert_not_null(second, "second take")
	assert_eq(files.open_count(), 0)
	assert_true(is_same(first, second), "both requests joined one load")
	assert_eq(ResourceLoader.load_threaded_get_status(paths[0]),
			ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "no request of the path is left in the loader")


func test_threaded_files_take_with_no_request_open_gives_null_and_ends_nothing() -> void:
	var files: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	assert_null(files.take("user://place_files_test/not_asked.res"), "never requested")
	assert_eq(files.open_count(), 0)
	assert_eq(files.status("user://place_files_test/not_asked.res", [0.0] as Array[float]),
			PlaceFiles.Status.FAILED, "nothing open answers FAILED")


func test_src_world_has_no_sub_threads_and_one_guarded_get() -> void:
	# Arrange
	var requests: Array[String] = []
	var gets: Array[String] = []
	_scan("res://src/world/", requests, gets)
	# Assert: every request passes use_sub_threads false; one get, in ThreadedPlaceFiles
	assert_true(requests.size() >= 1, "the threaded source requests")
	for line: String in requests:
		assert_true(line.contains(", false)"), "use_sub_threads false: %s" % line)
		assert_false(line.contains("true"), "no use_sub_threads true: %s" % line)
	assert_eq(gets.size(), 1, "one load_threaded_get call: %s" % [gets])
	if gets.size() == 1:
		assert_true(gets[0].begins_with("res://src/world/threaded_place_files.gd:"), gets[0])


# Collects `path:line: text` of every code line (comments skipped) naming the two calls.
func _scan(folder: String, requests: Array[String], gets: Array[String]) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if not file.ends_with(".gd"):
			continue
		var path: String = folder + file
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for index: int in lines.size():
			var code: String = lines[index].strip_edges()
			if code.begins_with("#"):
				continue
			if code.contains("load_threaded_request("):
				requests.append("%s:%d: %s" % [path, index + 1, code])
			if code.contains("load_threaded_get("):
				gets.append("%s:%d: %s" % [path, index + 1, code])
	for sub: String in DirAccess.get_directories_at(folder):
		_scan(folder + sub + "/", requests, gets)
