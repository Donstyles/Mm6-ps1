# Story 013b: The bake runs navigation as a step, writes each cell's meshes and the manifest's classes, and drops floor sealed under a solid

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 013 built `PlaceNavBake` and `PlaceRule25Report`, but nothing in the bake calls them (story 013, Lead rulings 7 and 9). This story adds `StepNav` to `PlaceBake.ORDER` and `steps()`, writes the meshes into the cells, and drops sealed floor from the class meshes.

**ADR Governing Implementation**: ADR-0001 Decision 15 (navigation per size class), ADR-0010 Decision 12; story 013's Lead rulings.

## Acceptance Criteria

- [ ] **GIVEN** the fixture court baked, **THEN** `StepNav` runs after `collision` in `PlaceBake.ORDER`, each `PlaceCell.nav_paths` names one mesh per class, `PlaceManifest.nav_classes` lists the classes baked, and the rule-25 report lines are in `BakeReport`.
- [ ] **GIVEN** a 0.5 m closed platform on a floor, **THEN** no class mesh holds a polygon under it, and a nearest-point query at its centre returns a point outside it.
- [ ] **GIVEN** the layout's placements, **THEN** arrivals are checked by `check_arrivals` with `cannot_stand` and `wade` refused, and a refused arrival fails the bake naming its id.
- [ ] **GIVEN** the fixture court baked twice, **THEN** the nav meshes are byte-equal.
- [ ] The technical director numbers `nav` in `PlaceBake.ORDER` in ADR-0001's next revision.

## Files

- `tools/place/bake/place_bake.gd`, `tools/place/bake/place_bake_steps.gd`, `tools/place/bake/cell_writer.gd`, `tools/place/bake/nav_bake.gd`
- `tests/integration/places/place_nav_test.gd`, `tests/integration/places/place_bake_nav_step_test.gd`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 013 (Complete), story 011 (Complete), story 012 (Complete).
