# Story 016: Try again on the failure screen reruns Boot cleanly, and Quit closes the game

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The two choices on the start-up failure screen keep Game flow rule 18's offer whole: try again or quit. Try again tears down what App built, in reverse, and runs Boot from stage 1. In an exported build it helps only a passing read failure, since the data is inside the pack; in an editor run it is how a developer mends a file and carries on. Both choices exist in every build on one code path. The risk is a second Boot that leaves the first one's objects alive, so the criterion asks for nothing left over.

**GDD**: `design/gdd/game-flow.md` (rule 18: "Data that cannot be read at start ... offers to try again or quit, as for a failed load"; "quit" closes the game, rule 19)
**Requirement**: `TR-flow-020`
*Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0007 Decision 8: both choices in every build, one code path. Try again tears down what App built, in reverse order, and runs Boot from stage 1. Game flow gives Boot no failure path; this is rule 18's offer one step earlier, before the mode table exists. ADR-0005 Decision 10: `teardown()` is safe twice and emits nothing; `_exit_tree()` only reports, with one fault if App did not tear down; a clean end is proved by `WeakRef`s.
**ADR Version**: ADR-0007 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted; ADR-0005's ADR-0003 dependency covers the save only. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0007 LOW for its APIs; ADR-0005 HIGH (probes P4 and P8 on lifetimes and exit order). No FrameLoop runs on the failure path, so neither choice goes through `close_if_asked`; the reverse teardown runs from the button's handler while every node is still in the tree (P8).

**Control Manifest Rules (Foundation)**:
- Required: `teardown()` is safe to call twice and emits nothing. (ADR-0005 D10)
- Required: injected objects are refilled in place, never replaced, while the game runs; a Try again is a fresh Boot after a full teardown. (ADR-0005 D5; ADR-0007 D8)
- Forbidden: real work in `App._exit_tree()`. (ADR-0005 D10)
- Forbidden: `call_deferred` outside `src/core/frame/` and `src/app/` (App may defer the rerun out of the button's signal). (ADR-0004 D7)
- Guardrail: start-up 3 s target, 10 s ceiling, for the rerun as for the first Boot. (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0007 Validation 15 and Decision 8, and Game flow rule 18:*

- [ ] **GIVEN** the start-up failure screen shown for a broken required file, **WHEN** the file is mended and Try again is chosen, **THEN** everything the first Boot built is torn down in reverse order (every `WeakRef` to it empty, the orphan node count as before) and Boot runs again from stage 1 to frame 1, ending on Title with no fault logged; and **WHEN** instead Quit is chosen, **THEN** App tears down what it built in reverse order and the game closes, with `_exit_tree()` logging no fault.

---

## Implementation Notes

*Derived from ADR-0007 Decision 8 and ADR-0005 Decision 10:*

- The failure screen's buttons use their own `pressed` signals (ADR-0007 D8). The handler is App's and may defer the teardown and rerun with `call_deferred`, which `src/app/` is allowed (manifest, ADR-0004 D7), so the button's own signal finishes before the screen is freed.
- Try again: tear down `Services.built` in reverse, free the failure screen, drop the old `Services`, make a fresh one keeping only the pre-filled fields a test passed, and run stages from 1. Pre-filled fields belong to the test and are not torn down by App.
- Quit: tear down in reverse, then `get_tree().quit()`. Mark the teardown done so `_exit_tree()` reports nothing (story 012's flag).
- The test mends the file by changing the `MemoryDataSource` between the two Boots.
- Reuse story 013's `WeakRef` walk over `Services` for "nothing left over".
- Quitting the runner from a test: see story 012's open question; use the same answer.

---

## Out of Scope

- Story 015: the stop and the screen itself.
- A failed Loading's try again (AC-20, AC-36): Game flow's, in the frame-loop-and-modes epic.

---

## Files

- `src/app/app.gd` (Try again and Quit handlers)
- `src/app/start_up_failure_screen.gd` (button signals)
- `tests/integration/app/app_start_up_try_again_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_start_up_try_again_test.gd`, must exist and pass under `bash tests/run.sh`. The screen's look is story 015's screenshot; this story changes no pixels.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-015-start-up-failure-screen.md`, `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`
- Unlocks: None
