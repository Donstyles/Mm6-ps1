# Story 014: The same recorded input ends in the same place at 30, 60 and 144 steps a second, and each step makes a bounded number of world queries and no new objects

> **Epic**: Party movement and the party view
> **Status**: Ready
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

- [ ] **GIVEN** the same recorded `move` and stick `look`, values changing only at multiples of 1/6 s, played for 5 s at 30, 60 and 144 frames a second, **THEN** the final places differ by no more than 0.17 m and the final facings by no more than 1 deg; each rate run twice gives identical logs. (AC-26; ADR-0010 Validation 17)
- [ ] **GIVEN** 144 frames a second and the party walking, **THEN** the eye pose's origin differs between every two frames; **GIVEN** `world_speed` 0.5 and the stick held fully right for 1 s of real time, **THEN** the view has turned 180 deg and the body walking forwards from full speed for that second has covered 2.5 m. (AC-26, AC-04)
- [ ] **GIVEN** the test place with 30 stand-in creatures within 10 m and again with none, **THEN** one step on open level ground makes no more than 2 queries plus 3 a piece (5 at 60 steps a second; 29 at 9.0 m/s and a 0.10 s step), never more than 419 plus 2 a pushing part, the same count with 30 creatures as none, and the object count (`Performance.OBJECT_COUNT`) is unchanged across 600 steps after the first. (AC-39)
- [ ] **GIVEN** the same set-up in `tests/perf/`, **THEN** the mean step time is recorded against 0.5 ms (advisory; never in `tests/run.sh`). (AC-39a)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`, `story-009-creatures-are-pressed-through.md`, `story-010-riding-movers.md`, `story-011-safe-ground-returns-and-placing.md`, `story-012-eye-pose-bob-dip-and-smoothing.md`
- Other epics: world-queries-and-navigation stories 021 (carry-over) and 024 (walker query bounds), owed.
- Unlocks: the epic's Definition of Done line "the same ground and the same falls at 30, 60 and 144 steps a second".
