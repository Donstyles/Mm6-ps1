# Story 057: A town is generated from a street graph: gates, a main street, a market at the crossing, a temple on the height, lanes, houses fronting streets and walls

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

`generate_town(seed, terrain_field, params)` returns marks and lines: 2 to 4 gates on a wall circuit, a main street linking the gates (curved by the ground), a market square where main streets cross, the temple on the highest ground within the walls (a terrace), lanes off the main street, house lots with frontage on a street (kit sizes small, medium, large), the wall with towers at gates. Layer cap: enterable houses at most `enterable_max`.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a seed, **THEN** every gate is joined by the main street, the market sits within 5 m of the street crossing and the temple on the highest point inside the wall within 3 m.
- [x] **GIVEN** the houses, **THEN** each frontage touches a street within 3 m, no two footprints are closer than 1.5 m and none overlaps a street or lane.
- [x] **GIVEN** the street graph, **THEN** the route from each gate to the market is at most 1.5 times the straight distance and no lane dead-ends beyond 25 m unless it ends in a landmark mark.
- [x] **GIVEN** the layers needed by the enterable houses by story 009's rule, **THEN** at most 18 or the generator reduces `enterable` and says so.
- [x] **GIVEN** the same seed, **THEN** identical marks.

---

## Implementation Notes

- Original layouts only: nothing here reproduces any existing game's town.

---

## Out of Scope

- None.

---

## Files

- `tools/place/generate/town.gd, street_graph.gd`
- `tests/unit/places/generate_town_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/generate_town_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/places/generate_town_test.gd` (7 tests, 40 towns over two grounds); full suite 4368 passed.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-026-zones-and-readable-boundaries.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Depends on: `production/epics/place-pipeline/story-047-roofs-and-houses-three-sizes.md`
- Depends on: `production/epics/place-pipeline/story-056-layout-generator-contract.md`
- Unlocks: `story-058-hill-town-baked-and-walked.md`

## Lead rulings (2026-12-15, at start)

1. **Pure and seeded.** `PlaceTownGenerator.generate_town(seed, terrain_field, params) -> Array[PlaceLayoutItem]` (`tools/place/generate/town.gd`) with `PlaceStreetGraph` (`street_graph.gd`) beside it. `terrain_field` is the height field of story 023 (`tools/place/terrain/height_field.gd`), read for heights only. Chance comes from seeded streams by name, as story 056's test generator draws it; no global RNG, no clock.
2. **Every figure is a knob** in a new `tools/place/data/place_town_knobs.json` with a loader that validates it: gate count 2 to 4, wall radius range, street and lane widths, market size, lot sizes for the kit's small, medium and large houses (read the house kit's knobs for footprints, never retype them), frontage reach 3 m, footprint gap 1.5 m, detour limit 1.5, dead-end limit 25 m, `enterable_max`, and the criteria's 5 m and 3 m.
3. **Order of work:** wall circuit (a closed loop round the hill fitted to the ground, not a circle) and gates on it; the temple on the highest ground inside the wall; main streets from each gate to a crossing, bent toward gentler ground; the market at the crossing; lanes off the main streets; house lots along streets and lanes, biggest first; towers at gates and along the wall.
4. **What it returns:** marks (gates, market, temple, each house lot with its size and facing, towers, a `start` at the first gate, landmarks at long lane ends) and lines (wall circuit, each street and lane), all with stable names from role and place along the street (`house_main_a_03`), never from a running count over everything, so deleting one house does not rename the rest (story 056 ruling 4).
5. **The 18-layer cap** is counted by story 009's sharing rule from the enterable houses' rooms; over the cap the generator lowers `enterable` (largest houses kept enterable first) and returns a line saying so beside the items.
6. **Tests check the criteria over at least 20 seeds on two different height fields** (a single hill, a ridge with a saddle), plus identical items for the same seed. Also add the run entry story 056 left: `tools/generate_layout.gd` (`-s`, `-- --place <name> --seed <n> --kind town`) calling the writer, only if it stays small; otherwise it comes with story 058.
7. **Original layouts only.** Nothing reproduces an existing game's or real town's plan.

## Lead rulings (2026-12-15, at close)

8. **"Highest point inside the wall" is read `temple_inset` (12 m) inside the wall line**, so the terrace fits; confirmed.
9. **House names are `house_<way>_<side><metres along>`** (`house_main_a_l17`): stable under deletion, which is what ruling 4 asks.
10. **An enterable house faces the place axis nearest its street** (story 047 refuses off-axis enterable houses); others face their street squarely.
11. **Layers** are counted with `PlaceRoomLayers.colour`, the open air one room and each doored or windowed house wall a whole-wall opening (conservative). With shipped knobs the cap never bound: 0 to 5 of 18 over 40 towns.
12. **Figures over seeds 5701 to 5720 on a hill and a saddled ridge:** gates 2 to 4; houses 18 to 81; enterable 0 to 8; worst detour 1.148 of 1.5; longest dead end without a landmark 24.0 m of 25; 73 to 230 ms a town.
13. **Follow-ups for story 058:** the run entry `tools/generate_layout.gd`; house density (some towns are sparse); a street falling back to a straight line could cross the temple terrace (no test); the frontage assert was not seen failing on its own; move `PARENT_SHARE`, `FRONT_SAMPLES` and `CURVE_PIECES_LEAST` into the knobs file; the wall is near-circular on a symmetric hill.
