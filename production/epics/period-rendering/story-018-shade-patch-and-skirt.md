# Story 018: In shade a figure keeps a soft patch at its feet, in sun a skirt widens its shadow's rim, both read from `mover_feet` and both readable as nothing when switched off

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3 (first casting figure)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Where the sun does not reach, a figure would float; so a soft dark patch is drawn at its feet. In sun the engine's soft edge is narrow round a thin body, so a soft ellipse along the sun widens the rim (ADR-0002 Decision 7; the sizes per kind are ADR-0014's). Both are applied in `light()`, never on `ALBEDO`, from the 16 by 4 `mover_feet` texture that `MoverFeet` writes. The figures that write it are Blocked (ADR-0014); here the test writes `MoverFeet` with the record's own figures (a 1.8 m figure, patch strength 0.85) under a stand-in caster.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Art bible, "Only movers move the shadows".
**Requirement**: none of this module's own. Serves `TR-feedback-009` (a creature grounded in shade) through Figures.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 7: `v_patch = (1.0 - v_sun) * strongest over the listed figures of strength * ellipse(r) * height(|dy|) * smoothstep(0.5, 0.9, n_world.y)`, ellipse `1 - smoothstep(0.3, 1.0, r)`, height `1 - smoothstep(0.05, patch_reach_h, |dy|)`, n.y signed (a ceiling takes none); `v_skirt` the strongest skirt ellipse x height x skirt strength, 0 where `v_sun` is 0 or `skirt_on` 0; in the sun's call `cut = max(v_sun * (1.0 - ATTENUATION), v_sun * v_skirt)`; `patch = mix(vec3(1.0), shadow_keep, v_patch)` multiplies the sun's lit share and each dynamic light's share. The include skips the patch's loop when `patch_on` is 0 or `s` is 1, and the skirt's when `skirt_on` is 0 or `s` is 0; the loop stops at `mover_count`. A shader that defines `NO_PATCH` has none. Validation 16 (b): with no haze, a 1.8 m figure in shade with strength 0.85 keeps 0.41 of the light (red) 0.15 m before its feet within 0.03, 1.000 at 0.60 m; 0 pixels changed where `s` is 1; under the torch the patch darkens the torch's light by the same share (red within 0.03 of 0.41 at 0.15 m).
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. The figures' patch and skirt sizes per kind (ADR-0014, Proposed) are stood in by the record's own test figures. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: a global `sampler2D` read with `texelFetch` inside `light()`'s inputs: measured (shadow spike); this is the one place a shader reads a texture in a loop.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: the shade patch in `light()`; the patch loop stops at `mover_count` and reads nothing when `shade_patch` and `shadow_skirt` are off. (ADR-0002 D7, Guidelines)
- Forbidden: never the patch on `ALBEDO`; never darken a point past `shadow_keep`. (ADR-0002 Guidelines)
- Guardrail: per pixel, with patch and skirt on, at most 64 texel reads. (ADR-0002 Performance Implications)

---

## Acceptance Criteria

*From ADR-0002 Validation 16 (b) and Decision 7 (the switches, the ceiling, the skirt only in sun):*

- [ ] **GIVEN** a stand-in caster 1.8 m tall on grounded ground with `s` 0, its patch written through `MoverFeet` at strength 0.85, no haze, **WHEN** drawn, **THEN** the floor keeps 0.41 of its light (red) 0.15 m before the feet within 0.03 and 1.000 at 0.60 m; on ground with `s` 1 the patch changes 0 pixels; under a torch the torch's added light keeps 0.41 (red) within 0.03 at 0.15 m; a ceiling over the figure takes no patch.
- [ ] **GIVEN** the same caster in sun (`s` 1) with a skirt written at strength 0.7, **WHEN** drawn, **THEN** the darkened area round the shadow is wider than with `skirt_on` 0 while the darkest point is unchanged within 0.02; on `s` 0 ground the skirt changes 0 pixels; **AND** with `shade_patch` and `shadow_skirt` both off the picture matches the no-figure-listed picture to 0 in 255.

---

## Implementation Notes

