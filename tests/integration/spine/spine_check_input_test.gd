## Input story 030 (TR-input-002; GDD rule 2, AC-02; ADR-0009 Guidelines 1 to 3, Validation 21): the
## ban check finds every planted read of a device outside Input and passes the real tree.
##
## Runs `tools/ci/spine_check.sh` (which runs `tools/ci/input_check.sh`) over
## `tests/fixtures/spine/input_planted/`. Each line the check must report carries a marker `# I01`
## to `# I16`; a line it must leave alone carries `# OK`.
extends "res://tests/support/test_case.gd"

const PLANTED_COUNT: int = 16
const LABELS: Array[String] = [
	"[_input outside InputReader]",
	"[engine input callback outside InputReader]",
	"[InputMap]",
	"[Input action query]",
	"[Input buffering]",
	"[Input.parse_input_event]",
	"[mouse_mode write outside EngineInputHost]",
	"[Input outside EngineInputHost]",
	"[device compared with 0]",
]


func _run_check(root: String) -> Dictionary:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var output: Array = []
	var code: int = OS.execute("bash", [script, ProjectSettings.globalize_path(root)], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func test_planted_input_tree_reports_every_planted_line_once_and_exits_one() -> void:
	var result: Dictionary = _run_check("res://tests/fixtures/spine/input_planted")
	var out: String = result["out"]

	assert_eq(result["code"], 1)
	for index: int in range(1, PLANTED_COUNT + 1):
		var marker: String = "# I%02d" % index
		assert_eq(out.count(marker), 1, "planted line %s reported once:\n%s" % [marker, out])


func test_planted_input_lines_each_appear_under_a_label() -> void:
	var out: String = _run_check("res://tests/fixtures/spine/input_planted")["out"]

	for label: String in LABELS:
		assert_true(out.contains(label), "no %s in:\n%s" % [label, out])


func test_planted_input_tree_leaves_the_reader_the_host_and_engine_names_alone() -> void:
	var out: String = _run_check("res://tests/fixtures/spine/input_planted")["out"]

	assert_false(out.contains("# OK"), "a line that is allowed was reported:\n" + out)


func test_the_real_tree_passes_the_input_checks() -> void:
	var result: Dictionary = _run_check("res://")

	assert_eq(result["code"], 0, result["out"])
