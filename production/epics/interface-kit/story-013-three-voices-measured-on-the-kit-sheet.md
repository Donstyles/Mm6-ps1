# Story 013: The three voices measure their sizes on screen at each text size, and plain lettering swaps the hand face

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 35 and 36: three voices (title, hand, reading), the reading face at three sizes, the hand and title faces at one; plain lettering swaps the hand face for the upright reading face at Large. The art bible's Section 7 gives the voices; the faces are story 004's stand-ins.

**GDD**: `design/gdd/interface-foundation.md` (rules 35, 36; AC-47, AC-65); `design/art/art-bible.md` (Section 7, Typography)
**Requirement**: `TR-ui-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2 rule 3: lettering in whole pixels, `round(body_units * ui_scale / body_per_em)`, `body_per_em` measured per face at load; rule 4: Standard, Large, Largest multiply the reading body by 1, 1.5, 2; plain lettering swaps the hand face. Decision 9: faces fixed per piece kind in `KitLook`; line height from the face.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Dynamic outline faces at importer defaults (grey antialiasing, hinting, subpixel positioning).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: MSDF fonts; `oversampling_override`. (ADR-0011 Alternatives)
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-47 and AC-65:*

- [ ] **GIVEN** the kit sheet at 1920x1080, **WHEN** a screenshot is taken at each text size and one with plain lettering on, all retained in `production/qa/evidence/interface-kit-story-013-voices/`, **THEN** the reading face's body measures 30, 45 and 60 pixels with lines 36, 54 and 72 apart, the hand face's body 51 with lines 60 apart and the title face's 75 at all three sizes, no small capital is under 18 pixels, each to within 2; and with plain lettering on, labels, choices and prompt words are in the upright reading face at a body of 45, notes and the reason line upright, and the title face unchanged.

---

## Implementation Notes

- Measure on a crop with a ruler overlay; record the measures in a `measures.md` beside the PNGs.

---

## Out of Scope

- Story 014: words fitting their boxes.

---

## Files

- `src/ui/kit/kit_look.gd` (face per kind and plain lettering)
- `production/qa/evidence/interface-kit-story-013-voices/` (four PNGs, `measures.md`)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the retained screenshots and measures in `production/qa/evidence/interface-kit-story-013-voices/`.

**Status**: [x] Created (four PNGs, crops, `measures.md`); the two face-dependent readings are owed to the face swap (lead rulings)

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
- Unlocks: `production/epics/interface-kit/story-014-words-fit-their-pieces.md`

## Completion Notes (2026-12-13)

NOT started (the session finished story 012 first). Found while reading, for the lead before it is built:

1. **Small capitals follow the text size in code, not in the GDD.** `UiFormulas.voice_body` returns the reading body at the chosen size for `small_caps`; rule 36 says the small capitals do not change size. The GDD gives no small-capital body, only `small_caps_min` (6 units of capital height). Proposed: the reading face's Standard body, 10 units (capitals about 7), at all three sizes.
2. **Lines apart.** Rule 35 gives 12, 20 and 28 units; ADR-0011 Decision 9 says line height is taken from the face, never fixed. The engine's face height is ascent plus descent, which is the body itself (30 px at Standard), so a face-only line height gives 30, not 36. A ruling is needed on where the extra comes from (a per-voice line-gap figure in data, or the face's own line gap once real faces ship).
3. **No reading-face text block and no title-voice piece exist.** The kit sheet has labels and choices (hand voice), the reason line (reading, one line) and no title piece (the sheet's title is a `label`, so hand voice). AC-47 needs a reading block of two or more lines and a piece in the title voice; that means a `title` look kind (a new row in `assets/data/ui/ui_look.json` and a kind in `kit_look_schema.gd`) and a text-block piece, or a ruling that a stand-in two-line sample on the sheet will do.
4. **body_per_em** is probed per lay out at 64 px in `KitLettered`; Decision 2 rule 3 says it is measured per face at load at 100 px. To move into `KitLook` with this story.
5. **Plain lettering** is carried in `UiUnits.plain_lettering()` but nothing reads it yet. The swap (hand voice to the reading face at the Large body, 15 units) belongs in `KitLook` and `KitLettered`. Italic is not built, so notes and the reason line are already upright.

### Lead rulings (2026-12-13, before start)

- **Small capitals:** the reading face's Standard body, 10 units, at all three text sizes (rule 36: they stay one size).
- **Line spacing:** rule 35's fixed spacings (12, 20, 28 units) win. The face gives the body; the gap up to the spacing is leading the kit adds.
- **Missing pieces:** build them in this story: a `title` look kind (a row in `ui_look.json` and the schema) and a reading-face text-block piece. No stand-in sample.
- **`body_per_em` into `KitLook`,** measured once at load: yes.

### Built (2026-12-13, after the lead rulings)

NOT complete: two clauses of the AC are open (below). Everything the rulings asked for is built.

- `src/ui/kit/ui_formulas.gd`: `READING_LINES` (12), `HAND_LINES` (20), `TITLE_LINES` (28); `voice_body(voice, text_size, plain)` gives the small capitals the Standard reading body, 10 units, at every size, and the hand the reading face's Large body (15) under plain lettering; new `voice_lines(voice, text_size, plain)` (reading 12 by the size's factor, hand 20 or 18 plain, title 28, small capitals 12); new `lettering_voice(voice, plain)` (the hand swapped for the reading face).
- `src/ui/kit/kit_look.gd`: `body_per_em(voice)`, each face's ascent plus descent at `PROBE_PX` (100) over 100, measured once in `_init`; `measure_per_em(font)`.
- `src/ui/kit/kit_lettered.gd`: the per-lay-out 64 px probe is gone; the face, pixel size and `line_px()` (rule 35's spacing in whole pixels) come from `KitLook.body_per_em` of the lettering voice, the text size and plain lettering; new `lettering_voice()`, `lettering_font()`.
- New pieces: `src/ui/kit/kit_title.gd` (`KitTitle`, kind `title`) and `src/ui/kit/kit_text_block.gd` (`KitTextBlock`, kind `text_block`: a `TextParagraph` with `BREAK_ADAPTIVE`, each line drawn `line_px()` below the last, so the kit adds the leading; it draws only the lines its box holds).
- Data: `title` in `KitLookSchema.KINDS`; `title` and `text_block` rest rows in `assets/data/ui/ui_look.json` (vellum, ink, title and reading voices); `src/ui/kit/schema.md` regenerated. Text: `ui.kit_sheet.text_block` added; `ui.kit_sheet.choice` now reads "Take the high road" (a letter below the line, so the ink can be measured).
- Kit sheet (`src/ui/screens/kit_sheet/kit_sheet.tscn`): the title is a `KitTitle` 28 units high; the state rows are 26 units apart (were 36) to make room; a `KitReasonLine` and a `KitTextBlock` (520 by 80 units) are added under the label.
- Tests: `tests/unit/ui/ui_voices_test.gd` (6) and `tests/integration/ui/ui_voices_test.gd` (5). Seen failing first: `BROKEN res://tests/unit/ui/ui_voices_test.gd: the suite does not load` (`Parse Error: Static function "voice_lines()" not found in base "UiFormulas".`) and `BROKEN res://tests/integration/ui/ui_voices_test.gd: the suite does not load` (`Could not find type "KitTitle" in the current scope.`). With the code in place the integration suite first failed on its own fixture (`line 101: expected 75.0 within 2.0, got 0.0`: the factory's look rows have no `title` row), fixed by adding the three voice rows in the test. The plain-lettering test was then proved by a mutant `lettering_voice` that ignores `plain`: `line 128: expected &"reading", got &"hand"`; restored.
- Pictures: `tests/visual/kit_sheet_voices_capture.gd` (scene `.tscn`), four PNGs, 24 crops with a ruler overlay and `measures.md` in `production/qa/evidence/interface-kit-story-013-voices/`.

