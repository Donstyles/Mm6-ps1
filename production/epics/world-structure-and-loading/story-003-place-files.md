# Story 003: `PlaceFiles` gives the loader its files: `MemoryPlaceFiles` for tests answers at once, `ThreadedPlaceFiles` loads on threads without ever blocking, and every request is taken exactly once

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built test-first)

## Context

Decision 7: `PlaceFiles` (`@abstract`) has `request`, `status`, `take`, `open_count`. `ThreadedPlaceFiles` uses `load_threaded_request(path, "", false)`, `load_threaded_get_status` with its progress array, and `load_threaded_get` only once the status has left `IN_PROGRESS` (it blocks otherwise). It counts requests per path: a second request of a path in flight joins it and needs its own take. `MemoryPlaceFiles` is a table from path to a resource built in memory, `LOADED` at once, so frame counts are the same every run (P5).

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 7, Guideline 5, Key Interfaces `PlaceFiles`)
**ADR Decision Summary**: Decision 7: the loader gets baked files through `PlaceFiles`; the threaded source never blocks, counts requests per path, and the loader checks each resource's class itself. There is no cancel, so World structure keeps a stray list (story 009). Guideline 5: `use_sub_threads` false; `load_threaded_get` only after the status left `IN_PROGRESS`; every request taken exactly once.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `ResourceLoader.load_threaded_request`, `load_threaded_get_status` (with its progress `Array`) and `load_threaded_get` as the threaded-load spike measured them (`prototypes/threaded-load-spike/REPORT.md`): shapes, navigation meshes and plain scenes report progress 0 then 1 only; the type hint is not checked. Check the signatures in the 4.7.2 class reference.

**Control Manifest Rules (Core, Places and loading)**:
- Required: `PlaceFiles`: `use_sub_threads` false; `load_threaded_get` only after the status has left IN_PROGRESS. (ADR-0008 D7, G5)
- Required: place tests use `MemoryPlaceFiles`. (ADR-0008 D12)

---

## Acceptance Criteria

- [x] **GIVEN** a `MemoryPlaceFiles` with two resources added, **WHEN** each path is requested, **THEN** `status` is `LOADED` at the first poll with progress 1, `take` gives the same object, `open_count()` goes 2, 1, 0; a path never added is `FAILED` and `take` gives null; a path requested twice is `LOADED` twice and must be taken twice.
- [x] **GIVEN** three small resources written to `user://` by the test, **WHEN** a `ThreadedPlaceFiles` requests each and the test polls once a frame, **THEN** every `status` call returns without blocking while `IN_FLIGHT`, each reaches `LOADED` within 120 frames, `take` gives a resource of the written class, and a missing path ends `FAILED` with `take` null.
- [x] **GIVEN** the same path requested twice on `ThreadedPlaceFiles` while in flight, **THEN** both requests need a take, `open_count()` is 0 only after the second, and a grep of `src/world/` finds no `load_threaded_request` with `use_sub_threads` true and no `load_threaded_get` outside the one guarded call.

---

## Implementation Notes

- `status(path, progress_out)` writes `progress_out[0]`; the loader counts a rise as a unit of progress (story 007).
- The stray list itself (polling requests an abandoned task left) is World structure's, story 009; this class only answers.

---

## Out of Scope

- Loading a whole baked place through the threaded source (story 012).

---

## Files

