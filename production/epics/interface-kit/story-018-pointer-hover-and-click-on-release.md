# Story 018: The pointer moves focus only past `pointer_wake`, a click acts on release over the same piece, and one act wins a frame

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13 (built; one App wire for a lead)

## Context

Rule 13: a resting pointer does not take focus when a screen opens; movement past `pointer_wake` units moves focus to the piece under it; `navigate` wins over a resting pointer. Rule 16: a click acts on release over the piece it was pressed on; dragged off, nothing acts; when a click and `confirm` meet in one frame, only one acts, by stamp (ruling R62).

**GDD**: `design/gdd/interface-foundation.md` (rules 13, 16; AC-18, AC-19, AC-22, AC-23)
**Requirement**: `TR-ui-006`, `TR-ui-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 5: the kit hit-tests the top layer's pieces by laid-out rects; movement summed since the layer opened or focus last moved, past `pointer_wake`, moves focus; the sum resets when `UiUnits` is refilled; press focuses and shows Pressed, act on release over the same piece, past `drag_start` a drag; one act a frame by stamp. ADR-0009 Decision 12: `InputActions.pointer(out)` in window pixels.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Every piece is `MOUSE_FILTER_IGNORE`; the engine's hover is harmless.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: a kit piece connects no engine signal and has no `_gui_input`. (ADR-0011 D3)
- Required: `Focus` is the only writer of focus. (ADR-0011 D4)

---

## Acceptance Criteria

*From Interface foundation AC-18, AC-19, AC-22, AC-23 (ADR-0011 Validation 4):*

- [ ] **GIVEN** `ScriptedInputActions` and a test screen, **WHEN** it opens under a resting pointer over the fourth row, **THEN** focus is on the first piece, stays after 1 unit of movement and moves to the fourth row after 3 units in all; `navigate` scrolling a list under a resting pointer keeps focus where `navigate` put it every frame; down on key A and up on B acts neither, down and up on A acts A once on release; `confirm` at 10.000 s with a click 9.990 to 10.004 s on another piece acts only `confirm`, a click released at 9.998 s before a `confirm` at 10.000 s acts only the click, both at 10.000 s act only `confirm`, the dropped press asks no cue and changes nothing; and a resize under a resting pointer moves no focus.

---

## Implementation Notes

- Hit-testing lives in the kit's step 4 (`kit.gd`); the pointer's drawing is story 019.

---

## Out of Scope

- Story 019: the drawn pointer. Story 043: drags and pick up and put down.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/focus.gd`
- `tests/integration/ui/ui_pointer_acts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_pointer_acts_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/ui/ui_pointer_acts_test.gd` (14 tests). Screenshot: `production/qa/evidence/interface-kit-story-018-pointer/hover.png`.

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`; `production/epics/input/story-017-pointer-states-and-mouse-mode.md`
- Unlocks: `production/epics/interface-kit/story-019-the-games-own-pointer.md`, `production/epics/interface-kit/story-043-nothing-by-pointer-alone.md`

## Progress Notes (2026-12-13)

Not started (the builder's turns went to story 026). Found while reading, for whoever starts it:

- **Blocked on Input for the click half (AC-22, AC-23).** `InputActions` gives the kit no mouse button events: `PointerState` carries only `mode` and `position`, and in the `menu` and `conversation` contexts no action is bound to `mouse:left`, so a click produces no `ActionEvent`. The kit cannot see a press or a release, where it was, or when. The change Input would need (not made: `src/input/` is not this epic's): a per-frame list of pointer button events, for example `InputActions.pointer_buttons(out: Array[PointerButton])`, each with the button, press or release, its window-pixel position and a stamp, plus `ScriptedInputActions` support to queue them.
- **Stamps.** `ActionEvent.stamp` is documented as "the frame's `interface_time()`; every event of a frame shares it", so AC-23's 9.990 / 9.998 / 10.004 s inside one frame cannot occur with the real Input; R62's "by stamp" would always tie and `confirm` would always win. A lead must say whether Input gives per-event times or AC-23 is read with `order`.
- The hover half (AC-18, AC-19, resize) needs only `pointer().position` and can be built without Input changes.

### Lead rulings (2026-12-13, before the build)

1. **Split.** This story builds hover (AC-18, AC-19, the resize case) now, from `pointer().position`. The click half (AC-22, AC-23) waits on input story 035, which adds a per-frame list of pointer button events.
2. **AC-23 is judged by event order within a frame**, not by per-event times: ADR-0009 gives every event in a frame the frame's stamp, so "one act a frame" (R62) uses the order the events arrived.

### Carried in from input story 035 (2026-12-13)

- `InputActions.pointer_buttons(out)` is built; one `order` counter per frame covers action events and pointer buttons.
- Act on the left button only (a right click also fires `back`).
- Drop a held press when `focus_lost` fires (no release will come).

## Build Notes (2026-12-13)

- **Built.** `Focus`: `pointer_moved(distance_u, wake_u, under)` (rule 13's sum; past `pointer_wake` focus moves to `under`, onto nothing it stays), `reset_wake()`, `wake_sum()`, `navigated()` (set by `read_input`), `piece_at(point_u)` (the hit-test: the top layer's shown focusable pieces by laid-out `rect_u`, front to back). The sum starts again when a layer opens or the top one closes and on every focus change but the pointer's (`_take`). `Kit`: step 4 `_step_pointer()` after the navigate cue (so a pointer move asks no focus cue): only while `PointerState.mode` is Free, movement is the pixel delta over `ui_scale`, skipped in a frame `navigate` fired and in a frame `UiUnits` was refilled (which also resets the sum). Step 5 `_deliver_act()` now reads `pointer_buttons` too: left button only; a press takes focus at once (`move_to(piece, true)`) and is held; a release over the held piece is a click, acted as `confirm` on that piece (`_act(&"confirm", piece, event)` with an `ActionEvent` carrying the release's stamp and order; refusal cue on an Unavailable piece, else the confirm cue). One act a frame by `order` (lead ruling 2): the earlier of the first act press and the first completed click acts; the other is dropped whole, and a dropped click's press of the same frame moves no focus. `_on_focus_lost()` records a loss; the held press is dropped. A notice showing drops the held press (clicks on notices are not built).
- **Seen failing** (before any kit code): 8 of 14 failed, for example `test_pointer_a_screen_opened_under_a_resting_pointer_wakes_only_past_pointer_wake: line 221: 3 units in all, still over the fourth row expected &"row_4", got &"row_1"`; `test_pointer_down_and_up_on_a_acts_a_once_on_the_release: line 306: expected ["confirm:row_3"], got []`; `test_pointer_a_click_released_before_confirm_in_one_frame_acts_alone: line 351: only the click acts expected ["confirm:row_3"], got ["confirm:row_1"]`; `test_pointer_navigate_and_movement_in_one_frame_navigate_wins: line 256: expected &"row_1", got &"row_5"` (with the test's wake helper not yet waking). Six passed at once, so I broke the built code on purpose, one break at a time, and restored it after each: hover in every pointer mode gave `test_pointer_while_looking_takes_no_focus: line 283: expected &"row_1", got &"row_4"`; acting on any button gave `test_pointer_a_right_click_acts_nothing: line 317: expected [], got ["confirm:row_3"]`; not dropping on a focus loss gave `test_pointer_a_press_held_over_a_focus_loss_acts_nothing_on_release: line 329: expected [], got ["confirm:row_3"]`; a click always winning gave `test_pointer_a_click_released_after_confirm_in_one_frame_is_dropped: line 340` and `test_pointer_confirm_and_click_with_one_stamp_act_by_arrival_order: line 362: expected ["confirm:row_1"], got ["confirm:row_3"]`; no reset on a refill gave `test_pointer_a_resize_under_a_resting_pointer_moves_no_focus: line 272: a resize is no movement expected &"row_1", got &"row_4"`. Restored: 14 of 14 pass.
- **Screenshot** (`production/qa/evidence/interface-kit-story-018-pointer/hover.png`, `tests/visual/kit_pointer_hover_capture.tscn`, 1280x720, gl_compatibility): the third of four choices on a plate in its Focused look (red ink, underline) with the brass hand, after 3 units of pointer movement onto it. The game's quill is story 019, so a thin white cross marks the pointer's pixel. What reads badly: the cross sits just right of the words, over a part of the row's rect that draws nothing, so nothing shows how far a row reaches for the pointer; the red Focused ink on the brown plate is low in contrast; the hand hangs half over the plate's left edge.

### Open for a lead (why the story stays In Progress)

1. **App must wire `focus_lost`.** `tools/ci/spine_check.sh` refuses a `.connect(` outside `src/app/`, so the kit cannot wire Input's `focus_lost` itself. The kit has the recorder `Kit._on_focus_lost()` (listed in `_RECORDERS`, so `teardown` disconnects it); the test wires it. Without the wire a press held over a focus loss and a guarded click's lone release over the same piece would act. The change (not made: `src/app/` is not this epic's): in `src/app/wiring.gd` `wire_kit`, add an `input: InputActions` argument and `input.focus_lost.connect(kit._on_focus_lost)`, with its caller and the wiring catalogue row updated.
2. **R62's tie is unreachable under ruling 2.** One `order` counter covers action events and pointer buttons, so no two events tie. AC-23's "both at 10.000 s, only `confirm`" is tested as "same stamp, `confirm` arrived first". A lead should say whether the GDD's "on equal times `confirm` acts" is to be struck or kept as moot.
3. **Not built, named for their stories:** the Pressed look on a press (ADR-0011 D5; `press_time`, with `confirm`'s Pressed, story 039), `drag_start` (story 043), clicks on a notice's choices (rule 24; story 022 or a new one), the HUD hit-test over the world (D5 "Over the world"), and the drawn pointer (story 019). There is no list scrolling yet (formula 7), so AC-19 is tested with `navigate` moving focus down a list under a resting pointer.

### Lead rulings (2026-12-13, after the build)

1. App wires Input's `focus_lost` to `Kit._on_focus_lost` in `Wiring.wire_kit` (which now takes `input`), with the kit added to the wiring catalogue's `focus_lost` row: done by the lead; `tests/integration/app` passes.
2. R62's equal-time tie cannot happen with one `order` counter per frame; AC-23's "both at 10.000 s" is tested as "same stamp, `confirm` arrived first". A GDD one-liner for the owner marks the tie rule moot.
3. Pressed look on a press (story 039), `drag_start` (043), clicks on a notice's choices, the HUD hit-test and the drawn pointer (019) stay with their stories.
4. With these, every clause is met. Status: Complete.
