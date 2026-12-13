## World queries story 015 (ADR-0010 Guideline 7, Validation 16; control manifest Core, World
## queries "Forbidden"): no source file outside `src/core/world_query/`, `src/core/nav_query/` and
## `src/world/` names the physics or navigation servers or the direct space state, so gameplay
## modules reach the world only through `WorldQuery`, `NavQuery` and the registry.
##
## Two checks hold the line and agree: this suite walks `res://src/` with `DirAccess` (comments
## count, so a doc comment may not name them either), and `tools/ci/world_query_check.sh`, run by
## `tools/ci/spine_check.sh`, greps the same tree in CI. A scratch file under `src/gameplay/`,
## made and removed by the test, must fail both, named. It holds comments only, so nothing could
## parse it as code; it is removed in `before_each` too, in case an earlier run stopped midway.
extends "res://tests/support/test_case.gd"

## The names Guideline 7 forbids outside the three folders.
const NAMES: Array[String] = ["PhysicsServer3D", "NavigationServer3D", "PhysicsDirectSpaceState3D"]
## The folders that may name them (Guideline 7).
const ALLOWED_FOLDERS: Array[String] = [
	"res://src/core/world_query/",
	"res://src/core/nav_query/",
	"res://src/world/",
]
## Single files outside those folders that may name them, each with its reason. Kept in step with
## the CI check (`test_the_ci_check_allows_the_same_files_by_name`).
const ALLOWED_FILES: Dictionary[String, String] = {
	"res://src/app/physics_behaviour_check.gd": "Boot story 017's physics behaviour check runs "
			+ "server bodies and queries in a scratch space at Boot stage 1 (architecture section "
			+ "6.6, ADR-0010 Decision 15); allowed by name (world-queries EPIC lead ruling 6).",
}
## The CI check, and the scratch file the tests plant.
const CHECK: String = "res://tools/ci/world_query_check.sh"
const SCRATCH: String = "res://src/gameplay/world_query_engine_names_scratch.gd"
## The scratch file's lines: one per name, each a comment (a comment counts).
const SCRATCH_TEXT: String = "## Names PhysicsServer3D in a doc comment.\n" \
		+ "# var maps: NavigationServer3D\n# var state: PhysicsDirectSpaceState3D\n"


func before_each() -> void:
	_remove_scratch()


func after_each() -> void:
	_remove_scratch()


func _remove_scratch() -> void:
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))


func _plant_scratch() -> void:
	var file: FileAccess = FileAccess.open(SCRATCH, FileAccess.WRITE)
	file.store_string(SCRATCH_TEXT)
	file.close()


# Every `.gd` file under `dir`, depth first, sorted, as `res://` paths.
func _gd_files(dir: String, out: Array[String]) -> void:
	var files: PackedStringArray = DirAccess.get_files_at(dir)
	files.sort()
	for file_name: String in files:
		if file_name.ends_with(".gd"):
			out.append(dir + file_name)
	var subs: PackedStringArray = DirAccess.get_directories_at(dir)
	subs.sort()
	for sub: String in subs:
		_gd_files(dir + sub + "/", out)


func _allowed(path: String) -> bool:
	if ALLOWED_FILES.has(path):
		return true
	for folder: String in ALLOWED_FOLDERS:
		if path.begins_with(folder):
			return true
	return false


# Every `path:line: text` under `res://src/` outside the allowed folders and files that names one
# of `NAMES` as a whole word.
func _scan() -> Array[String]:
	var found: Array[String] = []
	var regex: RegEx = RegEx.create_from_string("\\b(" + "|".join(NAMES) + ")\\b")
	var files: Array[String] = []
	_gd_files("res://src/", files)
	for path: String in files:
		if _allowed(path):
			continue
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for index: int in lines.size():
			if regex.search(lines[index]) != null:
				found.append("%s:%d: %s" % [path, index + 1, lines[index].strip_edges()])
	return found


func _run_check() -> Dictionary:
	var output: Array = []
	var code: int = OS.execute("bash", [ProjectSettings.globalize_path(CHECK),
			ProjectSettings.globalize_path("res://")], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


# --- AC 1: the tree passes ---------------------------------------------------------------------

func test_the_source_tree_names_no_engine_server_outside_the_three_folders() -> void:
	var found: Array[String] = _scan()

	assert_eq(found.size(), 0, "named outside the three folders:\n" + "\n".join(found))


func test_the_ci_check_passes_the_source_tree() -> void:
	var result: Dictionary = _run_check()

	assert_eq(result["code"], 0, result["out"])


# --- AC 1: a scratch file under src/gameplay/ fails, named ----------------------------------------

func test_a_scratch_file_under_gameplay_naming_the_servers_fails_the_walk_naming_it() -> void:
	_plant_scratch()

	var found: Array[String] = _scan()

	assert_eq(found.size(), NAMES.size(), "one line per name, comments included:\n"
			+ "\n".join(found))
	for line: String in found:
		assert_true(line.begins_with(SCRATCH + ":"), "the scratch file is named: " + line)


func test_a_scratch_file_under_gameplay_naming_the_servers_fails_the_ci_check_naming_it() -> void:
	_plant_scratch()

	var result: Dictionary = _run_check()
	var out: String = result["out"]

	assert_eq(result["code"], 1, "the check fails:\n" + out)
	assert_eq(out.count("src/gameplay/world_query_engine_names_scratch.gd:"), NAMES.size(),
			"each line named once:\n" + out)


func test_the_scratch_file_is_gone_after_the_test() -> void:
	_plant_scratch()
	_remove_scratch()

	assert_false(FileAccess.file_exists(SCRATCH), "removed")


# --- The allowed list ---------------------------------------------------------------------------

func test_each_allowed_file_has_a_reason() -> void:
	for path: String in ALLOWED_FILES:
		assert_true(ALLOWED_FILES[path].length() > 0, "a reason for " + path)


func test_the_ci_check_allows_the_same_files_by_name() -> void:
	var script: String = FileAccess.get_file_as_string(CHECK)

	for path: String in ALLOWED_FILES:
		assert_true(script.contains(path.trim_prefix("res://")), "the check allows " + path)
	for folder: String in ALLOWED_FOLDERS:
		assert_true(script.contains(folder.trim_prefix("res://")), "the check allows " + folder)


func test_spine_check_runs_the_world_query_check() -> void:
	var spine: String = FileAccess.get_file_as_string("res://tools/ci/spine_check.sh")

	assert_true(spine.contains("world_query_check.sh"), "spine_check.sh runs it")
