# Story 010: `WorldStructure.teardown()` frees the held place, the scratch space, the class maps and the strays, is safe twice, and quitting with a place held leaves no leak line

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 6, teardown: `WorldStructure.teardown()` (safe twice) does `free_held(silent)`, frees scratch spaces and the class maps, takes finished strays, disconnects. App calls it in reverse Boot order from `close_if_asked`, the last `f7_between` step, never from a place task; `_exit_tree()` is the net (ADR-0005). P3: a body left at exit while its shape lived in a late-freed script object crashed the engine; P7: freed in `_exit_tree`, clean; left, a leak line. Guideline 12: `teardown()` leaves `live_rid_count()` at 0. The epic's Definition of Done asks for a test that proves every RID a place made is freed when it is left.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 6, Guideline 12, Validation 13); ADR-0005: State and dependency injection (`teardown()` after the last frame, `_exit_tree` as the net)
**ADR Decision Summary**: ADR-0008: nothing World structure makes outlives its place, an abandoned Loading or the game; teardown leaves `live_rid_count()` at 0. ADR-0005: App calls every built module's `teardown()` in reverse Boot order after the last frame.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the leak lines are the engine's `RID allocations of type` messages at exit, read from the process output; ADR-0008 asks `tests/run.sh` to fail a run whose output holds one.

**Control Manifest Rules (Core, Places and loading)**:
- Required: teardown leaves `live_rid_count` at 0. (ADR-0008 D6)
- Required: place nodes are freed with `free()`. (ADR-0008 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** the test place held and played, **WHEN** `teardown()` runs and then runs again, **THEN** `live_rid_count()` is 0 after the first call, the class maps, scratch space and every body and region are invalid on their servers, no signal was announced, and the second call does nothing and logs no fault.
- [ ] **GIVEN** a load abandoned mid-place with a request in flight, **WHEN** `teardown()` runs, **THEN** the finished strays are taken, `live_rid_count()` is 0, and a node freed without `teardown()` frees the same in `_exit_tree`.
- [ ] **GIVEN** a headless run of a script that loads the test place through the harness and quits with it held after `teardown()`, **THEN** its output holds no `RID allocations of type` line and the exit code is 0 (Validation 13); **AND** `tests/run.sh` fails a run whose output holds such a line (the ask of ADR-0008 to its owner), shown by a planted leak.

---

## Implementation Notes

- If `tests/run.sh` already fails on leak lines, criterion 3's second half is a check that it still does; the runner belongs to the test owner, so a change there is named in the story's notes when built.

---

## Out of Scope

- App calling it from `close_if_asked` (story 013 appends World structure to `services.built`).

---

## Files

- `src/world/world_structure.gd` (`teardown`, `_exit_tree`)
- `tests/integration/world/world_teardown_test.gd`
- `tests/smoke/place_quit_leak_check.gd` (the headless quit run)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 3 needs a child process, as other smoke checks in `tests/smoke/` already run. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/world_teardown_test.gd` and the quit check, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-008-leave-place-task-and-free-held.md`, `story-009-failures-abandon-retry-and-strays.md`
- Unlocks: `story-013-app-builds-world-structure-and-loads-gate-court.md`
