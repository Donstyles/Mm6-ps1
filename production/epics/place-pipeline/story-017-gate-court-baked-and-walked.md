# Story 017: `gate_court`, a small real place, is baked, loaded through World structure's path and walked from its arrival, through its gate and up its stair, with a creature's path across a cell border

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

**The first playable milestone.** A real, kept place: a walled court about 40 by 30 m on rolling ground that straddles a cell border (x = 64 m), an arch gate with a mover part (`gate_court/gate/main`), a 14-step stair to a rampart walkway with a parapet, an arrival `gate_court/arrival/road`, an open-air room and a gate passage room, one lit window baked into the light. It uses only the builder's calls so far; later kits grow it. The place's working name and role (the first threshold of the sanctuary road) are the level designer's to change before saves exist.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0008: Scene management and area loading; ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0008: A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0008 2026-12-13; ADR-0010 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** `assets/places/gate_court/layout.tscn`, `ids.txt` and `tools/places/gate_court/place.gd`, **WHEN** `bake_place` runs, **THEN** it exits 0 with no warning not listed in the story's notes, and the manifest holds 2 cells, chunks, 4 nav meshes per cell, a probe per cell, 1 part, 2 rooms, 1 opening and the arrival.
- [ ] **GIVEN** the baked place and World structure's harness (`PlaceCatalog`, `ThreadedPlaceFiles` or `MemoryPlaceFiles`, `LoadPlaceTask`), **WHEN** it loads, **THEN** every cell is `QUERYABLE`, every probe passes, navigation is ready for all four classes and `place_loaded` is announced.
- [ ] **GIVEN** a scripted walker from the arrival (`CylinderWalker` when built, else the harness walker over `WorldQuery` sweep and `ground_at`), **THEN** it is stopped by the shut gate, passes when the test's `PartMover` opens it, climbs the stair, reaches the walkway's end, and reads `stone` and `earth` footfalls from `GroundKinds`.
- [ ] **GIVEN** a walk off the walkway edge, **THEN** the fall height measured is the visible height within 0.05 m.
- [ ] **GIVEN** a `small`-class path from the court to the stair's foot across x = 64 m, **THEN** the nav query answers `REACHED`.
- [ ] **GIVEN** the place drawn at 960 by 540 from the arrival eye, **THEN** a frame is retained in `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/` (a run, not a parse check).

---

## Implementation Notes

- Waits on stories that do not exist yet in other epics: World structure's `PlaceRoot`, `LoadPlaceTask`, `CellStates`, `NavMaps`, `PlaceCatalog` and a files adapter (the epic has no story files; write them with `/create-stories world-structure-and-loading`, they read story 001's classes), and world-queries stories 008 to 013, 029 and `CylinderWalker` (016 owed). Until then the walk runs on this story's own harness over those queries.
- Lead ruling needed: if the loader stories are not written when this one is reached, the technical director names which epic builds the real-file loader; the default is World structure's.

---

## Out of Scope

- The owner walking it with the party view: Party movement's epic (not yet written).

---

## Files

- `assets/places/gate_court/layout.tscn, ids.txt`
- `tools/places/gate_court/place.gd`
- `tests/integration/places/gate_court_walk_test.gd`
- `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/gate_court_walk_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-016-bake-commands-button-and-preview.md`
- Unlocks: `story-018-gate-court-look-signed-off.md`, `story-019-apply-marks-and-marking-mode.md`, `story-039-long-sight-budgets-measured.md`, `story-054-puzzle-state-drives-parts.md`, `story-058-hill-town-baked-and-walked.md`

## Lead ruling (2026-12-14, from story 016)

This story, the first to bake into `assets/baked/`, also adds `assets/baked/` to `.gitignore`, `assets/baked/*/bake_mesh.res` to the export exclude filter, and a CI step that runs `tools/bake_all.gd` before the tests (or, if the bake is too slow for CI, a ruling to commit gate court's baked output as a fixture instead). It retunes `bake_limit_seconds` from gate court's measured bake time.
