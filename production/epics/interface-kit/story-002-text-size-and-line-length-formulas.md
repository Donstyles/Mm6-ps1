# Story 002: Formula 5 picks the first text size, and formula 8 gives characters to a line

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

While the player has never chosen a text size, formula 5 picks one from the display so the reading face is never under its floor (rule 36). Formula 8 sets how many characters a block holds per line at each size (rule 37). The title's reason line is reading-face text, so the size must be known before it is drawn.

**GDD**: `design/gdd/interface-foundation.md` (formulas 5 and 8; rule 36; AC-46, AC-49)
**Requirement**: `TR-ui-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2 rule 4: Standard, Large, Largest multiply the reading body by 1, 1.5, 2; while `text_size_set` is false the size is formula 5's, worked on every resize. `UiFormulas` holds `floor_met` (formula 5) and `line_chars` (formula 8).
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted (see story 001). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); pure GDScript here
**Engine Notes**: None.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: the kit multiplies its own sizes by `ui_scale`. (ADR-0011 D2)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-46 and AC-49:*

- [ ] **GIVEN** the starting values, **WHEN** formula 5 is worked for a first launch, **THEN** the text size is Standard at 1920x1080, 1680x1050 and 1280x720, Large at 1280x1024, 1600x1200, 1024x600 and 800x450, and Largest at 640x360; **AND WHEN** formula 8 is worked, **THEN** a block 210 units wide holds 54, 36 and 27 characters at the three sizes, one 288 wide holds 74 at Standard, and one 190 wide holds 49 at Standard and 24 at Largest.

---

## Implementation Notes

- `floor_met(window_px, size, knobs)` and `line_chars(width_u, size, knobs)` in `ui_formulas.gd`; the reading body and `text_floor` knobs come from the kit's knobs file (story 003).

---

## Out of Scope

- Story 013: the faces measured on screen. Story 014: words fitting their pieces.

---

## Files

- `src/ui/kit/ui_formulas.gd`
- `tests/unit/ui/ui_formulas_text_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_formulas_text_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (7 tests)

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-001-ui-formulas-scale-canvas-and-frames.md`
- Unlocks: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`

---

## Completion Notes

**Completed**: 2026-12-13
- Added `reading_body`, `floor_met`, `default_text_size` (formula 5) and `line_chars` (formula 8) to `src/ui/kit/ui_formulas.gd`; tests in `tests/unit/ui/ui_formulas_text_test.gd` (7 tests: every AC-46 and AC-49 figure).
- Seen failing first: `SCRIPT ERROR: Parse Error: Static function "default_text_size()" not found in base "UiFormulas".`
- Choices for a lead: the formulas take their knobs as plain arguments (`body_floor_div`, `body_px_min`, `avg_advance_u`) rather than the knobs record, so they stay pure. Formula 8 uses one Standard figure, `avg_advance` 3.85, multiplied by the size factor (5.775 and 7.70 against the GDD's 5.78 and 7.71); every AC figure comes out the same. The size factors 1, 1.5, 2 and the reading body 10 are consts (rule 36 and the GDD's "not knobs").
