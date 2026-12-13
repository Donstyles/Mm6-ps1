# Story 024: When the party presses through a creature, a hero's strike hits it whichever way the party faces

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 7 with Party movement and camera's rule 14: bodies that overlap (the party pressing through a creature) have a gap below zero, and formula 1 treats an overlapping body as touched whatever the angle.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 7; formula 1; AC-08)
**Requirement**: `TR-hits-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 8: `clip_move` with `shove_factor` and `ignore` lets the party press through; reach is formula 1 on registry cylinders.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 013.

**Control Manifest Rules (Core, world queries)**:
- Required: one `CylinderWalker`. (ADR-0010)

---

## Acceptance Criteria

*From Hits AC-08 (rule 7 and Party movement and camera's rule 14):*

- [ ] **GIVEN** the party pressing through a stand-in creature so that their middles are 0.3 m apart, and the party facing directly away from it, **WHEN** a hero strikes, **THEN** the creature is hit.

---

## Implementation Notes

- If `reach_touches` (story 003) does not already pass an overlapping body, add the case there with its own unit test first.

---

## Out of Scope

- How pressing through moves the party (Movement's).

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/integration/hits/hits_pressing_through_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_pressing_through_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`, `production/epics/hits/story-023-pushes-reach-the-party.md`
- Other epics: party-movement-and-view (no stories yet): pressing through.
- Unlocks: none
