# Story 008: The one focus moves by formula 4, wraps only on a fresh press, and steppers take left and right

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

`Focus` owns one focus over the engine's split focus: a stack of layers, only the top takes input. `navigate` fires reach it in the kit's step: a named neighbour wins, then formula 4's score, then a list or grid wraps, only on a fire with `repeat` false (rule 12; ruling R63 for grids). Steppers and sliders take left and right.

**GDD**: `design/gdd/interface-foundation.md` (rules 11, 12; formula 4; AC-14, AC-15, AC-16, AC-17)
**Requirement**: `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 4 (the focus spike's way (b)): `Focus` is the only writer of focus; formula 4 (`nav_score`, `nav_side_weight` from data) over the top layer's focusable pieces; wrap only with `repeat` false; one step a frame. ADR-0009: `navigate` fires with a `repeat` flag on the interface clock (Input formula 8); tests use `ScriptedInputActions`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.6 split focus: the kit never relies on engine focus for movement.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only writer of focus and the only caller of `grab_focus` (plus `KitField.edit()`). (ADR-0011 D4)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-14 to AC-17 and ADR-0011 Validation 3 (first three parts):*

- [x] **GIVEN** `Focus` with a layer of test pieces and `ScriptedInputActions`, **WHEN** formula 4's example is run, **THEN** A scores 20 and B 28 and "right" moves to A, and with `nav_side_weight` 1.0 B scores 15 and takes focus; ties go to the upper, then the left; in a five-row list with focus on the last row `navigate` down with `repeat` true stays and with `repeat` false wraps to the first, but with a button below it both move to the button; in a 3x3 grid down from the bottom middle cell wraps to the top middle cell; a stepper on its last value steps to its first with focus unmoved; a slider at its top step does not change; and the focus spike's 27-step session ends where the spike's did.

---

## Implementation Notes

- `src/ui/kit/focus.gd` (`move_to`, layers, `repair` stub for story 020), `kit_stepper.gd`, `kit_slider.gd`, `kit_list.gd`, `kit_grid.gd` as far as navigation needs; `ScriptedInputActions` from the input epic.

---

## Out of Scope

- Story 018: the pointer moving focus. Story 020: repair when a piece goes. Story 037: the reader mirror.

---

## Files

- `src/ui/kit/focus.gd`, `src/ui/kit/kit_list.gd`, `src/ui/kit/kit_grid.gd`, `src/ui/kit/kit_stepper.gd`, `src/ui/kit/kit_slider.gd`
- `tests/unit/ui/ui_focus_navigate_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_focus_navigate_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: `tests/unit/ui/ui_focus_navigate_test.gd` (16 tests, passing under `bash tests/run.sh ui_focus_navigate`).

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`; `production/epics/input/story-007-scripted-input-actions-for-readers.md`, `production/epics/input/story-016-navigate-repeats-on-the-interface-clock.md`
- Unlocks: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`

## Completion Notes

