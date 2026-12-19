# Story 092: A kit house's door is walked on baked navigation, and its windows are not measured as passages

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started

## Context

Found by story 048 (closing rulings 14 and 15). In `ruin_proving`, a walker's line through a kit house door is on reached navigation for 6 of 13 steps and stops at the door, in the kept house as in the ruin. And an enterable kit house with windows cannot bake: world measure's passage rule fails each declared window ("passage 0.60 m wide by 0.70 m high"). Story 058 needs every house door reachable.

**ADR Governing Implementation**: ADR-0001: How places are made.

---

## Acceptance Criteria

- [ ] **GIVEN** the kept enterable house of `ruin_proving` baked, **THEN** the `small` navigation class has a path from the court to a point inside the house, and the walker's line through the door is on reached navigation for every step.
- [ ] **GIVEN** an enterable kit house with windows, **THEN** it bakes: a window is declared so that sight and light pass and world measure does not hold it to the passage size.
- [ ] **GIVEN** a declared passage (a door or an arch) narrower or lower than the passage rule, **THEN** world measure still fails it by name.
- [ ] **GIVEN** every existing place, **THEN** it bakes as before and every existing test passes unchanged.

---

## Lead rulings (2026-12-19, at start)

1. **Find the cause first.** The door may be too narrow for the small class's radius after the leaf, the jambs and the threshold; the sill may be a step over `agent_max_climb`; or the room's floor may not join the court's navigation. Say which, with figures.
2. **Fix it in the kit or the house knobs**, not by loosening navigation or world measure. If the door must widen, the house's scale-giver table and the door figures move together and the story says so. A kept house with no state lays different bytes only if the cause demands it; then the same-bytes tests are re-pinned to the new house and the report says why.
3. **A window is its own kind of opening.** The builder's opening call takes a kind (`passage`, the default, or `window`); the passage rule skips windows; visibility and light treat both alike. No existing call changes.
4. **`ruin_proving`'s kept house gets its windows back** (`windowless` off) once ruling 3 lands; the `windowless` param stays for ruins.
5. **Tests:** `ruin_proving_bake_test.gd` gains the whole door crossing and the path inside; a unit test for ruling 3 and for criterion 3. Each seen failing once.
6. **Evidence:** one retained 960x540 frame from inside the kept house looking out through the door and a window, in `production/qa/evidence/place-pipeline-story-092-house-door/`.
