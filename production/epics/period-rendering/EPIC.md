# Epic: Period rendering and the render bridge

> **Layer**: Core
> **GDD**: docs/architecture/adr-0002-rendering-path.md (system 4 has no GDD (Not Started); ADR-0002 stands in, Accepted 2026-12-13)
> **Architecture Module**: `src/render/` (render bridge, the one `Camera3D` under `PartyView`, sun, light pool, light masks, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, `WarmUpTask`)
> **Milestone**: 2 (The walk): the walk needs a picture
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13.2
> **Stories**: Not yet created: run `/create-stories period-rendering`

## Overview

This epic will build ADR-0002's shaders, lights and the render bridge: the one `Camera3D`, written once a frame last in its `f6_present` step from the party view's drawn pose (ADR-0017), the sun, the party's carried light and the effect lights, light masks, the global shader values, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, and the `WarmUpTask` run when a place loads.

**Status: Ready, parts Blocked.** Unblocked 2026-12-13: ADR-0002 Accepted, both its conditions met (the owner's "Yes, smooth enough" on the creature look clip at 20 poses a second, and the measuring program run on the owner's own graphics card). Stories may now be written. The first is ADR-0002's acceptance story (Migration Plan): it sets `project.godot` to `gl_compatibility` (both `renderer/rendering_method` keys, and `config/features`), and the coordinator sets `project.yaml` to `rendering: "Compatibility"` in the same commit; until then both files still say Forward+. What reads a real baked place (ADR-0001) or draws figures (ADR-0014) stays Blocked, below.

It is listed now so the gap is visible: Milestone 2's walk, Milestone 3's fight and the benchmark all need a picture, so ADR-0002's acceptance is on the critical path from Milestone 1 onward.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: The rendering path | Compatibility; shaders in display values through `to_screen()`; one shadowed sun a place and at most eight shadowless omni lights held to rooms by light layers; only movers cast; the shaders' own haze; a 540-line world picture smoothed up; `RenderBridge` the one writer of camera, sun, lights and shader globals | HIGH |
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

ADR-0002, the record this module rests on, was accepted on 2026-12-13 and now governs it.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0002, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-ui-001, TR-feedback-004, TR-feedback-006, TR-feedback-008, TR-feedback-009, TR-feedback-014, TR-feedback-018

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13.2) marks them. No story is written for these parts until the record is accepted.

- Unblocked 2026-12-13: ADR-0002 Accepted. `src/render/`, the render bridge, camera write, `ViewKick`, `PictureView`, `WarmUpTask`, `LightPool`, `InstanceSlots`, `MoverFeet`, the shaders, render-data knobs and the rendering budget rows are no longer blocked by it.
- The bake side the bridge and shaders read (per-vertex `s` and haze colour, rooms and their layers, `shadow_keep`, the manifest's sun and haze figures): **Blocked until ADR-0001 is accepted** (ADR-0002 "What this record asks of ADR-0001"; manifest). Work against test geometry and the place harness until then.
- Figures' side (`mover_feet` written by Figures, `spatial_char_mover`, `spatial_char_shadow`, Boot stage 10 (d) for Figures): **Blocked until ADR-0014 is accepted** (manifest; ADR-0005 D9).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0002 is Accepted before the first story is written (met 2026-12-13)
