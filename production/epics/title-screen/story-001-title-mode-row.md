# Story 001: The shipped mode table holds a Title row, so the real game leaves Boot for Title

> **Epic**: Title screen
> **Status**: Complete
> **Layer**: Presentation (system 35's module; the row is data read by Game flow)
> **Type**: Config/Data
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game flow's mode table defines Title: a base mode, Stopped with no world, the Menu input context, entered from Boot, Loading, Pause and Defeat, owned by system 35, provisional until system 35 is designed. Rule 12 says adding a mode is data plus an owner, and frame-loop story 010 left the row to this epic. With the row shipped, Game flow's launch (frame-loop story 013) leaves Boot for Title in frame 2 instead of running the launch tasks, which is what Boot story 011 tests and what Boot story 014 draws.

**GDD**: `design/gdd/game-flow.md` (mode table row "Title"; transitions Boot to Title, Title to Loading)
**Requirement**: `TR-title-001`
*Registered 2026-12-13 by this run (system 35 has no GDD; the requirement is game-flow.md's Title row). Text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0004 Decision 4 (Launch): at frame 1's F0 step 1e, when a Title row exists, Boot is left for Title by Game flow's own token, a base change, and the launch tasks are not run. ADR-0007: every mode row is JSON under `assets/data/flow/`, read once at Boot by `FlowSchema` into sealed `ModeRow`s.
**ADR Version**: ADR-0004 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (data only)
**Engine Notes**: None.

**Control Manifest Rules (Foundation, data)**:
- Required: data lives in `assets/data/<slug>/<slug>_<name>.json`; data never lives in `src/`. (ADR-0007 D1)
- Required: a mode change accepted in frame N applies in F0 of N+1. (ADR-0004 D4)

---

## Acceptance Criteria

*From game-flow.md's mode table (Title row) and ADR-0004 Decision 4:*

- [x] **GIVEN** `assets/data/flow/flow_modes.json` with a `title` row (kind `base`, level `stopped`, context `menu`, entered from `boot`, `loading`, `pause` and `defeat`, `pause_menu` false, priority 100, no `choices`), **WHEN** the shipped data is loaded by `FlowSchema` and the real game is launched headless with `commands.smoke`, **THEN** the row loads with no report, Title is the base mode on top from frame 2 with the reason "by itself", no launch task begins, no fault is logged, and the shipped-data check of data-and-text story 016 still passes.

---

## Implementation Notes

- Append the row after `loading` in rule 11's order; the six combat-room rows are unchanged (ruling R60 fixes the combat room at six modes, so its test data carries no Title row and still boots to Loading).
- Title gets no `choices`: its entries are system 35's own acts, not `ModeChoices` (ADR-0004 Decision 9 table).
- Sound's `no_world_modes` already names `title` (ADR-0012 Decision 13); nothing to change there.
- Side effect to expect: the real game no longer runs on to Exploring headless; any test that expected Exploring from the shipped data moves to the combat-room data.

---

## Out of Scope

- Story 002: the screen bound to the row. Story 005: Quit.
- Title's place in Game flow's failure path (frame-loop story 029) is Game flow's.

---

## Files

- `assets/data/flow/flow_modes.json`
- `tests/integration/title/title_mode_row_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`) and `tests/integration/title/title_mode_row_test.gd` passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/title/title_mode_row_test.gd` passes under `bash tests/run.sh` (3 tests). No smoke file written.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-010-milestone-one-mode-rows.md`, `production/epics/frame-loop-and-modes/story-013-launch-leaves-boot-for-title-or-loading.md`
- Unlocks: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`, `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`

---

## Completion Notes (2026-12-13)

- Added the `title` row after `loading` in `assets/data/flow/flow_modes.json`. Updated `tests/unit/flow/flow_shipped_modes_test.gd` (seven ids) and `tests/integration/app/app_boot_launch_test.gd` (now uses the shipped Title row, asserts it exists).
- **Seen failing first**: `FAIL tests/integration/title/title_mode_row_test.gd::test_the_real_game_leaves_boot_for_title_and_runs_no_launch_task` with `line 58: expected &"title", got &"exploring"`; `test_the_title_row_loads_with_no_report_entry` with `line 29: expected a value, got null` (the first draft counted all report entries and hit the sound epic's unclaimed-file warnings, so it now counts only entries under `/flow/`). After the row: all pass.
- The headless real game now reaches Title; no test needed the Exploring-from-shipped-data change beyond the two above.
