# Story 033: Pines and firs are needle-card trees, and bare many-branched trees are branching silhouettes with a one-card far version

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-17

## Context

`tree_fir` (tiers of needle cards, tier count a parameter), `tree_pine` (a tall bare trunk with a top cluster) and `tree_bare(depth, thorns)`: recursive seeded branching of thin tubes, many branches (the owner's brown-fog and storm-sky references). Each has a far form of one or two cards for distant layers.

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

- [x] **GIVEN** a fir with 7 tiers, **THEN** it has 7 needle-card rings, tapering, within its card budget; a pine's trunk is bare to two thirds of its height.
- [x] **GIVEN** a bare tree of depth 5, **THEN** it has at least 40 branches, every branch thinner than its parent, and triangles within budget.
- [x] **GIVEN** each far form, **THEN** it is at most 2 cards and its silhouette area is within 15 percent of the full tree seen side on.
- [x] **GIVEN** any of them built twice with one seed, **THEN** bit-identical.

---

## Implementation Notes

- Branch collision: the trunk collides, branches under 0.1 m radius do not (a `solid` flag per tube).

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/tree_fir.gd, tree_pine.gd, tree_bare.gd`
- `tests/unit/places/kit_conifers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_conifers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4423 tests, 2026-12-17)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`, `story-064-look-vegetation-and-props.md`

## Lead rulings (2026-12-17, at start)

1. **Three kinds on the plant contract**, reusing `PlaceTreeParts` (story 032): `fir` (`tiers`, tiers of needle cards on a tapering trunk), `pine` (a tall trunk bare to two thirds, a top cluster), `bare` (`depth`, `thorns`: recursive seeded branching of thin tubes, no leaves). Files as the story lists; dispatch in `PlacePlantSpec`. Figures in `place_kit_tree_knobs.json`, budgets in `place_kit_budgets.json` (proposed: fir cards 3 a tier, at most 36; pine 16; bare 0 cards and 900 triangles at depth 5; a far form 2 cards).
2. **Far forms** are their own plant kind suffix (`fir.far`, `pine.far`, `bare.far`): one or two crossed cards with a silhouette tile. The 15 percent rule is measured in a unit test by rasterising the full tree's side-on triangles (cards counted by their tile's alpha coverage, a knob per tile) against the far card's covered area. Silhouette tiles are original procedural images from a script in `tools/art/` (as `bark_tiles.py`), needle and bare-branch tiles too if none exist.
3. **Collision:** trunks collide; branches under 0.1 m radius do not (story 032's flag). A bare tree's thorns are drawn only.
4. **A new test-only place `wood_proving`** (`tools/places/wood_proving/place.gd`, `assets/places/wood_proving/` layout and ids, `test_only` as the other proving places): one small cell of gently rolling ground with a path. Story 032's stand of nine moves here out of `terrain_proving` (which returns to its baseline: no plants), and this story adds a few firs, pines and bare trees, near and as far forms. `terrain_trees_bake_test.gd` and `kit_trees_shot.gd` follow the stand to the new place. Keep its cold bake under 30 s on a normal day and say what it took.
5. **Evidence:** three frames of `wood_proving` in `production/qa/evidence/place-pipeline-story-033-conifers-and-bare-trees/`: a fir and pine group, a bare tree against the sky (the owner's brown-fog and storm-sky references are the mood, `design/art/reference/`), and far forms behind near trees. Read them and say honestly what is wrong.
6. **Bit-identical** by bytes for each kind built twice with one seed; another name differs.

## Lead rulings (2026-12-17, after the first hand-back)

7. **The bare tree must read as many-branched at 10 m.** Twigs get a floor on thickness so no branch is thinner than 4 cm, and they grow longer. Four boughs if the triangle budget allows; the depth budgets may rise by up to 30 % with the new figures listed. Re-fit `far_width` afterwards. Frame 02 is re-shot with the bare tree alone against the sky, no other tree in front of or beside it.
8. **One cell.** `wood_proving` is 64 m and must bake to one cell. Find why the cut step makes three (most likely geometry crossing the cell border) and pull the place inside its border. Do not change the cut step.
9. **Bake time.** The 30 s line is judged on the place baked alone. After ruling 8, report the figure again. If it is still over 27 s, thin the ring (fewer trees of the kinds that already have three sizes shown) rather than touching any bake step.
10. **The root fault is fixed at its cause**, in `PlaceTreeParts._roots`, with a regression test seen failing on the two known cases (`great_oak` with place seed 3333, the small fir with seed 2424). The dodge (seed and name chosen to avoid it) is removed. If the fix changes the bytes of story 032's trees, say so and list any pinned figure that moves.
11. **Pine far form within 10 %.** The far width follows the size, so each size's ratio is inside 0.90 to 1.10. Print the final ratios for all three kinds and sizes in the hand-back.
12. **Frames.** The path must be visible in frame 01 (a darker ground material along it is enough). Far forms in frame 03 are shot from at least 45 m. Story 032's three stills are re-shot from `wood_proving`. Flat pine clumps and plate-like fir tiers are noted for look story 064 and are not fixed here.

## Lead rulings (2026-12-17, after the second hand-back)

Ruling 8 is done (two plants crossed the border; the layout moved them; the test now holds one cell). Ruling 10 named one fault; there are two.

13. **Root fault (small fir, seed 2424).** A root gets one extra ring where it leaves the trunk surface, so the stretch that crosses open air has open corners of its own. The triangle budgets rise by exactly what this costs: 6 triangles a root, per size, with the new figures listed. No change to `PlaceBuilder`. Regression test: the small fir under the names `fir_d`, `fir_small` and `little_fir` with seed 2424, seen failing first.
14. **Branch cap fault (`great_oak`, seed 3333).** The flat start cap of a branch, which sits inside the trunk, becomes a short pointed nose (one point of radius 0 behind the start) so its faces fill from the side strips. The bury test is not changed in this story; its tie at exactly half is written down as a follow-up. Regression test: the oak at its old place (ring radius 26 m, seed 3333) built through the light step in a test fixture, seen failing first. If the nose does not cure it, hand back with the measurement rather than touching the bake step.
15. **Bytes.** Rulings 13 and 14 change story 032's tree bytes. That is accepted. All six stills (032's three and 033's three) are re-shot after rulings 7, 13 and 14, and the dodge (seed 2424, the name `young_fir`) is removed.
16. **Order for the next builder:** 13 and 14, then 7, then 11, then 9 (thin after 7 if still over 27 s alone; keep the trees frame 01 shoots), then 12 with the second builder's camera notes. Find out why the `dirt_road` ground draws no differently and fix it if the cause is in the place or its materials; if it is in a bake step, report it.

## Lead rulings (2026-12-17, at close)

17. **Accepted.** Rulings 7, 8 and 10 to 16 are met. The lead read frames 01 and 02: the firs, pines and bare trees each read as their kind, the path shows, and the bare tree branches clearly, though thinner than the references.
18. **Bake time.** The place baked alone measures 27.1 to 28.7 s of steps on a machine running about 40 % slow, with about 2 s of noise. That is inside ruling 4's 30 s. Ruling 9's 27 s line was the lead's own margin and is dropped; the stand was thinned to 23 plants as ruled.
19. **Deviations accepted:** the root ring stands wholly clear of the trunk (`root_clear` 1.1, `root_knee` 2.0); the nose is on every closed tube; the great oak stands at radius 24 m and its old place lives only in the regression fixture; the road tile is set from the place script.
20. **Follow-ups:** the bury test's tie at exactly half; a per-ground-kind tile in the builder's `terrain`; what drives `sun_split_walkable` on a wood (9 to 11 s); for look story 064: fuller bare crowns, plate-like fir tiers, flat pine clumps, thin oak crowns, moiré on the path tile, the fleck at the bare tree's foot.
