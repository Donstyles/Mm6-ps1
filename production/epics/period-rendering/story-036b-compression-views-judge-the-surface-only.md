# Story 036b: Compression views are judged over the surface's own pixels, far masses at 30 percent haze, and a leaf card at 1 m

> **Epic**: Period rendering
> **Status**: Complete
> **Layer**: Core (`src/render/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built; stills re-taken; art director review owed)

## Context

The art director signed story 036, then found that each view's mean and pixel share are averaged over the whole 960 by 540 frame, black background included. On the surface alone, step 4's far face moves about 2.5 in 255 with no haze (over the 2.0 limit), and step 3's card has about 0.74 percent of pixels off by more than 12 (over 0.1). The leaf-card view shows about 1 texel a pixel, but a shrub card can come within 1 m. Story 036's Lead rulings of 2026-12-14 (after the sign-off) settle the fix.

## Acceptance Criteria

- [x] **GIVEN** any compression view, **THEN** the mean difference and the share of pixels off by more than 12 are taken only over pixels the surface covers (a coverage mask drawn in the same frame). The figures print the covered pixel count.
- [x] **GIVEN** a far-mass step (1 or 4), **THEN** it is judged at 30 percent haze at its nearest view (ADR-0020), and the figures print both the no-haze and the 30 percent results.
- [x] (built and measured; step 3 fails both card views and is refused for cut-out atlases, Lead ruling 1 below) **GIVEN** step 3, **THEN** a leaf card at about 1 m filling the frame is judged too. Transparent texels are left out of the block-edge contrast.
- [x] **GIVEN** the planted block-edge control, **THEN** it still fails the near wall under the masked measure.
- [x] (art director SIGNED OFF 2026-12-14) The stills are re-taken, and the art director signs or names the change. A step that now fails is reported, never loosened.

## Files

- `src/render/compression_steps.gd`, `tests/picture/render_compression_steps_picture.gd`, `production/qa/evidence/period-rendering-story-036-compression-steps/`

## Test Evidence

**Status**: [x] Created. `tests/unit/render/render_compression_steps_test.gd` 24 tests pass (8 new). `tests/picture/render_compression_steps_picture.gd` passes 42 checks after Lead ruling 1 (step 3 refused for cut-out atlases; its card views printed, not gated). Stills re-taken in `production/qa/evidence/period-rendering-story-036-compression-steps/`.

## Dependencies

- Story 036 (Complete).

## Build notes (builder, 2026-12-13)

Status **In Review**: built, stills re-taken. The first build failed step 3 under the masked measure (reported, left failing, no threshold changed); Lead ruling 1 below refuses step 3 for cut-out atlases, and the suite now passes. The art director's review of the re-taken stills is owed.

### What was built

- `src/render/compression_steps.gd`: `compare_covered(lossless, compressed, off_steps)` (mean and share off over pixels whose alpha is above 0 in either picture; prints the covered count), `block_edge_contrast(image, alpha_from, alpha_floor)` (the old suite's seam ratio, with steps between texels under `alpha_floor` in the lossless alpha left out), `far_mass_haze_reach(curve)` and the ADR-0020 constants `FAR_MASS_NEAREST` 100 m and `FAR_MASS_HAZE_LEAST` 0.30.
- `tests/picture/render_compression_steps_picture.gd`: every view's `SubViewport` has `transparent_bg` on, so the frame's own alpha is the coverage mask drawn in the same frame (probed: the surface's colours are unchanged by it; the whole-frame figures match story 036's to 4 places). Gated figures are masked; whole-frame figures print beside them. A new check fails any view other than the wall that reads every pixel covered (the mask was not drawn). Far steps: the no-haze view is printed, not gated; the 30 percent view is gated (reach from `far_mass_haze_reach(1.15)` = 245.09 m, curve 1.15, most 0.92, `haze_end` 1000 m, haze colour (0.69, 0.715, 0.655) in `CUSTOM0.gba`; the suite checks `HazeFormulas.haze_amount(100 m)` = 0.3000). Step 3: story 028's card at 2.2 m and a new 2.6 m card 1 m ahead filling the frame (about 3.9 pixels a texel), both gated; the block-edge contrast leaves out texels under the cut-out shader's own `cut_threshold` (0.42). Stills show each covered pixel at full alpha over the background colour.

### Masked figures (llvmpipe, 2026-12-13; `figures.txt`)

| Step | View | Covered pixels | Mean in 255 (under 2.0) | Off > 12 (under 0.1%) | Whole frame (mean, share) | Verdict |
|---|---|---|---|---|---|---|
| 1 BPTC | far face 100 m, no haze (printed) | 213,752 (41.23%) | 0.6907 | 0.0000% | 0.2848, 0.0000% | not gated |
| 1 BPTC | far face 100 m, 30% haze | 213,752 | 0.4547 | 0.0000% | 0.1875, 0.0000% | PASS |
| 2 BPTC | near wall 1 m | 518,400 (100%) | 0.7640 | 0.0000% | same | PASS |
| 2 BPTC | near floor | 337,424 (65.09%) | 0.6687 | 0.0000% | 0.4352, 0.0000% | PASS |
| 3 BPTC | near card 2.2 m | 35,169 (6.78%) | 1.4628 | **0.7421%** | 0.0992, 0.0503% | **FAIL** |
| 3 BPTC | leaf card 1 m filling the frame | 267,277 (51.56%) | 1.3685 | **0.5728%** | 0.7056, 0.2953% | **FAIL** |
| 4 DXT1 | far face 100 m, no haze (printed) | 213,752 | 2.4812 | 0.0351% | 1.0231, 0.0145% | not gated (over 2.0) |
| 4 DXT1 | far face 100 m, 30% haze | 213,752 | 1.6347 | 0.0000% | 0.6740, 0.0000% | PASS |
| control | planted flat 4x4 blocks, near wall | 518,400 | 6.1773 | 14.7897% | same | fails, as it must |

Block-edge contrast, step 3 (texels at alpha 0.42 or more): lossless 1.005, compressed 1.239 (every texel counted: 0.974, 1.241). The rise is not colour under alpha 0. Paving: 1.001 to 1.019 (BPTC), 1.088 (DXT1). Cut-out edge: 2.2 m card 115 flipped of 35,104 covered (band 7,833, mean 1.663); 1 m card 690 flipped of 266,518 (band 20,295, mean 2.130). Pillow, run on its own over the re-taken stills (covered = either half not the background colour), gave the same covered counts, means and shares for all nine pairs.

### Test, seen failing first

- `bash tests/run.sh render_compression_steps` with the 7 new unit tests and no code: exit 3, `Parse Error: Static function "compare_covered()" not found in base "CompressionSteps"`. Then 23 of 23 pass.
- The first masked picture run failed step 3 (both card views) and stopped with a script error (`global_shader_parameter_get` is editor-only); the haze it had set then leaked into the later views. Fixed by writing `haze_end` from `HazeFormulas.haze_end` and resetting it; the figures above are from the clean run.

### Deliberate breaks, each caught and restored (byte for byte, md5 checked)

1. `compare_covered` lost its mask (`continue` on alpha 0 in both removed): 4 unit tests failed, for example `line 215: the covered pixel count expected 50, got 100` and `line 216: the mean over the covered pixels expected 4.0 within 0.0001, got 2.0`.
2. The suite's `transparent_bg` set false: 8 of 44 checks failed, 7 of them `every pixel reads as covered, so the coverage mask was not drawn`. Without the mask the 2.2 m card passed again (whole frame 0.0503%), which is story 036's dilution.

### Runs

`bash tests/run.sh render`: 278 passed, 0 failed. `bash tests/picture/run_picture.sh render_compression_steps`: exit 1, 2 of 44 checks failed (step 3). `tools/ci/spine_check.sh` and `render_check.sh`: nothing under `src/render/` (they show findings in `src/world/`, other builders' files).

### Stills (re-taken, lossless left, compressed right, with 3x crops)

`production/qa/evidence/period-rendering-story-036-compression-steps/`: `step1_far_*`, `step1_far_haze30_*` (new), `step2_wall_*`, `step2_floor_*`, `step3_card_*`, `step3_card_1m_*` (new), `step4_far_*`, `step4_far_haze30_*` (new), `planted_wall_*`, `figures.txt`. The signed stills of story 036 were overwritten (they are in git).

### Open

(Ruled 1 below.) Lead ruling needed: step 3 (BPTC foliage atlas) now FAILS both card views under the masked measure: 0.7421 percent of covered pixels off by more than 12 at 2.2 m and 0.5728 percent at 1 m, against 0.1 percent; means 1.46 and 1.37 pass. Left failing. Rule whether step 3 is refused for this stand-in (the place goes back to fewer textures), or what else is to be judged; no threshold was changed.
(Ruled 2 below.) Lead ruling needed: pixels covered in only one picture (a cut-out edge that moved) count in the masked measure with their full difference (at 2.2 m, up to 115 of the 261 off pixels are flips). This is how the story reads ("pixels the surface covers", in either picture); say if the edge flips belong to criterion 3's printed edge figures only.
(Ruled 3 below.) Lead ruling needed: step 4 passes at 30 percent haze (1.6347) but is over 2.0 with no haze (2.4812, printed, not gated, per ruling 3). The 30 percent view depends on the haze colour, which no record gives for a far mass; the suite uses (0.69, 0.715, 0.655) and curve 1.15 from the far-camera fixture. Name the far mass's haze colour and curve if they should differ.
(Ruled 4 below.) Lead ruling needed: "transparent texels" in the block-edge contrast is read as lossless alpha under the cut-out's `cut_threshold` (0.42, texels never drawn), not alpha 0 alone.
Owed: the art director's review of the re-taken stills (sign or name the change).

## Lead rulings (2026-12-14, after 036b build)

1. Step 3 is REFUSED for cut-out foliage atlases. The measure stands and is not loosened: the foliage atlas stays uncompressed (lossless) at every step, and a place that needs more savings goes back to fewer textures. `CompressionSteps` makes it explicit (a named refusal, with the reason and the 036b figures). In the picture suite, step 3's two card views are printed and not gated, and one gated check asks that `CompressionSteps` reports step 3 refused for cut-out atlases. Story 036's step-3 criterion carries a note pointing here. Steps 1, 2 and 4 and the planted control stay gated.
2. Edge flips count in the masked measure with their full difference (the stricter reading). Kept as built.
3. The far-mass haze colour (0.69, 0.715, 0.655) and curve 1.15, from the far-camera fixture, stand.
4. "Transparent texels" means lossless alpha under the cut-out's `cut_threshold`. Accepted.

### Built (builder, 2026-12-13)

- `src/render/compression_steps.gd`: `STEP_3_CUTOUT_REFUSAL` (the reason and the 036b figures in its doc comment) and `refusal(step, kind, cutout) -> String` (empty unless refused); `takes()` answers false for any refused pair, so `plan()` never compresses a cut-out foliage atlas. The class doc's step list marks step 3 refused for cut-out atlases.
- `tests/unit/render/render_compression_steps_test.gd`: `test_step_three_is_refused_for_cut_out_foliage_atlases_and_says_why` (new); `test_each_step_takes_only_its_own_kinds` and `test_step_four_turns_only_plain_far_mass_to_dxt1` now expect the cut-out atlas left lossless. 24 of 24 pass.
- `tests/picture/render_compression_steps_picture.gd`: the step-3 case is marked refused; a gated check that `CompressionSteps.refusal(3, &"foliage_atlas", true)` is not empty and `takes()` false; both card views printed, not gated. 42 checks, PASS under `bash tests/picture/run_picture.sh render_compression_steps`. Stills and `figures.txt` re-taken; every masked figure is unchanged from the first 036b run.
- Seen failing first: the new unit test before `refusal()` existed: exit 3, `Parse Error: Static function "refusal()" not found in base "CompressionSteps"`.
- Deliberate break, caught and restored (md5 checked): `refusal()` made to answer empty for step 3 (`if false and ...`): the picture suite failed `step 3, leafcard.png as foliage_atlas: CompressionSteps does not report step 3 refused for a cut-out foliage atlas (story 036b lead ruling 1)` (1 of 42), and 3 unit tests failed (`test_each_step_takes_only_its_own_kinds`, `test_step_four_turns_only_plain_far_mass_to_dxt1`, `test_step_three_is_refused_for_cut_out_foliage_atlases_and_says_why`).
- Runs: `bash tests/run.sh render` 279 passed, 0 failed; `spine_check.sh` and `render_check.sh` report nothing under `src/render/`.

## Lead rulings (2026-12-14, after the art director's sign-off)

5. Step 4 holds only under at least 30 percent haze at 100 m. The place bake refuses step 4 for a place whose haze at 100 m is under 30 percent, and says so in its report. Owed as story 036c.
6. Each step's first real texture comes back to the art director from new stills before it ships (stand-ins are not the measure of a real mountainside).