- The loop and the ellipse read the row layout of story 004 exactly; `mover_count` bounds the loop.
- The cost criterion (Validation 16 (a), the gorge walk on a real card) is Blocked with the first build; the real-card kit already measured +0.019 ms (patch) and +0.007 ms (skirt) on the owner's card.
- Signed `n_world.y` from `INV_VIEW_MATRIX * NORMAL`, as the listing writes it.

---

## Out of Scope

- Story 019: the shadow-tone bound with its failing fixtures. Figures' choice of the 16 nearest casting figures and their sizes (ADR-0014, Blocked). Validation 16 (c) in a dark covered part (Blocked; EPIC.md).

---

## Files

- `src/render/shaders/env_ground_light.gdshaderinc`
- `tests/picture/render_shade_patch_and_skirt_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-018-patch-and-skirt/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (patch in shade, patch under the torch, skirt in sun, both off) in `production/qa/evidence/period-rendering-story-018-patch-and-skirt/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_shade_patch_and_skirt_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Stills and picture test made; art-director sign-off in `evidence.md` owed

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-004-mover-feet-writes-its-rows.md`, `story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: `production/epics/period-rendering/story-019-never-past-the-shadow-tone.md`; Figures' shade (`production/epics/figures/EPIC.md`, Blocked on ADR-0014).

---

## Completion Notes

- **Built**: `env_ground_light.gdshaderinc` gains the globals (`mover_feet`, `mover_count`, `patch_on`, `skirt_on`, `patch_reach_h`), varyings `v_patch` and `v_skirt`, `feet_ellipse()`, `ground_feet(inv_view, view_pos, view_normal, sun, out patch, out skirt)` (compiled out under `NO_PATCH`), and `light()` now applies `cut = max(v_sun * (1 - ATTENUATION), v_sun * v_skirt)` and `patch` to the sun's lit share and each dynamic light's share. The patch loop is skipped when `patch_on` is 0, `s` is 1, or the surface is not up-facing; the skirt loop when `skirt_on` is 0 or `s` is 0; both stop at `mover_count` (at most 64 texel reads). `spatial_env_baked.gdshader` calls `ground_feet` in `fragment()`. The two test fixtures `spatial_test_ground_light(_vertex).gdshader` now write `v_patch` and `v_skirt` too (an unwritten varying read in `light()` drew black: found when story 017 and 015 suites failed). No new class_name.
- **Test**: `tests/picture/render_shade_patch_and_skirt_picture.gd`, 44 checks, passes under Compatibility. Patch keeps 0.406, 0.426, 0.460 of light at 0.15 m (red 0.41 within 0.03), 1.000 at 0.60 m; torch alone 0.404; sun plus torch, the torch's own pass 0.398; 0 pixels changed (patch on `s` 1, skirt on `s` 0, ceiling 0.3 m over the feet); hand-over at s 1, 0.75, 0.5, 0.25, 0: under the body red keeps 0.298, 0.406, 0.460, 0.460, 0.406 (never under 0.30, never over 0.5); skirt: look C alone 20.2 cm at 5 m and 20.5 cm at 15 m, with skirt 22.1 and 26.8 cm, one ramp (no dip), darkest point within 0.01; both off (globals, and knobs) 0 in 255 from the no-figure picture. `--sweep` prints skirt shapes.
- **Seen failing first**: the include and shader were drafted before the test (not strictly test-first; noted). The failure was recorded by stubbing the `ground_feet` call to zero: `0.15 m before the feet the floor keeps 1.000 (red), wanted 0.41 within 0.03`; `under the torch the patch keeps 1.000 (red) of its light at 0.15 m`; `s 0.50: under the body the floor keeps 0.656 (red), over 0.5: the figure floats`; `5 m: the skirt did not widen the edge (20.2 against 20.2 cm)`; `with both on the picture differs by only 0 in 255: the check measures nothing`. First draft also failed to compile (`INV_VIEW_MATRIX` is not visible in a function; now passed in).
- **Broken on purpose, each caught, restored**: patch without `(1 - s)` (`under the body the floor keeps 0.192 (red), under shadow_keep 0.30: both shadows at full`); no up-facing gate (`a ceiling took the patch: changed up to 29 in 255`); `patch_on`/`skirt_on` ignored (`patch_on and skirt_on 0 still change the picture by up to 50 in 255`); skirt term dropped from `cut` (`the skirt did not widen the edge`, darkened area equal); patch not on the torch (`under the torch the patch keeps 1.000`); loop reads column 0 only (`the patch on the sun side keeps 1.000 (red), its formula 0.851`).
- **Runs**: tests/unit/render 90 pass; tests/integration/render 39 pass; tests/unit 1336 pass; selfcheck, spine_check, render_check exit 0; `run_picture.sh` 7 suites pass. Stills in `production/qa/evidence/period-rendering-story-018-patch-and-skirt/` (written only with `--stills`, run directly: `xvfb-run godot ... -s tests/picture/render_shade_patch_and_skirt_picture.gd -- --stills`, since the runner script does not pass user args).

