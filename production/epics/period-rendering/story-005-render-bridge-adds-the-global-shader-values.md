# Story 005: `RenderBridge.setup` makes the bridge and adds every global shader value before any world shader loads

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** render knobs with `shade_patch` and `shadow_skirt` true, **WHEN** `setup` returns, **THEN** every global ADR-0002 names exists with its type, `patch_on` and `skirt_on` are 1, `patch_reach_h` is the knob's 0.5, `mover_feet` is the bridge's `MoverFeet` texture, and a test shader declaring every one of them as `global uniform`, loaded after `setup`, compiles and draws; **AND GIVEN** both switches off, **THEN** `patch_on`, `skirt_on` and `mover_count` are 0.
- [ ] **GIVEN** a set-up bridge, **WHEN** `teardown()` runs and a second bridge is set up in the same process (Boot's "Try again"), **THEN** the globals are added again with no engine error and the first bridge leaves nothing behind (a WeakRef check).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-001-the-renderer-is-compatibility.md`, `story-003-render-knobs-checked-at-load.md`, `story-004-mover-feet-writes-its-rows.md`
- Other epics: `PartyViewSource`, `ViewKnobs`, `FixedPartyView` (`production/epics/party-movement-and-view/EPIC.md`); `PlaceRenderView`, `FakePlaceRenderView` (`production/epics/world-structure-and-loading/EPIC.md`); see lead decision 14.
- Unlocks: stories 006 to 009, 012 and every shader story (013 onward); the boot epic's stage 10 (b) story (not yet written).
