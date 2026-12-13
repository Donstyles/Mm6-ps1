# Story 033: Moving, turning and attacking at once all count in the same frame

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3 (Hero actions with Movement)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A pad player strafes, turns and pulls the trigger together; no one input may block another, and nothing is delayed (rule 16).

**GDD**: `design/gdd/input-and-bindings.md` (AC-38)
**Requirement**: `TR-input-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Read every drawn frame; every event delivered in that frame's F2 with no delay; held `move` and `look` read at once (ADR-0009 Decisions 3, 6).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Stepped, `FakeInputHost` pad.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `read_input` first in f2_input. (ADR-0009 D3)

---

## Acceptance Criteria

*From Input AC-38:*

- [ ] **GIVEN** defaults, Exploring, the real Movement and Hero actions in a stepped loop, **WHEN** the left stick is held forward, the right stick turns and the right trigger is pulled, **THEN** `attack` fires and the party is still moving and turning in that frame and the next.

---

## Implementation Notes

- Input AC-39 (a press for a hero who is not ready) is Hero actions' AC-15 from the same test; it is left to the hero-actions epic.

---

## Out of Scope

- Input AC-39: hero-actions epic.

---

## Files

- `tests/integration/input/input_move_turn_attack_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_move_turn_attack_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-013-move-is-never-longer-than-one.md`, `production/epics/input/story-014-look-rate-and-distance-kept-apart.md`; Movement (party-movement-and-view epic) and Hero actions (hero-actions epic)
- Unlocks: None
