# Story 102: `CreatureActivity` runs first in `w2_creatures`, recomputes on its interval and when the party changes piece, and holds every creature in exactly one tier of the ring, the path queue and the registry

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The activity step. A recompute runs one reversed Dijkstra a class with a living creature, from the party's piece over open edges, stopping at `route_reach_max` (tens of pieces, not the place); lists candidates by a piece-to-creatures index in the reached pieces and the pieces of the party's row; ranks and cuts by `ActivityRules`; and applies the tiers. A creature promoted from Dormant gets its body in the `MoverRegistry` at its kept place and joins the think ring just behind the cursor (ADR-0010 Decision 13); one demoted leaves the ring, is forgotten by the path queue (`PathQueue.forget`) and, when Dormant, leaves the registry. Play reads `PieceTable` from the party's own piece, never `PieceCuller`.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-020, TR-behaviour-017 (leaving an area stops thinking), TR-behaviour-002 (thinks spread over frames)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5 (the three tiers) and 6 (the activity step); ADR-0010 (amended 2026-12-14: the ring, the path queue)
**ADR Decision Summary**: ADR-0020 Decision 5: every placed creature is in exactly one tier: Active (everything; at most `creatures_active_max` 24 chosen, up to `creatures_active_ceiling` 32 by harm or a cry), Still (a registry body and a posed figure, no time, think, move, probe or path; at most `creatures_still_max` 24), Dormant (nothing; record kept). Only a quiet creature (Unaware, hand Free, on the ground, not in the path queue, no running-clock mark) may leave Active. ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD).

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Forbidden: game rules reading `PieceCuller`; play reads `PieceTable` through `CreatureActivity`. Sound is never culled by the table. (ADR-0020 Guidelines)
- Required: `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after their first use; rows are copied into packed arrays made once. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture of two stacked pieces 10 m apart with no edge between them and no sight, the party in the upper one, **THEN** a creature in the lower piece is Dormant; with a grating (sight) it is Still; with an edge of 40 m it is Active (ADR-0020 Validation 4, `tests/unit/creatures/creature_activity_test.gd`).
- [ ] **GIVEN** a frame, **THEN** `step_activity` runs before `PathQueue.serve` and every think, recomputes every `activity_interval` (0.25 s) of world time and at once in a frame after the party's piece changed, and otherwise does no recompute.
- [ ] **GIVEN** a promotion from Dormant, **THEN** the creature's body is in the `MoverRegistry` at its kept place and it joins the ring just behind the cursor; **GIVEN** a demotion, **THEN** it leaves the ring, `PathQueue.forget` is called for it, and a Dormant creature's body leaves the registry.
- [ ] **GIVEN** Still and Dormant creatures over 600 frames, **THEN** none counts time, thinks, moves, probes or asks for a path (counters at 0); **AND** a creature taken Dormant and back has a record (place, facing, mind, meter, hand, health) equal to the one it left with.
- [ ] **GIVEN** an Active creature walking into another piece, **THEN** the piece index moves it in that frame; **AND** the Dijkstra visits no piece past `route_reach_max`.
- [ ] **GIVEN** the step after its first use, **THEN** it allocates nothing per frame; `tier_of` answers for every placed creature.

---

## Implementation Notes

- Conditions steps only creatures that carry marks: an ask of the Conditions epic's stories, named there.
- Which figure is drawn is Figures' (ADR-0014's ask), from `tier_of` and `is_drawn`.

---

## Out of Scope

- Waking: stories 103 and 104. Across a floor: story 105.

---

## Files

- `src/gameplay/creatures/creature_activity.gd`
- `tests/unit/creatures/creature_activity_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-101-activity-rules.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Depends on: `production/epics/place-pipeline/story-069-route-graph-per-size-class.md`
- Depends on: world-queries-and-navigation's `MoverRegistry` and `PathQueue` stories
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-103-waking-by-gate-and-drop.md`, `story-104-waking-by-harm-and-cry.md`, `story-105-across-a-floor-by-route.md`, `story-106-work-counts-on-a-two-floor-place.md`
