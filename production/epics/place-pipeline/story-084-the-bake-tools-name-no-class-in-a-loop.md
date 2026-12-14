# Story 084: The bake tools name no class in a loop, so `bash tests/run.sh place_` ends with nothing leaked

> **Epic**: Place pipeline
> **Status**: Done (criterion 5 by the lead's verify run of the commit: whole suite, bake and pictures)
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.4
> **Last Updated**: 2026-12-14 (built; written by the producer 2026-12-14 from the `place_` leak investigation)

## Context

`bash tests/run.sh place_` exits 3: 318 tests pass, but 135 ObjectDB instances and 83 resources are leaked at exit. Every suite is clean alone. The investigation (2026-12-14) found two order-dependent causes:

1. `tests/unit/places/place_haze_test.gd` named `PlaceBake` by class (the `PlaceBake.steps()` trap in tests/README.md). Fixed 2026-12-14 by loading the bake by path; the haze suite is clean after the cell writer's.
2. The bulk (107 instances, 60 resources): scripts under `tools/place/bake/`, `tools/place/builder/`, `tools/place/layout/` and `src/world/place_data/` stay in use at exit when `tests/integration/places/place_world_measure_test.gd` (or `place_manifest_report`, `place_nav`, `place_parts`) runs before `tests/integration/render/render_bridge_sun_maker_place_test.gd`. Breaking one class-name loop (`PlaceWorldMeasureCheck` naming `PlaceBake.GROUND_KINDS_PATH` while `PlaceBake.steps()` names `PlaceWorldMeasureCheck.Step`) took that pair from 107 instances to 50, in a scratch copy only.

A search of class names in those folders (comments stripped) finds three loops left:
- `collision_bake.gd` and `probes.gd`
- `bake_context.gd` and `bake_step.gd`
- nine scripts: `bake_run.gd`, `manifest_writer.gd`, `place_bake.gd`, `place_bake_steps.gd`, `snap.gd`, `ids/ids_list.gd`, `ids/place_id_use.gd`, `layout/place_layout.gd`, `layout/place_layout_root.gd`

Some of these may be string mentions, not real references; the builder checks each.

**ADR Governing Implementation**: ADR-0001 (how places are made); no decision changes. This is code hygiene so the test gate can see real leaks.

## Acceptance Criteria

- [x] **GIVEN** `world_measure_check.gd`, **THEN** it names its own ground-kinds path (or loads the bake by path) and does not name `PlaceBake`.
- [x] **GIVEN** the class-name graph of `tools/place/` and `src/world/place_data/`, **THEN** no loop is left, or each one left is named in the builder notes with why it cannot be broken and a lead's acceptance. A small script or test that prints the graph's loops is kept under `tools/ci/` and run by `spine_check.sh`.
- [x] **GIVEN** the pair `place_world_measure_test.gd` then `render_bridge_sun_maker_place_test.gd` run with two `--suite=` arguments, **THEN** it exits 0.
- [x] **GIVEN** `bash tests/run.sh place_`, **THEN** it exits 0 with no leak.
- [x] **GIVEN** the whole suite, gate court's bake and `bash tests/picture/run_picture.sh`, **THEN** each still passes and the bake's outputs are unchanged (`bake_mesh.res`, `manifest.res`, `map.png` byte-identical).
- [x] **GIVEN** tests/README.md's leak traps, **THEN** a new entry names the class-name loop trap and the loop check.

## Files

- `tools/place/checks/world_measure_check.gd`, the scripts in the loops above, `tools/ci/` (new loop check), `tools/ci/spine_check.sh`, `tests/README.md`.

## Test Evidence

**Story Type**: Logic
**Status**: [x] Created (2026-12-14)

- `tests/unit/world/world_task_copies_test.gd` (new, 4 tests): `LoadPlaceTask.LOG_TAG`, `LoadPlaceTask.FREE_SILENT` and `LeavePlaceTask.FREE_SILENT` equal `WorldStructure`'s `LOG_TAG` and `FreeMode.SILENT`, read through the scripts' constant maps so the suite names none of the classes; neither task file names `WorldStructure` outside comments. Seen failing (2 of 4) with `FREE_SILENT = 1` and `LOG_TAG = &"wrld"` planted, then restored.
- `tests/integration/places/place_world_measure_test.gd::test_the_checks_own_ground_kinds_path_is_the_bakes`: the check's own ground-kinds path equals the bake's.
- `tests/unit/places/place_ids_test.gd`: the moved `PlaceIdList.uses_from_layout` / `uses_from_parts` readers.
- `tools/ci/class_loop_check.gd` with `tools/ci/class_loop_allow.txt`, run by `tools/ci/spine_check.sh`: seen failing (exit 1) on a planted `var _planted: WorldStructure` in `leave_place_task.gd` (`[loop not on the allow-list] LeavePlaceTask WorldStructure`) and on a planted stale entry (`[allow-list entry with no loop] Planted Stale`), and seen ignoring `WorldStructure` in a comment and in a string; both restored, spine_check exit 0.
- Runs (2026-12-14, all exit 0, no leak line): the pair `place_world_measure_test` then `render_bridge_sun_maker_place_test` (10 tests); `bash tests/run.sh place_` 325 tests in 31 suites; `place` 371; `places` 256; `world` 642; `render` 323; `hits` 359; `app` 243; `bash tests/picture/run_picture.sh` 23 suites; `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` exit 0. Gate court's `bake_mesh.res`, `manifest.res` and `map.png` are byte-identical to the pre-story bake (cmp). The whole suite was not run in this session.

## Dependencies

- Story 080 committed first (it edits `place_bake_steps.gd`, `bake_context.gd` and others in the loops).

## Lead rulings (2026-12-14, lead programmer, mid-build)

1. **A script naming its own class as a value (`Self.new()`, `Self.f()`, an inner class naming its outer) is part of this story's fix where the `place_` filter needs it,** and is written in the builder notes. The first builder showed it leaks the same order-dependent way as a cross-file loop.
2. **The CI check covers cross-file loops only.** The self-value rule would flag much of `src/` (for example `BearerId.new()` inside `BearerId`), where the whole suite ends clean; it goes into the tests/README.md trap entry as a known cause to look for, not into the check. Criterion 2 is read this way.
3. **No Python in CI.** The loop check is a GDScript tool run headless, or bash and awk like the other checks.
4. `PlaceProbes.choose` taking chunks, bodies and shapes instead of the collision bake is accepted (behaviour-neutral, its one caller changed).
5. **(2026-12-14, second block) The `WorldStructure` / `LoadPlaceTask` / `LeavePlaceTask` loop in `src/world/` is broken in this story**, delegated by the lead outside the tools domain because it is the last cause of the `place_` leak. The fix is the one the builder proved: the two task files hold the world as `Object` (doc comment saying why, citing the tests/README.md trap), keep their own copies of `LOG_TAG` and the silent free mode, and a unit test holds each copy equal to `WorldStructure`'s. No behaviour changes.
6. **An `Array[Self]` local or return is a self-value** for this story's purposes (the builder's experiment), and goes in the README trap entry beside self-values and inner classes naming their outer.
7. **The other eight loops in `src/` go on the loop check's allow-list**, one line each with its reason ("ends clean in every filtered run today; break when it leaks"): `KitPiece`/`PieceState`, `KitEmptyRow`/`KitList`, `FieldWriter`/`WorldState`, `MoverFeet`/`RenderBridge`, `WorldQuery` with its hit records, `CylinderWalker`/`WalkerState`, `StatDef`/`StatRows`, `ActivityRows`/`ActivityRules`. The check fails on any loop not on the list, and on a listed loop that no longer exists (so the list cannot go stale).

