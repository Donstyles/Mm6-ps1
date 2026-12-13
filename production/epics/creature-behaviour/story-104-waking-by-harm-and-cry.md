# Story 104: Harm makes a Still creature Hunting in the frame of the harm, a cry wakes every creature it reaches whatever its tier, and a wake past the ceiling waits its turn

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Decision 7, with the game-designer's reading: rule 10 is kept, so harm to a Still creature makes it Hunting in the frame of the harm and its `cry_delay` counts from that frame; only its entry into the ring waits for the next frame's `w2_creatures`. It enters past `creatures_active_max` up to `creatures_active_ceiling` (32) when every Active slot is held by a creature that is not quiet; else the lowest-ranked quiet Active creature is demoted to make room. `ask_wake(creature, reason)` records only (harm, a cry, a push).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-020, TR-behaviour-004 (harm and the cry as senses)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 7 (harm; a cry on its floor; a wake past the ceiling)
**ADR Decision Summary**: ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD).

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: a handler records or defers to the one `Deferrer`. (ADR-0006)

---

## Acceptance Criteria

- [ ] **GIVEN** harm to a Still creature in frame n, **THEN** its mind is Hunting in frame n, its `cry_delay` counts from frame n, and it is Active in frame n + 1's `w2_creatures` (ADR-0020 Validation 8).
- [ ] **GIVEN** 24 Active creatures all engaged (not quiet), **THEN** the harmed one makes 25 Active; **GIVEN** one of the 24 is quiet, **THEN** the lowest-ranked quiet one is demoted instead and the count stays 24.
- [ ] **GIVEN** 32 Active, **THEN** a 33rd wake waits as a request, its harm already on its record, and is served first when a slot frees.
- [ ] **GIVEN** an Active creature's cry, **THEN** every creature within `cry_range` on its floor is listed through the piece index whatever its tier, and a Dormant one there is woken on the same terms as harm.
- [ ] **GIVEN** a Dormant creature, **THEN** it has no body and nothing can strike it.

---

## Implementation Notes

- A cry across a floor is story 105's.

---

## Out of Scope

- The harm itself: the Hits epic; the cry's rule: this epic's core stories.

---

## Files

- `src/gameplay/creatures/creature_activity.gd (`ask_wake`, the ceiling)`
- `tests/unit/creatures/creature_activity_wake_harm_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_wake_harm_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: the Hits epic's harm stories (`production/epics/hits/`)
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-105-across-a-floor-by-route.md`, `story-106-work-counts-on-a-two-floor-place.md`
