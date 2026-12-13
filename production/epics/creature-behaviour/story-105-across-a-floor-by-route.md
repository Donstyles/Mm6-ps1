# Story 105: Across a floor, footsteps never reach a creature, a loud event and a cry reach it only by an open route within range of path, and an archer with reach ranks with route candidates

> **Epic**: Creature behaviour
> **Status**: Ready (GDD amendment owed: rules 6, 7, 11 and formula 1)
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The game-designer's reading of ADR-0020 (2026-12-14): senses measured flat were written for one floor. A creature is **across a floor** from the party when the line of rule 6 between them is cut and their feet differ in height by more than `floor_gap` (2.5 m). Across a floor, footsteps never reach it; a loud event (a hero's act released, a landing from more than `loud_landing`) reaches it only when its class's route graph, open edges only, joins its piece to the party's within `hear_range` of path, at noise 1 and without `hear_blocked`. A cry reaches a pack member across a floor only when its route to the crier's piece is within `cry_range` of path: one search bounded by `cry_range`, at most once per crier per `cry_rest`. Sound follows the way, not the stone; a creature that hears across a floor comes by route only (rule 23).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-004 (senses)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 6 ("Across a floor", archers ranked with route candidates) and Decision 7 (a cry across a floor)
**ADR Decision Summary**: ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`. ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD). Before `/story-readiness`, the game-designer's amendment of rules 6, 7, 11 and formula 1 should be in the GDD.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: no chance; ties fall by nearness, then placement number. (ADR-0010, creature-behaviour rule 4)

---

## Acceptance Criteria

- [ ] **GIVEN** a creature 10 m below the party with no route, **THEN** it hears neither footsteps nor a loud event (ADR-0020 Validation 8a).
- [ ] **GIVEN** a stair route of 30 m between them, **THEN** it hears a loud event at noise 1 (no `hear_blocked`) and never footsteps; at 45 m of path (past `hear_range` 40 m) it hears nothing.
- [ ] **GIVEN** feet 2.4 m apart with the line cut, **THEN** the creature is not across a floor and the GDD's flat rules apply; at 2.6 m it is.
- [ ] **GIVEN** a cry across a floor, **THEN** a pack member wakes only with a route to the crier's piece within `cry_range` of path; with none it stays in its tier and fills no slot; a crier searches at most once per `cry_rest`.
- [ ] **GIVEN** an archer on a wall with sight of the party and an act whose reach covers it, **THEN** it ranks with route candidates and takes an Active slot ahead of a ground creature with a longer route (Validation 8a).

---

## Implementation Notes

- The across-a-floor test reuses the Dijkstra the step already ran (`hear_range` is under `route_reach_max`); only the cry search is new work.

---

## Out of Scope

- Sound playback: ADR-0012, never culled by the table.

---

## Files

- `src/gameplay/creatures/activity_rules.gd (across-a-floor test)`
- `src/gameplay/creatures/creature_activity.gd (cry search)`
- `tests/unit/creatures/creature_activity_floor_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_floor_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md`
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-106-work-counts-on-a-two-floor-place.md`