**Completed**: 2026-12-13
- **Built**: `src/ui/kit/focus.gd` (`Focus`: a stack of layers, `push_layer`, `pop_layer`, `focused`, `move_to` (the only writer; refuses a piece outside the top layer, hidden, or taking no focus), `navigate(dir, repeat)`, `read_input(input)` (this frame's first `navigate` fire, one step a frame), `repair`, `place_hand`, `hand`, `teardown`). Focus sets Focused on the piece that has it and Rest on the one that had it; a covered layer keeps its focus drawn at Rest and gets Focused back when the layer above closes. `Focus` makes and owns the one `KitHand` (lead ruling 2 of story 007) and places it at the focused choice's `hand_rect_u()` only while that piece is shown.
- `src/ui/kit/kit_list.gd` (`KitList`: up and down wrap to the other end), `kit_grid.gd` (`KitGrid`, `columns`: wrap to the far end of the same column or row, hidden or unfocusable cells skipped), `kit_stepper.gd` (`KitStepper`, `value_keys`: left and right wrap round, focus unmoved), `kit_slider.gd` (`KitSlider`, `top_step`: left and right stop at the ends). All only as far as navigation needs.
- `KitPiece` gains rule 12's named neighbours (`neighbour_up/down/left/right`, piece ids, exported) and `neighbour(dir)`, plus two virtuals: `side_step(delta) -> bool` and `wrap_from(from, dir) -> KitPiece`.
- `UiFormulas` gains formula 4: `nav_score`, `nav_side`, `nav_beyond` (written for right, axes turned for the rest). Ties: smaller `side`, then the upper, then the left.
- `tests/support/fakes/scripted_input_actions.gd` gains ADR-0009's `fire_navigate(dir, repeat, stamp)`: queued fires are published as the frame's events at the next `read_input`, which clears the last frame's. Announcements work as before.
- **Seen failing first** (test written before any code, `bash tests/run.sh ui_focus_navigate`): `SCRIPT ERROR: Parse Error: Could not find type "Focus" in the current scope.` (and the same for `KitList`; `Static function "nav_score()" not found in base "UiFormulas".`).
- **Bite proved** by removing the `repeat` guard before the wrap and restoring it: `line 166: a repeat never wraps expected &"row_5", got &"row_1"` and `line 195: a repeat stays on the bottom cell expected &"cell_2_1", got &"cell_0_1"`, 14 passed, 2 failed.
- **The 27-step session**: the spike's screen at half its pixel sizes in units (two plates, a list, a field stand-in, a modal layer). Navigate steps go through `ScriptedInputActions.fire_navigate`, one frame each, then `read_input`; pointer steps (7, 8, 14, 15, 16b, 22, 26) are `move_to(piece, true)` until story 018 brings the hit-test; Tab, window focus and confirm steps feed a frame with no fire. Ends on `load`, as the spike's did. Step 13 (five keys inside the modal) is four frames of one fire each, because Input fires `navigate` at most once a frame; Tab is not `navigate`.
- **Suite**: `bash tests/run.sh` 772 passed, 14 failed, 122 suites load, exit 3. All 14 failures and the 49 script errors are in boot, app, sound and title tests and trace to `VoiceBusPool._notification (res://src/audio/voice_bus_pool.gd:83)` (`teardown` on a null instance) and the in-progress `src/app/` files of the sound 007 / boot 014 builder; no failure touches the kit. `selfcheck.sh` and `spine_check.sh .` exit 0.
- **Screenshot**: none. Not player-observable yet: nothing in the running game makes a `Focus` until `Kit` and the screens hold one (below). The hand's look is unchanged from story 007's evidence.

**For a lead / not done here:**
1. **`Focus._init(side_weight, parts)`, not the ADR's `_init(reader)`**: `ReaderState` does not exist until story 037 (amendment D1: each port is added by the story that first uses it). The weight is handed in from `KitKnobs.nav_side_weight`; the hand needs the parts.
2. **`repair()` is more than a stub**: the 27-step session needs rule 15's successor (steps 17 and 18), so the basic one is here: the next shown piece of the gone piece's holder, else the one before, else the layer's first. Story 020 still owes the fault when nothing is left, the empty list's "nothing here" row, and plates as holders by rule.
3. **Wiring owed (story 010, `src/ui/kit/kit.gd`)**: `Kit` makes one `Focus` from its parts and knobs, adds `focus.hand()` as its own last layer child (the hand's parent must sit at the canvas origin), calls `repair()` then `read_input(input)` in `step_interface`, and `place_hand()` in `present`; screens call `push_layer`/`pop_layer`. `Kit.setup` needs the input port for that. No App change is needed beyond what story 010 brings.
4. **A stepper on a held right**: rule 12 says a repeat never wraps a list or grid, but says nothing for a stepper; here a held right keeps stepping round the values. Rule needed if a repeat should stop at the last value.
5. **Unavailable stepper or slider**: left and right are taken and change nothing (rule 8), so focus does not leave sideways. Confirm.
6. **Stepper and slider look rows**: both draw from the `choice` rows until the art director adds rows of their own; the slider draws no track yet.
7. **Named neighbours** are four exported piece-id fields on `KitPiece`; story 009's screen definitions may want them in the screen's data instead.

### Lead rulings (2026-12-13)

1. **Constructor:** `Focus._init(side_weight, parts)` stands until the reader interface lands (story 037), which then moves to ADR-0009's `_init(reader)`.
2. **repair():** the basic rule 15 fallback built here stands. Story 020 still owes the empty-layer fault, the "nothing here" row and plates as parents.
3. **Wiring:** owed to story 010 inside `Kit` (one `Focus`, hand as last child at the canvas origin, `repair()` then `read_input()` in `step_interface`, `place_hand()` in `present`, screens push and pop layers, `Kit.setup` takes the input port).
4. **Held right on a stepper:** a repeat does not wrap a stepper either; it stops at the last value. Same spirit as rule 12. Owed to the stepper's own story, with a GDD one-liner for the owner.
5. **Unavailable stepper or slider:** confirmed. Left and right are consumed and change nothing.
6. **Stepper and slider looks:** borrowing `choice` rows is a stand-in; the art director owes their rows and a slider track.
7. **Named neighbours:** stay as `KitPiece` exports until story 009 decides whether screen data holds them.
