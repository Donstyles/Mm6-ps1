# Story 026: Messages wait under a sheet and come back after it, and a base mode change drops them all

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 25: no message is drawn while a sheet is open; a waiting message shows on the frame after it closes; a base mode change drops every message, showing or waiting, for good (ruling R88).

**GDD**: `design/gdd/interface-foundation.md` (rule 25; AC-64, AC-70)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `MessageLine` dropped on a base change, held under a sheet, from the recorded `mode_changed`. ADR-0004: base changes are announced in F0.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: a handler of the kit writes only its own fields. (ADR-0011 Guidelines)

---

## Acceptance Criteria

*From Interface foundation AC-64 and AC-70:*

- [x] **GIVEN** `message_lines_max` 3, three messages showing and a fourth waiting, **WHEN** a test sheet opens, stays open 10 s and closes, **THEN** no message is drawn while it is open and the fourth shows on the frame after it closes; **AND GIVEN** the same four, **WHEN** the base mode changes, **THEN** all four are dropped and the fourth is never drawn.

---

## Implementation Notes

- The hold and drop read the kit's recorded mode changes at step 2.

---

## Out of Scope

- Story 025: timing.

---

## Files

- `src/ui/kit/message_line.gd`, `src/ui/kit/kit.gd`
- `tests/integration/ui/ui_message_hold_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_message_hold_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/ui/ui_message_hold_test.gd` (2 tests) passing; model tests in `tests/unit/ui/ui_message_line_test.gd`

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-025-message-line-times-and-lines.md`, `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: None

### Carried in (2026-12-13)

1. From story 017: move the kit sheet's sample hands under `Sheet` and take a fresh arrival capture into `production/qa/evidence/interface-kit-story-017-hand/` showing the hand settling with its words.
2. From story 025: a duplicate posted while the same message is waiting folds into the waiting one, test first.
3. From story 017: the kit sheet's working mark sits half off the sheet at its top right corner (see `interface-kit-story-017-working-mark/mark-2.png`); place it inside the sheet's margin, in the same fresh capture.

## Completion Notes (2026-12-13)

**Test first.** Seen failing before any code:

- Carried item 2 (fold): `line 153: the second post folds into the waiting one expected 1, got 2`, `line 157: never shown twice expected [long, lock], got [long, lock, lock]`.
- Model hold and drop: `SCRIPT ERROR: Invalid call. Nonexistent function 'set_held' in base 'RefCounted (MessageLine)'` and `... 'drop_all' ...`.
- AC-64: `line 211: no message drawn on any frame the sheet was shown expected 0, got 248`, `line 214: the fourth shows on the frame after it closes expected [long], got []`.
- AC-70: `line 224: the three showing are dropped expected [], got [door, done, lock]`, `line 225: the waiting one is dropped expected 0, got 1`, `line 234: nothing drawn, then or later expected 0, got 247`.
- Carried item 1 (hands under `Sheet`): `line 67: HandRest is a child of Sheet` (parent was the root), `line 75: the hand of Rest` (and the other four).
- Carried item 3 (mark): mutation, the mark put back at the old capture's place (600, 12): `line 92: mark [P: (640, 32), S: (12, 12)] inside sheet [P: (40, 20), S: (560, 320)] by 4.0 units`; restored.

**Built.**

1. `MessageLine` (`src/ui/kit/message_line.gd`): a post equal to a waiting message folds into it (story 025 lead ruling 1); `set_held(held)` / `is_held()`: held, `showing` and `showing_words` list nothing and `present` shows no waiting message, while showing times keep running on the interface clock (States table 5: "its time runs on the interface clock"); `drop_all()`.
2. `Kit._apply_records` (step 2): each recorded `ModeChange` of kind `BASE_REPLACED` calls `drop_all()`; after the view is set, `set_held(top form is SHEET)`. So the fourth shows at the `present` of the frame whose step removed the sheet, the frame after the owner's `close()`.
3. Kit sheet: the five sample hands are children of `Sheet` (`KitSheet.HAND_HOLDER`), placed relative to it, so they settle with their words. A `KitWorkingMark` node `Sheet/WorkingMark` at sheet units (540, 14, 12, 12): at the title's right end, centred on the title row, 8 units in from the sheet's right edge, overlapping no piece.
4. Story 017's `ui_motion_clock_test.gd` message clause (AC-56 says "a panel open") ran under a SHEET form and now saw the hold; its two message tests now run under panels (a new Stopped `test_panel` mode, and the running screen defined as a PANEL). No assertion changed.

**Evidence.** `production/qa/evidence/interface-kit-story-017-hand/arrival-00.png` to `arrival-09.png` (real renderer, 1280 by 720, `tests/visual/kit_sheet_arrival_capture.gd -- --out=interface-kit-story-017-hand`): offsets -12, -9, -6, -4, -2, -1, 0 px; the hands move with their words (frame 0 the Focused hand at y 184 beside its words, frame 9 at y 196), world pixels 0 in every frame; the working mark sits inside the sheet at its top right. Read by eye: the Pressed hand's tip touches the P of its words (it is nudged right by the Pressed look), and the mark sits alone at the far right, 420 px from the title's last letter.

**Tests.** tests/unit/ui 95; tests/integration/ui 69; tests/integration/title 22; tests/integration/app 83; selfcheck passed; spine_check exit 0.

**Open, for a lead.**

1. "Inside the sheet's margin" was read as inside the sheet's edge, in its 20-unit right margin band (8 units clear). If it meant inside the content column (right of x 540), the title must narrow to make room.
2. A message that was showing when a sheet opened and still has time left when it closes is drawn again after the close (its time ran on beneath). Rule 25 names only waiting messages; confirm that is wanted.
3. A notice over a sheet: the top screen stays the sheet, so the line stays held. Not tested.

### Lead rulings (2026-12-13, after the build)

1. The working mark in the sheet's right margin, 8 units clear of the edge: accepted as the reading of "inside the sheet's margin".
2. A message showing when a sheet opens, with time left when it closes, shows again for that time: accepted (its time ran on the interface clock underneath).
3. A notice over a sheet keeps the line held (the top screen is still the sheet): accepted; its test is owed to kit story 022 (notices answered).
4. The Pressed hand's tip touching its words is a look-row matter, carried to kit story 022's look rows.
