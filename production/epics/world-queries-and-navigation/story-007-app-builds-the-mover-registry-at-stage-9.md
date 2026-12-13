# Story 007: App builds the `MoverRegistry` at Boot stage 9 from the collision knobs and takes its `PartMover`

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`, `src/app/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

ADR-0005 Decision 9's stage 9 begins: "mover_registry (App takes its PartMover); world_query ...; nav_query; path_queue". This story adds `stage_9` to `BootStages` with its first line, the registry, so the play modules built later in stage 9 (Hits, Creature behaviour, Movement) can be handed it. App holds the `PartMover` until the parts' owner (system 14) exists.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0005 Decision 9: stage 9 builds `mover_registry` and App takes its `PartMover`; `Services.mover_registry: MoverRegistry` (concrete, not pre-fillable). Its capability table: `PartMover` goes to the parts' owner only; App holds it until then. ADR-0010 Key Interfaces: `MoverRegistry.new(clock_view, knobs.registry_grid)`. ADR-0007: `CollisionKnobs` read at stage 2.
**ADR Version**: ADR-0005 2026-12-12; ADR-0010 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: Accepted, all. Stage 9's other lines resting on ADR-0002 (Accepted 2026-12-13: `WorldDisplay`, `instance_slots`) are not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating)
**Engine Notes**: none beyond the registry's.

**Control Manifest Rules (Foundation, Composition root)**:
- Required: App builds every service in Boot stages into one `Services` record; a stage builds a field only if it is null. (ADR-0005 D9)
- Required: capabilities are handed objects; `PartMover` is taken at the stage the registry is built. (ADR-0005; ADR-0010 D6)

---

## Acceptance Criteria

- [x] **GIVEN** Boot run through stage 9 on the shipped data, **WHEN** stage 9 returns, **THEN** `services.mover_registry` is a `MoverRegistry` whose grid is `CollisionKnobs.registry_grid`, App holds its `PartMover`, and a second `take_part_mover()` logs one fault; **AND GIVEN** the collision knobs record is missing, **THEN** stage 9 logs one fault and builds no registry.

---

## Implementation Notes

- Add `CollisionSchema` to stage 2's schema list, `stage_9(services, ...)` to `boot_stages.gd`, its call in `app.gd` between stage 8's place and stage 10, `var mover_registry: MoverRegistry` and App's held `PartMover` to `services.gd` (a field typed on the concrete class; no `Services` field for the mover itself, ADR-0005: a device handed to one owner gets none).
- Stages 7 and 8 may not exist yet: stage 9 then runs after stage 6, and says so in a comment naming the stages still owed.
- The test drives `BootStages` directly, as the existing app tests in `tests/integration/app/` do.

---

## Out of Scope

- Story 014: `world_query` at stage 9. Story 032: `nav_query` and `path_queue`.

---

## Files

- `src/app/boot_stages.gd`, `src/app/app.gd`, `src/app/services.gd`
- `tests/integration/app/app_stage_9_registry_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_stage_9_registry_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/app/app_stage_nine_test.gd` (3 tests)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-001-collision-knobs-checked-at-load.md`, `production/epics/world-queries-and-navigation/story-006-block-reports-and-the-ground-view.md`
- Other epics: Boot (`production/epics/boot-and-composition-root/EPIC.md`) built stages 1 to 6 and 10 to 13; stages 7 and 8 belong to world-structure-and-loading and heroes-and-party, which have no stories yet.
- Unlocks: `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md`

## Completion Notes (lead, 2026-12-13)

Built by the lead (App is the lead's). `BootStages.stage_9(services) -> PartMover` builds
`MoverRegistry.new(clock_view, knobs.registry_grid, logger)` and returns its one `PartMover`, which
`app.gd` keeps in `_part_mover` (no `Services` field for it, ADR-0005). `Services.mover_registry`
added. `CollisionSchema` was already in `BootStages.shipped_schemas()` (commit 4940063). Stages 7
and 8 are not built, so stage 9 runs after stage 6; the comment names them. `MoverRegistry.grid_size()`
added so the grid can be read back.

- Seen failing first: `Nonexistent function 'stage_9' in base 'RefCounted (BootStages)'` and
  `Invalid assignment of property or key 'mover_registry' ... on a base object of type 'RefCounted (Services)'`.
- "Logs one fault" with the knobs missing: stage 9 logs exactly one fault of its own; the catalog's
  `knobs()` also logs its "no such knobs file" fault, so the test counts 2 and names stage 9's text.
  In a real boot the knobs file is required, so stage 2 stops Boot before stage 9.
- A prefilled registry is kept and stage 9 returns null: the mover of a test's registry is the test's.
