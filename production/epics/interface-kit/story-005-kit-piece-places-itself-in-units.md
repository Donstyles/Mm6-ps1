# Story 005: A `KitPiece` places itself from its unit rect, and neighbouring pieces share pixel edges at every scale

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every piece is a `KitPiece`, a `@tool` `Control` that takes no engine input. In the game its `place_u` against `anchor_to` is the source and `position` and `size` are outputs of `lay_out()`. An edge at `u` units is at pixel `round(u * ui_scale)`; a line `t` units thick is `max(1, round(t * ui_scale))` pixels, so shared edges stay shared and every line of one kind has one width.

**GDD**: `design/gdd/interface-foundation.md` (rules 1 to 4, 6; formula 3)
**Requirement**: `TR-ui-002`, `TR-ui-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2 rules 2 and 3 (edge and line rounding; lettering in whole pixels). Decision 3: `KitPiece` with `focus_mode` ACCESSIBILITY or NONE, `MOUSE_FILTER_IGNORE`, `auto_translate_mode` disabled, `_get_minimum_size()` zero; `setup_piece(parts)` before `add_child`; `lay_out()` from `UiUnits.rect_px`; `describe()` appends itself then its shown children. Guideline 2: position and size only in `lay_out`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted (see story 001). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.5 `FOCUS_ACCESSIBILITY`; probe P1 (a `Label` refuses a size below its text, hence none).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: every piece is a `KitPiece`, focus mode ACCESSIBILITY or NONE, `MOUSE_FILTER_IGNORE`, `auto_translate_mode` off, minimum size zero, set up by `setup_piece`. (ADR-0011 D3)
- Required: position and size are set only in `lay_out`. (ADR-0011 Guidelines)
- Forbidden: never write `scale`, `rotation` or anchors. (ADR-0011 Guidelines)

---

## Acceptance Criteria

*From ADR-0011 Validation 1 (second half) and Decision 3:*

- [ ] **GIVEN** a row of test `KitPiece`s with adjacent unit rects and 1-unit borders under `scene_root`, with a `FixedWindowSize` of 1366x768 and then 2560x1080, **WHEN** each is set up with `setup_piece` and laid out, **THEN** every pair of neighbours shares a pixel edge, every 1-unit line has one width, each piece's `position` and `size` equal `UiUnits.rect_px` of its anchored unit rect minus its parent's pixel origin, each has zero minimum size, `MOUSE_FILTER_IGNORE` and an allowed focus mode, and `describe()` lists them in order.

---

## Implementation Notes

- `src/ui/kit/kit_piece.gd` (`enum Anchor`), `kit_parts.gd`, `ui_units.gd` (made by App, refilled in place, `revision`), `window_size.gd` (narrow base) and `tests/support/fakes/fixed_window_size.gd`.
- The editor path (`derive_place()`) is story 038.

---

## Out of Scope

- Story 007: drawing pieces in their states. Story 038: the editor drag.

---

## Files

- `src/ui/kit/kit_piece.gd`, `src/ui/kit/kit_parts.gd`, `src/ui/kit/ui_units.gd`, `src/ui/kit/window_size.gd`
- `tests/support/fakes/fixed_window_size.gd`
- `tests/unit/ui/ui_piece_layout_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_piece_layout_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-001-ui-formulas-scale-canvas-and-frames.md`
- Unlocks: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`, `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
