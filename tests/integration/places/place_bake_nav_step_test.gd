## Place pipeline story 013b: the bake runs navigation as a step after collision; each cell names
## one mesh file a class, the manifest lists the classes baked, the rule-25 lines are in the
## report, two bakes write byte-equal meshes, and an arrival on a refused kind fails the bake
## naming its id (ADR-0001 Decision 15; ADR-0010 Decision 12; story 013 rulings 6, 7 and 9).
##
## The bakes run in a second engine process, as `bake_process_test.gd` does, into `user://`
## folders removed in `after_each`.
extends "res://tests/support/test_case.gd"

const OUT: String = "user://place_bake_nav_step"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const LIMIT_SECONDS: String = "180"
## The bake's script, `PlaceBake`, reached by path (see the first test).
const BAKE_SCRIPT: String = "res://tools/place/bake/place_bake.gd"


func after_each() -> void:
	_remove(OUT)


func test_nav_runs_right_after_collision_in_order_and_in_the_steps() -> void:
	# The bake is reached through its loaded script and held as `Object`: calling `PlaceBake.steps()`
	# by class name, after any data script was loaded in the same process, leaves scripts in use at
	# exit (tests/README.md, Known leak traps; world queries story 029b).
	var bake: Object = load(BAKE_SCRIPT)
	var names: Array[StringName] = []
	for step: Object in bake.call("steps"):
		names.append(step.call("step_name"))

	assert_eq(PlaceBake.ORDER.find(&"nav"), PlaceBake.ORDER.find(&"collision") + 1, "nav right after collision")
	assert_true(names.has(&"nav"), "the steps run nav: %s" % [names])
	assert_eq(bake.call("check_order", bake.call("steps")), PackedStringArray(), "no order fault")


func test_the_fixture_court_baked_twice_names_a_mesh_a_class_in_each_cell_lists_the_classes_and_writes_equal_bytes() -> void:
	var first: Dictionary = _bake("a", [])
	var second: Dictionary = _bake("b", [])
	assert_eq(first["code"], 0, "first bake:\n" + "\n".join(first["lines"] as Array[String]))
	assert_eq(second["code"], 0, "second bake")
	var man_a: PlaceManifest = _load(_out("a") + "/manifest.res") as PlaceManifest
	var man_b: PlaceManifest = _load(_out("b") + "/manifest.res") as PlaceManifest
	if man_a == null or man_b == null:
		fail("a bake wrote no manifest")
		return

	var names: Array[StringName] = []
	for c: NavClass in man_a.nav_classes:
		names.append(c.name)
	assert_eq(names, [&"small", &"medium", &"large", &"huge"] as Array[StringName], "the classes baked")
	assert_true(man_a.cells.size() >= 2, "a place of cells: %d" % man_a.cells.size())
	var polygons: int = 0
	for n: int in man_a.cells.size():
		var cell: PlaceCell = man_a.cells[n]
		assert_eq(cell.nav_paths.size(), 4, "cell %s names one mesh a class" % cell.cell_id)
		for k: int in cell.nav_paths.size():
			var mesh: NavigationMesh = _load(cell.nav_paths[k]) as NavigationMesh
			assert_true(mesh != null, "%s loads as a navigation mesh" % cell.nav_paths[k])
			if mesh != null:
				polygons += mesh.get_polygon_count()
			var other: String = man_b.cells[n].nav_paths[k] if n < man_b.cells.size() and k < man_b.cells[n].nav_paths.size() else ""
			assert_true(other != "" and FileAccess.get_file_as_bytes(cell.nav_paths[k]) == FileAccess.get_file_as_bytes(other),
					"%s and %s are byte-equal" % [cell.nav_paths[k], other])
	assert_true(polygons > 0, "the court has walkable floor: %d polygons" % polygons)
	var report: String = FileAccess.get_file_as_string(_out("a") + "/report.txt")
	assert_true(report.contains("navigation triangles per class"), "the report counts navigation triangles")
	assert_true(report.contains("rule 25: the mesh"), "the report holds the rule-25 lines")
	assert_eq(_rule25(report), _rule25(FileAccess.get_file_as_string(_out("b") + "/report.txt")),
			"the rule-25 lines are the same on two bakes, in the same order (story 013c)")


func test_an_arrival_on_deep_water_fails_the_bake_naming_its_id() -> void:
	var run: Dictionary = _bake("w", ["--script", SOURCES + "/place_arrival_in_water.gd"])

	assert_ne(run["code"], 0, "the bake fails")
	var text: String = "\n".join(run["lines"] as Array[String])
	assert_true(text.contains("fixture_court/arrival/main") and text.contains("deep_water"),
			"the failure names the arrival and its kind:\n" + text)


# --- helpers ------------------------------------------------------------------------------------

func _out(name: String) -> String:
	return OUT + "/" + name


## Bakes the fixture court to `user://place_bake_nav_step/<name>` with `extra` arguments; returns
## `{"code": int, "lines": Array[String]}`.
func _bake(name: String, extra: Array[String]) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _out(name)]
	args.append_array(extra)
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


## The report's rule-25 lines, in order.
func _rule25(text: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for line: String in text.split("\n"):
		if line.contains("rule 25:"):
			out.append(line)
	return out


func _load(path: String) -> Resource:
	if not FileAccess.file_exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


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
