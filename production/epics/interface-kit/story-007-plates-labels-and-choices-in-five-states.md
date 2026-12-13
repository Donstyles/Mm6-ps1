# Story 007: Plates, labels and choices draw each of the five states by shape, seen on the kit sheet

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation, `src/ui/kit/`)
> **Type**: UI
> **Estimate**: L
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 7: state is carried by shape, so it survives greyscale: Rest has no hand and no stroke; Focused the brass hand and the stroke under the words; Pressed the hand driven against the words and a heavy stroke, or the piece set in its seat; Unavailable the stroke through with no hand; Unavailable with focus that stroke and the hand. The kit sheet is the developers' screen where this system's screenshots are taken (GDD UI Requirements). The title uses `KitPlate`, `KitLabel` and `KitChoice`; Guideline 9 names them first.

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 7; AC-08); `design/art/art-bible.md` (Section 7; interface shape grammar); `design/ux/interaction-patterns.md` (Brass Hand Focus; Choice; Unavailable Piece with Reason)
**Requirement**: `TR-ui-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 3: each kind a `KitPiece` subclass drawing in `_draw()` from its look entry: nine-slice plates with margins in units, shadow as a second nine-slice, lettering as its own `TextLine`; one `queue_redraw()` per drawn change. Decision 4: `Focus` draws the one brass hand beside the focused piece. Guideline 9: the first story builds `KitPlate`, `KitLabel`, `KitChoice`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted (see story 001). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `TextLine` (P2) for lettering; screenshots need a display (`.claude/docs/run-and-observe.md`).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: one `queue_redraw` per change; textures with mipmaps. (ADR-0011 Guidelines)
- Forbidden: a Container, Theme resource or Label in a kit piece; a kit piece connects no engine signal and has no `_gui_input`. (ADR-0011 D2, D3)

---

## Acceptance Criteria

*From Interface foundation AC-08:*

- [x] **GIVEN** the kit sheet (`src/ui/screens/kit_sheet/`, development builds only) at 1920x1080 showing every focusable piece of this story in each of the five states, **WHEN** a screenshot is taken and a greyscale copy made, **THEN** both are retained in `production/qa/evidence/interface-kit-story-007-five-states/`, and in the greyscale copy each state shows its own shape signs and no other's (Rest: no hand, no stroke; Focused: hand and stroke; Pressed: hand against the words and a heavy stroke, or set in its seat; Unavailable: stroke through, no hand; Unavailable with focus: stroke and hand).

---

## Implementation Notes

- `kit_plate.gd`, `kit_label.gd`, `kit_choice.gd`, `piece_state.gd`; the kit sheet is a `KitScreen` scene shown by a debug key, made and wired only when `OS.is_debug_build()`.
- Words through `Text` keys of a `kit_sheet` group (development text).

---

## Out of Scope

- Story 013: the faces' sizes. Story 038: dragging these pieces in the editor.

---

## Files

- `src/ui/kit/kit_plate.gd`, `src/ui/kit/kit_label.gd`, `src/ui/kit/kit_choice.gd`, `src/ui/kit/piece_state.gd`
- `src/ui/screens/kit_sheet/kit_sheet.tscn`, `kit_sheet.gd`
- `production/qa/evidence/interface-kit-story-007-five-states/01-five-states.png`, `02-five-states-grey.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the two retained screenshots in `production/qa/evidence/interface-kit-story-007-five-states/`.

