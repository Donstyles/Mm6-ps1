# Story 018: One scripted fight gives the same hits and harm at 30, 60 and 144 steps a second

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 27: with supplied rolls and positions given by world time, the result of a fight does not depend on the step rate. This is the epic's guard against the engine's HIGH knowledge risk (EPIC Risks).

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 27; AC-43)
**Requirement**: `TR-hits-022`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0004: the same phases every frame, the world step read once. ADR-0005 Decision 7: supplied chance. ADR-0010 Decision 10: a shot's step is one ray and one `bodies_along` per frame. ADR-0018 Decision 5: draw order per hit is fixed (hero pick, quality, harm), so supplied rolls reproduce a fight.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `ManualClockSource` at 1/30, 1/60 and 1/144 s.

**Control Manifest Rules (Test Rules)**:
- Tests are deterministic: no machine time, no unseeded chance. (ADR-0004 D10; ADR-0005 D7)

---

## Acceptance Criteria

*From Hits AC-43 (rule 27):*

- [ ] **GIVEN** one scripted fight with supplied rolls and scripted movement (positions given by time on the world clock, not by step), **WHEN** it is run with the world clock stepping 30, 60 and 144 times a second, **THEN** the three lists of hits and harm are identical.

---

## Implementation Notes

- The fight mixes reaches, a burst, shots and a stagger, so every timed rule is exercised. Strikes are issued at world times that fall on a step at all three rates, or the script states which step each lands in.
- Compare `HitAccount` lists field by field, not their text.

---

## Out of Scope

- Story 034: the cost of the busiest frame.

---

## Files

- `tests/integration/hits/hits_step_rate_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_step_rate_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-010-chance-and-the-account-of-a-blow.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`
- Unlocks: none
