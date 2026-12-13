# Story 005: A `KitPiece` places itself from its unit rect, and neighbouring pieces share pixel edges at every scale

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

**Status**: [x] Created and passing (6 tests)

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-001-ui-formulas-scale-canvas-and-frames.md`
- Unlocks: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`, `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`

## Completion Notes

**Completed**: 2026-12-13
- `src/ui/kit/kit_piece.gd` (`KitPiece`, `@tool` Control): `_init` sets `MOUSE_FILTER_IGNORE`, focus `FOCUS_ACCESSIBILITY` when `takes_focus()` else `FOCUS_NONE`, `AUTO_TRANSLATE_MODE_DISABLED`; `_get_minimum_size()` zero; `setup_piece(parts)` stores only; `lay_out(parent_origin_u)` is the only writer of `position` and `size` (absolute unit rect by `UiUnits.anchor_rect`, pixels by `rect_px`, minus the parent's pixel origin), one `queue_redraw()` when the pixel rect or the units revision moved, then its child pieces; `set_look`, `set_unavailable`, `describe` (itself, then shown child pieces), `access_fill`, `rect_u()`, `piece_kind()`. `derive_place()` is story 038.
- `src/ui/kit/ui_units.gd` (`UiUnits`, `refill(window, text_size, text_size_set, plain, motion)` raises `revision()` by one each call; formula 5's size while never set; `below_comfort()` from `min_window`), `kit_parts.gd`, `window_size.gd` (`@abstract`), `piece_state.gd` (needed by `describe`; story 007 lists it too), `ui_formulas.gd` gains `edge_px` and `line_px` (Key Interfaces). Fake: `tests/support/fakes/fixed_window_size.gd`.
- Test: `tests/unit/ui/ui_piece_layout_test.gd` (6), at 1366x768 and 2560x1080 with fractional unit places.
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find base class "KitPiece".` Then, with the code written, `SCRIPT ERROR: Parse Error: Value of type "KitPiece.Anchor" cannot be assigned to a variable of type "Control.Anchor".` (see deviation). The tests then passed at once, so `UiUnits.rect_px` was broken on purpose (size rounded from the unit size, not from the two rounded edges): `FAIL    tests/unit/ui/ui_piece_layout_test.gd::test_neighbours_share_pixel_edges_and_lines_have_one_width_at_each_window` / `line 133: cells 0 and 1 share an edge at (1366, 768) expected 79.0, got 80.0` and `3 passed, 3 failed`; restored, 6 passed.
- Deviation for a lead: ADR-0011 Key Interfaces names the enum `KitPiece.Anchor`; on 4.7.2 that shadows `Control.Anchor` and the export `anchor_to` will not parse. It is `KitPiece.AnchorTo` (same values). The ADR's "every public name was checked" note missed enums; ADR-0011 wants the one-word fix.
