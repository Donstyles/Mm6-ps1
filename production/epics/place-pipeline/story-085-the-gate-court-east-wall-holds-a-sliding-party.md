# Story 085: The gate court's east wall holds a party sliding along it: no hitch, no stick, no walking into the wall

> **Epic**: Place pipeline
> **Status**: Ready (the cause is found first; the fix may land in the bake, the builder or the walker)
> **Layer**: Foundation (`tools/place/`, `tools/places/gate_court/`), or Core (`src/core/world_query/`) if the cause is the walker
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: Not started (written 2026-12-14 from a probe run of movement story 017's walk)

## Context

A probe run of movement story 017's walk held W into the gate court's east wall at 45 degrees and kept going. The log is kept at `production/qa/evidence/party-movement-story-017-gate-court-walk/probe-wall-overrun-run-log.txt`. With 0 blocked pieces throughout:

1. From frame 1013 to 1024 the slide is clean: x held at 83.69 to 83.692 (the face about 0.09 m out of true), z falling 0.059 m a frame.
2. It hitches at z 25.4 and z 24.1 (z speed 0.017 to 0.03 m a frame) and nearly sticks at z 23.6 (0.003 m a frame for 7 frames). Movement GDD rule 12 says a party never sticks.
3. From frame 1072 it walks into the wall. The wall is solid from x 84 to 86 (`wall_thick` 2.0), but the feet reach x 85.53, step down to y -0.35 at x 84.76 and back up, then go south to z 17.97 inside the wall.

Story 017's final walk stops its slide before z 25.4, so its evidence does not reach this.

**ADR Governing Implementation**: ADR-0001 (places are made by the pipeline; the collision bake), ADR-0010 (world queries and the cylinder walker); whichever the cause names.

## Acceptance Criteria

- [ ] **GIVEN** the probe's route, **THEN** the cause of each of the three faults is named with evidence (the collision faces under the feet at each frame, the walker's undone pieces and seam retries), and written in the Builder notes before anything changes.
- [ ] **GIVEN** a test that slides a party at 45 degrees along the gate court's whole east wall face (z 46 down to 16) in the baked collision, **THEN** x never passes the face less the body radius by more than 0.02 m, z speed never falls under half its free speed except at the corner, and the feet never leave y 0 by more than the paving's own relief. Seen failing on today's bake first.
- [ ] **GIVEN** the fix, **THEN** gate court's bake still passes its own checks (including movement story 016's world-measure check), the picture suite passes, and any change to the bake outputs is listed.
- [ ] **GIVEN** the fault class (a wall's collision open or thin where its drawn face is solid), **THEN** a bake check that would have found it is added if one can be (for example: every solid wall part's collision holds a probe cylinder pressed into it), or the Builder notes say why not.

## Files

- To be named by the cause: `tools/place/bake/collision_bake.gd`, `tools/place/builder/`, `tools/places/gate_court/place.gd`, or `src/core/world_query/cylinder_walker.gd`; a new test under `tests/integration/places/`.

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 084 (committed first; it touched the collision bake's files).
