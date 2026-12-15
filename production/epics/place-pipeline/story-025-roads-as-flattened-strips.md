# Story 025: A road line becomes a flattened strip with shoulders and cross-fall, its ground kind is the road's, and a road along the sun's line warns

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

A `PlaceLine` with `shape` `road`: width, cross-fall 2 percent, shoulders blended into the field over `shoulder` metres, kind `dirt_road` or `flagstone_path`, a maximum grade (`road_grade_max`, 25 degrees) under `max_slope`. Period-rendering story 016's ruling 2: the sun stays at least 20 degrees off a place's main paths, so the bake warns of a road segment within 20 degrees of the sun's ground direction.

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

- [x] **GIVEN** a road across a hill, **THEN** the strip's width is constant within 0.05 m, its centre follows the line within 0.1 m in plan, the faces under it have the road's kind and its grade is under `road_grade_max` or the bake fails naming the stretch.
- [x] **GIVEN** the shoulders, **THEN** the ground beside the strip meets it with no step over 0.05 m.
- [x] **GIVEN** the sun yaw 10 degrees off a road segment, **THEN** the report warns naming the segment; at 25 degrees it does not.

---

## Implementation Notes

- A road under a bridge: story 020's clearance rule applies.

---

## Out of Scope

- Blends at the edge (029).

---

## Files

- `tools/place/terrain/road.gd`
- `tests/unit/places/terrain_road_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_road_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: terrain_road_test.gd (6 tests), place_terrain_road_grade_shipped_test.gd, a kinds row test in world_ground_kinds_shipped_test.gd; full run 4,234 passed, 0 failed; bake_all 3 of 3; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-029-ground-blends-and-photo-textures.md`

## Lead rulings (2026-12-15, at start)

1. **A road is a terrain shape.** A layout line whose meta gives `shape` `road` (story 023's `line_meta`) becomes a `PlaceTerrainShape` of a new kind `road`, applied to the height field after every other shape. Across the strip the ground is flat but for the cross-fall (2 percent, falling to one side, the side a knob); along it, the strip follows the field's height at the centre line, smoothed over a knob length. Beyond the strip a shoulder of `shoulder` metres blends back into the field. A road is never regraded along its length: a stretch steeper than `road_grade_max` (25 degrees) is a bake problem naming the road and the stretch's start and end along it.
2. **The strip's edges are mesh edges.** As for a cliff's foot and top (story 024), corners near each strip edge are moved onto it, and squares within the road's reach split to `terrain_line_step`, so the width holds within 0.05 m and the centre within 0.1 m. The faces whose middle lies inside the strip take the road's kind.
3. **`dirt_road` and `flagstone_path` join the ground kinds** in `assets/data/world/world_ground_kinds.json` and every factory copy, as `rock` did (story 024 ruling 6). A road naming any other kind is a problem.
4. **Knobs live in `place_terrain_knobs.json`**: road cross-fall, smoothing length, default shoulder, `road_grade_max` 25 (checked under Movement's `max_slope` by a shipped-data test, as `rock_deg` is), and `sun_road_clear` 20 degrees.
5. **The sun warning** uses the layout's `sun_yaw` (the same knob the light bake reads through `PlaceLightBake.sun_direction`). Each straight segment of a road whose plan direction lies within `sun_road_clear` of the sun's ground direction, either way along it, is a warning (`add_warning`) naming the road and the segment's index. It is a warning, not a failure (period-rendering story 016 ruling 2).
6. **The proving fixture gets a road.** `terrain_proving` gains a road across its hill and over its pass, so the road is baked through the real steps; the fixture's bake must keep 0 breaks of rule 25 and stay within its cell budgets. If a cell goes over, report it; do not raise the budget.

## Lead rulings (2026-12-15, at close)

7. **Builder's choices accepted:** a road needs `ground` (one of the two road kinds), `width` at least twice `terrain_line_step`, round ends, cross-fall across its nearest segment, a profile sampled every `road_step` (a new knob, 0.5 m) smoothed by a centred mean over `road_smooth_length` (16 m), a smoothstep shoulder, and a reach inside the area. Where strips overlap, the last road's kind wins.
8. **A terrain with a road and no `sun_yaw` is refused**, not quietly unchecked: a check that can be skipped by leaving a value out is not a check.
9. **Measured:** width and centre errors 0.000 m, shoulder step at most 0.0002 m, the fixture's road at most 20.1 degrees; terrain_proving bakes in 24.5 s with 0 breaks of rule 25 and its cells under budget.
10. **Follow-ups.** At a bend the inside of the turn can step where the nearest segment changes: a bent road needs a test and a fix before a place uses one (story 029 or the first place with a bent road). Where a road cuts a saddle the 1 m shoulder leaves rock banks; widen the default shoulder if a place reads badly.
