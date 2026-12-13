# Story 017: Interface motion runs on the interface clock, and with motion off a screen is in place on its first frame

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 43: message times and the working mark run on the interface clock, whatever the world does. Rule 42: with interface motion off a screen is in place on its first frame and the cues are still asked; with it on, every arrival frame shows the whole sheet and no world pixel inside the canvas.

**GDD**: `design/gdd/interface-foundation.md` (rules 42, 43; AC-56, AC-57)
**Requirement**: `TR-ui-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `Kit.present` sets arrival offsets, message times and the working mark from `ClockView`'s interface step; `set_options(... motion_on)` only stores. ADR-0004 Decision 5: the interface clock runs in every mode and ignores world speed.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A frame-by-frame capture needs movie mode or per-frame screenshots under Xvfb.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: `Tween`. (ADR-0011 Alternatives)
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-56 and AC-57:*

- [x] **GIVEN** a panel open with the world Stopped, and again with the world slowed to a quarter, **THEN** a 39-character message is gone 3.84 s after it showed and the working mark turns one tick every 0.125 s (automated, `tests/integration/ui/ui_motion_clock_test.gd`); **AND GIVEN** interface motion off, **THEN** a screen is in place on its first frame, the brass hand beside a pressed piece stays where it was and rule 41's cues are still asked; **AND GIVEN** motion on, **THEN** in a per-frame capture of a sheet arriving, retained in `production/qa/evidence/interface-kit-story-017-motion/`, every frame shows the whole sheet, none shows its content below its place, and no world pixel shows inside the canvas.

---

## Implementation Notes

- Motion off comes from `ui.motion` through `set_options` (story 003's row).

---

## Out of Scope

- Formula 9's numbers: story 016.

---

## Files

- `src/ui/kit/kit.gd` (`present`)
- `tests/integration/ui/ui_motion_clock_test.gd`
- `production/qa/evidence/interface-kit-story-017-motion/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the per-frame capture in `production/qa/evidence/interface-kit-story-017-motion/` and `tests/integration/ui/ui_motion_clock_test.gd` passing.

**Status**: [x] `tests/integration/ui/ui_motion_clock_test.gd` (11 tests) passing; per-frame capture retained in `interface-kit-story-017-motion/`; working mark pictures in `interface-kit-story-017-working-mark/`

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-016-arrival-settles-by-formula-9.md`, `production/epics/interface-kit/story-025-message-line-times-and-lines.md`
- Unlocks: None

## Progress Notes (2026-12-13, built with story 016)

NOT complete. Built and proved (seen-failing lines are in story 016's notes, same test file):

- **Motion off** (AC-57 first half): `test_motion_off_the_content_is_in_place_on_its_first_frame` (no offset on the first frame), `test_motion_off_the_hand_stays_and_the_cues_are_still_asked` (the hand's rect unchanged across a `confirm`; `ui_confirm` then `ui_focus` asked).
- **Arrival on the interface clock with the world Stopped**: `test_arrival_settles_by_formula_9_on_the_interface_clock_with_the_world_stopped` (a Stopped overlay mode; offsets -18, -8, -2 px at 0, 0.04, 0.08 s, off at 0.12 s; world time unchanged; laid-out rect unchanged; the root, the ground, never offset).
- **Per-frame capture** (AC-57 second half): `production/qa/evidence/interface-kit-story-017-motion/arrival-00.png` to `arrival-09.png` (real renderer, 1280 by 720, t = frame / 60): every frame shows the whole sheet, no frame has its content below its place (offsets 0 or negative), and the stand-in world colour (magenta clear colour) counted 0 pixels in every frame. Script: `tests/visual/kit_sheet_arrival_capture.gd -- --out=interface-kit-story-017-motion`. The capture places the content with `Kit.place_arrival` and `UiFormulas.settle` stepped by interface time, not through a running Game flow; the flow path is the integration test.

**Not built (blocks Complete):**

1. AC-56's message clause: the message line (`MessageLine`, formula 6) is story 025 (Ready, not started). This story depends on it.
2. AC-56's working mark clause: no working mark piece exists, and no kit story found names one (only this story and 016 mention it). A lead must say which story builds the working mark piece (it is declared in `KitMotion` as turning every `working_step` through 8 positions).
3. AC-56's "world slowed to a quarter": the test drives a Stopped world only; a slowed-world frame needs Game flow's speed path in the rig (ClockWriter world_speed), to be added with the clauses above.
4. Rule 42's arrival cue (rule 41: "a screen arrived" when no press opened it) is not built; motion off asks the cues that exist.

### Lead rulings (2026-12-13, after the first build)

1. **The brass hand is content.** It takes its screen's arrival offset, so it never sits below its words. Built in this story (`Focus.place_hand` or `Kit._present_arrivals`).
2. **The working mark piece is built in this story.** No other story names it: a kit mark (GDD marks table) turning one of 8 positions every `working_step` on the interface clock, with motion off still turning (it is steady work, not a flash). Kind added to the look rows as needed.
3. **World slowed to a quarter:** extend the test rig to drive a slowed world, in this story.
4. **Rule 41's arrival cue** for a screen that arrives without a press: built in this story.
5. **The Arriving state** stays out: `Screens._show` keeps marking OPEN at once (story 010) until a story needs the state; the arrival offset is the kit's alone.
6. **The message-line clause of AC-56 waits on story 025.** Once 025 lands, this story's last clause is a test only.

## Completion Notes (2026-12-13, after the lead rulings)

All four rulings built, then the message clause once story 025 landed. Test first; seen-failing lines:

- First run of the extended `tests/integration/ui/ui_motion_clock_test.gd`: `SCRIPT ERROR: Parse Error: Could not find type "KitWorkingMark" in the current scope.` and `Could not find type "MessageLine" in the current scope.` (the suite did not load).
- Mutation, the hand not offset (ruling 1): `line 248: frame 0: the brass hand settles with its words expected Vector2(0, -18), got Vector2(0, 0)` (and frames 1, 2); restored.
- Mutation, marks not turned (ruling 2): `line 307: Stopped: a tick every 0.125 s expected 16, got 0`, `line 310: ... all 8 positions expected 8, got 1`, `line 420: a quarter: ticks keep coming`; restored.
- Mutation, marks held with motion off: `line 307: motion off: a tick every 0.125 s expected 16, got 0`; restored.
- Mutation, marks on the world clock (ruling 3, the quarter rig): `line 422: a quarter: tick 1 on the interface clock expected 0.125 within 0.0001, got 0.15`, `tick 2 ... got 0.65`; restored.
- Mutation, message times on the world clock: `line 330: Stopped: gone 3.84 s after it showed expected 3.84 within 0.0001, got -1.16` and `a quarter: ... got -1.2`; restored.
- Mutation, no arrival cue (ruling 4): `line 390: one arrival cue expected [&"ui_arrived"], got []`, `line 290: rule 41's cues are asked expected [&"ui_arrived", &"ui_confirm", &"ui_focus"], got [&"ui_confirm", &"ui_focus"]`; mutation, the cue always asked: `line 402: the confirm cue alone for the press expected [&"ui_arrived", &"ui_confirm"], got [&"ui_arrived", &"ui_confirm", &"ui_arrived"]`; both restored.

