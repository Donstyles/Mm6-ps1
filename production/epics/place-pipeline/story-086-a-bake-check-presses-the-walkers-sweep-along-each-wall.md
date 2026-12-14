# Story 086: A bake check slides the walker's own sweep along each solid wall, and the bake lists any wall the body passes

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/checks/`, `tools/place/bake/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: 2026-12-14 (written by the story 085 builder from lead rulings 4 and 9)

## Context

Story 085 found the gate court's east wall walked through with 0 blocked pieces. The collision was not open: rays along +x found the face unbroken. The fault was the walker's: a lift or a wall stop at a cast's exact safe fraction left the body touching, and Jolt's `cast_motion` leaves out a body the shape touches at its start. A baked chunk is one body (wall and paving together), so every later cast passed the whole chunk. Story 085 fixed the walker with the stop rule (ADR-0010 amendment of 2026-12-14, seventh).

Story 085's criterion 4 asked for a bake check that would have found that fault class: a wall's collision that a moving body gets through where its drawn face is solid. Lead ruling 4 says the check must press the walker's own sweep into each wall, not a ray (a ray check passes on the faulty bake). Lead ruling 9 moved it here.

**ADR Governing Implementation**: ADR-0001 (the bake's checks; Decision 15's world-measure step as the pattern), ADR-0010 (the walker, Decision 3, and the amendment of 2026-12-14, seventh).
**ADR status check**: ADR-0001 treated as Accepted (EPIC lead ruling 1); ADR-0010 Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM. Jolt's `cast_motion` start rule and the stepped safe fraction are the behaviours under test; the check runs headless in the bake on the baked collision in a scratch space.

## Acceptance Criteria

- [ ] **GIVEN** a baked place, **THEN** for each solid wall part's court-facing face (a builder wall call whose face is not walkable), the bake slides the party's `CylinderWalker` over `PhysicsWorldQuery`, on the cells' baked collision, along the face at 45 degrees into it, from one end to the other at the 60 Hz step and one other step length named in the knobs, and lists a line for every step where the feet pass the face less the radius by more than the slack (story 085's warped-face limit and 0.02 m), with the cell, the place and the step.
- [ ] **GIVEN** the same slide, **THEN** a STUCK event, a step whose end overlaps the collision, or a stop more than half the free speed short away from the wall's ends is listed as well.
- [ ] **GIVEN** the walker as it was before story 085 (a test double that stops at the exact safe fraction, or the pre-085 stop restored in a scratch copy), **THEN** the check lists the gate court's east wall: seen failing before it is trusted.
- [ ] **GIVEN** today's walker, **THEN** the gate court's bake lists no line, and the check's cost (walls slid, steps, seconds) is in the bake report.
- [ ] **GIVEN** the class-loop check (`tools/ci/class_loop_check.gd`), **THEN** no new loop: the check reaches the walker and the query through what `src/` exposes, and nothing in `src/` names the bake.
- [ ] **GIVEN** `fail_bake` in the check's knobs (data, not code), **THEN** a listed line fails the bake while it is true.

## Files

- New: `tools/place/checks/wall_press_check.gd`, its bake step, its knobs under `tools/place/data/`; tests under `tests/integration/places/`.
- Read: `src/core/world_query/cylinder_walker.gd`, `src/core/world_query/physics_world_query.gd`, `tests/integration/places/gate_court_walk_test.gd` (story 085's route and `_face_limit`).

## Test Evidence

**Story Type**: Logic
**Status**: [ ] Not yet created

## Dependencies

- Story 085 (the stop rule landed in the walker).
- Story 084 (the bake's class-name loops; the check must not add one).

## Notes for the builder

- "Each solid wall" must be named from the layout's builder calls, not guessed from faces: a face may be warped (`_warp_flat`) and split across chunks.
- The check is the walker's own sweep on purpose. A ray or a static overlap finds the face, and so passes on the bake that walked the party through.
- If the slide over every wall of a place is too slow for the bake, the check may sample walls, but the report must say which and how many, and the gate court's east wall is always in.
