# Story 009: A load that fails names its key, an abandoned load lets go of everything in hand and keeps its finished cells, "try again" frees the unplayed place and builds it once more, and requests nobody wants are taken as strays

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13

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

**Status**: [x] Created; the integration suite passes; the text-key test waits for the lead's `sys.json` lines (2026-12-13)

- `tests/integration/world/load_failures_and_retry_test.gd`: 8 tests, 8 pass, exit 0, no `WARNING` or `ERROR` line. Criterion 1: a missing chunk file (`FAILED`, `sys.loading.file_failed`), a texture for a chunk (`sys.loading.wrong_type`), a cell job whose move leaves the bodies out of the world (`sys.loading.cell_probe_failed`, through the test seam `use_cell_job_maker`) and cell `1_0`'s probe moved 50 m off every triangle (`sys.loading.cell_probe_failed`); after `abandon()` every request is taken and the failed cell is `NOT_LOADED` with no body. Criterion 2: sliced by direct calls until `1_0` has one chunk body; after `abandon()` `0_0` is `QUERYABLE` and hit by its ray, the place is held, `1_0` is `NOT_LOADED` and missed, the free log is exactly `free_body 1_0 0`, `drop_shape 1_0 0`, `free_space`, `live_rid_count()` is `0_0`'s RIDs (chunks + meshes, from the manifest), `open_count()` 0; a `leave_place_task` is `DONE` in one slice, no signal, 0 RIDs, `0_0` missed. Criterion 3: `[load_place_task(test_place), FailingOnceLoadingTask]` through Game flow to the failure notice (abandon after `DONE` undoes nothing: one place's RIDs, `1_0` `QUERYABLE`), then `try_again` to Exploring: `place_loaded` twice, `free_place` once in the free log, no `area_left`, `cell_unloaded` or `place_change_began`, one place's RIDs. Criterion 4: `MemoryPlaceFiles.set_in_flight_polls(5)`; Game flow's `quit_game()` after two slices; every request a stray, none taken, no RID live, both cells `NOT_LOADED` and missed by their rays; then each later `begin()` and slice of a load task polls every stray exactly once (trace of every path's poll count per call), the call whose poll is the sixth takes them all, `open_count()` 0, no poll after. A second test: abandon at the fifth poll, `teardown()` polls each stray once and takes them, `open_count()` 0.
- `tests/unit/world/loading_text_keys_test.gd`: 1 test, FAILS until the lead adds the four lines below (`Text` over `ResDataSource`, `has_words` for `place_unknown`, `file_failed`, `wrong_type`, `cell_probe_failed`).
- Seen failing: `bash tests/run.sh load_failures_and_retry` exit 3: 4 failed (`every request taken after abandon expected 0, got 2` and `got 9`; `the failed cell's bodies freed`; `1_0 NOT_LOADED expected 0, got 1`, `only 0_0's RIDs live expected 4, got 6`), and `SCRIPT ERROR: Nonexistent function 'set_in_flight_polls'`. Criterion 3's test passed before the build (story 007's retry path already frees silently); it was seen failing under break 3. `loading_text_keys` exit 1 (four `has English words`).
- Deliberate break 1: `abandon()` keeps half-made cells (`if false and not job.is_queryable()`). `test_a_probe_off_its_triangle...` FAILED (`the failed cell's bodies freed`), then the engine aborted in `test_an_abandon_with_0_0_queryable...` (the scratch space freed with `1_0`'s body still in it, the Jolt crash `LoadedPlace.free_space` warns of). Restored.
- Deliberate break 2: `run_slice` does not poll the strays. `test_an_abandon_at_closing...` FAILED (`every stray polled once in each later begin() and slice`: polls stuck at 4; `open_count 0 ... expected 0, got 11`). Restored.
- Deliberate break 3: `begin()` frees the held place with `TOLD`. `test_try_again_after_a_failing_task...` FAILED (`no cell_unloaded expected 0, got 2`). Restored, 8 pass, exit 0.
- `bash tests/run.sh /world/`: 13 suites, 88 tests, 87 pass, 1 fail (the text-key test). `spine_check.sh` and `render_check.sh`: exit 0.

## Build notes (2026-12-13)

- `LoadPlaceTask.abandon()` (once a run, nothing after `DONE`): every path no job has taken yet (`CellJob`/`PartJob.untaken_paths()`, new) is taken when seen `LOADED` or no longer in flight, else handed to `WorldStructure.add_stray`; each cell job not `is_queryable()` (new) has its cell freed by `LoadedPlace.free_cell` (new: bodies then shapes, regions, scene) and set `NOT_LOADED`; a part body not yet in the world (`PartJob.body_not_in_world()`) is freed by `LoadedPlace.free_part` (new); then the scratch space. A bug in story 007's minimal `abandon()` is fixed with it: files seen `LOADED` whose step had not run were never taken (open requests left behind; the missing-file test saw 2 open).
- `begin()` and every `run_slice` call `WorldStructure.poll_strays()` first; `teardown()` calls it last. The stray list is path to count; `stray_count()` added for tests. `LeavePlaceTask` does not poll (Decision 7 names `LoadPlaceTask` only).
- `MemoryPlaceFiles.set_in_flight_polls(n)` and `polls_of(path)` make it the slow stand-in of criterion 4 (default 0: unchanged). `LoadedPlace.free_space` now writes `free_space` to the test free log. `LoadPlaceTask.use_cell_job_maker(maker)` is a tests-only seam (like `record_free_order`).
- `free_cell` does not clear `NavMaps` entries: a cell that is not `QUERYABLE` has no region yet (`NAV` runs after the move and the scene).
- Lead ruling needed: `assets/text/en/sys.json` (outside this story's files) needs four entries, inserted after line 7 (`"sys.flow.play_unsound": ...`) and before `"sys.number.thousands_mark"`:

```json
  "sys.loading.place_unknown": {"words": "This place could not be found.", "note": "Shown when a loading failed because the place asked for is not in the game's data."},
  "sys.loading.file_failed": {"words": "A file of this place could not be read.", "note": "Shown when a loading failed because one of the place's files is missing or damaged."},
  "sys.loading.wrong_type": {"words": "A file of this place holds the wrong kind of data.", "note": "Shown when a loading failed because one of the place's files is not the kind expected."},
  "sys.loading.cell_probe_failed": {"words": "This place could not be made solid.", "note": "Shown when a loading failed because the ground of part of the place could not be checked."},
```

  With them `tests/unit/world/loading_text_keys_test.gd` passes and the story can close.

---

## Dependencies

- Depends on: `story-003-place-files.md`, `story-007-place-root-and-load-place-task.md`, `story-008-leave-place-task-and-free-held.md`
- Unlocks: `story-010-teardown-frees-everything.md`, `story-014-store-collect-and-place-tasks.md`

## Lead rulings (2026-12-14, after build)

1. The four `sys.loading.*` keys are added to `assets/text/en/sys.json` by the lead, as the build notes give them. The text-key test passes; the story is Complete.
2. The full `abandon()` fixing story 007's untaken files is accepted. `LeavePlaceTask` does not poll strays (ADR-0008 Decision 7 names only `LoadPlaceTask`).
