# Story 008: An action with two inputs held reports one press at the first and one release at the last

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Each action has two slots per device, and keys and a pad can both be bound. An action is down while any of its inputs is down (rule 6), so a second input joining gives no second press.

**GDD**: `design/gdd/input-and-bindings.md` (rule 6; AC-06)
**Requirement**: `TR-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Buttons and axes are counted in our code per action; two slots per action per device kind (Decisions 5, 10).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None (synthetic events).

**Control Manifest Rules (Input, ADR-0009)**:
- Forbidden: `InputMap`, `Input.is_action_*`. (ADR-0009 D1)

---

## Acceptance Criteria

*From ADR-0009 Validation 3 and Input AC-06:*

- [ ] **GIVEN** an action with two inputs bound (both slots, and a key with a pad button), **WHEN** the first goes down, the second goes down, the first goes up, then the second goes up, each in its own frame, **THEN** exactly one PRESSED is reported, in the first frame, and exactly one RELEASED, in the last.

---

## Implementation Notes

- Count held inputs per action in `InputSystem`; buffers made in `_init`.

---

## Out of Scope

- Story 013: `move`'s keys and stick (compared, not counted).

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_two_slots_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_two_slots_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_two_slots_test.gd`, 3 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`
- Unlocks: None

---

## Completion Notes

- The counting was already in `InputSystem._change` from story 005, so the new test passed at once. Seen failing under a temporary mutation (`if held == 0:` changed to `if true:`, since restored): `line 65: expected [], got ["use:0"]` and `line 79: expected 0.25, got 0.5`.
- Tests read event names at once: the system reuses its ActionEvent records between frames.
