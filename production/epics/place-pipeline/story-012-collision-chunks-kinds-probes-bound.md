# Story 012: Collision is written in chunks of at most 2,500 triangles, both faces collide, each face has its ground kind, and each cell carries a probe that proves it

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 14, except deep water (story 027) and parts (story 014). Chunks halve at the median of the triangles' middles; `backface_collision` on; ground kinds ordered per chunk with a face-end table (the list is `world_ground_kinds.json`, world-queries story 013); `face_light` 12 bytes a face; a probe per cell; the outer bound check. The bake's own rays run under Jolt (story 007).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** `collision_chunk_max` 100 and a cell of 1,000 collision triangles, **THEN** chunks hold at most 100 and each triangle once; a fixture chunk over the cap fails the bake.
- [ ] **GIVEN** every shape written, loaded back, **THEN** `backface_collision` is on; a ray and a 0.4 by 1.8 m cylinder cast from behind a floor, a one-face wall and a deck with no underside are stopped with the normal toward the caster.
- [ ] **GIVEN** the face-index setting on, **THEN** a ray at each kind's floor gives that kind through the face table; an unknown kind fails the bake; every `face_light` corner equals its picture vertex.
- [ ] **GIVEN** a cell with collision, **THEN** its probe hits its own body within 0.01 m, fails with the body left out, and passes with a part moved across its path; a cell with collision and no candidate triangle fails.
- [ ] **GIVEN** walkable ground within 1 m of the outermost square's edge with no collision rising 2 m outward, **THEN** the bake fails naming it.

---

## Implementation Notes

- `creatures_awake_max` and the leash warning are story 015's placement checks.

---

## Out of Scope

- Deep water walls (027); navigation (013).

---

## Files

- `tools/place/bake/collision_bake.gd, probes.gd`
- `tests/integration/places/place_collision_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_collision_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Unlocks: `story-013-navigation-per-size-class.md`, `story-014-parts-moving-and-baked.md`, `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-024-terrain-mesh-cliffs-ground-kinds.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-045-bridges-on-piers-and-rope-bridges.md`
