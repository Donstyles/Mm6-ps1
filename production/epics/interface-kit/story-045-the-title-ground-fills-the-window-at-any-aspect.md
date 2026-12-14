# Story 045: The title's ground fills the window at any aspect, at launch and after a resize, because a shown sheet's root is laid out over the whole canvas on every relayout

> **Epic**: Interface foundation and the kit
> **Status**: Done
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

Boot story 020's shot 02 (`production/qa/evidence/boot-story-020-world-display-and-render-bridge/02-resized-1440x1080.png`) shows the title launched at 1280 by 720 and resized to 1440 by 1080: the kit's brown ground covers only the top 1440 by 810 (16:9 at the window's width), and the world picture's grey clear colour `4d4d4d` runs below it to the bottom edge. Boot story 020's lead ruling 3: "the title's ground must fill the window at any aspect. The interface epic takes it as its next story."

Rule 10: a sheet's "ground runs on to the edges of the canvas, so the world is not seen while a sheet is open". Rule 3: on a 4:3 screen the canvas is 640 by 480 units; on 21:9 it is wider than 640.

What the code does today (read for this story, not a ruling on the fix): `Screens._show` sets a sheet root's `place_u` to the canvas once, when the screen is shown. On a resize, `Kit._refresh_units` refills `UiUnits` and sets the kit's own and its layers' `place_u` to the new canvas, then lays out. A shown sheet's root keeps the canvas it was shown with. At 1280x720 that is 640 by 360 units, which at 1440x1080 (`ui_scale` 2.25) is 1440 by 810 pixels from the top: shot 02 exactly. `TitleScreen.lay_out` fills its `Table` from the root's `place_u.size`, so the table follows the stale root. The kit sheet anchors its table to the sheet frame (story 012), so it does not show this.

**GDD**: `design/gdd/interface-foundation.md` (rules 3, 4, 5 and 10; AC-04's interface half)
**Requirement**: `TR-ui-001` (interface half), `TR-ui-002`, `TR-ui-003`, `TR-ui-004`, `TR-ui-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 1's table: a base mode whose screen is a sheet (Title, Loading) shows that sheet and hides OverWorld. Decision 2: each frame, first in `step_interface`, the kit reads `WindowSize.pixels()`; on a change it refills `UiUnits` and lays out OverWorld, Screens and Notices in that frame. Decision 10: pictures at the listed sizes, kept in `production/qa/evidence/`.
**ADR Version**: ADR-0011 2026-12-13 (amended 2026-12-13)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: Capture under Xvfb with a screen large enough for 2560x1080 (story 012 used 3840x2160x24). The resize is the root window's `size`, as boot story 020's AC-6 did it; the "next frame" size is read at `RenderingServer.frame_pre_draw` (boot story 020, builder decision 6).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: position and size are set only in `lay_out`; the kit is the only writer of its layers' `place_u`. (ADR-0011 Guidelines; amendment 2026-12-13 D2)
- Required: screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10)
- Forbidden: root stretch, `content_scale_factor`. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From Interface foundation rules 3 and 10, ADR-0011 Decision 2 and boot story 020's lead ruling 3:*

- [ ] **AC-1 A shown sheet follows the canvas (automated).** **GIVEN** a test sheet shown at 1280x720 (a `FixedWindowSize`), **WHEN** the window becomes 1440x1080, **THEN** in that frame the sheet root's `rect_u()` is `Rect2(0, 0, 640, 480)` and its pixel rect is the whole 1440 by 1080 window; **WHEN** it then becomes 2560x1080, **THEN** in that frame the root's pixel rect is the whole 2560 by 1080 window (canvas 853.33 by 360 units at `ui_scale` 3); **AND GIVEN** a panel shown over a held world, **WHEN** the window is resized, **THEN** the panel root keeps its own `place_u` and is not stretched to the canvas; **AND GIVEN** a sheet shown first at 1440x1080, **THEN** its root is the whole window on its first frame. Test: `tests/integration/ui/ui_sheet_fills_canvas_test.gd`.
- [ ] **AC-2 The title at launch (retained).** **GIVEN** the game launched windowed through the real Boot to Title at 1280x720, at 1440x1080 and at 2560x1080, **WHEN** at least 60 frames have run, **THEN** in each picture no pixel is the world clear colour `4d4d4d` and none is black, the four corners are the table top's ground (`5c3e24` in shot 01 of boot story 020), and the title sheet is centred in the sheet frame (1440x1080: the frame 1440 by 810 at y 135; 2560x1080: 1920 by 1080 at x 320).
- [ ] **AC-3 The title after a resize (retained).** **GIVEN** the game launched windowed at 1280x720 to Title, **WHEN** the window is resized to 1440x1080 and then to 2560x1080, **THEN** the frame after each resize meets AC-2's checks, and focus is still on the entry it was on.
- [ ] **AC-4 Evidence.** The six pictures of AC-2 and AC-3 are retained in `production/qa/evidence/interface-kit-story-045-title-ground/` and each is `Read` back before the story closes; the run prints `ui_scale`, the canvas in units, the sheet frame in pixels and the `4d4d4d` pixel count for each, and those lines go in the completion notes.

---

## Implementation Notes

- Where the fix goes is the builder's, inside `src/ui/kit/`: the kit's relayout on a window change re-sets every shown sheet root's `place_u` to the new canvas before laying out (for example `Screens.fit_sheets(canvas)` called from `Kit._refresh_units`), so `Screens._show` and the relayout use one rule. Panels keep their `place_u`. The notice screen keeps its own fitting.
- `TitleScreen.lay_out` already fills its `Table` from the root's size; once the root follows the canvas it needs no change. Do not anchor the title's table to the sheet frame: that would leave the world showing in the bands at 4:3 and 21:9, against rule 10.
- The capture extends `tests/integration/app/world_display_shot.gd` (boot story 020's AC-6 run) with `--size` and a second resize, or adds `tests/visual/title_ground_capture.gd` on the same real-Boot path.

---

## Out of Scope

- Keeping the focused row, page and scroll on a resize, no arrival replayed, the relayout time and `below_comfort()`: story 034 (Ready). This story lands only the sheet root following the canvas; 034 builds on it.
- The Loading sheet: story 044 (it gets this fix for free once both land).
- The world picture filling the window under the interface: boot story 020 and period-rendering story 006 (Complete).
- Shapes outside 4:3 to 32:9 (rule 5: nothing promised there).

---

## Files

- `src/ui/kit/kit.gd` (`_refresh_units`), `src/ui/kit/screens.gd`
- `tests/integration/ui/ui_sheet_fills_canvas_test.gd`
- `tests/integration/app/world_display_shot.gd` or `tests/visual/title_ground_capture.gd`
- `production/qa/evidence/interface-kit-story-045-title-ground/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; AC-1 is automated from `rect_u()` and the root's pixel rect; AC-2 and AC-3 are retained pictures with a pixel count. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the six retained PNGs in `production/qa/evidence/interface-kit-story-045-title-ground/`, each `Read` back; and `tests/integration/ui/ui_sheet_fills_canvas_test.gd` passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-006-kit-node-layers-and-steps-at-boot.md`, `story-010-a-screen-shows-the-frame-after-its-mode.md`, `story-012-sheet-frame-on-screen.md` (all Complete)
- Depends on (other epics): `production/epics/boot-and-composition-root/story-020-app-builds-world-display-and-render-bridge.md` (Complete: the world picture under the title and the shot that found this); `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`
- Unlocks: `story-034-resize-keeps-focus-and-below-comfort.md` (builds on the sheet root following the canvas); a Loading sheet that sees a resize (story 044)

## Completion notes (2026-12-14)

Fix in `src/ui/kit/` only: `Screens.fit_sheets(canvas)` lays every shown sheet root over the new canvas (covered sheets too), through the same private `_fit` that `_show` uses; `Kit._refresh_units` calls it before `lay_out`. Panels keep their own `place_u`. `TitleScreen` and `src/app/` unchanged.

Tests: `tests/integration/ui/ui_sheet_fills_canvas_test.gd`, 4 tests (AC-1), seen failing with the fix disabled at `Rect2(0, 0, 640, 360)` and `Rect2(0, 0, 1440, 810)`, boot 020's shot 02 exactly. Capture scene: `tests/visual/title_ground_capture.tscn` (`--shot-dir=`, `--names=`, `--resize=WxH,WxH`).

Evidence in `production/qa/evidence/interface-kit-story-045-title-ground/`, read back. In all six: 0 pixels of `4d4d4d`, 0 black, the four corners `5c3e24`, the title root the whole window, the plate centred within 1 px.

| Picture | Run | ui_scale | Canvas (units) | Sheet frame (px) | Plate (px) | Focus |
|---|---|---|---|---|---|---|
| 01 | launch 1280x720 | 2.0 | 640x360 | (0,0) 1280x720 | (320,120) 640x480 | new_game |
| 02 | launch 1440x1080 | 2.25 | 640x480 | (0,135) 1440x810 | (360,270) 720x540 | new_game |
| 03 | launch 2560x1080 | 3.0 | 853.33x360 | (320,0) 1920x1080 | (800,180) 960x720 | new_game |
| 04 | resize run, launch 1280x720 | 2.0 | 640x360 | (0,0) 1280x720 | (320,120) 640x480 | load after one Down |
| 05 | next frame after resize to 1440x1080 | 2.25 | 640x480 | (0,135) 1440x810 | (360,270) 720x540 | load (kept) |
| 06 | next frame after resize to 2560x1080 | 3.0 | 853.33x360 | (320,0) 1920x1080 | (800,180) 960x720 | load (kept) |

Lead ruling: accepted. AC-3's focus check lives in the capture output and pictures; its automated form is story 034's. The `interface` test filter matches no path; use `ui` and `title`.
