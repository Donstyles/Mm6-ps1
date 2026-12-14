# Story 021: The bake writes, for every piece, the pieces and far forms seen from anywhere in it, by rays from the walkable eye samples, and reuses the table while its hash is unchanged

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story); brief rewritten 2026-12-14 against ADR-0020

## Context

Rewritten 2026-12-14 against ADR-0020, which replaces this story's first brief (visibility cells of rooms and 32 m open-air sectors, conservative). The unit is now the **piece** (one room's share of one cell, story 068), and the table is **sampled, not conservative**: rays from eye samples over the rule-25 navigation mesh mark what can be seen, openings and a 4 m guard cover the likeliest misses, and the CI picture check (story 077) and the marking mode's culling key (story 078) catch the rest. The table is one bit set a piece in `PlaceManifest.seen_bits`, with far-form columns after the piece columns (far forms themselves are story 070's; this story marks the columns from the boxes it is given).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 2 (and Decision 1's pieces); ADR-0001: How places are made (Decision 6 step 9, Decisions 12, 14, 15); ADR-0002: The rendering path (which shaders are opaque)
**ADR Decision Summary**: ADR-0020 Decision 2: the bake writes, for each piece, the pieces and far forms seen from any eye in it, by rays: opaque builder triangles occlude (parts never do; every door counts open); eye samples every `pvs_eye_step` (2 m) on the rule-25 mesh at `eye_height` and at the jump rise, plus drop columns; `pvs_rays_per_sample` (1,024) rays on a fixed seeded spiral to `view_far_max`, marking every piece box crossed and the hit piece; rays through every opening on a `pvs_opening_step` (0.25 m) grid; a `pvs_guard` (4 m) guard; far forms marked by rays continued past the bound; one bit set a piece. Not conservative: misses are caught by the CI picture check and the marking mode's culling key. Reused while its hash (occluders, room boxes, openings, rule-25 mesh) is unchanged.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0001 2026-12-12, accepted 2026-12-14; ADR-0002 2026-12-12, amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: the bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 Guidelines)
- Required: parts are never occluders; the bake's spiral is fixed in code. (ADR-0020 D2, D11)

---

## Acceptance Criteria

- [x] **GIVEN** a stacked fixture (an upper floor piece, a lower floor piece 10 m below it, opaque stone between, no opening), **WHEN** it is baked, **THEN** the lower piece is not in the upper piece's row; **AND** with a grating opening cut in the floor between them, the lower piece is in the upper piece's row.
- [x] **GIVEN** a piece behind, in turn, a stand of cut-out foliage, a water top, a glow card and a closed door part, **WHEN** it is baked, **THEN** the piece behind is seen each time (none of them occludes); **AND** behind a grounded opaque wall of the same size it is not seen.
- [x] **GIVEN** a wall with one 0.25 by 1 m arrow slit 120 m from the nearest eye sample, **WHEN** it is baked, **THEN** the piece beyond the slit is in the sample's piece's row (step 4, the opening grid).
- [x] **GIVEN** two pieces whose boxes lie 3 m apart with an opaque wall between and no ray between them, **THEN** each is in the other's row (step 5, the `pvs_guard` of 4 m); at 5 m apart they are not.
- [x] **GIVEN** a shaft whose walkable edge the rule-25 report lists as a drop deeper than `step_height`, with a side room seen only through an opening halfway down, **THEN** the drop column's samples mark the side room in the row of the shaft's piece (step 2).
- [x] **GIVEN** a piece with no eye sample (a room the party never stands in), **THEN** its row is the union of the rows of the pieces whose boxes touch it, and no row in any fixture is empty.
- [x] **GIVEN** the same sources baked twice, **THEN** `seen_bits` and `visibility_hash` are byte-identical; **AND** after moving one placement, a note or a part's settings the report says the table was reused and the bytes are unchanged; **AND** after moving one occluder triangle the table is recomputed (ADR-0020 Validation 3).
- [x] **GIVEN** a fixture of P pieces and F far-form boxes, **THEN** each row is `ceil((P + F) / 8)` bytes, far-form bit `P + i` is set exactly when a ray continued past the place's outer bound reaches far-form box `i`, and the report gives pieces, samples, rays, seen pieces per piece (median and largest), the time, and every piece seen from more than `pvs_wide_warn` of the place.
- [x] **GIVEN** the same place baked with its samples split over 1 and over 4 processes, **THEN** the merged table is byte-identical.

---

## Implementation Notes

- The knobs are `VisibilityKnobs` (ADR-0020 Decision 11). **Lead ruling needed:** ADR-0020 names `assets/data/world/world_visibility_knobs.json`, and this epic's lead ruling 15 puts bake-only figures in `tools/place/data/`. Default: the ADR's path, since `far_reach` and `far_forms_max` are read at run time checks too; the technical director may move the bake-only `pvs_*` figures.
- ADR-0020 names `tools/bake/visibility_bake.gd`; by lead ruling 2 bake steps live in `tools/place/`, so the default is `tools/place/bake/visibility_bake.gd`.
- Build order: this story needs story 068's pieces and `piece_at`, so it is built after 068 although numbered before it (the number is kept so earlier references stay valid).
- Occluders are built as static bodies on a layer of their own in the bake's own space with the same Jolt set-up as ADR-0001 Decision 14's bake rays.

---

## Out of Scope

- Hiding anything at run time: story 022.
- Far forms themselves: stories 070 and 071; `view_far`: story 072.
- The CI picture check: story 077.

---

## Files

- `tools/place/bake/visibility_bake.gd`
- `src/world/place_data/place_manifest.gd (fields `seen_bits`, `visibility_hash`)`
- `src/world/visibility_knobs.gd`
- `assets/data/world/world_visibility_knobs.json`
- `tests/unit/places/place_visibility_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_visibility_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-14, 4030 passed)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Unlocks: `story-022-drawing-follows-the-table.md`, `story-070-kingdom-layout-and-far-forms.md`, `story-072-view-far-baked-per-place.md`, `story-075-spots-over-the-creature-cap.md`, `story-077-culling-never-changes-the-picture.md`

## Lead ruling (2026-12-14, from creature-behaviour story 102)

The visibility row's bit order is fixed: piece `p` is bit `p & 7` of byte `p >> 3`. Creature activity reads it that way.

---

## Lead rulings (2026-12-14, night)

1. Jump rise: `pvs_jump_rise` is 0, because Party movement rule 8 has no jump. The eye samples are at eye height only until a jump rule exists.
2. `view_far_max` (4000) is a bake-only cap in `tools/place/data/visibility_knobs.json`, matching ADR-0020's 300 to 4,000 m range. Story 072 bakes each place's own `view_far` below it. The technical director's next ADR-0020 revision lists it.
3. Drops are found from the open edges of the walked navigation mesh, with a ray straight down, because the rule-25 report carries no drops as data.
4. The guard (seen at 3 m, not seen at 5 m) measures the piece boxes without slack.
5. The table is reused through the light cache file (`PlaceLightCache`, step `visibility`, keyed by the inputs hash), the same pattern as the light step. It is not read back from the previous manifest.
6. Ray against piece box is a plain test per box for now. If the step costs more than 3 s on gate_court, or the cold bake warns at 80 %, this story adds a grid walk.
7. No runtime visibility knobs yet: nothing in `src/` reads them. `far_reach` is 0.0 until story 070 brings far forms. It is in the inputs hash, so the table is rebaked once then. EPIC ruling 21's runtime file is created by the first story whose game code reads a figure.
8. `PieceTable.sees(a, b)` with no table, or a table of the wrong size (an older manifest), answers true for any two valid pieces, so story 022 hides nothing it cannot prove hidden. Invalid pieces give false.
9. (After part A.) A piece that sees more than `pvs_wide_warn` of the place gets a note, not a warning. In a small place, every piece seeing every other is expected. Story 077's worst-view check is where a real excess shows.
10. Part A's 10,000-call allocation test for `row_of` was never seen to fail on its own assertion. Part B watches it fail by making `row_of` allocate for one run, then puts the code back.

---

## Completion Notes

**Files.** Part A: `tools/place/bake/visibility_bake.gd` (`PlaceVisibilityBake`), `tools/place/bake/place_visibility_knobs.gd`, `tools/place/data/visibility_knobs.json`, `StepVisibility` in `tools/place/bake/place_bake_steps.gd`, the `visibility` step in `tools/place/bake/light_cache.gd`, `seen_bits` and `visibility_hash` through `place_manifest.gd` and `manifest_writer.gd`, and `sees`, `sees_far`, `row_of` and `row_byte_count` on `src/world/piece_table.gd` and `tests/support/fake_piece_table.gd`. Part B: `tests/unit/places/place_visibility_test.gd` (new), and one fix in `visibility_bake.gd`.

**Design.** Occluders are the drawn, opaque, no-part triangles, one concave shape a piece on `OCCLUDER_LAYER`. Eye samples lie on the rule-25 mesh at `pvs_eye_step`. Drop columns come from the mesh's open edges, found by a ray straight down. Each sample casts `pvs_rays_per_sample` spiral rays, turned by a `StableHash.stream_seed` angle, and then one ray through every point of each opening's grid. A ray marks the piece of the triangle it hits and every grown piece box it crosses before the hit. A ray that hits nothing marks the far-form boxes within `far_reach`. Finish: each piece sees itself, the guard pairs see each other, and an unsampled piece takes the union of the rows of the sampled pieces touching it. Samples cast in any split merge to the same table. The table is reused through `PlaceLightCache` under the inputs hash.

**Fix found by part B.** `bake()` run twice on one object kept the first run's rows, because `_resize_rows` clears only when the size changes. The ray, skip and longest-hit figures and the faults also added up across runs. A rebake after an occluder moved still marked pieces that were no longer seen. `make_samples` now starts a run: it clears the rows, the figures and `errors`. The step makes a fresh bake each time, so shipped tables were not affected. `test_a_bake_rebaked_after_an_occluder_moved_matches_a_fresh_bake` and `test_one_bake_baked_twice_gives_the_same_table_and_figures` were seen to fail before the fix.

**Tests.** `place_visibility_test.gd`: 27 tests covering all nine acceptance criteria and story 068 ruling 1, on one 1,024 m cell with slack 0.5, the shipped knobs, two-face walls and a scratch physics space freed after each test. Every test was seen to fail: 21 deliberate breaks of `visibility_bake.gd`, one behaviour at a time and each restored, each failed at least one test. Runs: the file 27/27, `place_` 506/506, `world` 662/662, `spine_check.sh` exit 0, full `tests/run.sh` 4030/4030 (exit 0, no leak line).

**Step cost.** On gate_court: 0.416 s cold, 0.278 s reused. All steps take 28.7 s cold. That is far under ruling 6's 3 s, so no grid walk.

**Rulings applied.** 1 (`pvs_jump_rise` 0), 2 (`view_far_max` 4000, bake-only), 3 (drops found by a ray down from the open edges), 4 (the guard uses unslacked boxes; tested at 3, 4.5 and 5 m), 5 (`PlaceLightCache`, step `visibility`), 6 (a plain per-box test), 7 (`far_reach` 0.0, in the hash), 8 (`sees` answers true with no table), 9 (wide pieces give a note), 10 (the `row_of` allocation test fails when `row_of` keeps a 3-byte array a call. It does not fail on a temporary per-call copy, because it measures net static memory and object count, not transient allocation).
11. (After part B.) The allocation probe measures net static memory and object counts, so a copy made and dropped within one call goes unseen. That is the project's existing pattern and is accepted here. A stricter probe would be a test-support story of its own.
