# Story 020: Losing focus cancels what is held and lets the pointer go; on return held keys wait and sticks count at once

> **Epic**: Input and bindings
> **Status**: In Progress
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Alt-Tab must not leave the party walking, and the click that brings the window back must not attack (rule 18). Game flow hears `focus_lost` and pauses.

**GDD**: `design/gdd/input-and-bindings.md` (rule 18; AC-21 second half, AC-50 first two clauses, AC-53)
**Requirement**: `TR-input-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Focus out (from `InputReader`'s `WM_WINDOW_FOCUS_OUT` note) releases every held action as CANCELLED and emits `focus_lost`; the pointer is Let go and no mouse input is read; on focus in, held keys and buttons are Waiting until released, sticks count at once, `focus_regained` is emitted; the X11 held-key limit is accepted (ADR-0009 Decision 7; ADR-0004 focus notes).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.6 split mouse focus from keyboard and pad focus; `APPLICATION_FOCUS_*` avoided. Real window managers by hand (Validation 26).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: a CANCELLED press is no release. (ADR-0009 D7)

---

## Acceptance Criteria

*From Input AC-21 (focus), AC-50 (first two clauses), AC-53, with `push_focus`:*

- [ ] **GIVEN** W held in Exploring with the pointer Looking, **WHEN** `push_focus(false)` arrives, **THEN** that frame gives CANCELLED for `move`'s keys, `move` is (0, 0), `focus_lost` is emitted once, the pointer is Let go (host records `MOUSE_MODE_VISIBLE`) and mouse motion changes no `look`; **WHEN** `push_focus(true)` arrives with W still down and a left click, **THEN** `move` stays (0, 0) until W is let go and pressed again, the click fires no `attack`, and the pointer is Looking again; and a left stick held forward across the same loss gives `move` forward in the frame focus returns.

---

## Implementation Notes

- Manual (Validation 26): hold W, Alt-Tab, click back on Windows, macOS and Linux; record whether W fires; `production/qa/evidence/input-focus-evidence.md`.

---

## Out of Scope

- Story 032: Game flow's Pause and Hero actions' acts on the cancel.

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_focus_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_focus_test.gd`, must exist and pass; Validation 26's manual record.

**Status**: [ ] `tests/unit/input/input_focus_test.gd` written and passing (12); manual record open

---

## Dependencies

- Depends on: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`, `production/epics/input/story-013-move-is-never-longer-than-one.md`
- Unlocks: `production/epics/input/story-032-cancelled-is-no-release-in-play.md`

## Completion Notes

- Seen failing: first run, 12 of 12 failed, e.g. `line 51: expected ["walk_slowly:2"], got []`, `line 68: expected Vector2(0, 0), got Vector2(30, 4)`.
- Built: focus out cancels every Down action (toggled too), forgets key and mouse state, drops key and mouse events until focus in, zeroes `move`, `look` and `navigate`, puts the pointer in Let go (host `MOUSE_MODE_VISIBLE`); pad buttons and pulls down across the loss, or pressed while out, wait on return; sticks count at once (readings kept); an echo press of a key not held is down and Waiting (ADR Decision 7); the first mouse press in the focus-in step or the next waits. `InputRig.key` gained `echo`.
- Story 005's integration test pushed a release and a click between a focus-out and focus-in note and expected them delivered; per ADR Decision 7 they are dropped, so its expectation became `use:0, use:2` (edited in `tests/integration/input/input_reader_frames_test.gd`).
- Tests: `tests/unit/input/input_focus_test.gd`, 12 pass.
- Open: (1) the AC says CANCELLED "for `move`'s keys", but `move` is a pair with no `ActionEvent`; the test checks CANCELLED for held button actions and `move` (0, 0), a lead ruling. (2) Validation 26's manual record `production/qa/evidence/input-focus-evidence.md` is not made (needs real machines). (3) A stick direction bound as a button, held across the loss, waits like a button rather than counting at once. (4) Vibration stop is story 028's. Left In Progress for (2).
