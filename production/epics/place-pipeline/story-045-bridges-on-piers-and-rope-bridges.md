# Story 045: Stone bridges on piers span long and high, rope-and-plank bridges sag, and every deck collides on both faces and keeps its underside clear

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

`bridge_stone(from, to, width)` with arches on piers, up to 120 m long and 50 m high, piers' feet on the ground below, parapets; `bridge_rope(from, to)` with a catenary sag, planks with gaps of at most 0.1 m and rope rails; `broken` variants miss a span for shortcuts that a part later restores. Falls from a deck are charged by the visible height.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a 120 m span at 50 m height, **THEN** the bridge has arch spans each within 3,000 triangles, every pier foot on the ground within 0.05 m and the deck at most `bridge_grade_max` (8 degrees) steep.
- [x] **GIVEN** a rope bridge of 40 m with sag 3 m, **THEN** mid-deck is 3 m (plus or minus 5 percent) below the ends, plank gaps are at most 0.1 m, the deck is at least 1.2 m wide and a `small` path crosses it.
- [x] **GIVEN** a deck, **THEN** its underside collides (a ray from below is stopped), and a `broken` bridge has a gap of the declared length with no collision across it.
- [x] **GIVEN** a walk off the deck edge, **THEN** the fall height equals the visible height within 0.05 m.

---

## Implementation Notes

- None.

---

## Out of Scope

- Restoring a broken span: story 050.

---

## Files

- `tools/place/kit/bridge_stone.gd, bridge_rope.gd`
- `tests/unit/places/kit_bridges_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_bridges_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: kit_bridges_test.gd (8 tests), kit_bridges_proving_test.gd (5, in-process collision, navigation and the real walker), a bridges test in kit_open_edges_test.gd; full run 4,305 passed, 0 failed; bake_all 4 of 4; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Unlocks: `story-050-lifts-doors-rotating-bridges.md`, `story-060-high-burg-baked-and-walked.md`, `story-067-look-buildings-bridges-gates.md`

## Lead rulings (2026-12-15, at start)

1. **Two kit pieces** in `tools/place/kit/`, on the `PlaceKitPiece` pattern (story 041): `PlaceKitStoneBridge` and `PlaceKitRopeBridge`, knobs in a new `place_kit_bridge_knobs.json` (`bridge_grade_max` 8, sag, plank gap, widths, parapet), budgets in `place_kit_budgets.json` (`bridge_arch_span` 3,000 a span). A `broken` option on each leaves out a declared length.
2. **The ground below is handed in** as a Callable `ground(x, z) -> float` (a height field's `height`, or a flat one), so each pier's foot meets the ground there and is sunk below it.
3. **Stone bridges are kit masonry** (ashlar from `kit_stones`/`AshlarWall` where it serves) and must pass `kit_open_edges_test`'s crack and buried-face light checks (story 026's lesson: kit masonry is checked by baking it).
4. **Plank gaps are walked over.** A rope bridge's gaps of at most 0.1 m are not gaps the party must not cross (rule 25). If world_measure would list them, the rule becomes: a gap narrower than Movement's `body_radius` is not listed, since the body stands across it. Prove with the real walker (`CylinderWalker`) that walking the plank deck end to end never leaves the ground.
5. **Prove it in-process, not with a new baked place.** A 120 m by 50 m gorge would be a large bake; build the bridges on a builder over a handed-in ground, then weld, collision and navigation in-process as `zone_proving_test` test 3 and `terrain_water_test` do: the small path across the rope bridge, a ray from below stopped by each deck, no collision across a broken gap, and the fall from a deck's edge equal to the drawn height within 0.05 m (by the walker).

## Lead rulings (2026-12-15, at close)

6. **Built:** a stone bridge is the fewest equal spans no longer than `span_max` (26 m), arch rings from `PlaceKitArch`, every stone a closed prism; a rope bridge is a catenary deck of planks by arc length with rope rails. The `bridge_span` budget row became `bridge_arch_span` (3,000 a span) and `rope_bridge` (2,000 per 10 m) was added.
7. **Measured:** the 120 m gorge bridge is 5 spans of 1,628 to 2,048 triangles, pier feet exact, deck level; the 40 m rope bridge drops 3.000 m at mid-deck, widest plank gap 0.056 m, 1.4 m wide; falls from the broken edges match the drawn heights within 0.01 m.
8. **Ruling 4 was not needed here,** since no baked place has a rope bridge yet. When one does, world_measure may list plank gaps; the rule then is ruling 4's.
9. **Follow-ups.** The budget test and the knob-rule tests were not seen failing on their own. Bridges are not yet in any baked place (story 067 dresses them).
