# Story 041: Every kit piece is built through one contract with a triangle budget, and ashlar walls have irregular seeded courses and blocks

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The architecture kit's base. `KitPiece.build(builder, frame, params, detail, name)` where `detail` is NEAR or FAR (story 038), seeded by `seed_for(name)`; budgets per piece in `place_kit_budgets.json` (proposed; counts block): wall 40 triangles per square metre of face, arch 600, column 200, stair step 12, tower 6,000, keep 15,000, rampart 800 per 10 m, small house 1,200, medium 2,500, large 4,500, bridge span 3,000. Walls are the art bible's one masonry: coursed rubble with larger dressed stones at corners and openings; they lean, bulge and break along their tops.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a piece over its budget, **THEN** the bake fails naming the piece and its count.
- [ ] **GIVEN** a 12 m wall 3 m high, **THEN** course heights vary between 0.3 and 0.5 m (never constant), vertical joints in adjacent courses are offset by at least 0.15 m, and corner stones are larger than field stones.
- [ ] **GIVEN** the wall, **THEN** it leans or bulges by up to 2 percent of its height, no top edge is dead straight or level, and it is bit-identical for one seed.
- [ ] **GIVEN** a wall between two rooms, **THEN** it is built once from each side and collides on both faces.

---

## Implementation Notes

- Scale-givers (story 036) are never scaled.

---

## Out of Scope

- Openings: story 042.

---

## Files

- `tools/place/kit/kit_piece.gd, ashlar_wall.gd`
- `tests/unit/places/kit_wall_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_wall_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-036-carts-wells-crates-and-shrines.md`
- Unlocks: `story-042-arches-arcades-columns.md`, `story-043-stairs-switchbacks-terraces-retaining-walls.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-048-ruin-and-weathering-variants.md`, `story-049-corner-and-base-darkening-baked.md`
