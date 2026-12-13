# Story 023: Two requests in one frame are settled by priority, a displaced asker is told once, and Defeat is never lost

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Only one change a frame is applied, so when two requests arrive together one must win, and each asker gets exactly one answer. Defeat has a special place: a Notice above it may hold it, but it is never lost, except when the base mode changes (rule 8a).

**GDD**: `design/gdd/game-flow.md` (rules 8, 8a, 9; AC-10)
**Requirement**: `TR-flow-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 9: a change has the priority of the mode it enters; a request accepted this frame is displaced only by a higher-priority one accepted later in the same frame, and its asker is told `displaced` once; a request not above the one pending is refused in its `RequestAnswer` ("lower priority", "same priority, asked later"), never told as an event; `_held_defeat`: Defeat asked under a higher Notice is told `held`; a Notice's leave that releases it is one change at Defeat's priority, announced "replaced on top"; a base change drops a held Defeat.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens compared with `is_same`. (ADR-0004 D9)
- Required: `asker_told` is its own burst. (ADR-0006 D11)

---

## Acceptance Criteria

*From GDD AC-10:*

- [ ] **GIVEN** Exploring, **WHEN** test modes of priority 90 then 30 are asked in frame N, **THEN** the 90's asker is answered yes and the 30's no "lower priority"; asked 30 then 90, the 30's asker is answered yes then told `displaced` once and the 90's yes; in both orders the 90 is on top in N+1; of two 30s the first asked is entered; **AND WHEN** Notice (95) and Defeat (90) are asked in frame N, **THEN** Notice is on top in N+1 and Defeat's asker was told `held`; when Notice is left in frame M, Defeat is on top in M+1, the level was never Running from N+1 to M+1 and the world clock did not move; and if instead a test base mode is entered from Notice in M, Exploring and Notice are closed from outside and Defeat is not on top in M+1 or later.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- Each asker gets exactly one `RequestAnswer`; `displaced` and `held` are the only events told by `asker_told`.

---

## Out of Scope

- Story 024: the swap and AC-38. Events story 013: re-asks bounded by priority.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_priority_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_priority_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-021-base-change-closes-overlays.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`, `production/epics/events-and-wiring/story-013-re-ask-chain-ends-by-priority.md`
