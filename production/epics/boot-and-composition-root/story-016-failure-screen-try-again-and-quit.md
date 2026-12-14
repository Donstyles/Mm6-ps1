# Story 016: Try again on the failure screen reruns Boot cleanly, and Quit closes the game

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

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

- [x] **GIVEN** the start-up failure screen shown for a broken required file, **WHEN** the file is mended and Try again is chosen, **THEN** everything the first Boot built is torn down in reverse order (every `WeakRef` to it empty, the orphan node count as before) and Boot runs again from stage 1 to frame 1, ending on Title with no fault logged; and **WHEN** instead Quit is chosen, **THEN** App tears down what it built in reverse order and the game closes, with `_exit_tree()` logging no fault.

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

**Status**: [x] `tests/integration/app/app_start_up_try_again_test.gd`, 3 tests, passing (the Quit clause in a child engine process on `app_start_up_quit_probe.tscn`)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-015-start-up-failure-screen.md`, `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`
- Unlocks: None

---

## Completion Notes (2026-12-14)

Complete: `tests/integration/app/app_start_up_try_again_test.gd` (3 tests). The real App over a memory copy of the shipped data with `flow/flow_modes.json` not JSON stops on the failure screen; a marker module is put first and last in `built`.

- `test_try_again_after_mending_tears_down_the_first_boot_and_boots_again_to_title`: the file mended in the `MemoryDataSource`, Try again's own `pressed` emitted: markers torn down `last, first`; every `WeakRef` to the first Boot (the record, each object field not pre-filled, each `built` entry) empty; orphan node count as before Boot; no failure screen; the pre-filled `log_sink` and `data_source` kept; Boot reaches stage 12 and, three frames on, Title, with no fault logged by the second Boot.
- `test_try_again_with_the_file_still_broken_shows_one_fresh_failure_screen`: the first screen freed, exactly one new screen, no FrameLoop, focus on Quit again.
- `test_quit_tears_down_in_reverse_then_closes_with_no_fault` (child process, story 012's ruling): markers torn down in reverse while in the tree, the process quits in the frame Quit was chosen, exit 0, `_exit_tree` logs no fault, no leak or `ERROR:` line.
- Seen failing first (before any App change): all 3 failed (`line 124: the first Boot torn down in reverse order expected ["last", "first"], got []`; `line 151: the first screen was freed`; the Quit child killed by `timeout`, `expected 0, got 124`).
- Breaks, each restored: `teardown_modules()` removed from Try again: `FAIL ...test_try_again_after_mending... line 124: the first Boot torn down in reverse order`; `teardown_modules()` removed from Quit: `FAIL ...test_quit_tears_down... line 168: the last-built module was torn down in the tree` and `line 173: _exit_tree logged no fault`; App keeping the old record (`set_meta`): `line 125: every WeakRef to the first Boot is empty expected 0, got 10`.
- Built: `StartUpFailureScreen.bind_choices(on_try_again, on_quit)` connects the buttons' own `pressed`; App's `_try_again_pressed` and `_quit_pressed` defer `_try_again` and `_quit_from_failure` with `call_deferred` (allowed in `src/app/`, ADR-0004 D7). `_try_again`: `teardown_modules()` (reverse), the screen removed and freed, a fresh `Services` holding only the object fields set before the first Boot (`App._prefilled`, noted at the top of `_ready`), a fresh `BootStages`, the flags reset, then `_boot()` from stage 1. `_quit_from_failure`: `teardown_modules()` (sets the torn-down flag, so `_exit_tree` reports nothing), then `get_tree().quit()`. App's Boot body moved from `_ready` to `_boot()` unchanged; `app_stage_seven_store_test.gd`'s text helper now reads `_boot`.

### For the lead

1. The two handlers are not named `_on_`: `spine_check.sh`'s handler rule bans `call_deferred` in a `func _on_` body (ADR-0006: defer through the Deferrer), but on the failure path no Deferrer is drained (stage 2 builds it only when Boot goes on, and no FrameLoop runs), so the manifest's own allowance (App may defer the rerun out of the button's signal) is used with the engine's `call_deferred`.
2. `ui_cancel` (`back`) still has no act on the screen: ADR-0007 D8 names it but not what it does (Quit, or nothing).
3. A window close on the failure screen is only recorded (`auto_accept_quit` is off from stage 1 and no FrameLoop acts on it), so the window's close button does nothing there.


## Lead rulings (2026-12-14, after build)

1. The failure screen's two handlers (`_try_again_pressed`, `_quit_pressed`) use the engine `call_deferred` because no Deferrer is drained on the failure path. Accepted as a named exception: their doc comments say why, and they stay the only App handlers that do so.
2. `ui_cancel` (back) on the failure screen does nothing. Focus starts on Quit, so a stray back press never quits by accident.
3. A window close request on the failure screen should act as Quit. That and the separate body text for a physics difference (4) go to story 016b.
4. On a physics difference the screen should not say "data is damaged". Story 016b asks the text owner for `sys.boot.failed.physics_body`.

Status: Complete.
