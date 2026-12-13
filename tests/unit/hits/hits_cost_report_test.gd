## Hits story 035 (TR-hits-019; GDD AC-47a, ADVISORY; ADR-0013 Decisions 3, 4 row 5, 8 (a), 10
## and 11): the advisory report the busy-frame timing prints. Every time here is supplied by the
## test, never measured: no test in this suite reads a clock or is handed `FrameTimer` (ADR-0013
## Decision 10). What is checked is the rule the story's wording sets: the report gives the
## container's figures against the proposed 0.5 ms and the named worst frame's allowance, says it
## awaits the reference machine, and exits 0 whatever the time; it fails only when what was timed
## was not AC-47's frame, or nothing was timed.
extends "res://tests/support/test_case.gd"

## A proposed budget and the named worst frame's factor, as the budget file gives them.
const BUDGET_MS: float = 0.5
const WORST_FACTOR: float = 4.0
## Five supplied frames, microseconds, out of order: mean 400, median (rank 3) 300, p95 (rank 5)
## 1000, worst 1000.
const FIVE_FRAMES: Array[int] = [300, 1000, 100, 400, 200]
## Frames whose mean (0.6 ms) is over the budget but whose worst (1.5 ms) is inside 4 x 0.5 ms.
const MEAN_OVER: Array[int] = [500, 600, 700, 400, 800, 1500, 300, 200, 300, 700]
## Frames whose worst (2.5 ms) is past the named worst frame's 2.0 ms, mean 0.34 ms.
const ONE_FRAME_PAST_WORST: Array[int] = [100, 100, 100, 100, 100, 100, 100, 100, 100, 2500]
## A tolerance for milliseconds worked from whole microseconds.
const MS_TOLERANCE: float = 0.000001


func _usec(values: Array[int]) -> PackedInt64Array:
	var out: PackedInt64Array = PackedInt64Array()
	for value: int in values:
		out.append(value)
	return out


func _report(values: Array[int], was_busiest: bool = true) -> HitsCostReport:
	return HitsCostReport.from_usec(_usec(values), BUDGET_MS, WORST_FACTOR, was_busiest)


# ---- The figures, by nearest rank (ADR-0013 Decision 9's statistics) ----

func test_supplied_frames_give_mean_median_p95_and_worst_by_nearest_rank() -> void:
	var report: HitsCostReport = _report(FIVE_FRAMES)
	assert_eq(report.frames, 5, "five frames counted")
	assert_almost_eq(report.mean_ms, 0.4, MS_TOLERANCE, "mean of 100..1000 us")
	assert_almost_eq(report.median_ms, 0.3, MS_TOLERANCE, "median: rank 3 of 5")
	assert_almost_eq(report.p95_ms, 1.0, MS_TOLERANCE, "p95: rank 5 of 5")
	assert_almost_eq(report.worst_ms, 1.0, MS_TOLERANCE, "worst")
	assert_almost_eq(report.worst_allowed_ms, BUDGET_MS * WORST_FACTOR, MS_TOLERANCE,
			"the named worst frame's allowance is the factor times the row")


func test_the_figures_do_not_reorder_the_frames_handed_in() -> void:
	var usec: PackedInt64Array = _usec(FIVE_FRAMES)
	HitsCostReport.from_usec(usec, BUDGET_MS, WORST_FACTOR, true)
	assert_eq(usec, _usec(FIVE_FRAMES), "the caller's frames are left as they were")


# ---- Advisory: a time never fails (ADR-0013 Decision 3) ----

func test_a_mean_under_the_budget_is_reported_under_and_exits_0() -> void:
	var report: HitsCostReport = _report(FIVE_FRAMES)
	assert_eq(report.mean_verdict(), HitsCostReport.UNDER, "0.4 ms is under 0.5 ms")
	assert_eq(report.exit_code(), HitsCostReport.EXIT_REPORTED, "exits 0")


func test_a_mean_over_the_budget_is_reported_over_and_still_exits_0() -> void:
	var report: HitsCostReport = _report(MEAN_OVER)
	assert_eq(report.mean_verdict(), HitsCostReport.OVER, "0.6 ms is over 0.5 ms")
	assert_eq(report.worst_verdict(), HitsCostReport.UNDER, "1.5 ms is inside the named worst frame")
	assert_eq(report.exit_code(), HitsCostReport.EXIT_REPORTED, "an advisory time never fails the run")
	assert_eq(HitsCostReport.EXIT_REPORTED, 0, "and the reported exit is 0")


func test_a_worst_frame_past_the_named_worst_frame_is_reported_over_and_still_exits_0() -> void:
	var report: HitsCostReport = _report(ONE_FRAME_PAST_WORST)
	assert_eq(report.mean_verdict(), HitsCostReport.UNDER, "the mean is under")
	assert_eq(report.worst_verdict(), HitsCostReport.OVER, "2.5 ms is past the named worst frame's 2.0 ms")
	assert_eq(report.exit_code(), HitsCostReport.EXIT_REPORTED, "an advisory time never fails the run")


# ---- What does fail: not AC-47's frame, or nothing timed ----

func test_a_frame_that_was_not_the_busiest_exits_1_whatever_its_time() -> void:
	var report: HitsCostReport = _report(FIVE_FRAMES, false)
	assert_eq(report.exit_code(), HitsCostReport.EXIT_NOT_MEASURED, "a time of the wrong frame is no measure")
	assert_true(report.line().contains(HitsCostReport.NOT_THE_FRAME), "and the line says why")


func test_no_frames_timed_exits_1() -> void:
	var report: HitsCostReport = HitsCostReport.from_usec(PackedInt64Array(), BUDGET_MS, WORST_FACTOR, true)
	assert_eq(report.frames, 0, "no frames")
	assert_eq(report.mean_ms, 0.0, "no mean")
	assert_eq(report.exit_code(), HitsCostReport.EXIT_NOT_MEASURED, "nothing timed is no measure")
	assert_true(report.line().contains(HitsCostReport.NOTHING_TIMED), "and the line says why")


# ---- The line (ADR-0013 Decision 11: "container", never "met") ----

func test_the_line_gives_every_figure_and_says_container_and_awaiting_the_reference_machine() -> void:
	var line: String = _report(MEAN_OVER).line()
	assert_true(line.begins_with(HitsCostReport.PREFIX), "one PERF line: %s" % line)
	assert_true(line.contains("mean 0.6000 ms"), "the mean: %s" % line)
	assert_true(line.contains("median 0.5000 ms"), "the median: %s" % line)
	assert_true(line.contains("p95 1.5000 ms"), "the p95: %s" % line)
	assert_true(line.contains("worst 1.5000 ms"), "the worst: %s" % line)
	assert_true(line.contains("over 10 frames"), "the frame count: %s" % line)
	assert_true(line.contains("0.50 ms"), "the budget: %s" % line)
	assert_true(line.contains("2.00 ms"), "the named worst frame's allowance: %s" % line)
	assert_true(line.contains(HitsCostReport.CONTAINER), "the figure is the container's: %s" % line)
	assert_true(line.contains(HitsCostReport.AWAITING), "and awaits the reference machine: %s" % line)
	assert_false(line.to_lower().contains(" met"), "a container time is never written met: %s" % line)
	assert_false(line.contains("PASS"), "nor pass: %s" % line)
