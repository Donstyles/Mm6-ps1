# Story 016: A screen's arrival settles by formula 9, and no kit piece flashes more than three times a second

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Formula 9: a sheet's content arrives `settle_dist` above its place and settles over `arrive_time`; with motion off, or `arrive_time` 0, it is in place at once. Rule 42: nothing blinks or flashes more than three times a second; the working mark turns 8 times a second and keeps its brightness.

**GDD**: `design/gdd/interface-foundation.md` (formula 9; rule 42; AC-27, AC-58)
**Requirement**: `TR-ui-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6 step 4: formula 9's `settle`, set in `Kit.present` on the content node with `offset_transform_enabled` and `offset_transform_position` (P3, P7); hit-tests use the laid-out rect; none with motion off. ADR-0004: motion on the interface clock.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.7 `Control.offset_transform_*` (off by default, P7).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: `Tween`; never write `scale`, `rotation` or anchors. (ADR-0011 Alternatives, Guidelines)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-27 and AC-58:*

- [x] **GIVEN** `settle_dist` 6 and `arrive_time` 0.12 s, **WHEN** formula 9 is worked, **THEN** settle is 6.0 at 0 s, 2.67 at 0.04 s, 0.67 at 0.08 s, and 0 at 0.12 s and 0.5 s; frames drawn at 0 and 0.1 s only draw 6.0 and 0.17; with motion off or `arrive_time` 0 it is 0 at 0 s; **AND GIVEN** every piece kind in the kit, **THEN** none is defined to blink or flash more than three times in a second by rule 42's count, and the working mark passes.

---

## Implementation Notes

- `settle` in `ui_formulas.gd`; the flash check walks the kit's look rows and piece kinds' animation declarations.

---

## Out of Scope

- Story 017: motion seen on screen and on the interface clock.

---

## Files

- `src/ui/kit/ui_formulas.gd`, `src/ui/kit/kit.gd` (`present`, arrival)
- `tests/unit/ui/ui_arrival_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_arrival_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: `tests/unit/ui/ui_arrival_test.gd` (10 tests) passing; the kit path is also proved by `tests/integration/ui/ui_motion_clock_test.gd`

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: `production/epics/interface-kit/story-017-motion-on-the-interface-clock-and-motion-off.md`

## Completion Notes (2026-12-13)

**Test first.** `tests/unit/ui/ui_arrival_test.gd` was written before the code. Seen failing:

- First run: `SCRIPT ERROR: Parse Error: Static function "settle()" not found in base "UiFormulas".` (the suite did not load).
- Mutation, formula 9 without the square: `line 28: 0.04 s expected 2.67 within 0.005, got 4.0`, `line 29: ... got 2.0`, `line 39: the second frame, 6 x (1/6)^2 expected 0.17 within 0.005, got 1.0`; restored.
- Mutation, the working mark declared as a blink: `line 87: expected Array[StringName]([]), got Array[StringName]([&"working_mark"])`, `line 104: it turns and keeps its brightness expected 1, got 2`, `line 107: not a flash expected 0.0, got 8.0`; restored.
- Kit path (`tests/integration/ui/ui_motion_clock_test.gd`, written before the kit code): `SCRIPT ERROR: Invalid assignment of property or key 'arrival_path' with value of type 'NodePath' on a base object of type 'Control (TestSheet)'.` Mutations: start time not taken from the interface clock gave `line 175: frame 0: the content is offset` and `line 196: from settle_dist again expected Vector2(0, -18), got Vector2(0, 0)`; motion flag ignored gave `line 203: no offset with motion off`; both restored.

**Built.**

- `UiFormulas.settle(t, settle_dist, arrive_time, motion_on)` (formula 9; 0 with motion off, `arrive_time` 0 or `settle_dist` 0; `t` below 0 read as 0) and `UiFormulas.flashes_a_second(motion, cycle_s)` (rule 42's count: a blink is one flash a whole cycle; a turn or a still piece none; a blink with no cycle is infinite).
- `KitMotion` (`src/ui/kit/kit_motion.gd`): one motion declaration per `KitLookSchema.KINDS` entry, timed from the knobs (`declared`), `of_kind`, `over_limit(motions, flash_max)`. Only the working mark moves unasked: it TURNS every `working_step` through 8 positions. The test walks every kind and every shipped look row.
- `Kit.present` (ADR-0011 D6 step 4): each shown screen's start time is noted in `step_interface` after step 2 (`_note_arrivals`, from `ClockView.interface_time()`); `present` sets formula 9's settle on the screen's `arrival_content()` with `offset_transform_enabled`/`offset_transform_position`, rounded to whole pixels (D2 rule 2), off at 0 px. Covered screens go on settling (state table 2). A closed screen is put in place and forgotten, so its next opening settles from the start. Motion comes from `UiUnits.motion_on()` (refilled in the step from `set_options`). `Kit.place_arrival(content, settle_u, scale)` is static and public so the capture uses the kit's own code.
- `KitScreen.arrival_path` (export, empty = the whole root settles) and `arrival_content()`. The kit sheet and the Title set it to `Sheet`, so their `Table` ground stays to the canvas edges (rule 42, Open Question decided 2026-12-12). `Screens.shown_handles()`.
- No look schema change; schema docs not regenerated.

**Evidence** (beyond the Logic gate; real renderer, 1280 by 720, `tests/visual/kit_sheet_arrival_capture.gd`): `production/qa/evidence/interface-kit-story-016-arrival/arrival-00.png` to `arrival-09.png`, t = frame / 60 s. Offsets drawn: -12, -9, -6, -4, -2, -1, 0, 0, 0, 0 px (ui_scale 2); the laid-out rect never moved; 0 pixels of the stand-in world colour in every frame.

**Tests.** tests/unit/ui 85 passed (10 new); tests/integration/ui 57 passed (4 new, story 017's file); tests/integration/title 22; tests/integration/app 83; `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` exit 0.

**Open, for a lead.**

1. **The brass hand does not follow the arrival.** The hand is placed from laid-out rects (`Focus.place_hand`, and the kit sheet's sample hands are children of the root, not of `Sheet`), so for the first 0.1 s it sits up to `settle_dist` units below its words (visible in `arrival-00.png`). Rule 42 says the content settles; whether the hand is content needs a ruling. If yes: the hand takes the arrival offset of the screen its piece belongs to (a few lines in `Focus.place_hand` or in `Kit._present_arrivals`).
2. **Screen state Arriving is not used.** `Screens._show` still marks a shown screen OPEN at once (story 010); GDD state table 2's Arriving (input live from the first frame) is drawn but not reported by `ScreenHandle.shown()`. Changing it touches `_deliver_act`'s OPEN check and story 010's tests; left as is.
3. **The text field's text bar** is declared STILL because the field is not built (ADR-0011 D9, stories 040 to 042). Its story must declare its blink in `KitMotion.declared`; the engine's `caret_blink_interval` 0.65 s would be 0.77 flashes a second, under the limit, and needs a knob (none exists in `ui_knobs.json`).
4. Pressed looks and a held stepper's repeat are counted as asked changes, not flashes (they follow the player's presses). ux-designer to confirm rule 42 does not count them.
5. Notices are not ScreenHandles; they do not settle. The GDD's formula 9 names a screen only; confirm a notice arrives in place.

### Lead rulings (2026-12-13, after the build)

1. Pressed looks and a held stepper's repeat are player-driven, not flashes: accepted.
2. Notices do not settle; formula 9 names screens only: accepted.
3. The text bar's blink is declared by the text field's story, with its own knob, when the field is built.
