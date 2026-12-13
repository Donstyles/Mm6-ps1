# Story 024: When the party presses through a creature, a hero's strike hits it whichever way the party faces

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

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

**Status**: [x] Created and passing: `tests/integration/hits/hits_pressing_through_test.gd` (3 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`, `production/epics/hits/story-023-pushes-reach-the-party.md`
- Other epics: party-movement-and-view (no stories yet): pressing through.
- Unlocks: none

## Completion Notes (2026-12-14, Complete)

- No code changed. `HitsRules.reach_off_angle` (story 003) already gives 0 when the striker stands inside the receiver's body (`flat_distance <= receiver_radius`), and its unit test exists (`hits_reach_test.gd::test_a_striker_inside_the_receivers_body_passes_the_angle_whatever_its_facing`), so the Implementation Notes' "add the case" was not needed. A gap below zero already passes `gap <= range`.
- Test: `tests/integration/hits/hits_pressing_through_test.gd`, in `HitsTestPlace`'s open station over a real `PhysicsWorldQuery` and `MoverRegistry`. The party and a stand-in overlap with middles 0.3 m apart; Corm's default reach, facing directly away, hits it (AC-08), and so it does at each of eight facings, each with the stand-in directly behind. A control: bodies that overlap only at their edges (middles 0.7 m apart) keep the angle test, so a creature directly behind is not hit.
- The test passed on its first run, so it was proved by breaking the code: `reach_off_angle`'s overlap case narrowed to `flat_distance <= 0.0` gave `line 81: the creature is hit`, `line 82: expected 1, got 0`, and `line 92: facing N eighths: the creature is hit` for all eight facings. `hits_rules.gd` was restored from a copy and compared byte for byte.
- Lead ruling needed:
  1. **Pressing through is set, not walked.** Movement's `clip_move` with `shove_factor` is not built, so the bodies are placed overlapping in the registry, the state pressing through leaves. Movement's pressing-through story should re-run AC-08 after a real press.
  2. **"An overlapping body is touched whatever the angle"** (this story's Context) is broader than formula 1, which passes the angle only when the striker's middle is inside the receiver's body. Built as the GDD's formula; the control test pins it. If the Context's wording is meant, formula 1 changes, which is the designer's.

## Lead rulings (2026-12-14)

1. **Pressing through is set up by overlapping bodies in the registry**, since Movement's `clip_move` user is not built. Movement's pressing story re-runs AC-08 after a real press.
2. **Formula 1 governs:** a receiver is touched whatever the angle only when the striker's middle is inside its body. The story's Context ("any overlapping body") is looser than the GDD; the GDD wins, and the control test pins it.
