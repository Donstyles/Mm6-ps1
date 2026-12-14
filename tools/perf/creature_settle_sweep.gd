## Creature behaviour story 107, lead ruling 7: the sweep of `activity_settle_max`, a measuring
## tool, not a test (it asserts no time and took about 12 s of the creature suite). For each value
## in `SETTLE_SWEEP` it walks story 106's two-floor place with 256 placements, every activity step
## timed by `FrameTimer`, through `timed_walk` of
## `tests/integration/creatures/creature_activity_counts_test.gd` (the suite's own build and walk,
## a fresh suite a value), and prints one `PERF creature_activity_settle:` line a value (the
## suite's figures: the cut frames' worst against interval frame (1)'s 1.6 ms ceiling and their
## mean's charge against row 14's 1.0 ms reserve, ADR-0013 amendment 2026-12-14 (d); slice frames
## against 0.4 ms, amendment 2026-12-14 (b), row 8; all x 1.5), then one naming the largest value
## whose cut worst and charge are inside, beside the largest whose 99th-percentile slice x 1.5 is
## inside 0.4 ms (story 111). The knob is chosen by the 99th-percentile slice (story 107 lead
## ruling 6).
##
## Container figures, ADVISORY. Exits 0 whatever the times; 1 when a value was not timed or its walk
## broke a count (more than 24 Active, more than 48 bodies, thinks past the ring's bound), since then
## the figure measures nothing. Run it by hand from the project folder:
##   godot --headless --path . -s res://tools/perf/creature_settle_sweep.gd
extends SceneTree

## The suite whose build and walk the sweep times.
const COUNTS_SUITE: String = "res://tests/integration/creatures/creature_activity_counts_test.gd"
## The values the sweep times, the whole recompute (`place_pieces_max`) last.
const SETTLE_SWEEP: Array[int] = [4, 8, 16, 24, 32, 48, 64, CreaturesSchema.PLACE_PIECES_MAX]
const SWEEP_PREFIX: String = "PERF creature_activity_settle:"
const USEC_PER_MS: float = 1000.0


func _initialize() -> void:
	quit(_sweep())


# Times every value, prints the lines, and returns the exit code.
func _sweep() -> int:
	var suite_script: Script = load(COUNTS_SUITE)
	if suite_script == null:
		print("%s cannot load %s" % [SWEEP_PREFIX, COUNTS_SUITE])
		return 1
	var constants: Dictionary = suite_script.get_script_constant_map()
	var margin: float = float(constants["MARGIN"])
	var budget_ms: float = float(constants["RECOMPUTE_BUDGET_MS"])
	# Interval frame (1)'s ceiling and row 14's reserve (ADR-0013 amendment 2026-12-14 (d)), named in
	# the suite.
	var ceiling_ms: float = float(constants["CUT_CEILING_MS"])
	var reserve_ms: float = float(constants["CUT_RESERVE_MS"])
	var chosen_cut: int = 0
	var chosen_p99: int = 0
	var failed: bool = false
	for settle: int in SETTLE_SWEEP:
		var suite: Object = suite_script.new()
		var timing: Dictionary = suite.call(&"timed_walk", settle)
		if int(timing["frames"]) == 0:
			failed = true
		if int(timing["counts_broken"]) > 0:
			failed = true
			print("%s settle %d: %d frames broke a count" % [SWEEP_PREFIX, settle,
					int(timing["counts_broken"])])
		var cut_worst_ms: float = float(timing["recompute_worst"]) / USEC_PER_MS
		var charge_ms: float = float(timing["cut_charge_ms"])
		var slice_p99_ms: float = float(timing["slice_p99"]) / USEC_PER_MS
		var cut: bool = int(timing["recompute_frames"]) > 0
		var sliced: bool = int(timing["slice_frames"]) > 0
		if cut and cut_worst_ms * margin <= ceiling_ms and charge_ms <= reserve_ms:
			chosen_cut = maxi(chosen_cut, settle)
		if sliced and slice_p99_ms * margin <= budget_ms:
			chosen_p99 = maxi(chosen_p99, settle)
		print("%s settle %d: %s" % [SWEEP_PREFIX, settle, String(timing["figures"])])
	# The cut is interval frame (1), judged by its own ceiling and charge; the slices by 0.4 ms. The
	# knob's pick is the 99th-percentile slice, named beside the cut's (story 111).
	print("%s largest whose cut worst x %.1f is inside the %.1f ms ceiling and cut charge inside the %.1f ms reserve: %s; largest whose 99th-percentile slice x %.1f is inside %.1f ms: %s (container; ADVISORY)" % [
			SWEEP_PREFIX, margin, ceiling_ms, reserve_ms, _named(chosen_cut), margin, budget_ms,
			_named(chosen_p99)])
	return 1 if failed else 0


static func _named(settle: int) -> String:
	return str(settle) if settle > 0 else "NONE"
