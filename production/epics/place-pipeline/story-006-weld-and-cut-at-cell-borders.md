# Story 006: Corners from separate calls weld to one vertex, T-junctions split, and every triangle across a cell border is cut once, the same on both sides

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 6 steps 2 and 3: one vertex table, a tolerance relative to the largest coordinate (the larger of 1e-5 m and 4 float32 steps), edges split once per edge with the new vertex taken from the ends in table order, squares half-open on x and z.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** two corners 3e-5 m apart at x = 1000 m, **WHEN** welded, **THEN** they are one vertex; a vertex that close to another triangle's edge splits that edge and the report counts it.
- [ ] **GIVEN** one 100 m triangle across four squares, **WHEN** cut, **THEN** every piece lies inside one square and no border edge has a vertex on one side that the other lacks.
- [ ] **GIVEN** a wall triangle lying in the plane x = 64 m, **THEN** it goes by its middle to one cell only.
- [ ] **GIVEN** the same triangles in a shuffled input order, **THEN** the vertex table, after sorting by position, and the cut positions are identical.

---

## Implementation Notes

- `cell_size` 64 m to start, an exact binary fraction, read from bake data (ADR-0007 form).

---

## Out of Scope

- Splits for light and haze (stories 008, 010).

---

## Files

- `tools/place/bake/weld.gd, cell_cut.gd`
- `tests/unit/places/place_weld_cut_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_weld_cut_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Unlocks: `story-007-the-bake-process.md`, `story-008-light-and-sun-share-in-vertices.md`, `story-009-rooms-openings-and-light-layers.md`, `story-012-collision-chunks-kinds-probes-bound.md`, `story-017-gate-court-baked-and-walked.md`
