# Story 019: A mover, its skirt and its patch together never take a point below `shadow_keep` of each light's own pass, and two broken includes fail the check

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

`cut` is at most `s` and `v_patch` at most 1 - `s`, so the product of the shadow and the patch never goes below `shadow_keep` (ADR-0002 Decision 7, "Never darker than the shadow tone"). The bound is per light: Compatibility draws the shadowed sun in a pass of its own and adds the passes as display values, so each pass keeps its own share and the pixel's sum can fall a little short. Validation 25 checks each pass on its own and proves the check can fail with two planted faults.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Validation 25, as written: rendered with the production include under Compatibility at s 0, 0.5 and 1 with the sun alone and at s 0 under the torch, a figure with its skirt at strength 0.7 and its patch at 1.0, at h 0, no ambient light and no emission. Frames A without the figure and B with it; with the sun alone each ground pixel of B is at least `to_display(shadow_keep x to_light(A))` within 1 in 255. Under the torch, S (torch hidden, no figure) and T (torch hidden, figure): the sun's pass T at least `to_display(shadow_keep x to_light(S))`; the torch's pass B - T at least `to_display(shadow_keep x to_light(A - S))`; within 2. No channel of A at 255 (a clipped pixel is reported, not judged). The whole-pixel shortfall under the torch is written down and is no more than Decision 7's worked figure for the run's `shadow_keep` plus 1 (about 5.5 in 255 at 0.30). Two fixtures must fail: (1) `v_patch` without its `(1 - s)` fails the sun line at s 1 and 0.5; (2) the patch applied twice in the dynamic light's call fails the torch's pass.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: Compatibility's pass rule (a shadowed light in a pass of its own, passes added as display values): measured (light spike, `probe6`); the real-card kit ran this check (B7) on the owner's card against an earlier whole-pixel line.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Forbidden: never darken a point past `shadow_keep` (the patch and skirt included). (ADR-0002 Guidelines)
- Test rule: a regression test is watched failing before the fix. (test-standards)

---

## Acceptance Criteria

*From ADR-0002 Validation 25:*

- [x] **GIVEN** the production include and a stand-in figure with skirt 0.7 and patch 1.0, `shadow_keep` (0.30, 0.32, 0.36), h 0, **WHEN** frames A, B, S and T are drawn at s 0, 0.5 and 1 with the sun alone and at s 0 under the torch, **THEN** every ground pixel meets its line (sun alone within 1 in 255; each pass under the torch within 2), clipped pixels are reported and not judged, and the whole-pixel shortfall under the torch is written into the evidence and is no more than Decision 7's worked figure plus 1.
- [x] **GIVEN** fixture (1), the include with `v_patch` taken without `(1 - s)`, and fixture (2), the patch applied twice in the dynamic light's call, **WHEN** the same check runs on each, **THEN** (1) fails the sun line at s 1 and 0.5 and (2) fails the torch's pass, each naming the frame and the worst pixel.

---

## Implementation Notes

- The two fixtures are copies of the include under `tests/fixtures/render/`, each with its one planted change; never a switch in the production include.
- `to_display()` is `to_light()`'s inverse, written once in `tests/support/picture_measure.gd`.
- "A patch left out of that call cannot fail this line" (the record): Criterion 16 (b)'s share under the torch (story 018) catches it.

---

## Out of Scope

- Story 018: the patch's own shape and the skirt. A real figure (ADR-0014, Blocked).

---

## Files

- `tests/picture/render_shadow_tone_bound_picture.gd`
- `tests/fixtures/render/env_ground_light_patch_without_one_minus_s.gdshaderinc`, `tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc`
- `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained frames A, B, S, T at each `s` and the run's figures in `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/` with `technical-director`'s sign-off on the figures in its `evidence.md`; `tests/picture/render_shadow_tone_bound_picture.gd` passing under `bash tests/picture/run_picture.sh`, with both fixtures seen failing.

**Status**: [x] Stills, figures (`stamp.txt`) and picture test made; technical-director sign-off on the figures and art-director sign-off on the stills owed

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-018-shade-patch-and-skirt.md`
- Unlocks: none in this epic.

