# Story 001: The collision knobs are one sealed record read at Boot, and a value outside its range is refused

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the shipped `world_collision_knobs.json`, **WHEN** Boot stage 2 loads the catalogue with this module's `Schema`, **THEN** the report holds no entry for it and `CollisionKnobs` reads the eleven values of Key Interfaces, `paths_per_frame_max` 1 among them.
- [ ] **GIVEN** a file with `paths_per_frame_max` 4 (or 0), or `registry_grid` 0, **WHEN** it is loaded, **THEN** the report names the file and the field, and no record is made from it.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: none in this epic. The data catalogue (`production/epics/data-and-text/EPIC.md`) is built.
- Unlocks: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`, `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md`
