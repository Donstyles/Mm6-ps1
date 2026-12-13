# Story 006: `WorldDisplay` holds a 540-line `WorldViewport` as wide as the window's shape asks, drawn across the whole window with linear filtering, and sized again on every resize

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The world is drawn into its own small picture and smoothed up to the window; the interface is drawn over it at the window's own resolution (ADR-0002 Decision 8; ADR-0011 Decision 1). Lead ruling (a), 2026-12-13: this epic builds `WorldDisplay` and `WorldViewport` (the render bridge side); Boot places them in the tree at stage 9 (ADR-0005 Decision 9). So this story makes `WorldDisplay` (`CanvasLayer` 0) with its `WorldViewport` (`SubViewport`) and the `TextureRect` that draws it, and the bridge's sizing of the viewport on every resize. It is the world-picture half of TR-ui-001 (interface foundation AC-04: the world picture reaches all four edges, no bars).

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Interface foundation rules 1, 3 and 5 (`design/gdd/interface-foundation.md`) for the layers and no bars.
**Requirement**: `TR-ui-001` (its world-picture half; the interface half is the interface-kit epic's).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0011: The interface layer; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0002 Decision 8: `WorldViewport` (a `SubViewport`) under `WorldDisplay` (`CanvasLayer` 0), `world_lines` (540) lines high and as wide as the window's shape asks (the window's width x 540 / its height, rounded), four-times multisampling and no other anti-aliasing; width never capped, so 720 to 1920 on the supported shapes (4:3 to 32:9); its size set by the project's code on every window resize, never by a stretching container; a `TextureRect` draws it across the whole window with linear filtering. Key Interfaces: `setup` sizes `WorldViewport`; the bridge hears the window's resize. ADR-0011 Decision 1: `WorldDisplay` (`CanvasLayer` 0) sits under App after `InputReader`, before `InterfaceLayer` (10). ADR-0005 Decision 9: stage 9 puts `WorldDisplay` and `WorldViewport` in the tree.
**ADR Version**: ADR-0002 2026-12-12; ADR-0011 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk; 4.7 stretch defaults, ADR-0011)
**Engine Notes**: Measured by the first form's reviewers: a 960 by 540 viewport with four-times multisampling draws the same as a window of that size; a container with `stretch` off draws the small picture unscaled in a corner, which is why the size is set in code. Set `msaa_3d` from the `msaa` knob; screen-space anti-aliasing and TAA off on the viewport.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: the world is drawn into `WorldViewport` at `world_lines` (540) high, as wide as the window's shape asks, never capped, 4x MSAA and no other anti-aliasing, sized by code on every resize. (ADR-0002 D8)
- Guardrail: `world_lines` 540 is never a rollback step. (ADR-0002 Migration Plan)

---

## Acceptance Criteria

*From ADR-0002 Decision 8 and ADR-0011 Decision 1 (TR-ui-001, AC-04's world half):*

- [ ] **GIVEN** render knobs `world_lines` 540 and `msaa` 4 and a 1920 by 1080 window, **WHEN** `WorldDisplay` is built and the bridge is set up with its viewport and picture, **THEN** `WorldDisplay` is a `CanvasLayer` at layer 0 holding a `SubViewport` of 960 by 540 with four-times multisampling and no other anti-aliasing, and a `TextureRect` covering the whole window that draws the viewport's texture with linear filtering.
- [ ] **GIVEN** windows of 1440 by 1080, 2560 by 1080, 3840 by 1080 and 1366 by 768, **WHEN** the window is resized to each, **THEN** in the same frame the viewport is 540 high and 720, 1280, 1920 and 960 wide (the width rounded, never capped), the picture fills the whole window with no bar, and a retained screenshot at 4:3 and at 32:9 shows a test scene reaching all four edges.

---

## Implementation Notes

- `src/render/world_display.gd` (and its scene beside it if one is used) makes the three nodes; it is set up before `add_child` (ADR-0005) and takes no service. Boot's stage 9 line places it (lead ruling (a)); this story's tests add it themselves.
- The window's size comes through the `WindowSize` base the kit already uses (`tests/support/fakes/fixed_window_size.gd` in tests), not by a lookup.
- `view_aspect_max` (ADR-0017) is only the widest shape its near-plane check is promised for; it does not cap the width (ruling 33).
- The screenshot scene is a plain test scene (a grid and four corner marks) drawn through `WorldViewport`; no world shader is needed.

---

## Out of Scope

- Placing `WorldDisplay` in the tree at stage 9 (boot epic). The interface layer and the kit (interface-kit epic). The camera (story 007). Chip placement through `PictureView` (story 008; Combat presentation).

---

## Files

- `src/render/world_display.gd`, `src/render/render_bridge.gd` (sizing on resize)
- `tests/integration/render/render_world_viewport_size_test.gd`
- `tests/visual/render_world_picture_fill_capture.gd`, `.tscn`
- `production/qa/evidence/period-rendering-story-006-world-picture-fills/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots at 4:3 and at 32:9 in `production/qa/evidence/period-rendering-story-006-world-picture-fills/` (real renderer under xvfb), plus `tests/integration/render/render_world_viewport_size_test.gd` passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`
- Other epics: placing `WorldDisplay` and `WorldViewport` in the tree at Boot stage 9 is the boot epic's (`production/epics/boot-and-composition-root/EPIC.md`, its stage 9 line; no story yet). The interface half of TR-ui-001 is `production/epics/interface-kit/EPIC.md`'s.
- Unlocks: `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md` (its `World3D` comes from this viewport, lead ruling (a)); stories 007, 013 and 025 of this epic.
