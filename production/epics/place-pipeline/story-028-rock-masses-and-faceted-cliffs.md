# Story 028: Rock is built as large chunky faceted masses and cliff faces, seeded, flat-shaded, with a walkable ledge where a trail runs

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

From the owner's references (a rocky trail among big faceted rocks): `rock_mass(name, size, facets)` makes a cluster of planar facets 1 to 12 m, `cliff_face(line, height)` a stack of broken facets; normals are smoothed only across edges under 52 degrees (art bible), so facets read. Budgets in the data: 400 triangles a rock, 1,200 per 10 m of cliff (proposed).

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

- [ ] **GIVEN** a seed, **THEN** the rock is bit-identical on rebuild and differs under another; every facet is planar within 1e-3.
- [ ] **GIVEN** a rock mass, **THEN** it has at least 8 facets whose edges turn more than 20 degrees, and its triangle count is within the budget or the bake fails naming it.
- [ ] **GIVEN** a trail line along a cliff, **THEN** a ledge at least 1.0 m wide with risers under 0.4 m is made and the `small` path runs along it; the facets collide on both faces.

---

## Implementation Notes

- Rock kind `rock` for footfalls and nothing else here.

---

## Out of Scope

- The photo-style texture (029).

---

## Files

- `tools/place/terrain/rock.gd`
- `tests/unit/places/terrain_rock_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_rock_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-063-look-terrain-rock-ground-water.md`
