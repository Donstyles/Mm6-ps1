# Story 010: `WorldStructure.teardown()` frees the held place, the scratch space, the class maps and the strays, is safe twice, and quitting with a place held leaves no leak line

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14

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

- [x] **GIVEN** the test place held and played, **WHEN** `teardown()` runs and then runs again, **THEN** `live_rid_count()` is 0 after the first call, the class maps, scratch space and every body and region are invalid on their servers, no signal was announced, and the second call does nothing and logs no fault.
- [x] **GIVEN** a load abandoned mid-place with a request in flight, **WHEN** `teardown()` runs, **THEN** the finished strays are taken, `live_rid_count()` is 0, and a node freed without `teardown()` frees the same in `_exit_tree`.
- [x] **GIVEN** a headless run of a script that loads the test place through the harness and quits with it held after `teardown()`, **THEN** its output holds no `RID allocations of type` line and the exit code is 0 (Validation 13); **AND** `tests/run.sh` fails a run whose output holds such a line (the ask of ADR-0008 to its owner), shown by a planted leak.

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
- `tests/smoke/planted_rid_leak_fixture.gd` (the planted leak `run.sh` must fail; not `*_test.gd`)
- `tests/harness/place_harness.gd` (`teardown()` safe after the viewport was freed with World structure in it)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 3 needs a child process, as other smoke checks in `tests/smoke/` already run. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/world_teardown_test.gd` and the quit check, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14)

- `tests/integration/world/world_teardown_test.gd`: 7 tests, 7 pass, exit 0, no `WARNING` or `ERROR` line. Criterion 1: the test place loaded through Game flow into Exploring (`held_played()` true); after `teardown()` `live_rid_count()` 0, the ledger's free log holds one `free_body`/`free_region`/`free_space` line per RID it counted and `free_place`, no class map in `NavigationServer3D.get_maps()` after one physics tick, `map_of(0)` `RID()`, a box over the whole place touches no body in the world space, every cell `NOT_LOADED`, the part out of the registrar, none of the five signals heard, Game flow's `level_changed` no longer connected to `_on_level_changed`; the second call adds no free-log line, no log entry, no fault, no signal. Torn down mid-load (sliced by direct calls until `1_0` has one chunk body in the scratch space): `live_rid_count()` 0, one `free_space`, after `free_body 1_0 0`. Criterion 2: `set_in_flight_polls(5)`, Game flow's `quit_game()` at the fourth poll, every request a stray; `teardown()` takes them all (`stray_count()` 0, `open_count()` 0), 0 RIDs, no map left, no signal. The same with the viewport freed and `teardown()` never called: `_exit_tree` takes the strays, 0 RIDs, no map left; and a played place freed the same way: every counted RID freed, `free_place`, no map, every cell `NOT_LOADED`, no signal. Criterion 3: a child engine runs `place_quit_leak_check.gd` (load into Exploring, `teardown()` with the place held, harness freed, quit): exit 0 (its own checks: played, 0 RIDs, no map listed), no `RID allocations of type`, `SCRIPT ERROR` or `ERROR:` line. A child `bash tests/run.sh --suite=res://tests/smoke/planted_rid_leak_fixture.gd`: one `RID allocations of type` line, the planted test PASS, `TEST RUN FAILED`, exit 3.
- Seen failing: `bash tests/run.sh world_teardown` exit 3: the engine crashed (signal 11) in `after_each` at `place_harness.gd:168` (`_world.teardown()` on the World structure the exit-tree test had freed); the quit check exit 1 (`physics_frame` on a null tree: `-s` scripts' `_initialize` runs before `root` is in the tree). Both fixed in the harness and the check (`is_instance_valid(_world)`; `await process_frame` first). Then 5 failed on `no class map left on the navigation server ... got 2`: a freed map leaves `get_maps()` only at the server's next sync (measured on 4.7.2), so the tests and the quit check read it after one physics tick. Then the disconnect assertion was added and FAILED (`line 204: Game flow's level_changed no longer reaches World structure`) before `teardown()` disconnected; 7 pass after.
- Deliberate break 1: `teardown()` skips `NavMaps.teardown()`. 5 FAILED: `test_teardown_of_a_played_place...` (`no class map left ... got 2`, `the class maps forgotten expected RID()`), both `_exit_tree` tests and the abandon test (`got 2`), and `test_a_headless_run...` (`ERROR: 2 RID allocations of type '8NavMap3D' were leaked at exit.`, exit 4); the run printed `10 RID allocations of type '8NavMap3D'` and `run.sh` failed it (exit 3). Restored.
- Deliberate break 2: `teardown()` skips `poll_strays()`. `test_teardown_after_an_abandon_in_flight...` FAILED (`the finished strays taken expected 0, got 11`, `no request left open ... got 11`) and `test_a_world_freed_without_teardown_takes_its_strays_in_exit_tree` FAILED (`got 11`). Restored.
- Deliberate break 3: `teardown()` frees with `TOLD`. `test_teardown_of_a_played_place...` FAILED (`no signal announced ... got ["cell_unloaded test_place 0_0", "cell_unloaded test_place 1_0"]`) and the played `_exit_tree` test FAILED the same. Restored.
- Deliberate break 4: `_exit_tree` does nothing. The engine crashed (signal 11, exit 134) in `after_each` of `test_a_world_freed_without_teardown_frees_its_played_place_in_exit_tree` (bodies left with their World3D freed: ADR-0008 P3's crash), so the run fails but on a crash, not an assertion. Restored.
- Deliberate break 5 (the planted-leak test's own check): the fixture frees its body. `test_run_sh_fails_a_run_whose_output_holds_a_planted_rid_leak` FAILED (`one RID leak line expected 1, got 0`, `exit 3 expected 3, got 0`). Restored.
- `bash tests/run.sh /world/`: 14 suites, 95 tests, 95 pass, exit 0. `spine_check.sh` and `render_check.sh`: exit 0.

## Build notes (2026-12-14)

- `teardown()`, `_exit_tree()` and the stray poll at teardown were already built (stories 007 and 009); this story proves them. Added: Decision 6's "disconnects": the last step of `teardown()` drops every incoming connection (`get_incoming_connections()`, today Game flow's `level_changed` from App's wiring). World structure's own signals' listeners are not dropped (the node's free does that). The doc comment gives the order, the sync lag of `get_maps()` and a usage example.
- `tests/run.sh` already fails a leak line: the engine writes `ERROR: N RID allocations of type '...' were leaked at exit.` (4.7.2, measured; exit code 0), caught by its `^ERROR:` scan. No change to the runner. Criterion 3's second half is the planted-leak test above.
- Server truth for "invalid on their servers" is the child process (the engine names every RID type alive at exit). In process, no server call on a freed RID is made (each prints an engine error): the suite reads the free log against the ledger's count, `get_maps()` after a tick, and a world-space shape query.
- Lead ruling needed: `tests/support/selfcheck.sh` (after the "objects leaked at exit are caught" case, its line 64) could carry the planted RID leak as a runner self-check: `run_case "RIDs leaked at exit are caught" 3 "--suite=res://tests/smoke/planted_rid_leak_fixture.gd"` and `expect_line "the engine names the RID leak" "RID allocations of type" 1`. Today the check lives in `world_teardown_test.gd`. Also `tests/README.md` "What the runner was seen to catch" (lines 132 to 146) could name the RID leak line; both are the test owner's.
- Lead ruling needed: `tests/smoke/` held only `critical-paths.md`; the story calls the quit run a smoke check "as other smoke checks in `tests/smoke/` already run", but none did. The two new files there are run from `world_teardown_test.gd` only; whether `tests/smoke/` should have its own runner entry is the test owner's.

---

## Dependencies

- Depends on: `story-008-leave-place-task-and-free-held.md`, `story-009-failures-abandon-retry-and-strays.md`
- Unlocks: `story-013-app-builds-world-structure-and-loads-gate-court.md`

## Lead rulings (2026-12-14, after build)

1. The planted RID leak is added to `tests/support/selfcheck.sh` as a runner self-check, and `tests/README.md` names the RID leak line (lead).
2. `tests/smoke/` gets no runner entry of its own: its scripts are driven from the suites that need them, as `world_teardown_test.gd` does.
