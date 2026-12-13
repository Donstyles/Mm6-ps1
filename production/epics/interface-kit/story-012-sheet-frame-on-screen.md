# Story 012: The sheet frame is the right size on screen, with smooth lettering and sharp plate edges

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 1 to 3: the interface is drawn at the window's own resolution and the sheet frame is fitted by formula 3. AC-04's other half (the world picture reaching all four edges, no bars) rests on `WorldDisplay`, Blocked until ADR-0002 is accepted; it is left out here and written when the record is accepted.

**GDD**: `design/gdd/interface-foundation.md` (rules 1 to 3; AC-04, interface half)
**Requirement**: `TR-ui-002`, `TR-ui-003`, `TR-ui-004`, `TR-ui-001` (interface half only)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2: lettering native in whole pixels, edges rounded per unit, art drawn smaller with mipmaps. Decision 10: pictures at 1280x720, 1366x768, 1680x1050, 1920x1080, 2560x1080, 3840x2160, each text size, kept in `production/qa/evidence/`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. TR-ui-001's world-picture half rests on ADR-0002 (Proposed) and is not in this story. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Capture under Xvfb or on a real machine (`.claude/docs/run-and-observe.md`).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10)
- Forbidden: root stretch, `content_scale_factor`. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From Interface foundation AC-04 (interface half) and ADR-0011 Decision 10:*

- [ ] **GIVEN** the kit sheet at 1920x1080 and at 1680x1050, **WHEN** screenshots are taken and retained in `production/qa/evidence/interface-kit-story-012-sheet-frame/`, **THEN** the sheet frame is 1920 and 1680 screen pixels wide; at 1680x1050 it is 945 high with 52.5 above and below; magnified four times no letter shows a square step larger than one screen pixel; and a plate's straight edge is sharp to within one screen pixel; and the kit sheet is also kept at 1280x720, 1366x768, 2560x1080 and 3840x2160.

---

## Implementation Notes

- Launch with `--resolution` per size; one PNG per size, plus a 4x crop of a letter and a plate edge.

---

## Out of Scope

- The world picture behind the interface (AC-04's other half): Blocked until ADR-0002 is accepted.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
- Unlocks: `production/epics/title-screen/story-004-title-look-follows-the-art-bible.md`
