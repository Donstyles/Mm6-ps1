# Test Infrastructure

**Engine**: Godot 4.7.2 (GDScript)
**Test framework**: the project's own headless runner (`tests/run_tests.gd`, `tests/run.sh`).
It stands in for gdUnit4, which the project config first named: the agents' network does not
reach gdUnit4's repository (the proxy refused it with 403 on 2026-12-12). Test names follow
the gdUnit4 convention, so a suite can move over by changing its base class and its assertion
calls.
**CI**: `.github/workflows/tests.yml`
**Set up**: 2026-12-12

## Running the tests

```
bash tests/run.sh                     # everything
bash tests/run.sh unit/party          # suites whose path contains "unit/party"
bash tests/run.sh runner_assertions_test.gd::test_assert_eq   # one suite, tests whose name contains it
bash tests/support/selfcheck.sh       # the runner's own failure paths (CI runs it after the suite)
```

Exit codes: 0 all passed. 1 a test failed or a suite would not load. 2 no test was found.
3 the engine printed a script error (a runtime error inside a test does not stop the engine,
and the runner alone would print PASS for it). 124 the run did not end within `TEST_TIME_LIMIT`
seconds (default 300): a parse error in the runner itself makes the engine sit without
quitting.

`run.sh` starts the engine with `--fixed-fps 60`. Measured in 4.7.2 headless: with it, every
process frame has a delta of 1/60 s and runs exactly one physics tick; without it, frames ran
0 or 1 physics ticks in an uneven pattern. So a test that steps frames sees the same thing on
every run, and the run does not wait for the wall clock (600 frames took about 2 ms).

