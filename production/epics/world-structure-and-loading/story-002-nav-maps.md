# Story 002: `NavMaps` makes one active navigation map per size class with async iterations off, keeps each cell's region per class, and frees every map at teardown

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built test-first)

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

- [x] **GIVEN** `NavMaps` made from four `NavClass` rows with `cell_size` 0.125 and `cell_height` 0.125, **THEN** `class_count()` is 4, each `map_of(i)` is a distinct valid RID, `map_is_active` is true and async iterations are off on each, and `project.godot` sets both `navigation/world/map_use_async_iterations` and `region_use_async_iterations` to false.
- [x] **GIVEN** a test in the tree that adds an async-off region on class 0's map with a flat navigation mesh, **WHEN** it awaits physics ticks, **THEN** `map_get_iteration_id` has moved past the id recorded at the add within two ticks; an empty map of class 1 also moves from 0 within two ticks (probe Q).
- [x] **GIVEN** regions set for cells `0_0` and `1_0` on class 0, **THEN** `region_of` gives each, `RID()` for a cell or class never set; after `clear_regions()` every `region_of` is `RID()` (the maps stay); after `teardown()` (called twice) every map RID is freed and the engine reports no leaked map at exit.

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

**Status**: [x] Created and passing (2026-12-14)

- `tests/integration/world/nav_maps_test.gd`: 4 tests, 4 pass (criterion 1; criterion 2 awaiting real physics ticks; criterion 3 split into regions and teardown). A map left at exit prints `ERROR: N RID allocations of type '8NavMap3D' were leaked at exit` (probed on 4.7.2), which `tests/run.sh` fails on, so "no leaked map at exit" is checked on every run.
- `project.godot` already set both `navigation/world/*_use_async_iterations` to false (world queries story 009); not edited. `src/world/` is already on the engine-names allowed list (`world_query_engine_names_test.gd`, `tools/ci/spine_check.sh`), as Lead ruling 2 expected; no change.
- Seen failing: `BROKEN res://tests/integration/world/nav_maps_test.gd: the suite does not load` (Parse Error: Could not find type "NavMaps") before `src/world/nav_maps.gd` existed. Then, with the class built, 2 of 4 failed (`class 0 active`, `cell size expected 0.125, got 0.25`, `map freed`): the reads ran before the server applied the commands (below), fixed in the test by awaiting two ticks.
- Deliberate break 1: `map_set_active(map, true)` removed; `test_a_region_added_syncs...` (`class 0 moved past 0`, `empty class 1 moved from 0`) and `test_four_classes...` (`class N active`) FAILED, 2 passed 2 failed. Restored, 4 pass.
- Deliberate break 2: the `free_rid(map)` in `teardown()` replaced by `pass`; `test_teardown_twice_frees_every_map` FAILED and the run printed `ERROR: 16 RID allocations of type '8NavMap3D' were leaked at exit` (TEST RUN FAILED). Restored, 4 pass.

### Engine finding (4.7.2, probed headless with `--fixed-fps 60`)

`NavigationServer3D` map setters (`map_set_active`, `map_set_cell_size`, `map_set_use_async_iterations`) and `free_rid` on a map are queued: in the call, `map_is_active` reads false, cell size 0.25 (the default) and async true; a freed map is still in `get_maps()`. They are applied at the sync that ends the physics tick, so a reader sees them from the next tick: two awaited `physics_frames` from the call. A new map's async default is true, so the explicit `map_set_use_async_iterations(map, false)` matters. `map_get_iteration_id` on a freed map prints an engine error, so nothing reads a map after `teardown()`. None of this is in `docs/engine-reference/godot/modules/navigation.md`, which lists no 4.7 navigation change.

- Lead ruling needed: add the queued-command finding above to `docs/engine-reference/godot/modules/navigation.md` (engine reference is not this builder's to edit): "4.7.2: map setters and `free_rid` apply at the sync ending the physics tick; reads in the same call see the old values; a freed map stays in `get_maps()` until then; `map_create()` defaults to async iterations on."
- Added beside the record: `map_of` gives `RID()` for a class out of range and after `teardown()`; `set_region` does nothing for a class out of range or after `teardown()`; `class_count()` stays after `teardown()`.

---

## Dependencies

- Depends on: none in this epic (`NavClass` exists in `src/world/place_data/`)
- Unlocks: `story-006-cell-and-part-jobs.md`, `story-007-place-root-and-load-place-task.md`; world queries story 031 (`ServerNavQuery`)
