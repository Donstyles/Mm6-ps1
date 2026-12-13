# Story 006: `WorldDisplay` holds a 540-line `WorldViewport` as wide as the window's shape asks, drawn across the whole window with linear filtering, and sized again on every resize

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** render knobs `world_lines` 540 and `msaa` 4 and a 1920 by 1080 window, **WHEN** `WorldDisplay` is built and the bridge is set up with its viewport and picture, **THEN** `WorldDisplay` is a `CanvasLayer` at layer 0 holding a `SubViewport` of 960 by 540 with four-times multisampling and no other anti-aliasing, and a `TextureRect` covering the whole window that draws the viewport's texture with linear filtering.
- [x] **GIVEN** windows of 1440 by 1080, 2560 by 1080, 3840 by 1080 and 1366 by 768, **WHEN** the window is resized to each, **THEN** in the same frame the viewport is 540 high and 720, 1280, 1920 and 960 wide (the width rounded, never capped), the picture fills the whole window with no bar, and a retained screenshot at 4:3 and at 32:9 shows a test scene reaching all four edges.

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

**Status**: [x] Created: `tests/integration/render/render_world_viewport_size_test.gd` (11 tests, passing); screenshots in `production/qa/evidence/period-rendering-story-006-world-picture-fills/` (01 to 05, with `stamp.txt`)

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`
- Other epics: placing `WorldDisplay` and `WorldViewport` in the tree at Boot stage 9 is the boot epic's (`production/epics/boot-and-composition-root/EPIC.md`, its stage 9 line; no story yet). The interface half of TR-ui-001 is `production/epics/interface-kit/EPIC.md`'s.
- Unlocks: `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md` (its `World3D` comes from this viewport, lead ruling (a)); stories 007, 013 and 025 of this epic.

---

## Completion Notes (2026-12-13)

Complete: both criteria met with the story's own test adding `WorldDisplay` to the tree (as the Implementation Notes say). Placing it at Boot stage 9 is the boot epic's (Out of Scope); the App lines are handed to the lead below.

- **Built**: `src/render/world_display.gd`, `WorldDisplay extends CanvasLayer`: `setup(knobs)` before `add_child` names it, sets layer 0 and makes `WorldViewport` (`SubViewport`: `msaa_3d` from the `msaa` knob through `msaa_mode` (1 none, 2 two-times, 4 four-times), `msaa_2d` off, `screen_space_aa` off, `use_taa` false, `UPDATE_ALWAYS`, no world of its own) and `WorldPicture` (`TextureRect`: full-rect anchors, `EXPAND_IGNORE_SIZE`, `STRETCH_SCALE`, `TEXTURE_FILTER_LINEAR`, `MOUSE_FILTER_IGNORE`, texture the viewport's); `world_viewport()`, `world_picture()`, static `msaa_mode()`. Takes no service. `src/render/render_bridge.gd`: `_init(globals = null, window: WindowSize = null)`; `setup` sizes the viewport; `present` first sizes it again when `WindowSize.pixels()` differs from the size it was last sized for; static `world_picture_size(window_px, world_lines)` (width x lines / height, `roundi`, never capped, ZERO for an empty window, which keeps the last size); `teardown` lets go of the window. Story 004's `MoverFeet.new(knobs, _globals, logger)` line kept. `tests/support/render_rig.gd` hands the bridge a `FixedWindowSize` of 1920 by 1080 (otherwise story 005's tests saw the new no-window fault).
- **Test**: `tests/integration/render/render_world_viewport_size_test.gd`, 11 tests: layer 0 and node names; 960 by 540 at 1920 by 1080 with `MSAA_4X`, no 2D MSAA, no screen-space AA, no TAA; the picture draws the viewport texture, linear, scaled, ignoring the pointer, global rect the whole window; the four resizes (1440, 2560, 3840 by 1080 and 1366 by 768) give 720, 1280, 1920 and 960 wide in the same frame (resize then `present`, no frame between) with the picture's rect the window's; 5760 by 1080 gives 2880 (never capped); `world_lines` 720 gives 960 by 720 at 4:3; `msaa` 2; rounding (1366 by 768 to 960, 1280 by 1024 to 675); an empty window keeps the size; a `present` with no resize writes nothing; no `WindowSize` is one fault and no sizing; in the tree `find_world_3d()` answers and `world_3d` is null.
- **Seen failing first**: `Parse Error: Identifier "WorldDisplay" not declared in the current scope` (suite did not load); then with `WorldDisplay` built and the bridge not sizing: `line 80: expected Vector2i(960, 540), got Vector2i(512, 512)`, `line 117: at (1440, 1080) expected Vector2i(720, 540), got Vector2i(512, 512)` (and at 2560, 3840, 1366), `line 130: expected Vector2i(2880, 540), got Vector2i(512, 512)`, `line 137: expected Vector2i(960, 720), got ...(512, 512)`, `line 151-153` the formula returning (0, 0), `line 193: [] expected 1, got 0` (4 passed, 7 failed). Broken on purpose after green, then restored: `present` not sizing gave `line 117: at (1440, 1080) expected Vector2i(720, 540), got Vector2i(960, 540)` (also 2560, 3840) and `line 130`; the picture's filter set to nearest gave `line 100: expected 2, got 1`.
- **Probes (4.7.2)**: headless, a root window resize moves a full-rect `Control` under a `CanvasLayer` in the same call; `SubViewport.get_texture()` is valid before the tree; a `SubViewport` with no world of its own has `world_3d` null and `find_world_3d()` gives the root's `World3D` once in the tree. Windowed under xvfb (Compatibility, llvmpipe), `get_window().size` resized the real window to each shape.
- **Run result: OBSERVED**: `tests/visual/render_world_picture_fill_capture.tscn` under `xvfb-run -a -s "-screen 0 3840x1080x24" godot --audio-driver Dummy --path . --resolution 1920x1080` (method `gl_compatibility`, shipped knobs 540 and 4, no fault, no error, no leak). Each picture shows the test scene drawn in `WorldViewport` (a grey clear colour, a grid every 60 world pixels, a white frame on the picture's edges, a red, green, blue and yellow mark in the four corners, a round circle and an orange cube drawn in 3D) smoothed across the whole window: the corner marks sit in the window's corners with no bar on any side, and the circle stays round at every shape. Printed per shape: window, viewport (960x540, 720x540, 1280x540, 1920x540, 960x540) and the four corner pixels (255,0,0 / 0,255,0 / 0,102,255 / 255,255,0 every time). Files: `01-16x9-1920x1080.png`, `02-4x3-1440x1080.png` (4:3), `03-64x27-2560x1080.png`, `04-32x9-3840x1080.png` (32:9), `05-laptop-1366x768.png`; `stamp.txt` hashes the five files this story changed.
- **Suites**: `bash tests/run.sh tests/integration/render` 25 passed, 0 failed (exit 0); `tests/support/selfcheck.sh` and `tools/ci/spine_check.sh .` exit 0. The whole `tests/unit` and `tests/integration` runs were not repeated in this run (turn limit).
- **Lead ruling needed**: (1) **How the bridge hears a resize.** ADR-0006 Decision 3 forbids `.connect(` outside `src/app/` (CI grep) and its catalogue has no window wire, so the bridge compares `WindowSize.pixels()` each `present` (ADR-0011's kit finds a resize the same way) and sizes in the frame it finds one. Until App registers `present` in `f6_present` (stage 12, owed to the boot epic), the viewport keeps the size `setup` gave it. The alternative is an App wire from the root window's `size_changed` to a `RenderBridge._on_size_changed` (a catalogue row). (2) **Where the bridge gets the window.** ADR-0002's `setup` signature has no `WindowSize`; it is a constructor argument beside `globals` (`RenderBridge.new(null, window)`), the same seam the lead accepted for story 009. With none, `setup` reports one fault. (3) `msaa` 1 is read as no multisampling. (4) `UPDATE_ALWAYS` was chosen for the viewport (the warm-up draws behind Loading); the engine default draws only when the texture was used. (5) Until stage 10 (b) sets the bridge up in the game, a placed `WorldDisplay` draws the viewport's default 512 by 512 grey clear colour over the whole window under the interface, the same grey as the root's clear colour.

### App lines owed (boot epic; `src/app/` not edited)

Stage 9, after `InputReader` is in the tree and before stage 10 adds `InterfaceLayer` (10), so the kit's layer is drawn over the world picture (ADR-0011 Decision 1; draw order is by layer number, 0 under 10):

```gdscript
# BootStages.stage_9, before the MoverRegistry line (needs a Services field `world_display`):
var render_knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
var display: WorldDisplay = WorldDisplay.new()
display.setup(render_knobs)
parent.add_child(display)              # App: after InputReader, before InterfaceLayer
services.world_display = display
# ADR-0010 amendment 2026-12-13: read once, after the add, before world_query is built.
var world: World3D = display.world_viewport().find_world_3d()
# world-queries story 014: query.setup(world, services.mover_registry, cells, kinds, knobs, logger)
# and stage 10 (e) hands world.space to WorldStructure.setup.
```

Stage 10 (b), when built: `var bridge: RenderBridge = RenderBridge.new(null, window)` (App's `RootWindowSize`), `bridge.setup(render_knobs, keeper, view_knobs, ledger.render_view(), services.world_display.world_viewport(), services.world_display.world_picture(), services.logger)`.

## Lead rulings (2026-12-13)

1. **Resize is noticed by `present`** comparing `WindowSize.pixels()` each frame, as the kit does. ADR-0006 keeps `.connect(` inside `src/app/`, and one compare a frame costs nothing. No App wire from `size_changed`. The viewport is sized in the game from stage 12 on, when `present` runs in `f6_present`; until then `setup` sizes it once.
2. **`WindowSize` through the constructor:** accepted, the same seam as `globals` (story 009). ADR-0002's `setup` signature is unchanged.
3. **MSAA knob 1 means none:** accepted (1, 2 and 4 samples).
4. **`UPDATE_ALWAYS`:** accepted. The world picture is drawn every frame while the game runs.
5. **Until stage 10 (b) is built**, a placed `WorldDisplay` draws the default grey under the interface; the title screen draws over it. The lead looked at the 1366x768 evidence picture: it fills the window, no bars, and the circle stays round.
