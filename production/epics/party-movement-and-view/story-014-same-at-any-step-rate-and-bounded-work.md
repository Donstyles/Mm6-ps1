# Story 014: The same recorded input ends in the same place at 30, 60 and 144 steps a second, and each step makes a bounded number of world queries and no new objects

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 24 and the cost of a step, the two proofs the epic's Definition of Done names. A recording of `move` and stick `look` whose values change only at multiples of 1/6 s is played through `ScriptedInputActions` into the stepped `FrameLoop` at 30, 60 and 144 frames a second on the test place (walls, a stair, a slope, a ledge). The step's query count is read from a counting `WorldQuery` (the `FakeWorldQuery` counts each kind; on a real space, a counting wrapper), with 30 stand-in creatures within 10 m and with none.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 24; AC-04, AC-26, AC-39, AC-39a (advisory).
**Requirement**: `TR-movement-002`, `TR-movement-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 3's counts; Validation 17); ADR-0004 (one step a frame of `world_step`; world and interface clocks; `world_speed`); ADR-0013: Performance budgets (counts block, times advisory)
**ADR Decision Summary**: Per move 2 fixed queries plus typically 3 a piece; worst `419 + 2 per pushing part` a frame; blocking suites assert work done, never time; Movement's row is 0.5 ms, advisory until the benchmark runs.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: drive frames with `ManualClockSource` and `FrameLoop.setup(driven_by_engine = false)`; never machine time in `tests/run.sh`.

**Control Manifest Rules (Global, Performance; Test Rules)**:
- Required: blocking suites assert work done, never time taken; `tests/perf/run_perf.sh` is advisory. (ADR-0013 D10)
- Required: query results go into caller-owned `out` records; no allocation in the hot path. (ADR-0010 D2)

---

## Acceptance Criteria

- [x] **GIVEN** the same recorded `move` and stick `look`, values changing only at multiples of 1/6 s, played for 5 s at 30, 60 and 144 frames a second, **THEN** the final places differ by no more than 0.17 m and the final facings by no more than 1 deg; each rate run twice gives identical logs. (AC-26; ADR-0010 Validation 17)
- [x] **GIVEN** 144 frames a second and the party walking, **THEN** the eye pose's origin differs between every two frames; **GIVEN** `world_speed` 0.5 and the stick held fully right for 1 s of real time, **THEN** the view has turned 180 deg and the body walking forwards from full speed for that second has covered 2.5 m. (AC-26, AC-04)
- [x] **GIVEN** the test place with 30 stand-in creatures within 10 m and again with none, **THEN** one step on open level ground makes no more than 2 queries plus 3 a piece (5 at 60 steps a second; 29 at 9.0 m/s and a 0.10 s step), never more than 419 plus 2 a pushing part, the same count with 30 creatures as none, and the object count (`Performance.OBJECT_COUNT`) is unchanged across 600 steps after the first. (AC-39)
- [x] **GIVEN** the same set-up in `tests/perf/`, **THEN** the mean step time is recorded against 0.5 ms (advisory; never in `tests/run.sh`). (AC-39a)

---

## Files

- `tests/integration/movement/movement_step_rate_test.gd`, `movement_work_count_test.gd`; `tests/perf/movement_step_perf.gd`; `tests/support/fixtures/movement_recorded_input.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: one step of 0.20 s (`max_world_step` at the top of its range) inside the recording; a step where `pieces_max` cuts the motion (carried over, world-queries story 021).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests passing under `bash tests/run.sh`; the perf script's output kept in the story's Test Evidence when run.
**Status**: [x] Created and passing (2026-12-14)

- `tests/integration/movement/movement_step_rate_test.gd`: 7 tests (AC-26, AC-04, the 0.20 s step, the `pieces_max` cut). Final places on the course spread 0.035 m (30: z -18.2806, 60: -18.2865, 144: -18.3156), facings 0.0 deg apart, tilts 0.0 deg apart; the same with one 0.20 s step inside.
- `tests/integration/movement/movement_work_count_test.gd`: 6 tests (AC-39). 5 queries a step at 60 steps a second, 29 at 9.0 m/s over 0.10 s, the same counts with 30 creatures as none, the most on the course 12 (32 with the 0.20 s step), `OBJECT_COUNT` unchanged over 600 steps (direct and through the loop).
- Support: `tests/support/fixtures/movement_recorded_input.gd` (the recording and each rate's frame times), `MovementTestPlace.course()`, `MovementRig.use_loop` / `loop_frame` (the stepped `FrameLoop` over a `ManualClockSource`, formula 2).
- `bash tests/run.sh movement`: 216 passed, 0 failed, 16 suites.
- Perf (advisory, `godot --headless --fixed-fps 60 --path . -s tests/perf/movement_step_perf.gd`, container, `FakeWorldQuery`): `PERF movement_step: mean 0.0765 ms a step over 600 steps, 30 creatures near (proposed 0.50 ms): UNDER; container; ADVISORY: awaiting the reference machine`.

**Found and fixed in `src/gameplay/movement/movement.gd`**: a step whose walk `pieces_max` cut read the carried rest as a wall met and dropped the walk to 0, so the party did not catch up (ADR-0010 Decision 3 says it does). `_keep_what_the_world_let` now counts the walker's `carry_over` out as made and the `carry_over` in as not this step's walk. Seen failing first: the cut run ended 0.533 / 0.622 / 0.679 m behind the plain run at 30 / 60 / 144.

**Not built**: the counting wrapper over a real physics space (the story's "on a real space"); every count here is read from `FakeWorldQuery`'s logs.

**Lead ruling needed**: AC-39 and TR-movement-018 say "never more than 419 plus 2 a pushing part", but world-queries story 024b set the walker's counted worst at 718 plus 2 a pushing part. The suite checks 419 on the course walk (the most seen was 32). Either the GDD's AC-39 and TR-movement-018 change to 718 (with ADR-0010 Decision 3), or the story keeps 419 as a bound for the walked course only.

---

## Lead rulings (2026-12-14, after build)

1. The bound is 718 plus 2 a pushing part everywhere (ADR-0010 Decision 3 as revised for world-queries 024b). The lead changed AC-39 in the GDD, TR-movement-018 in `tr-registry.yaml` and `requirements-traceability.md`, and this suite's ceiling and test name to 718. The course's measured worst (32) is far below it.
2. The `pieces_max` catch-up fix in `_keep_what_the_world_let` (carry-over made is distance made; carry-in is not this step's walk) is accepted: it is ADR-0010 Decision 3's "the rest is carried over".
3. `tests/perf/` holds the advisory timing run outside `run.sh`: accepted (ADR-0013 Decision 10: blocking suites assert work, never time).

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`, `story-009-creatures-are-pressed-through.md`, `story-010-riding-movers.md`, `story-011-safe-ground-returns-and-placing.md`, `story-012-eye-pose-bob-dip-and-smoothing.md`
- Other epics: world-queries-and-navigation stories 021 (carry-over) and 024 (walker query bounds), owed.
- Unlocks: the epic's Definition of Done line "the same ground and the same falls at 30, 60 and 144 steps a second".
