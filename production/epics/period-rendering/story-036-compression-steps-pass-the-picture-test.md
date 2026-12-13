# Story 036: A compression step passes only when each compressed texture's mean stays within 1 percent a channel of its lossless self and no block edge shows at the near read

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`) and the picture test
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (builder; In Review, the art director's sign-off on the stills owed)

## Context

Past a place's 192 MiB (place pipeline story 074), textures are compressed in the art director's order, least seen texel first. Import settings are per file, so a texture compressed for one place is compressed everywhere it is used, and the test shows every place that uses it. A step refused sends the place back to fewer textures.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 10; ADR-0002 amendment 2026-12-14 (third, Textures)
**ADR Decision Summary**: ADR-0020 Decision 10: `place_textures_max` 192 MiB as the engine holds them, mipmaps included, counting world tiles, atlases, prop sheets, sky and the figure sheets of every placed kind; lossless under it; past it, block compression in the art director's order (BPTC far-mass tiles; BPTC ground, rock, masonry, bark and dressed features; BPTC foliage atlases; DXT1 far-mass tiles with no cut-out); never compressed: figure sheets, the sky, interface pictures and lettering, DXT1 on any near tile, cut-out or figure; each step passes the picture test only with every mean within 1 percent a channel and no block edge at the near read.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: BPTC and DXT1 ran on llvmpipe only (ADR-0020 V5); sampling on the class's drivers is Verification Required 2, owed to the measuring epic.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `rendering/textures/vram_compression/import_s3tc_bptc` on for any place that takes a step. (ADR-0002 amendment 2026-12-14, third)

---

## Acceptance Criteria

- [x] **GIVEN** a step applied to a texture, **THEN** its mean stays within 1 percent a channel of the lossless one, or the step is refused naming the texture.
- [x] **GIVEN** the near read of each compressed ground, rock, masonry or bark tile, **THEN** no block edge shows (the picture test's near view within its threshold of the lossless picture).
- [x] **GIVEN** a foliage atlas at step 3, **THEN** its cut-out edge at the near read matches the lossless edge within the picture test's threshold.
  Note (2026-12-14): superseded by story 036b lead ruling 1: judged over the card's own pixels, step 3 is refused for cut-out foliage atlases, which stay lossless (`CompressionSteps.STEP_3_CUTOUT_REFUSAL`).
- [ ] (stills kept; art director sign-off owed; no place uses a texture yet, see below) **GIVEN** a step applied, **THEN** the test draws every place that uses the texture, and retained screenshots of lossless against compressed at the near read are in `production/qa/evidence/` with the art director's sign-off.

---

## Implementation Notes

- Steps are applied in order (1 to 4) and only past the budget; under it nothing is compressed.

---

## Build state (builder, 2026-12-13)

- `src/render/compression_steps.gd` (`CompressionSteps`, pure, static, no state): which step takes
  which kind (StringName kinds), each step's format and per-file import settings (`compress/mode` 2;
  `compress/high_quality` true for BPTC, false for DXT1), block-exact sizes (V5's 1,398,100,
  349,552 and 174,776 bytes), `plan()` taking the steps whole and in order only past the budget and
  stopping at a refused step, `judge_means()` refusing a step naming the texture, the step and the
  worst channel, and `setting_problem()` for `import_s3tc_bptc`.
- `tests/unit/render/render_compression_steps_test.gd`: 16 tests.
- `tests/picture/render_compression_steps_picture.gd` (31 checks): each stand-in is imported with
  each step's settings in a throwaway project under `user://` by a second engine process, so the
  compressed texture is the importer's own output; the lossless one is the project's import. Steps 1
  and 4: paving as a far-mass tile on a face 100 m ahead, no haze; step 2: paving as ground on a wall
  1 m ahead face on and story 028's floor; step 3: leafcard on story 028's near card. Each view is
  gated at the picture test's thresholds (mean under 2 in 255, under 0.1 percent of pixels off by
  more than 12). A planted picture with every 4 by 4 block flattened must fail the near wall (it
  does: mean 6.18, 14.8 percent), so the near read is shown able to see block edges.
