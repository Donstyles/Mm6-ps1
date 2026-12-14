# Story 111: The activity PERF line judges the cut as interval frame (1): its worst against 1.6 ms and its mean's charge against the 1.0 ms reserve

> **Epic**: Creature behaviour
> **Status**: Done
> **Layer**: Feature (`src/gameplay/creatures/` tests and `tools/perf/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: 2026-12-14 (built and closed; written 2026-12-14 from ADR-0013 amendment 2026-12-14 (d)'s producer follow-up)

## Context

ADR-0013 amendment 2026-12-14 (d) moves the activity cut to interval frame (1): ceiling 1.6 ms at the class, its mean excess over the step's 0.4 ms line charged to row 14's 1.0 ms reserve, both at x 1.5. The `PERF creature_activity` line (`tests/integration/creatures/creature_activity_counts_test.gd`) and the sweep tool (`tools/perf/creature_settle_sweep.gd`) still compare cut frames with 0.4 ms, so their "OVER" is against the wrong line.

**ADR Governing Implementation**: ADR-0013 Decision 4 and amendment 2026-12-14 (d); ADR-0020 Decision 6.

## Acceptance Criteria

- [x] **GIVEN** the PERF line, **THEN** it prints the cut frames' worst at x 1.5 against 1.6 ms, and their mean's charge (mean at x 1.5 minus 0.4 ms) against 1.0 ms, each with an advisory verdict; slice frames are still compared with 0.4 ms. Times are printed, never asserted.
- [x] **GIVEN** the sweep tool, **THEN** its lines carry the same two figures and its closing line names the largest settle value whose cut worst and charge are inside, beside the 99th-percentile slice pick.
- [x] **GIVEN** the ceiling and the reserve, **THEN** they are named constants citing amendment (d), not bare numbers.
- [x] **GIVEN** `bash tests/run.sh creature`, **THEN** it passes with the counts unchanged.

## Files

- `tests/integration/creatures/creature_activity_counts_test.gd`, `tools/perf/creature_settle_sweep.gd`.

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/integration/creatures/creature_activity_counts_test.gd` passing under `bash tests/run.sh creature` with its counts unchanged; the PERF line and the sweep's closing line recorded in the builder notes. Times are advisory and not asserted.
**Status**: [x] Created and passing. `bash tests/run.sh creature`: 171 passed, 0 failed, 13 suites (171 before; no test added or removed, every count assertion unchanged). `godot --headless --path . -s res://tools/perf/creature_settle_sweep.gd`: exit 0, no count broken at any value. `bash tools/ci/spine_check.sh .`: exit 0.

## Dependencies

- Story 110 (Done).

## Builder notes (2026-12-14)

**What changed.** `creature_activity_counts_test.gd` gains `CUT_CEILING_MS` (1.6) and `CUT_RESERVE_MS` (1.0), each citing ADR-0013 amendment 2026-12-14 (d), and a public `cut_charge_ms(timing)` (cut mean x 1.5 less `RECOMPUTE_BUDGET_MS`). `_figures` now writes, each x 1.5 with an advisory verdict: the mean against 0.1 ms; the cut frames' worst against the 1.6 ms ceiling and their charge against the 1.0 ms reserve; the worst frame that is not a cut against 0.4 ms; the slice frames' 99th percentile and worst against 0.4 ms. The old "worst frame against 0.4 ms", which was the cut's worst, is gone. `timed_walk` also returns `cut_charge_ms`, and `_walk` returns `uncut_worst`. The sweep reads the ceiling and reserve from the suite's constants. Its closing line names the largest settle whose cut worst and charge are both inside, beside the 99th-percentile slice pick. The worst-frame and worst-slice picks are dropped from the closing line, and each value's own line still carries the worst slice.

**Choices to note for the lead.**
- The charge is floored at 0: a cut mean x 1.5 under 0.4 ms takes nothing from the reserve. This does not apply at any measured value.
- A verdict on no frames prints "NOT MEASURED", not "UNDER". This happens at settle 4096, which has no slice frames.
- "Worst frame not a cut" covers slices and frames with no job running. On this fixture it equals the worst slice every time.

**PERF line, shipped settle 32 (`bash tests/run.sh creature`, container):** PERF creature_activity: 256 placements, 128 pieces, activity_settle_max 32; frames 1425, mean 0.1385 ms (x 1.5 0.2078) against 0.1 ms: OVER (advisory); cut frames (interval frame (1)) 95, mean 0.5544 ms, worst 0.9270 ms (x 1.5 1.3905) against the 1.6 ms ceiling: UNDER, charge 0.4316 ms (mean x 1.5 0.8316 less 0.4) against the 1.0 ms reserve: UNDER; worst frame not a cut 0.3310 ms (x 1.5 0.4965) against 0.4 ms: OVER (advisory); slice frames 547, mean 0.1946, 99th percentile 0.2440 ms (x 1.5 0.3660) against 0.4 ms: UNDER, worst 0.3310 ms (x 1.5 0.4965) against 0.4 ms: OVER (advisory); last job 8 frames; machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: proposed times, awaiting the reference machine

**Sweep closing line (container):** PERF creature_activity_settle: largest whose cut worst x 1.5 is inside the 1.6 ms ceiling and cut charge inside the 1.0 ms reserve: 64; largest whose 99th-percentile slice x 1.5 is inside 0.4 ms: 32 (container; ADVISORY)

**Readings.** At settle 32 the charge is 0.43 ms, which matches amendment (d)'s 0.43 ms. In one sweep run, settle 24's cut worst was 3.32 ms (x 1.5 4.98, OVER) while its mean stayed at 0.59 ms. A single frame like that, away from the trend, looks like a scheduler spike on the shared container, not a cut cost. Only the whole recompute (4096) is over on both the ceiling and the charge (cut mean 1.31 ms). The knob stays 32, picked by the 99th-percentile slice. Slice worsts x 1.5 over 0.4 ms (0.50 to 0.53 at 32) are what story 110 already recorded and are advisory.
