# Story 011: Each cell is written as a scene of meshes only, one mesh per room and shader, with casting off, shared materials and a packing that passes the picture test

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 6 step 9 and Decision 7: `cell.scn` holds meshes only (no script, body, texture or light), materials and textures are shared files held once, `CUSTOM0` is RGBA float, grounded meshes carry normals, cell meshes cast no shadow. Packing flags are chosen by the period-rendering picture test (story 013) with `CUSTOM0` and normals in place.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a baked fixture, **WHEN** a cell scene is loaded, **THEN** it holds no script, physics body, texture or light, one mesh per room and shader, and every mesh has shadow casting off.
- [ ] **GIVEN** every surface, **THEN** it names a shader of ADR-0002's table or the bake fails; grounded meshes have normals and `CUSTOM0` as RGBA float.
- [ ] **GIVEN** two cells using one material and texture, **THEN** the files hold each once.
- [ ] **GIVEN** the packing flags, **THEN** the picture test passes with them and a flag that changes the picture, or leaves a mesh that cannot be read back, is refused; the report gives bytes per cell.

---

## Implementation Notes

- Mover-style parts are story 014; this story is cells.

---

## Out of Scope

- Warm-up (period-rendering 025).

---

## Files

- `tools/place/bake/cell_writer.gd, materials_store.gd`
- `tests/integration/places/place_cells_written_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_cells_written_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created. Not started: the story 010 builder's budget ran out (2026-12-13). Its draft test and engine probes (read-back of packed meshes on 4.7.2) are in `production/epics/place-pipeline/drafts/place_cells_written_test.gd.txt`.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Unlocks: `story-012-collision-chunks-kinds-probes-bound.md`, `story-014-parts-moving-and-baked.md`, `story-017-gate-court-baked-and-walked.md`, `story-022-drawing-follows-the-table.md`, `story-029-ground-blends-and-photo-textures.md`
