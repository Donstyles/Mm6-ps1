## Place-pipeline story 084, lead ruling 5: `LoadPlaceTask` and `LeavePlaceTask` hold World
## structure as `Object` and keep their own copies of `WorldStructure.LOG_TAG` and
## `WorldStructure.FreeMode.SILENT`, so neither names the class that makes it (the class-name loop
## trap in tests/README.md). This suite holds each copy equal to World structure's own value, and
## checks that neither task file names `WorldStructure` outside its comments.
##
## The scripts are read by path through their constant maps, so this suite names none of the
## three classes either.
extends "res://tests/support/test_case.gd"

const WORLD_PATH: String = "res://src/world/world_structure.gd"
const LOAD_PATH: String = "res://src/world/load_place_task.gd"
const LEAVE_PATH: String = "res://src/world/leave_place_task.gd"
const CLASS_NAME: String = "WorldStructure"


# The script's constants by name, read through the loaded script.
func _constants(path: String) -> Dictionary:
	var script: Script = load(path) as Script
	if script == null:
		return {}
	return script.get_script_constant_map()


# World structure's `FreeMode.SILENT`; -1 when the enum or the key is missing.
func _world_silent() -> int:
	var modes: Variant = _constants(WORLD_PATH).get("FreeMode", {})
	if typeof(modes) != TYPE_DICTIONARY:
		return -1
	return int((modes as Dictionary).get("SILENT", -1))


# The lines of `path` that name `CLASS_NAME` once comments are cut off (a `#` outside a string).
func _code_lines_naming_class(path: String) -> Array[String]:
	var found: Array[String] = []
	var text: String = FileAccess.get_file_as_string(path)
	var number: int = 0
	for line: String in text.split("\n"):
		number += 1
		var hash_at: int = line.find("#")
		var code: String = line if hash_at < 0 else line.substr(0, hash_at)
		if code.contains(CLASS_NAME):
			found.append("%s:%d" % [path, number])
	return found


func test_load_task_log_tag_equals_world_structure_log_tag() -> void:
	var world_tag: Variant = _constants(WORLD_PATH).get("LOG_TAG", null)
	var task_tag: Variant = _constants(LOAD_PATH).get("LOG_TAG", null)
	assert_not_null(world_tag, "world_structure.gd has a LOG_TAG")
	assert_eq(task_tag, world_tag, "LoadPlaceTask.LOG_TAG equals WorldStructure.LOG_TAG")


func test_load_task_free_silent_equals_world_structure_silent_mode() -> void:
	var task_silent: Variant = _constants(LOAD_PATH).get("FREE_SILENT", null)
	assert_ne(_world_silent(), -1, "world_structure.gd has FreeMode.SILENT")
	assert_eq(task_silent, _world_silent(), "LoadPlaceTask.FREE_SILENT equals WorldStructure.FreeMode.SILENT")


func test_leave_task_free_silent_equals_world_structure_silent_mode() -> void:
	var task_silent: Variant = _constants(LEAVE_PATH).get("FREE_SILENT", null)
	assert_ne(_world_silent(), -1, "world_structure.gd has FreeMode.SILENT")
	assert_eq(task_silent, _world_silent(), "LeavePlaceTask.FREE_SILENT equals WorldStructure.FreeMode.SILENT")


func test_task_files_name_no_world_structure_class_in_code() -> void:
	var found: Array[String] = []
	found.append_array(_code_lines_naming_class(LOAD_PATH))
	found.append_array(_code_lines_naming_class(LEAVE_PATH))
	assert_eq(found, [] as Array[String], "the task files name WorldStructure only in comments")
