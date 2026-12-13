# Story 011: An Unavailable row keeps its place and focus, shows its reason, and `confirm` on it asks only for the refusal cue

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 8: an Unavailable piece keeps its place and focus; while it has focus the reason line shows why; `confirm` on it asks for the refusal cue and nothing else. The title's "new game" and "load" rest on this.

**GDD**: `design/gdd/interface-foundation.md` (rule 8; reason line; AC-10)
**Requirement**: `TR-ui-005`, `TR-ui-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0012: Sound
**ADR Decision Summary**: ADR-0011 Decision 3: `set_unavailable(reason_key)` keeps place and focus, `reason_key` shown on the reason line; Decision 6 step 6: cues through `SoundRequests` from the kit's step. ADR-0012 Decision 5: `play` is called from `Kit.step_interface`; tests use `RecordingSoundRequests`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0012 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011; Core, ADR-0012)**:
- Required: `SoundRequests.play` is called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5)
- Required: words come through Text. (ADR-0011 D9)

---

## Acceptance Criteria

*From Interface foundation AC-10:*

- [x] **GIVEN** a test sheet with a list of three rows whose second is Unavailable, focus on the first, and a `RecordingSoundRequests`, **WHEN** `navigate` down fires twice, **THEN** focus rests on the second row and then the third; **AND WHEN** focus is on the second row, **THEN** the reason line shows that row's reason words, and `confirm` asks for the refusal cue once and nothing else happens (no act, no mode request).

---

## Implementation Notes

- `src/ui/kit/kit_reason_line.gd`; `RecordingSoundRequests` in `tests/support/fakes/` comes from the sound epic's story 005 (or this story adds it if first).

---

## Out of Scope

- Story 015: every cue of rule 41. Story 014: the reason line showing a clipped entry in full.

---

## Files

- `src/ui/kit/kit_reason_line.gd`, `src/ui/kit/kit_piece.gd`
- `tests/integration/ui/ui_unavailable_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_unavailable_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/ui/ui_unavailable_test.gd`, 4 tests, passing; screenshots in `production/qa/evidence/interface-kit-story-011-reason-line-on-the-title/`

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`; `production/epics/sound/story-005-asking-for-a-sound-by-name.md` (the `SoundRequests` base and its recording fake)
- Unlocks: `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`

## Completion Notes (2026-12-13)

Complete. The criterion is met by `tests/integration/ui/ui_unavailable_test.gd` (real Game flow, hand-driven `FrameLoop`, `ScriptedInputActions`, `RecordingSoundRequests`): `navigate` down rests on the Unavailable second row (drawn Unavailable with focus) and then the third; while the second has focus the sheet's reason line shows `ui.kit_sheet.reason`'s words through `Text`, and is empty on a usable row; `confirm` on it asks for `ui_refusal` once, no act reaches the screen, `top()` is the same object and focus stays.

- Seen failing first: `BROKEN  res://tests/integration/ui/ui_unavailable_test.gd: the suite does not load` (no `KitReasonLine`, no `sounds` port). With `_show_reason()` removed from `Kit.present` on purpose: `FAIL ... test_unavailable_with_focus_the_reason_line_shows_its_reason_words_and_is_empty_otherwise`; restored. With the confirm cue ask removed on purpose: `FAIL ... test_unavailable_confirm_on_a_usable_row_asks_for_the_confirm_cue_once_and_reaches_the_screen` (`[] expected 1, got 0`); restored.
- Built: `src/ui/kit/kit_reason_line.gd` (`KitReasonLine`, kind `reason_line`, the shipped look row); `KitPiece.reason_key()`; `KitScreen.reason_line()` (the root's first `KitReasonLine`, found once); `Kit.setup(parts, window, modes, input, sounds, mode_ids)` gains ADR-0011's `sounds: SoundRequests` port (null: a silent kit); `Kit.step_interface` refuses `confirm` on an Unavailable focused piece with `REFUSAL_CUE` before any screen sees it (rule 41: no screen can remove it); `Kit.present` shows the open top screen's reason line. Boot stage 10 hands `services.sound.requests()`. The title scene has a `ReasonLine` under its sheet.
- Also added (title story 005 needs it): a delivered `confirm` asks `CONFIRM_CUE` (`ui_confirm`) once. The rest of rule 41 stays with story 015.
- Real render: the title at 1280x720, focus on "New game" and then "Load", each reason shown at the foot of the sheet; on "Quit" the line is empty.
