# Story 015: No source file outside the world query, navigation and world folders names the physics or navigation servers

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Gameplay modules touch no engine API but through `WorldQuery`, `NavQuery` and the registry, so their unit tests run without a tree (ADR-0010 Constraints; architecture § 16 principle 9). A check that fails the suite holds the line (ADR-0010 Guideline 7, Validation 16).

**GDD**: `docs/architecture/architecture.md` (§ 16). Platform module, no system GDD.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Guideline 7: a CI grep fails `PhysicsServer3D`, `NavigationServer3D` or `PhysicsDirectSpaceState3D` outside `src/core/world_query/`, `src/core/nav_query/` and `src/world/`. Validation 16.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (a text scan)
**Engine Notes**: Boot story 017's physics behaviour check lives in `src/app/`; it names `PhysicsServer3D`. The check must allow exactly that file, named, or the behaviour check moves; record the choice.

**Control Manifest Rules (Core, World queries)**:
- Forbidden: never name `PhysicsServer3D`, `NavigationServer3D` or `PhysicsDirectSpaceState3D` outside `src/core/world_query/`, `src/core/nav_query/` and `src/world/`. (ADR-0010 Guidelines)

---

## Acceptance Criteria

*From ADR-0010 Validation 16:*

- [ ] **GIVEN** the source tree, **WHEN** the suite runs, **THEN** the check passes, and **GIVEN** a scratch file under `src/gameplay/` naming `PhysicsServer3D` (made and removed by the test), **THEN** the check fails naming that file.

---

## Implementation Notes

- An integration test (it reads files, so not a unit test) walking `res://src/` with `DirAccess`; comments count, so a doc comment must not name the servers either.
- Allowed-file list kept in the test, each entry with its reason; Boot story 017's check file is the only expected entry (Engine Notes).

---

## Out of Scope

- Any other forbidden-API check (the manifest's global list).

---

## Files

- `tests/integration/world_query/world_query_engine_names_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_engine_names_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-009-physics-ray-masks-kinds-and-start-rule.md`
- Unlocks: none
