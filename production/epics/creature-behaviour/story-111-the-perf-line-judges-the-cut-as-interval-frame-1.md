# Story 111: The activity PERF line judges the cut as interval frame (1): its worst against 1.6 ms and its mean's charge against the 1.0 ms reserve

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/` tests and `tools/perf/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: Not started (written 2026-12-14 from ADR-0013 amendment 2026-12-14 (d)'s producer follow-up)

## Context

ADR-0013 amendment 2026-12-14 (d) moves the activity cut to interval frame (1): ceiling 1.6 ms at the class, its mean excess over the step's 0.4 ms line charged to row 14's 1.0 ms reserve, both at x 1.5. The `PERF creature_activity` line (`tests/integration/creatures/creature_activity_counts_test.gd`) and the sweep tool (`tools/perf/creature_settle_sweep.gd`) still compare cut frames with 0.4 ms, so their "OVER" is against the wrong line.

**ADR Governing Implementation**: ADR-0013 Decision 4 and amendment 2026-12-14 (d); ADR-0020 Decision 6.

## Acceptance Criteria

- [ ] **GIVEN** the PERF line, **THEN** it prints the cut frames' worst at x 1.5 against 1.6 ms, and their mean's charge (mean at x 1.5 minus 0.4 ms) against 1.0 ms, each with an advisory verdict; slice frames are still compared with 0.4 ms. Times are printed, never asserted.
- [ ] **GIVEN** the sweep tool, **THEN** its lines carry the same two figures and its closing line names the largest settle value whose cut worst and charge are inside, beside the 99th-percentile slice pick.
- [ ] **GIVEN** the ceiling and the reserve, **THEN** they are named constants citing amendment (d), not bare numbers.
- [ ] **GIVEN** `bash tests/run.sh creature`, **THEN** it passes with the counts unchanged.

## Files

- `tests/integration/creatures/creature_activity_counts_test.gd`, `tools/perf/creature_settle_sweep.gd`.

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 110 (Done).
