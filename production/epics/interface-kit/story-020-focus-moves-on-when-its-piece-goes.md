# Story 020: When the focused piece goes, focus moves to the next, else the one before, else a "nothing here" row

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 15: focus is never lost. When its piece is removed it moves to the next piece of its list, else the one before; when the list is empty, one Unavailable row with the list's "nothing here" words takes focus.

**GDD**: `design/gdd/interface-foundation.md` (rule 15; AC-21)
**Requirement**: `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 4: at the start of each kit step `repair()` checks the focused piece; if not in the tree or not visible, focus moves to the next piece of its list, grid or plate, else the one before, else the layer's first; with none left, focus stays, no hand, one fault.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only writer of focus. (ADR-0011 D4)

---

## Acceptance Criteria

*From Interface foundation AC-21 (ADR-0011 Validation 3, rule 15's successor):*

- [x] **GIVEN** a list of rows a, b and c with focus on b, **WHEN** b is removed and the kit steps, **THEN** focus is on c; **WHEN** c is removed, **THEN** focus is on a; **WHEN** a is removed, **THEN** one Unavailable row with the list's "nothing here" words has focus.

---

## Implementation Notes

- `Focus.repair()`; the "nothing here" row is a `KitList` feature with a `Text` key per list.

---

## Out of Scope

- Story 022: focus returning after a notice.

---

## Files

- `src/ui/kit/focus.gd`, `src/ui/kit/kit_list.gd`
- `tests/unit/ui/ui_focus_repair_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_focus_repair_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/ui/ui_focus_repair_test.gd` (9 tests) passing

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`
- Unlocks: None

## Completion Notes (2026-12-13)

**Test first.** `tests/unit/ui/ui_focus_repair_test.gd` written before the code. Seen failing:

