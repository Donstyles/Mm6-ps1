# Story 088: A worn flight's treads differ in length, and its open side, back corners and riser ends follow them

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/builder/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead from story 087 ruling 39 (b))

## Context

Story 087 wore the gate court's stair: uneven risers, nosings dished deepest in the middle, a wandering line, a battered open side. The art director's look test also asks for treads of unequal length, so a flight's outline stops reading as a ruled sawtooth from the court. `worn_stone.gd` has the knob `tread_short_max` (each tread cut short at its open end by up to that much), but story 087 kept it at 0 (ruling 39 (b)). A shorter tread needs the open side's strips, the back-corner clip (ruling 31) and the riser's open end reworked so they follow the tread's own end. Story 087's crack check (`open_edges`, ruling 40) must still find nothing.

**ADR Governing Implementation**: ADR-0001 (amendment 2026-12-14 (e): drawn within +0.015 / -0.03 m of the walked surface; a drawn riser at most 0.10 m back from the walked face), ADR-0020 (D8).

**Engine**: Godot 4.7.2 | **Risk**: LOW. Builder geometry only; the bake checks guard it.

## Acceptance Criteria

- [ ] **GIVEN** `tread_short_max` above 0 in the gate court's wear row, **THEN** each tread of the flight ends at its own length on the open side, and the open side's face, its strips and the riser's open end follow that end with no step-through gap: `open_edges` reads 0 cracks and `proxy_fit` passes.
- [ ] **GIVEN** the walked surface, **THEN** it is unchanged by the knob (the walked treads stay full length, ADR-0001 (e)), and the gate court walk test and story 017's walk shot hold their limits.
- [ ] **GIVEN** a builder test with `tread_short_max` at the knob's largest value on three seeds, **THEN** no tread is shorter than the walked tread less `tread_short_max`, every riser's open end meets the open side within the weld, and the test was seen failing with the open side left at full length.
- [ ] **GIVEN** the stills of story 087's evidence, **THEN** still 03 and after-05 are retaken and the art director signs that the flight's outline reads uneven from the court.
- [ ] **The outline reads uneven from the court, measured** (story 087 ruling 57 (d)). **GIVEN** the retaken after-05 (pose 05 of `gate_court_walk_shot.gd`), **THEN** each tread's drawn open-end corner (the outer point of the flight's sawtooth, where its nosing meets the open side) is projected through the pose's own camera by story 087 ruling 52 (b)'s method (story 087 `evidence.md`, "Pass marks, measured": a pinhole at fov 60, 1280 by 720, the eye 1.6 m over the feet on the walked surface, and a point counted only when a ray from the eye to 5 mm over it meets no drawn face). Measured against the straight line through the lowest and highest seen corner: at least 3 of the lower six treads' corners stand at least 4 px off it, and at least 3 of the seen treads above stand at least 3 px off it. Of the steps (the screen distance from one seen corner to the next), at least 3 differ from the flight's mean step by 2 px or more. `evidence.md` lists every corner and step in px, beside story 087's figures (`tread_short_max` 0), with ruling 52's nosing figures, measured the same way, recorded as figures and not as a pass mark. The art director may revise these figures before the build starts (as in story 087 ruling 52), and not after it starts. If the mark is missed at the largest `tread_short_max` that `proxy_fit` and `open_edges` allow, the figures go to the creative director before any further round of knobs or any limit is reopened.

## Files

- Change: `tools/place/builder/worn_stone.gd` (`_side`, `_end_face`, `_riser`, the back-corner clip), `tools/place/data/place_wear_knobs.json` (the gate court row's `tread_short_max`).
- Tests: `tests/unit/places/place_builder_wear_test.gd`.

## Test Evidence

**Story Type**: Visual/Feel
**Status**: [ ] Not yet created
