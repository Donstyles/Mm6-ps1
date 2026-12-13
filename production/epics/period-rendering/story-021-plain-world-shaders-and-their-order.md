# Story 021: Sky, water, falls, mist and a place's glows are plain: they take no light and no shadow, show what lies beneath, and draw in their fixed order

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Plain surfaces are `unshaded`: what changes on them is only what shows through or behind them (ADR-0002 Decision 5). Water, falls and mist blend over what is behind them; a place's glow cards add light of their own; the sky softens its own horizon and takes no haze. Blended surfaces are few and ordered by `render_priority`: water, then falls, then mist, then glows, then all fight cards (Decision 10; the cards are story 022).

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 5's table: `spatial_env_sky` plain, nothing casts on it or lights it; `spatial_env_water`, `spatial_env_fall` plain, they blend over what is behind them, and the shadow and the light show on the ground beneath (light spike, L3: all of water's +13.1 is the floor seen through it); a shot flying over water does not light its surface; `spatial_fx_glow` plain, adds light of its own. Decision 9: every shader but the sky's applies `env_haze`; a surface that adds light (a glow) is multiplied by (1 - h), never mixed toward the haze colour. Decision 10: a blended surface uses `blend_mix` or `blend_add` only, `depth_draw_never`; fixed `render_priority` order water, falls, mist, glows, then fight cards. Key Interfaces (Time in shaders): these animate, if at all, from `world_time`; whether they do is 4 Period rendering's and the art bible's to say.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready, with lead decision 10 (whether any of them animates).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: blending happens after the shader; Compatibility blends in display values (Decision 3). `render_priority` orders blended surfaces before the engine's distance sort.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a blended surface is plain, `blend_mix` or `blend_add`, `depth_draw_never`, in the fixed `render_priority` order: water, falls, mist, glows, then all fight cards. (ADR-0002 D10)
- Required: every shader in the world picture but the sky's applies `env_haze`; an additive surface multiplies by (1 - h). (ADR-0002 D9)
- Forbidden: never `TIME`; never a `WorldEnvironment` setting fog, glow, ambient light or tone mapping. (ADR-0002 Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Decisions 5, 9 and 10:*

- [x] **GIVEN** a water quad over a grounded floor, **WHEN** a torch 1 m above is switched on, **THEN** all of the change under the water is the floor's seen through it (the same view with the floor removed changes 0 pixels), and a caster's shadow on the floor shows through the water; the sky quad changes 0 pixels under the torch and the shadow.
- [x] **GIVEN** water, a fall, mist and a glow card overlapping on one line from the eye in every depth order, **WHEN** drawn, **THEN** they always draw in the order water, falls, mist, glows; **AND** a glow card at h 0.5 is within 2 in 255 of the same card in clear air multiplied by (1 - h), never greyed toward the haze colour.

---

## Implementation Notes

- No shader here animates until lead decision 10 says which do (4 Period rendering has no GDD). If one does, it reads `world_time` wrapped (story 009), and Validation 22's held-world check is added to its story.
- The camera's clear colour (the place's far haze colour) is set from the manifest (story 029, Blocked); here the test sets it.
- Mist is drawn by `spatial_env_fall` or its own material on it; the record gives two shader names for three rows. Keep the two shaders and give mist its own `render_priority` value.

---

## Out of Scope

- Story 022: fight cards and their priority. A burst behind a waterfall (Decision 10's known limit), judged by `art-director` with the first waterfall a fight can happen behind (not in this epic's stand-ins).

---

## Files

- `src/render/shaders/spatial_env_sky.gdshader`, `spatial_env_water.gdshader`, `spatial_env_fall.gdshader`, `spatial_fx_glow.gdshader`
- `src/render/render_priorities.gd` (the fixed order, one place)
- `tests/picture/render_plain_surfaces_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-021-plain-surfaces/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (water over a lit and shadowed floor, the four overlapping, a glow in haze) in `production/qa/evidence/period-rendering-story-021-plain-surfaces/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_plain_surfaces_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created: `tests/picture/render_plain_surfaces_picture.gd` passes (84 checks); 14 stills and `stamp.txt` in `production/qa/evidence/period-rendering-story-021-plain-surfaces/`. The `art-director`'s sign-off in `evidence.md` is owed.

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: `production/epics/period-rendering/story-022-fight-cards-order-and-haze.md`

## Lead carry-overs (2026-12-14)