- First run: `SCRIPT ERROR: Invalid assignment of property or key 'empty_key' with value of type 'StringName' on a base object of type 'Control (KitList)'.` (and `Nonexistent function 'rect_u' in base 'Nil'` where no row was made), the run ending `TEST RUN FAILED: the engine reported a script error`.
- `line 140: focus starts on b expected &"b", got &"<none>"` (the suite's list could not be built).
- `line 254: one fault, not one a step expected 1, got 0`; `line 264: the first loss expected 1, got 0`; `line 270: a second loss is a second fault expected 2, got 0`.
- Mutation, the loss told every step: `line 254: one fault, not one a step expected 1, got 3`; restored.
- Mutation, `repair` never asks the list: `line 153: a removed: a row has focus`, `line 174: one child: the nothing-here row, never a second expected 1, got 0`, `line 186`, `line 233: made`; restored.

**Built.**

1. `KitList` (`src/ui/kit/kit_list.gd`): `@export var empty_key` (the list's "nothing here" `Text` key), `EMPTY_ROW_ID` (`nothing_here`), `empty_row()`, `fill_empty()`: with no other row shown it shows its one row (a `KitChoice`, made once, Unavailable, the `empty_key` words) where the first row last stood, at its size (else the list's top at its width and `min_target` high), and returns it; with a row shown it hides it. `lay_out` calls it first, so a list that empties without focus shows its row too. A list with no `empty_key` still shows the row, without words, and logs one fault. Nothing is made in the editor.
2. `Focus.repair()` (`src/ui/kit/focus.gd`): when the focus is gone or hidden, or is its list's "nothing here" row, it calls `fill_empty()` on the focused piece's list first; then rule 15's successor (unchanged). With no piece left that takes focus, focus stays, no hand is drawn (`place_hand` already hid it) and one fault is logged per loss (`_Layer.lost_told`, cleared when focus is taken or the piece is shown again). `Focus` now keeps `parts.logger`.

**Evidence** (a new drawn row, though the story is Logic): `production/qa/evidence/interface-kit-story-020-nothing-here/step-0.png` to `step-3.png` (real renderer under xvfb, 1280 by 720, ui_scale 2; script `tests/visual/kit_list_empty_capture.gd`). Printed: step 0 focus b; b freed, c; c freed, a; a freed, `nothing_here`, Unavailable, "Nothing here yet.", 0 faults. Read by eye: step 3 shows the one row at row a's place with the brass hand beside it, drawn in the choice's Unavailable-with-focus look, words struck through.

**Tests.** 9 in this file; tests/unit 1088 passed; tests/integration 304 passed; selfcheck passed; spine_check exit 0.

**Deviations.** None from ADR-0011 D4. The no-words fault is an addition (rule 15 assumes every list has words).

**Open, for a lead.**

1. Lead ruling needed: the "nothing here" row is drawn in the choice's Unavailable look, so its words are struck through (`step-3.png`). Rule 15 says "one Unavailable row"; a struck-through "Nothing here yet." may read as a cancelled entry. Keep, or give the row its own look row (for art-director)?
2. Lead ruling needed: a list with no `empty_key` shows a wordless row and logs one fault. Should it instead be refused at `Screens.define` (story 009's checks) like a screen with no focusable piece?
3. No game list exists yet, so no `ui.*.nothing_here` words are in `assets/text/`; each list's words come with its screen.

### Lead rulings (2026-12-13, after the build)

1. The "nothing here" row must not be struck through: a strike reads as a cancelled entry. It is drawn as plain words in the dim (Unavailable) ink with no strike line, and it is not a choice: `confirm` does nothing on it. A look row for it goes in the kit look data and schema, not hardcoded. Retake the screenshots.
2. A list without an `empty_key` keeps today's one fault and wordless row; refusing it in `Screens.define` is owed to the screens-definition story (story 009).

## Completion Notes (2026-12-13, after the lead rulings)

**Test first.** Seen failing before the code:

- `tests/unit/ui/ui_focus_repair_test.gd` (new asserts: kind `empty_row`, `can_act()` false, its own look row in `faded_ink` with stroke `none`, the hand beside it): `SCRIPT ERROR: Parse Error: Cannot find member "EMPTY_ROW_KIND" in base "KitList".` (the suite did not load).
- `tests/integration/ui/ui_unavailable_test.gd::test_unavailable_confirm_on_the_nothing_here_row_does_nothing` (new): `line 243: no cue: [[&"play", &"ui_refusal", ...]] expected 0, got 1`.

**Built (ruling 1).**

1. `KitEmptyRow` (`src/ui/kit/kit_empty_row.gd`, new `class_name`, `.uid` kept): kind `KitList.EMPTY_ROW_KIND` (`empty_row`), `can_act()` false. It extends `KitChoice` only to reuse the drawing of words, stroke and hand from its look row, so the brass hand still sits beside it while it has focus. It stays Unavailable, so the screen reader says so. `KitList.fill_empty` makes it in place of a `KitChoice`.
2. `KitPiece.can_act()` (true by default). `Kit._act_on`: `confirm` on a piece that cannot act returns before any cue or act. `Kit._click_on` does the same for a click. (The method is `can_act`, not `acts`: story 011's test sheet already has a member `acts`.)
3. Look data: `empty_row` added to `KitLookSchema.KINDS`; two rows in `assets/data/ui/ui_look.json`: `empty_row/unavailable` and `empty_row/unavailable_focused` (vellum, hand voice, `faded_ink`, no stroke; the focused one with the hand at the left, gap 3, as the choice's). Both are marked `stand_in`. The same two rows were added to the test factory `KitLookRows.look_rows()`. Schema docs regenerated (`src/ui/kit/schema.md`; the other folders' docs came out unchanged). `KitMotion` declares the new kind as still, by itself.
4. Story 003's `tests/unit/ui/ui_look_data_test.gd` counted the factory's rows as 9 and 8. Those two counts now follow `KitLookRows.look_rows().size()`, and no assertion's meaning changed.

**Evidence retaken** (same folder, own files overwritten): `production/qa/evidence/interface-kit-story-020-nothing-here/step-0.png` to `step-3.png`, 1280 by 720 under xvfb. Printed: b, c, a, then `nothing_here` Unavailable "Nothing here yet.", 0 faults. Read by eye: `step-3.png` shows "Nothing here yet." in the dim brown ink with no line through or under it, the brass hand at its left, at row a's place; `step-1.png` shows row c focused (madder, underlined) with the hand, row a at rest and b's place empty.

**Owed (ruling 2).** Refusing a list with no `empty_key` at `Screens.define` is owed to the screens-definition story (story 009). Until then the list shows a wordless row and logs one fault.

**Tests.** 9 in this file; `ui_unavailable_test.gd` 5 (1 new); tests/unit 1103 passed; tests/integration 305 passed; selfcheck passed; spine_check exit 0.


- Lead (2026-12-13, after the fixes): "does nothing" means no refusal cue either; accepted. The two `empty_row` look rows stay stand-ins for the art director.
