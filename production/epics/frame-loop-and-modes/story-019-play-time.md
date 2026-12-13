# Story 019: Play time adds each frame's time while the level is not Stopped, at most 1.0 s a frame

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Play time counts the time the player played, on `play_step`; a machine that slept for eight hours adds one second, not eight hours. Save and load will store it (ADR-0003, Proposed); this story only counts it.

**GDD**: `design/gdd/game-flow.md` (rule 21; formula 4; AC-23)
**Requirement**: `TR-flow-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5 step 7: `play_time += ft` when `level < STOPPED`, `ft` already cut at `MAX_FRAME_TIME`. Key Interfaces: `GameFlow.play_time() -> float`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Storing play time in a save rests on ADR-0003 (Proposed) and is not built. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: clocks are written once a frame in F1 by Game flow only. (ADR-0004 D5)
- Blocked: save store and field writer (ADR-0003). (Manifest, Blocked Until Accepted)

---

## Acceptance Criteria

*From GDD AC-23:*

- [ ] **GIVEN** 100 frames of 0.0167 s at Running, 100 at Staged and 100 at Stopped, **THEN** `play_time()` rose by 3.34 s; **AND GIVEN** one frame of 28,800 s at Running, **THEN** it rose by 1.0 s (to within 0.0001 s).

---

## Implementation Notes

*Derived from ADR-0004 Decision 5:*

- Step 7 runs inside `advance`; no step value is added in F0.

---

## Out of Scope

- Setting play time from a loaded save (`WorldState.loaded`): Blocked until ADR-0003 is accepted.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_play_time_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_play_time_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-018-resume-delay.md`
- Unlocks: None

## Implementation Notes (built)

`GameFlow.play_time()` and step 7 in `_advance` (`_play_time += ft` while level < STOPPED, ft already cut at 1.0 s). Not saved (ADR-0003).
Seen failing: `SCRIPT ERROR: Invalid call. Nonexistent function 'play_time' in base 'RefCounted (GameFlow)'.` (4 tests, run before the code existed).
