# Story 012: The sheet frame is the right size on screen, with smooth lettering and sharp plate edges

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 1 to 3: the interface is drawn at the window's own resolution and the sheet frame is fitted by formula 3. AC-04's other half (the world picture reaching all four edges, no bars) rests on `WorldDisplay`, unblocked 2026-12-13 when ADR-0002 was accepted; it is left out here and belongs to a story of its own, not yet written.

**GDD**: `design/gdd/interface-foundation.md` (rules 1 to 3; AC-04, interface half)
**Requirement**: `TR-ui-002`, `TR-ui-003`, `TR-ui-004`, `TR-ui-001` (interface half only)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2: lettering native in whole pixels, edges rounded per unit, art drawn smaller with mipmaps. Decision 10: pictures at 1280x720, 1366x768, 1680x1050, 1920x1080, 2560x1080, 3840x2160, each text size, kept in `production/qa/evidence/`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. TR-ui-001's world-picture half rests on ADR-0002 (Accepted 2026-12-13) and is not in this story. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Capture under Xvfb or on a real machine (`.claude/docs/run-and-observe.md`).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10)
- Forbidden: root stretch, `content_scale_factor`. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From Interface foundation AC-04 (interface half) and ADR-0011 Decision 10:*

- [x] **GIVEN** the kit sheet at 1920x1080 and at 1680x1050, **WHEN** screenshots are taken and retained in `production/qa/evidence/interface-kit-story-012-sheet-frame/`, **THEN** the sheet frame is 1920 and 1680 screen pixels wide; at 1680x1050 it is 945 high with 52.5 above and below; magnified four times no letter shows a square step larger than one screen pixel; and a plate's straight edge is sharp to within one screen pixel; and the kit sheet is also kept at 1280x720, 1366x768, 2560x1080 and 3840x2160.

---

## Implementation Notes

- Launch with `--resolution` per size; one PNG per size, plus a 4x crop of a letter and a plate edge.

---

## Out of Scope

- The world picture behind the interface (AC-04's other half): unblocked 2026-12-13 (ADR-0002 Accepted); left to its own story, not yet written.

---

## Files

- `production/qa/evidence/interface-kit-story-012-sheet-frame/` (one PNG per size, two 4x crops)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the retained screenshots in `production/qa/evidence/interface-kit-story-012-sheet-frame/`.

**Status**: [x] Created: six PNGs and four 4x crops in `production/qa/evidence/interface-kit-story-012-sheet-frame/`

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
- Unlocks: `production/epics/title-screen/story-004-title-look-follows-the-art-bible.md`

## Completion Notes (2026-12-13)

Complete for the interface half of AC-04 (the world half was Blocked on ADR-0002 when this was written; unblocked 2026-12-13, ADR-0002 Accepted, and left to its own story).

- Changed: `src/ui/screens/kit_sheet/kit_sheet.tscn` anchors the table to the sheet frame (`anchor_to = 1`, `place_u = Rect2(0, 0, 640, 360)`) and the sheet plate to the sheet frame (so it stays on the table at 16:10 and 21:9); `src/ui/screens/kit_sheet/kit_sheet.gd` no longer stretches the table over the whole canvas. Outside the sheet frame the interface draws nothing: the window's clear colour shows where the world will be.
- Test: `tests/integration/ui/ui_sheet_frame_test.gd` (4). Seen failing first: `line 75: the table is the sheet frame by Decision 2's edge rule expected Rect2(0, 53, 1680, 945), got Rect2(0, 0, 1680, 1050)` (and `line 87: ... expected Rect2(320, 0, 1920, 1080), got Rect2(0, 0, 2560, 1080)`). `test_sheet_frame_at_1920_by_1080_is_the_whole_window` passed at once; a mutant frame of 640 by 361 units made it fail (`line 82: ... expected Rect2(0, 0, 1920, 1080), got Rect2(0, 0, 1920, 1083)`); restored.
- Pictures: `tests/visual/kit_sheet_frame_capture.gd` (scene `kit_sheet_frame_capture.tscn`), run under Xvfb with a 3840x2160x24 screen (a 1920x1080 screen cannot hold the 2560 and 3840 windows) at each of Decision 10's six windows, `--crops=1680x1050 --crops=1920x1080`. Measured on the pictures (the run of the table's tone): 1680x1050 frame 1680 by 945, 53 above and 52 below (formula 3's 52.5, the edges at 20 and 380 units rounding to 53 and 998 by Decision 2's edge rule; within one pixel); 1920x1080 frame 1920 by 1080; 2560x1080 frame 1920 by 1080 at x 320; 1280x720, 1366x768 and 3840x2160 the whole window. Looked at: in the 4x letter crops the lettering is grey-antialiased with no step larger than one screen pixel; in the 4x plate-edge crops the oak to vellum edge is one hard pixel step.
- Only the Standard text size was pictured; the text-size pictures are story 013's.

### Lead rulings (2026-12-13)

1. The window's clear colour outside the sheet frame stands in for the world until WorldDisplay lands: fine.
2. 53 above and 52 below for a 52.5 px band meets AC-04's one-pixel limit.
- Kit 015 ruling 5 waits on Input's `nav_repeat_interval()` query, asked of the input builder.