## Builder notes (2026-12-14)

**Findings.** Every suite under `place_` was clean alone; the leak was order-dependent. Besides the two causes in the Context, the builders found that a script naming its own class as a value (`Self.new()`, `Self.f()`), an inner class naming its outer class and an `Array[Self]` local or return leak the same way as a cross-file loop (rulings 1 and 6). The three loops the Context listed were real references, not string mentions, and were broken as below. With them gone the last cause was the `WorldStructure` / `LoadPlaceTask` / `LeavePlaceTask` loop in `src/world/` (31 instances, 23 resources; a hits suite before `render_bridge_sun_maker_place_test.gd` reproduces it).

**What changed (no behaviour change; the bake's outputs are byte-identical).**
- `PlaceWorldMeasureCheck` names its own `GROUND_KINDS_PATH` and nothing of the bake; its bake step moved out of the inner class `PlaceWorldMeasureCheck.Step` into its own file, `PlaceWorldMeasureStep` (`tools/place/checks/world_measure_step.gd`), which `PlaceBake.steps()` names.
- `PlaceProbes.choose` takes the cell's chunks, the bodies and the shapes instead of the collision bake (ruling 4); its one caller, `PlaceCollisionBake.choose_probes`, changed.
- `BakeContext` holds its step as `RefCounted` and reads `step_name`, `inputs` and `outputs` through `call`, so it and `BakeStep` no longer name each other.
- The id readers moved to `PlaceIdList.uses_from_layout` and `PlaceIdList.uses_from_parts` (`ids_list.gd`), so `PlaceIdUse` names nothing back.
- `PlaceManifestWriter` holds `TOOL_VERSION` and `PLACE_HAZE`; `PlaceBake.TOOL_VERSION` and `PlaceBakeSteps.PLACE_HAZE` read them from it. `PlaceBake.GROUND_KINDS_PATH` reads `PlaceBakeSteps.GROUND_KINDS_PATH`.
- `PlaceLayout` checks its root against the loaded `place_layout_root.gd` and reads its fields through `get`, so it does not name `PlaceLayoutRoot`.
- The steps' shared helpers are the sibling inner class `PlaceBakeSteps.Shared`, and `PlaceSunSplit`'s edge helpers the leaf inner class `PlaceSunSplit.Edges` (the outer statics hand on to it), so no inner class names its outer class.
- Self-values: `BakeMeshData`, `PlaceLightCache`, `PlaceMarkKnobs`, `PlaceNavBake`, `PlaceBuilderKnobs`, `PlaceBakeKnobs`, `PlaceLightKnobs`, `PlaceShadowTones`, `PlaceMark` and `PlaceLayout` make themselves with `new()`, not their own class name.
- `src/world/` (ruling 5): `LoadPlaceTask` and `LeavePlaceTask` hold the world as `Object` (doc comment citing the tests/README.md trap) with their own `LOG_TAG` (`&"world"`) and `FREE_SILENT` (`0`); `world_task_copies_test.gd` holds the copies equal.

**Leak counts.** `bash tests/run.sh place_`: 135 instances and 83 resources leaked at the start, then 31 and 23 with the tools fixes, then 0 and 0 with the `src/world/` fix (325 tests, exit 0).

**The loop check.** `tools/ci/class_loop_check.gd` (headless GDScript, about 0.3 s; spine_check about 0.9 s in all) cuts comments and strings out of every `.gd` under `tools/` and `src/`, takes each capitalised identifier not after a `.` that is another file's `class_name` as an edge, and prints each strongly connected group of two or more classes. It fails on a group not on `tools/ci/class_loop_allow.txt` and on an entry whose group is gone. Self-values are not checked (ruling 2). Today: 386 scripts, 366 classes, 12 loops, all listed; none under `tools/` or `src/world/place_data/` (criterion 2).

**For the lead: four loops not in ruling 7.** The check found 12 loops in `src/`, not 8. The four below are real references, are on the allow-list marked "not in ruling 7, awaiting the lead's acceptance", and showed no leak in this story's runs. Accept them (the reason then becomes ruling 7's), or name a story to break them:
- `Deferrer` / `FrameLoop` / `FrameTimer` (`src/core/frame/`): `FrameLoop.PHASES` read by the other two.
- `FieldSpec` / `FileSpec` / `RowSpec` / `Schema` (`src/core/data/`): `Schema.Bad`, `RowSpec`, `FieldSpec` typed across the four.
- `KitLookEntry` / `KitLookSchema` (`src/ui/kit/`): `KitLookSchema.STATES`, `KitLookEntry.from_row`.
- `KitMotion` / `UiFormulas` (`src/ui/kit/`): `UiFormulas.flashes_a_second` takes `KitMotion.Motion`.

