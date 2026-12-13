# Story 006: The kit stands in its layers with its two steps, and the window never shrinks below 1280x720

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`, with App's stage lines)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0011 Decision 1's tree: `InterfaceLayer` (CanvasLayer 10, unscaled) holds `Kit` with `OverWorld`, `Screens` and `Notices`, then `Pointer`; `FailureLayer` stays at 100. The kit's step runs in `f2_input` after `read_input`, its `present` first in `f6_present`. Each step first reads `WindowSize` and the options last handed, refills `UiUnits` on a change and lays out top down. Rule 5 holds the window at 1280x720 or more.

**GDD**: `design/gdd/interface-foundation.md` (rules 5, 18; AC-06)
**Requirement**: `TR-ui-008`, `TR-ui-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0011 Decision 1 (the tree), Decision 2 rule 6 (App sets `Window.min_size` at stage 1 to the smaller of `min_window` and the usable rect), Decision 6's step table (`Kit.step_interface` in `f2_input` after `read_input`; `Kit.present` first in `f6_present`), Key Interfaces `Kit.setup(...)` and `set_options(...)` (only stores). ADR-0004 Decision 2: steps registered by App at stage 12 in the table's order.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: all Accepted. `WorldDisplay` (ADR-0002) is not built: the layer at 0 is left out. Ready.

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
- `min_size` at stage 1 is a line in `boot_stages.gd` (Boot epic's file, named here because ADR-0011 Decision 2 rule 6 gives it).

---

## Out of Scope

- Stage 10's construction order and the options handout: Boot story 014.
- Story 010: screens added under `Screens`.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/kit_layers.gd`, `project.godot`, `src/app/boot_stages.gd` (stage 1 `min_size`)
- `tests/integration/ui/ui_kit_layers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_kit_layers_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-002-text-size-and-line-length-formulas.md`, `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`; `production/epics/frame-loop-and-modes/story-002-add-step-refuses-unknown-and-late.md`
- Unlocks: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`
