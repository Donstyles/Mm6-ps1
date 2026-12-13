## Settings story 017 (TR-settings-017): the ban check finds every planted settings breach and
## passes a clean tree (ADR-0015 Guidelines 1 and 5 and the Alternatives' bans).
##
## Runs `tools/ci/spine_check.sh` over `tests/fixtures/spine/settings_planted/`. Each line the check
## must report carries a marker `# S01` to `# S08`; a line it must leave alone carries `# OK`.
extends "res://tests/support/test_case.gd"

const PLANTED_COUNT: int = 8


func _run_check(tree: String) -> Dictionary:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var root: String = ProjectSettings.globalize_path("res://tests/fixtures/spine/" + tree)
	var output: Array = []
	var code: int = OS.execute("bash", [script, root], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func test_planted_settings_tree_reports_every_planted_line_and_exits_one() -> void:
	var result: Dictionary = _run_check("settings_planted")
	var out: String = result["out"]

	assert_eq(result["code"], 1)
	for index: int in range(1, PLANTED_COUNT + 1):
		assert_true(out.contains("# S%02d" % index), "planted line S%02d not reported" % index)


func test_planted_settings_lines_each_appear_under_a_label() -> void:
	var out: String = _run_check("settings_planted")["out"]

	assert_true(out.contains("[option files outside settings]"))
	assert_true(out.contains("[absolute user path]"))
	assert_true(out.contains("[ConfigFile or file copy]"))
	assert_true(out.contains("[persistence names Settings]"))
	assert_true(out.contains("[settings names persistence]"))


func test_planted_settings_tree_leaves_the_settings_folder_and_other_names_alone() -> void:
	var out: String = _run_check("settings_planted")["out"]

	assert_false(out.contains("# OK"), "a line that is allowed was reported:\n" + out)


func test_the_real_tree_passes_the_settings_checks() -> void:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var output: Array = []

	var code: int = OS.execute("bash", [script, ProjectSettings.globalize_path("res://")], output, true)

	assert_eq(code, 0, String(output[0]))
