# Story 022: Geometry, creatures, lights and effects in cells not visible from the eye's cell are not drawn, and a crowd one floor down costs nothing to draw

> **Epic**: Place pipeline
> **Status**: Blocked
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Each cell's meshes are already one per room and shader, so hiding a room is a `visible` flag, not a cull mask. On the eye's cell changing, the render bridge sets the flags from the manifest's table; movers (creatures, townspeople) and effects are hidden by the cell they stand in, and lights not in a visible cell leave the pool. Default; the record may change it.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Blocked: rests on the same technical director record as story 021 (rooms, visibility, activity), and on how it places the hiding (per room mesh, mover and light visibility) beside ADR-0002's 18 room layers, which cannot name every room.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a stacked fixture with 24 creatures one floor down and the eye above, **WHEN** a frame is drawn, **THEN** the draw calls and primitives (the engine's counters) equal those of the same fixture without the crowd, and with the eye at the stairwell the crowd is drawn.
- [ ] **GIVEN** the fixture's route views, **THEN** the picture with hiding on is pixel-identical to the picture with hiding off (nothing seen is hidden).
- [ ] **GIVEN** a change of the eye's cell, **THEN** the work done is a count of flag writes bounded by the cells' meshes, allocates nothing, and is recorded for ADR-0013's frame budget.

---

## Implementation Notes

- Repeat this story's first criterion on the high burg (story 060) when it exists.

---

## Out of Scope

- Which creatures think: Creature behaviour.

---

## Files

- `src/render/room_visibility.gd`
- `tests/integration/places/place_drawing_follows_table_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_drawing_follows_table_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-021-room-visibility-table.md`
- Unlocks: none (a later epic's stories use it)