**Built.**

1. **The hand is content.** `Kit._present_arrivals` returns the settle of the content holding the focused piece; `Kit.present` places the hand with `Kit.place_arrival` after `Focus.place_hand`, so it settles with its words (0 for a notice's choice, and with motion off).
2. **The working mark.** `KitWorkingMark` (`src/ui/kit/kit_working_mark.gd`, kind `working_mark`): a brass wheel with a cut spoke, 8 positions, `turn_to`/`position`. `UiFormulas.working_position(t, working_step, positions)` (`TICK_EPS` absorbs summed frame steps). The kit finds each shown screen's marks once when it shows (`_marks`) and turns them in `present` from the interface time since the screen showed; motion on or off. New look row `working_mark/rest` in `assets/data/ui/ui_look.json` (bright_brass, dark_cut, stroke 0.5, 12 by 12 units); no schema change, schema docs not regenerated. The screen owning a mark decides whether it shows; nothing in the game shows one yet.
3. **A slowed world in the rig.** The test adds a running panel (`test_running`, level running) and the owner's step asks `ModeRequests.slow(0.25, 1.0)` renewed every 20 frames (the rig's `slow_max_duration` is 1 s); the tests assert `world_running`, `world_speed` 0.25 and a world step a quarter of the interface step before and after.
4. **Rule 41's arrival cue.** `Kit.ARRIVAL_CUE` (`ui_arrived`) is asked when a screen is first shown in `step_interface`, unless a press was read on a screen or a notice on this frame or the one before (`_press_frame`; a screen a press opens shows on the next frame). Asked with motion off too.
5. **The message clause** (with story 025): `Kit.messages()`; `Kit.present` calls `MessageLine.present(interface_time)`.

Story 015's and 004's tests updated for the cue they now hear: `ui_cues_test.gd` keeps the opening's cues (`_opening_cues`) and clears them; its `test_cues_opening_the_sheet_asked_for_no_cue` became `..._asked_for_the_arrival_cue_alone`; `ui_unavailable_test.gd` clears the opening's cue.

**Evidence.** `production/qa/evidence/interface-kit-story-017-working-mark/mark-0.png` to `mark-7.png` and `mark-N-crop.png` (real renderer, 1280 by 720, t = tick x 0.125 s; positions 0 to 7 printed, `mark-2.png` checked by eye: spoke to the right). Script `tests/visual/kit_working_mark_capture.gd`. The mark is placed at sheet units (600, 12), on the sheet's right edge. The earlier per-frame arrival capture stands.

**Tests.** tests/unit/ui 92; tests/integration/ui 64 (11 in this file, 7 new); tests/integration/title 22; tests/integration/app 83; selfcheck passed; spine_check exit 0.

**Open, for a lead.**

1. The arrival cue's window is "a press on this frame or the frame before"; a screen that a press opens two or more frames later (an owner that waits) would ask the arrival cue.
2. The per-frame arrival capture (`interface-kit-story-017-motion/`) places only the content; the kit sheet's sample hands are pieces of its root, not the focus hand, so they still sit still while the words settle. Re-capture through a Game flow path, or move the sample hands under `Sheet`?
3. A booting screen shown with no press (the Title) now asks the arrival cue; confirm that is wanted.

### Lead rulings (2026-12-13, after the second build)

1. The kit sheet's sample hands move under `Sheet`, so the retained arrival capture shows the hand settling with its words; the move and a fresh capture into a new folder (`interface-kit-story-017-hand/`) are owed, carried to story 026's builder as its first item. The behaviour itself is proved by `ui_motion_clock_test.gd` line 248.
2. A screen opened by a press two or more frames later still asks the arrival cue: accepted.
3. The Title at boot asks the arrival cue: accepted, as rule 41 reads. Its loudness is a data row (`ui_sounds.json`) for the audio director to tune by ear.
