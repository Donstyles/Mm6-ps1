# Story 015: Each of rule 41's ten moments asks Sound for exactly one interface cue, on the frame it is read

> **Epic**: Interface foundation and the kit
> **Status**: In Progress
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 41: the kit's cues (focus moved, act confirmed, back, refusal, page, step, character typed, screen arrived, notice raised, message shown) are asked of Sound, one press one cue; focus moved three times within 0.04 s asks one cue; a definition that removes the refusal cue is refused. Rule 44: every press answers in the frame it is read. This is how the title answers a press with a sound.

**GDD**: `design/gdd/interface-foundation.md` (rules 41, 44; AC-55, AC-59)
**Requirement**: `TR-ui-014`, `TR-ui-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0012: Sound
**ADR Decision Summary**: ADR-0011 Decision 6 step 6: cues through `SoundRequests` from `step_interface` (rule 41). ADR-0012 Decision 5: `play` from the kit step in `f2_input`, started by Sound's step in this frame's F6; Decision 13: other owners' definitions are rows of their own file declared `extra_rows_file(..., into_table = sound_defs)`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0012 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0011); MEDIUM (ADR-0012)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011; Core, ADR-0012)**:
- Required: `SoundRequests.play` is called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5)
- Required: data lives in `assets/data/<slug>/`. (ADR-0007 D1)

---

## Acceptance Criteria

*From Interface foundation AC-55 and AC-59:*

- [ ] **GIVEN** the kit with a `RecordingSoundRequests`, **WHEN** each of rule 41's ten moments is caused as AC-55 lists, **THEN** exactly one Interface cue is asked for each, on the frame the press is read; three focus moves within 0.04 s ask one focus cue; a screen definition removing the refusal cue is refused; each piece of the kit sheet, usable and Unavailable, answers `confirm`, `back`, `secondary` and a tab action with a visible change on the frame read and exactly rule 41's one cue (the page cue alone for a tab, the refusal cue alone for a refused press); and a `confirm` that raises a notice or opens a test sheet asks only the confirm cue over that frame and the next.

---

## Implementation Notes

- `assets/data/ui/ui_sounds.json` holds the ten cue definitions (Interface group, interface clock), declared into `sound_defs`; their takes are the sound epic's stand-ins (sound story 002).

---

## Out of Scope

- How the cues sound: the sound designer's, by ear.

---

## Files

- `src/ui/kit/kit.gd` (step 6), `src/ui/kit/kit_look_schema.gd` (the `ui_sounds` declaration)
- `assets/data/ui/ui_sounds.json`
- `tests/integration/ui/ui_cues_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_cues_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`; `production/epics/sound/story-002-shipped-sound-data-and-stand-in-takes.md`, `production/epics/sound/story-005-asking-for-a-sound-by-name.md`
- Unlocks: `production/epics/interface-kit/story-039-every-press-answers-within-three-frames.md`

## Completion Notes (2026-12-13)

NOT complete. Built and tested: five of rule 41's ten moments.

- Built in `src/ui/kit/kit.gd`: `FOCUS_CUE` (`ui_focus`), `BACK_CUE` (`ui_back`), `STEP_CUE` (`ui_step`) beside `CONFIRM_CUE` and `REFUSAL_CUE`. Step 6: a focus moved by this frame's `navigate` asks the focus cue at most once in `focus_cue_gap` of interface time; focus unmoved with the focused stepper's index or slider's step changed asks the step cue; focus set by a screen opening or closing, by repair or by a pointer `move_to` asks nothing. A delivered `back` asks the back cue, `confirm` and `secondary` the confirm cue; `confirm` on an Unavailable piece the refusal cue alone; a notice answered by `back` now asks the back cue. `assets/data/ui/ui_sounds.json` holds all ten definitions (Interface group, interface clock, flat, no loop, `min_gap` 0, `note: stand_in`, each on the existing stand-in take of its name), declared in `src/ui/kit/kit_look_schema.gd`; `src/ui/kit/schema.md` regenerated.
- Tests: `tests/integration/ui/ui_cues_test.gd` (11 at first; 12 with ruling 5). Seen failing first: `BROKEN  res://tests/integration/ui/ui_cues_test.gd: the suite does not load` (`Cannot find member "FOCUS_CUE" in base "Kit"`, `BACK_CUE`, `STEP_CUE`). The tests that passed once the constants existed (opening asks nothing, a confirm that opens a sheet asks only the confirm cue) were proved by a mutant asking the focus cue on every focus change: 9 of 11 failed; restored. `tests/unit/sound/sound_shipped_data_test.gd::test_the_kits_ten_cues_are_interface_sounds_on_the_interface_clock_with_stand_in_takes` seen failing first: `line 117: found [] expected 10, got 0`.
- Changed: `ui_unavailable_test.gd`'s refusal test clears the calls after its `navigate` (that move now asks a focus cue). `tests/support/factories/kit_look_rows.gd` loads Sound's schema and its empty files, and an empty `ui_sounds.json`, because the kit's rows go into `sound_defs`.
- Open: (1) page cue (tabs, story 033); (2) typed cue (letter board, story 042); (3) arrival cue for a screen opened by an `open_` action while exploring, not by a press (story 016 / the exploring open path); (4) notice cue for a notice raised by a `use` press while exploring (stories 021 to 024); (5) message cue (story 025); (6) "a screen definition that removes the refusal cue is refused": `ScreenDef` has no cue field yet, since a screen's own cue for an act is not built; (7) AC-59 over every kit-sheet piece, usable and Unavailable, with a tab action; ~~(8) the gap in force~~ closed 2026-12-13, see "Ruling 5 built" below.

