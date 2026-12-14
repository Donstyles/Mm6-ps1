## Place pipeline story 007: `tools/bake_place.gd` runs the bake's steps in Decision 6's order
## under Jolt, prints its report and exits nonzero on any error, naming the cause, and the same
## sources baked twice give the same data (ADR-0001 Decisions 6, 7 and 14, "The bake's own rays";
## Implementation Guidelines).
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
			assert_true(lines[found].ends_with(" ms"), "with its time: " + lines[found])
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
