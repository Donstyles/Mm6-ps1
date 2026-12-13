# Story 020: Blended ground, cut-out leaves and facing sprays are grounded too: each takes a mover's shadow and the torch's light like the ground

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Every world shader is grounded or plain, one shader a row (ADR-0002 Decision 5). Beside `spatial_env_baked` (story 015) three more are grounded through the same include: `spatial_env_blend` (two or three tiles running into each other, blended inside the shader, opaque), `spatial_env_cutout` (leaves, ivy, railings and standing cards cut by a threshold) and `spatial_env_sprite` (sprays of leaves turned to face the eye). Each must take the shadow and the torch as the ground does.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 5's table: `spatial_env_blend` grounded, takes the shadow and the light like any ground (light spike, L3: +24.3 and +26.4 in 255 under a torch); `spatial_env_cutout` grounded, the card and the ground seen through it take the shadow (0.547 and 0.562), the card takes a torch's light (+24.8); `spatial_env_sprite` grounded, takes a torch's light (+36.0) once its quad is wound with its front face to the eye, every light lighting it as if it faced the eye. Decision 10: cut-outs use `ALPHA_SCISSOR_THRESHOLD` and are never blended. Vertex colour carries the bake and in its alpha the sun flecks' weight; `UV2` the blend shader's weights and the sprite shader's offsets. Guidelines: filtering chosen in the shader (`filter_linear_mipmap` for world tiles); a sprite quad that takes light is wound front face to the eye.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `UV2` readable as a varying; the figures above were measured on llvmpipe (light spike L3; first form's reviewers for the cut-out's 0.547 and 0.562).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a world material is a `ShaderMaterial` on one of the project's shaders, each Grounded or Plain as Decision 5's table lists. (ADR-0002 D5)
- Required: cut-outs use `ALPHA_SCISSOR_THRESHOLD`. (ADR-0002 D10)
- Forbidden: never blend a cut-out. (ADR-0002 D10, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Decision 5's table (L3 and the reviewers' cut-out figures):*

- [x] **GIVEN** a stand-in view with each of the three shaders under the light spike's torch, **WHEN** drawn, **THEN** the blended ground brightens by 24.3 and 26.4 in 255 on its two measured tiles, the cut-out card by 24.8 and the sprite by 36.0, each within 2; with nothing casting and no dynamic light each matches its forced-unshaded draw to 0 in 255.
- [x] **GIVEN** a caster's shadow across a grounded cut-out card on `s` 1 ground, **WHEN** drawn with no haze, **THEN** the card keeps 0.547 and the ground seen through its holes 0.562 of their light, each within 0.02; a cut-out mover casts a shadow with its holes in it; a sprite quad wound back-face to the eye is caught by the check and fails it.

---

## Implementation Notes

- The tolerances (2 in 255, 0.02) are this story's, matching Validation 12's and Decision 7's; the record states the figures, not their tolerances. Lead may tighten.
- Each shader starts with its comment (what it draws, its texture reads, which surfaces use it).

---

## Out of Scope

- Story 021: plain shaders (water, falls, sky, glows). Story 028: imported textures and a far crown's outline on small mips (Validation 11).

---

## Files

- `src/render/shaders/spatial_env_blend.gdshader`, `spatial_env_cutout.gdshader`, `spatial_env_sprite.gdshader`
- `tests/picture/render_grounded_variants_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-020-grounded-variants/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots of each shader in light and shadow in `production/qa/evidence/period-rendering-story-020-grounded-variants/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_grounded_variants_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created: `tests/picture/render_grounded_variants_picture.gd` passing (47 checks); stills and `stamp.txt` in `production/qa/evidence/period-rendering-story-020-grounded-variants/`. Owed: `art-director`'s sign-off in its `evidence.md`.

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: none in this epic.

---

## Completion Notes