---

## Completion Notes

- **Built**: `tests/picture/render_shadow_tone_bound_picture.gd` (58 checks under Compatibility; 6 under Mobile, that the views draw), the two fixtures `tests/fixtures/render/env_ground_light_patch_without_one_minus_s.gdshaderinc` and `env_ground_light_patch_twice.gdshaderinc` (copies of the production include, each with its fault on lines marked `PLANTED`; the suite builds a copy of `spatial_env_baked.gdshader`'s code with the include path swapped, never a switch in the include), and in `tests/support/picture_measure.gd` `to_light()`, `to_display()` (its inverse, written once), `pass_sum_shortfall(keep)` (Decision 7's worked figure: 5.54 at 0.30, 8.23 at 0.12) and `keep_line()` (the worst pixel under `to_display(keep x to_light(reference))`, a pass as the difference of two pictures, clipped pixels counted and not judged). Unit tests `tests/unit/render/render_picture_keep_line_test.gd` (10). Story 018 ruling 4 is guarded by `tests/integration/render/render_ground_light_varyings_test.gd` (4): every `.gdshader` under `src/` and `tests/fixtures/` that includes the shared light writes `v_patch` and `v_skirt` (unshaded shaders exempt). No production shader changed; no new `class_name`.
- **Measured** (llvmpipe, Compatibility, `shadow_keep` 0.30 0.32 0.36, every pixel of a 256 by 256 top-down view judged, 0 clipped): sun alone s 1, worst 0.4 short (within 1); s 0.5, 15.2 above the line; s 0, 0.4 short. Torch at s 0: the sun's pass 0.8 short, the torch's pass 0.8 short (within 2). **Whole-pixel shortfall under the torch: 6.15 6.04 5.40 in 255**, against Decision 7's worked figure 5.54 5.30 4.87 plus 1 (the kit measured 6.21). The art-director's spot (torch, shadow and patch at s 0.5): both pass lines hold, the spot under the body shows 0.459, the darkest point of the view 0.357 (crush 0.03). Fixture (1): fails the sun line at s 1 by 51.4 in 255 (pixel (122, 121), red, drawn 66 against 117.4) and at s 0.5 by 22.0 (pixel (122, 122), green, drawn 99 against 121.0); the kit had up to 21.6. Fixture (2): fails the torch's pass at s 0 by 32.1 (pixel (125, 121), red, drawn 35 against 67.1); the kit had 17.6.
- **Dark bake (lead carry-over from stories 015 and 017)**: a hazed covered floor on a bake ramping 9 to 30 in 255, the room's haze 0.30, keep 0.12, the patch at full over the view: the patch takes 15.28 in 255 on average; the split worked with `to_light()` says 15.22, with `engine_light()` 14.46. So the sun's split keeps `to_light()` on a dark bake (residual 0.06, allowed 0.3; the two figures 0.76 apart, at least 0.5 required).
- **Seen failing first** (tests written before the helpers and fixtures existed): `bash tests/run.sh render_picture_keep_line`: `SCRIPT ERROR: Parse Error: Static function "keep_line()" not found in base "PictureMeasure".`, `BROKEN res://tests/unit/render/render_picture_keep_line_test.gd: the suite does not load`. `bash tests/picture/run_picture.sh render_shadow_tone_bound`: `SCRIPT ERROR: Parse Error: Static function "to_display()" not found in base "PictureMeasure".`, `PICTURE RUN FAILED: ... printed no 'PICTURE PASS' line`. The varyings test was seen failing on a planted fixture (`v_skirt = fk;` taken out of `spatial_test_ground_light.gdshader`): `res://tests/fixtures/render/spatial_test_ground_light.gdshader includes env_ground_light.gdshaderinc but never writes v_skirt`; restored.
- **Broken on purpose, each caught, each restored** (diffed against a backup):
  1. Production include, `v_patch` without `(1 - s)` (and the skip at s 1): `PICTURE FAIL sun alone s 1.00, B against A: ... short by 51.4 in 255`, the same at s 0.5 (22.0), the s 0.5 torch frames, `7 of 58 checks failed`.
  2. Production include, the patch twice on the torch: `PICTURE FAIL torch s 0.00, the torch's pass B - T against A - S: ... short by 32.1 in 255`, whole pixel over the worked figure, `5 of 58`.
  3. Production include, the patch left out of the sun's call: `sun alone s 0.00: the figure darkens B by only 0 in 255: the check measures nothing`, `B never comes within 3 of the line (closest 75.2 above it)`, the dark bake `the patch takes 0.00 in 255`, `6 of 58`.
  4. Production include, `engine_light()` in place of `to_light()` in the `v_lit` split (story 015's uncaught break): `PICTURE FAIL dark bake: the patch takes 14.52 in 255, the to_light() split says 15.22 (engine_light() would give 14.46): the sun's split does not keep to_light()`, and nearer the `engine_light()` figure, `4 of 58`.
  5. Fixture (2) drifting from the include (`DARKEST` 0.006): `env_ground_light_patch_twice.gdshaderinc is out of step with the production include (first at line 52 ...)`, `1 of 58`. (Breaks 1 to 4 also tripped this check for both fixtures, as they changed the include.)
  6. `keep_line()` judging clipped pixels: `test_keep_line_reports_a_clipped_pixel_and_does_not_judge_it` fails (`expected 1, got 0`; `the clipped pixel was judged: worst 45.88`).
  7. `keep_line()` ignoring the subtracted pictures: `test_keep_line_takes_a_pass_as_the_difference_of_two_pictures` fails (`expected 4.0 within 0.5, got -19.65`).
- **Stills**: `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/` (21 PNGs and `stamp.txt`, which carries the run's figures). Frames A, B at s 1, 0.5, 0 with the sun alone; A, B, S, T under the torch at s 0 and at s 0.5; the dark bake open and with the patch; the art-director's notes from stories 015, 016, 017 and 018: a full shadow on Lichen grey beside the table's Spring wood tone (`#486058`), the patch on a floor at the shadow tone (Lichen grey under the keep, `#575E54`; 0.3 m before the feet `#3C433C`, darkest channel 0.235), and the torch, a shadow and a patch meeting beside the body from the party's eye (`#B1B38D` against the whole-pixel line `#7A7E68`; darkest channel 0.553). Written only with `-- --stills`, run through godot directly: `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/render_shadow_tone_bound_picture.gd -- --stills`.
- **Runs** (all exit 0): `tests/run.sh tests/unit/render` 100 passed; `tests/run.sh tests/integration/render` 43 passed; `selfcheck.sh` passed; `spine_check.sh .`; `render_check.sh .`; `run_picture.sh` 8 suites passed (this suite 58 checks).

Lead ruling needed:
1. Fixture (1) takes out the `(1 - s)` factor AND the loop's skip at s 1 (`sun < 1.0`), which only stands for that factor. With the factor alone taken out the loop never runs at s 1, and the fixture could not fail the sun line at s 1 as Validation 25 says. Accepted as "`v_patch` without its `(1 - s)`"?
2. The suite fails when a fixture drifts from the production include (every line but the `PLANTED` ones must match). So any story that edits `env_ground_light.gdshaderinc` (020, 021) must copy both fixtures again and re-plant their faults. Accepted, or loosen to the planted lines only?
3. The dark-bake check uses keep 0.12 (the darkest place tone the record measured, Decision 7) and the mean over a bake ramp: at the run's keep 0.30 the two splits differ by about 0.5 in 255, under one 8-bit step. The margin is narrow (the swap reads 14.52 against 15.22 and 14.46); on another driver the 0.3 tolerance may need re-measuring.
4. The whole-pixel shortfall (6.15 red) sits 0.39 under its limit (5.54 + 1). The record's line, kept as written; a real card may land over it, which by the record would mean Decision 7's explanation is wrong.
5. No Spring wood `shadow_keep` exists in data (the bake derives it, ADR-0001, Blocked). The stills use the run's (0.30, 0.32, 0.36), the stand-in of stories 015 to 018. Lichen grey in full shadow shows `#565E54`, lighter and less blue-green than the table's `#486058` (not ruled). For the art-director.
6. The story asks for the technical-director's sign-off on the figures in `evidence.md`. The figures are in `stamp.txt`; `evidence.md` is left to the judges (technical-director for the figures, art-director for the stills). Status In Review.
7. Outside the story's file list: `tests/support/picture_measure.gd` (an existing shared helper, edited as the Implementation Notes direct; the write guard warned on it) and the new `tests/integration/render/render_ground_light_varyings_test.gd` (guards story 018 ruling 4). Accepted?

## Lead rulings (2026-12-14)

1. **Fixture 1 is accepted as built.** It drops both `(1 - s)` and the loop's skip at s 1 (`sun < 1.0`), because that skip exists only for that factor.
2. **Fixtures copy the include line for line, apart from their `PLANTED` lines.** This is accepted, because a drifted fixture would otherwise prove nothing about the real include. Any story that edits `env_ground_light.gdshaderinc` (020 and 021 are told so in their briefs) copies both fixtures again and plants their faults again. The suite's drift check names the first line that differs.
3. **The dark-bake check is accepted at keep 0.12 with a tolerance of 0.3.** This answers the carry-over owed by stories 015 and 017: the split keeps `to_light()`. The margin is narrow, so the tolerance is re-measured on the first real hardware run (story 027, the other renderer).
4. **The whole-pixel shortfall of 6.15 against a limit of 6.54 is accepted.** It is flagged to the fight-card stories (022 to 024): if a real card measures over the limit, Decision 7's worked figure is reopened, not the tolerance widened.
5. **Lichen grey in full shadow against the table's `#486058`** is left to the art-director, judged with the stand-in keep (0.30, 0.32, 0.36), since the real keep waits on ADR-0001.
6. **Status stays In Review.** The technical-director signs off the figures in `evidence.md` first, and the art-director signs off the stills after.
7. **Both files outside the story's list are accepted.** `tests/support/picture_measure.gd` is edited as the Implementation Notes direct. `render_ground_light_varyings_test.gd` turns story 018's ruling 4 into a test.
8. **Correction to rulings 3 and 4 (2026-12-14, after the technical director's sign-off).** Neither story 027 (Mobile on software Vulkan; the dark-bake check judges only under Compatibility) nor stories 022 to 024 run on a real card. So both re-measurements move to the owner's-machine run, the Blocked-parts row in `EPIC.md` that holds V17. Ruling 4 gains a qualifier: a miss on the real card of 0.3 or less can come from A's own 8-bit rounding, so rule that out before Decision 7's explanation is reopened. The kit's earlier real-card run (ADR-0002 B7: 6.40, 6.23, 5.75) already sits inside this story's line.
9. **Owed as a follow-up, not blocking:** the drift check skips the `PLANTED` lines, so an edit to one of those exact production lines would leave the fixture stale without failing. The check should record each planted line's production text and compare it.
10. **Complete (2026-12-14).** The technical director signed off the figures and the art-director signed off the stills, both in `evidence.md`. Ruling 5 is settled: `#486058` is not the target, because drawing it would need a blue-green keep, which art bible Section 4 rules out. The Spring wood row's target is proposed at the next art bible pass, once ADR-0001's bake derives the real keep (the art-director's guide is about `#555E56`, with blue level with red or slightly above). The art-director's other owed notes are recorded in `evidence.md`.
