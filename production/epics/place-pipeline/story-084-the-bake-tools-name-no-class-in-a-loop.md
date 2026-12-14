# Story 084: The bake tools name no class in a loop, so `bash tests/run.sh place_` ends with nothing leaked

> **Epic**: Place pipeline
> **Status**: Ready (start after story 080 is committed; it edits the same files)
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.4
> **Last Updated**: Not started (written by the producer 2026-12-14 from the `place_` leak investigation)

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

- [ ] **GIVEN** `world_measure_check.gd`, **THEN** it names its own ground-kinds path (or loads the bake by path) and does not name `PlaceBake`.
- [ ] **GIVEN** the class-name graph of `tools/place/` and `src/world/place_data/`, **THEN** no loop is left, or each one left is named in the builder notes with why it cannot be broken and a lead's acceptance. A small script or test that prints the graph's loops is kept under `tools/ci/` and run by `spine_check.sh`.
- [ ] **GIVEN** the pair `place_world_measure_test.gd` then `render_bridge_sun_maker_place_test.gd` run with two `--suite=` arguments, **THEN** it exits 0.
- [ ] **GIVEN** `bash tests/run.sh place_`, **THEN** it exits 0 with no leak.
- [ ] **GIVEN** the whole suite, gate court's bake and `bash tests/picture/run_picture.sh`, **THEN** each still passes and the bake's outputs are unchanged (`bake_mesh.res`, `manifest.res`, `map.png` byte-identical).
- [ ] **GIVEN** tests/README.md's leak traps, **THEN** a new entry names the class-name loop trap and the loop check.

## Files

- `tools/place/checks/world_measure_check.gd`, the scripts in the loops above, `tools/ci/` (new loop check), `tools/ci/spine_check.sh`, `tests/README.md`.

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 080 committed first (it edits `place_bake_steps.gd`, `bake_context.gd` and others in the loops).