Lead ruling needed:
1. The skirt's size is a stand-in (ADR-0014 is Blocked): centre 1.4 m along the sun line, half along 0.98, half across 0.45, strength 0.7. The combined edge is 22.1 cm at 5 m and 26.8 cm at 15 m (look C alone 20.2 and 20.5): near the 24 cm aim, but wider at 15 m, and very sensitive to the far end of the skirt (0.03 m of size is 2 cm of edge). The test band is 21 to 28 cm. ADR-0014 must fix sizes against this.
2. Deviation from the ADR listing: the skirt also takes the up-facing gate (`smoothstep(0.5, 0.9, n.y)`), so a wall beside a figure takes no skirt. Accepted or removed?
3. The hand-over is lighter in the middle: red keeps 0.46 at s 0.25 to 0.5 against 0.30 (sun) and 0.41 (shade) at the ends, from the ADR's product form (bound `shadow_keep + a^2 s (1 - s)`). Still dark, never floating, never under `shadow_keep`; art-director to judge the ramp still.
4. Every grounded shader including the file must write `v_patch` and `v_skirt` (0.0 if none); stories 019 to 021 must do so (written in the include's header).
5. Stills: the torch still has the torch near the camera, so the floor pool is nearly white and the patch is small behind the 0.5 m body; a figure-sized box hides most of its own patch from the party's eye. Art-director to judge.
6. Art-director sign-off in `evidence.md` owed; Status stays In Review.

## Lead rulings (2026-12-14)

1. **The skirt's size stays a stand-in.** The centre is 1.4 m along the sun line, the half along 0.98, the half across 0.45, and the strength 0.7. The 21 to 28 cm test band stays. ADR-0014 (Proposed) owes the real sizes, measured against this band. The edge moves about 2 cm for every 3 cm of size, so whoever sets the sizes must re-run this suite.
2. **The up-facing gate on the skirt is accepted.** A skirt has no meaning on a ceiling or a wall's underside, and the patch already has the gate. ADR-0014's listing gains the gate when it is accepted.
3. **The ramp's lighter middle** (red keeps 0.46, against 0.30 and 0.41 at the ends) is left to the art-director's look at the ramp still. It never floats and never goes under `shadow_keep`, so it is not a defect by rule.
4. **Every shader that includes `env_ground_light.gdshaderinc` must write `v_patch` and `v_skirt`.** Stories 019, 020 and 021 inherit this, and their builders are told so in the brief. The include's header says it.
5. **The torch still's near-white pool**, and a 0.5 m body hiding its own patch, are left to the art-director.
6. **Not test-first.** The seen-failing lines come from stubbing `ground_feet` to zero, and six deliberate breaks were each caught. That proves the suite bites, so it is accepted for this story. The next render builder writes the test first.
7. **Status stays In Review** until the art-director signs off `evidence.md`.
8. **Complete (2026-12-14).** The art-director did not sign off round 1: the sun-behind still drew a skirt apart from its shadow. The lead fixed the test's `_skirt` helper so the centre and axis lie along the line the shadow falls (`falls`), retook that still with the light travelling toward the party, and added the two no-skirt edge crops. Round 2 is SIGNED OFF in `evidence.md`. Owed onward, none blocking: ADR-0014 states how the skirt's length follows the sun's height, checks a low sun of 15 to 20 degrees, and measures the edge with the sun behind; the real skirt rows take their direction from the sun; story 019 judges the patch on a floor at the shadow tone; the mixed scene's seam mark is fixed and its no-figure picture kept.