Open (the story stays In Progress):

1. **Body by the ink or by the face.** By ADR-0011's measure (ascent plus descent at the size set) every body is met: reading 31, 46, 61; hand 51; title 76; plain hand 46. By GDD rule 35's own words ("from the top of the tallest letter to the bottom of a letter that hangs below the line") measured on the picture they are not: reading 21, 33, 43; hand 38; title 43. On the stand-in face ascent plus descent is 1.37 em, the ink about 1.0 em. A lead must rule which measure AC-47 means.
2. **Small capitals under 18 px.** At the ruled 10 units the stand-in face's capitals measure 16 px on the picture (the AC asks at least 18; `small_caps_min` is 6 units, 18 px). And no kit piece letters small capitals on the sheet yet (the key tile is not built): the capture draws the sample itself, at the kit's small-capital size from `KitLook`.
3. The title's first letter in madder (rule 35) is not built: the title row letters in one ink.

### Lead rulings on the open clauses (2026-12-13, after the build)

1. **AC-47's "body" is ADR-0011's measure**, ascent plus descent at the size set. The ADR is the accepted contract the code keeps, and it is met at every size. The ink measure in GDD rule 35's wording depends on the face drawn, not on the kit: it is re-measured when the real faces replace the stand-in (owed to the face swap; a GDD one-liner for the owner aligns rule 35's wording with the ADR).
2. **Small capitals under 18 px wait on the real faces.** The 10-unit body stays. The `small_caps_min` look check stays in force. The 18 px reading is re-taken at the face swap.
3. **The capture's own small-capital sample counts as interim evidence.** The real evidence is the key tile, when it is built.
4. **The title's first letter in madder is not in this story.** Owed to title story 004 (the art-bible look).
5. **The text-block width belongs to story 014** (words fit their pieces, formula 8). The sheet's 520-unit block is noted there.

With these rulings every clause this story can meet in code is met. Status: Complete.
