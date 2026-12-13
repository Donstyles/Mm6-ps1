# Story 028: Vibration is passed on only to a pad that can, with the option on, at the option's strength, and stops on time

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3 (its causes are the fight's)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Other systems ask for vibration with numbers only; Input passes it on, gated by the active device, the pad's ability and the player's on/off and strength (rule 20).

**GDD**: `design/gdd/input-and-bindings.md` (rule 20; AC-23)
**Requirement**: `TR-input-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `VibrationRequests.vibrate(strength 0 to 1, length in seconds on the interface clock)` starts the motors inside the call at `strength * vibration_strength`; dropped with keys active, no motor or the option off; stopped in the first frame past its length; never queued for later (Decision 8).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Joypad vibration calls through SDL3; real pads by hand (Validation 27).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `Input` calls only in `EngineInputHost`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 8 and Input AC-23:*

- [ ] **GIVEN** `FakeInputHost` with a pad, **WHEN** vibration is asked with keyboard and mouse active, with a pad that reports no motor, or with `vibration_enabled` off, **THEN** nothing is sent then or later when the device or option changes; **WHEN** asked with the pad active and the option on at strength 0.5 for 0.2 s, **THEN** the host records a start inside the call at `strength * 0.5` and a stop in the first frame past 0.2 s of interface time.

---

## Implementation Notes

- `src/input/vibration_requests.gd` (`@abstract`), the adapter `InputSystem.vibration()`. Manual record of Validation 27: `production/qa/evidence/input-vibration-evidence.md`.

---

## Out of Scope

- The causes (Combat presentation rule 33): their epic.

---

## Files

- `src/input/vibration_requests.gd`, `src/input/input_system.gd`
- `tests/unit/input/input_vibration_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_vibration_test.gd`, must exist and pass; Validation 27's manual record.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-015-active-device-switches-by-formula-7.md`, `production/epics/input/story-006-saved-binding-rows-are-applied.md`
- Unlocks: None
