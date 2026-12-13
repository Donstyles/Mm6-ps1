# Story 029: In steady state Input keeps nothing new, reads each device once a frame, and sends nothing when nothing changed

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Input runs every frame for the whole game; a slow leak or a per-frame allocation would show as a hitch hours in (AC-43). What a script can measure is measured; the rest (a temporary made and freed inside a frame) is a code-review rule.

**GDD**: `design/gdd/input-and-bindings.md` (AC-43)
**Requirement**: `TR-input-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: 1,000 steady frames: `Performance.OBJECT_COUNT` and `MEMORY_STATIC` unchanged after frame 1, `connected_pads` called once a frame, no `InputActions` signal; `read_input` and what it calls make no `.new(`, no array or dictionary literal, no `duplicate()` and no string, buffers made in `_init` (ADR-0009 Validation 31; ADR-0013 Decision 10: blocking suites assert work done, never time).
**ADR Version**: ADR-0009 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: both Accepted. ADR-0013 names ADR-0002 (Accepted 2026-12-13), 0003 and 0014 (Proposed) for its rendering, save and figures rows only; not used here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Probe G: both monitors steady over 300 idle frames headless; a temporary freed inside a frame is invisible to every script-readable monitor in 4.7.2.

**Control Manifest Rules (Input, ADR-0009)**:
- Test rule: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From ADR-0009 Validation 31 and Input AC-43:*

- [x] **GIVEN** every action bound and a `FakeInputHost` pad connected, input held steady after frame 1, **WHEN** 1,000 frames run, **THEN** `Performance.OBJECT_COUNT` and `Performance.MEMORY_STATIC`, read at the same point of each frame into arrays sized beforehand, are unchanged after frame 1, `connected_pads` was called exactly once a frame, and no `InputActions` signal was emitted; and the code-review rule (no `.new(`, literal, `duplicate()` or string in `read_input`'s path) is checked and noted in the story's review.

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

**Status**: [x] Created and passing: `tests/unit/input/input_steady_state_test.gd` (1 test)

---

## Dependencies

- Depends on: `production/epics/input/story-021-controller-loss-and-return.md`
- Unlocks: `production/epics/input/story-031-input-step-within-its-budget.md`

---

## Completion Notes

- Built: `tests/unit/input/input_steady_state_test.gd`.
  - Setup: shipped actions (every action bound) and `FakeInputHost` pad 0 connected. W, pad A and the left stick (0.8) are held, then one step settles.
  - It runs 1,000 steps through the new `InputRig.step()`, which writes the clock and calls `read_input` and nothing else.
  - After each `read_input` it reads `Performance.OBJECT_COUNT` and `MEMORY_STATIC` into `PackedFloat64Array`s sized beforehand. It checks that every step equals the first, that `connected_pads` was called 1,000 times (new `FakeInputHost.polls`), that no `InputActions` signal fired (all ten connected to methods) and that the input is still held.
- Seen failing: the test passed at once, so I broke the code twice and restored it each time:
  - (1) An `append` to a member array in each `read_input`: `line 69: steps whose static memory differs from the first (last 30254190, first 30228750) expected 0, got 998`.
  - (2) A second `connected_pads` call in `_poll_pads`: `line 70: connected_pads once a step expected 1000, got 2000`.

### Code review: `read_input`'s steady path (the half no test can see)

- Removed from the steady path in `src/input/input_system.gd`. Each was a temporary made and freed every step, which no monitor shows:
  - The `[1, 2]` slot literals in `_button_direction`, `_stick_shaped`, `_nav_dir_of`, `_nav_stick_index` and `_held_nav_direction`. The loops now use the new `const SLOTS`.
  - The `[0, 0, 0, 0]` literal in `_button_direction` and `_held_nav_direction`. Both now fill the reused `_seqs` made at construction.
  - The `[stick * 2, stick * 2 + 1]` literal in `_handle_axis`. It is now an int loop.
- Checked and left: `.new(`, a literal, `duplicate()` or a string remains in `read_input`'s path only where something changed, never in a steady step:
  - `ActionEvent.new()` when the event pool grows.
  - The axes array on a pad's first sight.
  - `lost_pads` and `came_pads` when the pad list changes.
  - Capture's `[code]` and `_capture_parts.duplicate()`, and log lines.
  - The `StringName` literals (`&"move"`) are constants.
- For review, not changed:
  - (1) `Bindings.slot` is `out.clear()` then `append_array`. Godot's `Array.clear()` may free the buffer, so the append may reallocate on each call. That is a temporary the code rule does not name.
  - (2) `EngineInputHost.connected_pads` takes `Input.get_connected_joypads()`, which the engine builds as a new array on every poll. It is outside our code, and the fake does not show it.

### Lead rulings (2026-12-13, after the build)

1. `Bindings.slot` keeps its output buffer instead of a refill that may reallocate: owed to story 031 (the input step's budget), where it is measured.
2. `EngineInputHost`'s fresh joypad array per poll is the engine's; accepted, measured in story 031.
3. `InputRig.step()` is a test helper and needs no ADR note.
