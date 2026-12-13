# Story 001: The collision knobs are one sealed record read at Boot, and a value outside its range is refused

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Every number this module tunes lives in one data file, `assets/data/world/world_collision_knobs.json`, read once at Boot stage 2 into the sealed `CollisionKnobs` (ADR-0010 Decision 14). The registry's grid size, the start rule's skins, the no-progress stop, the path window and ADR-0013's three counts all come from it. Every later story reads its numbers from this record, never from a literal.

**GDD**: `docs/architecture/architecture.md` (§ 6.6, § 6.7). Platform module, no system GDD.
**Requirement**: none of this module's own (the epic has no registered requirement). Serves `TR-behaviour-008` and `TR-behaviour-014` (the path and probe caps).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0007: Data, configuration and text; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0010 Decision 14 and Key Interfaces: `CollisionKnobs` holds `skin` 0.001, `rest_margin` 0.02, `ray_start_skin` 0.001, `ray_recast_offset` 0.002, `progress_min` 0.0001, `registry_grid` 4.0, `nav_window` 1, `path_goal_tolerance` 0.5, `creatures_awake_max` 24, `paths_per_frame_max`, `probe_rays_max` 12. ADR-0013 Decision 8: `paths_per_frame_max` starts at 1, range 1 to 3. ADR-0007: a `Schema` in code checks the file at stage 2; a sealed typed record; a bad value is a report entry.
**ADR Version**: ADR-0010 2026-12-13; ADR-0007 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, all. ADR-0010 depends on ADR-0001 (Proposed) only for places and bake data, which this story does not touch. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (pure data)
**Engine Notes**: none; no engine call.

**Control Manifest Rules (Core, World queries)**:
- Required: knobs live in `assets/data/world/world_collision_knobs.json`. (ADR-0010 D14)
- Required (Foundation, Data): every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against a schema in code. (ADR-0007)

---

## Acceptance Criteria

- [x] **GIVEN** the shipped `world_collision_knobs.json`, **WHEN** Boot stage 2 loads the catalogue with this module's `Schema`, **THEN** the report holds no entry for it and `CollisionKnobs` reads the eleven values of Key Interfaces, `paths_per_frame_max` 1 among them.
- [x] **GIVEN** a file with `paths_per_frame_max` 4 (or 0), or `registry_grid` 0, **WHEN** it is loaded, **THEN** the report names the file and the field, and no record is made from it.

---

## Implementation Notes

- `src/core/world_query/collision_knobs.gd` (sealed record) and `collision_schema.gd`, following an existing module schema such as `src/core/data/core_schema.gd`.
- Ranges not given by a record (every value but `paths_per_frame_max`) are written as the narrowest range that holds the starting value and the records' stated limits; each range is commented with its source.
- Register the schema in stage 2's Milestone 1 list only when App's stage 9 story (007) needs it; until then the unit test drives the schema through `MemoryDataSource`.

---

## Out of Scope

- Story 029: `world_nav_classes.json`. Ground kinds data: story 013.

---

## Files

- `assets/data/world/world_collision_knobs.json`
- `src/core/world_query/collision_knobs.gd`, `src/core/world_query/collision_schema.gd`
- `tests/unit/world_query/world_query_knobs_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_knobs_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 9 tests passing (`bash tests/run.sh tests/unit/world_query`), plus `tests/integration/data/world_collision_knobs_shipped_test.gd` (1 test, AC 1 on the shipped file)

---

## Dependencies

- Depends on: none in this epic. The data catalogue (`production/epics/data-and-text/EPIC.md`) is built.
- Unlocks: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`, `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first: `BROKEN  res://tests/unit/world_query/world_query_knobs_test.gd: the suite does not load` (`Identifier "CollisionData" not declared`; `CollisionSchema` did not exist). Once built, all passed, so the range was broken on purpose (`paths_per_frame_max` 1 to 4): `line 11: a required knobs file refused stops Boot`, `line 16: the report names the file and paths_per_frame_max: []`, `line 17: no record is made from a refused file`. Restored: 9 of 9 pass.
- Built: `CollisionSchema` (slug `world`, one required knobs file `world_collision_knobs`, no `on_bad`: a bad value refuses the file, as `CoreSchema`), sealed `CollisionKnobs` with the eleven Key Interfaces fields, `assets/data/world/world_collision_knobs.json`, generated `src/core/world_query/schema.md`. A row check refuses `skin` not below `rest_margin` and `ray_recast_offset` not above `ray_start_skin` (Decision 2's re-cast would land inside the skin again).
- Ranges (each commented with its source in the schema): `paths_per_frame_max` 1 to 3 (ADR-0013 D8); `nav_window` 1 to 1 and `creatures_awake_max` 1 to 24 (a larger value is a revision of ADR-0013 D8); `probe_rays_max` 5 to 12 (one piece's ground ray plus the gap rule's 4); `skin` 0.0001 to 0.01, `rest_margin` 0.001 to 0.05, `ray_start_skin` 0.0001 to 0.01, `ray_recast_offset` 0.0005 to 0.02, `progress_min` 0.00001 to 0.001, `registry_grid` 1 to 16, `path_goal_tolerance` 0.1 to 1.0 (no record gives these; for a lead to confirm).
- Test helper: `tests/support/factories/collision_data.gd` (`CollisionData`), for stories 002 and 007.
- App line for the lead (not edited): add `CollisionSchema.new()` to `BootStages.shipped_schemas()` in `src/app/boot_stages.gd`. Until then `tests/unit/sound/sound_shipped_data_test.gd` and `tests/integration/app/app_prefilled_services_test.gd` report `world_collision_knobs.json: no schema claims it`.

### Lead rulings (2026-12-13, after the build)

1. The ranges chosen for the nine knobs no record bounds are accepted as built (`skin` 0.0001 to 0.01, `rest_margin` 0.001 to 0.05, `ray_start_skin` 0.0001 to 0.01, `ray_recast_offset` 0.0005 to 0.02, `progress_min` 0.00001 to 0.001, `registry_grid` 1 to 16, `path_goal_tolerance` 0.1 to 1.0, `nav_window` 1 to 1, `creatures_awake_max` 1 to 24, `probe_rays_max` 5 to 12), with the row check (`skin` below `rest_margin`; `ray_recast_offset` above `ray_start_skin`).
2. `CollisionSchema` added to `BootStages.shipped_schemas()` by the lead.
