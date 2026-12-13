## Hits story 035 (TR-hits-019; GDD AC-47a, ADVISORY; ADR-0013 Decisions 3, 4 row 5, 8 (a), 9, 10
## and 11): the figures and the one line the busy-frame timing prints. Pure: it is handed the
## frames' microseconds and never reads a clock, so `tests/unit/hits/hits_cost_report_test.gd`
## checks it with supplied numbers.
##
## Advisory (Decision 3, "a proposed time never blocks"): the exit code never depends on a time.
## It is 1 only when what was timed was not AC-47's frame, or nothing was timed, since then the
## figure measures nothing. The mean is judged against the row (Decision 4: "a row is a mean over
## a scene"); the worst frame against the named worst frame's allowance, the row times
## `named_worst_frame_factor` (Decision 8 (a): Hits' 512 sight rays). A container figure is written
## "container" and "ADVISORY: awaiting the reference machine", never "met" (Decision 11).
class_name HitsCostReport
extends RefCounted

## The line's opening, as `flow_cost_perf.gd`'s "PERF flow_cost:".
const PREFIX: String = "PERF hits_busy_frame:"
## A figure at or under its limit.
const UNDER: String = "UNDER"
## A figure over its limit; a note, never a failure.
const OVER: String = "OVER (advisory)"
## Where the figure was taken (Decision 11's word).
const CONTAINER: String = "container"
## Decision 11's closing words for a time criterion with no benchmark file yet.
const AWAITING: String = "ADVISORY: awaiting the reference machine"
## Why a run is no measure: the frame timed was not AC-47's.
const NOT_THE_FRAME: String = "NOT MEASURED: the frame timed was not AC-47's frame"
## Why a run is no measure: no frame was timed.
const NOTHING_TIMED: String = "NOT MEASURED: nothing timed"
## The exit of a run that measured AC-47's frame, whatever its time.
const EXIT_REPORTED: int = 0
## The exit of a run that measured nothing.
const EXIT_NOT_MEASURED: int = 1
## Nearest-rank fractions (Decision 9's statistics).
const MEDIAN: float = 0.5
const P95: float = 0.95
## Microseconds in a millisecond.
const USEC_PER_MS: float = 1000.0

## Frames timed.
var frames: int = 0
## Mean of the frames, ms.
var mean_ms: float = 0.0
## Median by nearest rank, ms.
var median_ms: float = 0.0
## 95th percentile by nearest rank, ms.
var p95_ms: float = 0.0
## The slowest frame, ms.
var worst_ms: float = 0.0
## The proposed row, ms (ADR-0013 Decision 4 row 5).
var budget_ms: float = 0.0
## The named worst frame's allowance, ms: the row times the factor.
var worst_allowed_ms: float = 0.0
## Whether every timed frame was AC-47's.
var was_busiest: bool = false


## Works out the figures of `usec` (each frame's Hits time in microseconds; left unchanged)
## against `row_ms` and the named worst frame's `worst_factor`. `frame_was_busiest`: every timed
## frame did AC-47's work.
static func from_usec(usec: PackedInt64Array, row_ms: float, worst_factor: float,
		frame_was_busiest: bool) -> HitsCostReport:
	var report: HitsCostReport = HitsCostReport.new()
	report.frames = usec.size()
	report.budget_ms = row_ms
	report.worst_allowed_ms = row_ms * worst_factor
	report.was_busiest = frame_was_busiest
	if usec.is_empty():
		return report
	var sorted: PackedInt64Array = usec.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	report.mean_ms = float(total) / float(sorted.size()) / USEC_PER_MS
	report.median_ms = nearest_rank_ms(sorted, MEDIAN)
	report.p95_ms = nearest_rank_ms(sorted, P95)
	report.worst_ms = float(sorted[sorted.size() - 1]) / USEC_PER_MS
	return report


## The value at nearest rank `fraction` (rank ceil(fraction x n), at least 1) of `sorted`
## (ascending microseconds), in ms; 0 when empty.
static func nearest_rank_ms(sorted: PackedInt64Array, fraction: float) -> float:
	if sorted.is_empty():
		return 0.0
	var rank: int = clampi(ceili(fraction * sorted.size()), 1, sorted.size())
	return float(sorted[rank - 1]) / USEC_PER_MS


## The mean against the row: `UNDER` or `OVER`.
func mean_verdict() -> String:
	return UNDER if mean_ms <= budget_ms else OVER


## The worst frame against the named worst frame's allowance: `UNDER` or `OVER`.
func worst_verdict() -> String:
	return UNDER if worst_ms <= worst_allowed_ms else OVER


## The one line to print.
func line() -> String:
	if frames == 0:
		return "%s %s" % [PREFIX, NOTHING_TIMED]
	var figures: String = ("%s Hits mean %.4f ms, median %.4f ms, p95 %.4f ms, worst %.4f ms over %d"
			+ " frames (%s). Mean against the proposed %.2f ms: %s. Worst against the named worst"
			+ " frame's %.2f ms: %s.") % [PREFIX, mean_ms, median_ms, p95_ms, worst_ms, frames,
			CONTAINER, budget_ms, mean_verdict(), worst_allowed_ms, worst_verdict()]
	if not was_busiest:
		return "%s %s" % [figures, NOT_THE_FRAME]
	return "%s %s" % [figures, AWAITING]


## 0 whenever AC-47's frame was timed, whatever its time; 1 when it was not, or nothing was.
func exit_code() -> int:
	if frames == 0 or not was_busiest:
		return EXIT_NOT_MEASURED
	return EXIT_REPORTED
