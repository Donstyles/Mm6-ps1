# Story 007: Plates, labels and choices draw each of the five states by shape, seen on the kit sheet

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation, `src/ui/kit/`)
> **Type**: UI
> **Estimate**: L
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the kit sheet (`src/ui/screens/kit_sheet/`, development builds only) at 1920x1080 showing every focusable piece of this story in each of the five states, **WHEN** a screenshot is taken and a greyscale copy made, **THEN** both are retained in `production/qa/evidence/interface-kit-story-007-five-states/`, and in the greyscale copy each state shows its own shape signs and no other's (Rest: no hand, no stroke; Focused: hand and stroke; Pressed: hand against the words and a heavy stroke, or set in its seat; Unavailable: stroke through, no hand; Unavailable with focus: stroke and hand).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-004-shipped-look-with-stand-in-faces-and-materials.md`, `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`
- Unlocks: `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`, `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`
