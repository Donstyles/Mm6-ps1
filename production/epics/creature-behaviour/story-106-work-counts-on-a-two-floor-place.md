# Story 106: On a two-floor place with 200 placements, thinks, registry bodies, path requests and the roster's read stay within the Active and Still caps

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`) and the place harness
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Validation 9: the proof, in the place harness, that a layered place's crowd costs only its tiers. ADR-0020 Validation 12 (S2-layers in the benchmark) is the measuring epic's; this story records the activity step's own time on the container as information (Verification Required 5).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5, 6 and 8 (the counts)
**ADR Decision Summary**: ADR-0020 Decision 8: counts block (ADR-0013 Decision 3): `creatures_active_max` 24, `creatures_active_ceiling` 32, `creatures_still_max` 24, `creatures_placed_max` 256, `place_pieces_max` 4,096, `far_forms_max` 16, 20,000 triangles a far form, 100,000 primitives and 32 draw calls in the far picture, `view_far` 300 to 4,000 m, `place_collision_triangles_max` 1,000,000, `place_textures_max` 192 MiB; times proposed: the activity step 0.1 ms mean, 0.4 ms in a recompute frame; `PieceCuller` 0.02 ms, 0.3 ms on a piece change.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD).

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** a two-floor place with 200 placements and the party on the upper floor, **THEN** thinks a frame are at most `ceil(active x step / think_interval) + 1` with `active` at most 24, and `MoverRegistry` bodies at most 48.
- [ ] **GIVEN** the same run, **THEN** every path request comes from an Active creature, and the roster's read casts at most 48 rays.
- [ ] **GIVEN** 256 placements, **THEN** the activity step's mean time and its recompute frame's time are recorded against 0.1 and 0.4 ms (proposed, advisory).

---

## Implementation Notes

- Runs on `FakeRouteGates` and a baked two-floor fixture place.

---

## Out of Scope

- The benchmark's S2-layers: the measuring-and-budgets epic.

---

## Files

- `tests/integration/creatures/creature_activity_counts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/creatures/creature_activity_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/creature-behaviour/story-103-waking-by-gate-and-drop.md`
- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md`
- Depends on: `production/epics/creature-behaviour/story-105-across-a-floor-by-route.md`
- Depends on: `production/epics/place-pipeline/story-073-bake-checks-adr-0020-counts.md`
- Unlocks: none
