# Story 050: Lifts, doors and rotating bridges are parts with poses, a swept path that hits nothing, and a ridden top a party can stand on

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

ADR-0010 Decision 6: parts are server static bodies moved by their owner through `PartMover` (`body_set_state`), carrying riders. This story builds the geometry and **poses**: `builder.pose(part_id, name, transform)` records `rest` and `open` (and more) poses in `PlacePart.poses` (an addition to ADR-0001's table, see EPIC). Lift cage in a shaft (lattice, ring), door slab in a frame, a rotating bridge that turns on a pier between two landings.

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

- [x] **GIVEN** a lift, **THEN** its ridden top holds a 1.6 m disc, it is `travels = true` when its travel crosses rooms, and the bake's swept check (its shape moved from pose to pose in 0.1 m steps) meets no cell geometry except at declared openings.
- [x] **GIVEN** a rotating bridge in both poses, **THEN** its deck ends meet the landings within 0.05 m in height and 0.1 m in plan at each pose and a body riding turns with it.
- [x] **GIVEN** a door pose `open`, **THEN** the clear opening is at least 1.0 by 2.0 m and the closed pose blocks it.
- [x] **GIVEN** the test's `PartMover` moving each part through its poses, **THEN** a ray hits the body at its new place in the same call and a rider's feet follow.

---

## Implementation Notes

- System 14 (Shortcuts and mechanisms) has no GDD: poses are data, who moves them and when is story 054's stand-in and then that system.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/lift.gd, door.gd, rotating_bridge.gd`
- `tests/integration/places/mechanism_parts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/mechanism_parts_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created: mechanism_parts_test.gd (7 tests, the real PartMover and walker), place_part_poses_test.gd (8), a mechanisms test in kit_open_edges_test.gd; full run 4,321 passed, 0 failed; bake_all 4 of 4; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-045-bridges-on-piers-and-rope-bridges.md`
- Depends on: `production/epics/place-pipeline/story-046-gates-portcullis-drawbridge-geometry.md`
- Unlocks: `story-051-plates-levers-counterweights.md`, `story-054-puzzle-state-drives-parts.md`

## Lead rulings (2026-12-15, at start)

1. **Poses are baked data on `PlacePart`:** `poses`, a dictionary of name to `Transform3D` relative to the part's placed transform, `rest` always the identity. `builder.pose(part_id, name, transform)` records one; a part with no other pose keeps today's behaviour. Story 069's `travel` and `swept_box()` stay right: for a part with poses, its swept box covers every pose and the way between them (rotations sampled so no point moves more than the sweep step). Poses are not saved game state; which pose a part is in is story 054's and save's.
2. **The swept check is a bake step** on every part with poses: its collision shape moved from pose to pose in steps of at most 0.1 m (at its farthest point), shrunk by a clearance knob (0.02 m), must meet no cell collision. "Declared openings" are met by building them: the kit's lift shaft, door frame and bridge landings leave a clear gap round the part, so the shrunk shape touches nothing. A contact is a bake failure naming the part, the poses and the point.
3. **Three kit pieces** in `tools/place/kit/`: `lift.gd` (a cage of lattice and ring in a shaft, `travels` true when its travel crosses rooms, ridden top holding a 1.6 m disc), `door.gd` (a slab in a frame; `open` leaves at least 1.0 by 2.0 m clear, closed blocks it), `rotating_bridge.gd` (a deck turning on a pier between two landings, its ends meeting each landing within 0.05 m in height and 0.1 m in plan at its pose). Knobs in a new `place_kit_mechanism_knobs.json`; budgets in `place_kit_budgets.json`. All pass the kit crack and light tests.
4. **Proved in-process,** with the real `PartMover` (src/core/world_query/part_mover.gd) moving each part through its poses on collision built from a builder: a ray hits the body at its new place in the same call, and the real walker riding the lift and the turning bridge keeps its feet on them.

## Lead rulings (2026-12-15, at close)

5. **Accepted as built.** The way between two poses is a screw motion (one fixed axis), so a door swings about its hinge. The sweep tests the convex hull of the part's collision shape and ignores contacts no deeper than the 0.02 m clearance, in place of shrinking the shape: Jolt cannot test concave against concave and the engine cannot shrink a hull. The hull is never looser than the shape.
6. **Measured:** the lift floor holds a 1.92 m disc; 128 sweep steps of at most 0.1 m meet nothing; the turning bridge's ends meet each landing within 0.0000 m in height and 0.0513 m in plan; the open door leaves 1.12 by 2.20 m; a rider follows within 0.0002 m.
7. **Follow-ups, before a real place uses these pieces (story 054 or 062):** add `lift`, `door` and `rotating_bridge` to `part_id_scan.gd`'s calls; run the sweep step on a baked place with posed parts (today only `PlacePartSweep.check` is tested). gate_court's portcullis and drawbridge (story 046) gain poses then too.
