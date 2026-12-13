# Story 005: `RenderBridge.setup` makes the bridge and adds every global shader value before any world shader loads

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

`RenderBridge` is the one writer of the world's camera, sun, dynamic lights and global shader values (ADR-0002 Decisions 4, 7, 8, 9, 12). This story makes its skeleton: the class, `setup` with ADR-0002's signature, the objects `setup` makes once (`MoverFeet` here; the camera, `ViewKick`, `PictureView` and `LightPool` in their own stories), and the first job of `setup`: adding every global shader value before any world shader loads, so that no material can hold a stale copy. Every shader story after this one loads its shaders after a bridge has been set up.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0005: State and dependency injection; ADR-0017: The party view
**ADR Decision Summary**: ADR-0002 Key Interfaces: `class_name RenderBridge extends Node`; `setup(knobs: RenderKnobs, view: PartyViewSource, view_knobs: ViewKnobs, place: PlaceRenderView, world_viewport: SubViewport, world_picture: TextureRect, logger: Log)`, Boot stage 10 (b), set up before `add_child`; it adds the global shader values at Boot, before any world shader loads. The globals: `haze_reach`, `haze_curve`, `haze_most`, `haze_tone_span`, `haze_near_rgb`, `haze_far_rgb` (Decision 9), `shadow_keep` (Decision 7), `mover_feet` (sampler2D), `mover_count` (int), `patch_on`, `skirt_on`, `patch_reach_h` (floats), `world_time`, `stage_time`, `interface_time` (Time in shaders). `shade_patch` off sets `patch_on` 0 and, with `shadow_skirt` off too, `mover_count` 0. ADR-0005: no autoload, everything handed, `teardown()` (D10). ADR-0017: the view and view-knob arguments.
**ADR Version**: ADR-0002 2026-12-12; ADR-0005 2026-12-12; ADR-0017 2026-12-13
**ADR status check**: Accepted, all. The values the manifest sets (haze, `shadow_keep`, story 029) rest on ADR-0001 and are not set here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `RenderingServer.global_shader_parameter_add` and `global_shader_parameter_set`, a global `sampler2D` added that way, and `global uniform` declared in a shader then loaded: measured in 4.7.2 (shadow spike, `arrays`; first form's reviewers), not in the pinned reference. Whether the headless dummy renderer keeps globals is not known: see Test Evidence.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); Composition root (ADR-0005))**:
- Required: haze distance figures are global shader values added at Boot before any world shader loads and set by RenderBridge. (ADR-0002 D7, D9, Guidelines)
- Required: `RenderBridge` is the one writer of the world's camera, sun, dynamic lights and global shader values. (ADR-0002 Key Interfaces)
- Forbidden: never a material's own copy of the haze distance figures. (ADR-0002 D9)

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (`RenderBridge.setup`, the globals) and Implementation Guidelines (haze):*

- [x] **GIVEN** render knobs with `shade_patch` and `shadow_skirt` true, **WHEN** `setup` returns, **THEN** every global ADR-0002 names exists with its type, `patch_on` and `skirt_on` are 1, `patch_reach_h` is the knob's 0.5, `mover_feet` is the bridge's `MoverFeet` texture, and a test shader declaring every one of them as `global uniform`, loaded after `setup`, compiles and draws; **AND GIVEN** both switches off, **THEN** `patch_on`, `skirt_on` and `mover_count` are 0.
- [x] **GIVEN** a set-up bridge, **WHEN** `teardown()` runs and a second bridge is set up in the same process (Boot's "Try again"), **THEN** the globals are added again with no engine error and the first bridge leaves nothing behind (a WeakRef check).

---

## Implementation Notes

- Values before any place is held: no haze (`haze_most` 0) and `shadow_keep` (1, 1, 1), the values that change nothing; a place's own values are set by story 029 from its manifest. Lead decision 6 confirms this reading (it is not a typed-in `shadow_keep`: nothing darkens at 1).
- `setup` stores `view`, `view_knobs`, `place`, the viewport and the picture for the later stories; this story uses only `knobs` and `logger`. It makes `MoverFeet` (story 004) and keeps it for `mover_feet()`.
- `PartyViewSource`, `ViewKnobs` and their fake `FixedPartyView` are the party-movement-and-view epic's (ADR-0017 Key Interfaces); `PlaceRenderView` and `FakePlaceRenderView` are world-structure-and-loading's (ADR-0008 Key Interfaces). Neither epic has stories yet. Lead decision 14: whichever story is built first creates them as their records give them, in their records' folders; the builder checks `src/` and `tests/support/fakes/` first.
- A shared test rig, `tests/support/render_rig.gd`, builds a bridge with fakes and a `SubViewport`; the shader stories use it so that their globals come from this code, not from test copies.

---

## Out of Scope

- Story 006: `WorldViewport` sizing. Story 007: the camera. Story 008: `ViewKick`, `PictureView`. Story 009: the clocks' values each frame. Story 012: `LightPool`. Story 029: values from the manifest (Blocked). App's stage 10 (b) line: the boot epic.

---

## Files

- `src/render/render_bridge.gd`
- `tests/integration/render/render_bridge_globals_test.gd`
- `tests/support/render_rig.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_bridge_globals_test.gd`, must exist and pass under `bash tests/run.sh`. If the headless dummy renderer does not keep global shader values, the shader-compiles part runs in the picture runner (story 013) and the completion notes say which part ran where; no part passes by being skipped.

**Status**: [x] Created and passing: `tests/integration/render/render_bridge_globals_test.gd` (8 tests; the compile-and-draw part in a windowed child under `xvfb-run`, see Completion Notes).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-001-the-renderer-is-compatibility.md`, `story-003-render-knobs-checked-at-load.md`, `story-004-mover-feet-writes-its-rows.md`
- Other epics: `PartyViewSource`, `ViewKnobs`, `FixedPartyView` (`production/epics/party-movement-and-view/EPIC.md`); `PlaceRenderView`, `FakePlaceRenderView` (`production/epics/world-structure-and-loading/EPIC.md`); see lead decision 14.
- Unlocks: stories 006 to 009, 012 and every shader story (013 onward); the boot epic's stage 10 (b) story (not yet written).

---

## Completion Notes (2026-12-13)

Complete: both criteria met. App's stage 10 (b) call is the boot epic's (Out of Scope); the lines are handed to the lead.

- **Built**: `src/render/render_bridge.gd`: `setup(knobs, view, view_knobs, place, world_viewport, world_picture, logger)` with ADR-0002's signature (stores all, uses `knobs` and `logger`), `mover_feet()`, `teardown()`; the 15 globals as named constants; values before any place: `haze_most` 0 and `shadow_keep` (1, 1, 1) (lead ruling 6), the other haze figures neutral (`haze_reach` 1, `haze_curve` 1, `haze_tone_span` (0, 1), black tones: no division by 0, smoothstep's edges in order); `patch_on`/`skirt_on` 1 or 0 from the switches, `patch_reach_h` from the knob, `mover_count` 0, the clocks 0. A second `setup` is one fault. `teardown` removes every global it added, by name, and drops what it held. `ShaderGlobalWriter` gains `add_global` and `remove_global`; the recording fake records both. `src/render/mover_feet.gd`: `MoverFeet` with its 16 by 4 `FORMAT_RGBAF` image (all 0) and one `ImageTexture` (`texture()`); `write` is story 004's.
- **Bases (lead ruling 14)**, made as their records give them: `src/gameplay/movement/view_pose.gd`, `eye_pose_source.gd`, `party_view_source.gd` (ADR-0017), `view_knobs.gd` (`ViewKnobs` record only: Movement's story adds its schema and file), `src/world/place_render_view.gd` (ADR-0008); fakes `tests/support/fakes/fixed_party_view.gd`, `fake_place_render_view.gd`. Rig `tests/support/render_rig.gd` (`RenderRig`). `ProbeRun.run_windowed` added (`xvfb-run`, dummy audio).
- **Test**: 8 tests. Recording writer: every global with its type; switches on: 1, 1, 0.5, `mover_count` 0, `mover_feet` is the bridge's `MoverFeet` texture; no haze, `shadow_keep` 1, clocks 0; switches off: 0, 0, 0; `setup` twice is one fault. Engine writer, headless (keeps names and types): every global listed with its type after `setup`, none after `teardown`; teardown, free, second bridge set up: all listed again, no engine error (run.sh fails on any `ERROR:`), WeakRefs to the first bridge, its `MoverFeet` and texture null. Windowed child (`render_bridge_draw_probe.tscn` under `xvfb-run`, Compatibility on llvmpipe): a shader declaring all 15 as `global uniform`, made after `setup`, draws (255, 255, 128); material freed, torn down, second bridge with both switches off, new material draws (0, 0, 128); the child prints no `ERROR`, no leak and no `Shader uses global parameter` line.
- **Which part ran where**: values through the recording writer (headless `global_shader_parameter_get` answers null); names and types through the engine headless; compile and draw in the windowed child, launched by the test itself (`bash tests/run.sh` runs it; it needs `xvfb-run` on the PATH and fails, never skips, without it). Nothing waits on story 013.
- **Seen failing first**: `SCRIPT ERROR: Invalid call. Nonexistent function 'setup' in base 'Node (RenderBridge)'` (and `'mover_feet'`). Broken on purpose after green, each caught then restored: `skirt_on` from `shade_patch` (`line 104: expected 0.0, got 1.0`); teardown removing nothing (`ERROR: Condition "global_shader_variables.has(p_name)" is true.`, run exit 3); a second texture for the global (`line 81: mover_feet is the bridge's MoverFeet texture`); `interface_time` not added (`line 63: interface_time expected 13, got -1`, `line 144: interface_time added again`, and the windowed `line 184: a global the shader uses was not added: WARNING: Shader uses global parameter 'interface_time' ...`); `haze_most` 0.5 (`line 91: expected 0.0, got 0.5`).
- **Probes (4.7.2)**: headless keeps global names and types, not values; adding a name twice is `ERROR: Condition "global_shader_variables.has(p_name)" is true` under the dummy and Compatibility. Windowed Compatibility: `global_shader_parameter_get_list` and `_get` print "should never be used outside the editor" and answer empty, so `teardown` removes by name; remove then add again works and a live material takes the new values. **A shader using a global that was never added compiles and draws it as 0 with no error**; the only sign is `WARNING: Shader uses global parameter '<name>', but it was removed at some point.` That is why the probe frees each material before teardown and the test fails on that line. The same warning would print in the game if a world material is still alive when `teardown` runs.
- **Deviations, Lead ruling needed**: (1) Story 004 (`MoverFeet.write`) is not built; this story made `MoverFeet` with its image and texture only. (2) `PlaceRenderView` has `room_at` only: `manifest() -> PlaceManifest` waits on ADR-0001's `PlaceManifest` (story 029, Blocked). (3) `haze_tone_span` is a `vec2` and the two tones `vec3`, as the look test's `env_haze` declares them; ADR-0002 does not give the types. (4) The neutral haze figures above are this story's choice under lead ruling 6. (5) Teardown order: App should free world materials before `teardown()`, or the engine warns as above.
- **Run result: N/A**: nothing in the game draws through these globals until the first shader story; the windowed child is the observation (pixels above).

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. The lead added `RenderSchema.new()` to `BootStages.shipped_schemas()`. CI's ubuntu-latest has `xvfb-run` (the measure-kit workflow already uses it). App's stage 10 (b), (f), stage 12 `f6_present` and teardown lines wait for Movement's keeper, `ViewKnobs` data and the world structure ledger; they are owed to the boot epic's stage 10 story.
