# Story 026: Game flow announces only on a change and keeps nothing new per frame

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game flow runs every frame of the game; a stray record per frame, or an announcement made when nothing changed, would cost every listener. This is the count-based half of Game flow's budget; the time half is advisory (story 040).

**GDD**: `design/gdd/game-flow.md` (rule 20; AC-30)
**Requirement**: `TR-flow-022`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0004 Decision 9: records are made per change, never per frame. ADR-0013 Decision 3: proposed counts block now; Decision 10: blocking suites assert work done, never time taken.
**ADR Version**: ADR-0004 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: both Accepted. ADR-0013's Proposed dependencies cover rendering, save and figures only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Objects counted with `Performance.get_monitor(Performance.OBJECT_COUNT)` in the test (not in `src/`).

**Control Manifest Rules (Foundation)**:
- Guardrail: Game flow 0.05 ms. (ADR-0013 D4 row 2)
- Required: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From GDD AC-30:*

- [ ] **GIVEN** Game flow driven for 1,000 frames of 1/60 s with a test overlay entered or left every tenth frame, **THEN** a recording listener got exactly one set of rule 20 announcements in each of the 100 frames after a change and none in the other 900, and the engine's object count after frame 1,000 equals the count after frame 10.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- The listener's recorded lists are preallocated so the test itself adds no objects; record counts, not records.

---

## Out of Scope

- Story 040: the advisory 0.05 ms time (AC-34).

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_no_per_frame_work_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_no_per_frame_work_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_no_per_frame_work_test.gd` (1 test) passes

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-020-overlays-return-to-the-mode-beneath.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-040-game-flow-cost-advisory.md`

## Implementation Notes (built)

Passed at once: the existing code already announces only per change and keeps nothing per frame. Proved by mutation, code restored each time: emitting `top_changed` in every `apply_pending` gave `FAIL ...::test_a_thousand_frames_announce_only_after_a_change_and_keep_no_new_objects` / `line 73: frame 10: one set of three announcements expected 3, got 4`; keeping a `ModeChange` per frame gave `line 88: the engine's object count is the same after frame 1,000 as after frame 20 expected 1561, got 2541`.

The test counts announcements (ints, no records) over frames 2 to 1,000 with a test overlay entered or left so a change lands in every tenth frame (100 changes: three announcements each, none elsewhere). Deviation to confirm: the object count is compared at frame 20, not 10, because at frame 10 the overlay is on the stack and at frame 1,000 it is not; frame 20 is the same state as frame 1,000.
