# Story 030: The ban check finds every planted read of a device outside Input and passes a clean tree

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

"No other system reads a key, a button or a stick" (rule 2, AC-02) is held by a text check over the source, as ADR-0009's Guidelines 1 to 3 ask.

**GDD**: `design/gdd/input-and-bindings.md` (rule 2; AC-02)
**Requirement**: `TR-input-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `InputReader` is the only script with `_input`, `_unhandled_input`, `_unhandled_key_input`, `_shortcut_input` or `_gui_input`; no `InputMap`, `Input.is_action`, `get_vector`, `get_axis`, `action_press`, `flush_buffered_events`, `use_accumulated_input`, `parse_input_event` or `mouse_mode` write outside `src/input/`; no `device == 0` (Guidelines 1 to 3; Validation 21).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: A text check; the name check (§ 11.3) and ADR-0006's wire check are their own epics'.

**Control Manifest Rules (Input, ADR-0009)**:
- Forbidden: `InputMap`, `Input.is_action_*`, `get_vector`, `get_axis`, `action_press`; `flush_buffered_events`, `use_accumulated_input`; `_unhandled_input` and kin outside InputReader; `event.device == 0`. (ADR-0009 D1, D2, D4, Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 21 (greps) and Input AC-02:*

- [x] **GIVEN** new labelled checks in `tools/ci/spine_check.sh` and a fixture tree planting one line of each breach (`_input(` outside `input_reader.gd`, `_unhandled_input(`, `_gui_input(`, `InputMap.`, `Input.is_action_pressed(`, `Input.get_vector(`, `flush_buffered_events`, `Input.mouse_mode =` outside `src/input/`, `Input.` outside `engine_input_host.gd`, `event.device == 0`), **WHEN** the check runs on the fixture tree and on the real `src/`, **THEN** it prints every planted line under its label and exits 1 on the fixture, and exits 0 on the real tree.

---

## Implementation Notes

- Extend the existing script; boot story 007's runner test gains the cases.

---

## Out of Scope

- The name check and the wire check (Validation 21's other parts): events-and-wiring and boot epics.

---

## Files

- `tools/ci/spine_check.sh`
- `tests/fixtures/spine/` (planted input lines)
- `tests/integration/spine/spine_check_input_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_input_test.gd`, must exist and pass; watched failing on the planted tree.

**Status**: [x] Created and passing: `tests/integration/spine/spine_check_input_test.gd` (4 tests); watched failing on the planted tree

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (built), `production/epics/input/story-004-input-reader-buffers-every-event.md`
- Unlocks: None

---

## Completion Notes

- Built: `tools/ci/input_check.sh`, run by `tools/ci/spine_check.sh` on the same root, the way the sound bans are.
  - Labels:
    - `[_input outside InputReader]`
    - `[engine input callback outside InputReader]` (`_unhandled_input`, `_unhandled_key_input`, `_shortcut_input`, `_gui_input`)
    - `[InputMap]`
    - `[Input action query]` (`is_action*`, `get_action_*`, `get_vector`, `get_axis`, `action_press`, `action_release`)
    - `[Input buffering]` (`flush_buffered_events`, `use_accumulated_input`)
    - `[Input.parse_input_event]`
    - `[mouse_mode write outside EngineInputHost]`
    - `[Input outside EngineInputHost]`: any call or property of the `Input` singleton not held by an earlier label, plus `DisplayServer` mouse, warp and cursor calls. The engine's `Input.MouseMode` and `Input.MOUSE_MODE_*` are allowed.
    - `[device compared with 0]`
  - No two patterns overlap, so each planted line is reported once.
- Fixture `tests/fixtures/spine/input_planted/`:
  - 16 planted lines, `# I01` to `# I16`. Each AC breach is there, plus `_shortcut_input`, `use_accumulated_input`, `parse_input_event`, `get_axis` and `action_press`. One `Input.` call sits inside `src/input/` but outside the host.
  - `# OK` lines: the reader's `_input`, the host's `Input.mouse_mode =` and joypad call, the engine's type and constants, and a comment ending "to Input.".
- Seen failing (test first, before the script existed): `line 37: planted line # I06 reported once: expected 1, got 0`, and the same for every marker; 2 of 4 failed. Now it is 4 of 4. The fixture exits 1 and the real tree exits 0.
- Real-tree fix: the doc comment in `src/input/input_code.gd` that named `device == 0` now reads "never from the device number". It is a text check, so the line was rewritten.
- Deviations to note:
  - (1) The AC says "`Input.mouse_mode =` outside `src/input/`". The check is tighter: outside `engine_input_host.gd`, since Guideline 2 makes EngineInputHost the only caller of `Input`. No current code is affected.
  - (2) The checks live in `input_check.sh` called from `spine_check.sh`, not inline. The test runs `spine_check.sh`, as the AC asks.
  - (3) Boot story 007's runner test was not extended. The new test file named under Files carries the cases.

### Lead rulings (2026-12-13, after the build)

1. The tighter mouse-mode ban (everywhere but `engine_input_host.gd`) is accepted: only the engine host may write the mouse mode.
2. The checks in `tools/ci/input_check.sh`, called from `spine_check.sh`, match the sound ban checks: accepted.