- Probe (scratch project, 4.7.2, llvmpipe): `compress/mode` 2 with `high_quality` true imports
  `FORMAT_BPTC_RGBA`, byte-identical to `Image.compress(COMPRESS_BPTC)` for the opaque tile, with
  `import_s3tc_bptc` false, and a headless import leaves project.godot unchanged. With `high_quality`
  false the importer's DXT1 differs from `Image.compress(COMPRESS_S3TC)` (mean moved up to 2.0 in
  255, against 0.1), so the suite never uses `Image.compress` in place of the importer.

### Figures (llvmpipe, 2026-12-13; `figures.txt` in the evidence folder)

| Step | Texture as | Mean moved (worst channel, of 2.55) | View | Mean in 255 | Pixels off > 12 |
|---|---|---|---|---|---|
| 1 BPTC | paving, far mass | B -0.209 | far face 100 m | 0.285 | 0.000% |
| 2 BPTC | paving, ground | B -0.209 | near wall 1 m | 0.764 | 0.000% |
| 2 BPTC | paving, ground | | near floor | 0.435 | 0.000% |
| 3 BPTC | leafcard, foliage | R -0.225 | near card | 0.100 | 0.050% (115 edge pixels flipped of 35,104 covered) |
| 4 DXT1 | paving, far mass | B -1.993 | far face 100 m | 1.023 | 0.015% |

Every step passes on the stand-ins. Step 4's mean shift is 78 percent of the limit: the closest call.

### Evidence

- Seen failing: `bash tests/run.sh render_compression_steps` before `compression_steps.gd` existed:
  exit 3, "the suite does not load" (`CompressionSteps` not declared).
- Deliberate break 1: `takes()` lost its DXT1 cut-out guard (`if false and cutout:`): 2 tests failed
  (`test_each_step_takes_only_its_own_kinds`, `test_step_four_turns_only_plain_far_mass_to_dxt1`);
  restored, 16 of 16 pass.
- Deliberate break 2: the suite's compressed texture replaced by its own flattened 4 by 4 blocks:
  the near wall (mean 6.19, 15.0 percent), the near floor (2.20, 4.3 percent) and the near card
  (0.59, 2.04 percent) failed, "a block edge shows ... the step is refused"; the far faces at 100 m
  did not (a block is under a pixel there). Restored; the suite passes 31 of 31. (The first try of
  this break exposed `_flat_blocks` converting a compressed image without decompressing it; fixed.)
- Runs: `bash tests/picture/run_picture.sh render_compression_steps` PASSED (31 checks);
  `bash tests/run.sh` 2392 passed, 0 failed; `tools/ci/render_check.sh` and `spine_check.sh` exit 0.