`run.sh` also makes a throwaway user folder and points `XDG_DATA_HOME` at it, so `user://`
lands there and no test touches the player's real settings or saves; its path is exported as
`TEST_USER_ROOT`. A Boot test fails when `user://` is outside it or the run is not headless
(the technical director's ruling, 2026-12-13). Exit code 3 also covers an engine line starting
`ERROR:`, and a warning that resources or RIDs were left at exit.

## Picture tests (`tests/picture/`)

`bash tests/run.sh` is headless and draws nothing, so the pictures have their own runner under
xvfb (period rendering lead ruling 5, story 013):

```
bash tests/picture/run_picture.sh                        # every picture suite
bash tests/picture/run_picture.sh render_screen_and_haze # suites whose path contains it
bash tests/picture/run_picture.sh --keep stand_in_corridor --reason "why the picture changed"
```

`tests/picture/run_picture.gd` draws each view in `tests/picture/views/*_view.gd` through
`WorldDisplay`'s 960 by 540 `WorldViewport` and compares it with `tests/picture/kept/<view>.png`
through `tests/support/picture_measure.gd` (ADR-0002 Validation 1): a view passes at a mean
difference under 2 in 255 with under 0.1% of pixels off by more than 12. A view with no kept
picture, a blank picture, or a run whose renderer is not `gl_compatibility` or whose driver is not
llvmpipe is NOT RUN (exit 2), never passed. The renderer is checked, never forced. The other
`*_picture.gd` suites are the shader stories' measured checks, and
`picture_runner_selfcheck.gd` checks the compare's own failure paths (a planted change, NOT RUN,
the keep's refusal without a reason). Exit codes: 0 passed, 1 failed, 2 NOT RUN, 3 engine error,
4 no `xvfb-run`, 124 hang.

**Kept pictures** live in `tests/picture/kept/` (a `.gdignore` keeps the engine from importing
them). One is replaced only on purpose with `--keep <view> --reason "..."`: it draws the view
twice, keeps it only when the two draws agree within 1 step, and appends the date, the view, the
reason and the driver to `tests/picture/kept/REPLACED.md`. A normal run never writes a kept
picture. Look at the new picture before committing it.

## Directory layout

```
tests/
  run.sh             # the command to use; it reads the engine's output as well as its exit code
  run_tests.gd       # finds *_test.gd under tests/, runs test_* methods
  support/           # test_case.gd (base class, assertions, frame helpers), frame_clock.gd
    selfcheck.sh     # runs the runner on fixtures/ and checks its exit codes and output
    fixtures/        # deliberately failing files for selfcheck.sh; not *_test.gd, so never run
  unit/[system]/     # isolated tests: formulas, state machines, rules
  integration/[system]/   # tests across systems, save and load
  smoke/             # critical-path list read by /smoke-check
  picture/           # picture tests under xvfb: run_picture.sh, views/, kept/ (never run by run.sh)
production/qa/evidence/   # retained screenshots and sign-offs for visual and UI stories
```

## Writing a test

A suite is `tests/unit/[system]/[system]_[feature]_test.gd` and starts with
`extends "res://tests/support/test_case.gd"`. A test is a method named
`test_[scenario]_[expected]`, written arrange, act, assert. Assertions record a failure and
carry on, so one run shows every failed check. `before_each()` and `after_each()` are optional
and run around every test; `after_each()` also runs after a test that failed or ran out of
frames. The runner makes a new instance of the suite for each test, so members start fresh.
Put test data in the test or in a fixture file, never in shared mutable state.

A synchronous test:

```gdscript
func test_take_damage_reduces_health() -> void:
	var health: Health = Health.new(100)
	health.take_damage(25)
	assert_eq(health.current, 75)
```

A test that needs the tree adds its nodes under `scene_root` and `await`s frames:

```gdscript
func test_mover_moves_one_step_per_frame() -> void:
	var mover: Mover = Mover.new()
	scene_root.add_child(mover)
	await frames(3)                 # three process frames; physics_frames(n) waits physics ticks
	assert_eq(mover.steps, 3)
```

`scene_root` is a node inside the tree for one test, made on first use. The runner frees it,
with everything under it, when the test ends, also when it failed. A node a test makes and
does not put under `scene_root` it must free itself (`node.free()`), as an orphan node is a
leak. `await frames(n)` returns after every node's `_process` has run n times, and
`await physics_frames(n)` after n physics ticks; with n = 0 both return at once. Either hook
may also `await`. A test that does not `await` costs no frame.

**Frame limit.** Each of `before_each()`, the test and `after_each()` may take up to
`frame_limit` process frames (default 600). Past that it fails with "did not finish within N
frames (abandoned)" and the run goes on to the next test. Set `frame_limit` in `_init()` for a
whole suite, or at the top of one test for that test.

**An abandoned test.** GDScript cannot cancel a suspended coroutine, so a test past its limit
is left where it is. The runner then frees its `scene_root` and its frame clock and lets go of
its suite instance, and a coroutine dies with its instance: in practice it never runs again.
If something else keeps the instance alive (a static variable, a node outside `scene_root`, a
connected signal) and the test was waiting on a signal of its own, it can wake later. It then
writes only to its own instance, which nobody reads, finds `scene_root` null, and is parked for
good at its next `frames()` or `physics_frames()`. A script error it causes on waking is still
caught by `run.sh` (exit 3). `selfcheck.sh` checks both cases.

## What the runner was seen to catch

Watched on 2026-12-12 by breaking each case on purpose and restoring it: a failing assertion
(exit 1), a suite that does not parse (exit 3), a script error inside a test that still printed
PASS (exit 3), and a filter that matches nothing (exit 2). `tests/support/selfcheck.sh` now
checks these on every CI run: a test past its frame limit (exit 1), a script error after an
`await` (exit 3), a file that does not extend the base class (exit 1), a filter that matches
nothing (exit 2), and both filter forms (exit 0). Since 2026-12-12 `run.sh` also fails a run
(exit 3) on three engine reports that are not script errors and leave every test passing: a
signal emitted to a handler whose arguments do not fit ("Error calling from signal", ADR-0006),
a call stack past its limit ("Stack underflow" or "Stack overflow"), and objects that were never
freed ("ObjectDB instances were leaked" at exit, ADR-0005). `selfcheck.sh` checks the first and
the third with a fixture each; the call-stack case is matched but has no fixture. Its abandoned-test checks, and the
`frames`, `physics_frames`, `scene_root` and `after_each` tests in `unit/runner/`, were each
seen to fail against a `test_case.gd` or `run_tests.gd` broken on purpose on 2026-12-12. Since 2026-12-14 `selfcheck.sh` also plants a physics body left alive at exit (`tests/smoke/planted_rid_leak_fixture.gd`); Godot 4.7.2 prints "RID allocations of type ... were leaked at exit" and still exits 0, and the runner's `^ERROR:` scan fails the run (exit 3).

## Story type to test evidence

| Story type | Required evidence | Location |
|---|---|---|
| Logic | Automated unit test, must pass | `tests/unit/[system]/` |
| Integration | Integration test or a playtest document | `tests/integration/[system]/` |
| Visual/Feel | Retained screenshot and sign-off | `production/qa/evidence/` |
| UI | Retained screenshot of each screen touched | `production/qa/evidence/` |
| Config/Data | Smoke check pass | `production/qa/smoke-*.md` |

A parse check is not a run: anything the player can see is launched and photographed before
its story closes (`.claude/docs/run-and-observe.md`).

## CI

The suite runs on every push and pull request. A failed suite blocks merging. The workflow
downloads the engine from the official release and checks its SHA-512 against the release's own
list before running it.

## Known leak traps in gdUnit4 on Godot 4.7.2 (found 2026-12-14, world-structure story 008)

Run in the same process as `cell_states_world_query_test`, a suite leaks scripts at exit (27 scripts, exit 3) when it holds either:

- a helper coroutine that returns another coroutine's `await` (await inside the helper and return the value instead), or
- an inner class extending an `@abstract` class such as `LoadingTask` (put the test double in its own file under `tests/support/`).

Avoid both in new suites.
- a suite holding the place harness and also reading members of a typed knobs resource (`RenderKnobs`, `ViewKnobs`, `ShadowLook`) directly can leave those scripts in use at exit when the file runs alone (found in period-rendering story 039). Read those values through `get` and `call`, or keep the two in separate suites.
- a threaded load (`ThreadedPlaceFiles`) of a baked cell whose shader is not already held leaks one RefCounted per `#include` at exit on Godot 4.7.2 (4 for `spatial_env_baked`). Load the shader on the main thread and hold it across the load (world structure story 012). In the game the render bridge holds every listed shader from boot (period-rendering story 040).
- a suite holding the place harness and declaring its own vars typed `WorldState` or `FieldWriter` leaves `world_state.gd`, `field_writer.gd`, `load_result.gd` and `log.gd` in use at exit when the file runs alone (exit 3; found in world-structure story 014). Hold them as `Object` in the suite.
- a suite calling `PlaceBake.steps()` by class name, run after any suite that loaded a data script (`ReportEntry`, `RowSpec`, `FieldSpec`, a `Schema`, a record such as `GroundKind`; a `DataCatalog.load_all` loads them all), leaves those scripts in use at exit (exit 3; `bash tests/run.sh nav`, found in world queries story 029b). Alone, or with the order reversed, it is clean; reading `PlaceBake.ORDER` or calling `PlaceBake.check_order` by class name is clean too. Reach the bake through its loaded script and hold it as `Object` (`var bake: Object = load("res://tools/place/bake/place_bake.gd")`, then `bake.call("steps")`), as `place_bake_nav_step_test.gd` does.
- a suite that boots App and reads `services.world` through the typed `Services` field (`(services.world as Object).get(...)`) leaves 32 scripts in use at exit when the file runs alone (exit 3; found in world queries story 014, `app_stage_9_world_query_test.gd`). Reading it as `services.get(&"world")` is clean. Reach World structure through `get` in such a suite.
- the typed `services.world` read above is not only a gdUnit trap: a run-and-observe scene's root script that calls World structure's methods through `services.world` (`services.world.held_place_name()`) left `log_sink.gd`, `log.gd`, `field_writer.gd`, `load_result.gd`, `world_state.gd` and `world_tuning.gd` in use at exit, with `8 ObjectDB instances were leaked` (`--verbose`: the 6 GDScripts and 2 `GDScriptNativeClass` objects, no instance), while the same game run from a script that reads `services.get(&"world")` exits clean (found in world-structure story 013b, `world_structure_shot.gd`, by bisection). Read World structure through `get` and hold it as `Object` in shots and probes too.
- a `LoadingTask` that keeps resources after `DONE`. Game flow keeps the launch list for "Try again", so whatever a launch task still holds lives until quit. The warm-up kept its 14 stand-in `ShaderMaterial`s, and when the render bridge's teardown removed the global shader parameters, a windowed run printed 135 `Shader uses global parameter '...', but it was removed at some point` warnings (headless prints none: the dummy renderer has no globals). Found in world-structure story 013b by bisecting the launch tasks with `app_place_closing_probe.tscn -- --no-warm-up`. A task lets go of what it holds at `DONE` and at `abandon()`; `app_place_closing_test.gd` watches the launch close both headless and windowed.
- a module and the task files that run it naming each other's classes (`HeroesAndParty` typed in `PartyBuildTask`, which the module makes) form a script cycle; run after `party_shipped_data_test`, 21 data and record scripts stay in use at exit (exit 3; `bash tests/run.sh party`, found in heroes-and-party story 005). Each suite alone is clean. Hand the task Callables to the module's private steps instead of the module.
- the same script cycle forms whenever scripts in different files name each other's global classes, in any form: a type, `X.new()`, `X.f()`, `X.CONST`, `X.Inner` or `extends X`. Run in some orders, the loop's scripts and what they loaded stay in use at exit, while each suite alone is clean (found in place-pipeline story 084: `bash tests/run.sh place_` leaked 135 ObjectDB instances and 83 resources; `place_world_measure_test` then `render_bridge_sun_maker_place_test` reproduced the bulk, through `PlaceWorldMeasureCheck` naming `PlaceBake` while `PlaceBake.steps()` named `PlaceWorldMeasureCheck.Step`, and the last 31 instances and 23 resources came from `WorldStructure` making `LoadPlaceTask` and `LeavePlaceTask`, which typed it back). Three causes inside one file leak the same order-dependent way: a script naming its own class as a value (`Self.new()`, `Self.f()`; write `new()` or the bare name), an inner class naming its outer class (move the shared helpers into a sibling inner class, as `PlaceBakeSteps.Shared` and `PlaceSunSplit.Edges`, or into their own file, as `PlaceWorldMeasureStep`), and an `Array[Self]` local or return. Break a loop by moving the code to the side that is named (`PlaceIdList.uses_from_layout`), by handing over the parts needed instead of the object (`PlaceProbes.choose` takes chunks, bodies and shapes), or by holding the other side as `Object` and keeping a copy of each constant read, with a test holding the copies equal (`world_task_copies_test.gd`). `tools/ci/class_loop_check.gd`, run by `tools/ci/spine_check.sh`, prints every cross-file loop under `tools/` and `src/` (comments and strings cut out) and fails on a loop not on `tools/ci/class_loop_allow.txt` and on an entry there whose loop is gone. It does not look for the three one-file causes (they are all over `src/`, where the whole suite ends clean): look for them by hand when a leak depends on the order of suites.

### Never print an object that may hold a cycle (found 2026-12-14, world-state story 005)

`assert_null(x)` and other asserts print their value when they fail. When `x` is an object in a reference cycle (a deliberate break that made a writer hold its store strongly), the failure message printed the cycle without end and wrote a 5 GB log before the 300 s limit stopped the run. Compare such values to `null` with `assert_true(x == null, "...")` so a failure prints only the message.

### Read a WeakRef through a helper, not in the test's own frame (found 2026-12-14, save-and-load story 001)

`var x = ref.get_ref()` in a test function keeps `x` alive until the function returns, so a later check that the object was freed fails even when the code under test dropped it. Read each WeakRef through a small helper that returns `ref.get_ref() == null`, so no strong reference stays in the test's frame.
