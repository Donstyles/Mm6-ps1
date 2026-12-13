# Story 018: The pointer moves focus only past `pointer_wake`, a click acts on release over the same piece, and one act wins a frame

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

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
