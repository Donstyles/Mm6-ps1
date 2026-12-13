## World-state story 002 (ADR-0003 Decision 9; Validation Criterion 9, its CI half): save code
## names only the engine members Decision 9 allows. Runs `tools/ci/persistence_call_check.sh`
## over `tests/fixtures/persistence_planted/`: every line marked `# Pnn` in the planted tree must be
## reported with its file and line number, and nothing else; the clean tree and the real tree pass.
extends "res://tests/support/test_case.gd"

const SCRIPT_PATH: String = "res://tools/ci/persistence_call_check.sh"
const FIXTURES: String = "res://tests/fixtures/persistence_planted/"
const PLANTED_FILE: String = "planted/src/persistence/planted.gd"
## Decision 9's 30 barred names, the four lines the story names, and five more forms (P35-P39).
const PLANTED_COUNT: int = 39


func _run_check(root: String) -> Dictionary:
	var output: Array = []
	var code: int = OS.execute("bash",
			[ProjectSettings.globalize_path(SCRIPT_PATH), ProjectSettings.globalize_path(root)],
			output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


## The line numbers of the planted file whose text carries a `# Pnn` marker.
func _planted_lines() -> Array[int]:
	var numbers: Array[int] = []
	var lines: PackedStringArray = FileAccess.get_file_as_string(FIXTURES + PLANTED_FILE).split("\n")
	for index: int in lines.size():
		if lines[index].contains("  # P"):
			numbers.append(index + 1)
	return numbers


func _reported_lines(out: String) -> Array[String]:
	var reported: Array[String] = []
	for line: String in out.split("\n"):
		if line.contains(".gd:"):
			reported.append(line)
	return reported


func test_planted_tree_exits_non_zero_and_names_every_planted_line() -> void:
	var planted: Array[int] = _planted_lines()

	var result: Dictionary = _run_check(FIXTURES + "planted")
	var out: String = result["out"]

	assert_eq(planted.size(), PLANTED_COUNT, "fixture markers")
	assert_ne(result["code"], 0)
	for number: int in planted:
		assert_true(out.contains("planted.gd:%d:" % number),
				"planted line %d not reported:\n%s" % [number, out])


func test_planted_tree_reports_only_the_planted_lines() -> void:
	var result: Dictionary = _run_check(FIXTURES + "planted")

	var reported: Array[String] = _reported_lines(result["out"])

	assert_eq(reported.size(), PLANTED_COUNT, "reported lines:\n" + result["out"])
	for line: String in reported:
		assert_true(line.contains("# P"), "an unmarked line was reported: " + line)


func test_hash_in_string_does_not_hide_barred_call_after_it() -> void:
	var result: Dictionary = _run_check(FIXTURES + "planted")

	assert_true(String(result["out"]).contains("bytes_to_var(x)  # P34"), result["out"])


func test_clean_tree_exits_zero_and_flags_nothing() -> void:
	var result: Dictionary = _run_check(FIXTURES + "clean")

	assert_eq(result["code"], 0, result["out"])
	assert_eq(_reported_lines(result["out"]), [] as Array[String])


func test_real_persistence_folder_passes() -> void:
	var result: Dictionary = _run_check("res://")

	assert_eq(result["code"], 0, result["out"])
	assert_eq(_reported_lines(result["out"]), [] as Array[String])
