# Story 015: No source file outside the world query, navigation and world folders names the physics or navigation servers

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** the source tree, **WHEN** the suite runs, **THEN** the check passes, and **GIVEN** a scratch file under `src/gameplay/` naming `PhysicsServer3D` (made and removed by the test), **THEN** the check fails naming that file.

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

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-009-physics-ray-masks-kinds-and-start-rule.md`
- Unlocks: none

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `tools/ci/world_query_check.sh` (copies `input_check.sh`'s pattern): greps every `.gd` under `src/` outside `src/core/world_query/`, `src/core/nav_query/`, `src/world/` and the one allowed file for `PhysicsServer3D`, `NavigationServer3D` or `PhysicsDirectSpaceState3D` as whole words; prints each line under `[engine server outside world_query, nav_query and world]`; exit 1 if any. `tools/ci/spine_check.sh` runs it on the same root (one added line after the input check).
- Test: `tests/integration/world_query/world_query_engine_names_test.gd`, 8 tests. It walks `res://src/` with `DirAccess` itself (comments count) and also runs the CI check; both must pass the real tree and both must fail on `src/gameplay/world_query_engine_names_scratch.gd`, which the test writes (one comment line per name) and removes in `before_each` and `after_each`. `ALLOWED_FILES` holds the one allowed file with its reason; a test keeps the CI check's allowed paths in step with it, and one checks `spine_check.sh` runs it.
- Allowed by name: `src/app/physics_behaviour_check.gd` (Boot story 017's behaviour check, not built yet; EPIC lead ruling 6). Recorded in the test and in the script's header.
- Seen failing first (test before the script): `line 112: bash: /home/user/Mm6-ps1/tools/ci/world_query_check.sh: No such file or directory`, `line 134: the check fails:`, `line 135: each line named once:`, `line 157: the check allows res://src/app/physics_behaviour_check.gd`, `line 165: spine_check.sh runs it` (4 of 8). The in-suite walk reported the planted file from its first run (3 lines). By hand, a planted `src/gameplay/zz_planted_015.gd` (`## Planted: PhysicsServer3D`) made both `world_query_check.sh` and `spine_check.sh` exit 1 naming `./src/gameplay/zz_planted_015.gd:1:`; removed, exit 0. On a scratch root, files in the three folders and the allowed file were left alone, `src/app/boot_stages.gd` was reported, and `MyPhysicsServer3DThing` was not.
- Broken on purpose and restored: no `src/core/world_query/` exclusion gave `line 112: [engine server outside ...]`; only `PhysicsServer3D` in the pattern gave `line 135: each line named once`.
- The tree passes today: only `src/core/world_query/` (`physics_world_query.gd`, `mover_registry.gd`, `part_mover.gd`) names the servers. No other builder's file was hit.
- Readings (Lead ruling needed): `.gd` files only are scanned (as the other checks); a script embedded in a `.tscn` is code review's. The test plants its scratch file in the real `src/gameplay/` for well under a second; a check run by another builder at that moment would see it.
- Deviations: none from the AC.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. The tools/ci writes were in the lead's brief under the owner's standing instruction.
