# Story 019: A held action set to toggle stays down until pressed again, and a context change cancels it

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A player who cannot hold a key may set any held action (`free_pointer`, `walk_slowly`) to toggle (rule 13); the set is the option `input.toggles`.

**GDD**: `design/gdd/input-and-bindings.md` (rule 13; AC-16, AC-54)
**Requirement**: `TR-input-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0015: Settings and the options file
**ADR Decision Summary**: Hold or toggle per held action from `InputOptions.toggles` (`idents`); rule 17 cancels a toggled action on a context change (ADR-0009 Decisions 5, 6, 10).
**ADR Version**: ADR-0009 2026-12-13; ADR-0015 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number and option from `InputTuning` or `InputOptions`. (ADR-0009 D5)

---

## Acceptance Criteria

*From Input AC-16 and AC-54:*

- [ ] **GIVEN** `free_pointer` and `walk_slowly` in `input.toggles`, **WHEN** Left Alt is pressed and let go once, **THEN** the pointer stays Free, and pressed and let go again the mouse looks again; **WHEN** Left Shift is pressed and let go once, **THEN** `walk_slowly` stays Down, and again it is Up; **GIVEN** `walk_slowly` Down, **WHEN** the context changes to Menu, **THEN** it reports CANCELLED and is Up on return to Exploring.

---

## Implementation Notes

- `set_options` only stores; the new toggles apply at the next `read_input`.

---

## Out of Scope

- The options screen that sets it: interface-kit or title-screen epics.

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_toggle_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_toggle_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_toggle_test.gd`, 9 pass

---

## Dependencies

- Depends on: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`, `production/epics/input/story-006-saved-binding-rows-are-applied.md` (`InputOptions`)
- Unlocks: None

## Completion Notes

- Seen failing: `line 28: a release changes nothing expected [], got ["walk_slowly:1"]` (6 of 9 failed before the code). Two tests passed at once (hold mode; toggled `free_pointer` cancelled by a context change); with `_latched.clear()` removed from the cancel both failed (`line 99: expected [], got ["walk_slowly:2"]`, `line 116: expected 0, got 1`), then restored.
- `_latched` holds toggled Down actions; `_toggle_mode` marks an action pressed in toggle mode so its release is silent and its cancel is not doubled. `set_options` still only stores; new toggles apply at the next `read_input` (tested).
- Tests: `tests/unit/input/input_toggle_test.gd`, 9 pass. All clauses of the AC are met.