- **Story 018, ruling 4:** every shader that includes `env_ground_light.gdshaderinc` writes `v_patch` and `v_skirt` (`tests/integration/render/render_ground_light_varyings_test.gd`).
- **Story 019, ruling 2:** if this story edits `env_ground_light.gdshaderinc`, copy both planted fixtures again (`tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc` and `env_ground_light_patch_without_one_minus_s.gdshaderinc`) and plant their faults again. The drift check in `tests/picture/render_shadow_tone_bound_picture.gd` names the first line that differs.
- **Story 020, ruling 6:** the sun flecks (the look test's `env_dapple`, read from vertex colour alpha) are built here for every grounded shader at once, `spatial_env_baked`, `spatial_env_blend`, `spatial_env_cutout` and `spatial_env_sprite` included, with a picture check that the flecks never lift a shadow past its keep.
- **Story 020, sign-off:** keep a still of a spray and a card standing in flecked shade.

## Completion Notes

Built 2026-12-13 by the technical-artist builder. Status **In Review**: the `art-director`'s sign-off on the stills is owed (`evidence.md` is not written; the reviewer writes it).

### What was built

- **Plain shaders** (`src/render/shaders/`): `spatial_env_sky.gdshader` (unshaded, opaque, no haze; softens its horizon into `haze_far_rgb`), `spatial_env_water.gdshader` and `spatial_env_fall.gdshader` (unshaded, `blend_mix`, `depth_draw_never`, the colour mixed toward the room's haze by `apply_haze_room`, cover from the vertex colour's alpha, and for the fall also from the tile's alpha), and `spatial_fx_glow.gdshader` (unshaded, `blend_add`, `depth_draw_never`, scaled by (1 - h) and never mixed toward the haze). None reads a clock (lead decision 10). Mist is `spatial_env_fall` with its own material and priority (Implementation Notes).
- **The fixed order**: `src/render/render_priorities.gd` (`RenderPriorities`): `OPAQUE` 0, `WATER` 1, `FALL` 2, `MIST` 3, `GLOW` 4, `FIGHT_CARD` 5, `ORDER`, and `of(kind)`.
- **The sun flecks (story 020 ruling 6)**: `src/render/shaders/env_dapple.gdshaderinc` is included by all four grounded shaders (`spatial_env_baked`, `spatial_env_blend`, `spatial_env_cutout` and `spatial_env_sprite`). Each sets `DAPPLE_SET_AT(world)` in `vertex()`. The spray sets it at its centre plus its corner offset, so its flecks turn with it and never slide across it. Each hands `dapple_bake(COLOR.rgb, COLOR.a, v_dapple_at)` to `ground_prepare_sun()` in place of `COLOR.rgb`, so the flecks are part of the bake's light in `lit` and a shadow or the patch darkens them like the bake. At weight 0 the bake is exactly unchanged. `env_ground_light.gdshaderinc` is **not** edited, so story 019 ruling 2 (re-copy the planted fixtures) does not apply.
- **The pattern**: `src/render/dapple_pattern.gd` (`DapplePattern`, static functions, no state) builds the look test's pattern without chance. Every spot's place, size, gain, squash and turn, and every lattice value of the slow noise (two layers of wrapped value noise in place of `FastNoiseLite`), come from a fixed integer hash, `draw(n)`. The image is 256 by 256 RGB8 with no mipmaps, takes about 54 ms to build, and is the same every call. Per the lead's note, there is no static var and no `RandomNumberGenerator`.
- **Two new globals**: `RenderBridge` builds the pattern texture in `setup` and adds it as `dapple_pattern`, and lets it go in `teardown`. It adds `sun_toward` (vec3, `Vector3.UP` until a sun is handed) and writes it in the `present` that applies a handed sun's shadow look: the sun's +Z, the way to the sun. `ShaderGlobalWriter.set_vec3` is new, with `RecordingShaderGlobalWriter.set_vec3` and `vec3_values_of` beside it.
- **Fixture**: `tests/fixtures/render/baked_mesh.gd` now writes the fleck weight 0 in the vertex colour's alpha (it wrote 1 by default before). Every earlier picture suite and both kept views pass unchanged, so no kept picture was re-kept.

### Tests, each seen failing first

- `tests/unit/render/render_priorities_test.gd` (6 tests): `SCRIPT ERROR: Parse Error: Identifier "RenderPriorities" not declared in the current scope.` (suite BROKEN, before the class existed).
- `tests/unit/render/render_dapple_pattern_test.gd` (6 tests): `SCRIPT ERROR: Parse Error: Identifier "DapplePattern" not declared in the current scope.` The class had been written first as a timing probe. It was moved out of the project for the seen-failing run and put back after.
- `tests/integration/render/render_bridge_globals_test.gd` (2 new tests, `GLOBALS` and the windowed probe extended): `line 196: expected 17, got 15`, `line 153: dapple_pattern added: [...]`, `line 106: the one fixed pattern`, `line 107: expected Vector3(0, 1, 0), got null` (6 of 10 failed).
- `tests/picture/render_plain_surfaces_picture.gd`: `PICTURE FAIL spatial_env_sky.gdshader does not exist` (and water, fall, glow), `PICTURE FAIL render_plain_surfaces: 4 of 4 checks failed`.

### Deliberate breaks, each caught and restored (restored from a backup copy, compared byte for byte)

1. `RenderPriorities` with `FALL` 3 and `MIST` 2: `PICTURE FAIL the blended surfaces do not draw in the fixed order: 32.0 in 255 off (water@2-fall@3-mist@4-glow@5: drew (242.0, 233.0, 241.0), the fixed order gives (222.0, 201.0, 232.0))`.
2. Glow mixed toward the haze tone (still carrying `(1.0 - h)`, so the code check passes): `PICTURE FAIL a glow card at h 0.5 is 104.5 in 255 from the clear card x (1 - h) (over 2): (39, 39) blue: clear 127, hazed 168, clear x (1 - h) 63.5`.
3. Baked, the flecks' light counted in the share no shadow touches (`v_base`): `PICTURE FAIL full shadow at s 1: a fleck lifts the ground past its keep: (10, 116) red open 240, shaded 222, keep line 139.8, 82.2 in 255 off (over 2)` and the same under the patch at s 0.
4. Baked, the flecks read in view space (`MODELVIEW_MATRIX`): `PICTURE FAIL the flecks move as the eye moves: 114 in 255 at (37, 177) where the two views overlap (at most 1)`.
5. Water without `unshaded`: `PICTURE FAIL spatial_env_water.gdshader is not unshaded: a plain surface takes no light and no shadow (render_mode cull_back, blend_mix, depth_draw_never)`.
6. `RenderBridge` never writes `sun_toward`: `FAIL render_bridge_globals_test.gd::test_present_after_hand_sun_writes_the_way_to_the_sun`.
- Not caught, on purpose: the flecks added to `ALBEDO` after the split. The shared `light()` scales the whole of `ALBEDO`, so the flecks are still darkened and it is not a lift. Break 3 is the fault that does lift.

### Figures (this run, Compatibility on llvmpipe)

- With the floor removed, the torch and both casters' shadows change 0 pixels of water, sky, fall, mist and glow. Under the water the torch adds up to 58 in 255 and the shadow takes up to 25, each (1 - 0.55) of the floor's own change within 0.9 in 255, over 9744 pixels. The sky, in the torch's reach and in a caster's shadow with the floor in place, changes 0 of 18762 pixels.
- Four overlapping surfaces in 24 depth orders: worst 2.0 in 255 from water, fall, mist, glow composited by hand. 23 of 24 orders would draw at least 6 apart back to front.
- A glow at h 0.50: worst 0.5 in 255 from the clear card x (1 - h).
- Flecks at weight 1 lift 28% of the ground, 33% of the blend, 50% of the flat card and 74% of the spray, by up to 114. Under full shadow at s 1 (ground, blend, card, spray) and under the patch at full at s 0 (ground, blend), the worst flecked pixel is 1.0 in 255 from the keep line. The flecks at world time 0 and 1234.5 differ in 0 pixels. With the eye moved 37 pixels sideways, the overlap differs by 0.

### Runs (exit codes)

- `bash tests/run.sh tests/unit/render`: 0 (112 passed)
- `bash tests/run.sh tests/integration/render`: 0 (45 passed)
- `bash tests/support/selfcheck.sh`: 0
- `bash tools/ci/spine_check.sh .`: 0
- `bash tools/ci/render_check.sh .`: 0
- `bash tests/picture/run_picture.sh`: 0 (10 suites; both kept views at mean 0.000)

### Stills

`production/qa/evidence/period-rendering-story-021-plain-surfaces/` holds 14 PNGs and `stamp.txt`, written with `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/render_plain_surfaces_picture.gd -- --stills`:
- `water_over_floor_torch_off`, `water_over_floor_torch_on`, `water_over_floor_caster_shadow` and `water_floor_removed_torch_on` (water over a lit and a shadowed floor)
- `four_overlapping_water_nearest` and `four_overlapping_water_farthest`
- `glow_clear_air` and `glow_in_haze_h50`
- `flecked_shade_spray_and_card` and `shade_spray_and_card_no_flecks` (story 020's sign-off still: a spray and a card standing in flecked shade, with a trunk)
- `flecks_s1_open`, `flecks_s1_full_shadow`, `flecks_s0_open` and `flecks_s0_patch_at_full`

Owed: the `art-director` judges whether the flecks lie on the ground and the trunk, stay still, and do not read as a shadow thrown by the cards in front. They also judge the fleck strength and colour, against Section 2's "a little dimmer and less orange than a pool".

### Lead rulings needed

Lead ruling needed: two new global shader values, `dapple_pattern` (sampler2D) and `sun_toward` (vec3), are added by `RenderBridge`. ADR-0002 Key Interfaces does not list them. `sun_toward` is written from the handed sun's basis in `present`. When story 029 lands, should it come from the manifest's `sun_direction` instead? Should the ADR's list gain both?
Lead ruling needed: the fleck figures `dapple_rgb` (0.9, 0.74, 0.48), `dapple_metres` (7, 4.3, 31) and `dapple_cut` (0.3, 0.52) are the look test's values, held as material uniforms with defaults in `env_dapple.gdshaderinc`. They are not render data or place data. Should they move to the render knobs or the manifest?
Lead ruling needed: the pattern is now built without chance (an integer hash and the project's own value noise). It is the look test's spot recipe, but not its exact pixels, and its slow noise is not `FastNoiseLite`'s. The `art-director` sees it only in this story's stills.
Lead ruling needed: under Compatibility an added channel under about 0.2 is shown darker than it is (screen.gdshaderinc's dark end), so a glow's dark channels add less than composited (an added 0.05 showed about 7 in 255, not 13). The order and haze checks use glow colours of 0.2 and up. Story 022's added fight cards will meet the same.
Lead ruling needed: the sky shader is `cull_back`, so a sky dome's faces must be wound toward the eye inside it. ADR-0001's bake should say so.
Lead ruling needed: `tests/fixtures/render/baked_mesh.gd` changed: its vertex colour's alpha is now 0 (no flecks). It was 1. This is outside the story's file list, but needed so that no earlier picture changes.
Lead ruling needed: `RenderBridge`, `ShaderGlobalWriter`, the recording double and the bridge's globals test and probe were edited outside the story's file list, to add the two globals. The write guard warned on the new `src/render/` files; they are the story's or the carry-over's.

## Lead rulings (2026-12-14)

1. **`dapple_pattern` and `sun_toward` are accepted as global shader values.** ADR-0002 gains an amendment listing them. When story 029 lands, `sun_toward` is written from the place manifest's `sun_direction`, and the handed sun's basis is used only for a place with no manifest. Story 029 is told so.
2. **The fleck figures stay as material uniforms with defaults for now.** They belong to the place, because a wood's canopy sets them. The place pipeline's manifest carries them per place, and story 030 or the place-pipeline epic moves them there.
3. **The pattern is accepted.** It has no chance and is the same on every build. The art-director judges it in the stills.
4. **The Compatibility shortfall on small added channels is carried to story 022.** An added channel below about 0.2 composites short, so fight cards that add light must be judged at their real colours.
5. **A sky dome is wound toward the eye inside it.** This is carried to the place-pipeline epic's sky story.
6. **The edits outside the file list are accepted:** `baked_mesh.gd` with vertex alpha 0, `RenderBridge`, `ShaderGlobalWriter`, the recording double, and the bridge's globals test and probe. Each was needed to carry the two globals, and no earlier picture changed.
7. **Status stays In Review** until the art-director signs off `evidence.md`.
8. **Complete (2026-12-14).** The art-director signed off `evidence.md`.
9. **Water and waterfalls follow the owner's references of 2026-12-14.** This is a lead ruling under the owner's "I approve everything that leads to these goals", and the owner can strike it.
   - **Water** is a texture: dark, softly mottled, still, with reeds and lily pads at the edge and no drawn shoreline (env-04). It replaces the art bible's flat band.
   - **A waterfall** is a downward-streaked sheet, lighter at the lip, with broken edges and spray at its foot, and it **moves**: a slow scroll driven by `world_time`, never TIME.
   - Water may drift just as slowly. Nothing else in the scenery animates.
   - The place-pipeline epic's water story builds both. The art bible is updated at its fidelity pass.
10. **Owed onward, none blocking:**
    - a still with a pool and flecks together (when the fleck values move into place data);
    - flecks inside a creature's shadow at a canopy's edge, for the technical-artist;
    - a walking check of far flecks for crawl;
    - real leaf and bark cards;
    - mist cards with no visible edge;
    - level tools that check a fall or mist card ends at the waterline.
