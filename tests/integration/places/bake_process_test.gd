## Place pipeline story 007: `tools/bake_place.gd` runs the bake's steps in Decision 6's order
## under Jolt, prints its report and exits nonzero on any error, naming the cause, and the same
## sources baked twice give the same data (ADR-0001 Decisions 6, 7 and 14, "The bake's own rays";
## Implementation Guidelines). Story 080: a second bake to the same folder reuses the light and both
## sun splits from the light cache when their inputs are unchanged, and writes the same bytes.
##
## Each bake is a second engine process, started as the owner and CI start it, on the fixture
## place `tests/fixtures/places/fixture_court/` (its layout, `place.gd` and `ids.txt`). Output
## goes under the runner's throwaway `user://`, and every file a test wrote is removed after it.
extends "res://tests/support/test_case.gd"

const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const OUT_ROOT: String = "user://place_bake_test"
## Seconds a bake may run before `timeout` stops it.
const LIMIT_SECONDS: String = "120"


func after_each() -> void:
	_remove(OUT_ROOT)


# --- a bake that passes -------------------------------------------------------------------------

func test_the_fixture_place_bakes_with_exit_0_naming_jolt_and_listing_steps_and_source_hashes() -> void:
	var run: Dictionary = _bake("a", [])

	var lines: Array[String] = run["lines"]
	assert_eq(run["code"], 0, "exit 0:\n" + "\n".join(lines))
	assert_true(lines.has("Physics engine: Jolt Physics"), "the report names the physics engine")
	var at: int = -1
	for step: BakeStep in PlaceBake.steps():
		var found: int = _index_starting(lines, "Step %s: " % step.step_name())
		assert_true(found > at, "step '%s' is listed, after the one before it" % step.step_name())
		if found >= 0:
			assert_true(lines[found].contains(" s; ") and lines[found].ends_with(" s per 10,000 output triangles"),
					"with its seconds and its seconds per 10,000 output triangles (story 080): " + lines[found])
		at = maxi(at, found)
	var hashes: PackedStringArray = PackedStringArray([
		FileAccess.get_sha256(SOURCES + "/layout.tscn"),
		FileAccess.get_sha256(SOURCES + "/place.gd"),
		FileAccess.get_sha256(SOURCES + "/ids.txt"),
	])
	var names: Array[String] = ["layout", "script", "ids.txt"]
	var last: int = -1
	for i: int in 3:
		var found: int = _index_starting(lines, "Source %d %s: " % [i + 1, names[i]])
		assert_true(found > last, "source %d (%s) in order" % [i + 1, names[i]])
		if found >= 0:
			assert_true(lines[found].ends_with(hashes[i]), "its SHA-256: " + lines[found])
		last = maxi(last, found)
	assert_true(lines.has("Result: OK"), "the report ends OK")
	var manifest: PlaceManifest = _load(_out("a") + "/manifest.res") as PlaceManifest
	assert_not_null(manifest, "the manifest is written")
	if manifest != null:
		assert_eq(manifest.source_hashes, hashes, "the manifest's hashes, layout, script, ids.txt")
	assert_true(FileAccess.file_exists(_out("a") + "/report.txt"), "the report is written beside it")