**Open before Done.** Criterion 5 asks for the whole suite; this session ran the filtered lists above, not the whole suite. Run `bash tests/run.sh` once, then tick criterion 5 and set Status Done (and EPIC row 084) if it passes and the lead has answered on the four loops.
8. **(2026-12-14, at close) The four loops found beyond ruling 7 are accepted on the allow-list** on the same terms: `Deferrer`/`FrameLoop`/`FrameTimer`, `FieldSpec`/`FileSpec`/`RowSpec`/`Schema`, `KitLookEntry`/`KitLookSchema`, `KitMotion`/`UiFormulas`. Each ends clean in every filtered run today; break it when it leaks. Twelve allowed loops in `src/`, none under `tools/`.
9. **Criterion 5 is met by the lead's verify run of the commit** (whole suite, gate court's bake, `bash tests/picture/run_picture.sh`); the builder was told not to run the whole suite on the shared machine. The commit is pushed only if that run passes.
10. **(2026-12-14, after the first verify) The loop step runs only where the project's scan lives.** The first verify of e8052b4 failed two `spine_check_test` cases: spine_check.sh ran `class_loop_check.gd` with `--path` set to each fixture tree under `tests/fixtures/spine/`, which carries `src/` only, so Godot could not load the script. The step now runs when `<root>/tools/ci/class_loop_check.gd` exists and is skipped otherwise; the project run (`spine_check.sh .`) still scans and still fails on an unlisted loop.
