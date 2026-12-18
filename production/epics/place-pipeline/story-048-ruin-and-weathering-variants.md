# Story 048: Any piece can be kept, yielding or swallowed, changing its outline first, and a ruin never closes a route its kept form had

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Art bible growth states, shape changes before texture. `state` on every kit piece: kept (square corners, straight props and patches), yielding (growth cards climb the lower third, corners capped and rounded, joints opened, unbroken skyline), swallowed (broken skyline, a tree through a roof, roots lifting paving, plant outweighing masonry).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** one wall in three states and one seed, **THEN** the swallowed top profile's height variance is above a set bound, the kept and yielding ones below it, and the yielding skyline never drops more than 0.1 m.
- [ ] **GIVEN** yielding, **THEN** every growth card is below a third of the piece's height.
- [ ] **GIVEN** the kept and swallowed forms of a house with a door, **THEN** navigation connectivity through the opening is at least as good in the ruin, and its `opening()` is unchanged.
- [ ] **GIVEN** fallen masonry, **THEN** it collides and each state stays within the piece's budget.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/weathering.gd`
- `tests/unit/places/kit_weathering_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_weathering_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-032-broadleaf-and-birch-trees.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Depends on: `production/epics/place-pipeline/story-043-stairs-switchbacks-terraces-retaining-walls.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Depends on: `production/epics/place-pipeline/story-047-roofs-and-houses-three-sizes.md`
- Unlocks: `story-066-look-masonry-stairs-arches.md`

## Lead rulings (2026-12-18, at start)

1. **One helper, `tools/place/kit/weathering.gd` (`PlaceKitWeathering`)**, with its figures in `tools/place/data/place_kit_weathering_knobs.json`. A piece takes `params["state"]`: `kept` (the default), `yielding` or `swallowed`. With `kept` or no state, every piece lays the same bytes as today: no baked place may change.
2. **Scope.** The wall (`ashlar_wall.gd`), the roof and the house take all three states in this story. Every other piece reads `state` through `KitPiece` and refuses `yielding` or `swallowed` by a named line in `builder.check()`. The rest follow in the look stories.
3. **Yielding wall.** The skyline is the kept one, no point more than 0.1 m lower. Corner stones are capped and rounded, joints are opened by a knob, and growth cards climb from the foot to under a third of the height. The growth card's tile is drawn by a script in `tools/art/`.
4. **Swallowed wall.** The top is broken in seeded notches that take whole stones, so the top profile's height variance is above `swallowed_variance_min`; kept and yielding stay under it. Growth cards may reach the top. Fallen stones lie at the foot within `fall_reach`, solid, counted in the piece's budget.
5. **An opening never changes.** A wall's or house's `opening()` rectangle is the same in all three states. No notch cuts into the ring or the stones over it, and no fallen stone lies in a lane `door_clear_depth` deep on both sides of an opening, as wide as the opening plus a margin.
6. **Swallowed house.** A seeded share of the roof is gone, leaving a ragged hole with broken edges. The walls take the swallowed top where the roof is gone. With `params["tree"]` set to a kit tree's name, that tree stands inside and rises through the hole. Roots lifting paving are a follow-up.
7. **Wear rows.** `place_wear_knobs.json` gains `yielding` and `swallowed` rows for stairs and paving, more worn than `kept` and still passing the reader's own limits. Nothing reads them yet except the tests.
8. **New test-only place `ruin_proving`**, one cell, lean (bake under 15 s), eighth in `bake_all`: one wall in each state side by side, one of them with an arch, and a kept and a swallowed house with doors on a flat court. `fall_proving`, `terrain_proving` and `wood_proving` stay untouched.
9. **Tests.** `tests/unit/places/kit_weathering_test.gd`: criteria 1, 2 and 4, ruling 5's lane, the refusals of ruling 2, same bytes for `kept`, and one seed laying the same ruin twice. `tests/integration/places/ruin_proving_bake_test.gd`: criterion 3 on the baked navigation, a walker's path through each door and the arch in both forms.
10. **Evidence.** Three retained 960x540 frames read by the builder in `production/qa/evidence/place-pipeline-story-048-ruin-states/`: the three walls side by side, the swallowed house from outside, and from inside looking up through the roof. The outline must differ before the texture does: say plainly if the three walls read alike.
