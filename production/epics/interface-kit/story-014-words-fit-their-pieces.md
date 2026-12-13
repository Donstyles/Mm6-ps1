# Story 014: Longer words still fit their pieces, a one-line piece ends in an ellipsis, and a size change keeps the reader's place

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a test language 40% longer than English, **WHEN** the kit sheet is shown at each text size and screenshots retained in `production/qa/evidence/interface-kit-story-014-fitting/`, **THEN** no word is clipped by a box or runs under another piece; an entry 60% longer in a one-line piece ends in an ellipsis and the reason line shows it in full while it has focus; **AND GIVEN** a text block scrolled with its fortieth line at the top, **WHEN** the text size changes, **THEN** the first word of that line is in view on the next frame (automated check in `tests/integration/ui/ui_text_fit_test.gd`).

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

**Status**: [x] Created: seven PNGs in `production/qa/evidence/interface-kit-story-014-fitting/` and `tests/integration/ui/ui_text_fit_test.gd` (8 tests) passing

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-013-three-voices-measured-on-the-kit-sheet.md`, `production/epics/interface-kit/story-032-rows-scroll-into-view.md`
- Unlocks: None

### Carried in from story 013 (2026-12-13)

The kit sheet's `KitTextBlock` is 520 units wide, over formula 8's block width: at Standard a line runs about 135 characters and the block ends on a lone "it." at Standard and Largest. Fix the width here. The reason line starts 6 px left of the other words because its look row has no margins: check it here too.

## Completion Notes (2026-12-13)

**Test first.** `tests/integration/ui/ui_text_fit_test.gd` was written before the code. Seen failing:

- First run, before any code: `SCRIPT ERROR: Parse Error: Cannot find member "FIT_PATH" in base "KitSheet".` (`ui_text_fit_test.gd:185`; the suite did not load).
- With the code in and the data not yet changed: `line 158: the block is 520 units wide, inside 190 to 288`; `line 167: expected 62.0 within 0.001, got 60.0` (the reason line's words started 2 units left of the label's); `line 226: fit and text_block do not overlap`; `line 197: the 60% choice ends in an ellipsis at size 0` (the first `fit` box, 164 units, was wider than the 40% room: the hand face is narrower than a first guess).
- Mutation check on AC-50: with `KitTextBlock` keeping its line number instead of the remembered character, `line 348: the first word of that line is in view at size 1` (and sizes 2 and 0) failed; restored.

**Built.**

- `KitLettered` (labels, choices, titles, the reason line): the `TextLine` is as wide as the piece less its look row's left and right margins (edges rounded by Decision 2 rule 2) with `OVERRUN_TRIM_ELLIPSIS` (ADR-0011 D9), so words never draw outside the piece. New: `words_width_px`, `full_width_px`, `drawn_width_px`, `line_height_px`, `is_shortened`, `full_words`. Verified on 4.7.2: `TextLine.get_line_width()` returns the trimmed width once `width` and the overrun are set; the untrimmed width is read first with `width = -1` and no trimming. `TextLine` and `TextParagraph` are not covered by `docs/engine-reference/godot/`; the calls used were checked by running them on the installed 4.7.2, not against the reference.
- `KitReasonLine.show_full_words(words)`; `Kit._show_reason`: an Unavailable focused piece shows its reason (rule 8); else a shortened focused piece shows its full words (rule 37); else nothing.
- `KitTextBlock`: breaks to its row's margins; `first_line`, `scroll_to_line`, `line_start_char`, `line_of_char`, `char_in_view`, `line_width_px`. It remembers the first character of the line scrolled to its top and, on every lay out (the kit's relayout in the frame a text size change is found, Decision 2), puts the line holding that character at the top, held by formula 7's last clamp `clamp(first, 0, max(0, rows - visible))`. Remembering the character, not the re-found line's start, keeps the place from drifting over several changes.
- Kit sheet: the text block is 240 units wide (inside `block_w_min` to `block_w_max`; at Standard about 61 characters a line, three lines in English, no lone last word). A new choice `Sheet/Fit` (`KitSheet.FIT_PATH`, `ui.kit_sheet.fit_choice` "Ford the river") is 118 units: room for 40% more than its English words and no more. The English title is shortened to "Kit sheet: the five states of a choice" so the 40%-longer title fits the title box (the old one would have needed 532 of 516 units).
- Reason line: its look row now has the margins every other lettered row has (2, 0, 2, 0); its words start where the label's do (carried in from story 013). No schema change, so the schema docs were not regenerated.
- Test language `tests/fixtures/text/long40/ui.json` (never shipped): every kit sheet entry 40% to 75% longer than the English, `fit_choice` 64% longer, and `ui.kit_sheet.long_read` (120 sentences, fixture only) for AC-50. `tests/support/fakes/fixture_text_source.gd` (`FixtureTextSource`) lets `Text` load it without touching `src/core/text/`.

**Evidence** (`production/qa/evidence/interface-kit-story-014-fitting/`, real renderer, 1920 by 1080, `tests/visual/kit_sheet_fit_capture.gd`): `sheet-long40-standard.png`, `sheet-long40-large.png`, `sheet-long40-largest.png`: every long40 word in full, only the 118-unit choice ends "Ford the wide riv..." and the reason line shows "Ford the wide river now" in full; the text block holds 4, 4 and 3 of its 4, 5 and 7 lines and scrolls the rest. `sheet-en-standard.png`, `sheet-en-largest.png`: English, nothing shortened. `scroll-long40-standard-before.png` and `-after-large.png`: the block at line 40 (character 2529), then after the change to Large its top line (64 of 240) holds that character. The capture draws the fit choice Focused and hands its words to the reason line itself, as the kit's present step does; the kit path is proved by the integration test.

**Tests.** tests/unit/ui 75 passed; tests/integration/ui 53 passed (8 new); tests/integration/title 22; tests/integration/app 83; `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` exit 0.

**Open, for a lead.**

1. A focused piece that is both Unavailable and shortened shows its reason, not its full words (rule 8 and rule 37 both claim the one line; the GDD does not order them). Chosen because the reason is what the player can act on; ux-designer to confirm.
2. Story 032 (formula 7, `UiFormulas.first_row`) is not built. This story uses only formula 7's last clamp, inline in `KitTextBlock`; focus and wheel scrolling, and "takes focus when it scrolls", stay with story 032. There is no "more below" mark yet, so a block that scrolls shows no sign of it.
3. "Room for 40% more characters" is checked as width (words in full times 1.4 within the room), since the GDD gives no hand-face advance. The fit choice's 118 units is measured on the stand-in hand face and must be set again when the faces are swapped.
4. The menu proof named in GDD AC-48 is not built; this story covers the kit sheet only, as its AC says.


### Lead rulings (2026-12-13, after the build)

1. **Unavailable and shortened at once:** the reason wins on the reason line, because the player can act on it. Accepted as built. A GDD one-liner for the owner orders rules 8 and 37.
2. **Scrolling by focus or wheel and a "more below" mark** are story 032's (formula 7's `first_row`). This story uses only the final clamp.
3. **Room is checked by width** (full words' width times 1.4): accepted. The Fit choice's 118 units is re-set at the face swap.
4. **GDD AC-48's menu proof** waits for the first menu screen built from the kit; this story's AC names the kit sheet only.
5. Story 013's retained pictures were overwritten by a re-run of its capture; restored from its commit (73ed659), so 013's evidence shows what 013 measured.