- Stills (lossless left, compressed right; each with a 3x crop of the frame's middle, no smoothing):
  `production/qa/evidence/period-rendering-story-036-compression-steps/` `step1_far_*`,
  `step2_wall_*`, `step2_floor_*`, `step3_card_*`, `step4_far_*`, `planted_wall_*` (the control) and
  `figures.txt`. Pillow measured each pair independently: the same means and shares as the suite.

### Open

- Lead ruling needed: "within 1 percent a channel" is read as 1 percent of a channel's full range
  (2.55 in 255), not 1 percent of the lossless mean (`CompressionSteps.MEAN_SHIFT_SHARE`); the mean is
  over the top level, R, G, B and A.
- Lead ruling needed: the story's file `tests/picture/render/compression_steps_test.gd` would never be
  found by the picture runner (only `tests/picture/*_picture.gd`); built as
  `tests/picture/render_compression_steps_picture.gd`.
- Lead ruling needed: prop sheets are in no step and on no never-compress list; read as staying
  lossless (no step takes `prop_sheet`). If "dressed features" means prop sheets, step 2 takes them.
- Lead ruling needed: a refused step stops the plan (`plan()` returns `fits` false and the refused
  step), read from "a step refused sends the place back to fewer textures": the later steps are not
  tried past a refused one.
- Lead ruling needed: "the test draws every place that uses the texture" cannot be met yet: no place
  under `assets/places/` exists and no world texture is imported compressed. The suite lists every
  place source that names each texture and fails when a world texture is imported compressed with no
  case here, so the place views cannot be skipped silently once places exist; drawing a place needs
  the place loader (another epic). The stand-in views stand in, as Validation 1 allows until the gorge
  exists.
- Lead ruling needed: far-mass tiles (steps 1 and 4) are judged at their nearest read, a face 100 m
  ahead with no haze (the worst case of the step's "more than 100 m from any path, under at least 30
  percent haze"), not at the near read, which they never reach.
- Lead ruling needed: the cut-out edge (criterion 3) is gated on the whole near-card view at the
  picture threshold; the edge band alone (7,833 pixels) is printed (mean 1.67 in 255, 115 pixels
  flipped), not gated, since 0.1 percent of the band alone would refuse any change to the alpha.
- `import_s3tc_bptc` stays off in project.godot (no place takes a step; the suite fails when a world
  texture is imported compressed while it is off). project.godot was outside this story's files.
- Verification Required 2 (BPTC and DXT1 sampling on the class's drivers) stays owed to the
  measuring epic; every figure here is llvmpipe.
- Owed: the art director's sign-off on the stills.

## Out of Scope

- The budget and the never-compress check: place pipeline story 074.

---

## Files

- `tests/picture/render/compression_steps_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/picture/render/compression_steps_test.gd`, must exist and pass under the picture runner; retained screenshots and the art director's sign-off in `production/qa/evidence/`.

**Status**: [x] Created and passing (`tests/picture/render_compression_steps_picture.gd`, 31 checks; unit rules in `tests/unit/render/render_compression_steps_test.gd`, 16 tests); stills kept; art director sign-off owed

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md`
- Depends on: `production/epics/period-rendering/story-028-world-texture-import-settings.md`
- Depends on: `production/epics/place-pipeline/story-074-texture-budget-and-never-compress.md`
- Unlocks: none

## Lead rulings (2026-12-14)

1. "Within 1 percent a channel" means 1 percent of a channel's full range (2.55 in 255), over the top level, for R, G, B and A. Accepted.
2. The picture suite is `tests/picture/render_compression_steps_picture.gd`, where the runner finds it.
3. Prop sheets stay lossless. They are in no step and on no never-compress list. Place pipeline story 074 names them if that changes.
4. A refused step stops the plan, names the refused step and reports "does not fit". Accepted.
5. Criterion 4's "every place that uses the texture" waits on the place loader. The suite's list of place sources, and its failure on a world texture imported compressed with no case, stand in until then. Place pipeline story 074 draws the places when they load.
6. Far-mass tiles are judged at their nearest view, a face 100 m away with no haze. Accepted.
7. The cut-out edge is gated on the whole near-card view, and the edge band alone is printed. Accepted.
8. `import_s3tc_bptc` stays off until the first place takes a step. Story 074 turns it on.
9. Verification Required 2 (sampling on real cards) stays owed to the measuring epic.

## Lead rulings (2026-12-14, after the art director's sign-off)

1. The art director signed the stills. The story is Complete.
2. The art director found that each view's figures are averaged over black background: on the surface alone, step 4's far face moves about 2.5 in 255 with no haze, and step 3's card has about 0.74 percent of pixels off by more than 12. Story 036b judges every view only over the pixels the surface covers.
3. Far masses are judged at 30 percent haze, ADR-0020's least haze for a far mass, not with no haze. This replaces ruling 6.
4. Story 036b adds a leaf card at about 1 m, filling the frame, as the cut-out's near view.
