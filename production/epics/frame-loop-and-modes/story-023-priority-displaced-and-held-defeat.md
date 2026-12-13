# Story 023: Two requests in one frame are settled by priority, a displaced asker is told once, and Defeat is never lost

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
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

**Status**: [x] `tests/unit/flow/flow_priority_test.gd` (9 tests) passes

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-021-base-change-closes-overlays.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`, `production/epics/events-and-wiring/story-013-re-ask-chain-ends-by-priority.md`

## Implementation Notes (built)

`_settle(priority)` is the one pending-change check, used by `_request` and `leave` (and by `swap` in 024). A higher priority displaces the pending change (its asker is told `displaced` once, via `asker_told`, no announcing guard, per ADR-0006 D11); equal or lower is refused "same priority, asked later" / "lower priority" and no event is told. Defeat: `_defeat_is_held` (a Notice on top over a mode Defeat may be entered from, or an equal or higher change already accepted) answers HELD and tells `held`; `_held_defeat` keeps the asker. `leave` of the Notice while Defeat is held is one change (`replaces`, kind REPLACED, at Defeat's priority, reason "asked by its owner"). A base change, or entering Defeat by any road, clears `_held_defeat`.

Seen failing (before the code), from `bash tests/run.sh tests/unit/flow/flow_priority`: `FAIL ...::test_higher_priority_asked_later_displaces_and_tells_the_first_asker_once` / `line 105: told once expected 1, got 0`; `FAIL ...::test_defeat_asked_under_a_higher_notice_is_held_and_told_held` / `line 162: expected 2, got 1`; `FAIL ...::test_leaving_the_notice_enters_the_held_defeat_in_one_change_with_no_running_frame` / `line 186: expected &"defeat", got &"exploring"`; `FAIL ...::test_a_leave_of_higher_priority_displaces_a_pending_request` / `line 135: expected &"exploring", got &"p30c"`. Passed at once (existing code): the 90-then-30 refusal, the two-30s case, and the base-change drop (proved by mutation: replacing the `_held_defeat = null` in the base branch with `pass` gave `FAIL ...::test_a_base_change_from_the_notice_drops_the_held_defeat` / `line 215: Defeat is not on top later expected &"arena", got &"defeat"`; restored).

Choices for a lead to confirm: (1) a held Defeat is answered `HELD` and its asker is also told `held` through `asker_told` (AC says "told held"; the answer alone might have been enough). (2) A Defeat already accepted this frame and displaced by a Notice asked later becomes held (asker told `held`, not `displaced`), so it is never lost. (3) A Defeat asked while a change of equal priority is pending is held too (rule 8a says "higher priority"). (4) The held Defeat's entry is announced as kind REPLACED (mode_left notice, mode_entered defeat) with reason "asked by its owner" (ADR D9 "a held Defeat included"). (5) `defeat` and `notice` mode ids are named in Game flow as constants, as `loading` and `boot` already are.

**Lead rulings, 2026-12-13:** choices 1 to 4 and 6 to 8 of the builder's report are accepted. On
choice 3: rule 8a's heading is "Defeat is never lost", so a Defeat that would be refused "same
priority, asked later" is held too; refusing it would lose it. Owed one-line GDD additions (a
revision of an Approved GDD, waiting on the owner's yes): rule 8a "equal or higher", and rule 2a's
refusal "no next phase" (story 025).
