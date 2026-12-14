# Story 079: A mover's shadow takes the shadow tone of the ground it falls on: `sun_keep` is baked per corner in the shader's light space, written in `CUSTOM1`, and used by the sun's cut

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`, `src/render/shaders/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

ADR-0001 Decision 6, "Two tones from the bake", as revised 2026-12-14. The art-director did not sign story 018: on `gate_court` a mover's shadow on the flat court keeps 0.669 of the light while the walls' baked shadows on the same paving keep about 0.30, two shadow languages in one frame (art bible Section 2, "Only movers move the shadows": a mover's shadow "in the region's shadow tone", "one soft shadow language in the frame"). Two causes: one `shadow_keep` per place, the largest open-ground ratio, cannot follow rolling ground (spread 0.579); and the ratio was taken on the baked values while the shader applies it to `to_light()` of them.

This story changes story 008's `shadow_tones` step to work `sun_keep` at every grounded corner, in `to_light()`'s space, writes it in `CUSTOM1` on cells and baked parts, and makes the shared light include's sun cut use it. `shadow_keep` stays in the manifest as the place's tone for the shade patch, the figure's form term and meshes without `CUSTOM1`, now the median `sun_keep` of open ground. Period-rendering story 019's bound is extended to the per-corner keep and seen failing on a planted fault.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`. The visual target is the art-director's, in `production/qa/evidence/place-pipeline-story-018-gate-court-look/evidence.md`, criterion 5.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made (Decision 6, revised 2026-12-14); ADR-0002: The rendering path (Decision 7, Criterion 25; the asks ADR-0001 lists against it)
**ADR Decision Summary**: ADR-0001: per corner `sun_keep` = `to_light(min(sky, 1)) / to_light(min(sky + sun, 1))` per channel, rounded up to 1/255, at least 1/255, 1 where there is no sun part; packed r + 256 g + 65536 b into `CUSTOM1` as R float, 0 meaning none; `shadow_keep` the median `sun_keep` over open ground in full sun. ADR-0002: Compatibility; one sun; baked light in vertices; the sun's call lays the shadow only on the lit share, scaled by `s`.
**ADR Version**: ADR-0001 2026-12-12, accepted 2026-12-14, Decision 6 revised 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, both. ADR-0001's revision lists the ADR-0002 change as an ask (Decision 7's `cut` term, row 12, Criterion 25); the technical director rules it inside Decision 7's form (the cut's keep becomes a per-point value; the patch, the dynamic branch and the per-light bound are unchanged) and this story builds it. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: technical director's probe, 2026-12-14, Godot 4.7.2 under Compatibility on Mesa llvmpipe: a custom channel in `ARRAY_CUSTOM_RGBA8_UNORM` reaches the shader with its first component only (51, 102, 153 drew as 50, 0, 0), `ARRAY_CUSTOM_RGBA_HALF` with its first two (0.2, 0.4, 0.6 drew as 50, 102, 0), the same on `CUSTOM0` and `CUSTOM1`; `ARRAY_CUSTOM_R_FLOAT`, `RGB_FLOAT` and `RGBA_FLOAT` arrive whole; the RGBA8 mesh reads whole under Mobile. Three bytes packed into one R float and unpacked in `vertex()` with `uint` and bit operations drew 77, 81, 93 and 128, 0, 255 exactly. A mesh without the channel reads 0. Use only float custom formats; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; Foundation, rendering)**:
- Required: baked output is build output in `assets/baked/` and never edited by hand; the bake is deterministic. (ADR-0001 D10, Guidelines)
- Forbidden: an engine light in a cell. (ADR-0001 Guidelines)
- Forbidden: never darken a point past its keep (the patch and skirt included). (ADR-0002 Guidelines)
- Required: `shadow_keep` is never typed into a scene or a knob. (ADR-0002 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** flat open ground in full sun (the story 008 fixture), **WHEN** baked, **THEN** every grounded corner's `sun_keep` per channel is `ceil(255 x to_light(min(sky, 1)) / to_light(min(sky + sun, 1))) / 255`, so `sun_keep x to_light(min(sky + sun, 1))` is at least `to_light(min(sky, 1))` and exceeds it by less than `to_light(min(sky + sun, 1)) / 255`.
- [ ] **GIVEN** two open-ground slopes, one tilted 20 degrees toward the sun and one 20 degrees away, under a 30-degree sun, **WHEN** baked, **THEN** each corner's `sun_keep` meets the first criterion's line for its own corner, and the two slopes' keeps differ by more than 0.05 in some channel (one place-wide number could not meet both).
- [ ] **GIVEN** a corner facing away from the sun (no sun part), **THEN** its `sun_keep` is 1 in every channel; **GIVEN** a corner whose sky part is 0 and sun part is not, **THEN** its `sun_keep` is 1/255 in that channel, never 0.
- [ ] **GIVEN** a baked place, **WHEN** cells and baked parts are written, **THEN** every grounded surface carries `CUSTOM1` as `ARRAY_CUSTOM_R_FLOAT`, unpacking each vertex to the bake's `sun_keep` exactly; a travelling part writes 0; a plain surface carries no `CUSTOM1`; the cell picture test (story 011's) still passes.
- [ ] **GIVEN** open ground in full sun, **THEN** the manifest's `shadow_keep` is the per-channel median `sun_keep` over it (the lower middle on a tie); a place with none takes `shadow_keep_default` and the report says so; the report gives `sun_keep`'s range over open ground and the count of grounded corners clamped at light 1; the spread warning is gone.
- [ ] **GIVEN** the shared light include, **WHEN** a grounded shader takes the sun's call, **THEN** `cut` darkens `v_lit` toward the vertex's unpacked `sun_keep`, a packed 0 takes `shadow_keep`, and the patch and the dynamic branch keep `shadow_keep`; every grounded shader that takes the sun's call (`spatial_env_baked`, `spatial_env_blend`, `spatial_env_cutout`, `spatial_env_sprite`) unpacks `CUSTOM1` in `vertex()`; the varying count does not grow.
- [ ] **GIVEN** period-rendering story 019's suite, **WHEN** run with the new include, **THEN** its 58 checks pass unchanged (its meshes carry no `CUSTOM1`, so the keep is `shadow_keep`); a new frame pair at s 1 and s 0.5 whose corners carry `sun_keep` (0.45, 0.47, 0.50), lighter than `shadow_keep` (0.30, 0.32, 0.36), and (0.20, 0.21, 0.24), darker, meets the line `to_display(k x to_light(A))` within 1 in 255, with k the corner's `sun_keep` at s 1 and the smaller of it and `shadow_keep` at s 0.5; fixtures (1) and (2) are copied again from the new include (story 019 ruling 2); a new fixture (3), the cut taking `shadow_keep` in place of the corner's keep, fails the line at s 1 on the lighter frame, naming the frame and the worst pixel.
- [ ] **GIVEN** `gate_court` rebaked and the figure-sized caster standing half in the rampart's baked shadow and half in sun on the court (story 018's seventh eye), **WHEN** the picture test measures a 0.5 m patch of the mover's full shadow on sunlit paving and a 0.5 m patch of the rampart's baked shadow beside it, past both soft edges, on the same paving, **THEN** a mover's full shadow lands within 4 in 255 of a wall's baked shadow beside it in every channel, never darker (the mover's patch mean is at least the baked patch's mean in every channel).
- [ ] **GIVEN** the same still, **THEN** the stand-in caster's dark side, drawn at the `sun_keep` of the ground under its feet, is within 6 in 255 of the mover's own shadow on the ground beside it, and its 1st-percentile luminance is at least 20 in 255 (never black).

---

## Implementation Notes

- **Where the keep is worked.** `PlaceShadowTones.derive` (story 008's `shadow_tones` step, which already runs after `sun_split_other` and before `haze_colour`, `cells` and `parts`) fills a new `BakeMesh.corner_keep: PackedColorArray`, one entry per corner, from `corner_sky` and `corner_sun`. It must see the corners both split steps added. The bake has no shader include, so `to_light()` is written once in GDScript under `tools/place/bake/` (the sRGB curve, as `screen.gdshaderinc` has it); the bake may not import `tests/support/picture_measure.gd`. A unit test compares the two on a grid of values.
- **The packing.** `packed = r + 256 g + 65536 b`, each the keep's whole number of 1/255 steps (1 to 255), as a float32 (exact below 2^24). In `vertex()`: `uint u = uint(CUSTOM1.r + 0.5);` then `vec3(float(u & 255u), float((u >> 8u) & 255u), float((u >> 16u) & 255u)) / 255.0`; `u == 0u` takes `shadow_keep`. Unpack in `vertex()`, never per pixel: the keep is interpolated across the triangle as the light is. One macro beside `HAZE_SET_ROOM` in the include does it, so the four shaders change by one line each.
- **Varyings.** `v_sun` (float) becomes `v_sun_keep` (vec4: `s` in x, the keep in yzw), so the varying count is unchanged under Compatibility. `ground_feet()` takes `v_sun_keep.x`.
- **The cut.** `DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), keep, cut) * patch;` with `keep` the vertex's `sun_keep`; `patch` keeps `mix(vec3(1.0), shadow_keep, v_patch)`. The proof of ADR-0002 Decision 7's bound carries over with the smaller of the two keeps: the product is at least `min(keep, shadow_keep)`, exactly `keep` at s 1 and `shadow_keep` at s 0.
- **Why the patch keeps `shadow_keep`.** Under cover the corner's sun part is unblocked and large against a small sky part, so its `sun_keep` falls near black; the patch there is the place's tone, darker than the baked shade on purpose (ADR-0014 Decisions 7 and 9).
- **Writers.** `cell_writer.gd` adds `Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT` to grounded surfaces only, and its read-back check treats `CUSTOM1` as exact (`EXACT_SLACK`). `part_bake.gd` writes the same for baked parts and 0 for a travelling part. Never a byte or half format (Engine Notes).
- **The picture test.** `places_gate_court_picture.gd` gains the seventh eye (story 018 lead ruling 8) and the two checks of criteria 8 and 9; its stand-in caster draws its side away from the sun at the unpacked `sun_keep` of the ground under its feet (looked up from the baked corner nearest the feet), replacing `shadow_keep`. Story 018 retakes and re-submits all seven stills; this story keeps its own run's stamp.
- **Figures.** ADR-0014's figure shader is not built. Its form term's floor taking the ground's `sun_keep` is an ask ADR-0001 lists; this story does not write a per-face keep beside `face_light`.
- **Story 008's criterion 4** ("within 0.02 of the baked shadow ... a spread over 0.02 warns") is replaced by criteria 1, 2 and 5 here; update `place_light_test.gd`'s test of it rather than leave a test of the old rule.
- Seen failing first: the per-corner tests run before `corner_keep` exists; fixture (3) and the gate court checks are seen failing on the old include and bake before the change lands.

---

## Out of Scope

- ADR-0014's figure shader and its form term (an ask of ADR-0014, listed in ADR-0001).
- Story 049's cavity darkening. If it darkens a corner's light after `shadow_tones` has run, it must darken the sky and sun parts alike or rerun the keep, so a mover's shadow there stays at that corner's own baked shade; story 049's builder checks this.
- Story 018's other faults (criteria 1 and 3) and its re-submission.
- Per-place sky and sun colours (story 037).

---

## Files

- `tools/place/bake/shadow_tones.gd`, `tools/place/bake/bake_mesh.gd`, `tools/place/bake/cell_writer.gd`, `tools/place/bake/part_bake.gd`, `tools/place/bake/place_light_knobs.gd` and `tools/place/data/place_light_knobs.json` (the spread warning's knob removed), a `to_light()` for the bake under `tools/place/bake/`
- `src/render/shaders/env_ground_light.gdshaderinc`, `spatial_env_baked.gdshader`, `spatial_env_blend.gdshader`, `spatial_env_cutout.gdshader`, `spatial_env_sprite.gdshader`
- `tests/unit/places/place_light_test.gd`, `tests/integration/places/bake_process_test.gd`
- `tests/picture/render_shadow_tone_bound_picture.gd`, `tests/fixtures/render/env_ground_light_patch_without_one_minus_s.gdshaderinc`, `tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc`, new `tests/fixtures/render/env_ground_light_cut_takes_place_keep.gdshaderinc`
- `tests/picture/places_gate_court_picture.gd`
- `production/qa/evidence/place-pipeline-story-079-shadow-tone-per-corner/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: written by the technical director under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic (with a picture check)
**Required evidence**: `tests/unit/places/place_light_test.gd` passing under `bash tests/run.sh place_light` (criteria 1 to 5); `bash tests/picture/run_picture.sh render_shadow_tone_bound` passing with fixtures (1), (2) and (3) seen failing (criteria 6 and 7); `bash tests/picture/run_picture.sh places_gate_court` passing with the seventh eye's two checks (criteria 8 and 9), the stamp and the seventh still kept in `production/qa/evidence/place-pipeline-story-079-shadow-tone-per-corner/`; `tools/ci/render_check.sh .` and `tools/ci/spine_check.sh .` exit 0.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md` (Complete), `production/epics/place-pipeline/story-011-cells-written-and-packed.md`, `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`, `production/epics/period-rendering/story-019-never-past-the-shadow-tone.md` (Complete)
- Unlocks: `production/epics/place-pipeline/story-018-gate-court-look-signed-off.md` (criterion 5 of the art-director's sign-off)
