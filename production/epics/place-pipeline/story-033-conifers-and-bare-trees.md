# Story 033: Pines and firs are needle-card trees, and bare many-branched trees are branching silhouettes with a one-card far version

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a fir with 7 tiers, **THEN** it has 7 needle-card rings, tapering, within its card budget; a pine's trunk is bare to two thirds of its height.
- [ ] **GIVEN** a bare tree of depth 5, **THEN** it has at least 40 branches, every branch thinner than its parent, and triangles within budget.
- [ ] **GIVEN** each far form, **THEN** it is at most 2 cards and its silhouette area is within 15 percent of the full tree seen side on.
- [ ] **GIVEN** any of them built twice with one seed, **THEN** bit-identical.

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

**Status**: [ ] Not yet created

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
