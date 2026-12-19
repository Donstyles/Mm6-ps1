# Story 094: A place sets how finely the sun split cuts it, and near relief casts no baked sun shadow where the place says so

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-19

## Context

Found by story 058. `hill_town`'s builder lays 99,122 triangles and the bake draws 674,100, against a budget of 300,000. Weld and cell cuts take it to 115,479; the sun split adds all the rest. About 264,000 of the houses' 380,000 baked triangles are on sunward faces, 113,000 of them with a longest edge of 0.18 m or less, where the rubble's relief throws a near shadow across a single edge and the split chases it down to `sun_share_least` 0.0625 m. The town wall's one shadow costs about 102,000 ground triangles and the houses' shadows about 64,000. Pieces cannot hide a hillside town from an eye above it, far forms are for other places, and `visibility_range` is forbidden (ADR-0020 Decision 3). The split's three figures are global in `place_light_knobs.json`.

**ADR Governing Implementation**: ADR-0001: How places are made (Decision 6); ADR-0002: The rendering path; ADR-0013: Performance budgets.

---

## Acceptance Criteria

- [x] **GIVEN** a place whose own knobs name `sun_share_edge`, `sun_share_step` or `sun_share_least`, **THEN** its sun split uses them, and a place that names none bakes as it did.
- [x] **GIVEN** a place whose own knobs set `sun_relief_reach` above 0, **THEN** a caster nearer than that to the lit point along the sun ray casts no baked sun shadow there, in the light step and the split alike; at 0, the default, nothing changes.
- [x] **GIVEN** a fixture of a relief wall and a far caster's shadow across ground, **THEN** with the coarse figures and the reach set, the split adds fewer vertices by a stated share, the far shadow's edge still lies within the coarse figure of its true line, and the relief's faces are not cut.
- [x] **GIVEN** `hill_town` with its own figures, **THEN** its worst eye draws at most 180,000 primitives, leaving room for pass B, and its bake is clean.
- [x] **GIVEN** the other eight places, **THEN** each bakes as before and every existing test and picture passes unchanged.

---

## Lead rulings (2026-12-19, at start)

1. **Lead decision on the look (ADR-0001 Decision 6):** the fine split stays the default and the gate court keeps it. A large open place may take a coarser shadow edge. A town's shadow edges stepping at a quarter or half a metre is right for this game's look; a tick of relief shadow on every stone is not worth six times the triangles.
2. **Where the figures live:** in the place's own layout knobs, written by the layout writer as `sun_pitch` is, read by the bake's light and split steps, and part of the light cache's inputs.
3. **`sun_relief_reach`** is one rule in one place: the sun ray toward the sun skips casters nearer than the reach. The sky and bounce rays are untouched, so a crevice still darkens.
4. **`hill_town` picks its figures by measurement**, not guess: report the primitives at two or three settings from slice or whole bakes, and take the finest that meets 180,000 at the worst eye. If no setting meets it with 40 houses, say what the floor is and stop; the lead rules on the town's size.
5. **No budget, check or global knob moves.** The budget check's 300,000 stands.
6. **Tests:** a unit suite for criteria 1 to 3 with a fixture factory, each test seen failing. `hill_town_test.gd` keeps passing.
7. **Evidence:** two retained 960x540 frames of `hill_town` under its new figures (the street inside, and the ground outside the wall on the down-sun side where the wall's shadow lies), in `production/qa/evidence/place-pipeline-story-094-sun-split/`, read by the builder: say plainly how the shadow edges look.
8. **Owed, not this story:** a way for a far cell of the same place to draw a cheaper form. Without it a place's size is bounded by the budget at its widest view. It needs an ADR.

## Lead rulings (2026-12-19, at closing)

9. **Accepted.** `PlaceSunFigures` (`tools/place/bake/sun_figures.gd`) reads `sun_share_edge`, `sun_share_step`, `sun_share_least` and `sun_relief_reach` from the place's own layout knobs; a place naming none takes the light knobs and hashes as before. The sun ray starts `sun_relief_reach` toward the sun; the sky and bounce rays, the bury test and the cavity term are untouched. The figures are part of the light cache's inputs.
10. **`hill_town` takes edge 1.5 m, step 1.0, least 1.5 m, reach 0.5 m**, measured on whole bakes: edge and least 2.0 gave 145,287 baked triangles; 1.5 gave 153,240; 1.0 gave 226,324. 1.5 is the finest measured setting under 180,000. Its budget line: worst primitives 154,066 of 300,000 (was 674,335), draw calls 77 of 1,000, held 16.3 of 512 MB (was 52.1). A finer step between 1.0 and 1.5 was not measured.
11. **The builder stopped at a usage limit before reporting; the lead reviewed the code and the gate.** The gate passed whole on this tree: 4,598 tests, every picture and the culling check, all nine places within budget. The lead saw the suite fail: with the reach ignored in the sun ray and the split reading the light knobs' figures, three of its six tests fail (the reach, the split's vertex share, the bake steps' figures); the other three test the reader and the hash, which that mutation does not touch.
12. **The frames:** the street reads as it did under the fine split; the frame outside the wall does not show the wall's shadow edge clearly (the slope reads evenly dark), so the coarser edge on open ground is not shown by eye. Owed to story 063's look pass.
13. **Ruling 8 stands as owed:** a far cell of the same place drawing a cheaper form, under an ADR, before a place much larger than `hill_town`.

## Test Evidence

**Status**: [x] Done 2026-12-19. `place_sun_figures_test.gd` (6) with `place_sun_split_fixtures.gd`; two frames in `production/qa/evidence/place-pipeline-story-094-sun-split/`.
