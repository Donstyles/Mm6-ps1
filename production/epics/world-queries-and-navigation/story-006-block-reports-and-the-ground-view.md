# Story 006: A blocked part is reported once and taken once, and each body's last ground hit is read through `BodyGroundView`

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Movement and the creature push decide that a body blocks a part; the part's owner decides what the part does (ADR-0010 Decision 6). The decision crosses through `BlockReporter.report_blocked` and `PartMover.take_blocked`. Presentation reads each body's last ground hit through the narrow `BodyGroundView` (ADR-0014's ask), so figures need no ray of their own.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-011`, `TR-feedback-024` (the ground kind under a creature).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0010 Decision 6: every block is told through `BlockReporter.report_blocked(part_id)`; step 4: the owner takes it with `PartMover.take_blocked(part_id)` (true once per report since the last take) and puts the part back to `frame_start_xform`. Decision 8: `set_last_ground(id, hit)`; `ground_view().last_ground_of(id, out) -> bool`. Key Interfaces: `GroundHit.copy_from(other)` allocates nothing. ADR-0005: the views are narrow `@abstract` bases, each made once.
**ADR Version**: ADR-0010 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); no engine call here.
**Engine Notes**: `@abstract` (4.5) bases; every override returns explicitly (4.7).

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover`. (ADR-0010 D6)

---

## Acceptance Criteria

*From ADR-0010 Validation 9 (the views, `report_blocked` and `take_blocked`):*

- [x] **GIVEN** a part reported blocked twice in one frame through `block_reporter()`, **WHEN** the owner calls `take_blocked` three times, **THEN** it answers true, then false, then false; a part never reported answers false; `block_reporter()`, `registrar()` and `ground_view()` each answer the same object on every call.
- [x] **GIVEN** `set_last_ground(id, hit)` for a body, **WHEN** `last_ground_of(id, out)` is read, **THEN** it answers true with every field of `hit` copied into `out` (a later change to `hit` does not change `out`), and false for a body with none or one removed.

---

## Implementation Notes

- `src/core/world_query/block_reporter.gd`, `body_ground_view.gd` (bases); the registry's private implementations hold `Callable`s of the registry, never the registry (ADR-0005 adapters).
- `GroundHit` with `copy_from` is made by story 008; if this story lands first, it makes `ground_hit.gd` with the Key Interfaces fields and story 008 keeps it.
- The doc comment on `BlockReporter` in Key Interfaces ("cleared when the owner takes it") is read as: a report is cleared by `take_blocked`.

---

## Out of Scope

- Who calls `report_blocked`: stories 022, 023.

---

## Files

- `src/core/world_query/block_reporter.gd`, `body_ground_view.gd`, `mover_registry.gd`, `part_mover.gd`
- `tests/unit/world_query/world_query_views_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_views_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/world_query/world_query_views_test.gd`, 9 of 9 (`bash tests/run.sh tests/unit/world_query`: 70 of 70; `tests/unit`: 1129 of 1129)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-005-parts-moved-only-through-the-part-mover.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md`, `production/epics/world-queries-and-navigation/story-022-the-party-rides-and-is-pushed-by-parts.md`

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `src/core/world_query/block_reporter.gd` (`@abstract BlockReporter`: `report_blocked`), `body_ground_view.gd` (`@abstract BodyGroundView`: `last_ground_of`); `PartMover.take_blocked`; `MoverRegistry.block_reporter()`, `ground_view()` and `set_last_ground(id, hit)` with the Key Interfaces signatures. Each view is made once in the registry's `_init` (with `registrar()`'s) and answered on every call; their private implementations (`_Reporter`, `_GroundView`, inner classes of `mover_registry.gd`) hold `Callable`s of the registry, never the registry (ADR-0005 adapters). A report is one flag per part: set by `report_blocked` however often, cleared by `take_blocked` (lead ruling 5), and it goes with the part on `remove_part`. Each body keeps its own `GroundHit`, made with the body; `set_last_ground` copies into it with `copy_from`, `last_ground_of` copies out of it, so neither allocates and neither keeps the caller's record. A removed body takes its last ground with it.
- `GroundHit` with `copy_from` already existed (story 008's file); not changed.
- Seen failing first (test before code): `SCRIPT ERROR: Invalid call. Nonexistent function 'block_reporter' in base 'RefCounted (MoverRegistry)'.` (5 times) and `Nonexistent function 'set_last_ground' in base 'RefCounted (MoverRegistry)'.` (4 times); `tests/run.sh` exit 3. With the code, 9 of 9 passed at once.
- Broken on purpose and restored: `take_blocked` not clearing gave `line 58: once per report since the last take expected [true, false, false], got [true, true, true]`; a new reporter each call gave `line 92: block_reporter once`; keeping the caller's record gave `line 168: found expected true, got false`; `has_ground` ignored gave `line 135: a body with no last ground` and `line 136: a body removed (and set again) has lost its last ground`; `copy_from` missing `by_gap` gave `line 177: by_gap expected true, got false`; no fault for an unknown body gave `line 148: one fault expected 1, got 0`.
- Readings (Lead ruling needed):
  1. `last_ground_of` answers true whenever a hit was kept, including one with `found` false (the body's last probe found no ground); `out.found` tells. On false, `out` is left as it was.
  2. `set_last_ground` for a bearer with no body logs one fault and keeps nothing; a body set again after `remove_body` starts with no last ground.
  3. `report_blocked` for a part not entered logs one fault; `take_blocked` for one answers false with no fault.
- Deviations: none. Owed: nothing for this story (who calls `report_blocked`: stories 022, 023).


## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built.
