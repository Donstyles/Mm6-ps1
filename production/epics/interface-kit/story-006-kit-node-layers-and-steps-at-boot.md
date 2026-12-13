# Story 006: The kit stands in its layers with its two steps, and the window never shrinks below 1280x720

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`, with App's stage lines)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

ADR-0011 Decision 1's tree: `InterfaceLayer` (CanvasLayer 10, unscaled) holds `Kit` with `OverWorld`, `Screens` and `Notices`, then `Pointer`; `FailureLayer` stays at 100. The kit's step runs in `f2_input` after `read_input`, its `present` first in `f6_present`. Each step first reads `WindowSize` and the options last handed, refills `UiUnits` on a change and lays out top down. Rule 5 holds the window at 1280x720 or more.

**GDD**: `design/gdd/interface-foundation.md` (rules 5, 18; AC-06)
**Requirement**: `TR-ui-008`, `TR-ui-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0011 Decision 1 (the tree), Decision 2 rule 6 (App sets `Window.min_size` at the end of stage 2 (amendment 2026-12-13) to the smaller of `min_window` and the usable rect), Decision 6's step table (`Kit.step_interface` in `f2_input` after `read_input`; `Kit.present` first in `f6_present`), Key Interfaces `Kit.setup(...)` and `set_options(...)` (only stores). ADR-0004 Decision 2: steps registered by App at stage 12 in the table's order.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: all Accepted. `WorldDisplay` (ADR-0002, Accepted 2026-12-13) is not built: the layer at 0 is left out. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.7 stretch defaults: pin `display/window/stretch/mode="disabled"` and `gui/common/show_focus_state_on_pointer_event=0` in `project.godot` with a comment citing ADR-0011.

**Control Manifest Rules (Presentation, ADR-0011; Foundation, ADR-0004)**:
- Required: `InterfaceLayer` is a CanvasLayer at 10; `FailureLayer` at 100. (ADR-0011 D1)
- Required: `project.godot` pins `gui/common/show_focus_state_on_pointer_event=0`; stretch disabled, `content_scale_factor` 1. (ADR-0011 D2, Engine Compatibility)
- Required: a step is added with `add_step(phase, step)` by App at Boot stage 12 only. (ADR-0004 D2)
- Forbidden: root stretch, `content_scale_factor`, `oversampling_override`. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From Interface foundation AC-06 and ADR-0011 Decisions 1, 2 and 6:*

- [ ] **GIVEN** a test App with the kit set up and added at stage 10 and its steps registered at stage 12, **WHEN** it runs windowed and the window is dragged (scripted `size` writes) to 1000x600 and then resized to 1600x900, **THEN** the window stays at 1280x720 for the drag, the tree under `InterfaceLayer` (layer 10) is Kit with OverWorld, Screens and Notices, then Pointer; `step_interface` runs after `read_input` in `f2_input` and `present` first in `f6_present`; on the resize frame `UiUnits` is refilled once, its `revision` rises by one and ui_scale reads 2.5; `set_options` only stored its values; and no fault is logged.

---

## Implementation Notes

