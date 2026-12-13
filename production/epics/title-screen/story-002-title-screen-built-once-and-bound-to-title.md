# Story 002: The title screen is built once by its owner at stage 10 and drawn whenever Title is on top

> **Epic**: Title screen
> **Status**: Complete
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

ADR-0011 Decision 6: a screen is a scene built once by its owner and lent to the kit. The title is a sheet (Decision 1's table: a base mode whose screen is a sheet hides OverWorld and shows only that sheet). Its owner, system 35's stand-in `TitleOwner`, is handed its `ModeAsker` by App at stage 10 (f) with the screen's define (ADR-0005 Decision 4's table). Because Game flow itself enters Title from Boot, the owner never asks for the mode in Milestone 1; the kit shows the sheet from the recorded `mode_changed`.

**GDD**: `design/gdd/game-flow.md` (Title row); `design/gdd/interface-foundation.md` (rules 19 to 21, screens)
**Requirement**: `TR-title-002`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: built at stage 10 (`instantiate()`, the root's `setup(parts, ...ports)`, `Screens.define(def, root, asker) -> ScreenHandle`); shown in the `step_interface` of the frame its mode applies (root added under `Screens`, laid out, focus layer opened on its first piece); closed and kept for the next opening; freed at `teardown`. Guideline 8 gives the five steps of a new screen. ADR-0005 Decision 9 stage 10 (f): each screen owner's `ModeAsker` is handed with that screen's define.
**ADR Version**: ADR-0011 2026-12-13; ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: all Accepted. ADR-0011 names ADR-0002 (Accepted 2026-12-13) only for the world picture, which a sheet over no world does not use (acceptance decision 2026-12-13, answer 1). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0011 HIGH: 4.5 AccessKit (`FOCUS_ACCESSIBILITY`), 4.6 split focus, 4.7 `offset_transform_*` and the new stretch defaults (`display/window/stretch/mode="disabled"` pinned). Probe P2: `setup` before `add_child`.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screens are built once; every piece is a `KitPiece` set up by `setup_piece`; words come through Text. (ADR-0011 D3, D6, D9)
- Forbidden: the kit and screens emit no signal and hold no Deferrer; never `.connect(` in `src/ui/`; never a Container, Theme resource or Label in a kit piece. (ADR-0011 D2, D3, D6)
- Guardrail: opening a screen 33.3 ms or less. (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0011 Decision 6 and Interface foundation rules 19 and 20, applied to the Title row:*

- [x] **GIVEN** a test App booted to stage 13 with the Title row, the kit and `TitleOwner` built at stage 10 (`Screens.define` with the title's definition and the owner's `ModeAsker`), **WHEN** frames run, **THEN** on frame 1 (Boot on top) nothing of the title is drawn; on frame 2 Title is the base mode on top, the title sheet's root is under `Screens`, OverWorld is hidden, focus is on the sheet's first focusable entry, `describe()` lists the game's name and every entry with its state, the root was instantiated once, and no fault is logged.

---

## Implementation Notes

*Derived from ADR-0011 Decision 6 and Implementation Guidelines 8:*

- `src/ui/screens/title/title_screen.tscn` with a `KitScreen` root; `title_owner.gd` builds it, calls the root's `setup(parts)`, and keeps the `ScreenHandle`. Place pieces by `place_u` against the sheet frame (`anchor_to`), never by pixels.
- The screen definition (rule 19): mode `title`, its pieces and acts, the refusal cue kept (rule 41).
- The owner is handed only `KitParts`, its `ModeAsker` and what its entries need; it is not handed `ModeChoices` (Title is not Game flow's).
- Stage 10 wiring of the owner is in Boot story 014's file list; this story provides the owner and the scene and a test App that builds them.

---

## Out of Scope

- Story 003: the entries' states and reasons. Story 004: the look and screenshots. Story 005: Quit.
- Options, load and save slots: system 35's, when its GDD is written.

---

## Files

- `src/ui/screens/title/title_screen.tscn`, `src/ui/screens/title/title_screen.gd`, `src/ui/screens/title/title_owner.gd`
- `tests/integration/title/title_screen_shown_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_screen_shown_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/title/title_screen_shown_test.gd`, 4 tests, passing

---

## Dependencies

- Depends on: `production/epics/title-screen/story-001-title-mode-row.md`; `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`, `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`, `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`

## Completion Notes (2026-12-13)

Complete: the acceptance criterion is met by `tests/integration/title/title_screen_shown_test.gd` (4 tests). It boots the real App to stage 13 over the shipped data and text, then runs the frame loop by hand one frame at a time.

- Built: `src/ui/screens/title/title_screen.tscn` and `title_screen.gd` (`TitleScreen`, a `KitScreen` with a table, a sheet plate placed against the sheet frame, the name label and three `KitChoice` entries; `definition()` is rule 19's definition); `src/ui/screens/title/title_owner.gd` (`TitleOwner.build(parts, screens, asker)`, which instantiates once, calls `setup(parts)` before any `add_child`, defines the screen and keeps the handle). `BootStages._build_title` runs at stage 10 (f) right after `_build_kit`, makes the owner's `ModeAsker(&"title")` and appends the owner to `built`. At stage 11, `Wiring.wire_kit` (mode_changed, top_changed, asker_told) is called, which is interface-kit story 010 ruling 5. So is `Wiring.wire_input` (top_changed to `InputSystem._on_top_changed`, from input story 014's rulings). Their four pairs are gone from `WiringCatalogue.NOT_YET_WIRED`. The kit hides `OverWorld` while a sheet is on top (ADR-0011 Decision 1's table). The kit also frees its kept roots that are out of the tree on `NOTIFICATION_PREDELETE`, so a never-shown title does not leak when App leaves without `close_if_asked`.
- Seen failing first: `BROKEN  res://tests/integration/title/title_screen_shown_test.gd: the suite does not load` (no `TitleOwner` yet).
- Tests changed to match: `tests/integration/app/app_wiring_test.gd` `_listeners` names the kit. `tests/integration/app/app_boot_stage_one_test.gd` expects the `TitleOwner` in `built` between the kit and the options handout.
- Real game: `production/qa/evidence/title-story-002-title-screen-shown/01-real-game-title-1152x648.png` (xvfb, gl_compatibility, Movie Maker frame 90, recorded at the project's unset viewport size of 1152x648). The look is the kit's stand-in look. Story 004 brings the art bible's.
- For the lead: `TitleOwner` has no `Services` field (services.gd was not in this run's files); it lives in `built` only. ADR-0005 G13 asks for a field per module.
