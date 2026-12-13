# Story 103: A door, gate or lift that opens a route wakes the creatures behind it before their first think, and a party dropping into a pit wakes the pit as its feet pass in

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Decision 7. The parts' owner raises `RouteGates.serial()` in the step a gated part's way opens or closes; the parts move in `w4_bodies`, so a door opened in frame n wakes the creatures behind it in frame n + 1's `w2_creatures`, before their first think. A fall, a lift or a stair that takes the party into another piece recomputes in that frame; the party falls for at least a few frames, so a pit's creatures wake before it lands.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 7 (a route opens; the party drops or climbs)
**ADR Decision Summary**: ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD).

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the fixture's 40 m edge gated by a part and `FakeRouteGates` closed, **THEN** the lower creature is Dormant; **WHEN** the gate opens in frame n, **THEN** in frame n + 1 it is Active, joined behind the cursor, Unaware at home (ADR-0020 Validation 5).
- [ ] **GIVEN** the gate closing again with the creature quiet, **THEN** it moves down only after `demote_delay`; not quiet, it keeps its tier.
- [ ] **GIVEN** no gate change, **THEN** the step compares `serial()` once and never asks `is_open` per creature.
- [ ] **GIVEN** the party falling into a pit whose piece holds Dormant creatures, **THEN** they are ranked in the frame its feet pass into the pit's piece and are Active before it lands.

---

## Implementation Notes

- `FakeRouteGates` is place pipeline story 069's; the real adapter is system 14's.

---

## Out of Scope

- Waking by harm and cries: story 104.

---

## Files

- `src/gameplay/creatures/creature_activity.gd (gate and piece triggers)`
- `tests/unit/creatures/creature_activity_wake_route_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_wake_route_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/place-pipeline/story-069-route-graph-per-size-class.md`
- Unlocks: `story-106-work-counts-on-a-two-floor-place.md`
