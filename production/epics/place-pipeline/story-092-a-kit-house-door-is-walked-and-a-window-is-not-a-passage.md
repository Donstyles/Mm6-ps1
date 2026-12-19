# Story 092: A kit house's door is walked on baked navigation, and its windows are not measured as passages

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-19

## Context

Found by story 048 (closing rulings 14 and 15). In `ruin_proving`, a walker's line through a kit house door is on reached navigation for 6 of 13 steps and stops at the door, in the kept house as in the ruin. And an enterable kit house with windows cannot bake: world measure's passage rule fails each declared window ("passage 0.60 m wide by 0.70 m high"). Story 058 needs every house door reachable.

**ADR Governing Implementation**: ADR-0001: How places are made.

---

## Acceptance Criteria

- [x] **GIVEN** the kept enterable house of `ruin_proving` baked, **THEN** the `small` navigation class has a path from the court to a point inside the house, and the walker's line through the door is on reached navigation for every step.
- [x] **GIVEN** an enterable kit house with windows, **THEN** it bakes: a window is declared so that sight and light pass and world measure does not hold it to the passage size.
- [x] **GIVEN** a declared passage (a door or an arch) narrower or lower than the passage rule, **THEN** world measure still fails it by name.
- [x] **GIVEN** every existing place, **THEN** it bakes as before and every existing test passes unchanged.

---

## Lead rulings (2026-12-19, at start)

1. **Find the cause first.** The door may be too narrow for the small class's radius after the leaf, the jambs and the threshold; the sill may be a step over `agent_max_climb`; or the room's floor may not join the court's navigation. Say which, with figures.
2. **Fix it in the kit or the house knobs**, not by loosening navigation or world measure. If the door must widen, the house's scale-giver table and the door figures move together and the story says so. A kept house with no state lays different bytes only if the cause demands it; then the same-bytes tests are re-pinned to the new house and the report says why.
3. **A window is its own kind of opening.** The builder's opening call takes a kind (`passage`, the default, or `window`); the passage rule skips windows; visibility and light treat both alike. No existing call changes.
4. **`ruin_proving`'s kept house gets its windows back** (`windowless` off) once ruling 3 lands; the `windowless` param stays for ruins.
5. **Tests:** `ruin_proving_bake_test.gd` gains the whole door crossing and the path inside; a unit test for ruling 3 and for criterion 3. Each seen failing once.
6. **Evidence:** one retained 960x540 frame from inside the kept house looking out through the door and a window, in `production/qa/evidence/place-pipeline-story-092-house-door/`.

## Lead rulings (2026-12-19, at closing)

7. **Accepted.** The cause was two things: the 2.1 m door left 1.875 m clear after navigation's cells, under the small class's 2.0 m; and the open leaf stood in the opening, cutting 1.0 m to 0.91 m. The head is now 2.3 m (the scale-giver table's) and the open leaf stands beside the opening on the inner face. The door is walked 13 of 13 across 63 builds. 4579 tests pass.
8. **Criterion 4 is amended:** every kit house and tower door lays different bytes, 0.2 m taller, as ruling 2 allowed. One existing check moved: the roof-hole band in `kit_weathering_test.gd` now starts at the higher of `wall_height - 0.5` and the door's height, since the taller leaf's top fell inside it. Ceilings, rafters and boards are still caught.
9. **The width stays 1.0 m and the corridor is one navigation cell wide.** That is thin. Owed before a place leans on creatures entering houses: the table's 1.2 m door, which needs a 4.1 m small front, which in turn trips a false "open edges" crack between two seeded birch bark marks (0.0113 m apart). Settle the birch marks first.
10. **Windows are their own kind of opening** in the builder only; the manifest is unchanged. Tower loopholes are still declared as passages: a follow-up, and one of the four reasons the full tower fails `terrain_proving`.
11. **Look follow-ups for story 066:** the house interior is flat dark grey with a black floor and no stonework; the frame shows the leaf only edge-on.

## Test Evidence

**Status**: [x] Done 2026-12-19. `place_opening_kind_test.gd` (8), `ruin_proving_bake_test.gd` (4); one frame in `production/qa/evidence/place-pipeline-story-092-house-door/`.
