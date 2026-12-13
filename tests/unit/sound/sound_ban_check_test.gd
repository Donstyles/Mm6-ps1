## Story 018: Sound's ban checks find each forbidden engine audio use planted outside the two
## allowed files (ADR-0012 Guidelines 1 to 3, Decision 8, the Alternatives; TR-sound-019).
##
## Runs `tools/ci/sound_check.sh` over fixture trees under `tests/fixtures/sound_bans/` and reads
## its exit code and output. Each line the check must report carries `# S01` ... `# S16`.
extends "res://tests/support/test_case.gd"

const PLANTED_COUNT: int = 16


## Runs the check over a path under `res://`; returns `{ "code": int, "out": String }`.
func _run_check(res_path: String) -> Dictionary:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/sound_check.sh")
	var root: String = ProjectSettings.globalize_path(res_path)
	var output: Array = []
	var code: int = OS.execute("bash", [script, root], output, true)
	return {"code": code, "out": String(output[0]) if output.size() > 0 else ""}


func _marker(index: int) -> String:
	return "# S%02d" % index


func test_each_planted_line_is_reported_once_with_file_and_line() -> void:
	var result: Dictionary = _run_check("res://tests/fixtures/sound_bans/planted")
	var out: String = result["out"]

	assert_ne(result["code"], 0)
	for index: int in range(1, PLANTED_COUNT + 1):
		var marker: String = _marker(index)
		assert_eq(out.count(marker), 1, "planted line %s reported %d times" % [marker, out.count(marker)])


func test_a_report_names_the_file_and_the_line_number() -> void:
	var out: String = _run_check("res://tests/fixtures/sound_bans/planted")["out"]

	assert_true(out.contains("gameplay/bad.gd:5:"), out)
	assert_true(out.contains("audio/voice_bus_pool.gd:6:"), out)


func test_the_two_home_files_are_not_exempt_from_the_never_anywhere_bans() -> void:
	var out: String = _run_check("res://tests/fixtures/sound_bans/planted")["out"]

	for index: int in range(11, 15):
		assert_true(out.contains(_marker(index)), "home file ban %s missed" % _marker(index))


func test_the_project_setting_is_reported() -> void:
	var out: String = _run_check("res://tests/fixtures/sound_bans/planted")["out"]

	assert_true(out.contains("[default_bus_layout setting]"), out)


func test_a_default_bus_layout_file_is_reported() -> void:
	var result: Dictionary = _run_check("res://tests/fixtures/sound_bans/layout_planted")

	assert_ne(result["code"], 0)
	assert_true(String(result["out"]).contains("default_bus_layout.tres"), result["out"])


func test_the_clean_tree_reports_nothing_and_exits_zero() -> void:
	var result: Dictionary = _run_check("res://tests/fixtures/sound_bans/clean")

	assert_eq(result["code"], 0, result["out"])
	assert_eq(result["out"], "")


func test_the_real_tree_passes() -> void:
	var result: Dictionary = _run_check("res://")

	assert_eq(result["code"], 0, result["out"])


func test_the_spine_check_runs_the_sound_check_on_the_same_root() -> void:
	var script: String = ProjectSettings.globalize_path("res://tools/ci/spine_check.sh")
	var root: String = ProjectSettings.globalize_path("res://tests/fixtures/sound_bans/planted")
	var output: Array = []

	var code: int = OS.execute("bash", [script, root], output, true)

	assert_ne(code, 0)
	assert_true(String(output[0]).contains(_marker(1)), String(output[0]))