**Status**: [x] Created: `production/qa/evidence/interface-kit-story-007-five-states/01-five-states.png` and `02-five-states-grey.png` (1920x1080, real renderer under xvfb, opengl3 / gl_compatibility), plus `tests/unit/ui/ui_piece_states_test.gd` (6) and one added shipped-rows test in `tests/integration/ui/ui_shipped_look_test.gd`.

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-004-shipped-look-with-stand-in-faces-and-materials.md`, `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`
- Unlocks: `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`, `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`

## Completion Notes

**Completed**: 2026-12-13
- **Built**: `src/ui/kit/kit_plate.gd` (`KitPlate`, `look_kind` export: `plate` or `table_top`; flat ground tone), `kit_label.gd` (`KitLabel`), `kit_choice.gd` (`KitChoice`: `stroke_kind`, `stroke_px`, `hand_side`, `hand_rect_u`), `kit_hand.gd` (`KitHand`, the brass hand: a brass drop with a point, cut edge in `dark_cut`), `kit_lettered.gd` (`KitLettered`, the shared one-line base: words through `Text` as one `TextLine` in the row's voice and ink). `KitPiece` gains `drawn_look()` (unavailable maps Rest to Unavailable and any focused look to Unavailable with focus, never Pressed), `entry_now()` and `_look_kind()`; `set_look`/`set_unavailable` reset lettering on a change. `UiFormulas` gains `HAND_BODY` 17, `TITLE_BODY` 25 (rule 35 starting figures, kept like `READING_BODY`) and `voice_body`. `piece_state.gd` was already built in story 005.
- **Data**: the five states' shape signs are look-row data, so the art director can retune them: new optional `ui_look.json` fields `stroke` (`none`/`under`/`through`), `stroke_u`, `hand` (`none`/`left`/`above`), `hand_gap_u`, `size_u`; the schema refuses a stroke with no width. Shipped: Focused under 1.0 u, hand gap 3.0; Pressed under 2.0 u, gap 0.5; Unavailable through 1.0; Unavailable with focus through 1.0 and the hand; brass hand 12x9 u, edge 0.5 u. Choice and label rows have margins `[2, 0, 2, 0]`.
- **Kit sheet**: `src/ui/screens/kit_sheet/kit_sheet.tscn` and `kit_sheet.gd` (`KitSheet`, `setup(parts)`, `lay_out_sheet()`, `allowed()` is `OS.is_debug_build()`). Words: `assets/text/en/ui.json`, keys `ui.kit_sheet.*`. Capture: `tests/visual/kit_sheet_capture.tscn`.
- **Seen failing first** (tests written before any code, `bash tests/run.sh ui_`): `SCRIPT ERROR: Parse Error: Could not find type "KitChoice" in the current scope.` (and the same for `KitLabel`, `KitPlate`), and in the shipped test `SCRIPT ERROR: Invalid access to property or key 'stroke' on a base object of type 'RefCounted (KitLookEntry)'.`; the story 003 data test then reported the new fields as `found unknown key "hand"; ignored`.
- **Bite proved** by breaking `drawn_look()` on purpose (ignoring the unavailable flag) and restoring it: `FAIL    tests/unit/ui/ui_piece_states_test.gd::test_the_unavailable_flag_draws_the_two_unavailable_looks` / `line 101: expected 3, got 0`, `5 passed, 1 failed`.
- **Suite**: `bash tests/run.sh` 735 passed, 0 failed, 115 suites load; `selfcheck.sh` and `spine_check.sh .` exit 0. `ui_look_data_test.gd` counts raised 7 to 9 and 6 to 8, because the test factory now has a label and a brass hand row.
- **Screenshots**: colour, with the oak table top, a flat vellum sheet, the title, five state rows and a label. Greyscale: Rest has no hand and no stroke; Focused has the hand and one thin stroke under the words; Pressed has the hand touching the words and a heavy stroke under them; Unavailable has a stroke through and no hand; Unavailable with focus has the stroke through and the hand. What is wrong (all stand-ins, per the rulings): plates are flat rectangles with no material, trim, chamfer or shadow; the fallback face is a sans, not a pen hand; the brass hand is a plain drawn drop, small next to the 17-unit hand face; no reason line yet (story 011), so the reason text is not shown.

**For a lead / not done here:**
1. **The debug key** that shows the sheet is App's wiring (`src/app/`, not edited): when `KitSheet.allowed()`, App instances `res://src/ui/screens/kit_sheet/kit_sheet.tscn`, calls `setup(parts)` then `lay_out_sheet()` and shows it under `Screens` on a debug-only action. That needs an input action name from the input epic and a story for App (Boot story 014 or a debug story).
2. **Where the hand is drawn**: ADR-0011 D4 has `Focus` draw the one hand. Here the choice only says where it goes (`hand_rect_u()`) and `KitHand` draws it; the sheet places one per sample because it shows five states at once. Story 008's `Focus` should own one `KitHand`.
3. **The shape signs are data** (new look-row fields above), not code. Confirm, or rule they are fixed by rule 7 in code.
4. **The text group**: the story asked for a `kit_sheet` group, but `Text.GROUPS` is fixed (`src/core/text/text.gd`, not this epic's file), so the keys are `ui.kit_sheet.*` in a new `assets/text/en/ui.json`. That file also ships in release builds; ruling needed on whether development text should be left out of a shipped build.
5. `KitSheet` extends `KitPiece` until `KitScreen` exists (stories 009 and 010).

### Lead rulings (2026-12-13)

1. **Debug key:** owed to App. App instances `KitSheet` under `Screens` only when `KitSheet.allowed()` is true, on a debug-only action. It goes in with the first App story that touches stage 10 screens.
2. **Who draws the hand:** agreed. Story 008's `Focus` owns the single `KitHand`; the sheet's five hands are a sheet-only exception.
3. **Shape signs as data:** confirmed. Rule 7's signs stay look-row data so the art director can tune them.
4. **Text group:** `ui.kit_sheet.*` in `assets/text/en/ui.json` stands. Development-only keys ship for now; leaving them out of release builds is a release-checklist item, not this epic's.
5. **KitSheet base:** fine until `KitScreen` lands (stories 009 and 010), which then rebases it.