- `src/ui/kit/kit.gd` (`Kit.setup`, `step_interface`, `present`, `set_options`, `teardown`), `kit_layers.gd`; App's `WindowSize` adapter is listed in Boot story 014's files.
- `min_size` is set at the end of stage 2 by `BootStages.stage_2_window` in `boot_stages.gd` (Boot epic's file, named here because ADR-0011 Decision 2 rule 6 gives it), with `UiFormulas.window_floor` in `ui_formulas.gd` and its unit test; ruled 2026-12-13, see Rulings below. Where this story says "stage 1" for `min_size` (the Decision Summary, Files), read "end of stage 2".

---

## Out of Scope

- Stage 10's construction order and the options handout: Boot story 014.
- Story 010: screens added under `Screens`.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/kit_layers.gd`, `project.godot`, `src/app/boot_stages.gd` (`stage_2_window`), `src/app/app.gd` (calls it after stage 2)
- `tests/integration/ui/ui_kit_layers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_kit_layers_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created: `tests/integration/ui/ui_kit_layers_test.gd` (9 tests) and `tests/unit/ui/ui_formulas_window_test.gd` (5 tests, amendment C's four cases plus the rect's position), passing under `bash tests/run.sh` (682 passed, 0 failed).

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-002-text-size-and-line-length-formulas.md`, `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`; `production/epics/frame-loop-and-modes/story-002-add-step-refuses-unknown-and-late.md`
- Unlocks: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`

## Notes (2026-12-13, before the build)

**Question for a lead (blocks the stage 1 line):** ADR-0011 Decision 2 rule 6 has App set `Window.min_size` at Boot stage 1 from `min_window`, but `min_window` is a knob of `assets/data/ui/ui_knobs.json`, which the catalogue reads at stage 2; at stage 1 there is no `KitKnobs` record, and a 1280x720 number in code is a knob hard-coded. Options: (a) move the line to the end of stage 2 (after the catalogue, beside the kit schema), or to stage 10 where the kit is built; (b) make `min_window` a "design, not knob" constant. Recommended (a), end of stage 2.

**Probe (4.7.2 headless, the test runner's display):** `DisplayServer.screen_get_usable_rect()` is `[P: (0, 0), S: (0, 0)]`, so "the smaller of `min_window` and the usable rect" is 0x0 headless and would hold nothing; the headless root window takes `min_size` and clamps scripted `size` writes (see the run below). The test therefore needs the usable-rect rule to ignore an empty rect (a one-line choice for the lead: "an empty usable rect counts as no limit").

Other choices the builder will make unless told otherwise: `Kit.setup` takes `parts` and `window` now and gains its other ports (`ReaderState`, `ModeRequests`, `ModeChoices`, `ModeAsker`, `InputRequests`, `SoundRequests`, `HeroPicks`) with the stories that use them; `OverWorld`, `Screens` and `Notices` are `KitPiece`s filling the canvas (the ADR draws them as `Control`, but the kit lays them out); the test's App is a rig with the real `FrameLoop` and a stand-in `read_input` step, as Input's `read_input` is not yet registered at stage 12.

## Rulings (2026-12-13, technical director; ADR-0011 Amendment 2026-12-13)

The question above is answered and the story is Ready.

1. **The anchor enum** is `KitPiece.AnchorTo` (same values), as built; `KitPiece.Anchor` collides with `Control.Anchor` on 4.7.2. ADR-0011 amendment A.
2. **The stage 1 line moves to the end of stage 2** (option a): `BootStages.stage_2_window(services, window, usable)`, called by App right after `stage_2` returns a report that does not stop Boot; it reads `KitKnobs.min_window` from the catalogue, and a missing record is one fault and no floor. `stage_2`'s signature is unchanged. Option b is not taken: the GDD keeps `min_window` in data. ADR-0011 amendment B; ADR-0005 second amendment of the same date.
3. **An empty usable rect is no limit.** `UiFormulas.window_floor(min_window: Vector2i, usable: Rect2i) -> Vector2i`: no area gives `min_window`, else the smaller each way; nothing logged. Unit cases in ADR-0011 amendment C (add them to the story's test or a `tests/unit/ui/` formula test).
4. **The builder's defaults are confirmed** (ADR-0011 amendment D): `Kit.setup(parts, window)` now, each other port added by the story that first uses it, in the Key Interfaces' order and with no default value; `OverWorld`, `Screens` and `Notices` are plain `KitPiece`s with `anchor_to` `PARENT` whose `place_u` only the kit sets to the canvas on each change; the rig uses the real `FrameLoop` and a stand-in `read_input` step kept in `tests/`, sets the floor through `BootStages.stage_2_window`, and restores the root window's `min_size` and `size` in teardown.

## Build notes (2026-12-13)

- **Seen failing** (tests written first, `bash tests/run.sh ui_`, before any code):
  `SCRIPT ERROR: Parse Error: Static function "window_floor()" not found in base "UiFormulas".` and
  `SCRIPT ERROR: Parse Error: Could not find base class "Kit".`, ending
  `38 passed, 0 failed, 2 suites do not load, 5 suites, 38 tests run`.
- **Bites, proved by breaking on purpose and restoring:** the pin set to 1 and `window_floor` made to
  ignore `has_area()` gave `47 passed, 5 failed` (the pin test, both floor tests in the rig, the two
  empty-rect unit cases); the kit's change guard removed gave
  `line 205: no refill without a change expected 3, got 4`.
- **Built:** `src/ui/kit/kit.gd` (`setup(parts, window)`, `layers`, `set_options` storing only,
  `step_interface` doing step 1 (units and layout on a window or options change), `present` empty
  for now, `teardown`), `src/ui/kit/kit_layers.gd` (the abstract view; the kit's inner view reads
  "no top" until story 010 records `top_changed`), `UiFormulas.window_floor`.
- **App lines:** `BootStages.stage_2_window(services, window, usable)` added after `stage_2`; a
  missing record is the catalogue's one fault and no floor (no second fault added). `App._ready`
  calls it when the report does not stop Boot. `project.godot` gains `[display]`
  `window/stretch/mode="disabled"`, `window/stretch/scale=1.0` and `[gui]`
  `common/show_focus_state_on_pointer_event=0`, each with an ADR-0011 comment.
- **The rig** builds `InterfaceLayer` (layer 10) and a plain `Node2D` named `Pointer` in place of
  `KitPointer` (story 019); App's stage 10 lines and its `WindowSize` adapter stay Boot story 014's.
- **For a lead:** App boot tests now set the shared root window's `min_size` (1280x720 headless)
  and do not put it back; nothing in the suite reads it today.

**Lead rulings, 2026-12-13 (after the build):** choices 1, 2 and 4 are accepted. The tree and
layer-number checks test the rig's stand-in for App until boot story 014 builds `InterfaceLayer`
and `Pointer` for real; that story re-runs them against App. Choice 3 (App boot tests leave the
root window's `min_size` set) is accepted for now; a test that reads the root window must set it
itself.
