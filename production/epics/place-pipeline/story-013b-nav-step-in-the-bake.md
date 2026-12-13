# Story 013b: The bake runs navigation as a step, writes each cell's meshes and the manifest's classes, and drops floor sealed under a solid

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13

## Context

Story 013 built `PlaceNavBake` and `PlaceRule25Report`, but nothing in the bake calls them (story 013, Lead rulings 7 and 9). This story adds `StepNav` to `PlaceBake.ORDER` and `steps()`, writes the meshes into the cells, and drops sealed floor from the class meshes.

**ADR Governing Implementation**: ADR-0001 Decision 15 (navigation per size class), ADR-0010 Decision 12; story 013's Lead rulings.

## Acceptance Criteria

- [x] **GIVEN** the fixture court baked, **THEN** `StepNav` runs after `collision` in `PlaceBake.ORDER`, each `PlaceCell.nav_paths` names one mesh per class, `PlaceManifest.nav_classes` lists the classes baked, and the rule-25 report lines are in `BakeReport`.
- [x] **GIVEN** a 0.5 m closed platform on a floor, **THEN** no class mesh holds a polygon under it, and a nearest-point query at its centre returns a point outside it.
- [x] **GIVEN** the layout's placements, **THEN** arrivals are checked by `check_arrivals` with `cannot_stand` and `wade` refused, and a refused arrival fails the bake naming its id.
- [x] **GIVEN** the fixture court baked twice, **THEN** the nav meshes are byte-equal.
- [ ] (Open, the technical director's: not a builder action.) The technical director numbers `nav` in `PlaceBake.ORDER` in ADR-0001's next revision.

## Files

- `tools/place/bake/place_bake.gd`, `tools/place/bake/place_bake_steps.gd`, `tools/place/bake/cell_writer.gd`, `tools/place/bake/nav_bake.gd`
- `tests/integration/places/place_nav_test.gd`, `tests/integration/places/place_bake_nav_step_test.gd`

## Test Evidence

**Status**: [x] Passing, 2026-12-13, Godot 4.7.2 headless

Files changed: `tools/place/bake/place_bake.gd` (`nav` in `ORDER` after `collision`, `StepNav` in `steps()`, `manifest_of` copies `nav_classes`, `write_cells` calls the new `write_nav`), `tools/place/bake/place_bake_steps.gd` (`StepNav`), `tools/place/bake/nav_bake.gd` (`drop_sealed`, `refused_kinds`, `save_mesh`, `empty_mesh`), `tests/integration/places/place_nav_test.gd` (the sealed-floor test), `tests/integration/places/place_bake_nav_step_test.gd` (new, 3 tests), `tests/fixtures/places/fixture_court/place_arrival_in_water.gd` (new fixture: deep water 0.05 m above the grass at the arrival). `cell_writer.gd` is not changed: the nav files are written beside the chunks in `PlaceBake.write_cells`.

- Seen failing (tests first): `place_bake_nav_step_test.gd` 0 passed, 3 failed: `line 24: nav right after collision expected 8, got -1`; `line 43: the classes baked expected [small, medium, large, huge], got []`; `line 48: cell 0_0 names one mesh a class expected 4, got 0`; `line 66: the bake fails expected anything but 0`. Sealed floor: `line 154: small: polygon 44 at (12.58333, 0.25, 10.54167) is sealed in [P: (8.0, 0.0, 8.0), S: (7.0, 5.0, 7.0)]` and `line 159: small: the nearest point to (11.5, 0.0, 11.5) is (11.5, 0.25, 11.5), inside the solid`, the same for medium and large.
- Deliberate break: `PlaceNavBake.save_mesh` without `mesh.resource_scene_unique_id = SAVED_ID`. The twice-baked test failed (`line 55: user://place_bake_nav_step/a/-1_-1/nav_small.res and .../b/-1_-1/nav_small.res are byte-equal`, every file). The engine writes a random inner id into each `.res` (probed: 5 bytes differ between two saves of one mesh; none with the id fixed). Restored: 3 passed.
- `bash tests/run.sh places`: 167 passed, 0 failed, 15 suites. `bash tools/ci/part_id_check.sh`: 0 refused. `bash tools/ci/spine_check.sh .`: exit 1 at first, only on another builder's uncommitted `src/gameplay/movement/` files; re-run after story 013c: exit 0.

Lead rulings needed (each was chosen to keep going):
- Lead ruling needed: 1. Ruling 9 says to drop polygons "under an up-facing collision triangle within the class's height". Sealed floor always has at least the class's height of headroom, or the engine would not mesh it: measured, a closed 5 m block's top is 4.75 m above the mesh centre, more than huge's 4.5 m. So the limit would drop nothing. Chosen: the nearest triangle straight above the polygon's centre, at any height, faces up. Risk: floor under a one-sided deck (a single up-facing quad with no underside) is dropped too. A box or a deck with an underside is not affected.
- Lead ruling needed: 2. The criterion's 0.5 m platform cannot fail on its own: every class is 2.0 m or taller, so no class mesh ever had floor under it. The test keeps the platform and adds a closed 5 m block, which did fail before the drop.
- Lead ruling needed: 3. The refused kinds (`cannot_stand` or `wade`) are read from `PlaceBake.GROUND_KINDS_PATH` and not from the `--ground-kinds` option, because `BakeContext` holds the kinds' ids only and `bake_context.gd` is outside this story's files.
- Lead ruling needed: 4. A floor-check fault from `PlaceNavBake` fails the bake at the `nav` step, and the rule-25 report and arrival check are skipped when there is one.

## Dependencies

- Story 013 (Complete), story 011 (Complete), story 012 (Complete).

## Lead rulings (2026-12-14)

1. A class-mesh polygon is dropped when the nearest collision triangle straight above it faces up, at any height. That is the inside of a closed solid: from inside a block, the first face above is the block's top. Under a closed deck, the first face above is the deck's underside, which faces down, so that floor is kept. A walkable deck must therefore be a closed solid. The kit contract (story 041) and bridges (story 045) build decks with an underside. A one-sided walkable quad above walkable floor is a builder fault.
2. The 0.5 m platform plus a closed 5 m block as the test's cases is accepted.
3. The refused kinds are read from `PlaceBake.GROUND_KINDS_PATH` until `BakeContext` carries the kinds' rows. Then they come from the context.
4. A floor-check fault fails the bake at the `nav` step, and the rule-25 report and arrival check are skipped. Accepted.
5. Criterion 5 (the `nav` step's number in ADR-0001) joins the technical director's ADR-0001 revision list. The story is Complete.