- `src/world/place_files.gd`, `src/world/memory_place_files.gd`, `src/world/threaded_place_files.gd`
- `tests/integration/world/place_files_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 2 asserts a frame ceiling, not a count, as Decision 12 requires of threaded tests. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/place_files_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14)

- `tests/integration/world/place_files_test.gd`: 10 tests, 10 pass. Criterion 1: four `MemoryPlaceFiles` tests (two paths, never-added path, twice, empty progress array). Criterion 2: three `ThreadedPlaceFiles` tests over a shape, a navigation mesh and a `NavClass` written to `user://` (each settles within the 120-frame ceiling; every poll in flight timed under 2 ms; the taken class checked; a missing path `FAILED`, take null). Criterion 3: the twice-in-flight test (two takes, `open_count` 0 only after the second, the engine's status `INVALID_RESOURCE` after) and a scan of `res://src/world/` (every `load_threaded_request` passes `false`; one `load_threaded_get`, in `threaded_place_files.gd`). Plus a take with no request open.
- Seen failing: `BROKEN res://tests/integration/world/place_files_test.gd: the suite does not load` before `place_files.gd`, `memory_place_files.gd` and `threaded_place_files.gd` existed.
- Deliberate break 1: `ThreadedPlaceFiles._end` erasing the path on any take (`count >= 1`); `test_threaded_files_same_path_twice_in_flight_needs_two_takes` FAILED (`expected 0, got 1`, `no request of the path is left in the loader expected 0, got 3`) and the run failed on the engine's "left at exit" warning for the untaken request. Restored, 10 pass.
- Deliberate break 2: `load_threaded_request(path, "", true)`; `test_src_world_has_no_sub_threads_and_one_guarded_get` FAILED naming `threaded_place_files.gd:42`. Restored, 10 pass.

### Choices made

- A path that does not exist (`ResourceLoader.exists` false), or that the engine refuses, is answered `FAILED` by `ThreadedPlaceFiles` itself without a threaded request: the engine prints `ERROR:` lines for a missing file (threaded-load spike 5a), which `tests/run.sh` fails on and which would be noise in the game's log. It is still an open request and needs its take.
- `take` while the engine is still `IN_PROGRESS`, or with no request open, gives null and ends nothing (never blocks). `status` with no request open is `FAILED` with progress 0, on both sources.
- `status` writes `progress_out[0]`, appending when the array is empty. `ThreadedPlaceFiles` reuses one untyped array for the engine's poll, so a poll allocates nothing.
- A corrupt or truncated file is not refused in advance: the engine's own `ERROR:` lines for it remain (spike 5a), the status is `FAILED` and `take` null. Not covered by a test, since those lines fail `tests/run.sh`.

---

## Dependencies

- Depends on: none
- Unlocks: `story-007-place-root-and-load-place-task.md`, `story-009-failures-abandon-retry-and-strays.md`, `story-012-real-baked-place-through-threaded-files.md`

### Open: one intermittent (2026-12-14)

In the first full-suite run, `test_threaded_files_written_class_comes_back` failed once (`line 158: a NavClass`), while other builders' suites were also failing mid-edit. It passed in the next full run (2361 passed, 0 failed) and in 8 runs of `tests/integration/world/`. One of those 8 runs ended "TEST RUN FAILED: the engine wrote an error" with all 15 tests passing; 4 more runs could not reproduce it, so its ERROR line was not captured. The assertion now names the status, the frames waited, and the class and script taken, so a recurrence says what came back. Not closed: watch for it under a full run.

## Lead ruling (2026-12-14, after the verify)

The full suite in a clean worktree failed `test_threaded_files_load_three_written_resources_without_blocking` at "settled within 120 frames ... got 121": the machine was loaded by other builds. A frame count or a microsecond clock is not deterministic, which breaks the test standards. The ceiling is now a 1,800-frame hang guard, and the per-poll clock check is removed. "Never blocks" is proved from the source by `test_src_world_has_no_sub_threads_and_one_guarded_get`. The earlier one-off failure of `test_threaded_files_written_class_comes_back` stays open (Lead ruling 5 of 2026-12-14).

## Note on `test_threaded_files_written_class_comes_back` (2026-12-13, story 012)

Run 20 times alone with `bash tests/run.sh "place_files_test::test_threaded_files_written_class_comes_back"`: the test passed all 20. 19 runs exited 0; run 10 exited 3 only because another builder's uncommitted `tests/unit/world_query/world_query_walker_stepped_up_test.gd` did not parse at that moment (`Cannot find member "STEPPED_UP"`), with this test PASS in the same run. The one-off failure is not reproduced and its message was not kept, so its cause is not explained. One engine fault was found nearby in story 012: a shader with `#include`s first loaded on a loader thread leaks one RefCounted each at exit. That shows as a leak warning (exit 3), not as a wrong class, so it does not explain this test's failure. The test stays open as Lead ruling 5 reads: if it fails again, its message (it names what came back and its script) is the evidence.
