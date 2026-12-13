## Story 007: the ban check finds every planted line and passes a clean tree
## (ADR-0005 Validation 6, Implementation Guideline 1).
##
## Runs `tools/ci/spine_check.sh` over fixture trees under `tests/fixtures/spine/` and reads its
## exit code and output. Every line the check must report carries a marker `# P01` ... `# P46`;
## a line in an exempt folder that it must leave alone carries `# OK`.
extends "res://tests/support/test_case.gd"

const PLANTED_COUNT: int = 46


## Runs the check over one fixture tree; returns `{ "code": int, "out": String }`.
func _run_check(tree: String) -> Dictionary:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var root: String = ProjectSettings.globalize_path("res://tests/fixtures/spine/" + tree)
	var output: Array = []
	var code: int = OS.execute("bash", [script, root], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func _marker(index: int) -> String:
	return "# P%02d" % index


func test_planted_tree_reports_every_planted_line_and_exits_non_zero() -> void:
	var result: Dictionary = _run_check("planted")
	var out: String = result["out"]

	assert_ne(result["code"], 0)
	for index: int in range(1, PLANTED_COUNT + 1):
		assert_true(out.contains(_marker(index)), "planted line %s not reported" % _marker(index))


func test_planted_tree_reports_the_project_file_faults() -> void:
	var out: String = _run_check("planted")["out"]

	assert_true(out.contains("[autoload]"))
	assert_true(out.contains("[untyped_declaration]"))


func test_planted_tree_does_not_report_lines_in_exempt_folders() -> void:
	var out: String = _run_check("planted")["out"]

	assert_false(out.contains("# OK"), "an exempt line was reported:\n" + out)


func test_clean_tree_reports_nothing_and_exits_zero() -> void:
	var result: Dictionary = _run_check("clean")

	assert_eq(result["code"], 0)
	assert_eq(result["out"], "")


func test_project_without_untyped_declaration_setting_fails_alone() -> void:
	var result: Dictionary = _run_check("no_untyped")

	assert_ne(result["code"], 0)
	assert_true(String(result["out"]).contains("[untyped_declaration]"))
	assert_false(String(result["out"]).contains("[autoload]"))


func test_the_real_tree_passes() -> void:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var root: String = ProjectSettings.globalize_path("res://")
	var output: Array = []

	var code: int = OS.execute("bash", [script, root], output, true)

	assert_eq(code, 0, String(output[0]))


const FRAME_PLANTED_COUNT: int = 25


func test_frame_planted_tree_reports_every_planted_line_and_exits_non_zero() -> void:
	var result: Dictionary = _run_check("frame_planted")
	var out: String = result["out"]

	assert_ne(result["code"], 0)
	for index: int in range(1, FRAME_PLANTED_COUNT + 1):
		assert_true(out.contains("# F%02d" % index) or out.contains("F%02d" % index),
				"planted line F%02d not reported" % index)


func test_frame_planted_tree_leaves_exempt_lines_alone() -> void:
	var out: String = _run_check("frame_planted")["out"]

	assert_false(out.contains("# OK"), "an exempt line was reported:\n" + out)


func test_frame_planted_lines_each_appear_under_a_label() -> void:
	var out: String = _run_check("frame_planted")["out"]

	assert_true(out.contains("[_process outside FrameLoop]"))
	assert_true(out.contains("[_physics_process]"))
	assert_true(out.contains("[machine time]"))
	assert_true(out.contains("[Time.get_ticks outside FrameTimer]"))
	assert_true(out.contains("[engine deferral]"))
	assert_true(out.contains("[CONNECT_DEFERRED]"))
	assert_true(out.contains("[shader or resource time]"))


# ---- Events story 011: the event rules (ADR-0006 Decisions 3, 5 and 8) ----

const EVENT_PLANTED_COUNT: int = 17
const EVENT_LABELS: Array[String] = ["[drain or enter_phase outside core/frame]", "[connect flag]",
		"[emit_signal]", "[connect outside app]", "[handler does more than record or defer]"]


func test_event_planted_tree_reports_every_planted_line_and_exits_non_zero() -> void:
	var result: Dictionary = _run_check("events_planted")
	var out: String = result["out"]

	assert_ne(result["code"], 0)
	for index: int in range(1, EVENT_PLANTED_COUNT + 1):
		assert_true(out.contains("# E%02d" % index), "planted line E%02d not reported" % index)


func test_event_planted_lines_appear_under_their_labels() -> void:
	var out: String = _run_check("events_planted")["out"]

	for label: String in EVENT_LABELS:
		assert_true(out.contains(label), label)
	assert_true(_under(out, "[drain or enter_phase outside core/frame]", "# E01"))
	assert_true(_under(out, "[drain or enter_phase outside core/frame]", "# E02"))
	assert_true(_under(out, "[connect flag]", "# E03"))
	assert_true(_under(out, "[emit_signal]", "# E04"))
	assert_true(_under(out, "[connect outside app]", "# E05"))
	for index: int in range(6, EVENT_PLANTED_COUNT + 1):
		assert_true(_under(out, "[handler does more than record or defer]", "# E%02d" % index), "E%02d" % index)


func test_event_planted_tree_passes_recording_and_deferring_handlers_and_exempt_folders() -> void:
	var out: String = _run_check("events_planted")["out"]

	assert_false(out.contains("# OK"), "an exempt or clean line was reported:\n" + out)


func test_the_clean_tree_and_the_real_src_pass_the_event_rules() -> void:
	var clean: Dictionary = _run_check("clean")

	assert_eq(clean["code"], 0)
	for label: String in EVENT_LABELS:
		assert_false(String(clean["out"]).contains(label), label)


# True when the line holding `marker` is printed after `label` and before the next label.
func _under(out: String, label: String, marker: String) -> bool:
	var start: int = out.find(label)
	if start < 0:
		return false
	var next: int = out.find("\n[", start + 1)
	var section: String = out.substr(start, next - start if next >= 0 else -1)
	return section.contains(marker)
