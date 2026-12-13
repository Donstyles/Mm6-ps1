## Frame-loop story 004: `project.godot` pins the physics settings so the engine's frame cap
## equals Game flow's `max_play_step` (ADR-0004 Decision 6, Guideline 3).
##
## Reads `project.godot` as a file: the file is the thing under test. `EXPECTED_MAX_FRAME_TIME`
## is `GameFlow.MAX_FRAME_TIME` (game-flow story 007 declares it; switch to the const then).
## The editor may rewrite `project.godot` and drop `;` comments: if it does, the citation of
## ADR-0004 moves to `tests/README.md`, and `_cited` below must then read that file.
extends "res://tests/support/test_case.gd"

const EXPECTED_MAX_FRAME_TIME: float = 1.0
const TICKS: String = "physics/common/physics_ticks_per_second"
const STEPS: String = "physics/common/max_physics_steps_per_frame"
const JITTER: String = "physics/common/physics_jitter_fix"


# Problems found in the project file at `path`; empty when the pins are right.
func _problems(path: String) -> Array[String]:
	var found: Array[String] = []
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK:
		found.append("cannot load " + path)
		return found
	var ticks: Variant = config.get_value("physics", "common/physics_ticks_per_second", null)
	var steps: Variant = config.get_value("physics", "common/max_physics_steps_per_frame", null)
	var jitter: Variant = config.get_value("physics", "common/physics_jitter_fix", null)
	if ticks != 60:
		found.append("ticks per second is %s, not 60" % str(ticks))
	if steps != 60:
		found.append("max steps per frame is %s, not 60" % str(steps))
	if typeof(jitter) != TYPE_FLOAT or jitter != 0.0:
		found.append("jitter fix is %s, not 0.0" % str(jitter))
	if ticks is int and steps is int and ticks > 0:
		var cap: float = float(steps) / float(ticks)
		if not is_equal_approx(cap, EXPECTED_MAX_FRAME_TIME):
			found.append("cap is %s s, not %s s" % [cap, EXPECTED_MAX_FRAME_TIME])
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	for key: String in ["common/physics_ticks_per_second", "common/max_physics_steps_per_frame",
			"common/physics_jitter_fix"]:
		if not _cited(lines, key):
			found.append("no ADR-0004 comment line above " + key)
	return found


# True when the line above `key`'s own line is a `;` comment naming ADR-0004.
func _cited(lines: PackedStringArray, key: String) -> bool:
	for i: int in lines.size():
		if lines[i].begins_with(key + "="):
			return i > 0 and lines[i - 1].begins_with(";") and lines[i - 1].contains("ADR-0004")
	return false


func test_project_pins_match_the_frame_cap() -> void:
	assert_eq(_problems("res://project.godot"), [] as Array[String])


func test_the_check_fails_on_a_copy_with_eight_steps() -> void:
	var found: Array[String] = _problems("res://tests/fixtures/frame/project_eight_steps.godot")

	assert_ne(found.size(), 0)
	assert_true(str(found).contains("max steps per frame is 8"), str(found))
	assert_true(str(found).contains("cap is 0.13"), str(found))


func test_the_setting_names_exist_in_this_engine() -> void:
	assert_true(ProjectSettings.has_setting(TICKS))
	assert_true(ProjectSettings.has_setting(STEPS))
	assert_true(ProjectSettings.has_setting(JITTER))
