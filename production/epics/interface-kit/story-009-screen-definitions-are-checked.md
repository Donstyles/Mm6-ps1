# Story 009: A screen definition with a key too small, no focusable piece, or an unknown mode is refused at start-up

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 19's definition binds a screen to one mode and lists its pieces and acts; rule 9 sets a 16-unit target size. A definition that breaks either is refused when it is defined at stage 10, so a broken screen never opens. The title's definition passes through this check.

**GDD**: `design/gdd/interface-foundation.md` (rules 9, 19; AC-11)
**Requirement**: `TR-ui-008`, `TR-ui-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `Screens.define(def, root, asker) -> ScreenHandle` at stage 10; refused, with one fault and a null handle, if no piece takes focus. Key Interfaces: `screen_def.gd`, rule 19's definition, sealed (ADR-0007 record form). ADR-0004: Game flow's mode rows say which modes exist.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screens are built once. (ADR-0011 D6)
- Required: a fault logged in a test fails it, unless the test expects it. (ADR-0006 D5)

---

## Acceptance Criteria

*From Interface foundation AC-11:*

- [x] **GIVEN** `Screens` with the test mode rows, **WHEN** a definition with a key 15 units wide, one with no piece that takes focus, and one naming a mode Game flow does not know are each defined, **THEN** each is refused with one reported fault naming the screen and the reason, `define` returns a null handle, and no handle can open it; a good definition returns a handle.

---

## Implementation Notes

- `src/ui/kit/screen_def.gd`, `screens.gd` (`define`), `screen_handle.gd`, `kit_screen.gd` (root base).

---

## Out of Scope

- Story 010: showing a defined screen. Story 035: the over-world checks on `describe()`.

---

## Files

- `src/ui/kit/screen_def.gd`, `src/ui/kit/screens.gd`, `src/ui/kit/screen_handle.gd`, `src/ui/kit/kit_screen.gd`
- `tests/unit/ui/ui_screen_define_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_screen_define_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/ui/ui_screen_define_test.gd`, 9 tests, passing

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
- Unlocks: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`

## Completion Notes (2026-12-13)

Complete: the acceptance criterion is met.

- Built: `src/ui/kit/screen_def.gd` (`ScreenDef`, rule 19's fields, sealed by `define`; `BACK_CLOSES`, `BACK_NOTHING`), `src/ui/kit/screens.gd` (`Screens.new(modes, mode_ids, min_target, logger)`, `define`, `handle_of`, `count`, `top`), `src/ui/kit/screen_handle.gd` (`ScreenHandle`: `open`, `close`, `shown`, `last_event`, `def`, `root`, `asker`), `src/ui/kit/kit_screen.gd` (`KitScreen`: `setup_pieces`, `_opened`, `_closed`, `_act`); `UiUnits.knobs()`.
- Refusals, each one fault `screen '<id>' refused: <reason>` with a null handle and nothing kept: a key (a piece that takes focus or has an `act_id`) under `min_target` either way, no piece that takes focus, a mode not among Game flow's rows. Also refused, beyond the AC: a null def, root or asker, an empty or repeated screen id, a second screen on one mode (rule 19), and a `first_piece` that takes no focus. A refused root stays the caller's to free.
- Seen failing first: `BROKEN  res://tests/unit/ui/ui_screen_define_test.gd: the suite does not load`.
- Story 008 ruling 7 (named neighbours): they stay as `KitPiece.neighbour_*` exports in the screen's scene; `ScreenDef` does not hold them (lead to confirm).