func test_the_same_sources_baked_twice_give_equal_mesh_data_rooms_and_manifest_fields() -> void:
	var first: Dictionary = _bake("a", [])
	var second: Dictionary = _bake("b", [])
	assert_eq(first["code"], 0, "first bake: " + "\n".join(first["lines"] as Array[String]))
	assert_eq(second["code"], 0, "second bake")

	var mesh_a: BakeMeshData = _load(_out("a") + "/bake_mesh.res") as BakeMeshData
	var mesh_b: BakeMeshData = _load(_out("b") + "/bake_mesh.res") as BakeMeshData
	var man_a: PlaceManifest = _load(_out("a") + "/manifest.res") as PlaceManifest
	var man_b: PlaceManifest = _load(_out("b") + "/manifest.res") as PlaceManifest
	if mesh_a == null or mesh_b == null or man_a == null or man_b == null:
		fail("a bake wrote no mesh data or manifest")
		return
	assert_true(mesh_a.positions.size() > 100, "a real mesh: %d vertices" % mesh_a.positions.size())
	assert_eq(mesh_a.positions, mesh_b.positions, "vertices")
	assert_eq(mesh_a.corners, mesh_b.corners, "triangles")
	assert_eq(mesh_a.sources, mesh_b.sources, "sources")
	assert_eq(mesh_a.cells, mesh_b.cells, "cells")
	assert_eq(mesh_a.shares.size(), mesh_a.corners.size(), "every corner has its s (story 008)")
	assert_eq(mesh_a.shares, mesh_b.shares, "s at every corner")
	assert_eq(mesh_a.lights, mesh_b.lights, "light at every corner")
	assert_eq(mesh_a.keeps.size(), mesh_a.corners.size(), "every corner has its sun_keep (story 079)")
	assert_eq(mesh_a.keeps, mesh_b.keeps, "sun_keep at every corner")
	assert_eq(man_a.sun_direction, man_b.sun_direction, "sun direction")
	assert_almost_eq(man_a.sun_direction.length(), 1.0, 1e-5, "a unit sun direction")
	assert_eq(man_a.shadow_keep, man_b.shadow_keep, "shadow_keep")
	assert_eq(man_a.shade_light, man_b.shade_light, "shade_light")
	assert_eq(man_a.engine_version, man_b.engine_version, "engine version")
	assert_eq(man_a.tool_version, man_b.tool_version, "tool version")
	assert_eq(man_a.source_hashes, man_b.source_hashes, "source hashes")
	assert_eq(man_a.haze_colour, man_b.haze_colour, "haze colour")
	assert_eq(man_a.rooms.size(), man_b.rooms.size(), "rooms")
	for i: int in mini(man_a.rooms.size(), man_b.rooms.size()):
		var a: RoomInfo = man_a.rooms[i]
		var b: RoomInfo = man_b.rooms[i]
		assert_eq([a.name, a.layer, a.boxes, a.open_air, a.own_haze, a.haze_colour, a.sound],
				[b.name, b.layer, b.boxes, b.open_air, b.own_haze, b.haze_colour, b.sound], "room %d" % i)
		assert_true(a.layer >= 2 and a.layer <= 19, "room %s has a light layer (story 009): %d" % [a.name, a.layer])
	assert_eq(man_a.openings.size(), man_b.openings.size(), "openings")
	assert_eq(_id_lines(man_a.id_list), _id_lines(man_b.id_list), "the id list")
	assert_eq(_id_lines(man_a.ids_present), _id_lines(man_b.ids_present), "ids present")
	assert_eq(man_a.parts.size(), man_b.parts.size(), "parts")


# --- the light reused by hash (story 080) ------------------------------------------------------

func test_a_second_bake_to_the_same_folder_reuses_the_light_and_both_splits_and_writes_the_same_bytes() -> void:
	var first: Dictionary = _bake("a", [])
	var fresh: Dictionary[String, PackedByteArray] = _data_bytes(_out("a"))
	var second: Dictionary = _bake("a", [])

	var lines: Array[String] = second["lines"]
	assert_eq([first["code"], second["code"]], [0, 0], "both bake:\n" + "\n".join(lines))
	assert_true(_index_starting(first["lines"], "Line: light: worked (no light cache at ") >= 0,
			"the first bake works the light, saying there is no cache")
	assert_true(FileAccess.file_exists(_out("a") + "/" + PlaceLightCache.FILE_NAME), "and writes the cache")
	_holds_reuse(lines)
	assert_eq(_data_bytes(_out("a")), fresh, "bake_mesh.res, manifest.res and map.png byte-identical to the fresh bake")


func test_a_moved_mark_reuses_the_light_and_the_data_is_that_of_a_full_bake_of_the_same_sources() -> void:
	var moved: String = _moved_mark_sources()
	var moved_args: Array[String] = ["--source-dir", moved, "--script", SOURCES + "/place.gd"]
	var first: Dictionary = _bake("a", [])
	var reused: Dictionary = _bake("a", moved_args)
	var reused_bytes: Dictionary[String, PackedByteArray] = _data_bytes(_out("a"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_out("a") + "/" + PlaceLightCache.FILE_NAME))
	var full: Dictionary = _bake("a", moved_args)

	assert_eq([first["code"], reused["code"], full["code"]], [0, 0, 0], "all three bake:\n" + "\n".join(reused["lines"] as Array[String]))
	_holds_reuse(reused["lines"])
	assert_true(_index_starting(full["lines"], "Line: light: worked (no light cache at ") >= 0, "the full bake works the light")
	assert_eq(_data_bytes(_out("a")), reused_bytes, "bake_mesh.res, manifest.res and map.png byte-identical to the full bake")


