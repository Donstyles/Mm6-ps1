# Story 002: `NavMaps` makes one active navigation map per size class with async iterations off, keeps each cell's region per class, and frees every map at teardown

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 5: the project sets both `navigation/world/*_use_async_iterations` to false; `NavMaps` makes one map per size class at Boot with `map_create()`, `map_set_active(map, true)`, `map_set_use_async_iterations(map, false)`, and the bake's cell size and height. Probe Q measured that a map never made active never syncs (iteration id stays 0). A region added is ready when the map's `map_get_iteration_id` has moved past the id recorded at the add: the next physics tick.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-behaviour-014 and TR-behaviour-017 through `ServerNavQuery` (world queries story 031).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 5, Key Interfaces `NavMaps`, Guideline 8); ADR-0010: Collision, bodies and navigation (Decision 12, one map per size class)
**ADR Decision Summary**: ADR-0008 Decision 5: one active map per class, async off, made at Boot with the bake's `cell_size` and `cell_height`; `region_of(cell_id, class)` for a path's included regions; `set_region` by World structure only; `clear_regions()` at a free; `teardown()` frees the maps. Guideline 8: maps active, async off, `map_force_update` never. ADR-0010 Decision 12: one nav map per size class; every region stays on its class's one map.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `map_set_use_async_iterations` and the two project settings are post-cutoff (4.7.2 class reference, measured by ADR-0008's spike and probe Q). `map_force_update` is marked deprecated online and is forbidden here. Check every `NavigationServer3D` name against `docs/engine-reference/godot/modules/navigation.md` and the 4.7.2 class reference before use.

**Control Manifest Rules (Core, Places and loading)**:
- Required: navigation maps are active and async iteration is off. (ADR-0008 D5)
- Required: server calls on the main thread only. (ADR-0008 Guidelines)
- Forbidden: `NavigationServer3D.map_force_update`. (ADR-0008 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** `NavMaps` made from four `NavClass` rows with `cell_size` 0.125 and `cell_height` 0.125, **THEN** `class_count()` is 4, each `map_of(i)` is a distinct valid RID, `map_is_active` is true and async iterations are off on each, and `project.godot` sets both `navigation/world/map_use_async_iterations` and `region_use_async_iterations` to false.
- [ ] **GIVEN** a test in the tree that adds an async-off region on class 0's map with a flat navigation mesh, **WHEN** it awaits physics ticks, **THEN** `map_get_iteration_id` has moved past the id recorded at the add within two ticks; an empty map of class 1 also moves from 0 within two ticks (probe Q).
- [ ] **GIVEN** regions set for cells `0_0` and `1_0` on class 0, **THEN** `region_of` gives each, `RID()` for a cell or class never set; after `clear_regions()` every `region_of` is `RID()` (the maps stay); after `teardown()` (called twice) every map RID is freed and the engine reports no leaked map at exit.

---

## Implementation Notes

- `NavMaps` frees maps only; the regions themselves are the ledger's (story 005) and are freed by `free_held`. `clear_regions()` forgets them.
- At Boot the class list is the data file's (`world_nav_classes.json`, world queries story 029); the tests build `NavClass` rows directly. `src/core/world_query/` is one of the three folders allowed to name engine servers (world queries story 015): check that rule's list includes `src/world/` before writing, and if it does not, raise it as a lead ruling with the default "add `src/world/`" (ADR-0008 makes server calls here by design).

---

## Out of Scope

- Making regions from a cell's mesh (story 006); the path query (world queries story 031).

---

## Files

- `src/world/nav_maps.gd`
- `project.godot` (the two navigation settings, if not already false)
- `tests/integration/world/nav_maps_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 2 must await real physics ticks in the tree, since hand-stepped frames never sync (P5). The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/nav_maps_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: none in this epic (`NavClass` exists in `src/world/place_data/`)
- Unlocks: `story-006-cell-and-part-jobs.md`, `story-007-place-root-and-load-place-task.md`; world queries story 031 (`ServerNavQuery`)
