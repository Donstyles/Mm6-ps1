# Story 016: navigate fires in four directions and repeats on the interface clock, at most once a frame

> **Epic**: Input and bindings
> **Status**: In Review
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Menus on the title are walked with `navigate`. Holding a direction repeats after a delay (formula 8) on the interface clock, which runs while the world clock is stopped, so the title and pause menus repeat the same (rule 16). A diagonal picks one direction, vertical on a tie (rule 12).

**GDD**: `design/gdd/input-and-bindings.md` (rules 12, 16; formula 8; AC-15, AC-47, AC-48)
**Requirement**: `TR-input-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Repeating `navigate` on the interface clock; four directions, vertical on a tie; `repeat` flag; a change of the larger axis fires at once with `repeat` false (ADR-0009 Decision 5; ADR-0004's interface clock).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `read_input` reads time only from its `ClockView`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From Input AC-15, AC-47, AC-48 and ADR-0009 Validation 19:*

- [ ] **GIVEN** Menu, starting values, 60 frames a second and the world clock stopped, **WHEN** `navigate` down is held 1.05 s, **THEN** it fires exactly 8 times, each within one frame of 0, 0.40, 0.50, 0.60, 0.70, 0.80, 0.90 and 1.00 s, the first with `repeat` false and the one at 0.40 s true; held 0.39 s it fires once; at an interval of 0.03 s and 20 frames a second no frame fires twice; a hold across `run_frames(1, 1.0)` fires once; stick right 0.60 and down 0.70 fires down, right 0.70 and down 0.60 fires right, 0.60 and 0.60 fires down, D-pad up and right fires up; and a held push sliding from right-larger to down-larger fires down in that frame with `repeat` false.

---

## Implementation Notes

- `ActionEvent.Dir`, `repeat`; timings from `InputTuning`.

---

## Out of Scope

- Story 024: Capture's timeout (same clock).

---

## Files

- `src/input/input_system.gd`, `src/input/input_formulas.gd`
- `tests/unit/input/input_navigate_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_navigate_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] see Completion Notes

---

## Dependencies

- Depends on: `production/epics/input/story-009-contexts-and-rule-17-cancel.md`, `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: the title screen's menu stories (title-screen epic)

## Completion Notes

- Seen failing: none run before the code (tests were written after it, in one step). Broken on purpose after: repeats disabled gave `line 35: expected 8, got 1` and `line 67: the next 1 s frame owes eight and delivers one expected 1, got 0`; the four-button direction lookup disabled gave `line 85: expected ["navigate:0:3:false"], got []` (tap). Restored.
- Built: `navigate` from end-of-batch state: keys and D-pad (four-button slots, Waiting inputs left out, last pressed wins per axis), and the left stick when past formula 5's press point on its scaled length (hysteresis kept every step so a stick held into Menu is Waiting until it comes back). Direction by larger absolute axis, vertical on a tie; keys beat D-pad beat stick on equal strength. A new direction fires at once with `repeat` false; a hold repeats by `InputFormulas.nav_fires` (formula 8), at most once a step, dropped fires not saved up. A press and release inside one step still fires once (an addition, GDD rule 16 spirit). All times from the `ClockView` interface clock; tuning from `InputTuning`.
- Story 009's clause "W held into Menu fires no navigate" is now tested in `input_contexts_test.gd` (broke the Waiting filter on purpose: `line 197: W is Waiting: no navigate expected [], got ["navigate:0"]`).
- Tests: `tests/unit/input/input_navigate_test.gd`, 13 pass. `InputDefs.navigate()` and `InputRig.navigate_fires/frame_detail` added.
- Also from the lead: `nav_repeat_interval() -> float` on `InputActions`, `InputSystem` (from `InputTuning`) and `ScriptedInputActions` (`set_nav_repeat_interval`, default 0.1); `tests/unit/input/input_nav_interval_test.gd`, 2 pass (seen failing: SCRIPT ERROR, nonexistent function).
- Owed to App: nothing new.