func test_a_damaged_light_cache_is_named_and_the_bake_works_the_light_and_passes() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out("z")))
	var file: FileAccess = FileAccess.open(_out("z") + "/" + PlaceLightCache.FILE_NAME, FileAccess.WRITE)
	file.store_string("not a light cache")
	file.close()

	var run: Dictionary = _bake("z", [])

	var lines: Array[String] = run["lines"]
	assert_eq(run["code"], 0, "exit 0:\n" + "\n".join(lines))
	assert_true(lines.has("Result: OK"), "the report ends OK")
	assert_true(_index_starting(lines, "Line: light: worked (the light cache is damaged") >= 0, "the light runs, naming the damage")
	assert_true(_index_starting(lines, "Line: sun split (walkable): worked (the light cache is damaged") >= 0, "and the split")
	assert_eq(PlaceLightCache.open(_out("z") + "/" + PlaceLightCache.FILE_NAME).refused, "", "a whole cache is written in its place")


func test_a_changed_place_script_runs_the_light_and_both_splits_again() -> void:
	var first: Dictionary = _bake("c", [])
	var changed: Dictionary = _bake("c", ["--script", SOURCES + "/place_cage_baked.gd"])

	var lines: Array[String] = changed["lines"]
	assert_eq([first["code"], changed["code"]], [0, 0], "both bake:\n" + "\n".join(lines))
	assert_true(_index_starting(lines, "Line: light: worked (its inputs changed since the cached light)") >= 0,
			"the light runs again, saying its inputs changed")
	assert_true(_index_starting(lines, "Line: sun split (walkable): worked (its inputs changed since the cached sun_split_walkable)") >= 0,
			"and the walkable split")
	assert_true(_index_starting(lines, "Line: sun split (grounded): worked (its inputs changed since the cached sun_split_other)") >= 0,
			"and the other split")


# --- bakes that fail ----------------------------------------------------------------------------

func test_a_missing_mark_prints_the_report_and_exits_nonzero_naming_it() -> void:
	var run: Dictionary = _bake("m", ["--script", SOURCES + "/place_missing_mark.gd"])

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "no_such_mark") >= 0, "the mark is named:\n" + "\n".join(lines))
	assert_true(lines.has("Result: FAILED"), "the report is printed")


func test_a_step_that_reports_an_error_exits_nonzero_naming_it() -> void:
	var run: Dictionary = _bake("g", ["--script", SOURCES + "/place_bad_ground.gd"])

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "'lava'") >= 0, "the refused call is named:\n" + "\n".join(lines))
	assert_true(lines.has("Result: FAILED"), "the report is printed")


func test_a_missing_ground_kinds_file_fails_naming_world_queries_story_013() -> void:
	var run: Dictionary = _bake("k", ["--ground-kinds", "res://tests/fixtures/places/no_such_kinds.json"])

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "world-queries story 013") >= 0, "the story is named:\n" + "\n".join(lines))


func test_a_bake_without_fixed_fps_60_exits_nonzero_naming_it() -> void:
	var run: Dictionary = _bake("f", [], false)

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "--fixed-fps 60") >= 0, "the missing flag is named:\n" + "\n".join(lines))


func test_a_known_ray_that_hits_passes_and_one_that_misses_is_named() -> void:
	var space: RID = (Engine.get_main_loop() as SceneTree).root.get_world_3d().space
	var tri: PackedVector3Array = PackedVector3Array([Vector3(-1, -500, -1), Vector3(1, -500, -1), Vector3(0, -500, 1)])

	var hit: String = BakePhysics.check_ray(space, tri, Vector3(0, -499, 0), Vector3(0, -501, 0), Vector3(0, -500, 0))
	var miss: String = BakePhysics.check_ray(space, tri, Vector3(9, -499, 0), Vector3(9, -501, 0), Vector3(9, -500, 0))

	assert_eq(hit, "", "a ray at the triangle hits it where expected")
	assert_true(miss.contains("missed"), "a ray beside it is named as a miss: " + miss)


# --- the step list ------------------------------------------------------------------------------

func test_the_step_list_is_in_decision_6_order_and_each_step_is_a_bake_step_with_a_name() -> void:
	var steps: Array[BakeStep] = PlaceBake.steps()

	var last: int = -1
	for step: BakeStep in steps:
		var at: int = PlaceBake.ORDER.find(step.step_name())
		assert_true(at > last, "'%s' is in Decision 6's order" % step.step_name())
		last = at
	assert_eq(PlaceBake.check_order(steps), PackedStringArray(), "every input comes from an earlier step")
	assert_true(steps.size() >= 4, "build, ids, weld and cut at least")


