# Story 015: A shot lands on the world clock at its contact distance, passes creatures it may not harm, and is spent on a wall or at its range

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 8 in a test place: a shot moves at its speed on the world clock and resolves where its padded path first meets a receiver it may harm; it passes through a creature of its own side and a dead one; a wall spends it with a whiff at that place; with nothing in the way it is spent at its range. The time to land holds at Game flow's step limit.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 8; AC-11, AC-12)
**Requirement**: `TR-hits-004`, `TR-hits-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0010 Decision 10: one `ray` and one `bodies_along` per shot per step, the first by fraction; shots run after `w4_bodies`. Decision 11: a shot's answer comes in `w4_shots`, one frame after the hit. ADR-0004: `max_world_step` is Game flow's step limit.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0010 P7: a ray starting on a surface hits at its start; one inside a closed part box hits its exit face.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `step_shots` in w4_shots. (ADR-0004 D2)

---

## Acceptance Criteria

*From Hits AC-11 and AC-12 (rule 8):*

- [ ] **GIVEN** a stand-in creature 10 m ahead, middle to middle, **WHEN** a hero looses a shot of speed 20 m/s, radius 0.1 m, drop 0 and range 30 m from the party's middle, 0.9 m above its feet, straight at the creature's middle, **THEN** it resolves on the creature 0.4775 s later on the world clock (contact at 10 - 0.35 - 0.1 = 9.55 m along its path). The same holds when every step of the world clock is at Game flow's step limit.
- [ ] **GIVEN** creature A 10 m from the party with creature B standing between them and a dead creature lying beyond B, **WHEN** A looses a shot at the party, **THEN** it resolves on the party. **GIVEN** a wall 5 m along a shot's path, **THEN** it is spent there and a whiff is announced with that place. **GIVEN** a shot of range 30 m with nothing in its path, **THEN** it is spent at 30 m.

---

## Implementation Notes

- Landing time is taken within the step by the contact fraction, so it does not depend on step size (times to within one step of the world clock).
- The last-Down shot (ADR-0018 Decision 4, `HitsRules.last_down`) is part of rule 14 and is unit-tested here alongside.

---

## Out of Scope

- Story 027: the place carried by "strike resolved". Story 017: Stopped.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`
- `tests/integration/hits/hits_shots_in_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_shots_in_place_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-027-where-falls-are-charged-and-what-is-told.md`, `production/epics/hits/story-032-a-poison-tick-comes-before-a-shot.md`, `production/epics/hits/story-034-one-busy-frame-is-bounded.md`
