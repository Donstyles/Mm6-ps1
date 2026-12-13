# Story 029: In steady state Input keeps nothing new, reads each device once a frame, and sends nothing when nothing changed

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Input runs every frame for the whole game; a slow leak or a per-frame allocation would show as a hitch hours in (AC-43). What a script can measure is measured; the rest (a temporary made and freed inside a frame) is a code-review rule.

**GDD**: `design/gdd/input-and-bindings.md` (AC-43)
**Requirement**: `TR-input-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: 1,000 steady frames: `Performance.OBJECT_COUNT` and `MEMORY_STATIC` unchanged after frame 1, `connected_pads` called once a frame, no `InputActions` signal; `read_input` and what it calls make no `.new(`, no array or dictionary literal, no `duplicate()` and no string, buffers made in `_init` (ADR-0009 Validation 31; ADR-0013 Decision 10: blocking suites assert work done, never time).
**ADR Version**: ADR-0009 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: both Accepted. ADR-0013 names ADR-0002, 0003 and 0014 for its rendering, save and figures rows only; not used here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Probe G: both monitors steady over 300 idle frames headless; a temporary freed inside a frame is invisible to every script-readable monitor in 4.7.2.

**Control Manifest Rules (Input, ADR-0009)**:
- Test rule: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From ADR-0009 Validation 31 and Input AC-43:*

- [ ] **GIVEN** every action bound and a `FakeInputHost` pad connected, input held steady after frame 1, **WHEN** 1,000 frames run, **THEN** `Performance.OBJECT_COUNT` and `Performance.MEMORY_STATIC`, read at the same point of each frame into arrays sized beforehand, are unchanged after frame 1, `connected_pads` was called exactly once a frame, and no `InputActions` signal was emitted; and the code-review rule (no `.new(`, literal, `duplicate()` or string in `read_input`'s path) is checked and noted in the story's review.

---

## Implementation Notes

- The code-review half cannot be a test (the traceability's Known Gap); `/code-review` reads it from here.

---

## Out of Scope

- Story 031: time on the reference machine.

---

## Files

- `tests/unit/input/input_steady_state_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_steady_state_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-021-controller-loss-and-return.md`
- Unlocks: `production/epics/input/story-031-input-step-within-its-budget.md`
