# Story 013b: The game closes clean after a place has loaded: no leaked objects, no resources in use, no removed-global warnings

> **Epic**: World structure and area loading
> **Status**: Done
> **Layer**: Core (`src/world/`, with `src/app/` and render-bridge lines as the cause demands)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14

## Context

Story 013's windowed run (`tests/integration/app/world_structure_shot.tscn`) loads `gate_court` and closes through `close_if_asked`. At quit it printed `8 ObjectDB instances were leaked at exit` and `6 resources still in use at exit`, naming `log_sink.gd`, `log.gd`, `field_writer.gd`, `load_result.gd`, `world_state.gd` and `world_tuning.gd`, and many `Shader uses global parameter 'haze_*' ... removed` warnings raised from `light_pool.gd:424` inside the render bridge's teardown. Boot story 020's shot (Title, no place loaded) exits clean, and the headless in-process tests show neither. Story 013's builder suspected the `LoadPlaceTask` that `GameFlow._launch_tasks` keeps for "Try again".

**ADR Governing Implementation**: ADR-0005 (composition root, teardown order), ADR-0004 (frame loop), ADR-0002 (rendering path, global shader parameters), ADR-0001 (places).
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

## Acceptance Criteria

- [ ] **GIVEN** the windowed run of story 013's shot to its first Exploring frame and then closed through `close_if_asked`, **THEN** the output holds no `ObjectDB instances were leaked`, no `resources still in use at exit`, no `RID allocations of type` and no `ERROR:` line.
- [ ] **GIVEN** the same run, **THEN** no `Shader uses global parameter ... removed` line is printed: every material that reads a global parameter is freed, or stops being drawn, before the parameter is removed.
- [ ] **GIVEN** a headless whole-game test that loads `gate_court`, reaches Exploring and runs App's teardown in a child process, **THEN** that process prints none of the lines above, so the leak is caught without a window.
- [ ] **GIVEN** the cause found, **THEN** it is named in Builder notes with the probe that showed it (for example `--verbose`, or bisecting the warm-up, the camera and the kept launch tasks), and a known-leak-trap entry is added to `tests/README.md` if it is a pattern other code could repeat.

## Implementation Notes

- Start from the child-process probe pattern in `tests/integration/app/app_closing_probe.gd` (boot story 020).
- Suspects in order: the launch tasks `GameFlow` keeps for "Try again"; a `LoadResult` or `FieldWriter` held by a signal binding; the bridge removing globals before the place's materials are freed (teardown order between World structure and the render bridge).
- A change to `src/app/` teardown order is the lead's; the builder of this story is allowed it.

## Files

- `tests/integration/app/` (a child-process probe for the loaded-place close)
- whichever of `src/world/`, `src/app/`, `src/render*/` holds the cause

## Test Evidence

**Story Type**: Integration
**Required evidence**: the probe test passing; `run-log.txt` of a windowed run with clean exit in `production/qa/evidence/world-structure-story-013b-clean-exit/`.

## Dependencies

- Depends on: `story-013-app-builds-world-structure-and-loads-gate-court.md`
- Unlocks: none

## Builder notes (2026-12-14, engine-programmer, under the owner's standing leave)

**Two causes, not one.** The exit lines of story 013's windowed run had two separate sources.

1. **`Shader uses global parameter ... removed` (a real game fault): the warm-up kept its materials after `DONE`.** `WarmUpTask` freed its bodies at `DONE` but kept `_list`, the 14 stand-in `ShaderMaterial`s (one per `WarmUpSource.SHADERS` entry; the base source lists none). Game flow keeps the launch list in `_launch_tasks` for "Try again", so the task, and the materials, lived to quit. The bridge's teardown removed the globals they read, and the next material-queue flush (freeing `Lights` in `LightPool.teardown`, `light_pool.gd:424`) printed the warning for each: 13 materials read the haze globals, 6 the ground-light ones, 4 `sun_toward`/`dapple_pattern`, 135 lines. **Probe that showed it:** the new `app_place_closing_probe.tscn` run windowed, bisected by its switches: `-- --no-warm-up` gave 0 warnings, `--no-arrival` and `--no-camera` still gave 135. So story 013's builder's suspect (a task kept for "Try again") was right in kind, but the holder is the warm-up, not `LoadPlaceTask` (which holds nothing visible after `DONE`). Title-only runs never ran the warm-up, so story 020's shot exits clean.
2. **`8 ObjectDB instances were leaked` and `6 resources still in use` (a test-script artifact): the shot read World structure through the typed `services.world` field.** The game itself is clean: the new probe, which reads World structure only through `services.get(&"world")`, prints neither line, headless or windowed, before or after the fix. `--verbose` named the 8 leaked objects as the 6 GDScripts (`log_sink.gd`, `log.gd`, `field_writer.gd`, `load_result.gd`, `world_state.gd`, `world_tuning.gd`) and 2 `GDScriptNativeClass` objects, with no instance of any of them. **Bisection on `world_structure_shot.gd`:** holding `RidWatch._world` as `Object` alone left the leak; replacing the typed `services.world.held_place_name()` / `live_rid_count()` calls with `services.get(&"world")` and `call` removed it, with everything else (warm-up, camera, awaits) unchanged. This is world-queries story 014's known trap, seen here in a scene root script rather than a gdUnit suite.

