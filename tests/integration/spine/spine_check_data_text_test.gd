## Story 015: the ban check finds every planted data and text breach and passes a clean tree
## (ADR-0007 Implementation Guidelines, CI greps).
##
## Runs `tools/ci/spine_check.sh` over `tests/fixtures/spine/data_text_planted/`. Each line the check
## must report carries a marker `# D01` to `# D06`; a line it must leave alone carries `# OK`.
extends "res://tests/support/test_case.gd"

const PLANTED_COUNT: int = 6


func _run_check(tree: String) -> Dictionary:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var root: String = ProjectSettings.globalize_path("res://tests/fixtures/spine/" + tree)
	var output: Array = []
	var code: int = OS.execute("bash", [script, root], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func test_planted_data_and_text_tree_reports_every_planted_line_and_exits_one() -> void:
	var result: Dictionary = _run_check("data_text_planted")
	var out: String = result["out"]

	assert_eq(result["code"], 1)
	for index: int in range(1, PLANTED_COUNT + 1):
		assert_true(out.contains("# D%02d" % index), "planted line D%02d not reported" % index)


func test_planted_data_and_text_lines_each_appear_under_a_label() -> void:
	var out: String = _run_check("data_text_planted")["out"]

	assert_true(out.contains("[JSON.parse_string]"))
	assert_true(out.contains("[JSON.to_native outside persistence]"))
	assert_true(out.contains("[engine translation]"))
	assert_true(out.contains("[json loaded as a resource]"))
	assert_true(out.contains("[_sealed outside a record file]"))


func test_planted_data_and_text_tree_leaves_longer_names_persistence_and_record_files_alone() -> void:
	var out: String = _run_check("data_text_planted")["out"]

	assert_false(out.contains("# OK"), "a line that is allowed was reported:\n" + out)


func test_the_real_tree_passes_the_data_and_text_checks() -> void:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var output: Array = []

	var code: int = OS.execute("bash", [script, ProjectSettings.globalize_path("res://")], output, true)

	assert_eq(code, 0, String(output[0]))
