# Story 008: Shallow water is waded at `wade_factor`, deep water's edge is a wall the party slides along, and a fall onto deep water is no landing

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when world-queries story 028 is Complete)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 13. Wading is On ground with a factor (formula 3's `wade_factor`, from a ground kind with `wade`); deep water is ground kind `deep_water` (`cannot_stand`) at the surface plus body-only edge walls on layer 3 (ADR-0010 D7), which ADR-0001's bake now writes (ADR-0001 Accepted 2026-12-14). The epic listed the bake-resting part of TR-movement-008 as Blocked on ADR-0001: that block is lifted.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 13; AC-15; AC-19 (its deep-water return, with story 011).
**Requirement**: `TR-movement-008`, `TR-movement-022` (cannot-stand kinds in the area's data)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 7, ground kinds and deep water; Decision 4, no landing on `cannot_stand`); ADR-0001: How places are made (Decision 14, edge walls and kinds baked)
**ADR Decision Summary**: `GroundKind` rows (`id`, `footfall`, `wade`, `cannot_stand`) in `assets/data/world/world_ground_kinds.json`; edge walls on layer 3 from the bed to 2 m above the surface, lowered under a bridge deck; bodies move with `MASK_BODY`; rays use `MASK_WORLD` and pass over; on a part the body uses `MASK_WORLD`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `enable_ray_cast_face_index` on (P8); the face index gives the kind.

**Control Manifest Rules (Core, World queries)**:
- Required: masks `MASK_WORLD` for every ray, `MASK_BODY` for every body move. (ADR-0010 D1)
- Required: real-place stories and bake data are unblocked, ADR-0001 Accepted 2026-12-14. (ADR-0010)

---

## Acceptance Criteria

- [ ] **GIVEN** a pool 0.5 m deep of a `wade` kind, **THEN** the party walks through it at 3.0 m/s; **GIVEN** a pool 0.6 m deep (deep water with its edge wall), **THEN** the party is stopped at its edge and slides along it, walking or pushed at 8 m/s. (AC-15)
- [ ] **GIVEN** a fall from 3 m onto deep water, **THEN** no `landed` is announced and `returned(cannot_stand)` is, on the first step the feet are below the surface; **GIVEN** a deck 0.5 m above deep water spanning the edge line, **THEN** the party walks across it with no block. (AC-19 deep-water part; ADR-0010 Validation 8)
- [ ] **GIVEN** the party standing on ground of a kind marked `cannot_stand` that is not water, **THEN** it is returned with `cannot_stand` on that step. (AC-19; TR-movement-022)

---

## Implementation Notes

- The return itself (to safe ground) is story 011's; this story may land first with the return asserted as the walker's `CANNOT_STAND` event, and story 011 then adds the place.
- Shots and sight passing over the water are Hits' and Creature behaviour's tests (`MASK_WORLD`); not repeated here.

---

## Files

- `tests/integration/movement/movement_water_test.gd`
- `assets/data/world/world_ground_kinds.json` (read only; a test fixture adds its own kinds through `MemoryDataSource`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: wading in at `wade_depth` 0.3 and 0.5; a pushed body against the edge; a body on a moving part crossing the edge line (not blocked; with story 010).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_water_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`
- Other epics: world-queries-and-navigation story 028 (deep water; owed, its ADR-0001 block lifted 2026-12-14); `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md` (the baked edge walls, for the baked-place walk in story 016 only).
- Unlocks: story 011.