**Built.**
- `src/render/warm_up_task.gd`: the slice that answers `DONE` now also clears `_list` (`abandon()` already did). New query `materials_held()` (doc comment with example). A second `begin()` takes the list again, so "Try again" is unchanged.
- `tests/integration/app/app_place_closing_probe.gd` / `.tscn` (new): the child-process probe for a loaded-place close, built from `app_closing_probe.gd`. Real App, shipped data, Title row taken out in memory, `gate_court` loaded, close request on the first Exploring frame, quit through `close_if_asked`. Prints `PROBE` lines, including `warm_up_held` (what the warm-up kept in Game flow's launch list holds), and log entries as `LOG` lines. Hand-run bisection switches `--no-warm-up`, `--no-arrival`, `--no-camera` are kept and documented in its header.
- `tests/integration/app/app_place_closing_test.gd` (new, 2 tests): headless (criterion 3: exit 0, `gate_court` held on Exploring, `warm_up_held=0`, `rids=0`, no leak, RID, removed-global or `ERROR:` line) and windowed under xvfb through `ProbeRun.run_windowed` (criteria 1 and 2, the engine's own warning read).
- `tests/integration/render/render_warm_up_task_test.gd`: new `test_done_lets_go_of_every_material_and_a_second_begin_takes_the_list_again`.
- `tests/integration/app/world_structure_shot.gd`: World structure read through `get` and held as `Object`; a `PrintingSink` prints log entries as `LOG` lines and counts faults (`SHOT faults=1`, the expected Title refusal), so no `ERROR:` line comes from the shot's own test data.
- `tests/README.md` "Known leak traps": two entries (the typed `services.world` read in a scene root script; a `LoadingTask` keeping resources after `DONE` while Game flow keeps it for "Try again").

**Seen failing.** With `materials_held()` added and the fix not yet in, `app_place_closing_test` failed both tests: headless on `warm_up_held` (it was not 0), windowed with `135 unclean lines, first: WARNING: Shader uses global parameter 'haze_curve' ...`. With the fix, 2 of 2 pass. The new warm-up test, run with the `_list.clear()` taken out again, failed `DONE let go of every material expected 0, got 24`; restored, 7 of 7 pass.

**Decisions.**
1. **The fix is in the task, not in App's or the bridge's teardown order.** The materials are the task's, and nothing in play needs them after `DONE`; letting go there also frees them during play, not only at quit. Reordering the bridge (removing globals after the pool) would only move the flush, and clearing Game flow's kept list would take "Try again" away from the launch. `src/flow/` and `src/app/` are unchanged. `warm_up_task.gd` is the bridge's own task (`RenderBridge.warm_up_task()`), within the story's `src/render*/` files; no shader or `tools/place` change was needed.
2. **The headless probe catches the cause by count, not by the warning.** Headless prints no shader-global warning (dummy renderer), so criterion 3 is met by `warm_up_held=0` plus the exit lines; the windowed test reads the warning itself. The windowed test adds about 8 s to `bash tests/run.sh app`.
3. **Criterion 1's "no `ERROR:` line" is met literally.** The expected Title-refused fault (story 013 decision 7) is now printed by the shot's and probe's own sink as a `LOG FAULT` line instead of the console sink's `push_error`.
4. **The bisection switches stay in the probe** (they poke Game flow's private `_launch_tasks` through `set`, a hand-run aid only; the test passes none), so the cause can be shown again.
5. **The intermittent `ERROR:` in `app_launch_places_party_test.gd` (lead (d)) was not seen:** 6 single-suite runs, all exit 0 with no `ERROR:` line, and none in the `app` or full runs. It is not explained by either cause above (that suite reads no World structure method through the typed field). Left open; the new closing test would show the exit family if it recurs in a place close.

**Runs.** Windowed evidence (`production/qa/evidence/world-structure-story-013b-clean-exit/run-log.txt`, story 013's command, exit 0): no `ObjectDB`, no `resources still in use`, no `RID allocations`, no `Shader uses global parameter`, no `ERROR:` line; `SHOT faults=1` (the expected Title refusal), `black_frames=[]`, `held=gate_court`, `live_rid_count=0`. `02-exploring-first-frame-gate-court-1280x720.png` (read back): gate court from the arrival, the gatehouse with its arch and the wall run against the far haze, as story 013c's. `bash tests/run.sh app`: 217 passed, 32 suites. `world`: 630 passed, 69 suites. `render`: 323 passed, 33 suites. Full `bash tests/run.sh`: 3655 passed, 0 failed, 425 suites, exit 0. `spine_check.sh`, `render_check.sh`, `persistence_call_check.sh`: exit 0.

Lead ruling needed:
1. Accept decision 1 (the fix in `WarmUpTask` letting go at `DONE`, within `src/render/`, with no teardown-order change in App or the bridge).
2. Accept the windowed probe test in the default `bash tests/run.sh` (it needs `xvfb-run`, as `render_bridge_globals_test.gd` already does).
3. The `app_launch_places_party` `ERROR:` line stays unreproduced: close it, or keep it open as a watch item for another story.

## Lead rulings (2026-12-14, after build)

1. Accepted: the fix lives in `WarmUpTask`, which lets go of its stand-in materials at `DONE` (and on `abandon`). No teardown-order change in App or the bridge.
2. Accepted: the windowed closing test runs in the default `bash tests/run.sh`, needing `xvfb-run` as `render_bridge_globals_test.gd` already does.
3. The intermittent `ERROR:` line in `app_launch_places_party` stays a watch item, not part of this story. Reopen it as its own story if it shows again.
4. Story 013b is Done.
