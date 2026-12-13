# Story 036: The kit's ban checks find each forbidden line planted in `src/ui/`

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0011's Guidelines 3 lists CI greps: no `grab_focus` outside `Focus` (and `KitField.edit()`), no `.connect(` in `src/ui/`, no `_gui_input`, no `Container`, `Theme` resource or `Label` in a kit piece; and Validation 10: every `.tscn` under `src/ui/` has zero minimum size, `MOUSE_FILTER_IGNORE`, an allowed focus mode and no connections.

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 11)
**Requirement**: `TR-ui-005`, `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Guidelines 3 and Validation 10, as above; the forbidden list of the control manifest's Interface section.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: Scenes are read as text (`.tscn`), not instantiated.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: never `.connect(` in `src/ui/`; never a Container, Theme resource or Label in a kit piece; never write `scale`, `rotation` or anchors; interface code never reads the camera. (ADR-0011)

---

## Acceptance Criteria

*From ADR-0011 Guidelines 3 and Validation 10:*

- [ ] **GIVEN** the ban check run over `src/ui/` and over a fixture tree with one planted line for each ban (a `grab_focus` outside `focus.gd`, a `.connect(`, a `_gui_input`, a `Label`, a `Container`, a Theme resource, a `scale` write, a camera read, a `.tscn` piece with a minimum size or a connection), **THEN** the real tree passes and each planted line is reported once with its file and line.

---

## Implementation Notes

- Follow the pattern of `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md`.

---

## Out of Scope

- Data-and-text and settings ban checks: their epics.

---

## Files

- `tools/ci/ui_ban_check.gd` (or the repo's existing ban-check runner), `tests/fixtures/ui_bans/`
- `tests/unit/ui/ui_ban_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_ban_check_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md`, `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`
- Unlocks: None
