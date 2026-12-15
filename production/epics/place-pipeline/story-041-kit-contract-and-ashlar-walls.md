# Story 041: Every kit piece is built through one contract with a triangle budget, and ashlar walls have irregular seeded courses and blocks

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

The architecture kit's base. `PlaceKitPiece.build(builder, frame, params, detail, name)` where `detail` is NEAR or FAR (story 038), seeded by `seed_for(name)`; budgets per piece in `place_kit_budgets.json` (proposed; counts block): wall 40 triangles per square metre of face, arch 600, column 200, stair step 12, tower 6,000, keep 15,000, rampart 800 per 10 m, small house 1,200, medium 2,500, large 4,500, bridge span 3,000. Walls are the art bible's one masonry: coursed rubble with larger dressed stones at corners and openings; they lean, bulge and break along their tops.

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

- [x] **GIVEN** a piece over its budget, **THEN** the bake fails naming the piece and its count.
- [x] **GIVEN** a 12 m wall 3 m high, **THEN** course heights vary between 0.3 and 0.5 m (never constant), vertical joints in adjacent courses are offset by at least 0.15 m, and corner stones are larger than field stones.
- [x] **GIVEN** the wall, **THEN** it leans or bulges by up to 2 percent of its height, no top edge is dead straight or level, and it is bit-identical for one seed.
- [x] **GIVEN** a wall between two rooms, **THEN** it is built once from each side and collides on both faces.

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

**Status**: [x] Created: 13 tests pass in a full run of 4,112 passed, 0 failed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-036-carts-wells-crates-and-shrines.md`
- Unlocks: `story-042-arches-arcades-columns.md`, `story-043-stairs-switchbacks-terraces-retaining-walls.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-048-ruin-and-weathering-variants.md`, `story-049-corner-and-base-darkening-baked.md`

## Lead rulings (2026-12-15, at start)

1. **The dependency on story 036 is soft.** 036 only adds the line "scale-givers are never scaled", which needs no scale-giver to exist yet. This story proceeds now. When 036 lands, it adds a test that a scale-giver passed through `KitPiece` keeps its size.
2. **FAR detail waits for story 038.** `detail` is an enum with NEAR and FAR. Until 038 defines far forms, FAR builds the NEAR form, and a test pins that. Budgets apply to NEAR.
3. **Reuse, don't duplicate.** The builder already lays worn stone (`tools/place/builder/worn_stone.gd`, story 018) and does shape calls (story 003). A kit piece is built from builder calls; it never writes triangles around the builder. Wall wear (lean, bulge, broken tops) reads its spreads from a data file, never from constants in code.

## Lead rulings (2026-12-15, at close)

4. **The contract class is `PlaceKitPiece`.** `KitPiece` is already the interface kit's class (`src/ui/kit/kit_piece.gd`, ADR-0011). Its helpers share the prefix: `PlaceKitBudgets`, `PlaceKitWallKnobs`, `PlaceKitDraws`. Later kit stories read `PlaceKitPiece` wherever they say `KitPiece` for a place piece.
5. **"40 per square metre of face" counts both broad faces.** The measure is 2 × length × height, so the 12 m by 3 m wall may use 2,880 triangles. Measured over 200 seeds: 31.4 to 35.1 triangles per square metre alone, and up to 37.4 between two rooms.
6. **The builder's choices stand:**
   - every face is a `builder.quad`, behind a mortar core 0.04 m back;
   - both faces of a course share its joints, filled by a bounded depth-first search (no even-split fallback in 200 seeds);
   - field stones are 0.55 to 1.05 m long, and corner stones 1.10 to 1.50 m, running through the full thickness;
   - the bulge is greatest at the top of the wall's middle;
   - chance comes from `seed_for` through `PlaceKitDraws`;
   - the wear rows live in `tools/place/data/place_kit_wall_knobs.json`, one per growth state, with `kept` only until story 048;
   - `PlaceBuilder.add_problem` and `current_room` are new public calls.
7. **Follow-ups:**
   - Walls under 2.75 m are refused, so piers and short runs beside openings need their own form (story 042 or 043).
   - The top course's 3 cm open joints are to be looked at in story 066.
   - Joint and base darkening wait for story 049.
   - The three data-check tests (shipped data reads clean, a bad row is refused, a short wall is refused) were not seen failing; the next kit story breaks each once.
