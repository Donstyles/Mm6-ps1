# Story 093: The light bake's bury test reads a face hidden inside a solid as buried, whatever stands opposite it

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started

## Context

Found by story 058. `hill_town` fails its light step with 85 errors of the form "keeps its buried corners' own light, yet (...) on it is not buried". They sit on faces hidden inside closed solids: the back of a shut house's blind window recess, the edges of its shutter block, door leaf edges, an end cap of a gate run inside its corner pier. In `light_bake.gd`, `is_buried` and `_crossings` call a ray "from behind" only if it crosses more back faces than front faces over its whole length. A ray that leaves the shutter block (+1) and then meets a hillside or the house across the street from the front (-1) sums to 0, so on rising ground or in a tight street fewer than `BURIED_BACK_SHARE` of the rays count and the face's middle reads "not buried" while its corners read buried. On flat open ground half the rays reach the sky and the test passes, which is why no proving place met it. The cause is read from the code and the positions, not yet from the rays.

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path.

---

## Acceptance Criteria

- [ ] **GIVEN** a closed block with a second closed block sunk into its face, on flat ground, facing a rising bank, and facing a wall 4 m away, **THEN** the hidden faces' corners and middles all read buried in all three settings, and the open faces all read not buried.
- [ ] **GIVEN** a point under terrain and a point just over it, on a slope, **THEN** the first reads buried and the second does not.
- [ ] **GIVEN** each of the eight existing places baked before and after, **THEN** its counts of buried and filled corners are reported side by side, and every existing test and picture suite passes unchanged.
- [ ] **GIVEN** `hill_town` as it stands in the tree, **THEN** its light step reports no "not buried" error from a face hidden inside a solid.

---

## Lead rulings (2026-12-19, at start)

1. **Confirm the cause from the rays first**, on one of the 85 faces, before changing anything. If the cause is something else, say so and fix that.
2. **The fix is in the bury test, not in a share or a threshold.** A ray's verdict must not depend on what it meets after it has left the solid it started in. The first crossing deciding, or crossings paired per closed solid, are both acceptable; the builder picks the one that keeps criterion 2 and says why. Terrain is an open surface: a point under it must still read buried.
3. **No place script changes for this story**, and `hill_town`'s files are not edited. They are another story's uncommitted work.
4. **If a proving place's counts move**, the report lists the place, the counts and one moved corner with its position, and says whether the new reading is the right one. Kept pictures must still pass; none is re-pinned without saying so.
5. **Tests:** a unit suite for criteria 1 and 2 with a fixture factory in `tests/support/factories/`, each test seen failing against the old rule.

## Lead rulings (2026-12-19, after the first builder)

6. **The new rule stands.** Crossings are paired by a running count, the ray stopping where it has left a solid it started in; solid faces are held as two scenes split by facing so two faces in one plane are both read. The light cache's `FORMAT` goes to 7. The rays showed two causes: the terrain cancelling a ray (11 faces), and coincident faces of which only one was returned (10 faces).
7. **The stricter reading exposes a third class**, in `prop_proving`, `ruin_proving`, `wood_proving` and `hill_town`: a seen face whose every corner sits inside a solid (a rail sunk in posts at both ends, a recess back), which the old rule passed only because the ground cancelled its rays. Such a face has no open neighbour to fill from, so the unfilled-corner check fails the bake.
8. **Lead decision, changing an existing check: such a corner is filled from its own face.** A corner no round filled, on a face with an open point (its centroid or an edge's midpoint, lifted as `unfilled_faults` lifts them), takes the light and `s` worked at the nearest open point of that face, the edge midpoints beside it first, then the centroid. This is a last round after `FILL_ROUNDS`, counted in the report as its own figure. The check was there so no seen face keeps a buried corner's black; this gives that face its own true light, which is what the check wanted. `unfilled_faults` stays and still fails a face the last round could not fill.
9. **Proof owed:** a unit test for the last round on the rail fixture, seen failing; the eight places bake clean; every existing test and picture suite passes, any kept picture that moves named with the reason before it is re-pinned; `hill_town`'s light step reports no "not buried" line.
10. **`hill_town_test.gd` bakes the town inside the test run and timed the run out at 1800 s.** That is story 058's to fix (the test reads the baked place as the other place tests do). For this story's gate the file is set aside by running the suites without it, and the report says so.
