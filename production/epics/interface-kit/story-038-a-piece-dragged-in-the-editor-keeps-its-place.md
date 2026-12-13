# Story 038: A piece dragged in the editor stays where it was put, and the scene saves its place in units

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner lays out screens in the editor. Opened there, each piece previews with the real faces and art at `preview_scale` 3 (1920x1080); dragging or resizing derives `place_u` back to quarter units, so the round trip is exact. Guideline 9 puts this in the kit's first work.

**GDD**: `design/gdd/interface-foundation.md` (rule 6)
**Requirement**: `TR-ui-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 3 (the owner in the editor): `set_notify_local_transform(true)`; on `NOTIFICATION_LOCAL_TRANSFORM_CHANGED`, `NOTIFICATION_RESIZED` and `NOTIFICATION_EDITOR_PRE_SAVE`, `derive_place()` turns each edge back to quarter units; `lay_out()` holds a guard flag. Validation 14: the owner opens a screen and drags a choice; it stays and the saved scene holds its new `place_u`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A mouse drag in the editor's 2D view is not measured (Validation 14): a person checks it.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: position and size are set only in `lay_out` (game path). (ADR-0011 Guidelines)

---

## Acceptance Criteria

*From ADR-0011 Decision 3 and Validation 14:*

- [ ] **GIVEN** the title screen opened in the editor, **WHEN** the owner drags a choice and saves, **THEN** the choice stays where it was put, the saved `.tscn` holds its new `place_u` in quarter units, the game at 1920x1080 draws it at the same pixels as the editor preview (a screenshot pair retained in `production/qa/evidence/interface-kit-story-038-editor-drag/`), and an automated check confirms that `derive_place()` on a piece moved by whole pixels at scale 3 round-trips through `lay_out()` unchanged.

---

## Implementation Notes

- The automated half is `tests/unit/ui/ui_editor_place_test.gd`, calling `derive_place()` directly with `Engine.is_editor_hint()` stubbed by a flag on the piece.

---

## Out of Scope

- Theme overrides, focus and mouse settings in the inspector: refused (Validation 10, story 036).

---

## Files

- `src/ui/kit/kit_piece.gd` (editor path)
- `tests/unit/ui/ui_editor_place_test.gd`
- `production/qa/evidence/interface-kit-story-038-editor-drag/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the screenshot pair in `production/qa/evidence/interface-kit-story-038-editor-drag/` and `tests/unit/ui/ui_editor_place_test.gd` passing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-005-kit-piece-places-itself-in-units.md`, `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`
- Unlocks: None
