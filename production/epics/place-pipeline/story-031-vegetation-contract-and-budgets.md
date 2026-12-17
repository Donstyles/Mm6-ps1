# Story 031: A plant is a seeded, parameterised spec built as meshes and cutout cards, and plants over their card or overdraw budget fail the bake

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-17

## Context

Common to every plant story. `PlantSpec` (kind, name, parameters), each plant seeded by `seed_for(name)`; cards use `spatial_env_cutout` with a threshold, never blended; cards are not `MultiMesh` (ADR-0001) and carry the room's haze in their vertices. Budgets (data, proposed; counts block): cards per plant, cards per cell, and **overdraw**, estimated at bake by casting 64 by 36 rays from each eye of the place's benchmark route and counting card crossings per ray, at most 6 deep.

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

- [x] **GIVEN** a fixture of 8 cards stacked on one line of sight, **THEN** the estimator reports depth 8 on those rays and fails the place over 6.
- [x] **GIVEN** a plant with more cards than its budget, or a cell over `cards_per_cell_max`, **THEN** the bake fails naming the plant or cell.
- [x] **GIVEN** a plant built twice with one name and place seed, **THEN** bit-identical; a different name differs.
- [x] **GIVEN** a card, **THEN** its shader is cutout with a threshold, never `blend`.

---

## Implementation Notes

- Lead ruling needed: card, triangle and overdraw budgets are proposed numbers (ADR-0013 sets only 300,000 primitives and 1,000 draw calls for a view); they are tuned from the first real place.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/plant_spec.gd, overdraw.gd`
- `assets/data/world/place_kit_budgets.json`
- `tests/unit/places/plant_contract_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/plant_contract_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/places/plant_contract_test.gd` (18 tests).

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-032-broadleaf-and-birch-trees.md`, `story-033-conifers-and-bare-trees.md`, `story-034-bushes-grass-reeds-flowers-lily-pads.md`, `story-035-fences-and-headstones.md`, `story-039-long-sight-budgets-measured.md`

## Lead rulings (2026-12-15, at start)

1. **`PlacePlantSpec`** (`tools/place/kit/plant_spec.gd`): `kind`, `name`, `params`. A plant builder is called as `plant(builder, frame, spec)`, opens `builder.plant(name)` ... `builder.end_plant()` so the builder knows which triangles and cards belong to which plant, and draws chance only from `seed_for(name)`. Stories 032 to 034 fill in the kinds; this story ships one plain test kind (a stem mesh and a few cards) to prove the contract.
2. **Cards are cutout.** A plant's cards go through `builder.card` with a cutout shader (`spatial_env_cutout`, a threshold); a card on any blend shader inside a plant is a builder problem naming the plant. Never `MultiMesh`.
3. **Budgets, proposed and in data** (`tools/place/data/place_kit_budgets.json`, beside the other kit budgets; the story's `assets/data/world/` path is superseded by where the file already lives): `cards_per_plant_max` by kind (test kind 24), `cards_per_cell_max` 2,000, `overdraw_depth_max` 6. Counts block; they are tuned from the first real place.
4. **Overdraw** (`tools/place/kit/overdraw.gd`, `PlaceOverdraw`): pure. From each eye (position and facing; the place's benchmark route if it has one, else the place's `start` and placement marks at 1.6 m) it casts 64 by 36 rays over the game's field of view (read from the render or camera data, never typed), counts card quads crossed per ray before the first solid hit, and reports the deepest ray per eye. Over `overdraw_depth_max` fails naming the eye, the ray and the depth. Solid hits come from a callable (the cells' collision in the bake; a stub in tests).
5. **Bake steps:** `plants` (cards per plant and per cell) after `build`'s checks, and `overdraw` once collision exists; both log "none" for a place without plants, so today's places change by a report line only.
6. **Bit-identical:** a plant built twice with one name and place seed gives the same vertices, bytes compared; another name differs.

## Lead rulings (2026-12-17, at close)

7. **A test never judges wall-clock bake time.** On 2026-12-17 the machine ran about 40 percent slower: `gate_court` baked in 54 s on the commit before this story (37 s two days earlier), and `gate_court_walk_test` failed on the cold-bake watch warning with and without this story's code (baseline run on a clean copy of 04500bf). That test now lists the watch-line warning; the report still prints it and story 089's unit test still proves it is written. `tests/run.sh`'s hang guard goes from 900 s to 1800 s for the same reason (4386 tests now).
8. **`builder.plant(name, kind)`** takes the kind too, so the bake finds the plant's budget; `PlacePlantSpec.plant(builder, frame, spec)` dispatches on kind, and only `test` exists until stories 032 to 034.
9. **Cards per cell and overdraw count every card**, a plant's or not. Steps: `plants` right after `build`, `overdraw` right after `placement_checks`.
10. **Eyes:** benchmark route points lifted by `eye_height` (1.6, in the budgets file), each facing the next; with no route, the `start` anchor and every placement mark. Field of view is Movement's own `movement.view_fov` default (60 degrees), as the picture's height; `overdraw_rays` [64, 36] is in the budgets file.
11. **Follow-ups:** the overdraw step's real path (physics rays against the bake's collision) first runs when a place has a card, so story 032 adds a card to a test-only fixture and bakes it; "cards carry the room's haze in their vertices" is untested here; `gate_court`'s bake time (37 s on a normal day, watch line 48 s) is worth a look before more is added to it.