### Lead rulings (2026-12-13)

1. **`ui_sounds` not required:** stands, so catalogs without `SoundSchema` still load.
2. **Quit-frame leak:** a sound-side fix, not a silenced cue. A closing frame may ask for a cue; Sound's teardown must free a voice that is still playing.
3. **`secondary` gets the confirm cue:** yes.
4. **`secondary` on an Unavailable piece:** a refusal, the same as `confirm`.
5. **Gap in force:** owed. The kit reads Input's `nav_repeat_interval` (through the input port) and uses the smaller of it and `focus_cue_gap`.
6. Stories 012 to 014 stay Ready; 014 waits on story 032.

### Ruling 5 attempted (2026-12-13, with stories 012 and 013)

Not built. The input port `InputActions` (`src/input/input_actions.gd`) has no query for `nav_repeat_interval`; only `InputTuning` holds it, and the kit is handed the port, not Input's tuning. Reading it "through the input port" needs Input to add one abstract query (for example `nav_repeat_interval() -> float`) to `InputActions`, `InputSystem` and the shared fake `ScriptedInputActions`, which are outside `src/ui/`. Once it exists the kit side is one line in `Kit._cue_navigation` (`minf(focus_cue_gap, _input.nav_repeat_interval())`) and one test in `tests/integration/ui/ui_cues_test.gd` (a repeat interval smaller than `focus_cue_gap` lets two moves that far apart each ask a cue). Open item (8) above stays open.

### Ruling 5 built (2026-12-13, with story 013)

- Input added `nav_repeat_interval()` to `InputActions` (and `ScriptedInputActions.set_nav_repeat_interval`). `Kit._cue_navigation` (`src/ui/kit/kit.gd`) now uses `minf(focus_cue_gap, _input.nav_repeat_interval())` as the gap in force (`focus_cue_gap` alone when the kit has no input port).
- Test: `tests/integration/ui/ui_cues_test.gd::test_cues_a_repeat_interval_under_the_gap_lets_two_moves_that_far_apart_each_ask_a_cue` (repeat interval `focus_cue_gap - 0.01`, two moves `focus_cue_gap - 0.005` apart). Seen failing first: `line 260: the gap in force is the smaller of focus_cue_gap and nav_repeat_interval (ruling 5) expected Array[StringName]([&"ui_focus", &"ui_focus"]), got Array[StringName]([&"ui_focus"])`. Passes with the change; the suite is 12 of 12.
- Open item (8) is closed. Items (1) to (7) stay open; the story stays In Progress.
