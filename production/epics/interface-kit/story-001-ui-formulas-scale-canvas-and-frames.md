# Story 001: `UiFormulas` gives ui_scale, the canvas, the two frames and an anchored piece's place at every supported shape

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Every size in the interface is in units, and a unit is `ui_scale` window pixels. Formula 1 gives `ui_scale` from the window, formula 2 the canvas (`canvas_h` 360 to 480), formula 3 the sheet frame and the edge frame; rule 4 anchors a piece to a frame. These are pure functions every later story and the title's layout rest on.

**GDD**: `design/gdd/interface-foundation.md` (formulas 1 to 3; rules 3 to 5; AC-01, AC-02, AC-03, AC-05, AC-69)
**Requirement**: `TR-ui-002`, `TR-ui-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2: the kit multiplies its own sizes; `ui_scale` by formula 1, canvas by formula 2, frames by formula 3, all in `UiFormulas` (pure, static) and held by one `UiUnits`. Key Interfaces: `src/ui/kit/ui_formulas.gd` holds formulas 1 to 9 and Decision 2's rounding.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted; its ADR-0002 dependency covers only `WorldDisplay` and chip placement, not built here (acceptance decision 2026-12-13, answer 1). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); this story is pure GDScript
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: the kit multiplies its own sizes by `ui_scale`; the engine scales nothing. (ADR-0011 D2)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)
- Required: every number comes from data; the formulas take their knobs as arguments. (coding standards; ADR-0007)

---

## Acceptance Criteria

*From Interface foundation AC-01, AC-02, AC-03, AC-05 and AC-69 (ADR-0011 Validation 1, first half):*

- [ ] **GIVEN** the starting knobs, **WHEN** `UiFormulas` is asked for each GDD example, **THEN** ui_scale is 2.0, 3.0, 4.0, 6.0 at 1280x720, 1920x1080, 2560x1440, 3840x2160, and 2.625, 2.133, 4.0, 3.0, 1.997 at 1680x1050, 1366x768, 3440x1440, 2560x1080, 1279x719 (three decimals); the canvas is 853.3x360, 640.3x360, 640x400 at 2560x1080, 1366x768, 1680x1050; the frames are AC-03's figures at 3440x1440, 1280x800 and 1680x1050 and AC-69's at 1920x1440 and 5120x1440; and a 100-unit test piece anchored to the edge frame's top right or bottom centre lands where AC-05 and AC-69 say.

---

## Implementation Notes

- `src/ui/kit/ui_formulas.gd`: static `ui_scale`, `canvas`, `frames`, `anchor_rect`; knobs (`canvas_h` limits, `edge_margin`) come from the kit's knob record, passed in.
- Rounding (Decision 2 rule 2) lives here too, tested in story 005 with the pieces.

---

## Out of Scope

- Story 002: formulas 5 and 8. Story 005: pixel edges of laid-out pieces. Story 016: formula 9.

---

## Files

- `src/ui/kit/ui_formulas.gd`
- `tests/unit/ui/ui_formulas_canvas_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_formulas_canvas_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (10 tests)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/interface-kit/story-002-text-size-and-line-length-formulas.md`, `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`

---

## Completion Notes

**Completed**: 2026-12-13
- Built `src/ui/kit/ui_formulas.gd` (formulas 1 to 3, rule 4's `anchor_rect`) and `tests/unit/ui/ui_formulas_canvas_test.gd` (10 tests, all GDD examples of AC-01, AC-02, AC-03, AC-05, AC-69).
- Seen failing first: `SCRIPT ERROR: Parse Error: Identifier "UiFormulas" not declared in the current scope.` (suite would not load before the class existed).
- Choices for a lead: the anchors are `UiFormulas.ANCHOR_*` ints with the same numbers as `KitPiece.Anchor` (story 005), so the pure formulas need no Control type. Against an edge-frame anchor a piece sits `edge_margin` in from the named edges and is centred on the others; `place_u.position` moves it from there. The sheet frame's 640x360 and 16/9 are consts (the GDD calls them "the design, not knobs"); `edge_margin` is an argument.
