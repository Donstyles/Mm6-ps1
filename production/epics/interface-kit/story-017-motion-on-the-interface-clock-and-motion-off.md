# Story 017: Interface motion runs on the interface clock, and with motion off a screen is in place on its first frame

> **Epic**: Interface foundation and the kit
> **Status**: In Progress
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

- [ ] **GIVEN** a panel open with the world Stopped, and again with the world slowed to a quarter, **THEN** a 39-character message is gone 3.84 s after it showed and the working mark turns one tick every 0.125 s (automated, `tests/integration/ui/ui_motion_clock_test.gd`); **AND GIVEN** interface motion off, **THEN** a screen is in place on its first frame, the brass hand beside a pressed piece stays where it was and rule 41's cues are still asked; **AND GIVEN** motion on, **THEN** in a per-frame capture of a sheet arriving, retained in `production/qa/evidence/interface-kit-story-017-motion/`, every frame shows the whole sheet, none shows its content below its place, and no world pixel shows inside the canvas.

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

**Status**: [~] Partial: `tests/integration/ui/ui_motion_clock_test.gd` (4 tests: arrival and motion-off clauses) passing; per-frame capture retained; AC-56 clauses not built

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