- **Built**: `src/render/shaders/spatial_env_blend.gdshader` (a base tile and two overlays by the weights in `UV2`, x and y, the first creeping in by the base tile's joints, after the look test's; three tiles, each `filter_linear_mipmap`), `spatial_env_cutout.gdshader` (`cull_disabled`, cut by `ALPHA_SCISSOR_THRESHOLD`, `filter_linear` with no mipmaps as the look test had it) and `spatial_env_sprite.gdshader` (corners at the centre moved out by `UV2` in view space, normal toward the eye, `#define NO_PATCH`, writes `v_patch` and `v_skirt` 0). Each is grounded through `env_ground_light.gdshaderinc` exactly as `spatial_env_baked` is (`ground_prepare_sun()`, `ambient_light_disabled`, `specular_disabled`, the room's haze from `CUSTOM0.gba`) and starts with its comment. The test fixture `tests/fixtures/render/variant_mesh.gd` builds the light spike's sheets, cards and sprays (bake, `s`, haze colour, `UV2`). The picture test is `tests/picture/render_grounded_variants_picture.gd` (47 checks under Compatibility; 29 under Mobile, that the views draw). `env_ground_light.gdshaderinc` was not edited, so the story 019 fixtures did not need copying. No new `class_name`.
- **Measured** (llvmpipe, Compatibility). The light spike's scene `l3` was rebuilt with the production shaders (its tiles, card, dark bake, haze colour, eye and torch). Under the torch the blend wall adds **24.3** (paving side) and **26.5** (stone side), the cut-out card **24.8** and the spray **35.9**, against the record's 24.3, 26.4, 24.8 and 36.0 (the spike itself, run again here: 24.3, 26.4, 24.8, 36.0). With the torch off, the whole view matches the same shaders forced unshaded at **0** in 255 (mean 0.0000), and so does the shadow scene with no caster (s 1, the sun on). The spray wound with its back face to the eye: the torch adds **0.0**, so it fails the line. In full shadow on s 1, with no haze and `shadow_keep` 0.30 0.32 0.36, the card keeps **0.538** of its red display and the ground through its holes **0.559** (record 0.547 and 0.562, within 0.02). Every judged pixel of the card, the ground through its holes, the spray and the blended ground is within 0.9 in 255 of `to_display(keep x to_light(open))` (allowed 2). A cut-out mover 0.5 m up: the ground under its holes' middles darkens by 0, under its solid blocks it keeps 0.559 (0.4 from the line), and the same mover with no holes shades the holes' ground too (0.4 from the line).
- **Seen failing first** (test and fixture written before the shaders): `bash tests/picture/run_picture.sh render_grounded_variants`: `PICTURE FAIL spatial_env_blend.gdshader does not exist`, the same for the cut-out and the sprite, `PICTURE FAIL render_grounded_variants: 3 of 3 checks failed`, `PICTURE RUN FAILED: ... printed no 'PICTURE PASS' line`. The first full run then failed on the test's own scene: `PICTURE FAIL full shadow, the leaf spray: pixel (515, 144) is 15.4 in 255 from to_display(keep x to_light(open))`. The spray's top right lay outside the slab's shadow, so the slab was widened (its edge from x -0.5 to 0.5). Under Mobile, the mover view's "drew blank" check had been aimed at the open frame, which is one flat grey by design, so it now looks at the casting frame.
- **Broken on purpose, each caught, each restored** (compared against a backup, byte for byte):
  1. Blend, `v_sun = 0.0` (the shadow never falls on it): `full shadow, the blended ground: pixel (460, 242) is 64.7 in 255 from to_display(keep x to_light(open))`, `1 of 47`.
  2. Cut-out, the `ALPHA_SCISSOR_THRESHOLD` line taken out (alpha alone, so blended): `spatial_env_cutout.gdshader does not cut by ALPHA_SCISSOR_THRESHOLD (Decision 10)`, `1 of 24` (the code check stops the run).
  3. Cut-out, threshold 0 (cuts nothing, passes the code check): `torch on l3, cut-out card: adds 35.5 in 255, the record says 24.8 within 2` and `a cut-out mover's shadow has no holes: the ground under a hole's middle darkens by 56 in 255`, `2 of 47`.
  4. Cut-out, `v_lit = vl * 0.5` (the sun's call no longer adds 1): `l3 torch off: the grounded shaders differ from their forced-unshaded draw by 12 in 255`, the shadow scene by 34, `the cut-out card keeps 0.508`, `3 of 47`.
  5. Sprite, `NORMAL = -TO_EYE`: `torch on l3, leaf spray: adds 0.0 in 255, the record says 36.0 within 2` (and the back-wound spray then passes, which is also reported), `2 of 47`.
  6. Blend, `v_tex = vl` (the dynamic light's share from the sun's `to_light()` split): paving adds 0.4, stone 4.1, and the card's window, which sees the wall through its holes, 14.7, `3 of 47`.
  7. Blend, `blend_mix` added to `render_mode`: `spatial_env_blend.gdshader blends (...): a grounded surface and a cut-out are never blended`, `1 of 24`.
- **Stills**: `production/qa/evidence/period-rendering-story-020-grounded-variants/` holds 9 PNGs and a `stamp.txt` with the run's figures: `l3_torch_off` and `l3_torch_on` (each shader in the torch's light), `l3_forced_unshaded`, `l3_torch_on_spray_wound_back`, `shadow_open` and `shadow_cast` (each shader in a mover's shadow), and `mover_open`, `mover_with_holes_casting` and `mover_without_holes_casting`. They are written only with `-- --stills`, run through godot directly: `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/render_grounded_variants_picture.gd -- --stills`. The `art-director`'s sign-off in `evidence.md` is owed.
- **Runs** (all exit 0): `bash tests/run.sh tests/unit/render` 100 passed; `bash tests/run.sh tests/integration/render` 43 passed (the varyings guard now also covers the three new shaders); `bash tests/support/selfcheck.sh` passed; `bash tools/ci/spine_check.sh .`; `bash tools/ci/render_check.sh .`; `bash tests/picture/run_picture.sh` 9 suites passed (this suite 47 checks).

Lead ruling needed: the record's 0.547 and 0.562 are display ratios from the first form's reviewers, whose scene was not kept. The stand-in is the light spike's card green (0.36, 0.48, 0.24) and a 0.5 grey ground, no bake, `shadow_keep` 0.30 0.32 0.36, read in red, where the keep is 0.30. Compatibility's cubic predicts 0.545 and 0.563 there; the run measures 0.538 and 0.559. Every channel is also held to the keep line within 2. Is the red-channel reading accepted?
Lead ruling needed: the suite reads the light spike's tiles from `prototypes/dynamic-light-spike/textures/` (not imported; a `.gdignore` is there). If that prototype is cleaned away, the suite fails loudly; it never passes without them. Should they be copied into `tests/fixtures/render/` instead?
Lead ruling needed: the spike's haze was a straight d / 60 m. The production haze stands in for it at reach 57.3 m, curve 1, which is within 0.001 of the spike's h at the measured points. Accepted?
Lead ruling needed: the torch is the spike's `l3` torch, energy 1.5 and range 8 (`_run_l3`), because that is the torch the record's 24.3 to 36.0 were measured under. It is not the "light spike's torch" of Key Interfaces (energy 1, range 10).
Lead ruling needed: the spray takes no shade patch or skirt (`NO_PATCH`, both written 0), because its normal is the eye's, not a ground's. The cut-out takes them through `ground_feet()`, so a card lying flat gets them and a standing one, facing sideways, does not. Accepted?
Lead ruling needed: the sun flecks (the vertex colour's alpha, the look test's `env_dapple`) are read by no grounded shader yet, `spatial_env_baked` included. Which story builds them?
Lead ruling needed: the blend carries the look test's `joint_pull` 0.9 and `blend_soft` 0.16 as material uniforms (look values, not measured here). Neither the cut-out nor the spray sways; if they come to, it will be from `world_time` (Key Interfaces). Both are for the `art-director` to confirm.
Lead ruling needed: the write guard warned on the three new files in `src/render/shaders/` (a subagent writing outside `production/`, `docs/` and `tests/`). They are the story's own listed files. Accepted?

## Lead rulings (2026-12-14)

1. **The red-channel reading of 0.547 and 0.562 is accepted.** The record's scene was not kept. The stand-in's predictions under Compatibility (0.545, 0.563) agree, and every channel is held to the shadow-tone line within 2 as well.
2. **The tiles are copied into `tests/fixtures/render/spike_tiles/`** (byte-identical, with the `.gdignore`), and the suite reads them from there. A test must never lean on a prototype that may be removed. The lead made this change.
3. **The haze stand-in is accepted:** reach 57.3 m and curve 1 for the spike's d / 60 m, within 0.001 at the measured points.
4. **The `l3` torch (energy 1.5, range 8) is accepted for this suite**, because the record's figures were measured under it. Other suites keep the Key Interfaces torch.
5. **The spray takes no patch or skirt (`NO_PATCH`).** This is accepted: its normal is the eye's, not the ground's. A cut-out lying flat takes them, and a standing one does not.
6. **The sun flecks (`env_dapple`, vertex colour alpha) are owed to story 021**, the plain world shaders and their order. They belong to every grounded shader at once, `spatial_env_baked` included, and 021 is where the shared shaders are settled. Story 021 is told so.
7. **`joint_pull` 0.9, `blend_soft` 0.16, and no sway** are left to the art-director's sign-off on the stills.
8. **The files the write guard warned on are accepted.** All three shaders and the row edit are named by the story or the brief.
9. **Status stays In Review** until the art-director signs off `evidence.md`.
10. **Complete (2026-12-14).** The art-director signed off in `evidence.md`. Ruling 7: `joint_pull` 0.9 and `blend_soft` 0.16 are accepted as starting figures, and no sway is the rule. Owed onward:
    - **Story 028:** settle the cut-out's and the spray's mipmaps on one choice, or record why they differ, and keep a still of a real leaf card at 1 m.
    - **Story 021:** keep a still of a spray and a card in flecked shade.
    - **The first place dressed with blended growth:** judge both blend values there, including a still where all three tiles meet.
    - **Import or level tools:** check the winding of every sprite mesh.
