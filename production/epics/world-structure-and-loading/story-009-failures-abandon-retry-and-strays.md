# Story 009: A load that fails names its key, an abandoned load lets go of everything in hand and keeps its finished cells, "try again" frees the unplayed place and builds it once more, and requests nobody wants are taken as strays

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 4, `LoadPlaceTask`: a polled request `FAILED` fails the task (`sys.loading.file_failed`); the step checks fail with `sys.loading.wrong_type` and `sys.loading.cell_probe_failed`; `failure_text_key()` is the first failure's key. `abandon()`: finished requests are taken, the rest go to the stray list; bodies in the scratch space are freed, then their shapes dropped, then the scratch space; cells already `QUERYABLE` stay in the held place (finished work), freed by the next `leave_place_task` or `begin()`; half-made cells are freed and set `NOT_LOADED`. `begin()` on a retry frees the place this run built with `free_held(silent)`, since it was never played. Decision 7: there is no cancel, so World structure polls each stray once in every later `begin()` and slice and at teardown, and takes it when finished.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-flow-013 ("try again" re-runs the tasks).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 4, 6, 7; Guideline 5); ADR-0004: Frame order, modes and clocks (`abandon()` at most once a run, "try again", every task abandoned before App's closing step)
**ADR Decision Summary**: ADR-0008: a failed or retried load never makes the store unload a place; an unplayed place is freed silently; every request taken exactly once; strays polled until taken. ADR-0004: `begin()` leaves a task safe to run from its start; `abandon()` undoes no finished work.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0004 2026-12-12
**ADR status check**: Accepted, both; the store's side of a retry (Validation 8's store counts) is story 014's. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P5: after `abandon()` no ray hit and the resource cache was empty a frame after the task was dropped. P6: quit with requests in flight leaves an `ObjectDB instances` warning and no crash.

**Control Manifest Rules (Core, Places and loading)**:
- Required: `PlaceFiles` requests are each taken exactly once. (ADR-0008 D7, G5)
- Required: world bodies freed by hand, shape after body. (ADR-0008 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** in turn a missing file, a texture where a shape is expected, a chunk body not in the world and a probe off its triangle in the test place, **THEN** the task is `FAILED` with `sys.loading.file_failed`, `sys.loading.wrong_type`, `sys.loading.cell_probe_failed` and `sys.loading.cell_probe_failed`, and `failure_text_key()` gives that key; each key has English words in the `sys` text group (Validation 12, the loader's parts).
- [ ] **GIVEN** a load abandoned after cell `0_0` is `QUERYABLE` and cell `1_0` is half made, **THEN** `0_0` stays `QUERYABLE` in the held place, `1_0` is `NOT_LOADED` with none of its bodies left, the scratch space and its bodies are freed, and `live_rid_count()` counts only `0_0`'s RIDs; a following `leave_place_task` frees `0_0` silently.
- [ ] **GIVEN** a Loading of `[load_place_task(p), a task that fails once]` and then "try again", **THEN** the place is built twice, freed once in between with no `area_left` and no `cell_unloaded`, and after the second `DONE` `live_rid_count()` is one place's worth (Validation 8, the parts not resting on the store).
- [ ] **GIVEN** a stand-in `PlaceFiles` whose requests stay `IN_FLIGHT` for 5 polls, abandoned with requests open at closing, **THEN** no ray hits after, every stray is polled once in each later `begin()` and slice and taken when finished, and `open_count()` is 0 once they are (Validation 10).

---

## Implementation Notes

- The failure-once task exists: `tests/support/fakes/failing_once_loading_task.gd`.
- The `sys.loading.*` keys go in the text files Text reads; if `arrival_unknown` is not yet there, it is added by story 011.

---

## Out of Scope

- The store counting the cells once after a retry and `game/world.place` (story 014, Blocked).

---

## Files

- `src/world/load_place_task.gd` (failures, `abandon`), `src/world/world_structure.gd` (the stray list)
- the `sys` text file (the three `sys.loading.*` keys)
- `tests/integration/world/load_failures_and_retry_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 4 needs a slow `PlaceFiles` fake so the stray path is deterministic. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/load_failures_and_retry_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-003-place-files.md`, `story-007-place-root-and-load-place-task.md`, `story-008-leave-place-task-and-free-held.md`
- Unlocks: `story-010-teardown-frees-everything.md`, `story-014-store-collect-and-place-tasks.md`
