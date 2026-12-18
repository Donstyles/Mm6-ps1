## Place pipeline story 089: the bake report watches the cold-bake budget (ADR-0001 Amendment
## 2026-12-14 (d), 60 s for a place of gate court's size). The budget and the watch line are knobs
## in `place_bake_knobs.json`; the report names the budget and the share of it the steps used, and
## warns (never fails) when the steps pass the watch line.
extends "res://tests/support/test_case.gd"

## The figures as the bake's file holds them (the story's boundary values).
const BUDGET: int = 60
const WARN: int = 80
## One second, in microseconds.
const SECOND: int = 1000000


func test_the_knobs_file_holds_a_60_s_budget_and_an_80_percent_watch_line() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	assert_true(problems.is_empty(), str(problems))
	assert_not_null(knobs)
	if knobs != null:
		assert_eq(knobs.cold_bake_budget_seconds, BUDGET)
		assert_eq(knobs.cold_bake_warn_percent, WARN)


func test_a_watch_line_over_100_percent_is_refused() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.from_dict(_row(BUDGET, 101), problems)
	assert_null(knobs)
	assert_eq(problems.size(), 1, str(problems))
	if problems.size() == 1:
		assert_true(problems[0].contains("'cold_bake_warn_percent'"), problems[0])


func test_a_missing_budget_is_refused() -> void:
	var row: Dictionary = _row(BUDGET, WARN)
	row.erase("cold_bake_budget_seconds")
	var problems: PackedStringArray = PackedStringArray()
	assert_null(PlaceBakeKnobs.from_dict(row, problems))
	assert_eq(problems.size(), 1, str(problems))


func test_steps_under_the_watch_line_get_the_budget_line_and_no_warning() -> void:
	var report: BakeReport = _report([20 * SECOND, 10 * SECOND])
	report.watch_budget(BUDGET, WARN)
	assert_eq(report.lines.size(), 1, str(report.lines))
	if report.lines.size() == 1:
		assert_true(report.lines[0].begins_with("cold-bake budget: steps took 30.000 s, 50.0 % of 60 s"), report.lines[0])
	assert_true(report.warnings.is_empty(), str(report.warnings))
	assert_false(report.failed())


func test_steps_exactly_at_the_watch_line_are_not_warned() -> void:
	var report: BakeReport = _report([48 * SECOND])
	report.watch_budget(BUDGET, WARN)
	assert_true(report.warnings.is_empty(), str(report.warnings))


func test_steps_past_the_watch_line_warn_and_never_fail() -> void:
	var report: BakeReport = _report([48 * SECOND, 1])
	report.watch_budget(BUDGET, WARN)
	assert_eq(report.warnings.size(), 1, str(report.warnings))
	if report.warnings.size() == 1:
		assert_true(report.warnings[0].contains("over the 80 % watch line"), report.warnings[0])
	assert_false(report.failed())
	var over: BakeReport = _report([61 * SECOND])
	over.watch_budget(BUDGET, WARN)
	assert_eq(over.warnings.size(), 1, "past the budget itself is still a warning")
	assert_false(over.failed())


func test_the_budget_line_is_in_the_report_text() -> void:
	var report: BakeReport = _report([30 * SECOND])
	report.watch_budget(BUDGET, WARN)
	assert_true(report.text().contains("Line: cold-bake budget: steps took 30.000 s, 50.0 % of 60 s"), report.text())


# --- fixtures -----------------------------------------------------------------------------------

func _report(usec: Array[int]) -> BakeReport:
	var report: BakeReport = BakeReport.new()
	for i: int in usec.size():
		report.add_step(StringName("step_%d" % i), usec[i])
	return report


func _row(budget: int, warn: int) -> Dictionary:
	return {"cell_size": 64, "collision_chunk_max": 2500, "place_collision_triangles_max": 1000000,
			"cold_bake_budget_seconds": budget, "cold_bake_warn_percent": warn, "ladders_traversable": false, "place_pieces_max": 4096,
			"puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}
