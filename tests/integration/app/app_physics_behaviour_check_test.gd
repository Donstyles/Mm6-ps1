## Boot story 017 (TR-boot-014; architecture § 6.6, ADR-0010 Decision 15, ADR-0005 Decision 9):
## the physics behaviour check Boot runs last in stage 1. On the pinned project it passes, frees
## every RID it made and Boot goes on to Title. With query edge removal turned off in a test project
## (the real project seen through links, plus an `override.cfg`, since Jolt reads the setting once
## at start: a runtime `ProjectSettings` change was measured to make no difference on 4.7.2), Boot
## stops before frame 1 on the start-up failure screen, which names the check. Both run in a second
## engine process (story 012's child-process approach), so a leaked RID is reported at its exit.
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/app/app_physics_check_probe.tscn"
const _OFF_PROJECT: String = "edge_removal_off_project"
const _OVERRIDE: String = "[physics]\n\njolt_physics_3d/queries/use_enhanced_internal_edge_removal=false\n"
const _SKIPPED_ENTRIES: Array[String] = [".git", "override.cfg"]


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func test_the_project_names_jolt_and_sets_the_settings_the_check_rests_on() -> void:
	assert_eq(ProjectSettings.get_setting("physics/3d/physics_engine"), "Jolt Physics")
	assert_eq(ProjectSettings.get_setting("physics/3d/run_on_separate_thread"), false)
	assert_eq(ProjectSettings.get_setting(
			"physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal"), true)
	assert_eq(ProjectSettings.get_setting(
			"physics/jolt_physics_3d/queries/enable_ray_cast_face_index"), true)
	assert_eq(ProjectSettings.get_setting("navigation/world/map_use_async_iterations"), false)
	assert_eq(ProjectSettings.get_setting("navigation/world/region_use_async_iterations"), false)


func test_on_the_pinned_project_the_check_finds_no_difference() -> void:
	assert_eq(PhysicsBehaviourCheck.run(), "")


func test_on_the_pinned_project_boot_runs_the_check_frees_its_rids_and_goes_on_to_title() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	assert_true(lines.has("PROBE edge_removal=true"), "the pinned settings")
	assert_true(lines.has("PROBE check_alone=[]"), "the check found no difference")
	assert_true(lines.has("PROBE failure_screen=false"), "Boot did not stop")
	assert_true(lines.has("PROBE frame_loop=true"), "Boot went on to stage 12")
	assert_true(lines.has("PROBE top=title"), "and to Title")
	assert_true(lines.has("PROBE faults=0"))
	_assert_nothing_left(lines)


func test_with_edge_removal_off_boot_stops_before_frame_one_on_the_screen_naming_the_check() -> void:
	var project: String = _make_off_project()
	assert_false(project.is_empty(), "the test project was made")
	if project.is_empty():
		return
	var result: Dictionary = _run_in(project)
	_remove_off_project(project)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	assert_true(lines.has("PROBE edge_removal=false"), "the test project turned edge removal off")
	var alone: int = ProbeRun.index_of(lines, "PROBE check_alone=[%s: the step's contact normal"
			% PhysicsBehaviourCheck.CHECK_NAME)
	assert_ge(alone, 0, "the check saw the step's normal differ")
	assert_true(lines.has("PROBE failure_screen=true"), "Boot stopped on the start-up failure screen")
	assert_ge(ProbeRun.index_of(lines, "PROBE first_line=%s:" % PhysicsBehaviourCheck.CHECK_NAME), 0,
			"the screen names the check")
	assert_true(lines.has("PROBE frame_loop=false"), "no FrameLoop: frame 1 never comes")
	assert_true(lines.has("PROBE game_flow=false"), "no Game flow: no mode is entered")
	assert_true(lines.has("PROBE top=none"))
	assert_true(lines.has("PROBE faults=0"))
	_assert_nothing_left(lines)


func _assert_nothing_left(lines: Array[String]) -> void:
	for line: String in lines:
		assert_false(line.contains("leaked"), line)
		assert_false(line.begins_with("ERROR:"), line)
		assert_false(line.begins_with("SCRIPT ERROR"), line)


# The real project seen through one link per top-level entry, plus an `override.cfg` turning query
# edge removal off, under the runner's throwaway user folder. Returns its path, or "" on a failure.
func _make_off_project() -> String:
	var user_root: String = OS.get_environment("TEST_USER_ROOT")
	if user_root.is_empty():
		fail("TEST_USER_ROOT is not set: run the suite through tests/run.sh")
		return ""
	var project: String = user_root.path_join(_OFF_PROJECT)
	if DirAccess.make_dir_recursive_absolute(project) != OK:
		return ""
	var real_root: String = ProjectSettings.globalize_path("res://").trim_suffix("/")
	var real: DirAccess = DirAccess.open(real_root)
	if real == null:
		return ""
	real.include_hidden = true
	var entries: PackedStringArray = real.get_directories()
	entries.append_array(real.get_files())
	for entry: String in entries:
		if _SKIPPED_ENTRIES.has(entry):
			continue
		if real.create_link(real_root.path_join(entry), project.path_join(entry)) != OK:
			return ""
	var override: FileAccess = FileAccess.open(project.path_join("override.cfg"), FileAccess.WRITE)
	if override == null:
		return ""
	override.store_string(_OVERRIDE)
	override.close()
	return project


# Removes the links (never what they point at: `rm` without `-r` takes a link away) and the folder.
func _remove_off_project(project: String) -> void:
	var dir: DirAccess = DirAccess.open(project)
	if dir == null:
		return
	dir.include_hidden = true
	var paths: Array[String] = []
	for entry: String in dir.get_directories():
		paths.append(project.path_join(entry))
	for entry: String in dir.get_files():
		paths.append(project.path_join(entry))
	var out: Array = []
	OS.execute("rm", ["-f"] + paths, out, true)
	DirAccess.remove_absolute(project)


# `ProbeRun.run` on `project` in place of this one.
func _run_in(project: String) -> Dictionary:
	var out: Array = []
	var args: Array[String] = [ProbeRun.LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps",
			"60", "--path", project, _PROBE]
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}
