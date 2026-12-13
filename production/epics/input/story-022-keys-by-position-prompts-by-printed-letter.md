# Story 022: Default keys are bound by physical position, and prompts show the letter the player's layout prints

> **Epic**: Input and bindings
> **Status**: In Progress
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

On an AZERTY keyboard the keys where W, A, S, D sit on QWERTY must still walk, and the prompts must say Z, Q, S, D (rule 14). Bindings store physical keys; the printed letter is asked of the engine through `InputHost`.

**GDD**: `design/gdd/input-and-bindings.md` (rule 14; AC-17)
**Requirement**: `TR-input-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Keys are `InputCode.key(physical, location)`; `InputActions.printed_key(code)` asks `InputHost` for the layout's letter; `types_character(code)` tells a typing key (Decision 4).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready. Input AC-17 itself "waits on the first open question" of the GDD; this story proves the mechanism with `FakeInputHost`, and the real layouts are Validation 22's manual check.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Physical-to-printed key mapping through `DisplayServer` in `EngineInputHost` only; behaviour per OS unmeasured (Validation 22, by hand).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `Input` and `DisplayServer` input calls only in `EngineInputHost`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From Input AC-17's mechanism and ADR-0009 Validation 22 (by hand):*

- [ ] **GIVEN** `FakeInputHost` set to an AZERTY mapping, **WHEN** physical W, A, S, D (QWERTY positions) are pressed in Exploring and their prompts' letters are asked, **THEN** the party's `move` points forward, left, back and right, and `printed_key` gives Z, Q, S and D; with a QWERTY mapping it gives W, A, S and D; and on real machines QWERTZ and AZERTY on Windows, Linux and macOS are recorded by hand in `production/qa/evidence/input-layouts-evidence.md`.

---

## Implementation Notes

- The GDD's open question on layouts may change which letters are expected; the test's expectation follows the GDD as written today.

---

## Out of Scope

- Drawing the prompt: interface-kit epic (Input AC-40).

---

## Files

- `src/input/input_system.gd`, `src/input/engine_input_host.gd`, `tests/support/fakes/fake_input_host.gd`
- `tests/unit/input/input_printed_keys_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_printed_keys_test.gd`, must exist and pass; Validation 22's manual record.

**Status**: [ ] `tests/unit/input/input_printed_keys_test.gd` written and passing (6); manual record open

---

## Dependencies

- Depends on: `production/epics/input/story-013-move-is-never-longer-than-one.md`
- Unlocks: None

## Completion Notes

- Seen failing: none at first sight (`InputSystem.printed_key` already asked the host). Broke on purpose: `printed_key` returning the physical key failed `line 27: prompt 0 expected 90, got 87`, `line 43: expected 89, got 90`, `line 54: expected 90, got 87`; restored.
- `FakeInputHost` gained `layout`, `use_azerty()` and `use_qwertz()`. `EngineInputHost` unchanged (it already asks `DisplayServer`, headless returns the argument). `types_character` is on the host but no `InputSystem` call yet; text entry is story 026.
- Tests: `tests/unit/input/input_printed_keys_test.gd`, 6 pass. The AC's fake-host clause is met.
- Open: real QWERTZ and AZERTY on Windows, Linux, macOS recorded in `production/qa/evidence/input-layouts-evidence.md` (Validation 22). Left In Progress for it.

### Lead rulings (2026-12-13, stories 019 to 022)

1. **Story 005's integration expectation changed to `use:0` and `use:2`:** accepted, per ADR-0009 Decision 7 (key and mouse events dropped while out).
2. **CANCELLED for `move`'s keys:** testing held button actions plus `move` reading (0, 0) meets the clause.
3. **Stick directions bound as buttons wait like buttons after focus loss:** stands.
4. **`input_arrived_after_loss`:** Game flow's rule 17 (frame-loop stories 036 and 037) depends on it and nothing emits it. Owed to input story 021 as its follow-up, test first: Input emits it once on the first input from any device after a controller loss. Until then a lost controller's pause never lifts on its own in the real game.
5. **Pad-loss allocation:** story 029 checks it.
- Stories 020 to 022 stay In Progress for their manual records (real machines and pads).
