# Story 035: Post-and-rail fences (whole or broken) follow a line on the ground, and headstones lean and sink into it, all seeded and parameterised

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

`fence(line, broken)` sets posts every 2.4 m with a seeded lean of at most 4 degrees and rails between; `broken` removes rails and posts by seed, leaving at least one gap a metre wide per 12 m; `headstone(style)` has three shapes, leaning at most 12 degrees and sunk 0.15 m.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a fence line over uneven ground, **THEN** every post stands on the ground within 0.02 m and rails join post tops within 0.05 m.
- [x] **GIVEN** `broken` 0.5, **THEN** gaps of at least 1.0 m exist, none over 4 m, and a whole fence has none.
- [x] **GIVEN** a headstone, **THEN** its lean is at most 12 degrees, its base 0.15 m below the ground and its triangles within budget; built twice with one seed they are identical.

---

## Implementation Notes

- Fence height is a scale-giver (story 036's table).

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/fence.gd, headstone.gd`
- `tests/unit/places/kit_fence_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_fence_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4458 tests, 2026-12-18)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-036-carts-wells-crates-and-shrines.md`, `story-064-look-vegetation-and-props.md`

## Lead rulings (2026-12-18, at start)

1. **Scale-giver table.** The table lives at `tools/place/data/place_scale_givers.json`, not under `assets/data/world/` (the Boot data catalog scans that folder and only the bake reads this table; story 029 hit the same wall). This story creates it with the lead's confirmed figures: door 1.2 by 2.3 m, stair riser 0.18 m and tread 0.32 m, fence 1.1 m, cart 3.0 m long, well ring 1.4 m wide, and a reader class beside the other kit knob readers. The fence reads its height from it; story 036 uses the rest. Any existing kit figure that disagrees with the table is listed in the hand-back, not changed here.
2. **Fence.** `fence(line, broken)` takes a polyline mark from the layout. Posts every `post_spacing` (2.4 m) along the ground, each seeded to lean at most `post_lean_max` (4 degrees), square-sawn and slightly tapered, sunk 0.3 m. Two rails between neighbours, joining the post tops' sides within 0.05 m, following the ground between posts as straight spans. Posts collide (a box each); rails collide as thin boxes so a walker cannot pass a whole fence; a gap is passable.
3. **Broken.** `broken` in 0 to 1 removes rails and posts by seed. For any `broken` over 0: at least one gap of 1.0 m or more in every 12 m of line, no gap over 4 m; a rail may also hang by one end (drawn, not colliding). `broken` 0 has no gap.
4. **Headstone.** `headstone(style)` at a point mark, three styles (round-topped slab, plain cross, low squared block), each a few faceted pieces, leaning at most `lean_max` (12 degrees) by seed, base 0.15 m under the ground, colliding as one box. Uses an existing stone tile; a wood tile for the fence (`timber.png` exists).
5. **Figures** in a new `tools/place/data/place_kit_prop_knobs.json` and budget rows in `place_kit_budgets.json` (triangles per post, per rail, per headstone). Chance through `seed_for` only; same seed, same bytes.
6. **Light.** These are small solid pieces: they take baked light as masonry does. If the bury test or the sun split misbehaves on a sunk base, follow story 032's `solid_share` path and say so.
7. **Proving ground.** `wood_proving` gains a whole fence along part of the path's north side, a broken one further on, and a small plot of six headstones (two of each style) under the bare trees. Keep 2.5 m clear of the picture suites' spots (the three in `place_ground_blend_picture.gd`, and the pond). One cell; the bake alone stays under 30 s of steps, reported before and after.
8. **Tests:** `tests/unit/places/kit_fence_test.gd` covers the three criteria on fixtures (a headstone test may share the file or take `kit_headstone_test.gd`), plus pins in `wood_proving_bake_test.gd`. Each seen failing.
9. **Evidence:** three retained 960x540 frames you have read yourself: the whole fence along the path, the broken fence with a gap, the headstone plot.

## Lead rulings (2026-12-18, at close)

10. **Accepted.** The kit, tests and pins are accepted as built: the fence holding its own budgets, drawn faces colliding, a cross colliding as its upright, posts only removed where the gap rule allows.
11. **The fence's wood was changed by the lead.** `timber.png` drew a bright orange fence. A new drawn tile, `weathered_timber.png` (grey-brown, from `ground_tiles.py`), is the fence's tile in the knobs; `timber.png` is untouched because `gate_court`'s signed stills use it. The three frames were re-shot from a fresh bake and the lead read 01 and 03.
12. **Bake time.** The wood measures 29 to 30 s of steps with the props (27 s before). The wood is full: its line is 35 s from now, and no further story adds to it. Story 036's props get their own small proving place.
13. **Scale-giver disagreements** (house door 1.0 by 2.1 m and mechanism door clear 1.0 by 2.0 m against the table's 1.2 by 2.3 m; stair going 0.5 m against a tread of 0.32 m) are a follow-up for story 036 to settle: the table is the confirmed figure and the kits move to it, or the table records why a kit differs.
14. **Follow-ups:** the sun split cutting fence shadows into the ground costs about 1 s per 12 m of fence; frames 02 and 03 are dim under the trees.