func test_a_step_that_reads_a_later_steps_output_is_refused_by_name() -> void:
	var steps: Array[BakeStep] = PlaceBake.steps()
	var reversed: Array[BakeStep] = steps.duplicate()
	reversed.reverse()

	var problems: PackedStringArray = PlaceBake.check_order(reversed)

	assert_true(problems.size() > 0, "a reversed list is refused")
	var named: bool = false
	for line: String in problems:
		named = named or (line.contains("'weld'") and line.contains("'triangles'"))
	assert_true(named, "naming the step and what it reads: %s" % problems)


func test_at_run_time_a_step_sees_only_what_earlier_steps_wrote() -> void:
	var context: BakeContext = BakeContext.new()
	var reader: BakeStep = PlaceBake.steps()[2]

	context.begin(reader)
	var seen: Variant = context.read(reader.inputs()[0])

	assert_null(seen, "nothing was written yet")
	assert_true(context.report.failed(), "the read fails the bake")
	assert_true(context.report.errors[0].contains("'%s'" % reader.step_name()), "naming the step: %s" % context.report.errors)


# --- helpers ------------------------------------------------------------------------------------

func _out(run_name: String) -> String:
	return OUT_ROOT + "/" + run_name


## Bakes the fixture place to `user://place_bake_test/<run_name>` with `extra` arguments; returns
## `{"code": int, "lines": Array[String]}`.
func _bake(run_name: String, extra: Array[String], fixed_fps: bool = true) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless"]
	if fixed_fps:
		args.append_array(["--fixed-fps", "60"])
	args.append_array(["--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", _out(run_name)])
	args.append_array(extra)
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


## Asserts that `lines` report the light and both splits reused, with the hash and the keys.
func _holds_reuse(lines: Array[String]) -> void:
	var light: int = _index_starting(lines, "Line: light: reused from the light cache; inputs hash ")
	assert_true(light >= 0 and lines[light].length() == "Line: light: reused from the light cache; inputs hash ".length() + 64,
			"the light is reused, giving the hash:\n" + "\n".join(lines))
	for label: String in ["walkable", "grounded"]:
		assert_true(_index_starting(lines, "Line: sun split (%s): reused from the light cache; key " % label) >= 0,
				"the %s split is reused, giving its key" % label)


## The bytes of the data story 007's check compares, by file name.
func _data_bytes(folder: String) -> Dictionary[String, PackedByteArray]:
	var out: Dictionary[String, PackedByteArray] = {}
	for file_name: String in ["bake_mesh.res", "manifest.res", "map.png"]:
		out[file_name] = FileAccess.get_file_as_bytes(folder + "/" + file_name)
		assert_true(out[file_name].size() > 0, "%s/%s is written" % [folder, file_name])
	return out


## Writes the fixture's layout with the shrine mark `old_well` moved 1 m (a mark no geometry reads)
## and its id list to `OUT_ROOT/moved_src`; returns the folder.
func _moved_mark_sources() -> String:
	var folder: String = OUT_ROOT + "/moved_src"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var layout: String = FileAccess.get_file_as_string(SOURCES + "/layout.tscn")
	var moved: String = layout.replace("0, 0, 1, 1, 0, 2)", "0, 0, 1, 1, 0, 3)")
	assert_ne(moved, layout, "the shrine mark moved")
	var file: FileAccess = FileAccess.open(folder + "/layout.tscn", FileAccess.WRITE)
	file.store_string(moved)
	file.close()
	file = FileAccess.open(folder + "/ids.txt", FileAccess.WRITE)
	file.store_string(FileAccess.get_file_as_string(SOURCES + "/ids.txt"))
	file.close()
	return folder


func _load(path: String) -> Resource:
	if not FileAccess.file_exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func _id_lines(entries: Array[IdEntry]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for entry: IdEntry in entries:
		out.append("%s %s %s" % [entry.id, entry.status, entry.kind])
	return out


func _index_starting(lines: Array[String], prefix: String) -> int:
	for i: int in lines.size():
		if lines[i].begins_with(prefix):
			return i
	return -1


func _index_containing(lines: Array[String], part: String) -> int:
	for i: int in lines.size():
		if lines[i].contains(part):
			return i
	return -1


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
