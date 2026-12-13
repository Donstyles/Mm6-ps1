# Story 014: Longer words still fit their pieces, a one-line piece ends in an ellipsis, and a size change keeps the reader's place

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 37: words fit; a one-line piece that cannot hold its words ends in an ellipsis and the reason line shows them in full while it has focus; a text block breaks and scrolls. A change of text size keeps the first word of the top line in view.

**GDD**: `design/gdd/interface-foundation.md` (rule 37; Edge Cases; AC-48, AC-50)
**Requirement**: `TR-ui-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 9: a one-line piece is a `TextLine` with `OVERRUN_TRIM_ELLIPSIS`, full words on the reason line while focused; a text block a `TextParagraph` with `BREAK_ADAPTIVE`, scrolled by formula 7; a piece never draws outside its rect. Decision 2: the layout is redone in the frame a change is found; scroll row kept.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `TextLine`, `TextParagraph` (P2); the Advanced text server stays in exports.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: words come through Text. (ADR-0011 D9)
- Forbidden: a Label in a kit piece. (ADR-0011 D3)

---

## Acceptance Criteria

*From Interface foundation AC-48 and AC-50:*

- [ ] **GIVEN** a test language 40% longer than English, **WHEN** the kit sheet is shown at each text size and screenshots retained in `production/qa/evidence/interface-kit-story-014-fitting/`, **THEN** no word is clipped by a box or runs under another piece; an entry 60% longer in a one-line piece ends in an ellipsis and the reason line shows it in full while it has focus; **AND GIVEN** a text block scrolled with its fortieth line at the top, **WHEN** the text size changes, **THEN** the first word of that line is in view on the next frame (automated check in `tests/integration/ui/ui_text_fit_test.gd`).

---

## Implementation Notes

- The test languages are fixtures under `tests/fixtures/text/` (never shipped).

---

## Out of Scope

- The pseudo-language check over every screen (AC-45, TR-ui-011): data-and-text epic.

---

## Files

- `src/ui/kit/kit_label.gd`, `src/ui/kit/kit_text_block.gd`
- `tests/fixtures/text/long40/`, `tests/integration/ui/ui_text_fit_test.gd`
- `production/qa/evidence/interface-kit-story-014-fitting/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots in `production/qa/evidence/interface-kit-story-014-fitting/` and `tests/integration/ui/ui_text_fit_test.gd` passing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-013-three-voices-measured-on-the-kit-sheet.md`, `production/epics/interface-kit/story-032-rows-scroll-into-view.md`
- Unlocks: None

### Carried in from story 013 (2026-12-13)

The kit sheet's `KitTextBlock` is 520 units wide, over formula 8's block width: at Standard a line runs about 135 characters and the block ends on a lone "it." at Standard and Largest. Fix the width here. The reason line starts 6 px left of the other words because its look row has no margins: check it here too.
